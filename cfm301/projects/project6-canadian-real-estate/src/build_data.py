"""Project 6: build trimmed analysis datasets from raw downloads.

Raw sources (all in data/raw/, see README for URLs and access dates):
- crea_hpi.zip : CREA MLS HPI monthly workbooks, SA + NSA, 2005-01..2026-10.
  National composite (AGGREGATE), Greater Toronto, Calgary.
- yahoo_XRE.csv / yahoo_XIC.csv : Yahoo Finance adjusted closes (total
  return), monthly. XRE = S&P/TSX Capped REIT ETF, XIC = S&P/TSX Capped
  Composite ETF. yahoo_GC_gold.csv (gold futures, USD) + yahoo_CAD_cadusd.csv
  (USD/CAD) -> gold in CAD.
- boc_*.csv : Bank of Canada Valet observations: 10Y + 5Y benchmark yields
  (daily), long-term RRB yield (daily), 3M T-bill (weekly, Wednesdays),
  5Y conventional mortgage rate V122521 (monthly, ends 2019-09).
- ff_na3.zip : Kenneth French North America 3 factors, monthly, PERCENT
  units (divide by 100). Mkt-RF / SMB / HML cover US + Canada; RF is the
  US 1-month T-bill, so the Canadian risk-free rate comes from the BoC
  3M T-bill instead.
- statcan_18100004.zip : CPI, monthly NSA, All-items + All-items ex food/energy.
- statcan_11100016.zip : Survey of Financial Security, 1999/2005/2012/2016/
  2019/2023, principal residence + mortgage by age group (2023 constant $).
- statcan_14100203.zip : average weekly earnings, industrial aggregate,
  monthly, seasonally adjusted.
- statcan_18100205.zip : StatCan New Housing Price Index, Canada, monthly.

Outputs (data/*.csv, trimmed to what run_project.py uses):
- crea_hpi_monthly.csv, crea_calgary_monthly.csv, reit_tsx_monthly.csv,
  gold_cad_monthly.csv, boc_yields_monthly.csv, ff_na_monthly.csv,
  cpi_monthly.csv, earnings_monthly.csv, sfs_by_age.csv, nhpi_monthly.csv

Mortgage rate after 2019-09: V122521 was discontinued. Extended as
5Y GoC yield + the mean spread over the overlap (computed here and
printed); the extension is flagged in the output file.
"""
import io
import zipfile

import numpy as np
import pandas as pd

RAW = "data/raw"


def read_boc(path):
    """BoC Valet observations CSV: header rows, then date,value from line 10."""
    df = pd.read_csv(path, skiprows=8, header=0)
    df.columns = ["date", "value"]
    df["date"] = pd.to_datetime(df["date"])
    df["value"] = pd.to_numeric(df["value"], errors="coerce")
    return df.set_index("date")["value"].dropna()


def month_end(s):
    """Last observation of each calendar month, Timestamp month-end index."""
    out = s.groupby(s.index.to_period("M")).last()
    out.index = out.index.to_timestamp("M")
    return out.sort_index()


# ------------------------------------------------------------- CREA HPI
import openpyxl

z = zipfile.ZipFile(f"{RAW}/crea_hpi.zip")
frames = {}
for fname, label in [("Not Seasonally Adjusted (M).xlsx", "nsa"),
                     ("Seasonally Adjusted (M).xlsx", "sa")]:
    wb = openpyxl.load_workbook(io.BytesIO(z.read(fname)), read_only=True, data_only=True)
    for sheet, col in [("AGGREGATE", f"crea_{label}"),
                       ("GREATER_TORONTO", f"crea_toronto_{label}"),
                       ("CALGARY", f"crea_calgary_{label}")]:
        ws = wb[sheet]
        rows = [(r[0], r[1], r[7]) for r in ws.iter_rows(values_only=True)
                if isinstance(r[0], pd.Timestamp) or hasattr(r[0], "year")]
        rows = [(d, v, b) for d, v, b in rows if v is not None]
        s = pd.Series({pd.Timestamp(d): float(v) for d, v, b in rows})
        s.index = s.index.to_period("M").to_timestamp("M")
        frames[col] = s.sort_index()
        if sheet == "AGGREGATE" and label == "nsa":
            bench = pd.Series({pd.Timestamp(d): float(b) for d, v, b in rows})
            bench.index = bench.index.to_period("M").to_timestamp("M")
            frames["crea_benchmark"] = bench.sort_index()
