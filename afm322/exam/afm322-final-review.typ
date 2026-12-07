#set page(paper: "a4", margin: (x: 1.9cm, y: 2cm))
#set text(size: 10pt)
#set par(justify: true)
#set heading(numbering: none)
#let horizontalrule = line(length: 100%)

#align(center)[
  #text(20pt, weight: "bold")[AFM 322 — Final Exam Review]
  #linebreak()
  #text(14pt)[Modules 9–13]
]
#align(center)[#text(9.5pt, fill: gray)[Compiled from afm322-final-review.md · 6 Dec 2026 · Sources: github.com/faketut/course, afm322/docs/ and afm322/exam/ (origin main, commit 17ea77e)]]

#outline(title: "Contents")

== 0. Source map and scope
<source-map-and-scope>
#strong[Repo:] https:\/\/github.com/faketut/course/tree/main/afm322 ---
`afm322/docs/` and `afm322/exam/`, origin `main`, commit `17ea77e`.

#strong[Sources used (all already extracted to plain text; nothing
re-downloaded):]

#figure(
  align(center)[#table(
    columns: (50%, 50%),
    align: (auto,auto,),
    table.header([Section of this review], [Source file],),
    table.hline(),
    [Organizing spine (every guide
    bullet)], [`afm322/docs/final_guide.typ` --- Final Exam Study Guide,
    Modules 9--13 + overall tips],
    [Practice-final walkthrough
    (§9)], [`afm322/docs/AFM 322 Practice Final Exam KEY.pdf` (also in
    `afm322/exam/`; the two copies are byte-identical, md5
    `4ad17aea4bbb55175e873e0b949338c8`)],
    [Module
    9], [`afm322/docs/Module 9 - Problem Set Solutions - FRAs & SOFR Futures.pdf`],
    [Module
    10], [`afm322/docs/Module 10 - Problem Set Solutions - PVS.pdf` (PVS
    \= #strong[Plain Vanilla Swaps];, confirmed from the title page)],
    [Module
    11], [`afm322/docs/Module 11 - Problem Set Solutions - Swaptions.pdf`],
    [Module
    12], [`afm322/docs/Module 12 - Problem Set Solutions - Caps & Floors.pdf`],
    [Module
    13], [`afm322/docs/Module 13 - Problem Set Solutions - CDS.pdf`],
  )]
  , kind: table
  )

#strong[Scope.] The final covers #strong[Modules 9--13 only];, per the
study guide. Modules 1--8 were midterm material and are referenced here
only where the final builds on them (duration from Module 9 into Module
10 immunization; Black--Scholes from Module 7 into Black-76 in Modules
11--12; put--call parity from Module 5 into swaption parity in Module 11
and cap--floor parity in Module 12; the delivery option from Module 2
into CDS in Module 13).

#strong[What `afm322/exam/mid.pdf` is:] a Crowdmark return of the graded
#strong[midterm] (Fall 2026, score 78.9%, 94.7/120). It is midterm
material, not final material, and is excluded from this review except
for this line.

#strong[How numbers are quoted.] Every worked number in this document is
copied exactly as printed in the source. Nothing has been recomputed or
re-rounded. Where the PDF text extraction is garbled, that is flagged in
place rather than repaired by guessing. Where two sources disagree, both
values are reported and the disagreement is flagged (§11).

#strong[Question-type counts.] Module 9: 7 questions. Module 10: 6.
Module 11: 6. Module 12: 6. Module 13: 5. Practice final: 5 questions,
50 marks, 90 minutes suggested (70 answering + 20 checking). Total PSET
questions: 30.

=== Guide-coverage map
<guide-coverage-map>
#figure(
  align(center)[#table(
    columns: (50%, 50%),
    align: (auto,auto,),
    table.header([Guide bullet], [Covered in],),
    table.hline(),
    [M9: forward rates given zero-rates], [Practice Final Q2; M10 Q3
    (FRA-method check). #strong[Not] in the M9 PSET itself --- see §11],
    [M9: FRA payoffs and effective rates], [M9 Q1, Q2, Q4; PF Q1],
    [M9: arrears vs upfront settlement], [M9 Q1, Q2, Q4],
    [M9: duration, securities and balance sheet], [M9 Q6, Q7],
    [M10: comparative advantage, setting up a trade], [#strong[No
    dedicated question] --- see §11 (closest: M10 Q6)],
    [M10: par swap rate given zero-rates], [PF Q2; M11 Q5--Q6 (par rate
    from discount factors)],
    [M10: swap payoffs and valuation], [M10 Q1, Q2, Q3],
    [M10: bond method vs FRA method], [M10 Q3 (both, cross-checked)],
    [M10: swaps to immunize a balance sheet], [M10 Q5(d); M9 Q7(c)
    (STRIPS version)],
    [M11: swaption value at expiry and before expiry (Black-76)], [At
    expiry: M11 Q5, Q6, PF Q3(a). Before expiry: M11 Q3, Q4],
    [M11: swaptions → callable / puttable bonds], [M11 Q1, Q5--Q6
    (equivalence proofs); no standalone numeric construction --- see
    §11],
    [M12: cap/floor payoffs], [M12 Q2, Q4, Q5, Q6],
    [M12: valuing cap/floor (Black-76)], [Caplet: M12 Q1, PF Q4.
    Floorlet: formula only, no worked pricing --- see §11],
    [M12: setting up a collar], [M12 Q3 (theory), Q6 (worked)],
    [M13: CDS payoffs and cash flows], [M13 Q1, Q5; PF Q5],
    [M13: CDS pricing (spread ≈ yield − risk-free)], [M13 Q3 (theory +
    arbitrage argument)],
    [M13: cash vs physical settlement], [M13 Q1, Q2; PF Q5],
    [M13: CDX index payoffs and cash flows], [M13 Q5],
    [Overall tips: setup, not just calculation; contract specs;
    continuous vs discrete; zero/forward/swap links; flat curve], [§8
    and throughout; flat-curve implication in §8.4],
  )]
  , kind: table
  )

#horizontalrule

== 1. Module 9 --- FRAs & SOFR Futures, Duration
<module-9-fras-sofr-futures-duration>
=== 1.0 Conventions (read first --- every M9 formula is written from the LONG party's point of view)
<conventions-read-first-every-m9-formula-is-written-from-the-long-partys-point-of-view>
- #strong[Long FRA = pays fixed, receives floating.] A #strong[borrower]
  hedging rising rates is long; a #strong[lender] hedging falling rates
  is short. From the short side, reverse every sign.
- #strong[Arrears settlement] (at loan repayment):
  `(r_reference − r_FRA) × notional`.
- #strong[Upfront settlement] (at loan initiation):
  `(r_reference − r_FRA) ÷ (1 + r_reference) × notional`.
- Positive = long receives; negative = long pays. Upfront = arrears
  discounted back over the loan period at the realized rate. #strong[The
  upfront figure must always be smaller in magnitude than the arrears
  figure] --- if it is larger, you have an error.
- #strong[SOFR futures:] quoted as `100 − annualized rate`. One contract
  \= \$1m three-month deposit; #strong[1 bp = \$25] (\$1m × 0.0001 ×
  90/360); #strong[1 full index point = \$2,500];.

=== 1.1 FRA settlement, borrower, rates fall (M9 Q1)
<fra-settlement-borrower-rates-fall-m9-q1>
#strong[Setup.] Borrower hedges \$500,000 for one year at a 6% FRA rate.
On the borrowing date the actual rate is 5%.

- Arrears: `(0.05 − 0.06) × $500,000 = −$5,000` → pay \$5,000 at
  repayment.
- Upfront:
  `(0.05 − 0.06) ÷ (1 + 0.05) × $500,000 = −0.0095238 × $500,000 = −$4,761.905`
  → pay #strong[\$4,761.91] at initiation. Check:
  `−$5,000 ÷ 1.05 = −$4,761.905`.
- Hedge check: interest on the loan at 5% = −\$25,000; FRA settlement
  −\$5,000; total −\$30,000; effective rate \$30,000 ÷ \$500,000 =
  #strong[6.0%];.

#strong[Trap.] Discounting is "tailing the settlement": paying a year
early means the counterparty can invest the money at the prevailing 5%.
The upfront line is always flatter than the arrears line; the two cross
only at the FRA rate itself.

=== 1.2 FRA settlement, borrower, rates rise (M9 Q2)
<fra-settlement-borrower-rates-rise-m9-q2>
Same facts, actual rate 7.5%.

- Arrears: `(0.075 − 0.06) × $500,000 = +$7,500` → receive \$7,500 at
  repayment.
- Upfront:
  `(0.075 − 0.06) ÷ (1 + 0.075) × $500,000 = 0.0139535 × $500,000 = +$6,976.744`
  → receive #strong[\$6,976.74] at initiation. Check:
  `$7,500 ÷ 1.075 = $6,976.744`.
- Hedge check: interest −\$37,500 + FRA +\$7,500 = −\$30,000 →
  #strong[6.0%] again. The hedge works in both directions.

=== 1.3 SOFR futures hedge for a borrower --- rate, direction, contracts, settlement (M9 Q3)
<sofr-futures-hedge-for-a-borrower-rate-direction-contracts-settlement-m9-q3>
#strong[Setup.] September SOFR futures price 96.4. Borrow \$50m for
three months in September at SOFR.

- #block[
  #set enum(numbering: "(a)", start: 1)
  + Rate secured: annualized = 100 − 96.4 = #strong[3.6% p.a.];;
    quarterly = 3.6% ÷ 4 = #strong[0.9%];, equivalently (100 − 96.4) ÷
    400 = 0.9%.
  ]
- #block[
  #set enum(numbering: "(a)", start: 2)
  + Direction: borrower is hurt by #strong[rising] rates → futures price
    #strong[falls] → #strong[SHORT];.
  ]
- #block[
  #set enum(numbering: "(a)", start: 3)
  + Contracts: \$50,000,000 ÷ \$1,000,000 = #strong[50 contracts];.
  ]
- #block[
  #set enum(numbering: "(a)", start: 4)
  + If true three-month SOFR is 1% in September: settlement price = 100
    − 4 = 96.00 (the 1% is annualized × 4 = 4%). Move in your favour:
    96.4 − 96.0 = 0.40 points = 40 bp. Payoff:
    `0.40 × 100 × $25 × 50 = $50,000`.
  ]
- Hedge check: interest \$50m × 0.01 = −\$500,000; futures +\$50,000;
  net −\$450,000; effective quarterly rate \$450,000 ÷ \$50,000,000 =
  #strong[0.90%];.

#strong[Trap.] Keep the annualized rate (3.6%, used for the futures
price) and the period rate (0.9%, used for the interest) straight --- a
factor of four either way. The hedge is exact here only because 1 bp on
the loan (\$50m × 0.0001 × 90/360 = \$1,250) equals 50 contracts × \$25
\= \$1,250.

=== 1.4 FRA for a lender, both settlement dates, both rate outcomes (M9 Q4)
<fra-for-a-lender-both-settlement-dates-both-rate-outcomes-m9-q4>
#strong[Setup.] Lender invests \$100m for 150 days, starting 60 days
from today. FRA rate 2.5% over 150 days. Rates quoted are #strong[for
the 150-day period, not annualized] --- used directly, no day-count
scaling.

- Lender protects against #strong[falling] rates → #strong[SHORT] FRA.
  Formulas are written from the long side, so a positive result means
  the lender #strong[pays];.
- Rate 2.8%: arrears (day 210)
  `(0.028 − 0.025) × $100,000,000 = $300,000` pay; upfront (day 60)
  `(0.028 − 0.025) ÷ (1 + 0.028) × $100,000,000 = 0.00291829 × $100,000,000 = **$291,828.79**`
  pay. Check: `$300,000 ÷ 1.028 = $291,828.79`.
- Rate 2.2%: arrears `−$300,000` (receive \$300,000); upfront
  `(0.022 − 0.025) ÷ (1 + 0.022) × $100,000,000 = −0.00293542 × $100,000,000 = **−$293,542.07**`
  (receive \$293,542.07). Check: `−$300,000 ÷ 1.022 = −$293,542.07`.
- Hedge check: at 2.8%, earn \$2,800,000 − pay \$300,000 = \$2,500,000 =
  2.5%; at 2.2%, earn \$2,200,000 + receive \$300,000 = \$2,500,000 =
  2.5%.

#strong[Trap.] The arrears amounts are identical (\$300,000) in both
scenarios because both rates are 30 bp from the FRA rate --- but the
upfront amounts differ (\$291,828.79 vs \$293,542.07) because they are
discounted at different realized rates. The higher the rate, the more
the discounting shrinks the settlement.

=== 1.5 SOFR futures for a lender --- asset mismatch and basis risk (M9 Q5)
<sofr-futures-for-a-lender-asset-mismatch-and-basis-risk-m9-q5>
Same facts as Q4, but hedge with the three-month SOFR futures maturing
in 60 days, price 94 on day 0.

- #block[
  #set enum(numbering: "(a)", start: 1)
  + #strong[Issues: classic asset mismatch → basis risk.] The contract
    matures at the right time (60 days) but references a #strong[90-day]
    rate, not the 150-day rate that matters. The 90-day and 150-day
    rates are not perfectly correlated; the curve could steepen,
    flatten, or invert, and the hedge would fail to offset exactly.
  ]
- #block[
  #set enum(numbering: "(a)", start: 2)
  + Direction: lender hurt by #strong[falling] rates → futures price
    #strong[rises] → #strong[LONG];. (Opposite of Q3, where the borrower
    went short.)
  ]
- #block[
  #set enum(numbering: "(a)", start: 3)
  + Implied rate: annualized = 100 − 94 = #strong[6% p.a.];; for 90 days
    \= 6% ÷ 4 = #strong[1.5%];. Scaled to 150 days at the same
    annualized rate: 1.5% × 150 ÷ 90 = #strong[2.5% over 150 days] ---
    reproducing the Q4 FRA rate, but only because of the assumption that
    both maturities carry the same annualized rate.
  ]
- #block[
  #set enum(numbering: "(a)", start: 4)
  + Position: \$100,000,000 ÷ \$1,000,000 = #strong[100 contracts long];.
    Assumptions: (i) the annualized 90-day SOFR and the annualized
    150-day lending rate are the same; (ii) the two rates are perfectly
    correlated. Neither is likely to hold exactly.
  ]
