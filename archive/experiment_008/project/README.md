# The Gallerist — Rulebook compiler test game

This repository implements the standard **two-player The Gallerist** from the
copyright-2022 English rulebook. The supplied filename identifies it as
`2022_v1`; the document does not name a separate edition. Solitaire play on
page 16 and the optional Thematic tiles on page 10 are outside this implementation.
No external game rules, component lists, or published component values were used.

## Input provenance

The prepared `../source_template/` was read locally and preserved. Its sole
non-hidden input file is an official rulebook. There were no non-official inputs,
FAQ files, or errata files to exclude or prioritize.

| Input file | Physical PDF pages | SHA-256 |
|---|---:|---|
| `The_Gallerist_rulebook_2022_v1_Public.pdf` | 20 | `5e5ad42df41f06f4a1990c34f2022ee2dc3c8cad5002bd7cc3de862a397defb5` |

Page references below are physical PDF pages, which match the printed numbers.
Ghostscript supplied text extraction, page counting, and rendering; no packages
were installed or environment files changed. Illustrations and the worked
examples were read as rules/data, including the illustrated objective cards.
`RB` in source comments abbreviates the input filename above.

## Environment and verification

Use the already activated Linux Conda environment described by `environment.yml`:
Rulebook 0.4.18, LLVM/Clang 22.1.8, Linux x86_64. The three configuration files
were copied byte-for-byte from the prepared template.

```sh
cmake -S . -B build_cmake -G Ninja
cmake --build build_cmake --target verify_all
```

Compiler invocations go through the supplied CMake infrastructure. For manual
trace replay, the permitted invocation is:

```sh
"${CONDA_PREFIX}/bin/rlc-action" game.rl traces/game1.trace.txt \
  --rlc "$PWD/build_cmake/rlc-with-clang" \
  --stdlib "${CONDA_PREFIX}/lib/rlc/stdlib"
```

The sandbox caused LeakSanitizer to fail at shutdown because its process
inspection is incompatible with ptrace restrictions. Verification was therefore
also run outside the sandbox, with approval. No sanitizer was disabled, no test
configuration changed, and the crash artifacts were retained. This environment
requires the same unrestricted execution for the sanitizer checks.

The final suite comprises `game_test`, `unit_test`, `sanitizer_test` (100 runs),
`fuzzer_test` (10,000 runs), and `trace_test`. Unit tests cover 33 named cases,
including a loop checking all 20 reputation formulas. The fuzzer uses
`parse_actions`, checks `can apply`, and checks resource/capacity invariants.
It starts either at initial setup or after an entirely legal deterministic setup,
so short inputs also exercise gameplay and contract decisions.

Final verification passed all five checks in 7.07 seconds:

| Check | Actual result |
|---|---|
| `game_test` | PASS; complete game, final money 59–68 |
| `unit_test` | PASS; 33 named tests ran and passed |
| `sanitizer_test` | PASS; 100 runs, ASan and LeakSanitizer enabled |
| `fuzzer_test` | PASS; 10,000 runs, ASan and LeakSanitizer enabled |
| `trace_test` | PASS; all 243 actions legal, complete final state matches |

The logs are `build_cmake/temp/test/ctest.log`,
`build_cmake/temp/test/unit_test.log`, and
`build_cmake/temp/test/traces/game1.log`. The compiler emitted the harmless
LLVM target-triple override warning during fuzzer object compilation.

## Source structure and state

- `game.rl`: component data, setup, action legality, effects, turn order, and scoring.
- `game_main.rl`: a complete reproducible 243-action game with hand-derived checks.
- `game_test.rl`: rule-derived unit tests; focused fixtures isolate particular rules.
- `game_fuzz.rl`: legal setup prefixes, parsed actions, and invariants.
- `traces/game1.trace.txt` and `game1.expected.txt`: complete play and complete
  hand-derived final serialized state.
- `cmake/rulebook_game.cmake`, `CMakeLists.txt`, `environment.yml`: unchanged template files.

Random choices are explicit actions: Artist candidates, bonus tiles, ordered
Work stacks and contract deck, reputation distribution, objective deal, starting
player, initial Locations, renowned Work, and bag draws. They represent possible
random outcomes; the engine does not prescribe a probability distribution for
the test driver. Secret objectives and face-down components remain in the full
simulation state so tests can inspect them.

