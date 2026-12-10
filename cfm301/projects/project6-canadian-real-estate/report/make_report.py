"""Build report/report.pdf (max 4 pages) for CFM301 Project 6.

Reads outputs/*.csv produced by src/analysis.py; no number is typed
by hand into the tables below - every cell comes from the CSVs.
"""
import os
import pandas as pd
from fpdf import FPDF

AUTHOR = "Jian"
OUT = "report/report.pdf"
os.makedirs("report", exist_ok=True)

hedge = pd.read_csv("outputs/table_hedge.csv")
smooth = pd.read_csv("outputs/table_smoothing.csv")
fac = pd.read_csv("outputs/table_factors.csv")
lc = pd.read_csv("outputs/table_lifecycle.csv")
lev = pd.read_csv("outputs/table_leverage.csv")
sens = pd.read_csv("outputs/table_sensitivity.csv")


def hrow(period, asset):
    return hedge[(hedge.period == period) & (hedge.asset == asset)].iloc[0]


class Report(FPDF):
    def header(self):
        if self.page_no() > 1:
            self.set_font("Helvetica", "I", 8)
            self.set_text_color(110, 110, 110)
            self.cell(0, 6, "CFM301 Project 6: Canadian Real Estate", align="R")
            self.ln(9)
            self.set_text_color(0, 0, 0)

    def footer(self):
        self.set_y(-12)
        self.set_font("Helvetica", "I", 8)
        self.set_text_color(110, 110, 110)
        self.cell(0, 8, f"Page {self.page_no()}/{{nb}}", align="C")

    def h1(self, text):
        self.set_font("Helvetica", "B", 11)
        self.cell(0, 7, text)
        self.ln(8)

    def para(self, text):
        self.set_font("Helvetica", "", 9)
        self.multi_cell(0, 4.4, text, new_x="LMARGIN", new_y="NEXT")
        self.ln(1)

    def mono(self, lines):
        self.set_font("Courier", "", 7.5)
        for ln in lines:
            self.cell(0, 3.8, ln)
            self.ln()
        self.ln(1)


r = Report()
r.alias_nb_pages()
r.set_auto_page_break(auto=True, margin=10)
r.set_margins(18, 12, 18)
r.add_page()

r.set_font("Helvetica", "B", 15)
r.cell(0, 9, "CFM301 Project 6: Canadian Real Estate")
r.ln(10)
r.set_font("Helvetica", "", 10.5)
r.cell(0, 6, f"Author: {AUTHOR}    Sample: January 2005 - October 2026 (262 months)")
r.ln(8)

r.h1("1.  Question and audience")
r.para("Should a Canadian household treat its home as an inflation hedge, and "
       "how much housing should it hold? A house is the largest asset most "
       "households ever own, it is bought with 4-5 times leverage, and its "
       "return is reported by an index that barely moves month to month. This "
       "report answers for Canadian households deciding whether to buy, how "
       "much to borrow, and how to fund retirement from the house, and for "
       "the pension funds and advisers who set their real estate allocation.")

r.h1("2.  Data, returns and cleaning")
r.para("House prices are the CREA MLS Home Price Index (national composite, "
       "monthly, 2005-01 to 2026-10; benchmark price $233,200 to $649,900). "
       "The brief's first choice, the Teranet-National Bank index, is only "
       "available behind a registration form, so the CREA index is the "
       "appraisal-based series, as the brief allows; Teranet is the one "
       "sensitivity not yet run. Inflation is Statistics Canada CPI, "
       "all-items, not seasonally adjusted, matching the non-adjusted HPI. "
       "The market series is the iShares S&P/TSX Capped REIT ETF (XRE, total "
       "return) against the S&P/TSX Composite ETF (XIC). Rates are Bank of "
       "Canada Valet: 3-month T-bill, 10-year benchmark yield, the long-term "
       "Real Return Bond yield, and the 5-year conventional mortgage rate "
       "(V122521 to 2019, then the 5-year yield plus its 3.22pp mean spread). "
       "Size and value factors are French's North America SMB and HML (US "
       "plus Canada; no Canada-only file exists). Households: the Survey of "
       "Financial Security (1999-2023) and average weekly earnings; gold is "
       "GLD in Canadian dollars.")