- #strong[Refinement (duration-matching).] Notional matching leaves the
  hedge incomplete: 1 bp on the loan = \$100m × 0.0001 × 150/360 =
  #strong[\$4,167];, but 100 contracts gain only 100 × \$25 = \$2,500.
  Duration-matched: \$4,167 ÷ \$25 ≈ #strong[167 contracts];. In Q3 the
  loan and contract both covered 90 days, so notional match was also a
  duration match and the hedge worked exactly.

=== 1.6 Ranking durations without a yield (M9 Q6)
<ranking-durations-without-a-yield-m9-q6>
#strong[Setup.] Same yield-to-maturity for: five-year zero, nine-year
zero, five-year annuity, nine-year annuity. Rank lowest to highest
duration.

- Zero-coupon bond: single cash flow at maturity, so duration = maturity
  exactly. Five-year zero = 5 years; nine-year zero = 9 years.
- Annuity: PV-weighting puts less weight on later cash flows, so
  duration is strictly less than the simple average of payment dates.
  Five-year annuity \< (1+2+3+4+5) ÷ 5 = #strong[3 years];; nine-year
  annuity \< (1+2+3+4+5+6+7+8+9) ÷ 9 = #strong[5 years];.
- Ranking: #strong[five-year annuity (\< 3) \< nine-year annuity (\< 5)
  \< five-year zero (= 5) \< nine-year zero (= 9)];.
- Sanity check at 5% yield: five-year annuity 2.90 years; nine-year
  annuity 4.68 years. The critical comparison (nine-year annuity \< 5 =
  five-year zero) holds at #strong[any] interest rate, so no calculation
  is needed.
- Lesson: for a given maturity, spreading cash flows earlier always
  shortens duration; a coupon bond always has shorter duration than a
  zero of the same maturity.

=== 1.7 Balance-sheet duration and immunization --- Northland Bank (M9 Q7)
<balance-sheet-duration-and-immunization-northland-bank-m9-q7>
#strong[Setup.] Assets: cash \$50m (D=0), auto loans \$100m (D=2),
mortgages \$150m (D=7); total \$300m. Liabilities: chequing/savings
\$80m (D=0), GICs \$100m (D=2), long-term financing \$100m (D=10); total
\$280m. Equity \$20m.

- #block[
  #set enum(numbering: "(a)", start: 1)
  + Asset duration: D\_A = (50×0 + 100×2 + 150×7) ÷ 300 = 1,250 ÷ 300 =
    #strong[4.17 years];. Liability duration: D\_L = (80×0 + 100×2 +
    100×10) ÷ 280 = 1,200 ÷ 280 = #strong[4.29 years];. Equity duration:
    D\_E = (A×D\_A − L×D\_L) ÷ E = (1,250 − 1,200) ÷ 20 = 50 ÷ 20 =
    #strong[2.5 years];. A 0.12-year gap between D\_A and D\_L is
    amplified by thin equity (\$20m vs \$300m assets) into a 2.5-year
    equity duration.
  ]
- #block[
  #set enum(numbering: "(a)", start: 2)
  + After mortgage prepayments (mortgages \$150m → \$100m, cash \$50m →
    \$100m; total assets unchanged at \$300m): D\_A = (100×0 + 100×2 +
    100×7) ÷ 300 = 900 ÷ 300 = #strong[3.00 years];. D\_E = (900 −
    1,200) ÷ 20 = −300 ÷ 20 = #strong[−15 years];. A 1% fall in rates: %
    change = −D\_E × Δy ÷ (1+y) = −(−15) × (−0.01) ÷ 1.04 =
    #strong[−0.1442];, so equity falls ≈ #strong[14.4%] (roughly 15%
    before the (1+y) refinement). #emph[Note: the source uses ÷ 1.04
    without stating the yield y = 4% in the question stem as extracted
    --- see §11.]
  ]
- #block[
  #set enum(numbering: "(a)", start: 3)
  + Immunize: target A×D\_A = L×D\_L = 1,200. Gap = 1,200 − 900 = 300
    duration dollars. Buy \$X of 10-year STRIPS with cash: 10X = 300 →
    #strong[X = \$30 million];. Check: new D\_A = (70×0 + 100×2 + 100×7
    \+ 30×10) ÷ 300 = 1,200 ÷ 300 = 4.00 years; D\_E = (1,200 − 1,200) ÷
    20 = #strong[0 years];.
  ]
- #strong[What immunization does and does not do.] D\_E = 0 protects
  against #strong[small, parallel] shifts only. It does not protect
  against large moves (duration is linear, ignores convexity) or changes
  in curve shape. The position drifts as time passes and rates move, so
  it must be rebalanced --- the same issue as the Module 6 delta hedge.
  Module 10 shows the same immunization via a swap, avoiding tying up
  \$30m cash.
- #strong[Why negative duration is dangerous.] After prepayments the
  liabilities are much longer than the assets; when rates fall, long
  liabilities rise in value far more than short assets, and the
  difference comes out of equity. This is the mirror image of the
  classic savings-and-loan problem (short liabilities, long assets,
  losses when rates rose). Prepayments were not a management decision
  --- borrowers refinanced because it suited them. Prepayment risk means
  asset duration can shorten exactly when the bank least wants it to.

#horizontalrule

== 2. Module 10 --- Plain Vanilla Swaps (PVS), Duration-Based Hedging
<module-10-plain-vanilla-swaps-pvs-duration-based-hedging>
=== 2.0 Two methods, one answer
<two-methods-one-answer>
- #strong[FRA method:] treat the swap as a strip of FRAs. Net cash flow
  at each payment date, discount each, add up. Use when given
  #strong[forward rates];.
- #strong[Bond method:] treat the swap as long one bond and short
  another. Value each bond, take the difference. Use when given
  #strong[zero rates];. V (to the party receiving fixed) = B\_fixed −
  B\_floating; V (to the party paying fixed) = B\_floating − B\_fixed.
- #strong[Floating-leg shortcut:] immediately after a reset date a
  floating-rate bond is worth exactly #strong[par];. Between reset dates
  it is worth (par + next known coupon) discounted from the next payment
  date, so it can trade slightly above par.
- #strong[Rate note (source).] These questions were written when LIBOR
  was the benchmark. LIBOR ceased publication in 2023; the mechanics now
  run on SOFR, but the arithmetic is unchanged --- substitute SOFR
  wherever LIBOR appears.

=== 2.1 Swap valuation, FRA method --- first payment already fixed (M10 Q1)
<swap-valuation-fra-method-first-payment-already-fixed-m10-q1>
#strong[Setup.] Institution pays 3.6% p.a., receives three-month LIBOR,
notional \$100m, quarterly payments, remaining life 14 months.
Three-month forward LIBOR for all maturities 4% p.a. Three-month LIBOR
one month ago was 3.2% p.a. OIS rates for all maturities 3.8%
continuous. All other rates compounded quarterly.

- Payment dates: last reset was one month ago, so next payment in 2
  months, then every three months: #strong[2, 5, 8, 11, 14 months ---
  five payments];.
- Fixed leg paid: \$100m × 3.6% ÷ 4 = #strong[\$0.90m] every period.
- Floating leg received: first payment already fixed at 3.2% → \$100m ×
  3.2% ÷ 4 = #strong[\$0.80m];; later payments at forward 4% → \$100m ×
  4.0% ÷ 4 = #strong[\$1.00m];.
- Net and discount at OIS (discount factors e^(−0.038×t), t in years;
  e.g.~at 2 months t = 2/12 = 0.1667, e^(−0.038×0.1667) = 0.99369):

#figure(
  align(center)[#table(
    columns: 6,
    align: (auto,auto,auto,auto,auto,auto,),
    table.header([Months], [Float in], [Fixed out], [Net], [OIS
      factor], [PV],),
    table.hline(),
    [2], [\$0.80m], [(\$0.90m)], [(\$0.10m)], [0.99369], [(\$0.09937)],
    [5], [\$1.00m], [(\$0.90m)], [\$0.10m], [0.98429], [\$0.09843],
    [8], [\$1.00m], [(\$0.90m)], [\$0.10m], [0.97499], [\$0.09750],
    [11], [\$1.00m], [(\$0.90m)], [\$0.10m], [0.96577], [\$0.09658],
    [14], [\$1.00m], [(\$0.90m)], [\$0.10m], [0.95664], [\$0.09566],
    [#strong[Total];], [], [], [], [], [#strong[\$0.28880];],
  )]
  , kind: table
  )

- #strong[Value to the institution: +\$0.2888 million (≈ \$288,800).]
- #strong[Most common error.] Using 4% for all five periods (forgetting
  the first payment was already set at 3.2%) gives \$0.4881 million
  instead of \$0.2888 million. The swap is positive because the
  institution receives 4% and pays 3.6% in four of five periods; it
  loses in the first period only because that payment was fixed when
  rates were lower.

=== 2.2 Same structure, larger spread (M10 Q2)
<same-structure-larger-spread-m10-q2>
#strong[Setup.] Pay 10% p.a., receive three-month LIBOR, \$100m,
quarterly, 14 months remaining. Average bid/offer fixed rate currently
swapped for three-month LIBOR is 12% p.a. for all maturities.
Three-month LIBOR one month ago was 11.8% p.a. OIS 11.82% continuous.

- Fixed paid: \$100m × 10% ÷ 4 = #strong[\$2.50m] every period. First
  float: \$100m × 11.8% ÷ 4 = #strong[\$2.95m];. Later float: \$100m ×
  12% ÷ 4 = #strong[\$3.00m];.
- Net PVs: 2 months \$0.45m × 0.98049 = \$0.44122; 5 months \$0.50m ×
  0.95194 = \$0.47597; 8 months \$0.50m × 0.92423 = \$0.46211; 11 months
  \$0.50m × 0.89731 = \$0.44866; 14 months \$0.50m × 0.87119 =
  \$0.43559. #strong[Total \$2.26356m.]
- #strong[Value: +\$2.2636 million.] In Q1 the institution was ahead by
  40 bp a year; here by 200 bp, so the swap is worth much more (\$2.26m
  vs \$0.29m). Every net cash flow here is positive, including the
  first, because 11.8% was already above the 10% fixed rate.

=== 2.3 Swap valuation, bond method --- and FRA cross-check (M10 Q3)
<swap-valuation-bond-method-and-fra-cross-check-m10-q3>
#strong[Setup.] Pay six-month LIBOR, receive 10% (semi-annual
compounding), \$100m, semi-annual payments, remaining life 15 months.
LIBOR rates with continuous compounding: 7%, 6.5%, 6% for 3-month,
9-month, 15-month maturities. Six-month LIBOR was 7% three months ago.

- #strong[Bond method, fixed leg.] Institution receives fixed → long the
  fixed bond. Coupons: \$100m × 10% ÷ 2 = #strong[\$5m] at 0.25, 0.75,
  1.25 years, plus \$100m principal at 1.25 years. Discount factors
  e^(−rt): 0.25y e^(−0.070×0.25) = 0.9827; 0.75y e^(−0.065×0.75) =
  0.9524; 1.25y e^(−0.060×1.25) = 0.9277. B\_fixed = \$5(0.9827) +
  \$5(0.9524) + \$105(0.9277) = \$4.9133 + \$4.7621 + \$97.4131 =
  #strong[\$107.0885 million];.
- #strong[Bond method, floating leg.] Last reset three months ago, next
  payment in three months. B\_floating = \$100m × e^(7% × 90/360) =
  \$100m × e^0.0175 = #strong[\$101.7654 million];. Why: at the payment
  date the floating bond will be worth \$100m plus the coupon set three
  months ago, \$100m(e^(0.07×0.5) − 1); discounting that total back at
  the 3-month rate of 7% leaves exactly \$100m × e^(0.07×0.25). The bond
  trades above par purely because of accrued interest.
- #strong[Value:] V = B\_fixed − B\_floating = \$107.0885 − \$101.7654 =
  #strong[+\$5.3230 million] (the source's table total is \$5.3230; the
  direct subtraction gives \$5.3231m --- a rounding difference, see
  §11).
- #strong[FRA-method verification.] Extract forwards from the zero curve
  (investing to 0.75y = investing to 0.25y and rolling forward):
  0.065×0.75 = 0.070×0.25 + f₁×0.5 → #strong[f₁ = 6.25%] (0.25--0.75y);
  0.060×1.25 = 0.065×0.75 + f₂×0.5 → #strong[f₂ = 5.25%] (0.75--1.25y).
  Net exchanges (receive \$5m fixed, pay floating \$100m(e^(f×0.5) − 1)
  using 7%, 6.25%, 5.25%): 0.25y net \$1.4380, PV \$1.4131; 0.75y net
  \$1.8257, PV \$1.7388; 1.25y net \$2.3402, PV \$2.1712; #strong[total
  \$5.3231m];. The two methods agree to the fourth decimal.
- #strong[Which method to use.] Bond method is faster when zero rates
  are given directly and the floating leg collapses to one line. FRA
  method requires extracting forwards first, but is more flexible: it
  copes with non-standard swaps (changing notional, misaligned payment
  dates) and is the only method that works once real day-count and reset
  conventions are introduced.

=== 2.4 Zero-coupon swap --- the final fixed payment (M10 Q4)
<zero-coupon-swap-the-final-fixed-payment-m10-q4>
#strong[Setup.] \$100 five-year zero-coupon swap, pay fixed, receive
floating. Five-year spot rate 5% with semi-annual compounding. Floating
leg pays every six months indexed to LIBOR.

- A zero-coupon swap makes #strong[no intermediate fixed payments] --- a
  single amount at maturity. The floating leg still pays every six
  months. The single fixed payment is set so the two legs have equal PV
  at inception (swap worth zero on day one).
- Periods: 5 × 2 = 10, at 5% ÷ 2 = 2.5% per period. Payment = \$100 ×
  \[(1 + 0.05/2)^10 − 1\] = \$100 × \[(1.025)^10 − 1\] = \$100 ×
  \[1.280085 − 1\] = #strong[\$28.01 per \$100 of notional];.
- Check: PV(floating) = \$100 × \[1 − (1.025)^−10\] = \$100 × \[1 −
  0.781198\] = \$21.8802; PV(fixed) = \$28.0085 × (1.025)^−10 =
  \$28.0085 × 0.781198 = \$21.8802. They match.