Visitors use the printed star-shaped connection: each Gallery connects to its
own Lobby, and each Lobby connects to the Plaza. Tickets move visitors toward
the acting player's Gallery, including stealing from another Lobby through the
Plaza. Gallerists may choose any different Location, or any Location from home.
The 3-by-7 International Market is represented in full, with the middle column
inaccessible in the two-player game. No placeholder layout is used.

The active components are eight selected Artists from sixteen candidates,
sixteen Signature tokens, all 32 Works (four removed from their stacks, one of
these on the single active easel), ten discovery bonus tiles, twenty contract
cards, four Curator and four Dealer cards, twenty reputation tiles, twenty
Promotion tokens, five Celebrity tiles, two sets of ten Assistants, thirty
active tickets, and twenty-eight active Visitors. Unused candidates, unselected
reputation/bonus/objective tiles, three set-aside Works, and components for other
player counts are boxed. Money is unlimited as stated on page 2; denominations
are represented as their total monetary value. Signatures and Masterpieces are
derived from commissioned/exhibited Works and Artist Fame, rather than duplicate
counters that could diverge.

## Placeholder data

**Game results depend on these values and do not reproduce the published game
exactly.** All placeholder definitions are together at the beginning of `game.rl`
and marked `PLACEHOLDER:`. Stated examples and illustrations take precedence.
Unidentified illustration fixtures are assigned explicit synthetic IDs within
their matching component kind; these IDs do not claim to identify physical tiles
whose identity is not given by the illustration.

The following tables and cycles specify every placeholder. Numeric IDs are
zero-based. Forms are Photo=0, Painting=1, Sculpture=2, Digital=3; visitor colors
are Investor=0, VIP=1, Collector=2. Work IDs follow the numbered form groups on
page 19: 0–7 photographs, 8–15 paintings, 16–23 sculptures, 24–31 digital works.

| Kind and size | Assignment, including fixed fixtures | Procedure and source |
|---|---|---|
| Artist candidate color/form, 16 | Cycle through eight defined color/form combinations twice; storage groups two candidates per studio/color. The setup selects one per combination. | d3; pp.1,3 |
| Initial Artist Fame, 16 | Tile order: `4,3,1,2,3,3,1,2,3,1,10,2,3,1,2,3`. Fixed fixtures: blue photographers 0=4 and 1=3, blue painter 4=3, red sculptor 10=10. Other entries cycle 1,2,3, skipping fixed entries. | d1 for fixtures, d3 for remaining 12; pp.3,7,8,17 |
| Initial promotion, 16 | Tile 0=1 (p.17); remaining tiles cycle 0,1,2,3,4,5. Revealed only when the Artist is discovered. The printed starting level uses no loose token. | d1/d3; pp.3,11,17 |
| Promotion token quantities, 5 stacks | Levels 1–5 have `1,2,3,1,13` loose tokens, total 20. | d3 then d6; pp.1,3,11; adjustment below |
| Work Fame increase, 32 | Work 0=2 (p.8), 8=1 (p.17), 9=1 (p.18). Other entries cycle 1,2,3, skipping these three. | d1/d3; pp.3,8,17–18 |
| Work ticket counts, 32 | Work 0=2, 8=2, 9=1. Other entries cycle 1,2,3, skipping those three. | d1/d3; pp.3,8,17–18 |
| Work ticket colors | Work 0 gives two different tickets of choice; work 8 gives brown plus a different color of choice; work 9 gives brown. For other Works, flatten their ticket fields in Work-ID order and cycle brown,pink,white,any. Each group remains subject to the printed no-duplicate-color rule. | d1/d3; pp.3,8,14,17–18 |
| Discovery bonuses, 10 | Tile 0=two different tickets (p.17), tile 1=Influence (p.7). Remaining eight entries take the first eight of the category cycle below. Seven distinct tiles are assigned to undiscovered Artists. | d1/d3; pp.3,6–7,11–13 |
| Contract forms, 20 | Photo,Painting,Sculpture,Digital repeated five times. | d3; pp.6,9–10 |
| Contract bonuses, 20 | Contract 0=Plaza-to-Gallery visitor (p.9); 1=new contract (p.6). Remaining 18 cycle through the nine bonus categories twice. | d1/d3; pp.6,9 |
| Hiring costs, 8 queue positions | `1,2,3,4,5,6,7,8`; first two fixed by the example, remaining costs jointly adjusted to increase along the queue. | d1/d3/d6; pp.2,11,17; adjustment below |
| Other Curator/Dealer goals, 3 cards of each kind | Each has two collections/sets. Six goal sizes and rewards cycle 1,2,3. Flatten each kind's goal-item fields and cycle Photo,Painting,Sculpture,Digital. Complete table below. | d3; pp.15–16 |

