#set document(title: "AFM 322 Midterm — Complete Solutions")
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
  #text(size: 17pt, weight: "bold")[AFM 322 Fall 2026 Midterm — Complete Solutions]
  #v(2pt)
  #text(size: 11pt)[Questions restated · Worked answers · Grading notes]
  #v(4pt)
  #text(size: 9pt)[Original: 120 marks scored 94.7 (78.9%). Every part is re-solved below in full.]
]

= How to use this document

Every question of the midterm is restated, then solved in exam-ready form: the decision, the numbers, the formula, the answer in the requested units. Where the graded script lost marks, a line marked *Grading note* or *Grading trap* flags the fix.

The companion document `final_review.typ` is the question-type playbook (Modules 9–13) that the final is built from.

= Questions and Solutions

== Question 1 (60 marks) — Copper Kettle Coffee Co.: risk management with derivatives

*Setup.* You advise Copper Kettle Coffee Co. (CKC), a small family-owned US coffee roaster: a couple of cafés (Seattle, Charleston) but mostly roasting and wholesale of the Copper Roast. CKC has substantial debt from acquiring the roastery and café real estate. In three months it must buy 120,000 lb of green coffee. Each option or futures contract covers 100 lb. Prices below are per lb.

Contract facts used throughout (hypothetical, as given): call struck at \$25 costs \$0.75; put struck at \$25 costs \$0.75; futures price for 3-month delivery is \$25.

==== (a) Hedging candidates among six risks (6 marks)

*Question.* For each risk, briefly explain why CKC would or would not consider hedging/insurance: (1) rising interest rates on debt; (2) roastery worker shortages in a competitive market; (3) consumer shift to ready-to-drink energy beverages; (4) short-term global turmoil raising cost of oil and shipping; (5) contamination/mould recall risk; (6) natural disasters (climate change) destroying the Charleston café.

*Solution.* The test is #text(weight: "bold")[whether the outcome is (i) outside management's control and (ii) a price-like, transferable risk]. Risks the firm can influence should be *mitigated operationally*, not hedged: hedging them would also create moral hazard.

