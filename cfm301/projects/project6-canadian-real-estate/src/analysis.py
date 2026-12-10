"""Project 6 analysis: Canadian real estate as inflation hedge, smoothing,
factor exposures, life-cycle / human capital / leverage, sensitivities.

Reads data/*.csv (built by src/build_data.py), writes outputs/*.csv and
outputs/fig_*.png. Main monthly panel: 2005-01 .. 2026-10 (CREA HPI start).

Conventions
- log returns for price/index series; yields in percent per year.
- risk-free rate = BoC 3-month T-bill yield / 12, monthly.
- net rental yield on housing = 2.5%/yr (illustrative; sensitivity 1.5/3.5).
  House price indices are price-only, so the total return adds this yield.
- factor regressions use Newey-West (6 lags) t-statistics.
- No winsorizing: monthly housing/equity moves in 2008, 2020 and 2022 are
  genuine market events, not data errors (see cleaning table).
"""
import numpy as np
import pandas as pd
import statsmodels.api as sm

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

OUT = "outputs"
START, END = "2005-01-31", "2026-10-31"
RENT_NET = 0.025  # net rental yield, per year

pd.set_option("display.width", 200)
pd.set_option("display.max_columns", 20)


def load(name, index_col=0):
    return pd.read_csv(f"data/{name}", index_col=index_col, parse_dates=True)


# ------------------------------------------------------------------ panel
crea = load("crea_hpi_monthly.csv")
reit = load("reit_tsx_monthly.csv")
gold = load("gold_cad_monthly.csv")
wti = load("wti_monthly.csv")
boc = load("boc_yields_monthly.csv")
ff = load("ff_na_monthly.csv")
cpi = load("cpi_monthly.csv")
earn = load("earnings_monthly.csv")
nhpi = load("nhpi_monthly.csv")

df = pd.concat([crea, reit, gold, wti, boc, ff, cpi, earn, nhpi], axis=1)
panel = df.loc[START:END].copy()
print("panel:", panel.index.min().date(), "->", panel.index.max().date(),
      "n =", len(panel), "months")

# log returns (monthly) and 12-month changes
for c in ["crea_nsa", "crea_sa", "crea_toronto_nsa", "crea_calgary_nsa",
          "xre", "xic", "gold_cad", "wti", "cpi_all", "cpi_exfe", "awe", "nhpi"]:
    panel["r_" + c] = np.log(panel[c]).diff()
    panel["yoy_" + c] = np.log(panel[c]).diff(12)
panel["rf"] = panel["tbill3m"] / 100.0 / 12.0
panel["d_y10"] = panel["y10"].diff()          # pp change in 10Y yield
panel["bei"] = panel["y10"] - panel["rrb"]    # break-even inflation, pp
panel["r_crea_tr"] = panel["r_crea_nsa"] + RENT_NET / 12.0  # total return

# ------------------------------------------------------------------ cleaning
rows = []
for c in ["r_crea_nsa", "r_crea_sa", "r_xre", "r_xic", "r_cpi_all", "r_gold_cad"]:
    s = panel[c].dropna()
    rows.append({"series": c, "n": len(s),
                 "missing_months": int(panel[c].isna().sum() - 1),
                 "max_abs_pct": round(100 * s.abs().max(), 2),
                 "months_|r|>5%": int((s.abs() > 0.05).sum()),
                 "months_|r|>10%": int((s.abs() > 0.10).sum())})
clean = pd.DataFrame(rows)
clean.to_csv(f"{OUT}/table_cleaning.csv", index=False)
print("\n== cleaning ==\n", clean.to_string(index=False))
print("decision: no winsorizing. The >5% months are 2008-09, 2020-03/04, "
      "2022-04..06 and the 2021-22 surge; all are genuine market moves, and "
      "the 2021-23 surge is the sensitivity case, not an error.")

# ------------------------------------------------------------------ hedge
SUBS = {"full 2005-26": (None, None),
        "pre-GFC 2005-08": ("2005-01-31", "2008-12-31"),
        "post-GFC 2009-19": ("2009-01-31", "2019-12-31"),
        "2020-26": ("2020-01-31", "2026-10-31"),
        "surge 2021-23": ("2021-01-31", "2023-12-31")}