- #strong[Trap.] A naive 5% × 5 × \$100 = \$25 ignores compounding;
  because the fixed payer makes no payments along the way, the accrued
  amount compounds for the full five years, giving \$28.01. A
  zero-coupon swap also carries more credit risk: nothing changes hands
  until maturity, so counterparty exposure builds steadily instead of
  being reduced at every payment date.

=== 2.5 Balance-sheet immunization --- Citrix Fund (M10 Q5)
<balance-sheet-immunization-citrix-fund-m10-q5>
#strong[Setup.] Government bonds \$44.8m, duration 13.5 years, funded by
liabilities \$39.2m, duration 4 years. Equity \$5.6m. Yield curve flat
at 5.5%.

- #block[
  #set enum(numbering: "(a)", start: 1)
  + A surprise 50 bp rise: % change ≈ −Duration × Δy ÷ (1+y). Assets:
    −13.5 × 0.005 ÷ 1.055 = −6.398% → −6.398% × \$44.8m =
    #strong[−\$2.866m];; new assets \$41.934m. Liabilities: −4.0 × 0.005
    ÷ 1.055 = −1.896% → −1.896% × \$39.2m = #strong[−\$0.743m];; new
    liabilities \$38.457m. New equity = \$41.934m − \$38.457m =
    #strong[\$3.477m];; change −\$2.123m, a fall of #strong[37.9%];.
    Assets fall by \$2.87m, liabilities by only \$0.74m; the difference
    lands entirely on thin equity.
  ]
- #block[
  #set enum(numbering: "(a)", start: 2)
  + Equity duration: D\_E = (A×D\_A − L×D\_L) ÷ E = (44.8×13.5 − 39.2×4)
    ÷ 5.6 = (604.8 − 156.8) ÷ 5.6 = 448 ÷ 5.6 = #strong[80 years];.
    Check: −80 × 0.005 ÷ 1.055 = −37.9%. An 80-year equity duration
    arises from leverage (8× equity in assets). Extending the line: a
    rise of about 130 bp would wipe out equity entirely.
  ]
- #block[
  #set enum(numbering: "(a)", start: 3)
  + Immunize by liquidating and reinvesting: target A×D\_A = L×D\_L =
    39.2×4 = 156.8. Sell \$X of 13.5-year bonds, buy \$X of 2-year
    bills: (44.8 − X)(13.5) + X(2) = 156.8 → 604.8 − 13.5X + 2X = 156.8
    → 11.5X = 448 → #strong[X = \$38.96m];. Check: new D\_A = 156.8 ÷
    44.8 = 3.50 years; D\_E = 0. Scale: 87% of the portfolio must be
    sold --- large transaction costs and market impact, which is what
    makes (d) attractive.
  ]
- #block[
  #set enum(numbering: "(a)", start: 4)
  + Immunize with a swap: a pay-fixed swap ≈ short a fixed-rate bond +
    long a floating-rate bond. Floating leg duration = leg length
    (semi-annual swap: 0.5 years). Swap duration ≈ 0.5 − 7 =
    #strong[−6.5 years per dollar of notional] (the source uses a 7-year
    fixed-leg duration here). Size: 604.8 − 6.5N = 156.8 → 6.5N = 448 →
    #strong[N = \$68.92m];. Enter a swap, #strong[paying fixed and
    receiving floating];, semi-annual, notional #strong[\$68.92m];. Why
    pay fixed: the fund's assets are far too long; paying fixed is
    effectively short a long-dated bond, which shortens duration.
    Receiving fixed would lengthen it and make matters worse.
  ]
- #strong[Why the swap is better.] Same immunization with no bond sales,
  no transaction costs on \$39m of trades, no market impact, no realized
  gains/losses, and no up-front capital (a swap is worth zero at
  inception). Trade-offs: counterparty risk, daily margin if cleared,
  and monitoring --- as rates move and time passes, durations change and
  the notional must be adjusted.

=== 2.6 Separating interest-rate risk from credit risk (M10 Q6)
<separating-interest-rate-risk-from-credit-risk-m10-q6>
#strong[Setup.] Firm needs \$100m. Can borrow short term at LIBOR +
1.00%, or issue 10-year fixed bonds at 2.50% over 10-year Government of
Canada bonds yielding 7.60%. Ten-year swaps quoted at LIBOR vs 8.00%
fixed. Management believes the rating will improve but is not
comfortable with short-term interest-rate risk.

- #block[
  #set enum(numbering: "(a)", start: 1)
  + The two concerns separate: the #strong[level of rates] (wants fixed)
    vs the #strong[credit spread] (wants floating, to benefit when the
    rating improves). Issuing fixed bonds locks in both, including a
    spread believed too wide; borrowing short alone leaves both
    floating. Solution: (1) borrow \$100m short term at LIBOR + 1.00%,
    rolling over; (2) enter a 10-year swap to #strong[pay 8.00% fixed,
    receive LIBOR];. Net: −(LIBOR + 1.00%) + LIBOR − 8.00% =
    #strong[−9.00% effective];. LIBOR cancels; interest-rate risk is
    gone; only the 1.00% credit spread stays floating. 9.00% beats the
    10.10% (7.60% + 2.50%) of issuing fixed bonds outright.
  ]
- #block[
  #set enum(numbering: "(a)", start: 2)
  + Three years later the rating improved: firm can borrow at 0.50% over
    GoC bonds yielding 9.10% for seven years; seven-year swaps quoted at
    LIBOR vs 9.50%. Original swap (pay 8.00%, seven years left) still
    held. Strategy: (1) issue seven-year fixed bonds at 9.10% + 0.50% =
    #strong[9.60%];, use proceeds to repay short-term borrowing ---
    locks in the improved 0.50% spread; (2) neutralize the original swap
    with an offsetting seven-year swap to #strong[receive 9.50% fixed,
    pay LIBOR];. Net: −9.60% − 8.00% + LIBOR + 9.50% − LIBOR =
    #strong[−8.10% effective];.
  ]
- Why below 9.60%: the original swap is now valuable --- locked in 8.00%
  when swap rates were 8.00%, now 9.50%; the 1.50% p.a. advantage over
  seven years offsets the new bonds: 9.60% − 1.50% = 8.10%. Equivalent:
  unwind the original swap for its market value (PV of 1.50% a year for
  seven years) instead of entering an offsetting swap.
- #strong[Point of the question.] Swaps let a borrower manage
  interest-rate risk and credit risk #strong[separately];. Without them,
  a fixed bond bundles the two and locks in whatever spread applies on
  issue day. Had the rating deteriorated instead, the firm would have
  been worse off than issuing fixed bonds at the outset --- the strategy
  was a deliberate bet on the credit spread, taken while rate risk was
  hedged away. The gain in (b) came from the spread narrowing, not from
  a view on rates.

#horizontalrule

== 3. Module 11 --- Swaptions
<module-11-swaptions>
=== 3.0 Valuation formula (Black-76) --- used throughout this module
<valuation-formula-black-76-used-throughout-this-module>
- #strong[Payer swaption] (right to PAY fixed at S\_K): Value = L × A ×
  \[S₀ N(d₁) − S\_K N(d₂)\]
- #strong[Receiver swaption] (right to RECEIVE fixed at S\_K): Value = L
  × A × \[S\_K N(−d₂) − S₀ N(−d₁)\]
- d₁ = \[ln(S₀/S\_K) + σ²T/2\] ÷ (σ√T); d₂ = d₁ − σ√T
- L = notional, S₀ = forward swap rate, S\_K = exercise rate, σ =
  swap-rate volatility, T = time until the #strong[swaption expires]
  (not until the swap ends).
- #strong[A = annuity factor:] A = (1/m) × Σ P(0, Tᵢ), summed over every
  payment date of the underlying swap, where m = payments per year. The
  summation runs over the swap's payment dates, which begin
  #strong[after] the swaption expires.
- #strong[Compounding conversion:] to restate a continuously compounded
  rate R\_C with m compounding periods per year, R\_m = m(e^(R\_C/m) −
  1). Needed whenever the curve is quoted continuously but the swap pays
  m times a year.

=== 3.1 Swaption as a bond option (M11 Q1)
<swaption-as-a-bond-option-m11-q1>
A swaption is an option to enter a swap at a future date at a fixed rate
agreed today. A swap = exchange of a fixed-rate bond for a floating-rate
bond; the fixed payer is effectively short the fixed bond and long the
floating bond. So a swaption is an option to exchange a fixed bond for a
floating bond --- and at the start of the swap's life (the swaption
expiry date) the floating bond is worth exactly face value, because it
resets to par at each reset date. #strong[A swaption is an option on a
fixed-rate bond, struck at par.]

#figure(
  align(center)[#table(
    columns: (33.33%, 33.33%, 33.33%),
    align: (auto,auto,auto,),
    table.header([Swaption], [Position in the swap], [Equivalent bond
      option],),
    table.hline(),
    [Payer (pay fixed)], [Short the fixed-rate bond], [#strong[PUT] on a
    fixed-rate bond, struck at par],
    [Receiver (receive fixed)], [Long the fixed-rate
    bond], [#strong[CALL] on a fixed-rate bond, struck at par],
  )]
  , kind: table
  )

The direction reverses because a payer swaption gains when rates
#strong[rise] (bond prices fall --- a put payoff); a receiver gains when
rates #strong[fall] (bond prices rise --- a call payoff). Q5--Q6 verify
both equivalences numerically.

=== 3.2 Swaption put--call parity (M11 Q2)
<swaption-putcall-parity-m11-q2>
#strong[c + V = p];, where c = call option to pay fixed S\_K and receive
floating, p = put option to receive fixed S\_K and pay floating, V =
value of the forward swap in which S\_K is received and floating is
paid.

Portfolio argument: Portfolio 1 = put p; Portfolio 2 = call c + forward
swap V. If the swap rate at maturity exceeds S\_K, the call is
exercised, creating a pay-fixed swap at S\_K that exactly cancels V ---
Portfolio 2 is worth zero, as is the unexercised put. If the swap rate
is below S\_K, the put is exercised (Portfolio 1 = receive-S\_K swap)
and Portfolio 2 = worthless call + forward swap V = the same
receive-S\_K swap. Same value in every state at T → same value today.
Hence #strong[c + V = p];.

Rearranged, c − p = −V = L × A × (S₀ − S\_K): a fast way to price one
swaption from the other and a check on any pair of quotes. Where S\_K
equals the forward swap rate (5% in the Q3 parameters), V = 0 and the
two swaptions are worth the same, #strong[\$0.178 million];. This is the
same relationship as equity put--call parity (Module 5) and cap--floor
parity (Module 12): long call minus short put at a common strike leaves
a pure forward commitment.

=== 3.3 Black-76 before expiry, at-the-money, annual pay (M11 Q3)
<black-76-before-expiry-at-the-money-annual-pay-m11-q3>
#strong[Setup.] European payer swaption: right in 4 years to enter a
3-year annual-pay swap, pay 5% fixed, receive LIBOR. Notional \$10m.
Yield curve flat at 5% p.a. with annual compounding. Swap-rate
volatility 20%.

- Inputs: payer, so use the payer formula. T = 4 years (swaption
  expiry), σ = 20%, L = \$10m, S\_K = 5%, S₀ = 5% (forward swap rate;
  curve flat at 5% annual and swap pays annually, so no conversion), m =
  1.
- d₁ = \[ln(0.05/0.05) + 0.20² × 4 ÷ 2\] ÷ (0.20 × √4) = \[0 + 0.08\] ÷
  0.40 = #strong[0.2000];. d₂ = 0.2000 − 0.20√4 = #strong[−0.2000];. At
  the money, the log term vanishes; only the volatility term survives.
- Annuity factor: swap starts in 4 years, pays annually for 3 years →
  payment dates years 5, 6, 7. A = (1/1) × \[1.05⁻⁵ + 1.05⁻⁶ + 1.05⁻⁷\]
  \= 0.783526 + 0.746215 + 0.710681 = #strong[2.240423];.
- #strong[Most common mistake:] using years 4, 5, 6 gives A = 2.3524 and
  a value of \$0.186m. The swap begins at the end of year 4 and its
  first payment is one year later, at the end of year 5.
- N(d₁) = N(0.2000) = 0.579260; N(d₂) = N(−0.2000) = 0.420740.
- Value = \$10m × 2.240423 × \[0.05 × 0.579260 − 0.05 × 0.420740\] =
  \$22.404m × \[0.0289630 − 0.0210370\] = \$22.404m × 0.0079260 =
  #strong[\$0.178 million];. At the money, the formula collapses to L ×
  A × S\_K × \[N(d₁) − N(d₂)\] --- the entire value comes from
  volatility; there is no intrinsic value.

=== 3.4 Black-76 before expiry, out-of-the-money, with compounding conversion (M11 Q4)
<black-76-before-expiry-out-of-the-money-with-compounding-conversion-m11-q4>
#strong[Setup.] European payer swaption: right in 2 years to enter a
5-year swap, pay 6% fixed, receive floating. Semi-annual cash flows. OIS
curve flat at 5% p.a. continuous. Principal \$100. Volatility 15% p.a.

- Convert the forward swap rate: S₀ = 2 × (e^(0.05/2) − 1) = 2 ×
  (e^0.025 − 1) = 2 × 0.0253151 = 0.050630 = #strong[5.063%]
  (semi-annual compounding). Inputs: T = 2, σ = 15%, L = \$100, S\_K =
  6%, m = 2.
- d₁ = \[ln(0.050630/0.06) + 0.15² × 2 ÷ 2\] ÷ (0.15 × √2) = \[−0.169818
  \+ 0.022500\] ÷ 0.212132 = −0.147318 ÷ 0.212132 = #strong[−0.6944];.
  d₂ = −0.6944 − 0.15√2 = −0.6944 − 0.2121 = #strong[−0.9065];.
- Annuity factor: swap starts in 2 years, semi-annual for 5 years → ten
  payments at 2.5, 3.0, 3.5, 4.0, 4.5, 5.0, 5.5, 6.0, 6.5, 7.0 years,
  discounted at continuous 5%: A = ½ × \[e^(−0.05×2.5) + e^(−0.05×3.0) +
  … + e^(−0.05×7.0)\] = ½ × 7.906315 = #strong[3.953158];. The ½ is the
  1/m term.