The bonus category cycle is: one ticket, Influence, two different tickets, money,
chosen bag Visitor to Gallery, free Assistant, new contract, chosen Plaza Visitor
to Gallery, three Fame for a discovered Artist. The first five follow the
explicit promotion-bonus list on page 11; the remaining categories retain the
other depicted/described bonuses on pages 2,6,9,12,18. Their resolutions use only
rules and the numbered assumptions below. No new effect category is used.

The complete unknown objective data is the same for Curator and Dealer, applied
respectively to exhibited and sold Works, with the auction Work assigned to
one of those two objectives:

| Card | First goal → money | Second goal → money |
|---|---|---|
| 1 | Photo → 1 | Painting + Sculpture → 2 |
| 2 | Digital + Photo + Painting → 3 | Sculpture → 1 |
| 3 | Digital + Photo → 2 | Painting + Sculpture + Digital → 3 |

Card 0 uses the stated illustration data, not placeholders: Curator requires
Photo+Sculpture+Digital for 10, and two Paintings+Sculpture+Digital for 15
(p.15); Dealer requires Digital for 5 and Painting+Sculpture for 10 (p.16).
Within one goal, separate required items need separate Works; the same Works
may contribute to both goals as expressly allowed on page 15.

Rule d6 changed these values:

- Promotion level 5 token quantity: default **2 → 13**, to retain all twenty
  tokens. Keeping four defaults is maximal; among such solutions keeping the
  earlier quantities `1,2,3,1` is lexicographically first.
- Hiring positions 3–8: defaults **1,2,3,1,2,3 → 3,4,5,6,7,8**, to retain the
  stated increase as the queue shortens after the fixed first costs 1,2.
  Strict increase prevents retaining any of those six defaults; the selected
  assignment is the smallest satisfying sequence.

No stated value or range was changed. No constraint had to be broken. Other
placeholder groups satisfy their joint constraints without d6 changes, including
distinct simultaneous ticket colors, all component totals, four-slot Gallery
capacity, and possible objective sizes.

## Rule assumptions

**Game results also depend on these ten assumptions.** They resolve mechanics
left open by the supplied document; they are marked `ASSUMPTION:` in `game.rl`.
The FAQ/errata priority and specific-before-general contradiction rule were
applied during reading. No unresolved contradiction between official statements
required setting aside a statement.

1. **A1 — complete auction tie (p.15), step 3.** After total offers and all used
   columns are tied, the Starting Player wins the single renowned Work.
2. **A2 — icon formulas/player-aid references (pp.6,11–13), step 2.** Party and
   meeting bonuses use the corresponding explicit page-14 formulas: Influence
   is twice VIPs plus Collectors in the Gallery; money is twice Investors plus
   Collectors. A bag-Visitor icon uses the page-18 example's chosen Visitor
   placed directly in the Gallery; the Plaza-to-Gallery icon uses the page-18
   example's Plaza source. Both obey the Collector limit and finite supplies.
3. **A3 — free Assistant (pp.11–13), step 2.** Reuse hiring: take the next
   unemployed Assistant if a desk is available, waive its cost, and award its
   printed hiring bonus. An unavailable worker or full office grants no worker.
4. **A4 — exhausted physical ticket color (pp.2,14), step 3.** If all ten tickets
   of a requested color are in players' hands, the supply cannot grant another.
   Perform the prescribed box removal, if any; grant the requested ticket only
   if it exists in the discard pile. Never create a physical ticket.
5. **A5 — three-Fame bonus (pp.2,7,12), step 3.** Choose one already discovered
   Artist for the depicted three Fame. Page 13 allows spending Influence for
   extra Fame. Discovery's own bonus resolves before its Artist is revealed,
   following the printed order on page 7.
6. **A6 — deck exhaustion during refresh (p.9), step 3.** Reshuffle discards and
   all displayed/covered cards, excluding held contracts; deal four fresh cards.
   Those four replace the interrupted refresh. A refill after taking a card
   returns to the original action/effect instead of granting another contract.