def hedge_stats(d, label):
    """Hedge (correlation with inflation) and inflation-beating (mean real)."""
    out = []
    infl_mm, infl_yy = d["r_cpi_all"], d["yoy_cpi_all"]
    mean_infl = 1200 * infl_mm.mean()  # %/yr
    assets = {
        "CREA HPI (price only)": d["r_crea_nsa"],
        "CREA HPI (total, +2.5% rent)": d["r_crea_tr"],
        "XRE (REIT ETF, total)": d["r_xre"],
        "T-bill (cash)": d["rf"],
        "Gold (CAD, GLD)": d["r_gold_cad"],
    }
    for name, r in assets.items():
        r = r.dropna()
        pair = pd.concat([r, d["r_cpi_all"]], axis=1, join="inner").dropna()
        corr_mm = pair.iloc[:, 0].corr(pair.iloc[:, 1])
        if name == "T-bill (cash)":
            corr_yy = np.nan
            real = 1200 * r.mean() - mean_infl
        else:
            lvl = {"CREA HPI (price only)": d["crea_nsa"],
                   "CREA HPI (total, +2.5% rent)": d["crea_nsa"],
                   "XRE (REIT ETF, total)": d["xre"],
                   "Gold (CAD, GLD)": d["gold_cad"]}[name]
            a_yy = np.log(lvl).diff(12)
            m = a_yy.notna() & d["yoy_cpi_all"].notna()
            corr_yy = np.corrcoef(a_yy[m], d.loc[m, "yoy_cpi_all"])[0, 1]
            real = 1200 * r.mean() - mean_infl
        out.append({"period": label, "asset": name,
                    "mean_nom_%/yr": round(1200 * r.mean(), 2),
                    "mean_real_%/yr": round(real, 2),
                    "corr_m/m": round(corr_mm, 2),
                    "corr_y/y": round(corr_yy, 2) if corr_yy == corr_yy else None})
    # RRB: no total-return series; the yield IS the ex-ante real return
    out.append({"period": label, "asset": "RRB (yield = real return)",
                "mean_nom_%/yr": round(d["rrb"].mean() + mean_infl, 2),
                "mean_real_%/yr": round(d["rrb"].mean(), 2),
                "corr_m/m": None, "corr_y/y": None})
    return out


hedge_rows = []
for label, (a, b) in SUBS.items():
    hedge_rows += hedge_stats(panel.loc[a:b], label)
hedge = pd.DataFrame(hedge_rows)
hedge.to_csv(f"{OUT}/table_hedge.csv", index=False)
print("\n== inflation hedge (full sample) ==\n",
      hedge[hedge.period == "full 2005-26"].to_string(index=False))
print("mean CPI inflation, full sample: %.2f%%/yr" % (1200 * panel["r_cpi_all"].mean()))

# ------------------------------------------------------------------ break-even
bei_rows = []
cpi_lvl = panel["cpi_all"]
for t in panel.index:
    if t > pd.Timestamp("2016-10-31"):
        break
    t10 = t + pd.DateOffset(months=120)
    if t10 in cpi_lvl.index:
        realized = (cpi_lvl.loc[t10] / cpi_lvl.loc[t]) ** (1 / 10) - 1
        bei_rows.append({"date": t, "bei": panel.loc[t, "bei"],
                         "realized_10y_cpi_%": 100 * realized})
bei_df = pd.DataFrame(bei_rows).set_index("date")
bei_df.to_csv(f"{OUT}/table_bei.csv")
print("\n== break-even inflation (10Y nominal - long RRB) ==")
print("mean BEI %.2f%%, mean realized 10Y CPI %.2f%%, mean error %.2fpp, "
      "corr %.2f, n = %d"
      % (bei_df["bei"].mean(), bei_df["realized_10y_cpi_%"].mean(),
         (bei_df["bei"] - bei_df["realized_10y_cpi_%"]).mean(),
         bei_df["bei"].corr(bei_df["realized_10y_cpi_%"]), len(bei_df)))
print("latest BEI (Oct 2026): %.2f%% (10Y %.2f%%, RRB %.2f%%); "
      "BoC target is 2%%"
      % (panel.loc[END, "bei"], panel.loc[END, "y10"], panel.loc[END, "rrb"]))

# ------------------------------------------------------------------ smoothing
def ar1(s):
    y = s.dropna()
    X = sm.add_constant(y.shift(1).dropna())
    yy = y.loc[X.index]
    m = sm.OLS(yy, X).fit()
    return m.params.iloc[1], m.tvalues.iloc[1], m.rsquared


