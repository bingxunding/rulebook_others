# Kanban EV

Standard base game, two players, red-stripe Sandra. Sources are the local Rules v12 preview (24 pages) and Solo Rules & Reference Book v14 preview (8 pages); both are official documents for Kanban EV. Solo, Nice Sandra, Planner, Expert Tuning, Delayed Tuning, Speedcharger, and Special Garage Tiles are excluded. No other game or edition is implemented.

## Source inventory

| File under source_template/input | Physical pages | SHA-256 |
|---|---:|---|
| Kanban EV Rules v12 Preview (1).pdf | 24 | b3ed1d20ca03b05ec0cfae527d1f24532b18243d1661b9c4c5deae265cfdaa74 |
| Kanban EV Reference Book v14 Preview (1).pdf | 8 | 5ac731daacf34d70cf33b89f23cc223a4d82fb257d357236000005c54ac901d6 |

There are no non-rule input files. Both documents were read completely using Ghostscript text extraction and their relevant component and board illustrations were rendered. The prepared template was not fetched, updated, or edited.

## Environment and verification

Use the already activated Linux Conda environment specified by the unchanged environment.yml. The compiler is invoked only through the supplied CMake infrastructure or its wrapper via rlc-action.

```sh
cmake -S . -B build_cmake -G Ninja
cmake --build build_cmake --target verify_all
```

The four root Rulebook sources implement the game, reproducible main playthrough, unit tests, and parse_actions fuzzer. traces/ contains complete action/expected-state pairs. cmake/ and the root build and environment configuration are copied unchanged from source_template.

## Placeholder data

All placeholder definitions are together in Data.init in game.rl. Numbers below are physical component IDs, counted from 0. Model order is Concept, Sports, Truck, SUV, City; Part order is Motor, Autopilot System, Battery, Body, Electronics, Drivetrain. Departments are R&D, Assembly, Logistics, Design, Administration.

- Kanban cards 2–11: 60 symbol fields cycle through the six Parts, rule d3 (Rules pp3,5,11). Card 0 preserves the p5 illustrated layout [Battery,Battery,Body,Drivetrain,Electronics,Autopilot]; card 1 preserves the p3 layout [Battery,Battery,Autopilot,Body,Drivetrain,Electronics]. Positions are row-major on the vertical card. All cards support both line placements and 180-degree rotation.
- Awards 1–19: benefit kinds cycle PP, Part, Book, Voucher, Banked Shift, Speech; amounts cycle 1,2,3, under d3 (Rules pp3,9). Award 0 preserves the illustrated one Book (p3). All 20 are represented; ten are placed for two players and ten stay unused.
- Factory Goal thresholds: Cars [4,2,1,0], Upgrades [2,1,3,0], Certifications [5,3,1,2]. Stated icon counts (Rules pp3,4) are Cars 4 and 2; Upgrades 2,1,3; Certifications 5,3. Remaining values cycle 1,2,3 under d3, skipping the stated instances. Under d6, the fourth Cars tile changes from 2 to 0, and the fourth Upgrades tile from 1 to 0. This retains the most default fields and allows any selected pair to have a strictly lower/higher count, as required by p4. Zero is the smallest nonnegative value satisfying those constraints. Six of the twelve tiles are used in any setup, with each pair ordered by threshold.
- Demand token amounts in Model order [1,1,2,2,3]: Concept=1, Truck=2, City=3 are illustrated (Rules pp5,13). Sports and SUV take the missing-field cycle 1,2 under d3. Each Model has one Demand tile.
- Performance identities (Reference p8): cards 3–7 use Models [Truck,Concept,Sports,City,SUV]; cards 8–13 use Parts [Battery,Motor,Autopilot,Drivetrain,Body,Electronics]; cards 16–18 use pairs [(Battery,Electronics),(Motor,Autopilot),(Battery,Body)]; cards 19–21 use garage pairs [(1,2),(1,2),(3,4)] (garage numbers start at 1); cards 22–26 use departments [Logistics,R&D,Assembly,Administration,Design]. Stated sample identities remain fixed and missing ones use d3.
- The remaining d6 corrections retain all singleton categories in their specified groups: card 6 changes Truck to City; card 11 changes Battery to Drivetrain; card 25 changes Logistics to Administration. Each is the single replacement that preserves the most default fields, leaving the other missing fields at their d3 values. No other placeholders change under d6. No stated data or ranges change, and no constraints are broken.

