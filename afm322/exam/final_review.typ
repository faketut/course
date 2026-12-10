#set document(title: "AFM 322 Final Exam — Question-Type Playbook")
#set page(
  paper: "us-letter",
  margin: (x: 0.9in, y: 0.85in),
  footer: context align(center)[#counter(page).display()],
)
#set text(size: 10pt)
#set par(justify: true, leading: 0.68em, spacing: 0.75em)
#set heading(numbering: none, outlined: false)
#set raw(theme: none)

#align(center)[
  #text(size: 17pt, weight: "bold")[AFM 322 Final Exam — Question-Type Playbook]
  #v(2pt)
  #text(size: 11pt)[Solution frameworks for every question type on the final]
  #v(4pt)
  #text(size: 9pt)[Coverage per docs/final_guide.typ: Modules 9–13, plus the conventions and setups that Modules 1–8 carry forward.]
]

= How to use this document

Each *question type* has the same four-part layout:

+ *Framework* — the ordered steps to follow on any instance of the type.
+ *Formulas* — exactly what to put on the page, with the units.
+ *Traps* — the mistakes that cost marks, each drawn from a graded problem set in `docs/`.
+ *Mini-example* — a short instance built from the practice banks in `docs/` (Modules 1–13), worked through.

Source material: `docs/final_guide.typ` (Modules 9–13) and the practice banks in `docs/` (Modules 1–13). The final rehearses the midterm's structure — setup first, arithmetic second; `mid.typ` has a worked exam-ready setup.

= Question-Type Playbook

== Type 1 — FRA: set up, settle (arrears/upfront), verify the effective rate (Module 9)