def sharpe(r, rf):
    ex = (r - rf).dropna()
    return np.sqrt(12) * ex.mean() / ex.std()


r_crea, r_sa, r_xre = panel["r_crea_nsa"], panel["r_crea_sa"], panel["r_xre"]
rho, rho_t, _ = ar1(r_crea)
rho_sa, rho_sa_t, _ = ar1(r_sa)
rho_xre, rho_xre_t, _ = ar1(r_xre)
# unsmooth with the full-sample rho (brief, slide 33)
r_u = (r_crea - rho * r_crea.shift(1)) / (1 - rho)
r_u_sa = (r_sa - rho_sa * r_sa.shift(1)) / (1 - rho_sa)
# rho before/after the CREA methodology revision (June 2022)
rho_pre, _, _ = ar1(r_crea.loc[:"2022-05-31"])
rho_post, _, _ = ar1(r_crea.loc["2022-06-30":])
smooth = pd.DataFrame([
    {"series": "CREA HPI reported (NSA)", "vol_%/yr": round(100 * r_crea.std() * np.sqrt(12), 2),
     "AR(1) rho": round(rho, 3), "rho t-stat": round(rho_t, 2),
     "Sharpe": round(sharpe(r_crea, panel["rf"]), 2),
     "corr w/ TSX": round(r_crea.corr(panel["r_xic"]), 2)},
    {"series": "CREA HPI unsmoothed", "vol_%/yr": round(100 * r_u.std() * np.sqrt(12), 2),
     "AR(1) rho": round(ar1(r_u)[0], 3), "rho t-stat": round(ar1(r_u)[1], 2),
     "Sharpe": round(sharpe(r_u, panel["rf"]), 2),
     "corr w/ TSX": round(r_u.corr(panel["r_xic"]), 2)},
    {"series": "CREA HPI reported (SA)", "vol_%/yr": round(100 * r_sa.std() * np.sqrt(12), 2),
     "AR(1) rho": round(rho_sa, 3), "rho t-stat": round(rho_sa_t, 2),
     "Sharpe": round(sharpe(r_sa, panel["rf"]), 2),
     "corr w/ TSX": round(r_sa.corr(panel["r_xic"]), 2)},
    {"series": "XRE (REIT ETF)", "vol_%/yr": round(100 * r_xre.std() * np.sqrt(12), 2),
     "AR(1) rho": round(rho_xre, 3), "rho t-stat": round(rho_xre_t, 2),
     "Sharpe": round(sharpe(r_xre, panel["rf"]), 2),
     "corr w/ TSX": round(r_xre.corr(panel["r_xic"]), 2)},
])
smooth.to_csv(f"{OUT}/table_smoothing.csv", index=False)
print("\n== smoothing ==\n", smooth.to_string(index=False))
print("rho pre-revision (to May 2022): %.3f; post-revision (from Jun 2022): %.3f"
      % (rho_pre, rho_post))
panel["r_crea_unsm"] = r_u

# ------------------------------------------------------------------ factor regressions
def factor_reg(y, label, spec):
    d = pd.DataFrame({"y": y, "mkt": panel["r_xic"] - panel["rf"],
                      "dy10": panel["d_y10"], "smb": panel["smb"],
                      "hml": panel["hml"]}).dropna()
    X = d[["mkt", "dy10"] + (["smb", "hml"] if spec == "ff" else [])]
    X = sm.add_constant(X)
    m = sm.OLS(d["y"], X).fit(cov_type="HAC", cov_kwds={"maxlags": 6})
    resid = m.resid
    te = resid.std() * np.sqrt(12)
    alpha_ann = m.params["const"] * 12 * 100
    return {"y": label, "spec": spec, "n": int(m.nobs),
            "alpha_%/yr": round(alpha_ann, 2),
            "alpha t (NW6)": round(m.tvalues["const"], 2),
            "beta_mkt": round(m.params["mkt"], 3),
            "beta_dy10 (per 1pp)": round(m.params["dy10"], 3),
            "beta_smb": round(m.params.get("smb", np.nan), 3),
            "beta_hml": round(m.params.get("hml", np.nan), 3),
            "R2": round(m.rsquared, 3),
            "TE_%/yr": round(100 * te, 2),
            "IR": round(alpha_ann / 100 / te, 2)}