- N(d₁) = N(−0.6944) = 0.243729; N(d₂) = N(−0.9065) = 0.182338.
- Value = \$100 × 3.953158 × \[0.050630 × 0.243729 − 0.06 × 0.182338\] =
  \$395.316 × \[0.0123400 − 0.0109403\] = \$395.316 × 0.0013997 =
  #strong[\$0.553];.
- #strong[Corporate use (example in the source).] A company expects to
  borrow at LIBOR + 50 bp in two years and swap to a five-year fixed
  rate. Buying this payer swaption caps its fixed borrowing cost at 6% +
  0.50% = #strong[6.5%];: if swap rates exceed 6% in two years it
  exercises and pays 6%; if below, it lets the swaption lapse and swaps
  at the market rate.
- #strong[Volatility reading.] The Q3 swaption is at the money: value
  starts at zero and rises steadily with volatility. The Q4 swaption is
  out of the money (right to pay 6% when the forward rate is only
  5.06%): at low volatility it is worth almost nothing, because a 94 bp
  move is unlikely; value becomes material only at higher volatility.
  Volatility is the single most important input in swaption pricing, and
  swaption markets are quoted in volatility terms rather than prices.

=== 3.5 Receiver swaption at expiry --- par rate, four exercise routes, bond-call equivalence (M11 Q5)
<receiver-swaption-at-expiry-par-rate-four-exercise-routes-bond-call-equivalence-m11-q5>
#strong[Setup.] European receiver swaption expires in one year on a
two-year swap, semi-annual payments. Exercise rate 7%, notional \$50m.
At expiration the term structure (continuous) is SOFR(180) = 4.16%,
SOFR(360) = 4.64%, SOFR(540) = 5.225%, SOFR(720) = 6.21%.

- Discount factors: 180d e^(−0.0416×180/360) = 0.9794; 360d
  e^(−0.0464×360/360) = 0.9547; 540d e^(−0.05225×540/360) = 0.9246; 720d
  e^(−0.0621×720/360) = 0.8832. Sum = #strong[3.7419];.
- #strong[Par swap rate.] The fixed rate making a new swap worth zero:
  PV(fixed leg) = PV(floating leg). With c = fixed rate per period per
  \$1 notional, PV(fixed) = c × 3.7419. The floating leg is worth 1 −
  DFₙ: a floating-rate loan reprices to par at each reset, so \$1 =
  PV(floating interest) + DF₄, hence PV(floating) = 1 − 0.8832 = 0.1168.
  So c × 3.7419 = 0.1168 → c = 0.1168 ÷ 3.7419 = #strong[0.0312 per
  six-month period, 6.24% annualized];. In general: #strong[par rate =
  (1 − last discount factor) ÷ (sum of all discount factors)];.
  (Bond-table check: 3.7419c − 0.1168 = 0 → c = 3.12%; equivalently the
  coupon making the fixed bond trade at par: c × 3.7419 + 0.8832 =
  1.0000.)
- #strong[Four exercise routes (economically identical):]
  + Exercise and hold: receive fixed \$50m × 0.07 × 180/360 =
    #strong[\$1,750,000] per period; first floating paid = \$50m ×
    (e^(0.0416/2) − 1) = \$50m × 0.0210178 = #strong[\$1,050,891];;
    later floating payments set at each reset.
  + Exercise + offsetting market swap: receive \$1,750,000 fixed, pay
    \$50m × 0.0312 = #strong[\$1,560,000] fixed on the market swap;
    floating legs cancel exactly. Removes all rate exposure.
  + Netted: net receipt per period = \$1,750,000 − \$1,560,000 =
    #strong[\$190,000];.
  + Upfront cash: \$190,000 × 3.7419 = #strong[\$710,961];. All routes ≈
    #strong[\$708,000] in PV terms (see rounding note below).
- #strong[Bond-call equivalence (Part B).] Bond with \$1 face,
  semi-annual coupons 7% ÷ 2 = \$0.035: price = \$0.035 × 3.7419 + \$1 ×
  0.8832 = \$0.130967 + \$0.8832 = #strong[\$1.0142];. Call struck at
  par: MAX\[0, \$1.0142 − \$1\] = \$0.0142 per \$1 → \$50m × 0.0142 =
  #strong[\$710,000];, matching the swaption payoff.
- #strong[Rounding note (source).] Route 4 gives \$710,961; the bond
  method gives \$710,000. The gap is entirely rounding the par rate from
  3.1213% to 3.12%. Carrying the unrounded rate gives a net receipt of
  \$189,336 per period and an upfront value of #strong[\$708,477];, and
  the bond method gives exactly \$708,477 as well. If two methods differ
  in the third or fourth significant figure, the cause is almost always
  an intermediate rounding step, not an error in either method.

=== 3.6 Payer swaption at expiry --- bond-put equivalence (M11 Q6)
<payer-swaption-at-expiry-bond-put-equivalence-m11-q6>
#strong[Setup.] European payer swaption expires in one year on a
two-year swap, semi-annual payments. Exercise rate 5%, notional \$10m.
At expiration (continuous): SOFR(180) = 5.74%, SOFR(360) = 5.865%,
SOFR(540) = 5.87%, SOFR(720) = 6.12%.

- Discount factors: 0.9717, 0.9430, 0.9157, 0.8848; sum =
  #strong[3.7152];.
- Par rate = (1 − 0.8848) ÷ 3.7152 = 0.1152 ÷ 3.7152 = #strong[0.0310
  per period (3.10%)];.
- Four routes: (1) exercise and hold: pay fixed \$10m × 0.05 × 180/360 =
  #strong[\$250,000] per period; first floating received = \$10m ×
  (e^(0.0574/2) − 1) = \$10m × 0.0291159 = #strong[\$291,158];. (2)
  Offset: pay \$250,000, receive \$10m × 0.0310 = #strong[\$310,000] on
  the market swap; floating legs cancel. (3) Netted: \$310,000 −
  \$250,000 = #strong[\$60,000] per period. (4) Upfront: \$60,000 ×
  3.7152 = #strong[\$222,912] ≈ #strong[\$223,000];.
- #strong[Bond-put equivalence (Part B).] Bond \$1 face, coupons 5% ÷ 2
  \= \$0.025: price = \$0.025 × 3.7152 + \$1 × 0.8848 = \$0.092881 +
  \$0.8848 = #strong[\$0.9777];. Put struck at par: MAX\[0, \$1 −
  \$0.9777\] = \$0.0223 per \$1 → \$10m × 0.0223 = #strong[\$223,000];.
  Matches Route 4.
- #strong[Q5 vs Q6.] In Q5 the exercise rate (7%) is #strong[above] the
  market par rate (6.24% annualized), so the right to receive 7% is
  valuable --- the bond trades above par and the call is in the money.
  In Q6 the exercise rate (5%) is #strong[below] the market par rate
  (6.20% annualized), so the right to pay only 5% is valuable --- the
  bond trades below par and the put is in the money. Using unrounded
  rates, Q6's four routes and the bond method all give
  #strong[\$223,243];.
- #strong[Guide link (callable / puttable bonds).] The source's
  application rests on these equivalences: a receiver swaption is a call
  on the fixed bond, a payer swaption a put on it --- the building
  blocks for de facto callable (issuer holds a payer swaption / put) and
  puttable/redeemable bonds. No standalone numeric callable-bond
  construction is worked in the PSET --- see §11.

#horizontalrule

== 4. Module 12 --- Caps & Floors
<module-12-caps-floors>
=== 4.0 Two calculations, and the timing convention
<two-calculations-and-the-timing-convention>
- #strong[Pricing a caplet/floorlet (Black-76):] Caplet = L × δₖ × P ×
  \[Fₖ N(d₁) − Rₖ N(d₂)\]; Floorlet = L × δₖ × P × \[Rₖ N(−d₂) − Fₖ
  N(−d₁)\]; d₁ = \[ln(Fₖ/Rₖ) + σₖ²tₖ/2\] ÷ (σₖ√tₖ); d₂ = d₁ − σₖ√tₖ.
- #strong[Two dates, and they are different.] Volatility accrues to tₖ,
  the #strong[reset] date on which the rate is observed. The discount
  factor P runs to tₖ₊₁, the #strong[payment] date one period later.
  Mixing them is the most common error in caplet pricing.
- #strong[Tracking a hedge (Q4--Q6), same three lines every period:]
  - Interest due = L × (SOFR at the PREVIOUS reset + spread) × (days ÷
    360)
  - Caplet payoff = L × MAX\[0, SOFR at previous reset − Rₖ\] × (days ÷
    360)
  - Floorlet payoff = L × MAX\[0, Rₖ − SOFR at previous reset\] × (days
    ÷ 360)
  - The rate is #strong[set at the start of a period and paid at the
    end];. Every payment is driven by the previous reset, never by the
    rate observed on the payment date itself.

=== 4.1 Pricing a caplet, out of the money (M12 Q1)
<pricing-a-caplet-out-of-the-money-m12-q1>
#strong[Setup.] Caplet caps the 3-month rate starting in 18 months at
13% (quarterly compounding), principal \$1,000. Forward rate for the
period 12% p.a. (quarterly compounding). 21-month risk-free rate 11.5%
p.a. continuous. Volatility of the forward rate 12% p.a.

- Inputs: L = \$1,000; δₖ = 0.25 (three months); Fₖ = 0.12; Rₖ = 0.13;
  σₖ = 0.12; tₖ = 1.5 years (reset, 18 months); tₖ₊₁ = 1.75 years
  (payment, 21 months). The 11.5% rate is quoted for 21 months because
  that is when the caplet pays; volatility has only 18 months to act.
- Discount factor: P = e^(−0.115 × 1.75) = e^(−0.20125) =
  #strong[0.8177];.
- d₁ = \[ln(0.12 ÷ 0.13) + 0.12² × 1.5 ÷ 2\] ÷ (0.12 × √1.5) =
  \[−0.080043 + 0.010800\] ÷ 0.146969 = −0.069243 ÷ 0.146969 =
  #strong[−0.4711];. d₂ = −0.4711 − 0.12√1.5 = −0.4711 − 0.1470 =
  #strong[−0.6181];.
- N(d₁) = N(−0.4711) = 0.3188; N(d₂) = N(−0.6181) = 0.2683.
- Value = \$1,000 × 0.25 × 0.8177 × \[0.12 × 0.3188 − 0.13 × 0.2683\] =
  \$204.43 × \[0.038256 − 0.034879\] = \$204.43 × 0.003377 =
  #strong[\$0.69];.
- Sanity checks: the caplet is out of the money (caps at 13% when the
  forward is only 12%), so it should be worth very little --- 69 cents
  on \$1,000. Both d₁ and d₂ are negative, as expected when Fₖ \< Rₖ; if
  either came out positive, the inputs are transposed. #strong[Dropping
  δₖ = 0.25 would quadruple the answer to \$2.76];, pricing the caplet
  as though it covered a full year rather than a quarter.

=== 4.2 Single caplet payoff (M12 Q2)
<single-caplet-payoff-m12-q2>
#strong[Setup.] Caplet, semi-annual resets, cap rate 3.5% p.a., notional
\$1m. LIBOR is 4% p.a. for a particular six-month period. Approximate
payoff at the end of the six months?

- In the money: 4% \> 3.5%. Differential 4.0% − 3.5% = 0.5% p.a.; period
  is six months, multiply by ½: Payoff = \$1,000,000 × 0.005 × ½ =
  #strong[\$2,500];.
- The rate is observed at the #strong[start] of the period but paid at
  the #strong[end] --- reset-in-advance, pay-in-arrears (the same
  convention as Q4--Q6, and why Q1 discounts over 21 months rather than
  18). "Approximate" acknowledges a precise answer would use the exact
  day count rather than a clean ½.

=== 4.3 Zero-cost collar with equal strikes = a swap (M12 Q3)
<zero-cost-collar-with-equal-strikes-a-swap-m12-q3>
#strong[Setup.] A five-year zero-cost collar in which the cap strike
equals the floor strike. What other instrument is it, and what is the
common strike?

- #strong[It is an interest rate swap --- a forward swap to receive
  floating and pay a fixed rate equal to the common strike. The common
  strike is the swap rate.]
- Why the optionality disappears: long cap + short floor at the same
  rate R. Above R the cap pays and the floor expires worthless → receive
  (rate − R). Below R the cap expires and the floor is exercised against
  you → pay (R − rate). At R, nothing. Net cash flow is always
  (reference rate − R) × notional × day-count --- receive floating, pay
  fixed R, whatever happens. That is precisely a swap.
- Why the strike must be the swap rate: (1) zero-cost means cap premium
  \= floor premium; (2) the collar is a swap, and a swap has zero value
  at inception only when its fixed rate equals the current market swap
  rate; (3) therefore the common strike must be the swap rate. This is
  #strong[cap--floor parity];: Cap(R) − Floor(R) = value of a pay-fixed
  swap at rate R; setting the difference to zero forces R to the par
  swap rate.
- Detail: the swap is a #strong[forward] swap excluding the first
  exchange. A cap and floor have no caplet/floorlet for the first period
  (the rate for that period is already known when struck --- nothing
  optional left). A standard swap includes that first period, so the
  equivalence is exact only once the first exchange is stripped out.
  This is the same relationship that makes the Q6 collar work: because
  its strikes differ (5.25% and 6.25%), the position is not a swap and
  the effective rate moves freely between the two bounds.

=== 4.4 Borrower with a cap --- effective interest period by period (M12 Q4)
<borrower-with-a-cap-effective-interest-period-by-period-m12-q4>
#strong[Setup.] \$10m one-year interest-only loan, March 1, quarterly
interest June 1, September 1, December 1, March 1. Rate 90-day SOFR +
200 bp, reset quarterly, 360-day year. Current 90-day SOFR 7%, first
period 9%. Buys a cap, exercise rate 7.25%, caplets expiring on reset
dates. Cap premium \$25,000 paid upfront March 1. SOFR: 7.25% on June 1,
7.50% on September 1, 8.00% on December 1.

- Formulas: Interest due = \$10m × (SOFR at previous reset + 0.0200) ×
  (days ÷ 360); Caplet payoff = \$10m × MAX\[0, SOFR at previous reset −
  0.0725\] × (days ÷ 360); Effective = Interest due − Caplet payoff.