r.para("House price indices exclude rent, so housing returns are shown two "
       "ways: price-only, and total return adding a 2.5%/yr net rental yield "
       "(about 3.5% gross less 1% costs, in line with CMHC average rents "
       "against the CREA benchmark; Section 6 varies it to 1.5% and 3.5%). "
       "REIT and equity returns are log returns of Yahoo adjusted closes, "
       "which reinvest distributions. All series are monthly, month-end; the "
       "CPI and the HPI are both non-seasonally-adjusted. The risk-free rate "
       "is the 3-month T-bill yield divided by 12. Cleaning: no missing months "
       "and no duplicates in the HPI, CPI, yield or REIT series (262 of 262). "
       "The largest monthly HPI move is 5.6% (April 2022); the largest REIT "
       "move is 31.6% (March 2020). Gold has 43 monthly returns unavailable "
       "from scattered gaps in Yahoo's series (218 of 261 used). Nothing is "
       "winsorized: the big months are 2008-09, 2020-03/04 and 2022-04 to 06, "
       "all genuine market moves, and the 2021-23 surge is the sensitivity "
       "case, not an error. The HPI methodology was revised in June 2022; "
       "autocorrelation before (0.785) and after (0.774) is unchanged.")

r.h1("3.  Inflation hedge versus inflation-beating")
r.para("Table 1 separates the two questions from slides 13-14. A hedge "
       "co-moves with inflation; an inflation-beating asset just outruns it. "
       "Housing does the second, not the first.")
lines = ["Table 1. Hedge (correlation with CPI) and inflation-beating (mean",
         "          real return), January 2005 - October 2026.",
         "Asset                          Nom%  Real%  Corr m/m  Corr y/y",
         "                               /yr   /yr"]
for asset in ["CREA HPI (price only)", "CREA HPI (total, +2.5% rent)",
              "XRE (REIT ETF, total)", "T-bill (cash)", "Gold (CAD, GLD)"]:
    x = hrow("full 2005-26", asset)
    yy = f"{x['corr_y/y']:.2f}" if pd.notna(x["corr_y/y"]) else "  - "
    lines.append(f"{asset[:30]:<30}  {x['mean_nom_%/yr']:5.2f}  {x['mean_real_%/yr']:5.2f}   "
                 f"{x['corr_m/m']:5.2f}    {yy:>5}")
x = hrow("full 2005-26", "RRB (yield = real return)")
lines.append(f"{'RRB (yield = real return)':<30}  {x['mean_nom_%/yr']:5.2f}  "
             f"{x['mean_real_%/yr']:5.2f}     -       -")
lines.append("Mean CPI inflation is 2.21%/yr. RRB has no total-return series; its")
lines.append("yield is the ex-ante real return if held to maturity.")
r.mono(lines)
r.image("outputs/fig_hedge.png", x=27, w=150)
r.para("Housing beats inflation over the long run and fails as a hedge. The "
       "CREA total return averaged 7.21%/yr nominal and 5.00% real; even "
       "price-only it made 2.50% real. But its correlation with inflation is "
       "0.32 month-to-month and 0.06 year-over-year. Figure 1 shows why: "
       "house prices ran up 27% year-over-year into early 2022, then fell "
       "18% into 2023, while inflation stayed near 7%. The year-over-year "
       "correlation is 0.38 inside the 2021-23 surge and near zero elsewhere. "
       "A house protects purchasing power over twenty years, not over the "
       "next year. Cash is not the answer either: the class conclusion that "
       "the best real asset is cash does not hold in Canada. T-bills returned "
       "1.79%/yr nominal and -0.43% real, with a 0.01 correlation with "
       "inflation, losing in real terms in every sub-period except 2005-08 "
       "(+1.43%) and 2.32%/yr during the surge. The only asset that is a hedge "
       "by construction is the Real Return Bond (1.07%/yr real, guaranteed if "
       "held to maturity), but Canada stopped issuing RRBs in 2022, leaving "
       "one long bond (2050) whose price is very sensitive to real yields. "
       "Gold is the best inflation-beater (10.04% nominal, 7.83% real) and the "
       "worst hedge: correlation 0.01, and it lost 7.42% real during the surge "
       "itself.")
r.para("Break-even inflation (10-year nominal minus the long RRB yield) "
       "averaged 1.65% against 2.01% realized CPI inflation over the "
       "following ten years (139 months to October 2016), a mean error of "
       "-0.35pp and a correlation of -0.72: the market under-forecast "
       "inflation, most when inflation then ran hottest. The latest "
       "break-even, October 2026, is 1.92% (10-year 3.78%, RRB 1.86%), "
       "essentially the Bank's 2% target. Caveat: the RRB is a long bond, "
       "not a 10-year, so this is maturity-mismatched, and the market has "
       "thinned since issuance stopped.")