fac_rows = []
for y, label in [(panel["r_xre"] - panel["rf"], "XRE excess"),
                 (panel["r_crea_unsm"] - panel["rf"], "CREA unsmoothed excess"),
                 (panel["r_crea_nsa"] - panel["rf"], "CREA reported excess")]:
    for spec in ["base", "ff"]:
        fac_rows.append(factor_reg(y, label, spec))
fac = pd.DataFrame(fac_rows)
fac.to_csv(f"{OUT}/table_factors.csv", index=False)
print("\n== factor regressions ==\n", fac.to_string(index=False))

# ------------------------------------------------------------------ life-cycle (SFS)
sfs = pd.read_csv("data/sfs_by_age.csv")
AGE_ORDER = ["Under 35 years", "35 to 44 years", "45 to 54 years",
             "55 to 64 years", "65 years and older"]


def sfs_val(year, age, item, stat):
    m = (sfs["year"] == year) & (sfs["age"] == age) & (sfs["item"] == item) \
        & (sfs["stat"] == stat)
    v = sfs.loc[m, "value"]
    return float(v.iloc[0]) if len(v) else np.nan


lc_rows = []
for year in [1999, 2005, 2012, 2016, 2019, 2023]:
    for age in AGE_ORDER + ["All ages"]:
        pv = sfs_val(year, age, "Principal residence", "Median value for those holding asset or debt")
        pm = sfs_val(year, age, "Mortgage on principal residence", "Median value for those holding asset or debt")
        ph = sfs_val(year, age, "Principal residence", "Percentage holding asset or debt")
        mh = sfs_val(year, age, "Mortgage on principal residence", "Percentage holding asset or debt")
        nw = sfs_val(year, age, "Net worth (total assets less total debt)", "Median value for those holding asset or debt")
        lc_rows.append({"year": year, "age": age,
                        "pct_own_home": ph, "median_home_value": pv,
                        "pct_has_mortgage": mh, "median_mortgage": pm,
                        "median_housing_equity": pv - pm if pv == pv and pm == pm else np.nan,
                        "median_net_worth": nw})
lc = pd.DataFrame(lc_rows)
lc.to_csv(f"{OUT}/table_lifecycle.csv", index=False)
print("\n== life-cycle: median housing equity by age (2023 constant $) ==\n",
      lc[lc.year == 2023][["age", "pct_own_home", "median_home_value",
                           "pct_has_mortgage", "median_mortgage",
                           "median_housing_equity", "median_net_worth"]].to_string(index=False))
print("\nmedian housing equity, 65+ vs 55-64, by wave:")
print(lc[lc.age.isin(["55 to 64 years", "65 years and older"])]
      .pivot(index="year", columns="age", values="median_housing_equity")
      .round(0).to_string())

# retirement illustration for the representative 65+ homeowner (2023 SFS)
eq65 = lc[(lc.year == 2023) & (lc.age == "65 years and older")].iloc[0]
V65, M65 = eq65["median_home_value"], eq65["median_mortgage"]
E65 = eq65["median_housing_equity"]
ANNUITY_RATE = 0.068   # ~$570/mo per $100k at 65, 2026 insurer quotes ($540-600)
REVERSE_LTV65 = 0.36   # CHIP advance at 65 ~36% of value; max 55%
REVERSE_RATE = 0.0649  # CHIP 5-yr special, Oct 2026
freed_downsize = V65 - 0.60 * V65  # sell, buy a home worth 60% of the old one
rev_lump = REVERSE_LTV65 * V65
ret = pd.DataFrame([
    {"option": "Stay put (no action)", "cash_freed": 0,
     "income_$/yr": 0, "note": "housing equity stays locked; heirs keep the house"},
    {"option": "Downsize to 60% home, annuitize freed equity at 6.8%",
     "cash_freed": round(freed_downsize), "income_$/yr": round(freed_downsize * ANNUITY_RATE),
     "note": "income for life, but you move and give up the home"},
    {"option": "Downsize to 60% home, invest freed equity at 4% rule",
     "cash_freed": round(freed_downsize), "income_$/yr": round(freed_downsize * 0.04),
     "note": "keeps the capital; income is not guaranteed for life"},
    {"option": "Reverse mortgage (36% of value), annuitize lump sum at 6.8%",
     "cash_freed": round(rev_lump), "income_$/yr": round(rev_lump * ANNUITY_RATE),
     "note": "stay in the home; debt compounds at 6.49% and cuts the estate"},
])
ret.to_csv(f"{OUT}/table_retirement.csv", index=False)
rev_15y = rev_lump * (1 + REVERSE_RATE) ** 15
print("\n== retirement illustration (65+, 2023 SFS medians) ==")
print(f"median home ${V65:,.0f}, median mortgage ${M65:,.0f}, equity ${E65:,.0f}")
print(ret.to_string(index=False))
print(f"reverse-mortgage balance after 15y at 6.49%%: ${rev_15y:,.0f} "
      f"(on a ${rev_lump:,.0f} advance)")