crea = pd.DataFrame(frames)
crea.to_csv("data/crea_hpi_monthly.csv")
calg = pd.DataFrame({"crea_calgary_nsa": frames["crea_calgary_nsa"]})
calg.to_csv("data/crea_calgary_monthly.csv")
print("CREA:", crea.index.min().date(), "->", crea.index.max().date(),
      "n =", len(crea), "| Toronto n =", frames["crea_toronto_nsa"].notna().sum(),
      "| Calgary n =", len(calg))

# ------------------------------------------------------------- Yahoo
def to_month_end(s):
    """Collapse to one observation per calendar month (last)."""
    s = s[~s.index.duplicated(keep="last")]
    s.index = s.index.to_period("M").to_timestamp("M")
    return s.groupby(s.index).last().sort_index()


xre = to_month_end(pd.read_csv(f"{RAW}/yahoo_XRE.csv", index_col=0, parse_dates=True)["adjclose"])
xic = to_month_end(pd.read_csv(f"{RAW}/yahoo_XIC.csv", index_col=0, parse_dates=True)["adjclose"])
gold_usd = to_month_end(pd.read_csv(f"{RAW}/yahoo_GLD.csv", index_col=0, parse_dates=True)["adjclose"])
cad = to_month_end(pd.read_csv(f"{RAW}/yahoo_CAD_cadusd.csv", index_col=0, parse_dates=True)["adjclose"])
reit = pd.DataFrame({"xre": xre, "xic": xic}).dropna()
reit.to_csv("data/reit_tsx_monthly.csv")
gold = pd.DataFrame({"gold_usd": gold_usd, "cadusd": cad}).dropna()
gold["gold_cad"] = gold["gold_usd"] * gold["cadusd"]
gold.to_csv("data/gold_cad_monthly.csv")
print("XRE/XIC:", reit.index.min().date(), "->", reit.index.max().date(), "n =", len(reit))
print("gold CAD:", gold.index.min().date(), "->", gold.index.max().date(), "n =", len(gold))
wti = to_month_end(pd.read_csv(f"{RAW}/yahoo_CL_wti.csv", index_col=0, parse_dates=True)["adjclose"])
wti = pd.DataFrame({"wti": wti})
wti.to_csv("data/wti_monthly.csv")
print("WTI:", wti.index.min().date(), "->", wti.index.max().date(), "n =", len(wti))

# ------------------------------------------------------------- BoC yields
y10 = month_end(read_boc(f"{RAW}/boc_BD.CDN.10YR.DQ.YLD.csv"))
y5 = month_end(read_boc(f"{RAW}/boc_BD.CDN.5YR.DQ.YLD.csv"))
rrb = month_end(read_boc(f"{RAW}/boc_BD.CDN.RRB.DQ.YLD.csv"))
tbill = month_end(read_boc(f"{RAW}/boc_V80691344.csv"))  # weekly Wednesdays
mort = read_boc(f"{RAW}/boc_V122521.csv")  # monthly, ends 2019-09
mort.index = mort.index.to_period("M").to_timestamp("M")
# extend the mortgage rate after 2019-09: 5Y yield + mean spread (monthly overlap)
ov = pd.concat([mort, y5], axis=1, join="inner").dropna()
spread = (ov.iloc[:, 0] - ov.iloc[:, 1]).mean()
print(f"mortgage spread over 5Y: mean {spread:.2f}pp, n = {len(ov)} months")
mort_ext = mort.copy()
tail = y5[y5.index > mort.index.max()] + spread
mort_ext = pd.concat([mort_ext, tail]).sort_index()
boc = pd.DataFrame({"y10": y10, "y5": y5, "rrb": rrb, "tbill3m": tbill,
                    "mort5y": mort_ext, "mort5y_observed": mort})
boc = boc.loc["2002-01-31":]
boc.to_csv("data/boc_yields_monthly.csv")
print("BoC:", boc.index.min().date(), "->", boc.index.max().date(), "n =", len(boc),
      "| mort5y observed to", mort.index.max().date())

# ------------------------------------------------------------- French NA factors (percent -> decimal)
zf = zipfile.ZipFile(f"{RAW}/ff_na3.zip")
txt = zf.read("North_America_3_Factors.csv").decode()
lines = [ln for ln in txt.splitlines() if ln[:6].isdigit()]
ff = pd.read_csv(io.StringIO("\n".join(lines)), header=None,
                 names=["yyyymm", "mkt_rf", "smb", "hml", "rf"])