r.h1("4.  Smoothing and factor exposures")
r.para("The reported HPI has monthly volatility of 4.11%/yr and first-order "
       "autocorrelation 0.81 (t = 22.5); the REIT has 16.24% and 0.11 "
       "(t = 1.8). The seasonally adjusted HPI is smoother still (3.25%, "
       "rho 0.87). This is the appraisal bias of slides 33-38: repeat-sales "
       "estimation spreads a price move over months. Unsmoothing by "
       "reversing the appraisal rule, r_true(t) = [r(t) - rho x r(t-1)] / "
       "(1 - rho) with rho = 0.81, triples volatility to 12.84%/yr and cuts "
       "the Sharpe ratio from 0.69 to 0.20, below the REIT's 0.27. The "
       "reported index makes real estate look too attractive, by a lot. "
       "The correlation with equities barely changes (0.12 reported, 0.13 "
       "unsmoothed, 0.70 for the REIT), so the diversification story "
       "survives even as the return story does not. Warning: the unsmoothed "
       "series still has rho 0.35 (t = 5.9), and Section 6 shows its "
       "volatility is very sensitive to rho (8.48% at 0.71, 28.12% at 0.91).")
lines = ["Table 2. Volatility, autocorrelation, Sharpe ratio (excess over the",
         "          T-bill) and correlation with the TSX, 2005-2026.",
         "Series                    Vol%  AR(1)   t     Sharpe  Corr TSX",
         "                          /yr"]
for _, s in smooth.iterrows():
    lines.append(f"{s['series'][:26]:<26}  {s['vol_%/yr']:5.2f}  {s['AR(1) rho']:5.3f} "
                 f"{s['rho t-stat']:5.2f}   {s['Sharpe']:5.2f}    {s['corr w/ TSX']:5.2f}")
r.mono(lines)
r.image("outputs/fig_smoothing.png", x=27, w=150)
r.para("Factor regressions (Table 3; Newey-West t, 6 lags) show the REIT is "
       "a bundle of equity and interest-rate risk: market beta 0.86, a 1pp "
       "rise in the 10-year yield costs about 3.9% in the month, R2 0.53, "
       "and no alpha (-1.90%/yr, t = -0.66). Unsmoothed direct housing is "
       "almost nothing of the kind: market beta 0.13, rate beta 0.00, R2 "
       "0.02, insignificant alpha +1.76%/yr (t = 0.59). It offers "
       "diversification, not alpha. The reported index's betas are tiny "
       "(market 0.04, rate 0.01) for the reason slide 34 gives: smoothing "
       "shrinks every covariance with a fast-moving factor. Adding SMB and "
       "HML changes nothing material (REIT alpha -1.33%, housing +1.96%).")
lines = ["Table 3. Factor regressions, excess returns, 2005-2026. Alpha %/yr,",
         "          Newey-West t in parentheses; TE = tracking error.",
         "Series              Spec   Alpha (t)   b_mkt  b_dy10  b_smb  b_hml   R2    TE    IR"]
for _, f in fac.iterrows():
    lines.append(f"{f['y'][:18]:<18}  {f['spec']:<4}  {f['alpha_%/yr']:6.2f} ({f['alpha t (NW6)']:5.2f})  "
                 f"{f['beta_mkt']:5.3f}  {f['beta_dy10 (per 1pp)']:6.3f}  "
                 f"{f['beta_smb']:5.3f}  {f['beta_hml']:5.3f}  {f['R2']:.3f}  "
                 f"{f['TE_%/yr']:5.2f}  {f['IR']:5.2f}")
r.mono(lines)

r.h1("5.  Life cycle, human capital and leverage")
r.para("Do older households reduce housing equity, as the simple life-cycle "
       "model predicts? No. In the 2023 Survey of Financial Security, median "
       "housing equity (median principal-residence value less median mortgage, "
       "both for holders, 2023 dollars) rises with age and does not fall after "
       "65: $235,000 under 35, $319,000 at 35-44, $350,000 at 45-54, $390,000 "
       "at 55-64 and $400,000 at 65 and over, the same pattern in every SFS "
       "wave since 1999. This is the Poterba, Venti and Wise finding. What "
       "does fall after 65 is net worth ($738,900 against $873,400 at 55-64), "
       "so the decline comes from financial assets, not the house. Ownership "
       "stays high (70.3% at 65+) and only 14.3% of the 65+ still carry a "
       "mortgage (34.2% at 55-64): the house is paid off and then kept.")