# ------------------------------------------------------------------ human capital
earn_yoy = panel["yoy_awe"]
crea_yoy = panel["yoy_crea_nsa"]
xic_yoy = panel["yoy_xic"]
calg_yoy = panel["yoy_crea_calgary_nsa"]
wti_yoy = panel["yoy_wti"]
hc = pd.DataFrame([
    {"pair": "house-price growth vs labour-income growth (YoY)",
     "corr_full": round(crea_yoy.corr(earn_yoy), 2),
     "corr_2005-08": round(crea_yoy.loc[:"2008-12-31"].corr(earn_yoy.loc[:"2008-12-31"]), 2),
     "corr_2009-19": round(crea_yoy.loc["2009-01-31":"2019-12-31"].corr(earn_yoy.loc["2009-01-31":"2019-12-31"]), 2),
     "corr_2020-26": round(crea_yoy.loc["2020-01-31":].corr(earn_yoy.loc["2020-01-31":]), 2),
     "n": int(crea_yoy.notna().sum())},
    {"pair": "house-price growth vs TSX total return (YoY)",
     "corr_full": round(crea_yoy.corr(xic_yoy), 2),
     "corr_2005-08": round(crea_yoy.loc[:"2008-12-31"].corr(xic_yoy.loc[:"2008-12-31"]), 2),
     "corr_2009-19": round(crea_yoy.loc["2009-01-31":"2019-12-31"].corr(xic_yoy.loc["2009-01-31":"2019-12-31"]), 2),
     "corr_2020-26": round(crea_yoy.loc["2020-01-31":].corr(xic_yoy.loc["2020-01-31":]), 2),
     "n": int(crea_yoy.notna().sum())},
    {"pair": "Calgary house-price growth vs WTI oil (YoY)",
     "corr_full": round(calg_yoy.corr(wti_yoy), 2),
     "corr_2005-08": round(calg_yoy.loc[:"2008-12-31"].corr(wti_yoy.loc[:"2008-12-31"]), 2),
     "corr_2009-19": round(calg_yoy.loc["2009-01-31":"2019-12-31"].corr(wti_yoy.loc["2009-01-31":"2019-12-31"]), 2),
     "corr_2020-26": round(calg_yoy.loc["2020-01-31":].corr(wti_yoy.loc["2020-01-31":]), 2),
     "n": int(calg_yoy.notna().sum())},
])
hc.to_csv(f"{OUT}/table_humancap.csv", index=False)
print("\n== human capital correlations ==\n", hc.to_string(index=False))

# worked example, slide-47 style: are you a stock or a bond?
INC0, G_REAL, R_REAL, YEARS = 90000, 0.01, 0.03, 35
hc_pv = sum(INC0 * (1 + G_REAL) ** t / (1 + R_REAL) ** t for t in range(YEARS))
FIN, HOUSE, MORT = 100000, 650000, 520000
print("\n== human-capital example (age 30, income $90k, 35y to retirement) ==")
print(f"human capital (PV of labour income, 1% real growth, 3% real discount): ${hc_pv:,.0f}")
print(f"financial wealth ${FIN:,}, house ${HOUSE:,} with ${MORT:,} mortgage "
      f"(equity ${HOUSE - MORT:,})")
print(f"total wealth incl. HC: ${hc_pv + FIN + HOUSE - MORT:,.0f}; "
      f"HC is {100 * hc_pv / (hc_pv + FIN + HOUSE - MORT):.0f}% of it")
print("bond-like HC (income uncorrelated with equities): financial wealth "
      "should sit mostly in equities; the house is a separate, concentrated, "
      "levered bet on the local economy.")
print("stock-like HC (Calgary oil worker, income corr ~0.5 with the TSX): "
      "HC already behaves like ~$%.0f of equity; financial wealth should "
      "tilt to bonds/GICs and the household should not stretch on the house."
      % (0.5 * hc_pv))

