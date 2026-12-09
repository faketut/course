# CFM301 Project 6 — The Canadian Real Estate Market

Should a Canadian household treat its home as an inflation hedge, and
how much housing should it hold? Sample: January 2005 - October 2026
(262 months). Audiences: Canadian households deciding whether to buy,
how much to borrow, and how to fund retirement; and pension funds and
advisers setting a real-estate allocation.

## Headline results

- **Inflation-beater, not a hedge.** CREA HPI total return (price plus
  a 2.5%/yr net rental yield) averaged 7.21%/yr nominal, 5.00% real;
  price-only 4.71% nominal, 2.50% real. But the correlation with
  inflation is 0.32 month-to-month and 0.06 year-over-year. Prices ran
  up 27% year-over-year into early 2022, then fell 18% while inflation
  stayed near 7%.
- **Cash fails both tests in Canada.** T-bills returned 1.79%/yr
  nominal, -0.43% real, correlation 0.01 with inflation. The class
  conclusion that the best real asset is cash does not hold here.
- **The only true hedge is no longer issued.** The Real Return Bond
  yields 1.07%/yr real, guaranteed if held to maturity, but Canada
  stopped issuing RRBs in 2022. Gold is the best inflation-beater
  (10.04% nominal, 7.83% real) and the worst hedge (correlation 0.01;
  it lost 7.42% real during the 2021-23 surge).
- **Smoothing flatters housing.** Reported HPI volatility 4.11%/yr,
  AR(1) 0.814, Sharpe 0.69. Unsmoothed (AR(1) inversion): volatility
  12.84%/yr, Sharpe 0.20, below the REIT's 0.27. Diversification
  survives: correlation with the TSX stays 0.13, against 0.70 for the
  REIT. Break-even inflation (10-year nominal minus the long RRB yield)
  averaged 1.65% against 2.01% realized, a -0.35pp mean error and a
  -0.72 correlation: the market under-forecast inflation.
- **No alpha.** XRE excess alpha -1.90%/yr (t = -0.66), market beta
  0.857, R2 0.526. Unsmoothed direct housing alpha +1.76%/yr
  (t = 0.59), market beta 0.126, R2 0.017. Housing is diversification,
  not alpha.
- **Retirees do not spend the house.** In the 2023 Survey of Financial
  Security, median housing equity is $390,000 at 55-64 and $400,000 at
  65+; net worth falls instead ($873,400 to $738,900). Downsizing from
  a $500,000 home to $300,000 frees $200,000 ($13,600/yr for life at a
  6.8% annuity rate); a reverse mortgage at 36% gives $180,000
  ($12,240/yr) but the balance reaches $462,280 after 15 years at
  6.49%.
- **Leverage.** A January 2005 buyer at the CREA benchmark $233,200,
  20% down, 25-year amortization: equity $606,731 by October 2026,
  levered return 9.92%/yr vs 7.47% unlevered, max drawdown -19.7%.
  Minimum down (5% + 4% CMHC premium): 17.53%/yr with 18.21%
  volatility and a -27.4% drawdown. On unsmoothed prices the levered
  Sharpe is 0.43 (reported 1.22) and the drawdown -43.4%.
- **Human capital.** House-price growth and labour-income growth are
  uncorrelated (-0.10 year-over-year); Calgary house prices against
  WTI oil are 0.32 full-sample, 0.57 since 2020. A 30-year-old on
  $90,000 holds about $2.30m of human capital, 91% of total wealth.

See `report/report.pdf` (4 pages) for the full analysis and
`presentation/deck.pptx` (7 slides) for the 5-6 minute talk.

## Data

- **House prices**: CREA MLS Home Price Index, national composite,
  monthly, non-seasonally adjusted (benchmark $233,200 in Jan 2005 to
  $649,900 in Oct 2026), from the CREA archive `MLS_HPI-Nov-2026.zip`.
  Toronto and Calgary series are in the same file.
- **Inflation**: Statistics Canada CPI, all-items, non-seasonally
  adjusted, table 18-10-0004. Core CPI (ex food and energy) is the
  sensitivity.
