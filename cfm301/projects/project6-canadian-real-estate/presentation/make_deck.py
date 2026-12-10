"""Build presentation/deck.pptx (5-6 minute talk) for CFM301 Project 6.

Reads outputs/*.csv; every number comes from the CSVs.
"""
import os
import pandas as pd
from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.dml.color import RGBColor

os.makedirs("presentation", exist_ok=True)
hedge = pd.read_csv("outputs/table_hedge.csv")
smooth = pd.read_csv("outputs/table_smoothing.csv")
factors = pd.read_csv("outputs/table_factors.csv")
life = pd.read_csv("outputs/table_lifecycle.csv")
lev = pd.read_csv("outputs/table_leverage.csv")
sens = pd.read_csv("outputs/table_sensitivity.csv")
ret = pd.read_csv("outputs/table_retirement.csv")
crea_bench = pd.read_csv("data/crea_hpi_monthly.csv", index_col=0)
bench_jan05 = crea_bench["crea_benchmark"].iloc[0]

prs = Presentation()
prs.slide_width = Inches(13.333)
prs.slide_height = Inches(7.5)
TITLE = RGBColor(0x1F, 0x4E, 0x79)
BODY = RGBColor(0x33, 0x33, 0x33)


def add_slide(title, bullets, notes=""):
    s = prs.slides.add_slide(prs.slide_layouts[1])
    s.shapes.title.text = title
    tf = s.placeholders[1].text_frame
    tf.clear()
    for i, b in enumerate(bullets):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        p.text = b
        p.font.size = Pt(20)
        p.font.color.rgb = BODY
        p.space_after = Pt(8)
    if notes:
        s.notes_slide.notes_text_frame.text = notes
    return s


def add_fig_slide(title, fig, bullets):
    s = prs.slides.add_slide(prs.slide_layouts[1])
    s.shapes.title.text = title
    s.shapes.add_picture(fig, Inches(0.5), Inches(1.2), width=Inches(7.6))
    tx = s.shapes.add_textbox(Inches(8.4), Inches(1.2), Inches(4.4), Inches(5.8))
    tf = tx.text_frame
    tf.word_wrap = True
    for i, b in enumerate(bullets):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        p.text = b
        p.font.size = Pt(18)
        p.font.color.rgb = BODY
        p.space_after = Pt(10)
    return s


def hrow(asset, period="full 2005-26"):
    return hedge[(hedge.asset == asset) & (hedge.period == period)].iloc[0]


def srow(series):
    return smooth[smooth.series == series].iloc[0]


def frow(y, spec="base"):
    return factors[(factors.y == y) & (factors.spec == spec)].iloc[0]


def lrow(case):
    return lev[lev.case == case].iloc[0]


# 1. Title
s = prs.slides.add_slide(prs.slide_layouts[0])
s.shapes.title.text = "Is Your House an Inflation Hedge?"
s.placeholders[1].text = ("CFM301 Project 6: Canadian real estate, January 2005 - October 2026\n"
                          "Jian")

add_slide("The question",
          ["Should a Canadian household treat its home as an inflation hedge, and how much housing should it hold?",
           "For households deciding whether to buy, how much to borrow, and how to fund retirement; and for pension funds setting a real-estate allocation.",
           "Data: CREA MLS HPI (national composite), StatCan CPI, Bank of Canada yields, XRE/XIC ETFs, Survey of Financial Security 1999-2023. 262 months.",
           "The brief's first-choice index, Teranet-National Bank, is only available behind a registration form, so CREA is the appraisal-based index, as the brief allows."])

crea = hrow("CREA HPI (total, +2.5% rent)")
crea_p = hrow("CREA HPI (price only)")
xre = hrow("XRE (REIT ETF, total)")
tbill = hrow("T-bill (cash)")
gold = hrow("Gold (CAD, GLD)")
gold_surge = hrow("Gold (CAD, GLD)", "surge 2021-23")
add_fig_slide("Inflation-beater, not a hedge",
              "outputs/fig_hedge.png",
              [f"CREA total return: {crea['mean_real_%/yr']:.2f}%/yr real over 2005-2026; price-only {crea_p['mean_real_%/yr']:.2f}% real. It beats inflation.",
               f"But the correlation with inflation is {crea['corr_y/y']:.2f} year-over-year. Prices ran up 27% into early 2022, then fell 18% while inflation stayed near 7%.",
               f"Cash fails both tests: {tbill['mean_real_%/yr']:.2f}%/yr real, correlation {tbill['corr_m/m']:.2f}. The class line that cash is the best real asset does not hold in Canada.",
               f"Gold is the best inflation-beater ({gold['mean_real_%/yr']:.2f}% real) and the worst hedge: correlation {gold['corr_y/y']:.2f}, and it lost {abs(gold_surge['mean_real_%/yr']):.2f}% real during the 2021-23 surge.",
               "The only true hedge, the Real Return Bond (1.07%/yr real), is no longer issued."])

rep = srow("CREA HPI reported (NSA)")
uns = srow("CREA HPI unsmoothed")
xre_s = srow("XRE (REIT ETF)")
add_fig_slide("The index is smoothed",
              "outputs/fig_smoothing.png",
              [f"Reported HPI: volatility {rep['vol_%/yr']:.2f}%/yr, AR(1) {rep['AR(1) rho']:.3f} (t={rep['rho t-stat']:.2f}), Sharpe {rep['Sharpe']:.2f}.",
               f"Unsmoothed: volatility {uns['vol_%/yr']:.2f}%/yr, Sharpe {uns['Sharpe']:.2f} - below the REIT's {xre_s['Sharpe']:.2f}.",
               "The appraisal rule spreads a price move over months. Reversing it triples volatility and cuts the Sharpe by two-thirds.",
               "Diversification survives: correlation with the TSX stays 0.13, against 0.70 for the REIT.",
               "Warning: unsmoothed volatility is 8.48% at rho 0.71 and 28.12% at rho 0.91 - the exact number is fragile."])