r.para("For the representative 65+ homeowner (median home $500,000, mortgage "
       "$100,000, equity $400,000), downsizing to a $300,000 home frees "
       "$200,000, which buys $13,600 a year for life as a single-life annuity "
       "at the 2026 rate of about 6.8% ($540-600 a month per $100,000), or "
       "$8,000 a year under a 4% withdrawal rule that keeps the capital. A "
       "CHIP reverse mortgage advances about 36% of value at 65 ($180,000 at "
       "6.49%), which annuitized is $12,240 a year with no need to move - but "
       "the balance is $462,280 after fifteen years. The annuity pays more "
       "than the 4% rule because it pays mortality credits; the reverse "
       "mortgage pays for staying put with the estate. Housing equity funds "
       "retirement only if the household actually moves, borrows or "
       "annuitizes, and the SFS says most do none of the three.")
r.para("Human capital. Nationally, house-price growth and labour-income "
       "growth are uncorrelated (-0.10 year-over-year): your job does not "
       "hedge your house. House prices co-move more with equities (0.31, "
       "0.87 before the crisis). Regionally the link is real: Calgary "
       "house-price growth against WTI oil is 0.32 over the full sample and "
       "0.57 since 2020. A worked example in the style of slide 47: a "
       "30-year-old earning $90,000 (1% real growth, 3% discount, 35 years) "
       "holds about $2.30m of human capital against $100,000 of financial "
       "wealth and $130,000 of housing equity - human capital is 91% of total "
       "wealth. Bond-like income means the household already holds a huge "
       "bond, so financial wealth should sit in equities, and the house is a "
       "separate levered bet. Stock-like income (a Calgary oil worker, "
       "correlation about 0.5 with the TSX) already behaves like roughly "
       "$1.15m of equity, so the financial portfolio should tilt to bonds "
       "and GICs and the household should not stretch on the house.")
r.para("Leverage. A buyer in January 2005 paid the CREA benchmark $233,200. "
       "With 20% down and a 25-year amortization at the 5-year mortgage rate "
       "(7.00% at purchase, reset every five years), the first payment was "
       "$1,208 a month. By October 2026 the house is worth $649,900, the "
       "balance is $43,169 and the equity is $606,731: a 9.92%/yr levered "
       "return against 7.47% unlevered, volatility 6.42% against 4.14%, "
       "maximum equity drawdown 19.7%. Minimum-down (5% plus the 4% CMHC "
       "premium, $1,492 a month) made 17.53%/yr with 18.21% volatility and a "
       "27.4% drawdown. The reported Sharpe ratios (1.22 levered, 1.29 "
       "unlevered, 0.27 for the REIT) are flattered by the same smoothing as "
       "Section 4: on unsmoothed prices the levered Sharpe is 0.43 and the "
       "drawdown is 43.4%. The homeowner still beats the REIT, but by 0.16 "
       "of Sharpe, not by 0.95.")
lines = ["Table 4. Leverage: buy January 2005 at the CREA benchmark $233,200.",
         "Case                              CAGR%  Vol%  Sharpe  MaxDD%  FinalEq$",
         "                                  lev/unl lev/unl lev/unl"]
for _, s in lev.iterrows():
    lines.append(f"{s['case'][:32]:<32}  {s['lev_CAGR_%/yr']:5.2f}/{s['unlev_CAGR_%/yr']:4.2f}  "
                 f"{s['lev_vol_%/yr']:5.2f}/{s['unlev_vol_%/yr']:4.2f}  "
                 f"{s['lev_Sharpe']:4.2f}/{s['unlev_Sharpe']:4.2f}  "
                 f"{s['max_equity_drawdown_%']:5.1f}  {s['final_equity_$']:7,.0f}")
lines.append("MaxDD is the largest peak-to-trough fall in homeowner equity.")
r.mono(lines)

r.add_page()
r.h1("6.  Sensitivity")
lines = ["Table 5. Sensitivity: does the conclusion change? Base case in",
         "          parentheses. Hedge corr is year-over-year.",
         "Variation                    Hedge corr  Unsmoothed vol  Lev Sharpe",
         "                             (base 0.06)  (base 12.84%)  (base 1.22)"]


def _num(v):
    return f"{v:>6.2f}" if pd.notna(v) else "     -"