- **Rates**: Bank of Canada Valet — 3-month T-bill yield, 10-year and
  5-year benchmark yields, long-term RRB yield, and the 5-year
  conventional mortgage rate V122521 (to Sep 2019, then the 5-year
  yield plus its 3.22pp mean spread).
- **Market**: Yahoo Finance adjusted closes — XRE (S&P/TSX Capped REIT
  ETF), XIC (S&P/TSX Composite ETF), GLD in CAD for gold, CL=F for
  WTI. Gold has 43 monthly returns unavailable from scattered gaps in
  Yahoo's series (218 of 261 used).
- **Factors**: Ken French North America SMB and HML (US plus Canada;
  no Canada-only file is published). This file is in **percent units**
  and is divided by 100 in `src/build_data.py` — the opposite of the
  Project 2/5 factor files, which are already in decimals.
- **Households**: Statistics Canada Survey of Financial Security,
  table 11-10-0016 (waves 1999-2023, 2023 dollars), and average weekly
  earnings, table 14-10-0203. New Housing Price Index, table 18-10-0205,
  was pulled as a cross-check.

### Teranet status

The brief's first-choice index, Teranet-National Bank HPI, is **not
directly downloadable**: `housepriceindex.ca` offers the Composite 11
history only behind a registration form (name, email, company, terms).
No direct CSV/XLSX link exists on the public site (checked
2026-12-08). CREA is used as the primary appraisal-based index, as the
brief allows. If the Teranet file is obtained later, drop it into
`data/raw/`, add a loader in `src/build_data.py` (its pre-Sep 2022
published variation is 3-month smoothed; from Sep 2022 it is raw),
and re-run: the hedge, smoothing and sensitivity tables regenerate.
Toronto CREA is already run as a geography sensitivity (hedge
correlation -0.03, unsmoothed volatility 12.84%/yr).

## Method (one paragraph)

Housing returns are shown price-only and as total return adding a
2.5%/yr net rental yield (about 3.5% gross less 1% costs; varied to
1.5% and 3.5%). REIT and equity returns are log returns of adjusted
closes. Nothing is winsorized: the big months (2008-09, 2020-03/04,
2022-04 to 06) are genuine market moves, and the 2021-23 surge is the
sensitivity case. Unsmoothing inverts the AR(1) appraisal rule,
r_true(t) = [r(t) - rho x r(t-1)] / (1 - rho) with rho = 0.814.
Factor regressions are Newey-West (6 lags) on TSX excess return and
the monthly change in the 10-year yield, plus SMB and HML in the
extended spec. The leverage simulation buys at the January 2005
benchmark price, resets the mortgage rate every five years at the
prevailing 5-year rate, and reports the levered economic return
(change in price + net rent - mortgage interest) / beginning equity.
Sensitivities: surge sample, Toronto index, quarterly frequency, core
CPI, unsmoothing rho +/- 0.1, minimum-down leverage.

## How to run

```bash
python3 -m venv .venv && .venv/bin/pip install pandas numpy scipy statsmodels matplotlib fpdf2 python-pptx
.venv/bin/python run_project.py                     # -> outputs/*.csv + figs, report/report.pdf (4pp), presentation/deck.pptx (7 slides)
.venv/bin/python run_project.py --rebuild-data     # also re-runs src/build_data.py from data/raw/ (needs the raw downloads)
```

The default run works offline on the trimmed files in `data/`; no
internet, no WRDS login. `src/build_data.py` is provenance only: it
reads the raw downloads in `data/raw/` (359 MB, not committed) and
writes the trimmed `data/*.csv` files that are committed.

## Files

- `run_project.py` — submission pipeline (analysis -> report -> deck)
- `src/build_data.py` — raw downloads -> trimmed `data/*.csv` (provenance)
- `src/analysis.py` — panel, hedge, break-even, smoothing, factors,
  life cycle, human capital, leverage, sensitivities
- `data/` — trimmed data only (11 CSVs); `data/raw/` is not committed
- `outputs/` — 10 tables + 4 figures + 2 leverage simulations
- `report/` — `make_report.py`, `report.pdf` (4 pages, verified rendered)
- `presentation/` — `make_deck.py`, `deck.pptx` (7 slides, verified rendered)