#figure(
  align(center)[#table(
    columns: (14.29%, 14.29%, 14.29%, 14.29%, 14.29%, 14.29%, 14.29%),
    align: (auto,auto,auto,auto,auto,auto,auto,),
    table.header([Date], [SOFR], [Loan rate], [Days], [Interest
      due], [Caplet payoff], [Effective],),
    table.hline(),
    [Mar.~1], [0.0700], [0.0900], [---], [---], [---], [---],
    [Jun.~1], [0.0725], [0.0925], [92], [\$230,000], [\$0], [\$230,000],
    [Sept.~1], [0.0750], [0.0950], [92], [\$236,389], [\$0], [\$236,389],
    [Dec.~1], [0.0800], [0.1000], [91], [\$240,139], [\$6,319], [\$233,819],
    [Mar.~1], [---], [---], [90], [\$250,000], [\$18,750], [\$231,250],
    [#strong[Total];], [], [], [], [#strong[\$956,528];], [#strong[\$25,069];], [#strong[\$931,458];],
  )]
  , kind: table
  )

- Worked rows: December 1 (driven by September 1 SOFR 7.50%): interest =
  \$10m × (0.0750 + 0.0200) × 91/360 = \$10m × 0.0950 × 0.252778 =
  \$240,139; caplet = \$10m × MAX\[0, 0.0750 − 0.0725\] × 91/360 = \$10m
  × 0.0025 × 0.252778 = \$6,319; effective \$233,819. March 1 (driven by
  December 1 SOFR 8.00%): interest \$10m × 0.1000 × 90/360 = \$250,000;
  caplet \$10m × (0.0800 − 0.0725) × 90/360 = \$18,750; effective
  \$231,250.
- Result: the cap holds the effective borrowing rate at a maximum of
  #strong[9.25%] (7.25% strike + 200 bp spread). Effective rates by
  payment: Jun.~1 9.00%, Sept.~1 9.25%, Dec.~1 9.25%, Mar.~1 9.25%.
- Including the premium: total effective payments \$931,458 + premium
  \$25,000 = #strong[total cost \$956,458];. The cap paid out \$25,069,
  marginally more than the \$25,000 premium --- coincidence, not design;
  the premium is set by expected payoffs across all possible paths, not
  the one that occurred.
- #strong[Watch:] every payment is driven by the #strong[previous] reset
  (December 1 uses September 1's 7.50%, not December 1's 8.00%). Days
  differ by period (92, 92, 91, 90); a flat 90 days would misstate three
  of four payments.

=== 4.5 Lender with a floor --- effective interest period by period (M12 Q5)
<lender-with-a-floor-effective-interest-period-by-period-m12-q5>
#strong[Setup.] Careful Bank lends \$20m, one-year interest-only, July
16, quarterly interest October 16, January 16, April 16, July 16. Rate
90-day SOFR + 250 bp, reset quarterly, 360-day year. Current 90-day SOFR
6%, first period 8.5%. Buys a floor, exercise rate 5.75%, premium
\$50,000 upfront. SOFR: 5.25% on October 16, 5.50% on January 16, 5.75%
on April 16.

- The bank is a #strong[lender];: exposure is to #strong[falling] rates,
  so it buys a #strong[floor];, and floorlet payoffs are #strong[added]
  to interest received. Interest earned = \$20m × (SOFR at previous
  reset + 0.0250) × (days ÷ 360); Floorlet = \$20m × MAX\[0, 0.0575 −
  SOFR at previous reset\] × (days ÷ 360); Effective = Interest +
  Floorlet.

#figure(
  align(center)[#table(
    columns: (14.29%, 14.29%, 14.29%, 14.29%, 14.29%, 14.29%, 14.29%),
    align: (auto,auto,auto,auto,auto,auto,auto,),
    table.header([Date], [SOFR], [Loan rate], [Days], [Interest
      earned], [Floorlet], [Effective],),
    table.hline(),
    [Jul.~16], [0.0600], [0.0850], [---], [---], [---], [---],
    [Oct.~16], [0.0525], [0.0775], [92], [\$434,444], [\$0], [\$434,444],
    [Jan.~16], [0.0550], [0.0800], [92], [\$396,111], [\$25,556], [\$421,667],
    [Apr.~16], [0.0575], [0.0825], [90], [\$400,000], [\$12,500], [\$412,500],
    [Jul.~16], [---], [---], [91], [\$417,083], [\$0], [\$417,083],
    [#strong[Total];], [], [], [], [#strong[\$1,647,639];], [#strong[\$38,056];], [#strong[\$1,685,694];],
  )]
  , kind: table
  )

- Worked row, January 16 (driven by October 16 SOFR 5.25%): interest =
  \$20m × (0.0525 + 0.0250) × 92/360 = \$396,111; floorlet = \$20m ×
  MAX\[0, 0.0575 − 0.0525\] × 92/360 = \$25,556; effective \$421,667.
- Result: the floor holds the effective lending rate at a minimum of
  #strong[8.25%] (5.75% strike + 250 bp). Effective rates: Oct.~16
  8.50%, Jan.~16 8.25%, Apr.~16 8.25%, Jul.~16 8.25%.
- Including the premium: total received \$1,685,694 − premium \$50,000 =
  #strong[net receipts \$1,635,694];. The floor paid \$38,056 against a
  \$50,000 premium --- with hindsight the hedge cost \$11,944. That does
  not make it a poor decision: rates could have fallen much further, and
  the floor was bought to remove that possibility, not to make a profit.
- #strong[Compare Q4.] Identical structure, direction reversed. A
  borrower buying a cap puts a #strong[ceiling] on what it pays; a
  lender buying a floor puts a #strong[floor] under what it receives.
  Subtract the payoff when it reduces what you pay; add it when it
  increases what you receive.

=== 4.6 Zero-cost collar --- effective interest in a band (M12 Q6)
<zero-cost-collar-effective-interest-in-a-band-m12-q6>
#strong[Setup.] Technocrats, Inc.~borrows \$20m, one-year interest-only,
March 1, at 90-day SOFR + 1.5%, reset quarterly, 360-day year. Current
90-day SOFR 6%, first period 7.5%. Buys a cap at 6.25% and offsets the
cost by selling a floor at 5.25%. SOFR: 6.50% on June 1, 5.50% on
September 1, 5.00% on December 1.

- Structure: #strong[collar --- long cap 6.25%, short floor 5.25%];.
  Floor premium received offsets cap premium paid; zero cost upfront, so
  no premium appears. Interest due = \$20m × (SOFR at previous reset +
  0.0150) × (days ÷ 360); Caplet = \$20m × MAX\[0, SOFR at previous
  reset − 0.0625\] × (days ÷ 360); Floorlet = #strong[−];\$20m × MAX\[0,
  0.0525 − SOFR at previous reset\] × (days ÷ 360). The leading minus is
  the key detail: Technocrats #strong[sold] the floor, so when exercised
  the company #strong[pays];. Effective = Interest − Caplet + Floorlet
  payment.

#figure(
  align(center)[#table(
    columns: (12.5%, 12.5%, 12.5%, 12.5%, 12.5%, 12.5%, 12.5%, 12.5%),
    align: (auto,auto,auto,auto,auto,auto,auto,auto,),
    table.header([Date], [SOFR], [Loan rate], [Days], [Interest
      due], [Caplet], [Floorlet], [Effective],),
    table.hline(),
    [Mar.~1], [0.0600], [0.0750], [---], [---], [---], [---], [---],
    [Jun.~1], [0.0650], [0.0800], [92], [\$383,333], [\$0], [\$0], [\$383,333],
    [Sept.~1], [0.0550], [0.0700], [92], [\$408,889], [\$12,778], [\$0], [\$396,111],
    [Dec.~1], [0.0500], [0.0650], [91], [\$353,889], [\$0], [\$0], [\$353,889],
    [Mar.~1], [---], [---], [90], [\$325,000], [\$0], [−\$12,500], [\$337,500],
    [#strong[Total];], [], [], [], [#strong[\$1,471,111];], [#strong[\$12,778];], [#strong[−\$12,500];], [#strong[\$1,470,833];],
  )]
  , kind: table
  )

- Worked rows: September 1, cap pays (driven by June 1 SOFR 6.50% \>
  6.25%): interest \$20m × 0.0800 × 92/360 = \$408,889; caplet \$20m ×
  (0.0650 − 0.0625) × 92/360 = \$12,778; effective \$396,111. March 1,
  floor exercised against the company (driven by December 1 SOFR 5.00%
  \< 5.25%): interest \$20m × 0.0650 × 90/360 = \$325,000; floorlet
  \$20m × (0.0525 − 0.0500) × 90/360 = \$12,500 #strong[paid];;
  effective \$337,500.
- Result: the collar confines the effective borrowing rate to a band of
  #strong[6.75% to 7.75%] (floor strike + spread, cap strike + spread).
  Effective rates: Jun.~1 7.50%, Sept.~1 7.75%, Dec.~1 7.00%, Mar.~1
  6.75%. Between 5.25% and 6.25% the collar does nothing and Technocrats
  pays SOFR + 1.5%.
- #strong[What a zero-cost collar really costs.] Nothing changes hands
  upfront, but it is not free: Technocrats gave up every bp of benefit
  below 5.25% for protection above 6.25%. This year rates fell, so the
  trade cost \$12,500 in the final period and saved \$12,778 in the
  second --- roughly a wash. Compare Q4, where the borrower
  #strong[bought] protection outright for \$25,000 and kept all upside
  from falling rates. The collar avoids the premium but surrenders the
  upside. If the two strikes had been equal rather than 100 bp apart,
  the band would collapse to a single line and the collar would become a
  swap (Q3).

#horizontalrule

== 5. Module 13 --- Credit Default Swaps (CDS)
<module-13-credit-default-swaps-cds>
=== 5.0 Who is on which side
<who-is-on-which-side>
- #strong[Buyer of protection] pays a periodic premium, receives a
  payout on a credit event. Economically buying insurance on a bond.
- #strong[Seller of protection] receives the premium, pays out on a
  credit event. The seller is the insurer.
- #strong[Premium leg:] notional × CDS spread × (period fraction), paid
  on each scheduled date until the contract ends or a credit event
  occurs. On a credit event the buyer also owes #strong[accrued premium]
  from the last payment date up to the default.
- #strong[Protection leg:] paid once, on a credit event, worth notional
  × (1 − recovery rate).
- #strong[Recovery rate:] market value of the defaulted bond as % of
  face value, set by a calculation agent, usually through an auction.
  40% recovery → payout of 60% of notional.

=== 5.1 CDS cash flows, both settlements (M13 Q1)
<cds-cash-flows-both-settlements-m13-q1>
#strong[Setup.] CDS sold by an insurer to a financial institution
holding a bond. Semi-annual payments, 60 bp per year, notional \$300m.
Default after 4 years and 2 months. Cheapest deliverable bond priced at
40% of face value shortly after default. List cash flows and timing for
the CDS #strong[seller];.

- #strong[Premium leg.] Each payment = \$300m × 0.60% ÷ 2 =
  #strong[\$900,000];. Payments at 0.5, 1.0, 1.5, 2.0, 2.5, 3.0, 3.5,
  4.0 years --- eight in all: 8 × \$900,000 = \$7,200,000. Accrued
  premium for the two months after the eighth payment: \$300m × 0.60% ×
  2/12 = #strong[\$300,000];. Total premiums = #strong[\$7,500,000];.
  Shorthand: \$300m × 0.60% × (4 + 2/12) years = \$7,500,000. (The
  source recommends separating scheduled from accrued rather than
  jumping to the shorthand.)
- #strong[(a) Physical settlement.] Buyer delivers bonds with face value
  \= notional; seller pays face value for them. Premiums received
  \+\$7,500,000; buys delivered bond at face −\$300,000,000; sells that
  bond at 40% +\$120,000,000. #strong[Net: −\$172,500,000.]
- #strong[(b) Cash settlement.] No bonds change hands; seller pays the
  shortfall: payout = \$300,000,000 × (1 − 0.40) =
  #strong[\$180,000,000];. Premiums +\$7,500,000 − payout \$180,000,000.
  #strong[Net: −\$172,500,000] --- identical.
- #strong[Why the same.] Physical: −\$300m + \$120m = −\$180m; cash:
  −\$180m directly. The intermediate steps differ; the net does not.
- #strong[Cheapest-to-deliver.] Under physical settlement the
  #strong[buyer] chooses which bond to deliver and will deliver the
  cheapest eligible one. The seller should expect a bond worth exactly
  the 40% cheapest-deliverable price --- not more. This delivery option
  belongs to the buyer and works #strong[against] the seller, just as
  delivery options in a futures contract belong to the short and reduce
  the futures price (Module 2, Q1). It is why cash settlement has become
  the market standard: the ISDA auction fixes a single recovery rate for
  all contracts on a reference entity, removing the delivery option,
  avoiding a scramble for deliverable bonds, and letting contracts
  settle even when notional outstanding exceeds bonds in issue.

=== 5.2 Cash vs physical settlement, compared (M13 Q2)
<cash-vs-physical-settlement-compared-m13-q2>
#figure(
  align(center)[#table(
    columns: (33.33%, 33.33%, 33.33%),
    align: (auto,auto,auto,),
    table.header([], [Physical settlement], [Cash settlement],),
    table.hline(),
    [What moves], [Bonds and full face value], [A single net payment],
    [Recovery rate], [Implicit --- whatever the delivered bond is
    worth], [Explicit --- fixed by the calculation agent / auction],
    [Delivery option], [Held by the buyer, works against the
    seller], [Removed --- one rate applies to all contracts],
    [Requires bonds to exist], [Yes, in sufficient quantity], [No],
    [Current market practice], [Rare], [Standard],
  )]
  , kind: table
  )

- #strong[Physical mechanics.] On a credit event the buyer delivers
  bonds issued by the reference entity and receives face value in cash;
  bonds with total face value equal to the notional may be delivered.
  The buyer disposes of a defaulted bond at par --- the whole point of
  the protection. The contract specifies a class of deliverable
  obligations, not one bond, so the buyer selects the cheapest.
- #strong[Cash mechanics.] No bonds change hands. A calculation agent
  (typically via auction) estimates the cheapest-to-deliver bonds a
  specified number of days after the credit event. Payout = Notional ×
  (Face value − Estimated recovery value) ÷ Face value = Notional × (1 −
  Recovery rate). Cash settlement is now the usual method: it avoids
  sourcing deliverable bonds and works even when CDS notional exceeds
  bonds in issue --- routine, since anyone can write protection without
  owning the debt.