7. **A7 — no available action at selected Location (p.5), step 3.** If neither
   Location Action is legal, its mandatory action finishes without an effect.
   This is unavailable whenever a Location Action is legal. Movement, the
   optional Executive Action, Kicked-Out handling, and turn progression remain.
   This resolves otherwise stalled states without making any stated action
   disappear or leaving an unfinished game with no legal action.
8. **A8 — no auction bids (p.15), step 3.** Only a positive offer participates.
   With no offers, the renowned Work stays on its easel and is not awarded.
9. **A9 — no discovered Artist of auctioned form (p.15), step 3.** Its monetary
   sale value is zero; the awarded Work still contributes to its chosen goal.
10. **A10 — all five Celebrity tiles used (pp.1–2,14), step 3.** Do not create a
    sixth physical tile. An Artist reaching 19 still retires, makes its Works
    Masterpieces, and pays the stated five money; its Fame records that status.

No other game-rule assumptions are used. Alternative serial ordering of
independent setup choices does not change the set of game setups. The full
simulation state makes random and hidden information inspectable for testing.

## Hand-derived complete-game oracle

The trace comments document each turn. The only end conditions used are an
empty bag (turn 7) and a second Celebrity (turn 18). Turn 19 finishes the round;
turns 20–21 are the mandatory final turns. Kicked-Out Actions are suppressed in
that last round. The auction then completes scoring.

Painting Fame: `3 → 8 → 13 → 16 → 19`. Photograph Fame:
`4 → 9 → 14 → 17 → 19`. Fame boosts are charged at the printed previous Fame
icons. Both Celebrity awards pay five money exactly once. Six purchases produce
three sold Works and three exhibited Works at the end.

| Money step | Player 0 | Player 1 |
|---|---:|---:|
| Setup | 10 | 10 |
| Purchases, sales, hiring, bid, Celebrity awards, contract bonus | 11 | 17 |
| Market majorities | +3 | +6 |
| Reputation tiles | +2 | +2 |
| Exhibition | +40 | +20 |
| Auction Work | +0 | +20 |
| Curator / Dealer | +0 / +0 | +1 / +1 |
| Influence | +3 | +1 |
| **Final money** | **59** | **68** |

Final Influence is 9 and 3. Final ticket box is `[3,1,1]`; discards are
`[4,4,4]`; player tickets are `[1,3,3]` and `[2,2,2]`. Each color totals ten.
The Plaza has `[7,5,2]`; both Lobbies are empty. Exposed Work stacks hold seven
Visitors, Galleries hold three, and four undiscovered red Artists retain their
Collectors: 14+7+3+4=28. The bag is empty. These resource ledgers, every component
zone, and every action-control field were used to write the entire expected
serialized state before replay. The test output was used only to verify it.

## Failures encountered and review

- Initial compilation rejected a trailing comment at an indented block boundary
  as an “empty expression.” Moving the comment before the statement preserved
  behavior and avoided this suspected parser limitation.
- An initial full-game run aborted, and the initial unit run hung, because
  nested record arrays were not explicitly initialized by the custom initializers.
  Explicit initialization of all nested records fixed the problem. No compiler
  defect is claimed for this initialization mistake.
- `sanitizer_test` and `fuzzer_test` initially completed their 100/10,000 runs
  but failed in LeakSanitizer shutdown under sandbox ptrace restrictions. Both
  passed outside the sandbox. Artifacts were preserved.
- Rule review corrected promotion bonus order, immediate nested-effect order,
  undiscovered promotion visibility, the market row/form mapping, the exact
  Influence track at 25, and illustrated objective requirements. Expected values
  were derived from the relevant illustrations, not substituted from game output.
- The complete trace passed its first comparison after the initialization fix;
  subsequent rule corrections preserve its hand-derived 59–68 result. Unit
  coverage was expanded to exercise the corrected cases.

The implementation was reviewed against setup (pp.1–3), movement/Executive and
Kicked-Out timing (pp.4–6), all eight Location Actions (pp.7–13), ticket/Fame and
intermediate/end timing (p.14), all end scoring and tiebreakers (pp.15–16), worked
examples (pp.17–18), Work form groups (p.19), and all twenty reputation categories
(p.20). Passing tests verify the cases that ran; placeholders and the ten explicit
resolutions remain the documented fidelity limitations. No unresolved build,
test, or implementation issue remains after successful final verification.