*Framework.*
+ *Which side?* A borrower protecting against rising rates goes #text(weight: "bold")[long] (pays fixed, receives floating). A lender protecting against falling rates goes #text(weight: "bold")[short] (receives fixed, pays floating).
+ *Name the FRA by months*: a "2×5" FRA covers a 3-month loan starting in 2 months (rates reset at 2 months, cash settled at 5).
+ *Arrears settlement* (at loan end): long party receives (r_ref − r_FRA) × notional × d/360 (or × d/365; use the problem's day-count).
+ *Upfront settlement* (at loan start): divide by (1 + r_ref × d/360) — "tailed" settlement.
+ *Verify*: (interest at r_ref ± the borrower's spread) − FRA payoff, expressed as an annual effective rate, equals the locked rate.

*Formulas.*
\$
  $"arrears" = (r_"ref" - r_"FRA") times L times d/360, quad "upfront" = ((r_"ref" - r_"FRA") times L times d/360)/(1 + r_"ref" d/360)$
\$

*Traps.* (i) Sign: a long party *pays* when rates fall below the FRA rate. (ii) Upfront must be *smaller in magnitude* than arrears. (iii) Include the borrower's spread (SOFR + 250 bp) when computing the effective lending/borrowing rate, and annualise 90 days as 4 × 90/360 = 1.

*Mini-example* (practice final, Q1). BC Bank lends \$10m in 60 days for 90 days at SOFR + 2.5%; FRA rate 4%; SOFR at 60 days turns out to be 3.75%: it must *short* a 2×5 FRA. Payoff = 10m × (4% − 3.75%) × 90/360 = *\$6,250*. Effective annual lending rate = [10m × (3.75% + 2.5%) + 6,250 × 4] / 10m = *6.50%*, the locked rate.

== Type 2 — SOFR futures hedge (Module 9)

*Framework.*
+ SOFR futures are quoted as #text(weight: "bold")[100 − rate]. Buy (long) when hedging against *rising* rates; sell (short) when hedging against falling rates.
+ Contract value: one contract = \$1m notional for 3 months. 1 bp = \$1m × 0.0001 × 90/360 = \$25; one index point = 100 bp = *\$2,500*.
+ Number of contracts = notional / \$1m (term-matched), rounded.
+ Payoff = (price_change in index points) × 90/360 × 1/100 × notional, or equivalently (Δrate in bp) × \$25 × number of contracts.

*Traps.* The index/rate inversion (a *fall* in the quoted price is a *rise* in rates); the 90/360 factor; matching the futures expiry to the exposure (a 2-month exposure needs the near contract, not a 3-month one).

*Mini-example.* SOFR price 96 today (i.e. a 4% forward rate), 3.75% in 60 days ⇒ new price 96.25. Long 10 contracts (\$10m ÷ \$1m): payoff = (96.25 − 96) × 90/360 × 1/100 × \$10m = (0.25 bp × 100) × \$10m × 90/360/100 = \$6,250. Effective lending rate = [\$10m × (3.75% + 2.5%) + 4 × \$6,250] / \$10m = \$10,650,000 / \$10m = *6.50%* — the same lock-in as the FRA. (The practice KEY quotes 6.52% because it applies the futures gain at the *end* of the lending period as well; with daily settled futures the cash arrives immediately, so 6.50% is the correct locked rate for this convention.)

== Type 3 — Duration and duration-based hedging (Module 9)

*Framework.*
+ Duration of a single cash flow at time t: D = t. For a portfolio: D = Σ w_i D_i with weights equal to the PV share.
+ Duration-based hedge ratio: N^{×} = (D_A × V_A) ÷ (D_F × V_F) — match the *dollar duration*; the sign comes from the exposure direction (a holder of the asset goes #strong[short] futures).
+ Balance-sheet duration gap: ΔE ≈ −(D_A − D_L × L/A) × A × Δy; immunise by choosing derivatives whose dollar duration offsets the gap.

*Traps.* Use *modified* duration for a rate move of Δy (ΔP/P ≈ −D*Δy). Duration is in years; the hedge must match the *horizon*, not the maturity. Include the notional in all dollar durations.

*Mini-example.* A bank's assets have duration 4.5 (\$200m) and liabilities duration 2.0 (\$170m). ΔE/Δy ≈ −(4.5 × 200 − 2.0 × 170) = −(900 − 340) = −\$560m per unit yield. To immunise with a swap of duration 3.5 on notional N: 3.5 N = 560 ⇒ N = *\$160m* notional.

== Type 4 — Determining forward rates and the par swap rate from zero rates (Modules 9–10)

*Framework.*
+ Zero rates `z(T)` (continuously compounded) → discount factors `P(T) = e^(−z(T)T)` (convert first if quoted with discrete compounding).
+ Forward rate for `[T₁, T₂]`, continuous: `f × (T₂ − T₁) = z₂T₂ − z₁T₁`; discrete: `F = (P(T₁)/P(T₂) − 1) / (T₂ − T₁)`.
+ Par swap rate: `s = (1 − P(T_n)) / Σ δᵢ P(Tᵢ)` (annual fixed, δᵢ = year fraction of period i) — the coupon that values the swap at par.
+ Flat zero curve ⇒ forward curve and swap curve are flat and equal to the zero rate (except the first period: the first floating reset is already fixed).

*Traps.* A flat zero curve does *not* mean a flat forward curve as a general rule — it does only when the curve is truly constant. Mixing continuous and simple/quarterly is the classic error: convert *everything* to discount factors first.

*Mini-example.* Continuously compounded zero rates: 1y 4%, 2y 5%. Forward for year 2: f = (0.05 × 2 − 0.04 × 1)/1 = *6%* continuous. P(1) = 0.9608, P(2) = 0.9048; the 2-year annual par swap rate = (1 − 0.9048)/(0.9608 + 0.9048) = *5.10%*.

== Type 5 — Valuing a swap: FRA method vs bond method (Module 10)

*Framework.*
+ Set the payment dates from the *last reset* (if the reset was 1 month ago with quarterly payments, dates are 2, 5, 8, 11, 14 months).
+ Fixed leg: fixed rate / m × notional each period, discounted at the OIS/risk-free curve.
+ Floating leg: the *first* payment is already fixed by the previous reset — use the observed LIBOR/SOFR; every later payment is the forward rate (often given as flat).
+ FRA method: value = Σ net cash flows × discount factor. Bond method: value = fixed-leg bond value − floating-leg bond value (floating bond worth par at a reset date).
+ Both must give the same answer.

*Traps.* Using the forward rate for the *first* floating payment (the most common error, worth ~\$0.2m on the Module 10 Q1 example); discounting with the wrong curve (OIS for collateralised, then LIBOR for floating cash flows); confusing "receive fixed" vs "pay fixed" signs.

*Mini-example* (Module 10 Q1). Pay 3.6%, receive 3-month LIBOR, \$100m, 14 months remaining, reset 1 month ago at 3.2%, forward LIBOR 4%, OIS 3.8% cc. Fixed = 0.9m/quarter; float = 0.8m then 1.0m. Net PV = \$(0.10) + 0.09843 + 0.09750 + 0.09658 + 0.09566 = *+\$0.2888m*.

== Type 6 — Comparative-advantage swap setup (Module 10)

*Framework.*
+ Build the quality spread differential: each party borrows where it has the bigger relative advantage (e.g. AA-rated in fixed, BB-rated in floating).
+ Total gain to be split = (fixed-rate spread) − (floating-rate spread) in basis points.
+ Choose an allocation (often equal), then back out the rate each party pays: it must be better than its own funded cost by its share of the gain.
+ The intermediary (bank) pays/receives fixed and the floating side; state every leg so the arrows close.

*Traps.* Gains are shared, not grabbed; rate signs; only *net* exposures matter after each party's own debt service.

*Mini-example.* X can borrow fixed at 5% or floating at LIBOR + 0.5%; Y at 8% fixed or LIBOR + 1.5%. Spreads: 300 bp fixed, 100 bp floating ⇒ total gain 200 bp. Split equally (100 bp each): X borrows fixed at 5%, enters a swap paying LIBOR and receiving 5.9%; X's net cost = 5% + LIBOR − 5.9% = *LIBOR − 0.9%* (100 bp better than its own floating). Y borrows floating at LIBOR + 1.5%, pays 5.9% fixed in the swap, net *6.9% fixed* (100 bp better than its own fixed).

== Type 7 — Swaption valuation and synthetic callable/puttable bonds (Module 11)

*Framework.*
+ A *swaption* = option to enter a swap at a fixed rate K. Black's model on the forward swap rate: `V = A × [s₀ N(d₁) − K N(d₂)]` with `A = Σ δᵢ P(Tᵢ)` (the annuity), `d₁ = [ln(s₀/K) + σ²T/2]/(σ√T)`, `d₂ = d₁ − σ√T`. Receiver swaption values with the mirror formula.
+ Equivalent: a payer swaption = a *put* on a fixed-rate bond struck at par; a receiver swaption = a *call* on a fixed-rate bond struck at par.
+ Synthetic callable bond: issue a straight bond and #text(weight: "bold")[buy a receiver swaption] (or a payer swaption for puttable) on the same notional, so the issuer can call when rates fall.
+ Put-call parity for swaptions: `c + V = p` (values of call/put swaptions plus the forward swap).

*Traps.* Use the swap's annuity `A` as the "notional" in Black's formula, not a discount factor; the strike K is a *rate*, not a price; payer swaption is a bond *put*, not a call (rates up = bond down); and sign of the payoff at expiry: `(s_T − K) × A` for the payer.

*Mini-example.* A 2-year receiver swaption on a 3-year swap, forward swap rate 5%, strike 5%, σ = 20%, annuity A = 2.72. d₁ = 0.1, d₂ = −0.047; value ≈ 2.72 × [0.05 × 0.5398 − 0.05 × 0.4812] = *0.08 per unit notional* — equal, by parity, to the payer swaption's value when the strike equals the forward.

== Type 8 — Caps and floors: payoffs, Black-76 pricing, collar construction (Module 12)

*Framework.*
+ A cap = strip of caplets; the cap rate R₀ is the strike; the underlying is the period forward rate F₀ with volatility σ to the *reset* date t₀.
+ *Black-76 caplet:* `L × δ × P(t₁) × [F₀ N(d₁) − R₀ N(d₂)]`; floorlet: `L × δ × P × [R₀ N(−d₂) − F₀ N(−d₁)]`; `d₁ = [ln(F₀/R₀) + σ²t₀/2]/(σ√t₀)`, `d₂ = d₁ − σ√t₀`.
+ *Cash flow tracking:* interest and caplet payoffs use the rate observed at the *previous reset*; the payment happens one period later.
+ *Collar:* a borrower buys a cap at R_K and sells a floor at R_F. To make the collar *free* (zero premium), choose R_F so that the floor premium received equals the cap premium paid. A floor–cap collar with both strikes equal is a pair of long/short options around the same level.

*Traps.* Volatility accrues to the *reset* date t₀ but discounting runs to the *payment* date t₀₊₁ — mixing them is the classic error; the cap rate and forward rate must be in the same compounding — usually convert to a percentage per period; the day count (÷360 for SOFR); to build a *zero-cost* collar, solve the strike equality of the two Black prices, not the rates.

*Mini-example* (Module 12 Q1). Caplet, \$1,000 principal, δ = 0.25, F₀ = 12%, R₀ = 13%, σ = 12%, t₀ = 1.5, t₀₊₁ = 1.75, P = e^(−0.115 × 1.75) = 0.8177. d₁ = −0.4711 → N = 0.3188; d₂ = −0.6181 → N = 0.2683. Value = 1,000 × 0.25 × 0.8177 × [0.12 × 0.3188 − 0.13 × 0.2683] = *\$0.69*.

== Type 9 — CDS: cash flows, premiums, settlement (Module 13)

*Framework.*
+ Premium leg = periodic premiums up to default + accrued premium from the last payment date to default.
+ Default leg: under *physical settlement* the seller pays face value of the defaulted bond and receives the bond (which it sells for its recovery value); under *cash settlement* the seller pays notional × (1 − recovery).
+ Both give the same *net* cash flow: net = premiums received − L × (1 − R).
+ Pricing intuition: the CDS premium should earn the bond yield less the risk-free rate; if the premium is too high/low, an arbitrage between bond + CDS gives a riskless excess return.

*Traps.* Accrued premium (2 months of the half-year) is easy to forget; the notional for the default leg is the *remaining* notional (for an amortising reference asset); CDX index trades are quoted per notional with upfront payment plus running spread.

*Mini-example* (Module 13 Q1). \$300m notional, 60 bp, semi-annual, default at 4y2m, recovery 40%. Premiums: 8 × 0.9m = 7.2m + accrued 0.3m = *\$7.5m*. Physical: −300m + 120m = −180m → net *−\$172.5m*. Cash: −180m → net *−\$172.5m*.

== Type 10 — Conventions, conversions, and "which compounding?" (final_guide overall tips)

+ *Continuous ↔ discrete:* `e^r = 1 + APR/m` to the `m`; annual effective `i = e^r − 1`; semi-annual `i₂ = 2(e^(r/2) − 1)`; the continuously compounded rate is always *below* the effective annual rate for positive rates.
+ *Rate units:* basis points when hedging notional amounts (1 bp on \$1m for 90 days = \$25); percentage points when quoting strike/forward rates.
+ *Flat curves:* if the zero curve is flat at z, then discount factors are `e^(−zT)`, forward rates are all z, and the par swap rate is z with a slight first-period exception (the first floating reset is already fixed).
+ *Check every answer's units:* dollars vs dollars per unit; % vs bp; notional × δ; the exam instructs 4 decimal places for percentages and 2 for dollars.

== Type 11 — "Design the hedge" (structure setup, not just numbers)

The final_guide explicitly warns: know how to *setup* hedges/structures, not just evaluate them. Template that answers almost every "design" question:

+ #text(weight: "bold")[Exposure]: buy or sell the underlying? Damaged by rising or falling prices? Fixed rates?
+ #text(weight: "bold")[Instrument]: call/futures/swap for the rising-price side; put for the falling side; a collar to reduce cost; a swaption for optionality; a CDS for credit.
+ #text(weight: "bold")[Direction]: long protects against increases (for a buyer), short protects against decreases (for a holder).
+ #text(weight: "bold")[Size]: quantity ÷ contract size × hedge ratio; notional matching; beta or duration adjustment.
+ #text(weight: "bold")[Maturity]: match the exposure date ("2×5" FRA for a 3-month loan in 2 months).
+ #text(weight: "bold")[Verification]: compute the effective rate/price under two or three scenarios and show it is (nearly) constant.
+ #text(weight: "bold")[Cost/limits]: premium outlay, margin calls, assignment risk, basis risk.

== Exam checklist distilled from the midterm grading

+ Show the *structure* before the arithmetic (positions, dates, signs) — several marks were lost for missing work even when the final number was right.
+ Round *rates* to 4 decimal places, *dollars* to 2 (instruction from the exam cover); intermediate tree values to 2 dp when told.
+ Watch two multipliers: × 100 shares per contract and × number of contracts.
+ In tables of strategies, fill *every* column (premium *received* has the opposite sign to premium *paid*).
+ When a premium is mispriced, prove the arbitrage with a payoff table, not a sentence.
+ For margin and basis questions, state the direction test explicitly ("a long loses when the price falls").
+ When the question asks "which strategy minimizes the probability of a shortfall", compute each strategy's *effective cost* and compare to the break-even = revenue ÷ quantity.
+ Do not present a hedge recommendation without naming the instrument, the position, the number of contracts, and the maturity.