# ------------------------------------------------------------------ leverage
def pmt(balance, annual_rate, n_months):
    r = annual_rate / 12.0
    return balance * r / (1 - (1 + r) ** (-n_months))


def simulate_leverage(ltv, amort_years=25, rent_yield=RENT_NET, premium=0.0,
                      reset_years=5, price=None):
    """Buy at the Jan-2005 CREA benchmark price; 5y rate resets at mort5y.
    price: optional price path (default: the reported benchmark). Pass an
    unsmoothed price path to see leverage without the smoothing flattery.
    Returns a DataFrame with monthly levered/unlevered returns."""
    P = crea["crea_benchmark"].loc[START:END] if price is None else price
    mort_rate = boc["mort5y"].loc[START:END] / 100.0
    n = len(P)
    bal = np.zeros(n)
    pay = np.zeros(n)
    intr = np.zeros(n)
    bal[0] = P.iloc[0] * ltv * (1 + premium)
    eq0 = P.iloc[0] - bal[0]
    remaining = amort_years * 12
    rate = mort_rate.iloc[0]
    a = pmt(bal[0], rate, remaining)
    for i in range(n):
        if i > 0 and i % (reset_years * 12) == 0 and remaining > 0:
            rate = mort_rate.iloc[i]
            a = pmt(bal[i - 1], rate, remaining)
        pay[i] = a if remaining > 0 else 0.0
        intr[i] = bal[i - 1] * mort_rate.iloc[i] / 12.0 if i > 0 else bal[0] * rate / 12.0
        if i > 0:
            princ = pay[i] - intr[i]
            bal[i] = max(bal[i - 1] - princ, 0.0)
            remaining -= 1
        else:
            bal[i] = bal[0]
    eq = P.values - bal
    dP = np.concatenate([[0.0], np.diff(P.values)])
    rent = rent_yield / 12.0 * P.values
    r_lev = (dP + rent - intr) / np.concatenate([[eq0], eq[:-1]])
    r_unlev = dP / np.concatenate([[P.values[0]], P.values[:-1]]) + rent_yield / 12.0
    out = pd.DataFrame({"price": P.values, "balance": bal, "equity": eq,
                        "payment": pay, "interest": intr,
                        "r_levered": r_lev, "r_unlevered": r_unlev},
                       index=P.index)
    return out.iloc[1:]


def lev_stats(sim, label):
    ex_l = sim["r_levered"] - panel.loc[sim.index, "rf"]
    ex_u = sim["r_unlevered"] - panel.loc[sim.index, "rf"]
    cum_l = (1 + sim["r_levered"]).prod()
    cum_u = (1 + sim["r_unlevered"]).prod()
    eq = sim["equity"]
    dd = (eq / eq.cummax() - 1).min()
    return {"case": label, "n": len(sim),
            "final_house_$": round(sim["price"].iloc[-1]),
            "final_equity_$": round(eq.iloc[-1]),
            "final_balance_$": round(sim["balance"].iloc[-1]),
            "lev_CAGR_%/yr": round(100 * (cum_l ** (12 / len(sim)) - 1), 2),
            "unlev_CAGR_%/yr": round(100 * (cum_u ** (12 / len(sim)) - 1), 2),
            "lev_vol_%/yr": round(100 * sim["r_levered"].std() * np.sqrt(12), 2),
            "unlev_vol_%/yr": round(100 * sim["r_unlevered"].std() * np.sqrt(12), 2),
            "lev_Sharpe": round(np.sqrt(12) * ex_l.mean() / ex_l.std(), 2),
            "unlev_Sharpe": round(np.sqrt(12) * ex_u.mean() / ex_u.std(), 2),
            "max_equity_drawdown_%": round(100 * dd, 1),
            "first_payment_$/mo": round(sim["payment"].iloc[0])}


sim_base = simulate_leverage(0.80)
sim_min = simulate_leverage(0.95, premium=0.04)  # 5% down + 4% CMHC premium
sim_r15 = simulate_leverage(0.80, rent_yield=0.015)
sim_r35 = simulate_leverage(0.80, rent_yield=0.035)
# honest check: same homeowner on the UNSMOOTHED price path (no smoothing flattery)
r_u_full = panel["r_crea_unsm"].fillna(0.0)  # first month has no return
P_u = crea.loc[START, "crea_benchmark"] * np.exp(r_u_full.cumsum())
sim_unsm = simulate_leverage(0.80, price=P_u)
lev = pd.DataFrame([lev_stats(sim_base, "20% down, 25y amort, rent 2.5%"),
                    lev_stats(sim_min, "5% down + CMHC 4%, 25y amort, rent 2.5%"),
                    lev_stats(sim_r15, "20% down, rent 1.5%"),
                    lev_stats(sim_r35, "20% down, rent 3.5%"),
                    lev_stats(sim_unsm, "20% down, UNSMOOTHED prices")])