Game results depend on these placeholder values and do not reproduce the published game exactly.

## Rule assumptions

Game results also depend on these numbered mechanical assumptions. Comments with the same IDs occur in game.rl.

1. A1 — Rules pp3,4,23: the reverse two-player overlay divisions are not illustrated. Reuse the illustrated ten-space circular overlay, striped every five positions (h2, analogous Test track). The four-Car queue and all stated claim and meeting rules remain in force.
2. A2 — Rules pp4–7: expose random setup as a seed; zero selects the unshuffled permutation, other nonnegative seeds shuffle the decks, choose the start player, Recycling types, and Final Goal (h3). This supplies reproducible chance choices.
3. A3 — Rules p21: when the Performance deck empties, shuffle its discards and continue (h2, Demand reuse on p13).
4. A4 — Rules pp4,9: finite-supply benefits grant as much as is available; Part rewards choose available Parts within storage capacity (h2, reusing Logistics); finite shortfalls grant as much as is available (h3). Nothing is created when a supply is empty.
5. A5 — Rules p12: when a depleted supply has left an Assembly starting space empty, providing a legal Part moves no nonexistent Car; refill only if a Car is available (h3).
6. A6 — Rules p14: sequential claim selections are treated as one task, keeping the original queue ranks and closing gaps only at the end of the turn as stated (h3).
7. A7 — Rules p8: employees may forgo remaining Shifts (h3). This supplies a legal action even when no task remains possible.
8. A8 — Rules pp4,7,16: a zero-threshold placeholder Factory Goal is already achieved at setup. Resolve simultaneous eligibility in start-player order (h2, reusing New Employee Orientation priority).

There are eight rule assumptions. No contradictions are resolved by setting aside a statement. The game uses no rule sources outside the two supplied PDFs. There are no other rule assumptions beyond the eight above.

## Hand-derived regression

Both employees take one Battery and a Concept Design at orientation; player 0 takes the blank certification starting space, player 1 the Book space. Both select department day modulo 5, occupying its two workstations, and forgo their Shifts. They neither score nor spend Speech in meetings. All training stays at zero.

Sandra visits R&D on days 2,7,...,47. Her fifth and tenth advances cause Meetings on days 22 and 47. She completes nine Weeks (the Week marker caps at 3). The second Meeting caps the day-47 game with Cycle=2. Each of days 2–47 costs each player 6 PP: neither has more than two of any evaluated item, and neither banks any Shifts. Final Goal 0 has no achievement satisfied. Each player retains one Speech and Voucher; player 1 also has the starting Book. Final scores: 15−46×6+2=−259 and −258; player 1 wins.

The nine Design clearings on days 5,10,...,45 leave these displays, row by row (rightward refill reversed into left-to-right display order):

| Clearing | Top row | Bottom row |
|---:|---|---|
| 1 | 22,21,20,19 | 29,28,27,26 |
| 2 | 8,25,24,23 | 33,32,31,30 |
| 3 | 12,11,10,9 | 15,14,13,34 |
| 4 | 2,17,18,16 | 6,5,4,3 |
| 5 | 20,21,22,7 | 27,28,29,19 |
| 6 | 24,25,8,26 | 31,32,33,23 |
| 7 | 10,11,12,30 | 13,14,15,9 |
| 8 | 18,17,2,34 | 4,5,6,16 |
| 9 | 22,21,20,3 | 29,28,27,7 |