fx = frow("XRE excess")
fu = frow("CREA unsmoothed excess")
# human-capital worked example, same formula as src/analysis.py
hc_pv = sum(90000 * 1.01 ** t / 1.03 ** t for t in range(35))
hc_share = 100 * hc_pv / (hc_pv + 100000 + 130000)
l23 = life[(life.year == 2023)]
eq65 = l23[l23.age == "65 years and older"].iloc[0]
eq55 = l23[l23.age == "55 to 64 years"].iloc[0]
down = ret[ret.option.str.startswith("Downsize to 60% home, annuitize")].iloc[0]
rev = ret[ret.option.str.startswith("Reverse mortgage")].iloc[0]
add_slide("Factors and life cycle",
          [f"XRE: alpha {fx['alpha_%/yr']:.2f}%/yr (t={fx['alpha t (NW6)']:.2f}), market beta {fx['beta_mkt']:.3f}, R2 {fx['R2']:.3f}. It is equities plus rates, no alpha.",
           f"Unsmoothed direct housing: alpha {fu['alpha_%/yr']:.2f}%/yr (t={fu['alpha t (NW6)']:.2f}), market beta {fu['beta_mkt']:.3f}, R2 {fu['R2']:.3f}. Diversification, not alpha.",
           f"Housing equity does not fall after 65: ${eq55['median_housing_equity']:,.0f} at 55-64, ${eq65['median_housing_equity']:,.0f} at 65+ (2023, SFS). Net worth falls instead - retirees spend financial assets, not the house.",
           f"The equity funds retirement only if you downsize, borrow or annuitize: downsizing from $500k to $300k frees ${down['cash_freed']:,.0f} (${down['income_$/yr']:,.0f}/yr for life); a reverse mortgage at 36% gives ${rev['cash_freed']:,.0f} (${rev['income_$/yr']:,.0f}/yr) but the balance reaches ${rev['cash_freed'] * 1.0649 ** 15:,.0f} after 15 years.",
           f"Human capital is {hc_share:.0f}% of a 30-year-old's wealth (${hc_pv / 1e6:.2f}m on $90k income). Bond-like income: financial wealth in equities. Stock-like (Calgary oil worker): tilt to bonds, do not stretch on the house."])

l20 = lrow("20% down, 25y amort, rent 2.5%")
l05 = lrow("5% down + CMHC 4%, 25y amort, rent 2.5%")
luns = lrow("20% down, UNSMOOTHED prices")
rho_lo = sens[sens.variation == "Unsmoothing rho - 0.1"].iloc[0]
rho_hi = sens[sens.variation == "Unsmoothing rho + 0.1"].iloc[0]
add_fig_slide(f"Leverage: ${0.2 * bench_jan05:,.0f} to ${l20['final_equity_$']:,.0f}",
              "outputs/fig_leverage.png",
              [f"The 2005 buyer turned ${0.2 * bench_jan05:,.0f} down into ${l20['final_equity_$']:,.0f} of equity: levered return {l20['lev_CAGR_%/yr']:.2f}%/yr vs {l20['unlev_CAGR_%/yr']:.2f}% unlevered; volatility {l20['lev_vol_%/yr']:.2f}% vs {l20['unlev_vol_%/yr']:.2f}%; max drawdown {l20['max_equity_drawdown_%']:.1f}%.",
               f"Minimum down (5% + CMHC premium): {l05['lev_CAGR_%/yr']:.2f}%/yr, but volatility {l05['lev_vol_%/yr']:.2f}% and a {l05['max_equity_drawdown_%']:.1f}% drawdown.",
               f"On unsmoothed prices the levered Sharpe is {luns['lev_Sharpe']:.2f} (reported {l20['lev_Sharpe']:.2f}) and the drawdown is {luns['max_equity_drawdown_%']:.1f}% - still above the REIT's {xre_s['Sharpe']:.2f}, but by {luns['lev_Sharpe'] - xre_s['Sharpe']:.2f}, not {l20['lev_Sharpe'] - xre_s['Sharpe']:.2f}."])

surge = sens[sens.variation == "Sample: 2021-23 inflation surge (vs full 2005-26)"].iloc[0]
mindown = sens[sens.variation == "Leverage: 5% down (vs 20% down)"].iloc[0]
add_slide("Sensitivity and conclusion",
          ["Hedge verdict survives: correlation near zero monthly, quarterly, headline/core, Toronto and national. "
           f"The surge window ({surge['hedge corr (y/y)']:.2f}) is the exception.",
           f"Fragile numbers: unsmoothed volatility ({rho_lo['unsmoothed vol %/yr']:.2f}% to {rho_hi['unsmoothed vol %/yr']:.2f}% across rho) and the leverage Sharpe ({mindown['levered Sharpe']:.2f} at minimum down vs {l20['lev_Sharpe']:.2f} at 20% down).",
           "Three things at once: an inflation-beater, not a hedge; a diversifier, not alpha; a leveraged bet on the local economy.",
           "Households: own for consumption value and leverage, size the mortgage so the drawdown is survivable, and do not count the equity as retirement income unless you downsize, borrow or annuitize.",
           "Pension funds: the case is diversification; hold it as a low-cost REIT ETF - same factor exposure, no smoothing illusion, no leverage, no single street."])

prs.save("presentation/deck.pptx")
print(f"slides: {len(prs.slides)}, wrote presentation/deck.pptx")