lev.to_csv(f"{OUT}/table_leverage.csv", index=False)
print("\n== leverage (buy Jan 2005 at CREA benchmark $%.0f) =="
      % crea.loc[START, "crea_benchmark"])
print(lev.to_string(index=False))
xre_sharpe = sharpe(panel["r_xre"], panel["rf"])
print("XRE Sharpe for comparison: %.2f" % xre_sharpe)
sim_base.to_csv(f"{OUT}/leverage_sim_base.csv")
sim_min.to_csv(f"{OUT}/leverage_sim_mindown.csv")

# ------------------------------------------------------------------ sensitivities
def hedge_corr_yoy(asset_lvl, infl_lvl):
    a = np.log(asset_lvl).diff(12)
    b = np.log(infl_lvl).diff(12)
    m = a.notna() & b.notna()
    return round(a[m].corr(b[m]), 2)


sens = pd.DataFrame([
    {"variation": "Sample: 2021-23 inflation surge (vs full 2005-26)",
     "hedge corr (y/y)": hedge_corr_yoy(panel.loc["2021-01-31":"2023-12-31", "crea_nsa"],
                                        panel.loc["2021-01-31":"2023-12-31", "cpi_all"]),
     "unsmoothed vol %/yr": None, "XRE alpha %/yr": None,
     "levered Sharpe": None,
     "verdict": "hedge corr full-sample %.2f; surge-period value shown" %
                hedge_corr_yoy(panel["crea_nsa"], panel["cpi_all"])},
    {"variation": "Index: Toronto CREA (vs national)",
     "hedge corr (y/y)": hedge_corr_yoy(panel["crea_toronto_nsa"], panel["cpi_all"]),
     "unsmoothed vol %/yr": round(100 * ((panel["r_crea_toronto_nsa"] - ar1(panel["r_crea_toronto_nsa"])[0] * panel["r_crea_toronto_nsa"].shift(1)) / (1 - ar1(panel["r_crea_toronto_nsa"])[0])).std() * np.sqrt(12), 2),
     "XRE alpha %/yr": None, "levered Sharpe": None,
     "verdict": "Toronto is more volatile than the national index"},
    {"variation": "Frequency: quarterly (vs monthly)",
     "hedge corr (y/y)": round(np.log(panel["crea_nsa"].resample("QE").last()).diff(4)
                               .corr(np.log(panel["cpi_all"].resample("QE").last()).diff(4)), 2),
     "unsmoothed vol %/yr": None, "XRE alpha %/yr": None,
     "levered Sharpe": None, "verdict": "quarterly aggregation smooths both series"},
    {"variation": "Inflation: core CPI ex food+energy (vs headline)",
     "hedge corr (y/y)": round(panel["yoy_crea_nsa"].corr(panel["yoy_cpi_exfe"]), 2),
     "unsmoothed vol %/yr": None, "XRE alpha %/yr": None,
     "levered Sharpe": None, "verdict": "core is smoother; correlation is the test"},
    {"variation": "Unsmoothing rho - 0.1",
     "hedge corr (y/y)": None,
     "unsmoothed vol %/yr": round(100 * ((panel["r_crea_nsa"] - (rho - 0.1) * panel["r_crea_nsa"].shift(1)) / (1 - (rho - 0.1))).std() * np.sqrt(12), 2),
     "XRE alpha %/yr": None, "levered Sharpe": None,
     "verdict": "lower rho -> less unsmoothing -> lower vol"},
    {"variation": "Unsmoothing rho + 0.1",
     "hedge corr (y/y)": None,
     "unsmoothed vol %/yr": round(100 * ((panel["r_crea_nsa"] - (rho + 0.1) * panel["r_crea_nsa"].shift(1)) / (1 - (rho + 0.1))).std() * np.sqrt(12), 2),
     "XRE alpha %/yr": None, "levered Sharpe": None,
     "verdict": "higher rho -> more unsmoothing -> higher vol"},
    {"variation": "Leverage: 5% down (vs 20% down)",
     "hedge corr (y/y)": None, "unsmoothed vol %/yr": None,
     "XRE alpha %/yr": None,
     "levered Sharpe": lev.loc[1, "lev_Sharpe"],
     "verdict": "min-down Sharpe %.2f vs base %.2f" % (lev.loc[1, "lev_Sharpe"], lev.loc[0, "lev_Sharpe"])},
])
sens.to_csv(f"{OUT}/table_sensitivity.csv", index=False)
print("\n== sensitivities ==\n", sens.to_string(index=False))