ff["date"] = pd.to_datetime(ff["yyyymm"].astype(str), format="%Y%m") + pd.offsets.MonthEnd(0)
ff = ff.set_index("date")[["mkt_rf", "smb", "hml", "rf"]].replace(-99.99, np.nan) / 100.0
ff.to_csv("data/ff_na_monthly.csv")
print("FF NA:", ff.index.min().date(), "->", ff.index.max().date(), "n =", len(ff))

# ------------------------------------------------------------- StatCan helpers
def read_statcan(table, keep):
    """Stream a StatCan full-table CSV from its zip; keep rows matching keep()."""
    z = zipfile.ZipFile(f"{RAW}/statcan_{table}.zip")
    with z.open(f"{table}.csv") as f:
        r = pd.read_csv(f, chunksize=200000, low_memory=False)
        out = []
        for chunk in r:
            chunk.columns = [c.strip('"').strip('\ufeff"') for c in chunk.columns]
            m = keep(chunk)
            if m is not None and len(m):
                out.append(m)
    return pd.concat(out) if out else pd.DataFrame()


# ------------------------------------------------------------- CPI
cpi = read_statcan("18100004", lambda d: d[
    (d["GEO"] == "Canada")
    & (d["Products and product groups"].isin(["All-items", "All-items excluding food and energy"]))
])
cpi["date"] = pd.to_datetime(cpi["REF_DATE"]) + pd.offsets.MonthEnd(0)
cpi_w = cpi.pivot_table(index="date", columns="Products and product groups", values="VALUE")
cpi_w.columns = ["cpi_all" if c == "All-items" else "cpi_exfe" for c in cpi_w.columns]
cpi_w = cpi_w.sort_index()
cpi_w.to_csv("data/cpi_monthly.csv")
print("CPI:", cpi_w.index.min().date(), "->", cpi_w.index.max().date(), "n =", len(cpi_w),
      "| missing:", cpi_w.isna().sum().to_dict())

# ------------------------------------------------------------- SFS by age
sfs = read_statcan("11100016", lambda d: d[
    (d["GEO"] == "Canada")
    & (d["Economic family type"] == "Economic families and persons not in an economic family")
    & (d["Assets and debts"].isin(["Principal residence", "Mortgage on principal residence",
                                   "Total assets", "Total debt",
                                   "Net worth (total assets less total debt)"]))
])
sfs = sfs[["REF_DATE", "Assets and debts", "Age group", "Statistics", "VALUE"]]
sfs.columns = ["year", "item", "age", "stat", "value"]
sfs["year"] = sfs["year"].astype(int)
sfs.to_csv("data/sfs_by_age.csv", index=False)
print("SFS years:", sorted(sfs["year"].unique()), "| rows:", len(sfs))

# ------------------------------------------------------------- Earnings
earn = read_statcan("14100203", lambda d: d[
    (d["GEO"] == "Canada")
    & (d["Type of employees"] == "All employees")
    & (d["Overtime"] == "Including overtime")
    & (d["North American Industry Classification System (NAICS)"]
       == "Industrial aggregate excluding unclassified businesses [11-91N]")
])
earn["date"] = pd.to_datetime(earn["REF_DATE"]) + pd.offsets.MonthEnd(0)
earn = earn[["date", "VALUE"]].rename(columns={"VALUE": "awe"}).sort_values("date")
earn = earn.set_index("date")
earn.to_csv("data/earnings_monthly.csv")
print("Earnings:", earn.index.min().date(), "->", earn.index.max().date(), "n =", len(earn))

# ------------------------------------------------------------- NHPI
nhpi = read_statcan("18100205", lambda d: d[
    (d["GEO"] == "Canada")
    & (d["New housing price indexes"] == "Total (house and land)")
])
nhpi["date"] = pd.to_datetime(nhpi["REF_DATE"]) + pd.offsets.MonthEnd(0)
nhpi = nhpi[["date", "VALUE"]].rename(columns={"VALUE": "nhpi"}).sort_values("date")
nhpi = nhpi.set_index("date")
nhpi.to_csv("data/nhpi_monthly.csv")
print("NHPI:", nhpi.index.min().date(), "->", nhpi.index.max().date(), "n =", len(nhpi))
print("ALL DATA FILES WRITTEN")