- As Q1 demonstrates, the two produce identical economics when the
  recovery estimate matches the delivered bond's price. They differ in
  operational risk, not in value.

=== 5.3 CDS protection = long risk-free, short corporate (M13 Q3)
<cds-protection-long-risk-free-short-corporate-m13-q3>
#strong[Statement.] "The position of a buyer of a CDS is similar to the
position of someone who is long a risk-free bond and short a corporate
bond."

- Step 1: a CDS insures a corporate bond against default. Combining the
  two removes the credit risk, so the package behaves approximately like
  a risk-free bond: #strong[Corporate bond + CDS protection ≈ Risk-free
  bond];.
- Step 2: rearrange: #strong[CDS protection ≈ Risk-free bond − Corporate
  bond];.
- Step 3: buying protection ≡ #strong[long a risk-free bond and short a
  corporate bond] of the same issuer and maturity. The buyer has
  effectively exchanged a corporate bond for a risk-free one.
- State-by-state check (Q1 figures, \$300m, 40% recovery): no default
  --- corporate bond \$300m + CDS \$0 = \$300m; default at 40% recovery
  --- bond \$120m + CDS \$180m = \$300m. The combined position pays
  \$300m in both states, exactly like a risk-free bond.
- #strong[What follows.] The CDS spread should approximately equal the
  corporate bond's yield spread over the risk-free rate --- both are the
  price of bearing the same default risk. If they diverge, an arbitrage
  is available: buy the corporate bond and the protection, fund it at
  the risk-free rate, capture the difference. That gap is the
  #strong[CDS--bond basis];. A CDS also lets an investor short a
  company's credit without locating and borrowing its bonds, often
  difficult or impossible.
- #strong[Why only approximate.] A CDS has no funding requirement, while
  buying a bond ties up capital. A CDS carries counterparty risk on the
  protection seller; a government bond does not. Deliverable obligations
  may differ from the bond being hedged, and maturities may not match.
  These frictions are why the CDS--bond basis is rarely exactly zero,
  and why it widened dramatically during 2008 when funding costs and
  counterparty concerns spiked.

=== 5.4 Asymmetric information in CDS (M13 Q4)
<asymmetric-information-in-cds-m13-q4>
The payoff depends entirely on whether #strong[one particular company]
defaults. Some participants are far better informed about that question
than others.

- #strong[Where the advantage comes from.] Lending relationships (a bank
  sees covenant compliance, management forecasts, credit-line drawdowns,
  account behaviour --- none of it public, all of it bearing on default
  probability). Advisory relationships (an institution advising on a
  restructuring or financing knows the state of negotiations before the
  market). Concentration of risk (unlike an equity index, a single-name
  CDS depends on one company; private information translates immediately
  into an edge, with no diversification to dilute it).
- #strong[Three problems.]
  + #strong[Adverse selection for the protection seller.] The
    counterparties most eager to buy may be those who know the reference
    entity is deteriorating. Sellers who cannot distinguish informed
    buyers from ordinary hedgers must widen spreads to compensate ---
    raising the cost for everyone, including uninformed hedgers with a
    genuine need.
  + #strong[Trading on private information.] A bank with confidential
    knowledge of a borrower's distress could buy protection before the
    information becomes public. This resembles insider trading, but the
    regulatory position is less clear-cut than for equities because CDS
    are traded OTC rather than on an exchange.
  + #strong[The empty creditor problem.] A lender who has bought CDS
    protection exceeding its loan exposure may prefer the borrower to
    #strong[default] rather than survive. Ordinarily a lender helps a
    struggling borrower restructure, because a going concern repays more
    than a liquidation. A fully hedged lender is indifferent; an
    over-hedged lender actively profits from default. Because the lender
    still holds the voting rights that come with the debt, it can block
    a restructuring that would have saved the company --- while bearing
    none of the cost. The lender has the rights of a creditor without
    the economic exposure of one.
- #strong[Beyond the individual contract.] Asymmetric-information
  problems arise in insurance generally. What makes CDS distinctive is
  that the informed party is often the lender itself, and the same
  instrument that hedges the lender's risk also changes its incentives
  toward the borrower --- connecting to Module 1's discussion of moral
  hazard in deciding what to hedge versus what to mitigate. Post-2008
  reforms addressed some of this through mandatory clearing and
  trade-repository reporting for standardized index CDS, making
  positions visible to regulators. Single-name CDS on less liquid names
  remain largely bilateral, so the asymmetry has been reduced rather
  than removed.

=== 5.5 CDX index trade --- upfront, accrued, and the price-move cross-check (M13 Q5)
<cdx-index-trade-upfront-accrued-and-the-price-move-cross-check-m13-q5>
#strong[Setup.] On 15 May 2024, Investor B buys \$20m notional of
protection on the CDX.NA.HY 5-year index. Index spread 355 bp, price
\$106.50. Current coupon accrual period began 20 March 2024; standard
high-yield index coupon 5% p.a., par \$100, 360-day year. On 12
September 2024 spreads widened to 520 bp, price fell to \$99.15. B
closes by selling protection on the same index.

- #strong[Why the index is quoted as a price.] CDX.NA.HY is quoted like
  a bond, as a price, not a spread. Every contract carries a fixed
  standard coupon of 5% p.a., which almost never equals the spread the
  market demands. The price bridges the gap; an upfront payment settles
  the difference at the trade date. Spread \< 5% coupon → buyer overpays
  on the running coupon → price #strong[above] par, #strong[seller] pays
  buyer. Spread \> 5% → buyer underpays → price #strong[below] par,
  #strong[buyer] pays seller. Spread = 5% → price at par, no upfront.
  Here the spread starts at 355 bp vs a 5% coupon, so the buyer commits
  to overpay by \~145 bp a year; the price of \$106.50 reflects that,
  and the buyer is compensated upfront.
- #strong[Dates and day counts.] CDX coupon dates: 20 March, 20 June, 20
  September, 20 December. Only one coupon date falls inside the holding
  period. Accrued at trade: 20 Mar → 15 May = #strong[56 days];. Full
  coupon period: 20 Mar → 20 Jun = #strong[92 days];. Accrued at
  close-out: 20 Jun → 12 Sep = #strong[84 days];. Total holding period:
  15 May → 12 Sep = #strong[120 days];.
- #strong[15 May 2024 (trade date).] Upfront = Notional × (Par − Price)
  ÷ Par = \$20m × (100 − 106.50) ÷ 100 = #strong[−\$1,300,000];. The
  formula gives what the #strong[buyer] pays; negative means the flow
  runs the other way, so B #strong[receives \$1,300,000];. Accrued
  coupon: B will pay a full quarterly coupon on 20 June though only
  protected from 15 May; the 56 days before the trade are rebated at
  inception: \$20m × 5% × 56/360 = #strong[\$155,556 received];. Total
  on trade date: #strong[+\$1,455,556 received];.
- #strong[20 June 2024 (coupon date).] B pays the full quarterly coupon:
  \$20m × 5% × 92/360 = #strong[\$255,556 paid];. B has now paid 92 days
  of coupon but was rebated 56 days at entry, so the net cost is 36 days
  --- exactly the 15 May → 20 June span actually held.
- #strong[12 September 2024 (close-out).] B closes by #strong[selling]
  protection; every sign reverses. Upfront = \$20m × (100 − 99.15) ÷ 100
  \= #strong[+\$170,000];. Positive means the buyer pays the seller; B
  is now the seller, so B #strong[receives \$170,000];. (Price below par
  because the 520 bp spread now exceeds the 5% coupon.) Accrued = \$20m
  × 5% × 84/360 = #strong[\$233,333 paid] --- as seller, B owes the
  accrued rebate to the new buyer. Total on close-out: \$170,000 −
  \$233,333 = #strong[−\$63,333 net paid];.
- #strong[Overall result:]

#figure(
  align(center)[#table(
    columns: 3,
    align: (auto,auto,auto,),
    table.header([Date], [Cash flow], [Amount],),
    table.hline(),
    [15 May 2024], [Upfront received + accrued rebate], [+\$1,455,556],
    [20 Jun 2024], [Quarterly coupon paid], [−\$255,556],
    [12 Sep 2024], [Upfront received less accrued paid], [−\$63,333],
    [], [#strong[Overall profit];], [#strong[+\$1,136,667];],
  )]
  , kind: table
  )

- #strong[Cross-check.] Price gain: (106.50 − 99.15) ÷ 100 × \$20m =
  7.35 points × \$200,000 = #strong[\$1,470,000];. Coupon carry: \$20m ×
  5% × 120/360 = #strong[\$333,333 paid];. Net: \$1,470,000 − \$333,333
  \= #strong[\$1,136,667];. The three accrual figures only allocate the
  coupon between the parties; once done, B has simply paid 5% for the
  120 days held and kept the price move.
- #strong[Why the protection buyer profits when the price falls.] For
  CDX.NA.HY the price is quoted from the protection #strong[seller's]
  perspective, who is long credit risk. A higher price means better
  perceived credit quality. Buying protection is economically a
  #strong[short] position in the index, and the buyer gains when the
  price falls. Here the spread widened 355 → 520 bp and the price fell
  \$106.50 → \$99.15 --- precisely the scenario protection is bought
  for. #strong[No default occurred];; the entire profit came from
  repricing, which is how the large majority of CDS positions are
  actually realised.
- #strong[Two errors this question is designed to catch.] (1) Forgetting
  the signs reverse at close-out: B is the buyer on 15 May and the
  #strong[seller] on 12 September, so the accrued coupon flows the
  opposite way even though the formula is unchanged. Applying the
  buyer's signs throughout would overstate the profit by
  #strong[\$466,667];. (2) Reading the upfront formula as always a
  payment: Notional × (Par − Price) ÷ Par gives what the #strong[buyer]
  pays; a negative result simply means the seller pays instead. Always
  work out the sign first, then decide which side you are on. Sanity
  check: any answer that does not equal the price move less the coupon
  carry contains an error somewhere in the accruals.

#horizontalrule

== 6. Consolidated formula sheet
<consolidated-formula-sheet>
=== 6.1 Compounding --- continuous vs discrete, and conversions
<compounding-continuous-vs-discrete-and-conversions>
- Discrete with m compounding periods per year: FV = PV × (1 +
  R\_m/m)^(mT); effective annual rate = (1 + R\_m/m)^m − 1.
- Continuous: FV = PV × e^(R\_C × T); PV = FV × e^(−R\_C × T); discount
  factor P(0,T) = e^(−R\_C × T).
- #strong[Conversion (printed in Module 11):] R\_m = m(e^(R\_C/m) − 1)
  --- restate a continuously compounded rate with m compounding periods
  per year. The inverse is the rearrangement of the same formula: R\_C =
  m × ln(1 + R\_m/m).
- #strong[Period rate from an annualized rate:] period rate = annualized
  rate × (days ÷ 360) for FRA/SOFR/cap/floor cash flows (360-day year in
  Modules 9 and 12); or annualized ÷ 4 for a quarter, ÷ 2 for a
  half-year.
- #strong[Which to use when (guide tip).] Zero curves and OIS
  discounting in these solutions are quoted with #strong[continuous]
  compounding (e.g.~PF Q2 zero-rates 4%, 3.75%, 3.25% continuous; M10 Q3
  LIBOR 7%, 6.5%, 6% continuous). Swap fixed legs, FRA rates, cap/floor
  strikes and forward rates are quoted with #strong[discrete]
  compounding matching the payment frequency (annual, semi-annual,
  quarterly). Convert before mixing: M11 Q4 converts a 5% continuous
  curve to a 5.063% semi-annual forward swap rate before pricing; PF Q2
  converts continuous forwards into annual-compounding floating payments
  via e^(R\_F) − 1 and then solves for an annual-compounding par swap
  rate.

=== 6.2 Module 9 --- FRA and SOFR futures
<module-9-fra-and-sofr-futures>
- FRA payoff, long (pay fixed, receive floating), arrears: (r\_ref −
  r\_FRA) × notional.
- FRA payoff, long, upfront: (r\_ref − r\_FRA) ÷ (1 + r\_ref) ×
  notional. Check: upfront = arrears ÷ (1 + r\_ref).
- SOFR futures price = 100 − annualized rate. 1 bp = \$25 per contract;
  1 index point = \$2,500.
- Futures payoff (long): (P\_close − P\_open) × (days/360) × (1/100) ×
  notional-equivalent; equivalently Δprice in points × \$2,500 × number
  of contracts. Short reverses the sign.
- Number of contracts = hedge notional ÷ \$1,000,000 (per contract).
  Duration-matched: contracts = (loan notional × 0.0001 ×
  days\_loan/360) ÷ \$25.
- Duration (Macaulay): D = Σ (t × PV(CF\_t)) ÷ Σ PV(CF\_t). Zero-coupon
  bond: D = maturity. Modified duration = D ÷ (1 + y). % change in value
  ≈ −D × Δy ÷ (1 + y).
- Balance-sheet duration: D\_A = Σ(w\_A × D\_A,i); D\_L = Σ(w\_L ×
  D\_L,i); #strong[D\_E = (A × D\_A − L × D\_L) ÷ E];. Immunization:
  D\_E = 0 ⟺ A × D\_A = L × D\_L.

=== 6.3 Module 10 --- Swaps
<module-10-swaps>
- Par swap rate (from discount factors): c per period = (1 − DF\_last) ÷
  Σ DF\_i; annualized = c × m.
- Par swap rate (from forward rates, PF Q2 method): compute forwards RF,
  floating payments (e^(RF) − 1) × notional for each period (continuous
  forwards, annual periods), PV them at zero rates, then fixed payment F
  solves F × Σ DF\_i = PV(floating); par rate = F ÷ notional.
- Forward rate from zero rates (continuous): R\_F × (T₂ − T₁) = R₂T₂ −
  R₁T₁, i.e.~R\_F = R₂ + (R₂ − R₁) × T₁ ÷ (T₂ − T₁) (the form printed in
  PF Q2). Also M10 Q3 form: R₂T₂ = R₁T₁ + f × (T₂ − T₁).
- FRA-method valuation: V = Σ (float\_t − fixed\_t) × DF\_t, with the
  first floating payment already fixed at the last reset rate, later
  ones at forward rates. Discount at the OIS rate: DF\_t = e^(−r\_OIS ×
  t).