#table(
  columns: (0.9fr, 2.1fr, 0.9fr),
  stroke: 0.4pt + luma(150),
  inset: 6pt,
  align: (left, left, left),
  [*Risk*], [*Reasoning*], [*Verdict*],
  [(1) Rising interest rates], [Rate is an external market price on the debt; a floating/fixed swap or a futures overlay transfers it. Two-sided and continuous — a derivative fits.], [*Hedge* (interest-rate swap / futures)],
  [(2) Worker shortages], [Labour availability is partly driven by CKC's own pay, training and retention policy — management can act on it.], [*Not a hedge*: manage/mitigate operationally],
  [(3) Consumer shift to RTD energy drinks], [Demand for CKC's roast depends on marketing, product mix, pricing. A *marketing/strategy* risk, not a financial one.], [*Not a hedge*: strategy],
  [(4) Oil & shipping costs from global turmoil], [Freight is a market price CKC cannot influence; energy/freight futures can lock it in.], [*Hedge* (energy/freight futures)],
  [(5) Contamination / recall], [Controllable through food-safety process, testing, traceability — the firm's job. Recall loss is also low-probability/high-severity.], [*Not a price hedge*: the sensible overlay is *insurance*, not a derivative (product-liability/contamination cover)],
  [(6) Natural disasters destroying the café], [Outside CKC's control and a low-probability, high-severity loss.], [*Insure*, not hedge — hedging instruments do not cover physical loss],
)

*Grading note.* Part marks come from giving a reason, not just a verdict; the safest phrasing is "not a hedge — mitigate/insure, because …".

==== (b) Why hedging green coffee helps budgeting (3 marks)

*Question.* Briefly explain at least one reason why it may be advantageous for CKC to hedge a rise in green coffee prices for the budgeting process.

*Solution.* Hedging locks in the purchase price now, which makes the budget deterministic on its largest volatile input. Benefits, all of which require a *market imperfection* to create value (in a frictionless market hedging is zero-NPV):

+ *Fewer surprises → less financial distress risk.* A predictable cost avoids cash shortfalls and the dead-weight costs of distress (or having to raise financing on short notice at bad terms).
+ *Focus on controllable levers.* Management does not have to adjust staffing or pricing every time coffee moves; the operating plan can be set once.
+ *Performance measurement.* Managers can be evaluated against a budget not driven by a price they cannot influence.
+ *Reduced under/over-investment.* Cash available for a good project is more predictable, which avoids passing up positive-NPV investment.

A price *forecast* ("prices will fall") is not a hedging rationale.

==== (c) Position and number of contracts for each instrument (4 marks)

*Question.* CKC needs 120,000 lb in three months. Identify the appropriate long/short position for CKC as a prospective *purchaser* for each of: (i) the \$25 call, (ii) the \$25 put, (iii) the \$25 futures. Compute the number of contracts.

*Solution.* CKC *buys* the commodity, so it is exposed to #text(weight: "bold")[rising] prices. Any hedge must gain when prices rise.

#table(
  columns: (0.9fr, 0.7fr, 2.4fr),
  stroke: 0.4pt + luma(150),
  inset: 6pt,
  align: (left, left, left),
  [*Instrument*], [*Position*], [*Why this is a hedge*],
  [Call (strike \$25, premium \$0.75)], [*Long*], [Right to buy at \$25; gains dollar-for-dollar above \$25 — exactly the state that hurts CKC.],
  [Put (strike \$25, premium \$0.75)], [*Short*], [Do *not* use this as the hedge. A short put gains when coffee falls, i.e. in the state where CKC is already fine, and loses when coffee rises — it *doubles* the exposure. (It does collect premium: that is a yield strategy, not a hedge.)],
  [Futures (F = \$25)], [*Long*], [Locks in the purchase at \$25; gains as F rises.],
)

*Contracts.* N = 120,000 lb ÷ 100 lb per contract = #text(weight: "bold")[1,200 contracts] (all three instruments; quantity is independent of the instrument).

*Grading note.* Naming the position is half the part; the division by 100 is the other. The put answer is a trap: the question asks for the position *relevant to a purchaser*, and a short put protects nothing on the purchase side.

==== (d) Strategy P&L tables (15 marks)

*Question.* Complete the three tables (call options, put options, futures) showing, for 120,000 lb and expiry prices of \$23/\$24/\$25/\$26/\$27: total unhedged cost of the coffee; total premiums; total derivative payoff; net cost. Ignore the time value of money.

*Solution framework.* Four lines, computed for each expiry price `S_T`:

+ Unhedged cost = `S_T × 120,000`.
+ Total premiums = premium per lb × 120,000 (paid if long the option; *received* if short, so it enters with the opposite sign).
+ Derivative payoff = payoff per lb at expiry × 120,000, using the *course convention* payoff = max(S_T − K, 0) for a long call and −max(S_T − K, 0) for a short call; max(K − S_T, 0) for a long put; −max(K − S_T, 0) for a short put. The futures payoff is (F_T − F₁) × 120,000, which for a 3-month contract at expiry equals (S_T − F₁) × 120,000.
+ Net cost = unhedged cost + premiums paid − premiums received − derivative payoff.

*Long call, K = \$25, premium \$0.75 (total \$90,000):*

#table(
  columns: (0.6fr, 1.1fr, 1fr, 1.1fr, 1.1fr),
  stroke: 0.4pt + luma(150),
  inset: 5pt,
  align: center,
  [*S_T*], [*Unhedged cost*], [*Total premium*], [*Derivative payoff*], [*Net cost*],
  [\$23], [\$2,760,000], [\$90,000], [\$0], [#text(weight: "bold")[\$2,850,000]],
  [\$24], [\$2,880,000], [\$90,000], [\$0], [#text(weight: "bold")[\$2,970,000]],
  [\$25], [\$3,000,000], [\$90,000], [\$0], [#text(weight: "bold")[\$3,090,000]],
  [\$26], [\$3,120,000], [\$90,000], [\$120,000], [#text(weight: "bold")[\$3,090,000]],
  [\$27], [\$3,240,000], [\$90,000], [\$240,000], [#text(weight: "bold")[\$3,090,000]],
)

Off-the-money rows (S_T ≤ 25) cost the premium and the market price; above 25 the total is fixed at 3,090,000 = (25 + 0.75) × 120,000 — the #text(weight: "bold")[cap of \$25.75/lb].

*Short put, K = \$25, premium \$0.75 (total \$90,000 received):*

#table(
  columns: (0.6fr, 1.1fr, 1fr, 1.1fr, 1.1fr),
  stroke: 0.4pt + luma(150),
  inset: 5pt,
  align: center,
  [*S_T*], [*Unhedged cost*], [*Total premium*], [*Derivative payoff*], [*Net cost*],
  [\$23], [\$2,760,000], [−\$90,000], [−\$240,000], [#text(weight: "bold")[\$3,090,000]],
  [\$24], [\$2,880,000], [−\$90,000], [−\$120,000], [#text(weight: "bold")[\$3,090,000]],
  [\$25], [\$3,000,000], [−\$90,000], [\$0], [#text(weight: "bold")[\$2,910,000]],
  [\$26], [\$3,120,000], [−\$90,000], [\$0], [#text(weight: "bold")[\$3,030,000]],
  [\$27], [\$3,240,000], [−\$90,000], [\$0], [#text(weight: "bold")[\$3,150,000]],
)

A short put buys *downside* protection only: it caps the cost at \$25.75 when coffee *falls* and leaves the up-tail fully exposed (cost rises with price above \$25). As a purchaser, CKC should not be short the put.

*Long futures, F₁ = \$25:*

#table(
  columns: (0.6fr, 1.1fr, 1fr, 1.1fr, 1.1fr),
  stroke: 0.4pt + luma(150),
  inset: 5pt,
  align: center,
  [*S_T*], [*Unhedged cost*], [*Total premium*], [*Derivative payoff*], [*Net cost*],
  [\$23], [\$2,760,000], [\$0], [−\$240,000], [#text(weight: "bold")[\$3,000,000]],
  [\$24], [\$2,880,000], [\$0], [−\$120,000], [#text(weight: "bold")[\$3,000,000]],
  [\$25], [\$3,000,000], [\$0], [\$0], [#text(weight: "bold")[\$3,000,000]],
  [\$26], [\$3,120,000], [\$0], [\$120,000], [#text(weight: "bold")[\$3,000,000]],
  [\$27], [\$3,240,000], [\$0], [\$240,000], [#text(weight: "bold")[\$3,000,000]],
)

The futures locks the cost at exactly \$25 × 120,000 = \$3,000,000 in every state — a perfect hedge but with no upside if coffee falls.

*One-line comparison of the three:* call → cost ≤ \$3,090,000 and follows the market down; short put → cost ≤ \$3,090,000 only when it falls, up-tail unprotected; futures → exactly \$3,000,000.

==== (e) The put premium is actually \$1.05 (4 marks)

*Question.* Just for (e), suppose the put premium is actually \$1.05/lb, everything else the same (ignore time value of money). What opportunity exists and how would you take advantage? Prove your plan works and give the net cost of the coffee.

*Solution.* A \$25-strike put and a \$25-strike call on the same underlying with the same 3-month maturity must, ignoring interest, satisfy #text(weight: "bold")[put-call parity] `c − p = S₀ − K` (no dividends). Here the call costs \$0.75 and the put is quoted at \$1.05, so `c − p = −0.30` while `S₀ − K = S₀ − 25`. If the spot is around \$25, the put is #text(weight: "bold")[expensive] relative to the call: a #text(weight: "bold")[conversion] earns the mispricing.

*Plan (risk-free cash-and-carry):*
+ #text(weight: "bold")[Sell] 1,200 puts at \$1.05, receive \$126,000.
+ #text(weight: "bold")[Buy] 1,200 calls at \$0.75, pay \$90,000.
+ #text(weight: "bold")[Buy] 120,000 lb in the spot market at S₀ and carry it 3 months (ignore carrying cost as instructed), paying 120,000 × S₀.

*Proof the plan is risk-free.* Use the payoff table and the parity identity, not three sentences of prose.

#table(
  columns: (1.5fr, 1fr, 1fr),
  stroke: 0.4pt + luma(150),
  inset: 6pt,
  align: (left, left, left),
  [*Position (per lb)*], [*S_T < 25*], [*S_T > 25*],
  [Long call, K = 25], [0], [S_T − 25],
  [Short put, K = 25], [−(25 − S_T) = S_T − 25], [0],
  [Lend 25 at the risk-free rate], [25], [25],
  [*Total*], [*S_T*], [*S_T*],
)

The package "long call + short put + lending K" is worth exactly S_T in every state — it replicates one pound of coffee. By the law of one price its cost today must equal the spot price, which is the parity relation c − p + K = S₀, i.e. c − p = S₀ − K.

*Applying it.* The quoted put is too rich: c − p = 0.75 − 1.05 = −0.30, while parity requires S₀ − 25. With S₀ = 25, the parity price of the put is c + (K − S₀) = 0.75, so the put is overpriced by 0.30 per lb. A cheap call and a rich put means the replicating package is cheaper than the stock, so *buy the package and short the stock*:

+ Go long the call at 0.75, short the put at 1.05, and short 1 lb of stock at 25 for every lb; invest the 25 proceeds at the risk-free rate.
+ At expiry: long call + short put = S_T − 25; short stock = −S_T; the invested 25 becomes 25. Sum = 0 in every state — a pure arbitrage.
+ Today's cash flow = (1.05 − 0.75) + 25 − 25 = 0.30 per lb, i.e. \$36,000 on 120,000 lb, with no future obligation.

How CKC uses it: it wants the coffee, so it takes the *other* leg — buys the call and sells the put for a 0.30 per lb credit, then buys the coffee in the spot market today and stores it (carrying cost ignored, as instructed). The 0.30 credit is free: at expiry, long call + short put + coffee held is worth S_T + (S_T − 25), and the stock was bought with the 25 the firm would otherwise have lent, so the net position matches the naive plan minus \$36,000.

#text(weight: "bold")[Net cost of the coffee] = 25 × 120,000 − 36,000 = \$2,964,000.

*Grading trap.* The \$0.30/lb mispricing exists only if the spot is \$25. If the question gives no spot, state the parity condition, show the arbitrage table, and present the answer as a function of S₀: captured amount = (p − c) + S₀ − K = S₀ − 24.70 per lb.

==== (f) Margin on the futures hedge (5 marks)

*Question.* Suppose CKC uses the futures hedge from (d). Initial margin \$300,000, maintenance margin \$180,000; futures prices move in \$0.01/lb steps; a call triggers only when the balance falls below maintenance. (i) What is the highest futures price that would cause a margin call? (ii) If that happened at the end of a trading day, what must CKC do?

*Solution (i).* The rule is the standard cushion → price move → direction → trigger-price chain.

+ Cushion per whole position: \$300,000 − \$180,000 = \$120,000.
+ Position: long 1,200 contracts × 100 lb = 120,000 lb. A loss of \$120,000 on 120,000 lb corresponds to a price move of \$120,000 ÷ 120,000 lb = #text(weight: "bold")[\$1.00/lb].
+ Direction: CKC is #text(weight: "bold")[long], so it loses when the price #text(weight: "bold")[falls]; the account is debited when F drops.
+ Trigger: F ≤ \$25.00 − \$1.00 = #text(weight: "bold")[\$24.00/lb].

Check at F = 24.00: loss = (25.00 − 24.00) × 120,000 = \$120,000, balance = 300,000 − 120,000 = \$180,000 = maintenance, and the call occurs when the balance is *below*, so it is triggered just below \$24.00 (at the next \$0.01 step down, i.e. \$23.99).

*Solution (ii).* CKC is required to restore the account to the *initial* margin level on the next business day: pay in \$300,000 − (current balance) — a variation/margin call of at least \$120,000 at the trigger point (more as the price falls further below \$24.00 before funding).

*Grading trap.* A long loses on falls; do not add. Round the answer to the price increment and state the direction check.

==== (g) Early close-out with basis risk (10 marks)

*Question.* Using the futures hedge but with the 3-month maturity, CKC's demand rises and it buys the coffee *2 months* early. It therefore closes the futures at the end of 2 months and buys coffee on the spot market. When CKC closed out, the futures price was \$26 and the spot price \$25.40. At the start of the hedge spot and the budgeted purchase price were both \$25. Define basis = spot − futures. (i) Effective cost of the coffee? (ii) Gain/loss from the change in basis? (iii) Business gain/loss?

*Solution (i).* Effective purchase price = S₂ − (F₂ − F₁) = 25.40 − (26.00 − 25.00) = #text(weight: "bold")[\$24.40/lb], so the total cost = 24.40 × 120,000 = #text(weight: "bold")[\$2,928,000].

Short derivation: pay S₂ for the coffee, receive (F₁ − F₂) on the long futures = 25 − 26 = −\$1.00/lb, net 25.40 − 1.00 = 24.40.

*Solution (ii).* Basis at the start b₁ = S₁ − F₁ = 25 − 25 = \$0. Basis at close b₂ = 25.40 − 26.00 = −\$0.60. #text(weight: "bold")[Change in basis = b₂ − b₁ = −\$0.60/lb], i.e. a loss of 0.60 × 120,000 = #text(weight: "bold")[\$72,000]. (This is exactly the gap between the locked price 25 and the realized 24.40.)

*Solution (iii).* Compare the hedged cost with the budget. Budgeted cost = 25 × 120,000 = 3,000,000; realized cash paid = spot cost 25.40 × 120,000 = 3,048,000 minus the futures gain (F₁ − F₂) × 120,000 = (25 − 26) × 120,000 = −120,000, so 3,048,000 − 120,000 = 2,928,000. Equivalently, the effective price is 24.40 per lb (from part i).

#text(weight: "bold")[Business gain] = 3,000,000 − 2,928,000 = #text(weight: "bold")[72,000 gain] against the budget (0.60 per lb below the budgeted 25.00).

#text(weight: "bold")[Reconciling the three parts.] The basis change (b₂ − b₁ = −0.60) is a *loss of 72,000 relative to a perfect futures hedge at F₁*, and it is also why the effective price is F₁ + b₂ = 25.00 − 0.60 = 24.40 rather than exactly 25.00. Because CKC closes the futures *before* the contract matures, the futures price at close (26) and the spot (25.40) need not converge, so the hedge locks in *the futures price plus the basis at close*, not the futures price itself: that residual is basis risk. Here the basis moved in CKC's favour on the *purchase* (a lower effective cost, i.e. a business gain against the 25.00 budget), while the hedge itself lost 120,000. State both numbers with their signs.

*Grading trap.* Answer (ii) and (iii) with explicit signs, and name the identity #text(weight: "bold")[effective price = F₁ + b₂] before substituting any numbers.

==== (h) Scenario analysis: which hedge minimizes shortfall risk (15 marks)

*Question.* For each independent scenario, treat net revenues (fixed cash available after all costs but before buying coffee) as given; compare long calls, short puts, long futures and no hedge; recommend the strategy minimizing the probability of a cash shortfall. Prices: call \$0.75, put \$0.75, futures \$25.

*Framework.* Cash at 3 months = revenue − cost of coffee + hedge payoff − premiums. A shortfall occurs when this is negative. Equivalently, with revenue fixed, a shortfall happens iff the *effective cost per lb* exceeds revenue / 120,000 = the *break-even price*. So:

+ For each hedge, compute the effective cost *as a function of S_T*, and ask: in what region of S_T does it exceed the break-even?
+ The hedge that is cheapest in the states the firm cannot survive (the damaging tail) minimizes shortfall risk — even if it is not the cheapest on average.

(i) *CKC does not expect much cash in the next three months.*
A thin cash cushion means the firm cannot fund margin variation or be assigned on a short put. Long futures require daily variation margin and can force a cash drain exactly in the bad state; a short put adds obligation to buy. A #text(weight: "bold")[long call] pays out only when needed and costs only the fixed premium — #text(weight: "bold")[recommend long call]. It is the only structure whose worst-case cash outflow is the premium.

(ii) *Largest customer (≈ half of volume) may move to a competitor; demand may drop substantially.*
If revenue falls, CKC is *exposed to lower demand only*: the revenue side is damaged, so preserving downside cash matters. A long call again caps the cost of coffee at 25.75 while costing only the premium. But note the interaction: if demand falls, CKC may buy *less* coffee (the problem states 120,000 lb is required, so ignore volume risk), and the revenue line is what falls. The recommended structure still holds: #text(weight: "bold")[long call] (protection with no obligation), because a short put would add losses in exactly the state where the customer leaves.

(iii) *Revenue fixed at 3,030,000.* Break-even price = 3,030,000 ÷ 120,000 = #text(weight: "bold")[25.25 per lb]. Write each strategy's effective cost (cost of coffee plus net premium, less hedge payoff) and compare to 25.25:

#table(
  columns: (0.9fr, 1.5fr, 1.6fr),
  stroke: 0.4pt + luma(150),
  inset: 5pt,
  align: (left, left, left),
  [*Strategy*], [*Effective cost / lb*], [*Shortfall when*],
  [Long call], [S_T + 0.75 for S_T ≤ 25; 25.75 above], [always: at best 25.75 > 25.25],
  [Short put], [S_T − 0.75 for S_T ≤ 25; rising with S_T above 25], [S_T > 25.25 above the strike; and S_T > 26 in practice],
  [Long futures], [25.00 in every state], [never: 25.00 < 25.25],
  [No hedge], [S_T], [S_T > 25.25],
)

#text(weight: "bold")[Recommend long futures.] It is the only structure whose cost (25.00) is certain and below the break-even (25.25) in every state, so the probability of a shortfall is zero. The call caps the cost at 25.75 — *above* the break-even — so it still fails in the most expensive states. A short put adds losses exactly when coffee rises.

(iv) *Revenue fixed at 2,880,000.* Break-even price = 2,880,000 ÷ 120,000 = #text(weight: "bold")[24.00 per lb].

#table(
  columns: (0.9fr, 1.5fr, 1.6fr),
  stroke: 0.4pt + luma(150),
  inset: 5pt,
  align: (left, left, left),
  [*Strategy*], [*Effective cost / lb*], [*Shortfall when*],
  [Long call], [S_T + 0.75 for S_T ≤ 25; 25.75 above], [S_T > 23.25],
  [Short put], [S_T − 0.75 for S_T ≤ 25 (premium received); S_T − 0.75 above], [S_T > 24.75],
  [Long futures], [25.00], [always: 25.00 > 24.00],
  [No hedge], [S_T], [S_T > 24.00],
)

#text(weight: "bold")[Recommend short put.] Its survival region (S_T < 24.75) is the widest: the premium received lowers the cost in the cheap states, which is where the concern now is. Note the honest caveat — a short put leaves the up-tail open, and it is only appropriate if CKC can fund the obligation to buy. The futures is the *worst* choice here because 25.00 already exceeds revenue per lb; long futures only wins when revenue comfortably exceeds the forward price.

(v) *CKC can pass all cost increases through to customers without losing volume.* The coffee price is then fully and immediately passed on: CKC's net exposure is zero, so there is nothing to hedge. Hedging would only add premium cost and complexity (and, as the tables show, can itself create a shortfall). #text(weight: "bold")[Recommend no hedge] — the pricing power is the natural hedge.

*The general pattern behind (iii)–(v).* With revenue fixed at R and 120,000 lb required, break-even = R ÷ 120,000. Compute each strategy's effective cost and its maximum over the states you care about; the strategy with the largest region of S_T in which cost < break-even minimizes shortfall risk. When revenue is well above the forward price, a certain cheap cost (long futures) wins; when revenue is *below* the forward price, only a premium-receiving structure can push the cost down, so a short put wins — at the price of up-side risk.

== Question 2 (40 marks) — European put: two-period binomial tree, delta hedging, Black-Scholes

*Setup.* A European put: S = 60, K = 62, r = 4% continuously compounded, σ = 36%, dividend yield q = 0, T = 2 weeks. Each contract covers 100 shares; option prices are quoted per share. For this question only, round intermediate answers to two decimal places.

=== (a) Two-period binomial tree (26 marks)

*Question.* Construct a two-period binomial tree for the stock and price the put, showing stock price, delta and option price at each node.

*Solution.* Each period is Δt = 1 week = 1/52 year. Use the standard (Cox–Ross–Rubinstein) parameters that match the Black-Scholes limit:

$u = e^(σ sqrt(Delta t))$, $d = 1/u$, $p = (e^((r-q)Delta t) - d)/(u - d)$, and discount each step by $e^(-r Delta t)$.

Compute the parameters:
+ $σ sqrt(Delta t) = 0.36 times sqrt(1 slash 52) = 0.36 times 0.1387 = 0.04993$, so $u = e^(0.04993) = 1.0512$ and $d = 1 slash 1.0512 = 0.9513$.
+ $e^(r Delta t) = e^(0.04 slash 52) = 1.00077$.
+ $p = (1.00077 - 0.9513)/(1.0512 - 0.9513) = 0.04947 slash 0.0999 = 0.4952$; $1 - p = 0.5048$.
+ Discount factor per step: $e^(-0.04 slash 52) = 0.99923$.

*Stock tree.*

#table(
  columns: (1fr, 1fr, 1fr),
  stroke: 0.4pt + luma(150),
  inset: 5pt,
  align: center,
  [t = 0], [t = 1], [t = 2],
  [S₀ = 60.00], [S_u = 63.07], [S_uu = 66.30],
  [], [S_d = 57.08], [S_ud = 60.00],
  [], [], [S_dd = 54.30],
)

(S_u = 60 × 1.0512 = 63.07, S_d = 60 × 0.9513 = 57.08, S_uu = 63.07 × 1.0512 = 66.30, S_ud = 63.07 × 0.9513 = 60.00, S_dd = 57.08 × 0.9513 = 54.30.)

*Put values at expiry.* $f_T = max(K - S_T, 0)$ with K = 62:
+ at S_uu = 66.30: f = 0.
+ at S_ud = 60.00: f = 62.00 − 60.00 = 2.00.
+ at S_dd = 54.30: f = 62.00 − 54.30 = 7.70.

*Delta at each node.* $Delta = (f_u - f_d)/(S_u - S_d)$:

#table(
  columns: (auto, 1fr, 1fr, 1fr),
  stroke: 0.4pt + luma(150),
  inset: 5pt,
  align: (left, left, left, left),
  [*Node*], [*S*], [*f (recomputed)*], [*Delta*],
  [u (t=1)], [63.07], [$e^(-r Delta t)(0.4952 × 0 + 0.5048 × 2.00) = 1.01$], [$(0 - 2.00)/(66.30 - 60.00) = -0.32$],
  [d (t=1)], [57.08], [$0.99923(0.4952 × 2.00 + 0.5048 × 7.70) = 4.87$], [$(2.00 - 7.70)/(60.00 - 54.30) = -1.00$],
  [root (t=0)], [60.00], [$0.99923(0.4952 × 1.01 + 0.5048 × 4.87) = 2.96$], [$(1.01 - 4.87)/(63.07 - 57.08) = -0.64$],
)

#text(weight: "bold")[Answer: the put is worth 2.96 per share, i.e. 296 per contract.]

*Grading note* (from the graded script, −2). Rounding the *stock* values to two decimals is fine, but the deltas and option values must be computed from the *unrounded* stock prices, and every intermediate value must be shown. Rounding S_ud to 60.00 makes the middle node look at-the-money, which changes the deltas by a cent or two and propagates.

=== (b) Market-maker delta hedging (7 marks)

*Question.* A market-maker is short 90 put contracts priced above. It delta hedges, and the stock follows S₀ → S_u → S_ud. (i) How many shares long or short at the start of the first week? (ii) What does it buy or sell at the end of the first week? (iii) What must it do at the end of the second week?

*Solution.* Short 90 contracts × 100 shares = 9,000 shares' worth of puts, so the position delta is −9,000 × Δ, and the hedge is to trade the *opposite* number of shares.

(i) *Start.* Position delta = −9,000 × (−0.64) = +5,760. To be delta-neutral the market-maker must be *short* 5,760 shares (the hedge offsets the long delta). Answer: short 5,760 shares.

(ii) *End of week 1, along S_u.* The option delta at the u node is −0.32 (the put is less in-the-money up there, so the short position's delta becomes −9,000 × (−0.32) = +2,880). The hedge therefore needs only 2,880 shares short, i.e. the market-maker *buys back* 5,760 − 2,880 = *2,880 shares*.

(iii) *End of week 2, at S_ud = 60.00.* The option expires: the put is in the money by 62 − 60 = 2.00 per share, so the market-maker pays the buyer 9,000 × 2.00 = *18,000*. The hedge then has no delta to hold — the short shares position is closed out after the payoff. Answer: pay the exercise on 90 contracts (18,000) and unwind the remaining 2,880 short shares.

*Grading note.* The graded script answered (iii) in words ("the put is in the money, so the market-maker is obliged to pay the seller") without the 18,000 — half credit. State the dollar amount.

=== (c) Black-Scholes-Merton cross-check (6 marks)

*Question.* Price the puts with Black-Scholes as of the start of week 1. Compute d₁ and d₂; you may use N(−d₁) = 0.6581 and N(−d₂) = 0.6837.

*Solution.* T = 2 weeks = 2/52 = 0.03846 years. With q = 0:

$d_1 = (ln(S_0 slash K) + (r + σ^2 slash 2)T)/(σ sqrt(T))$, $d_2 = d_1 - σ sqrt(T)$.

+ $ln(60 slash 62) = ln(0.96774) = -0.03279$; $σ^2 slash 2 = 0.0648$; $(0.04 + 0.0648) times 0.03846 = 0.004031$.
+ $d_1 = (-0.03279 + 0.004031)/(0.36 times 0.19612) = -0.02876 slash 0.07060 = -0.4074$.
+ $d_2 = -0.4074 - 0.07060 = -0.4780$.

$p = K e^(-r T) N(-d_2) - S_0 N(-d_1) = 62 times e^(-0.00154) times 0.6837 - 60 times 0.6581$.
+ $e^(-0.00154) = 0.99846$; $62 times 0.99846 times 0.6837 = 42.32$; $60 times 0.6581 = 39.49$.
+ $p = 42.32 - 39.49 = 2.83$ per share.

#text(weight: "bold")[Answer: 2.83 per share] — close to the 2.96 from the two-period tree; the tree converges to this value as n grows (part d).

=== (d) 336 periods (1 mark)

*Question.* If the tree were extended to 336 periods of 1 hour each, what price would you expect?

*Solution.* The CRR tree converges to the Black-Scholes price as the number of periods increases, so expect approximately *#text(weight: "bold")[2.83]* — the Black-Scholes value, not 2.96.

== Question 3 (10 marks) — Short box spread

*Setup.* Options on one underlying, all with 1-year maturity, each contract covering 100 shares, premiums per share: Call #1 K = 120 at 9.20; Call #2 K = 105 at 16.25; Put #1 K = 120 at 13.35; Put #2 K = 105 at 6.15.

=== (a) Construct a short box spread (4 marks)

*Question.* Use the options to construct a short box spread, specifying the long/short position in each.

*Solution.* A box spread locks in a certain payoff of K₂ − K₁; the *short* box receives cash today and pays the fixed amount at maturity — it is a synthetic loan.

+ Long 1 put K = 120 (pay 13.35) and long 1 call K = 105 (pay 16.25): the "long box" legs.
+ Short 1 put K = 105 (receive 6.15) and short 1 call K = 120 (receive 9.20).

Net premium received = (13.35 + 16.25) − (6.15 + 9.20) = 29.60 − 15.35 = #text(weight: "bold")[14.25 per share] (1,425 per box).

Payoff at maturity, leg by leg:

#table(
  columns: (auto, 1fr, 1fr, 1fr),
  stroke: 0.4pt + luma(150),
  inset: 5pt,
  align: (left, left, left, left),
  [*S_T*], [*Long put 120 + long call 105*], [*Short put 105 + short call 120*], [*Net*],
  [S_T ≤ 105], [(120 − S_T) + 0 = 120 − S_T], [−(105 − S_T) − 0 = S_T − 105], [15],
  [105 < S_T < 120], [(120 − S_T) + (S_T − 105) = 15], [0 − 0 = 0], [15],
  [S_T ≥ 120], [0 + (S_T − 105) = S_T − 105], [0 − (S_T − 120) = 120 − S_T], [15],
)

The net payoff is exactly 15 = K₂ − K₁ in every state.

=== (b) Effective loan principal and rate (4 marks)

*Question.* Give the effective loan principal (one contract of each option) and the effective interest rate.

*Solution.* Principal = net premium per box = 14.25 per share × 100 shares = *#text(weight: "bold")[1,425]*. Repayment = 15 × 100 = *#text(weight: "bold")[1,500]* in one year.

$r = (1500 - 1425)/1425 = 75/1425 = 5.2632%$.

#text(weight: "bold")[Answer: borrow 1,425 now, repay 1,500 in a year, an effective rate of 5.2632% p.a.]

*Grading note* (−1). The graded script computed 14.25 as the "principal" but forgot the × 100, and then could not produce the rate. The box's principal is always the *per-share* net premium times the contract size.

=== (c) One contract specification you would require (2 marks)

*Question.* If there were one contract specification you would want to ensure before setting this up, what would it be, and why?

*Solution.* All four legs must have the *#text(weight: "bold")[same expiration date, same underlying, same settlement type (all European, cash or all physically settled), and the same corporate-action/ dividend treatment]*. A box is a pure financing trade only if the option payoffs are identical in every state; a mismatch in expiry, in the underlying (different tickers), in American vs European exercise (early exercise can break the replication), or an anticipated special dividend (which changes early-exercise incentives) turns the "loan" into a spread position with market risk.

*Grading note* (−2). The graded answer said "same expiration date" only; the expected answer is the full set of contract terms that keeps the payoff state-by-state identical.

== Question 4 (10 marks) — The Wheel strategy

=== (a) Steps of The Wheel (4 marks)

*Question.* List the steps of the option trading strategy referred to as "The Wheel".

*Solution.*

+ *Step 1 — Sell a cash-secured put.* Sell a put on a stock you are willing to own, with cash set aside to buy the shares at the strike. Collect the premium. If the stock stays above the strike, the put expires worthless and you keep the premium — then repeat step 1.
+ *Step 2 — Get assigned.* If the stock falls below the strike, the put is exercised: you buy the shares at the strike (net of the premium received), i.e. you now own the stock.
+ *Step 3 — Sell a covered call.* With the shares in hand, sell a call at a strike at or above your (cost-basis-adjusted) purchase price. Collect another premium.
+ *Step 4 — Repeat.* If the call is not exercised (stock stays below the strike), keep the premium and sell another call. If the call is exercised, the shares are called away at the strike — you are back to cash and return to step 1.

The wheel thus alternates between being short a cash-secured put and short a covered call, always collecting premium.

=== (b) Which Greeks is The Wheel long or short, and why (4 marks)

*Question.* For each of Delta, Gamma, Vega, Theta, indicate whether The Wheel is long or short, and explain.

*Solution.* In both states The Wheel holds a net positive delta position (stock or cash-to-buy-stock) and is *short an option*. Position Greek = single-option Greek × shares, with the sign reversed for a short position.

#table(
  columns: (auto, 1fr, auto),
  stroke: 0.4pt + luma(150),
  inset: 5pt,
  align: (left, left, left),
  [*Greek*], [*Why*], [*Wheel*],
  [Delta], [A short put has positive delta (it gains as the stock rises); a covered call is long stock less a fraction ⇒ net positive delta. Both legs benefit from a rising stock.], [*Long*, positive],
  [Gamma], [The Wheel is short an option, and long options have positive gamma; a short option has *negative* gamma. Gamma is how fast the hedge ratio moves — the Wheel is hurt by large moves in either direction.], [*Short*, negative],
  [Vega], [Short options lose value when implied volatility rises.], [*Short*, negative],
  [Theta], [Short options gain from time decay: the written option loses value as expiry approaches and the writer keeps the difference.], [*Long*, positive],
)

*Grading note* (−3). The graded script wrote "long gamma", "long vega" and "short theta", which are the Greeks of the *option holder*, not the writer. The Wheel is short an option on every day of the cycle, so its gamma, vega and theta signs are the reverse: *short gamma, short vega, long theta*. The one sign it has right is delta (positive).

=== (c) Target investor profile (2 marks)

*Question.* Who is the target market for The Wheel — what is the profile of the investor you would expect to be using it? Explain.

*Solution.* The Wheel suits an investor who is #text(weight: "bold")[mildly bullish or neutral on a stock they are happy to own], is willing to take assignment, and can set aside the full cash to do so. They are *selling volatility*: they accept short gamma and short vega (large moves and volatility spikes hurt) in exchange for positive theta (steady premium income). It is therefore a yield-enhancement strategy for patient, well-capitalised accounts with a defined watchlist — not a strategy for investors who need the shares or the cash back on short notice, who cannot fund assignment, or who expect a large directional move in either direction.

*Grading note* (−2). "A long-day trader in a bull market" misses the point: the Wheel is not a directional bet, it is a premium-collecting, volatility-selling strategy whose risks are gamma and vega. The expected answer names the willingness to own the stock, the cash capacity, and the volatility-selling trade-off.

== Question 5 (10 marks) — Straddle on Vantiq Systems

*Setup.* It is October 1st; Vantiq trades at 40. Quarterly results are due October 15, before the European options below expire later that day. Premiums per share: Vantiq Oct. 40 call = 4.00; Vantiq Oct. 40 put = 4.50.

=== (a) The straddle P&L table (6 marks)

*Question.* Bob uses a straddle. Make a profit/loss table identifying the maximum profit, maximum loss and break-even stock prices. Express amounts per share and ignore interest.

*Solution.* Long 1 call and 1 put, both struck at 40, paying 4.00 + 4.50 = 8.50 per share in total.

#table(
  columns: (auto, 1fr, 1fr, 1fr, 1fr),
  stroke: 0.4pt + luma(150),
  inset: 5pt,
  align: (left, left, left, left, left),
  [*S_T*], [*Long call payoff*], [*Long put payoff*], [*Total payoff*], [*Profit*],
  [S_T ≤ 40], [0], [40 − S_T], [40 − S_T], [(40 − S_T) − 8.50 = 31.50 − S_T],
  [S_T = 40], [0], [0], [0], [−8.50],
  [S_T ≥ 40], [S_T − 40], [0], [S_T − 40], [(S_T − 40) − 8.50 = S_T − 48.50],
)

+ *Maximum loss* = 8.50 per share (at S_T = 40), i.e. 850 per contract pair.
+ *Maximum profit* = unbounded on the upside, and 31.50 per share on the downside (S_T → 0): profit = 31.50 − S_T ≤ 31.50.
+ *Break-evens:* 40 + 8.50 = *#text(weight: "bold")[48.50]* and 40 − 8.50 = *#text(weight: "bold")[31.50]*.

*Grading note.* The graded table left the profit column at "S_T − 40 − 8.5" for every row and mislabelled the downside break-even as 48.5; the profit must be the *payoff less the total premium* row by row.

=== (b) Is there another strategy Bob should consider? (4 marks)

*Question.* Assume Vantiq pays no dividends and the risk-free rate is 4% continuously compounded. Is there another strategy Bob should consider? If so, give the steps.

*Solution.* Bob's view is that the market is pricing *too much* volatility: he expects results in line with forecasts, so the stock will move *less* than the implied move. A straddle is a bet on a *large* move — it is the wrong side of his view. He should *sell* the straddle (a short straddle), i.e. the exact reverse package:

+ *Sell* 1 Oct. 40 call at 4.00 and *sell* 1 Oct. 40 put at 4.50, receiving 8.50 per share.
+ Keep the position to expiry: if the stock settles between 31.50 and 48.50 (i.e. within ±8.50 of the strike), the position keeps part or all of 8.50.
+ Maximum profit = 8.50 per share at S_T = 40; break-evens are again 31.50 and 48.50; the downside loss is capped at 31.50 per share, the upside loss is unbounded (as with any short call).

Why this follows from the data: the combined premium of 8.50 against a stock price of 40 implies the market expects a move of roughly 8.50 slash 40 = 21% by expiry. If the result announcement is expected to be *in line with forecasts*, that implied move is too high, so the short straddle is the trade that monetises the view. (Bob is short vega and long theta.)

*Grading note* (−4). The graded answer named a butterfly (a different structure that needs three strikes) and left the steps blank. The expected answer is "short call and short put at the same strike", with the steps, the premium received and the two break-evens.

== BONUS (5 bonus marks) — Sports betting versus investing

*Question.* A professor's friend argues that sports betting is no different from investing in the stock market (e.g. ETFs). (a) Do you agree from a rational perspective? What about a moral/ethical perspective? (b) What about derivative markets — are they no different than sports betting?

*(a) Rational perspective.* *No.* A stock (or ETF) represents a claim on the future cash flows of a real business; its expected return is positive because it compensates investors for bearing risk and for supplying capital. A sports bet is a *negative-sum* game: the bookmaker keeps a margin (the vig), so the sum of expected payoffs to all bettors is less than the stake. There is no underlying productive asset generating cash; the only way to win on average is superior information or skill against other bettors, which is not the return to capital. So on a risk-adjusted expected-return basis the two are essentially different.

*Moral/ethical perspective.* Reasonable people differ, but the key differences are that betting has no productive social function on the scale of capital allocation, and it can be strongly addictive with direct harm to individuals and families. Investing supports firms' financing and economic growth. The two are not morally equivalent even though both involve risk.

*(b) Derivatives.* *They differ, but not because of the direction of the bet — because of purpose and use.* Derivative markets exist mainly so that *risk can be transferred and priced*: producers and consumers hedge input and output prices, borrowers and lenders hedge interest rates, businesses hedge FX and credit exposure, and investors use them to complete markets and to manage portfolio risk. Speculation is a component, and for a pure speculator a derivative bet and a sports bet look similar in that both are zero-sum (before costs). But the derivative market's social function — price discovery and risk transfer — has no counterpart in sports betting. A derivative can also be used to *hedge* (reduce risk), which is impossible for a sports bet. So the statement is again *not* generally true.

*Grading note.* The graded script got (a) essentially right and (b) partially right; the marks were awarded for naming the zero-sum property of betting and the risk-transfer role of derivatives.

== Closing note — the pattern across the midterm

Question 1 asks for a *setup* in every part: position, quantity, maturity, and then the arithmetic. Question 2 asks for a tree and a hedge *given* the tree. Questions 3–5 are all "value a position or structure and identify the risk it carries". The `final_review.typ` playbook generalises exactly these four moves to the Modules 9–13 material.