# ------------------------------------------------------------------ figures
plt.rcParams.update({"font.size": 9, "axes.grid": True, "grid.alpha": 0.3})

fig, ax = plt.subplots(figsize=(8, 3.6))
ax.plot(panel.index, 100 * panel["yoy_crea_nsa"], label="CREA HPI, YoY %")
ax.plot(panel.index, 100 * panel["yoy_cpi_all"], label="CPI inflation, YoY %")
ax.axvspan(pd.Timestamp("2021-01-31"), pd.Timestamp("2023-12-31"),
           color="orange", alpha=0.15, label="2021-23 inflation surge")
ax.set_ylabel("% per year")
ax.set_title("House prices vs inflation: the hedge is slow, the surge was fast")
ax.legend(loc="upper left", fontsize=8)
fig.tight_layout()
fig.savefig(f"{OUT}/fig_hedge.png", dpi=150)
plt.close(fig)

fig, axs = plt.subplots(2, 1, figsize=(8, 5), sharex=True)
axs[0].plot(panel.index, 100 * panel["r_crea_nsa"], label="CREA reported", lw=0.7)
axs[0].plot(panel.index, 100 * panel["r_crea_unsm"], label="CREA unsmoothed", lw=0.7, alpha=0.8)
axs[0].set_ylabel("monthly return %")
axs[0].set_title("Reported vs unsmoothed monthly returns")
axs[0].legend(fontsize=8)
for s, lab in [(panel["r_crea_nsa"], "CREA reported"),
               (panel["r_crea_unsm"], "CREA unsmoothed"),
               (panel["r_xre"], "XRE")]:
    axs[1].plot(s.rolling(24).std().index, 100 * s.rolling(24).std() * np.sqrt(12), label=lab, lw=1)
axs[1].set_ylabel("24m rolling vol, %/yr")
axs[1].legend(fontsize=8)
fig.tight_layout()
fig.savefig(f"{OUT}/fig_smoothing.png", dpi=150)
plt.close(fig)

lc23 = lc[lc.year == 2023].set_index("age").loc[AGE_ORDER]
lc99 = lc[lc.year == 1999].set_index("age").loc[AGE_ORDER]
fig, ax = plt.subplots(figsize=(8, 3.8))
x = np.arange(len(AGE_ORDER))
w = 0.38
ax.bar(x - w / 2, lc23["median_housing_equity"] / 1000, w, label="2023")
ax.bar(x + w / 2, lc99["median_housing_equity"] / 1000, w, label="1999")
ax.set_xticks(x)
ax.set_xticklabels(["<35", "35-44", "45-54", "55-64", "65+"], fontsize=9)
ax.set_ylabel("median housing equity, $000 (2023 dollars)")
ax.set_title("Housing equity by age: it does not fall after 65")
ax.legend(fontsize=8)
fig.tight_layout()
fig.savefig(f"{OUT}/fig_lifecycle.png", dpi=150)
plt.close(fig)

fig, ax = plt.subplots(figsize=(8, 3.8))
for s, lab in [(sim_base["r_levered"], "Levered homeowner (80% LTV)"),
               (sim_base["r_unlevered"], "Unlevered house (price + rent)"),
               (panel["r_xre"].loc[sim_base.index], "XRE")]:
    ax.plot(s.index, (1 + s).cumprod(), label=lab)
ax.set_yscale("log")
ax.set_ylabel("$1 invested, Jan 2005 (log scale)")
ax.set_title("Leverage: the homeowner's equity ride, 2005-2026")
ax.legend(fontsize=8)
fig.tight_layout()
fig.savefig(f"{OUT}/fig_leverage.png", dpi=150)
plt.close(fig)
print("\nFIGURES + TABLES WRITTEN")