- Bond-method valuation: V (receive fixed) = B\_fixed − B\_floating; V
  (pay fixed) = B\_floating − B\_fixed. B\_floating = par immediately
  after a reset; between resets = (par + next known coupon) discounted
  from the next payment date. In M10 Q3's form: B\_floating = \$100m ×
  e^(r\_3m × 0.25).
- Floating payment for a period at forward rate f (continuous, period
  length τ): notional × (e^(f×τ) − 1).
- Zero-coupon swap final fixed payment: notional × \[(1 + R/m)^(mT) −
  1\].
- Swap duration: pay-fixed swap duration ≈ duration of floating leg −
  duration of fixed leg (≈ 0.5 − D\_fixed for a semi-annual swap).
  Immunization notional: N = (A×D\_A − L×D\_L) ÷ |duration per \$1 of
  swap|.

=== 6.4 Module 11 --- Swaptions (Black-76)
<module-11-swaptions-black-76>
- Payer: Value = L × A × \[S₀ N(d₁) − S\_K N(d₂)\]. Receiver: Value = L
  × A × \[S\_K N(−d₂) − S₀ N(−d₁)\].
- d₁ = \[ln(S₀/S\_K) + σ²T/2\] ÷ (σ√T); d₂ = d₁ − σ√T. T = time to
  swaption expiry.
- Annuity factor: A = (1/m) × Σ P(0, Tᵢ) over the swap's payment dates
  (which start #strong[after] expiry).
- Swaption parity: c + V = p; equivalently c − p = L × A × (S₀ − S\_K).
- Par swap rate from discount factors: (1 − DF\_last) ÷ Σ DF\_i (per
  period).
- First floating payment at expiry: notional × (e^(r\_cont × τ) − 1),
  where r\_cont is the continuously compounded rate for that period and
  τ its length in years.
- Bond equivalence: payer swaption = put on a fixed-rate bond struck at
  par; receiver swaption = call on a fixed-rate bond struck at par. Bond
  price = coupon × Σ DF + principal × DF\_last; call payoff = MAX\[0,
  price − 1\]; put payoff = MAX\[0, 1 − price\] (per \$1 face).

=== 6.5 Module 12 --- Caps, floors, collars (Black-76)
<module-12-caps-floors-collars-black-76>
- Caplet = L × δₖ × P × \[Fₖ N(d₁) − Rₖ N(d₂)\]. Floorlet = L × δₖ × P ×
  \[Rₖ N(−d₂) − Fₖ N(−d₁)\].
- d₁ = \[ln(Fₖ/Rₖ) + σₖ²tₖ/2\] ÷ (σₖ√tₖ); d₂ = d₁ − σₖ√tₖ. tₖ = reset
  date (volatility horizon); P = e^(−r × tₖ₊₁) discounts to the
  #strong[payment] date.
- Caplet payoff = L × MAX\[0, SOFR\_prev − Rₖ\] × (days ÷ 360). Floorlet
  payoff = L × MAX\[0, Rₖ − SOFR\_prev\] × (days ÷ 360). Interest = L ×
  (SOFR\_prev + spread) × (days ÷ 360).
- Cap: effective borrowing rate ≤ cap strike + spread. Floor: effective
  lending rate ≥ floor strike + spread. Collar (long cap K\_cap, short
  floor K\_floor): effective rate confined to \[K\_floor + spread,
  K\_cap + spread\].
- Cap--floor parity: Cap(R) − Floor(R) = value of a pay-fixed swap at
  rate R. Equal strikes + zero cost ⟹ R = par swap rate (forward swap
  excluding the first exchange).

=== 6.6 Module 13 --- CDS
<module-13-cds>
- Premium per period = notional × spread × (period fraction). Total
  premium to default = scheduled payments + accrued premium (notional ×
  spread × days since last payment ÷ 360 or ÷ 12 as stated).
- Protection payout = notional × (1 − recovery rate). Recovery =
  cheapest-deliverable price ÷ face value.
- Physical settlement: seller pays notional for the delivered bond,
  sells it at recovery value; net = −notional × (1 − recovery) +
  premiums. Cash settlement: seller pays notional × (1 − recovery)
  directly; same net.
- CDS protection ≈ risk-free bond − corporate bond ⟹ fair CDS spread ≈
  corporate yield − risk-free rate. Divergence = CDS--bond basis
  (arbitrage if it persists).
- CDX upfront (buyer's payment) = notional × (Par − Price) ÷ Par.
  Negative = seller pays buyer. Accrued coupon = notional × coupon ×
  (days ÷ 360). Net P&L = price gain − coupon carry: (Price\_open −
  Price\_close) ÷ 100 × notional − notional × coupon × (holding days ÷
  360).

=== 6.7 Zero / forward / swap rates --- the connection, and the flat-curve implication (guide overall tip)
<zero-forward-swap-rates-the-connection-and-the-flat-curve-implication-guide-overall-tip>
- #strong[Zero → forward:] a forward rate is implied by two zero rates
  so that investing to T₂ equals investing to T₁ and rolling forward at
  the forward rate: R₂T₂ = R₁T₁ + R\_F(T₂ − T₁) (continuous). PF Q2
  applies this to get forwards 4%, 3.5%, 2.25% from zeros 4%, 3.75%,
  3.25%; M10 Q3 extracts 6.25% and 5.25% the same way.
- #strong[Forward → swap:] the par swap rate is the fixed rate whose PV
  equals the PV of the floating payments forecast with the forward rates
  (PF Q2: PV floating \$9.29m → fixed payment \$3.32m → par rate \~3.32%
  annual). Equivalently, par rate = (1 − DF\_last) ÷ Σ DF\_i (M11
  Q5--Q6).
- #strong[Flat curve (the guide's example question).] If the zero-rate
  yield curve is flat, the forward curve and the swap curve are flat at
  the same level (with matching compounding). Evidence in the sources:
  M11 Q3 --- yield curve flat at 5% p.a. annual compounding, annual-pay
  swap, forward swap rate S₀ = 5%, no conversion needed. M11 Q4 shows
  the necessary qualification: a curve flat at 5% #strong[continuous]
  restates to a 5.063% semi-annual forward swap rate --- the level is
  the same economics, restated for the payment frequency. So: flat zero
  curve at R ⟹ flat forward curve at R (same compounding) and flat
  par-swap curve at R (same compounding); changing the compounding
  convention changes the quoted number (5% continuous = 5.063%
  semi-annual), not the economics.

#horizontalrule

== 7. Practice-final walkthrough
<practice-final-walkthrough>
#strong[Paper:] 6 pages including the title page. 5 questions, 50 marks,
90 minutes suggested (Q1 15 min / 13 marks; Q2 15 / 11; Q3 20 / 14; Q4
10 / 5; Q5 10 / 7; checking 20 min). Instructions as printed: no other
materials; only non-programmable, non-communicating calculators; show
all calculations; percentage rates to 4 decimal places (e.g.~6.27% or
0.0627); dollar amounts to 2 decimal places (e.g.~\$98.27); hand in the
entire paper. No separate non-KEY practice-final paper exists --- the
KEY is the only version, and it is identical in `docs/` and `exam/`.

=== Q1 --- FRA vs SOFR futures for a lender (13 marks; Module 9)
<q1-fra-vs-sofr-futures-for-a-lender-13-marks-module-9>
#strong[Setup.] April 1. BC Bank will lend \$10m in 60 days for 90 days,
at 90-day SOFR + 250 bp. Lock in an effective rate.

- (a)(i) FRA: #strong[short a 2×5 FRA] (lender, protects against falling
  rates).
- (a)(ii) FRA, arrears settlement, FRA rate 4% on April 1, realized rate
  3.75% in 60 days. Payoff: \$10m × (4% − 3.75%) × 90/360 =
  #strong[\$6,250];. Effective lending rate: \[\$10m × (3.75% + 2.5%) +
  \$6,250 × 4\] / \$10m = #strong[6.50%];. (Note the ×4 annualizes the
  quarterly payoff: \$6,250 per quarter = \$25,000 p.a.)
- (b)(i) SOFR futures: #strong[long 10 contracts];. (Notional \$10m ÷
  \$1m per contract.)
- (b)(ii) SOFR futures, price 96 on April 1, realized rate 3.75%. New
  price = 100 − 3.75 = #strong[96.25];. Payoff: (96.25 − 96) × 90/360 ×
  1/100 × \$10m = #strong[\$6,250];. Effective rate as printed: \[(\$10m
  \+ \$6,250 × 4) × (3.75% + 2.5%) + \$6,250 × 4\] / \$10m =
  #strong[6.52%];. #strong[Discrepancy --- see §11:] this formula adds
  the annualized payoff to the principal before applying the lending
  rate, and yields 6.52%, not the 6.50% of part (a). The payoff itself
  (\$6,250) agrees in both legs.
- #block[
  #set enum(numbering: "(a)", start: 3)
  + Recommendation: #strong[SOFR futures];. FRAs are OTC; SOFR futures
    are exchange-traded. The lending is based on SOFR and the term
    matches what is available on the exchange, so there is no need for a
    customized arrangement to minimize basis risk; the liquidity
    benefits and lower counterparty risk make futures more attractive.
  ]
- #strong[What it tests:] long/short direction for a lender (the mirror
  of M9 Q3/Q5), arrears payoff, futures price--rate conversion,
  effective-rate proof, and the OTC-vs-exchange judgement.

=== Q2 --- Par swap rate from zero rates (11 marks; Module 10)
<q2-par-swap-rate-from-zero-rates-11-marks-module-10>
#strong[Setup.] 1-, 2-, 3-year zero-rates 4%, 3.75%, 3.25% (continuous
compounding). Par swap rate (annual compounding) for a 3-year plain
vanilla swap, annual periods, notional \$100m.

- Forward rates (KEY formula RF = R₂ + (R₂ − R₁) × T₁/(T₂ − T₁)): RF₀,₁
  \= #strong[4%];; RF₁,₁ = 3.75% + (3.75% − 4%) × 1/(2−1) =
  #strong[3.5%];; RF₂,₁ = 3.25% + (3.25% − 3.75%) × 2/(3−2) =
  #strong[2.25%];.
- Floating payments (continuous forwards, annual periods): e^4% × \$100m
  − \$100m = #strong[\$4.08m];; e^3.5% × \$100m − \$100m =
  #strong[\$3.56m];; e^2.25% × \$100m − \$100m = #strong[\$2.28m];.
- PV of floating payments at zero rates: \$4.08m × e^(−4%×1) + \$3.56m ×
  e^(−3.75%×2) + \$2.28m × e^(−3.25%×3) = #strong[\$9.29m];.
- Fixed leg: F × \[e^(−4%×1) + e^(−3.75%×2) + e^(−3.25%×3)\] = \$9.29m →
  F = #strong[\$3.32m];. Par swap rate = \$3.32m ÷ \$100m =
  #strong[\~3.32% (annual compounding)];.
- #strong[What it tests:] the full zero → forward → swap chain in one
  question, and keeping continuous forwards distinct from the
  annual-compounding answer.

=== Q3 --- Swaption at expiry, then unwinding the swap (14 marks; Module 11)
<q3-swaption-at-expiry-then-unwinding-the-swap-14-marks-module-11>
#strong[Setup.] European payor swaption, underlying 2-year swap,
semi-annual payments, 90/360 day count, SOFR. Exercise rate 3.75%
(semi-annual compounding). Notional \$100m. At expiration, zero-rates
(annual, continuous): SOFR (180-day) 4.25%; SOFR (360-day) 4.10%; SOFR
(540-day) 4.05%; SOFR (720-day) 4.02%.

- #block[
  #set enum(numbering: "(a)", start: 1)
  + Market value at expiration (bond-table method). Fixed cash flows:
    0.5y (\$1.875m) × e^(−4.25%×180/360) = (\$1.8356m); 1y (\$1.875m) ×
    e^(−4.10%×360/360) = (\$1.7997m); 1.5y (\$1.875m) ×
    e^(−4.05%×540/360) = (\$1.7645m); 2y (\$101.875m) ×
    e^(−4.02%×720/360) = (\$94.0049m). Floating leg at time 0: \$100m,
    PV \$100m. #strong[Net value of the underlying swap (and value of
    the swaption at expiry): \$0.5954m.] (Fixed leg = 3.75% × 180/360 ×
    100 = \$1.875m per period; final period \$101.875m including
    principal.)
  ]
- #block[
  #set enum(numbering: "(a)", start: 2)
  + Three months into the underlying swap, the short party wants to
    settle with a lump sum instead of continuing. Rate curve now flat at
    4.20%. Fixed cash flows (\$1.875m) at 0.25, 0.75, 1.25, 1.75 years.
    Forward rates (semi-annual compounding) and floating cash flows:
    0.25y forward 4.2955% (2 × \[(e^(4.25%/2)) − 1\]), floating 4.2955%
    × 180/360 × 100 = \$2.15m, discount e^(−4.2%×90/360), PV \$0.2699m;
    0.75y forward 4.2444%, floating \$2.12m, discount e^(−4.2%×270/360),
    PV \$0.2395m; 1.25y forward 4.2444%, floating \$2.12m, discount
    e^(−4.2%×450/360), PV \$0.2346m; 1.75y forward 4.2444%, floating
    \$2.12m, discount e^(−4.2%×630/360), PV \$0.2297m. #strong[Value to
    the long party, and therefore the minimum lump sum: \$0.9737m.]
  ]
- #strong[Extraction caveat.] The Q3(b) forward-rate column is partly
  garbled in the text extraction (the second row's exponent is
  unreadable: "2 × \[(e 4.2%/2) -- 1\] = 4.2444%"), but the resulting
  forward rates (4.2955%, then 4.2444% three times), floating cash flows
  (\$2.15m, then \$2.12m), discount factors, and PVs are all legible and
  are quoted above exactly as printed. Do not reconstruct the garbled
  exponent from the legible outputs.
- #strong[What it tests:] valuing a swaption at expiry as the underlying
  swap's value (the M11 Q5/Q6 bond-table method, here for a payor), then
  re-valuing the live swap three months later under a new flat curve ---
  forward-rate extraction, discounting, and the "minimum lump sum =
  value to the long party" logic.