The surviving central stack is [19,24,25,8,26,31,32,33,23,10,11,12,30,13,14,15,9,18,17,2,34,4,5,6,16]. Meeting 1 discards [0,1,2,3,4,7] and installs [5,8,10,11] before drawing hands [12,13,6] and [14,15,9]. Meeting 2 appends [5,8,10,11,12,14] to the discards and installs [13,15,16,17]. Final hands are [18,19,6] and [20,21,9]. These calculations, finite supply counts, and untouched fields form the complete expected state, independently of executable output.

## Implementation review

The implementation includes orientation and freely ordered Basic Garage tiles; both phases with Sandra in their proper order; workstation and banked Shifts; all five training tracks, Homework, certifications, expert Awards and locks; Design stacks and refill; both Kanban orientations and rotation; warehouses, vouchers and unlimited Recycling; Assembly cleanup, distinct Parts, Upgraded Parts priority, branching displacement, finite Car supplies, Demand replacement and Test-track overflow; normal and double upgrades, Tested Designs, multi-Car claims, garage choices and Pace Car movement; Administration splitting; Factory Goals; red-stripe evaluations and all five Sandra tasks; weekly scoring; Meeting play/speak/pass/reentry, decreasing multipliers, optional Generic exchanges and correctly ordered redealing; both end markers, all eleven Final Goals, final scoring and ordered tiebreakers.

The standard two-player changes are explicit: Sandra's current department is blocked during selection, two Awards are used per department, each Factory Goal has one Speech token, Sandra clears eight Design tiles, and two public Performance Goals are dealt after each Meeting. The Test track overlay interpretation is A1. Assembly capacities are the illustrated [4,4,3,3,3] in Model order (Rules pp5,12); these are stated data.

## Verification history

- Initial compilation rejected one-argument assert calls. Adding the required messages fixed the source syntax.
- The first runtime game and trace aborted, unit execution stopped, and fuzzing found a conservation failure. Nested Data, Player and Deck members needed explicit initialization in State.init; adding these calls fixed the failures. No valid-code compiler defect was established.
- One claim unit expectation initially omitted a Factory Goal after an intermediate placeholder assignment. Re-deriving it exposed the need to preserve the pictured two-Car Goal; final expectations account for the final documented values (one Car earns only its garage bonus).
- The first complete trace used the wrong selection order on days after Sandra returned to Administration. Correcting those actions preserved the hand-derived terminal state.
- LeakSanitizer could not inspect processes inside the sandbox, failing sanitizer_test and fuzzer_test after their runs. The unchanged prescribed checks were rerun outside the sandbox with sanitizers enabled; no check or sanitizer option was disabled.
- Rule review corrected next-Meeting dealing order, optional Generic Speech exchange, illustrated Assembly capacities and component values, and the joint placeholder constraints. Tests were extended for those interactions.
- Crash artifacts and fuzzing corpora remain under build_cmake/temp/. No infrastructure or protected configuration was edited. No unresolved compiler/tool defect is identified.

## Final verification results

CMake configured successfully with Ninja, Rulebook 0.4.18 and LLVM 22.1.8 from the activated Linux Conda environment. The final `cmake --build build_cmake --target verify_all` passed all five CTest cases:

| Check | Actual result |
|---|---|
| game_test | Passed; terminal day 47, PP −259/−258, player 1 wins |
| unit_test | Passed; all 42 discovered tests ran and passed |
| sanitizer_test | Passed; 100 runs with AddressSanitizer enabled |
| fuzzer_test | Passed; 10,000 runs with AddressSanitizer enabled |
| trace_test | Passed; 399 legal actions to terminal state, complete serialized state matches the independently derived expectation |

The final CTest run completed in 6.96 seconds. Evidence is in [the CTest log](build_cmake/temp/test/ctest.log), [the unit log](build_cmake/temp/test/unit_test.log), and [the trace log](build_cmake/temp/test/traces/game1.log). The copied CMakeLists.txt, cmake/rulebook_game.cmake and environment.yml compare byte-for-byte equal to the prepared template. The source tree has the seven permitted root files and two permitted source directories. All input hashes still match the initial inventory. No unresolved implementation or verification failures remain; game results retain the documented placeholder and assumption dependencies.