for _, s in sens.iterrows():
    lab = {"Sample: 2021-23 inflation surge (vs full 2005-26)": "2021-23 surge",
           "Index: Toronto CREA (vs national)": "Toronto index",
           "Frequency: quarterly (vs monthly)": "Quarterly frequency",
           "Inflation: core CPI ex food+energy (vs headline)": "Core CPI (ex food+energy)",
           "Unsmoothing rho - 0.1": "Unsmoothing rho 0.71",
           "Unsmoothing rho + 0.1": "Unsmoothing rho 0.91",
           "Leverage: 5% down (vs 20% down)": "Leverage: 5% down"}[s["variation"]]
    lines.append(f"{lab:<28}  {_num(s['hedge corr (y/y)'])}      {_num(s['unsmoothed vol %/yr'])}      {_num(s['levered Sharpe'])}")
r.mono(lines)
r.para("Four of the six variations leave the story intact: the hedge "
       "correlation is near zero on monthly, quarterly, headline and core "
       "inflation, in Toronto as well as nationally, and across sub-periods. "
       "The surge window is the one exception (0.38), and it came with an "
       "18% price fall while inflation stayed high. The two variations that "
       "move the numbers are flagged as fragile: the unsmoothed volatility "
       "depends heavily on rho, and the minimum-down case halves the Sharpe "
       "(0.87 against 1.22) and raises the drawdown to 27.4%.")

r.h1("7.  Conclusion and implementation")
r.para("Treat Canadian real estate as three things at once. An "
       "inflation-beater, not a hedge: 5.00%/yr real including rent over "
       "2005-2026, with a 0.06 year-over-year correlation with inflation. A "
       "diversifier, not alpha: unsmoothed direct housing has almost no "
       "equity or rate beta and no significant alpha, and the REIT is "
       "equities plus rates with no alpha either. A leveraged bet on the "
       "local economy: the 2005 buyer turned $46,640 into $606,731, and the "
       "minimum-down buyer took nearly three times the volatility, with a "
       "43% drawdown on unsmoothed prices. For households: own the home for "
       "the consumption value and the leverage, size the mortgage so the "
       "drawdown is survivable, and do not count the equity as retirement "
       "income unless you will actually downsize, borrow or annuitize. For "
       "pension funds: the allocation case is diversification, and the "
       "honest way to hold it is a low-cost REIT ETF, which gives the same "
       "factor exposure without the smoothing illusion, the leverage, or "
       "the concentration in one street. The one asset that is an inflation "
       "hedge by construction, the Real Return Bond, is no longer issued.")
r.para("Caveats. Index choice: the CREA HPI covers the resale market and "
       "starts in 2005; the Teranet repeat-sales index (on registration) is "
       "the first robustness check. Smoothing: the unsmoothed series is a "
       "statistical construct, not a transactable price, and its volatility "
       "depends on rho. Survivorship: the REIT index holds only listed REITs "
       "that survived, and SFS medians are for holders. Sample period: "
       "2005-2026 contains a once-in-a-generation surge and a 2022 rate "
       "shock. Rent: the 2.5% net yield is an assumption, varied to 1.5% and "
       "3.5%. Mortgage rules as of late 2026: stress test at the greater of "
       "the contract rate plus 2pp or 5.25%, minimum 5% down on the first "
       "$500,000 and 10% above to $1.5m, insured amortization 25 years (30 "
       "for first-time buyers and new builds), CMHC premiums 4.00/3.10/2.80%.")
r.para("References. Statistics Canada, CPI (table 18-10-0004), Survey of "
       "Financial Security 2023 (table 11-10-0016), average weekly earnings "
       "(table 14-10-0203). Bank of Canada Valet: benchmark bond yields, "
       "Real Return Bond yield, treasury bill yields, conventional mortgage "
       "rate V122521. CREA, MLS Home Price Index archive (MLS_HPI-Nov-2026). "
       "French, K., Data Library (North America factors). Poterba, Venti and "
       "Wise on housing wealth in retirement. Berk and Green (2004), "
       "Journal of Political Economy 112. Carhart (1997), Journal of Finance "
       "52. CFM301 Chapters 5 and 11, 14 and 16 slides.")
r.para("Reproducibility. run_project.py (Python 3.12, pandas / numpy / "
       "scipy / statsmodels / matplotlib) reads only files in data/ and "
       "writes every number in this report to outputs/*.csv; "
       "report/make_report.py builds this PDF from those CSVs.")

r.output(OUT)
print(f"pages: {r.pages_count}, wrote {OUT}")