=== Q4 --- Caplet valuation, Black-76 (5 marks; Module 12)
<q4-caplet-valuation-black-76-5-marks-module-12>
#strong[Setup.] Caplet caps the three-month rate starting in 18 months
at 13% (quarterly compounding), principal \$100,000. Forward rate for
the period 14% p.a. (quarterly compounding). 21-month risk-free rate
11.5% p.a. continuous. Volatility of the forward rate 10% p.a. Show d₁
and d₂; assume N(d₁) = 0.7474, N(d₂) = 0.7067.

- δₖ = 0.25 (payment period); tₖ = 1.5 (time to maturity of cap /
  reset); σ = 10%; L = \$100,000; Fₖ = 14.00%; Rₖ = 13.00%; OIS =
  11.50%.
- d₁ = \[ln(Fₖ/Rₖ) + σ² × tₖ/2\] ÷ (σ × tₖ^0.5) = #strong[0.6663];. d₂ =
  d₁ − σ × tₖ^0.5 = #strong[0.5439];. P = e#footnote[−OIS × (tₖ + δₖ)] =
  #strong[0.8177];.
- Caplet value = L × P × δₖ × \[Fₖ × N(d₁) − Rₖ × N(d₂)\] =
  #strong[\$260.95];.
- #strong[Marking note (as printed):] start at +5 marks, dock 1 mark per
  mistake.
- #strong[Extraction flag:] the KEY's table labels the d₂ row as "d₁ = σ
  × tₖ^0.5" --- a typo in the source table; the value 0.5439 is d₂ = d₁
  − σ√tₖ (0.6663 − 0.10×√1.5 = 0.5439). See §11.
- #strong[What it tests:] the same Black-76 caplet as M12 Q1 but in the
  money (forward 14% \> cap 13%, so a material \$260.95 on \$100,000, vs
  \$0.69 on \$1,000 out of the money in M12 Q1), and the reset-date vs
  payment-date discounting.

=== Q5 --- CDS settlement, both ways (7 marks; Module 13)
<q5-cds-settlement-both-ways-7-marks-module-13>
#strong[Setup.] Five-year CDS entered June 20, 2013, quarterly payments
at 400 bp per year. Principal \$100m. Default after one year and one
month. Auction finds the cheapest deliverable bond at 40% of face value.

- Assumptions as printed: notional \$100,000,000; payment period 0.25;
  periods at default 4.33; premium 4.00%; recovery rate 40%.
- Premium per quarter: #strong[\$1,000,000] (\$100m × 4% ÷ 4). Total
  premium received: #strong[\$4,333,333] (4.33 periods × \$1,000,000 ---
  i.e.~four quarterly payments plus one month accrued).
- #block[
  #set enum(numbering: "(a)", start: 1)
  + Physical: receive premiums \$4,333,333; buy defunct bond from
    counterparty (\$100,000,000); sell it at auction \$40,000,000.
    #strong[Net cash flows: (\$55,666,667).]
  ]
- #block[
  #set enum(numbering: "(a)", start: 2)
  + Cash: receive premiums \$4,333,333; compensate counterparty for loss
    (\$60,000,000) \[= \$100m × (1 − 40%)\]. #strong[Net cash flows:
    (\$55,666,667)] --- identical.
  ]
- #strong[Marking note (as printed):] start at +7 marks, dock 1 mark per
  mistake. Ignore TVM, as instructed in the question.
- #strong[What it tests:] the M13 Q1 mechanics at a smaller scale (same
  40% recovery, same identical net under both settlements), including
  the fractional-period accrued premium (4.33 periods).

#horizontalrule

== 8. Error checklist --- traps the solutions call out
<error-checklist-traps-the-solutions-call-out>
#strong[Module 9] - \[ \] FRA sign: long = pay fixed / receive floating.
Borrower long, lender short. From the short side, reverse every sign. -
\[ \] Upfront settlement must be #strong[smaller] in magnitude than
arrears. If larger, you discounted the wrong way (or not at all). - \[
\] Annualized rate vs period rate in SOFR futures --- factor of four.
Price = 100 − annualized rate; interest uses the period rate. - \[ \]
Borrower → short futures; lender → long futures. (Opposite directions;
check which side is hurt by rising rates.) - \[ \] 90-day contract
hedging a 150-day exposure is an asset mismatch (basis risk); notional
matching ≠ duration matching (100 vs \~167 contracts in M9 Q5). - \[ \]
Duration: zero = maturity exactly; annuity \< simple average of payment
dates. D\_E is amplified by thin equity and can go negative.

#strong[Module 10] - \[ \] First floating payment is #strong[already
fixed] at the last reset rate --- do not use the forward rate for it
(Q1: \$0.4881m vs \$0.2888m error). - \[ \] Bond vs FRA: bond method
needs zero rates; FRA method needs forward rates. Both must agree ---
use the second as a check. - \[ \] Floating bond = par #strong[at a
reset date only];; between resets it is par + next coupon discounted. -
\[ \] Zero-coupon swap: final fixed payment compounds --- \$28.01, not
\$25, per \$100. - \[ \] Immunization: match #strong[duration dollars]
(A×D\_A = L×D\_L), not durations. Pay-fixed shortens duration;
receive-fixed lengthens it. - \[ \] In Q6, keep the two risks separate:
swap fixes the rate level, the borrowing spread stays floating.

#strong[Module 11] - \[ \] T is time to #strong[swaption expiry];, not
swap end. Annuity dates start #strong[after] expiry (Q3: years 5, 6, 7
--- not 4, 5, 6). - \[ \] Convert continuous → discrete (R\_m =
m(e^(R\_C/m) − 1)) before pricing a swap that pays m times a year (Q4:
5% continuous → 5.063% semi-annual). - \[ \] Payer = put on the bond;
receiver = call on the bond. If your sign feels backwards, check which
way rates move the bond price. - \[ \] Par rate = (1 − DF\_last) ÷ Σ DF.
The floating leg is 1 − DF\_last --- never forecast floating payments to
get it. - \[ \] Rounding: if the four exercise routes and the bond
method differ in the 3rd/4th significant figure, it is intermediate
rounding (Q5: \$710,961 vs \$710,000 vs \$708,477 unrounded), not a
method error.

#strong[Module 12] - \[ \] Volatility horizon = #strong[reset] date tₖ;
discount factor runs to the #strong[payment] date tₖ₊₁. Mixing them is
the most common caplet error. - \[ \] Do not drop δₖ (Q1: omitting 0.25
quadruples the answer). - \[ \] Every hedge payment is driven by the
#strong[previous] reset, never the rate on the payment date. Days differ
by period (92/92/91/90) --- do not use a flat 90. - \[ \] Collar: the
#strong[sold] floor pays out when exercised (leading minus sign).
Zero-cost ≠ free --- you surrender the upside below the floor strike. -
\[ \] Equal-strike zero-cost collar = a (forward) swap excluding the
first exchange; different strikes = a band.

#strong[Module 13] - \[ \] Accrued premium to the default date is owed
by the buyer --- separate scheduled payments from accrued (Q1: 8 ×
\$900,000 + \$300,000). - \[ \] Physical and cash settlement give the
#strong[same net];; if they do not, recheck the recovery arithmetic. -
\[ \] Cheapest-to-deliver option belongs to the #strong[buyer] and works
against the seller. - \[ \] CDX: the upfront formula gives what the
#strong[buyer] pays; a negative result means the seller pays. Signs
#strong[reverse] at close-out (buyer → seller); forgetting this
overstates profit by \$466,667 in Q5. - \[ \] CDX price is quoted from
the #strong[seller's] (long credit) perspective: the protection buyer
profits when the price #strong[falls];.

#strong[Practice-final marking notes (as printed in the KEY)] - Q4:
start at +5 marks, dock 1 mark per mistake. Q5: start at +7 marks, dock
1 mark per mistake. - Practice-final instructions: show all
calculations; percentages to 4 decimal places; dollars to 2 decimal
places.

== 9. Exam-day checklist (only what the practice final states)
<exam-day-checklist-only-what-the-practice-final-states>
- Paper: 6 pages including the title page --- check it is complete.
- No other materials may be consulted for any reason. Only
  non-programmable, non-communicating calculators. No
  communicating/receiving hardware (cellular telephone, Blackberry,
  iPod, as printed).
- Answer in the space provided. #strong[Show all calculations] --- the
  KEY awards marks per line/step (e.g.~PF Q2 gives +1 per forward rate,
  \+2 for the PV and for F).
- Final answers: percentage rates to #strong[4 decimal places]
  (e.g.~6.27% or 0.0627); dollar amounts to #strong[2 decimal places]
  (e.g.~\$98.27).
- Ask a proctor if you have a question; do not communicate with another
  student.
- Hand in the entire exam paper when you leave.
- Suggested time (practice final): Q1 15 min, Q2 15 min, Q3 20 min, Q4
  10 min, Q5 10 min, checking 20 min --- 90 minutes total for 50 marks.
  Use the per-question times; Q3 (swaption + unwind) is the longest
  single question.
- #emph[No exam date, room, or final-exam formula-sheet information is
  stated in any of the sources used here --- do not assume midterm
  logistics carry over.]

#horizontalrule

== 10. Gaps --- guide bullets with no (or only partial) matching question
<gaps-guide-bullets-with-no-or-only-partial-matching-question>
+ #strong[M9, "Determining forward rates, given the zero-rates."] No
  question in the Module 9 PSET computes a forward rate from zero rates.
  The skill is covered elsewhere --- Practice Final Q2 (forwards 4% /
  3.5% / 2.25% from zeros) and M10 Q3 (forwards 6.25% / 5.25% extracted
  in the FRA check) --- but if you only revise Module 9, you will not
  have practised it.
+ #strong[M10, "Comparative advantage: setting up a trade."] No
  dedicated comparative-advantage question (two firms, differing
  fixed/floating spreads, gains from trade) appears in the Module 10
  PSET or the practice final. The closest is M10 Q6, which separates
  interest-rate risk from credit risk via a swap --- a related but
  different setup. Revise the comparative-advantage construction from
  lecture material; it is not in these files.
+ #strong[M10, "Determining the par swap rate, given the zero-rates."]
  No question in the Module 10 PSET itself computes a par swap rate from
  zero rates. It is covered in Practice Final Q2 and (via discount
  factors) in M11 Q5--Q6.
+ #strong[M11, "Using swaptions to create de facto callable bonds, or
  puttable (redeemable) bonds."] The equivalence is proved (Q1, Q5--Q6:
  receiver = call, payer = put on the fixed bond) and a corporate use is
  given (Q4: payer swaption caps borrowing at 6.5%), but no standalone
  worked example constructs a callable or puttable bond with numbers.
  Know the mapping; do not expect a PSET template for it.
+ #strong[M12, "Valuing the cap or floor (with Black-76)."] Caplet
  valuation is worked twice (M12 Q1, PF Q4). #strong[Floorlet valuation
  has no worked numeric example] --- only the formula (Floorlet = L × δₖ
  × P × \[Rₖ N(−d₂) − Fₖ N(−d₁)\]) in the Module 12 header. Practise it
  by mirroring the caplet calculation with the N(−d) terms.
+ #strong[M13, "Understanding pricing (periodic and upfront premiums …
  should earn the yield on the underlying debt less the risk-free
  rate)."] Covered in theory (M13 Q3: CDS spread ≈ yield spread;
  divergence = CDS--bond basis, with an arbitrage argument) but with
  #strong[no numeric pricing question] computing a fair spread or an
  upfront premium for a single-name CDS. The only upfront-premium
  numbers in the sources are for the CDX index (M13 Q5).

== 11. Discrepancies and extraction flags
<discrepancies-and-extraction-flags>
+ #strong[Practice Final Q1(b) vs Q1(a) --- effective rate 6.52% vs
  6.50%.] Part (a) proves the FRA locks 6.50%: \[\$10m × 6.25% + \$6,250
  × 4\] / \$10m = 6.50%. Part (b) prints \[(\$10m + \$6,250 × 4) × 6.25%
  \+ \$6,250 × 4\] / \$10m = #strong[6.52%] (verified by recomputation:
  0.06515625). The (b) formula adds the annualized payoff (\$25,000) to
  the principal before applying the lending rate. The payoff itself
  (\$6,250) is identical in both legs. Both parts are quoted exactly as
  printed; the 6.52% is flagged, not corrected, because the source gives
  no alternative (b) formula.
+ #strong[Practice Final Q4 table --- d₂ row mislabelled.] The KEY's
  table labels the d₂ row "d₁ = σ × tₖ^0.5". The value 0.5439 is d₂ = d₁
  − σ√tₖ (0.6663 − 0.10 × √1.5). Quoted as printed, with the label
  flagged as a typo.
+ #strong[Practice Final Q3(b) --- garbled forward-rate column.] The
  second row's exponent is unreadable in the text extraction ("2 × \[(e
  4.2%/2) -- 1\] = 4.2444%"). The resulting forward rates, floating cash
  flows, discount factors, and PVs are legible and are quoted exactly;
  the garbled exponent was not reconstructed.
+ #strong[Module 10 Q3 --- \$5.3230m vs \$5.3231m.] The bond-method
  table totals \$5.3230m; the direct subtraction \$107.0885 − \$101.7654
  \= \$5.3231m, and the FRA check totals \$5.3231m. A rounding
  difference in the source; both figures are reported as printed.
+ #strong[Module 11 Q5 --- \$710,961 vs \$710,000 vs \$708,477.] Route 4
  gives \$710,961 (rounded par rate 3.12%); the bond method gives
  \$710,000; carrying the unrounded par rate (3.1213%) gives \$708,477
  by both methods. Per the source, this is intermediate rounding, not a
  method error. Same for Q6 (\$222,912 / \$223,000 rounded vs \$223,243
  unrounded).
+ #strong[Module 9 Q7(b) --- the ÷ 1.04.] The equity-fall calculation
  uses −(−15) × (−0.01) ÷ 1.04 = −0.1442, implying a yield y = 4%, but
  no yield is stated in the question stem as extracted. Flagged; the
  14.4% result is quoted as printed.
+ #strong[Module 10 Q5(d) --- wording.] The source prints "a swap with a
  notional amount of \$68.92m million" and a sizing line "(80 years
  duration change × 5.6 equity value) / (7.0 -- 0.5 years)". The
  notional \$68.92m follows from 6.5N = 448; quoted as printed.
+ #strong[No separate non-KEY practice final.] The practice final exists
  only as the KEY (identical md5 in `docs/` and `exam/`). There is no
  unanswered practice-final paper in the sources, and no final-exam
  formula sheet, date, or room information in any of them.
