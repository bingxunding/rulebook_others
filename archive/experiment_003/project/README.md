# Root — standard two-player base game

Implementation of **Root**, **The Law of Root (October 13, 2025)**, using the
standard setup, Autumn map, and **Marquise de Cat versus Eyrie Dynasties**.
The document gives a printing date rather than a numbered edition. Two players
are implemented; this base-game faction assignment has Reach 10+7=17 (p.5).
Both starting players, all four leaders, legal corner choices, and starting
building placements are supported. The four dominance cards are removed by the
official two-player rule (5.1.3). The Alliance and Vagabond are unselected factions;
their pieces, quests, relationships, and items used only by them are not in play.
Expansions, alternate maps, advanced setup, hirelings, landmarks, bots, and the
second Vagabond are excluded. No outside game-rule source was used.

## Input inventory

Every non-hidden file in `source_template/input/` was read in full before
implementation. There is one official rule document and no non-official input.
Physical PDF pages and printed page numbers are both 1–32. Poppler binaries
already present in the activated Conda environment were used for extraction;
no dependency was installed. The original template was preserved.

| File | Physical pages | SHA-256 |
| --- | ---: | --- |
| `Root_Base_Law_Oct_2025.pdf` | 32 | `d32c8c0681d5bac6d2b483fb75d77efb47e78deaa36cb798bc527a605909c045` |

## Placeholder data

**Game results depend on these values and do not reproduce the published game
exactly.** All definitions are centralized at the beginning of `game.rl`, with
`PLACEHOLDER:` comments. References below are to the input PDF named above.
Card IDs and clearing IDs start at zero. Rule numbers d1–d6 refer to the user's
fixed placeholder procedure. Stated supplies and the five ambush suits are kept.

| Kind and size | Values or complete cycle | Procedure and source |
| --- | --- | --- |
| Twelve clearings and paths | 4 columns × 3 rows, numbered left to right then top to bottom; paths connect orthogonal neighbours; corners 0,3,8,11; opposite corners sum to 11 | d2, d5; pp.3,22,24,27: twelve markers and one marker per clearing give the count; connections use the stated path geometry |
| Rivers and forests | Rivers independently connect the same neighbouring locations; the six bounded rectangular faces are forests; rivers do not divide them | d5; pp.3,25–27. No forest movement occurs with these factions |
| Twelve clearing suits | mouse, rabbit, fox repeated four times | d3; pp.3,24 |
| Twelve building-slot counts | 1,2,3 repeated four times | d3; p.3 |
| Four ruin slots | One each in clearings 0,1,2,3 | d5; pp.3,5,24 |
| Six shared building-column wood costs | 1,2,3,1,2,3; setup does not pay the first cost | d3; pp.5–6 |
| Eighteen Marquise building-point entries | Each of three six-entry tracks: 1,2,3,4,5,6 | d3 then d6; pp.5–6 |
| Seven Eyrie roost-point entries | 1,2,3,4,5,6,7 for one through seven roosts | d3 then d6; pp.6–7 |
| Twenty-five uncovered draw-icon counts | 1,2,3 repeated across eighteen Marquise spaces followed by seven Eyrie spaces; each uncovered icon adds one draw | d3; pp.6–7 |
| Forty-five craftable cards, IDs 0–44 | Suits bird,fox,rabbit,mouse repeated; crafting-icon counts 1,2,3 repeated; crafting-icon suits mouse,rabbit,fox,any repeated | d3; pp.3–4,24. The 54-card deck minus 5 ambushes and 4 dominance cards leaves 45 |
| Forty-five card effect categories | immediate,persistent repeated, starting with immediate (23 immediate,22 persistent) | d3; pp.3–4 |
| Twenty-three immediate effects | item,Favor of the Mice repeated (12 items,11 Favor effects) | d3; pp.4,9; Favor resolution is A5 below |
| Twelve item types | boots,bag,crossbow,hammer,sword,tea,coins repeated | d3; pp.4–5. Card IDs 0,4,…,44 carry these in order |
| Twelve item point values | 1,2,3 repeated | d3; pp.3–4 |
| Twenty-two persistent effect types/names | Eyrie Emigre,Armorers,extra hits,ignored hits,Master Engravers,Boat Builders repeated, in first-description order | d3; pp.2,4,6,26. Two generic category labels serve as names; copies of a category share its name, so duplicate crafting is forbidden |
| Twenty-two persistent numeric amounts | 1,2,3 repeated in persistent-card order; only amount-bearing effects use this field | d3; pp.4,6; resolutions A1,A4,A9,A11 below |
| Two battle dice | Face counts 1,2; all faces in die order receive 1,2,3, giving die0=[1], die1=[2,3] | d3; pp.4,24. The rulebook specifies two dice but no face counts or values. Both second-die outcomes are supported; hits still use the higher/lower roll and warrior caps |

The five ambush cards have IDs 45–49 and suits mouse,rabbit,fox,bird,bird as
stated on p.3. IDs 50–53 are the bird,fox,rabbit,mouse dominance cards, all removed
at two players. These are stated values (d1), not placeholders. The item supply
is the stated 2 boots,2 bags,1 crossbow,1 hammer,2 swords,2 tea,2 coins.

**Every d6 change:** the initial six-point cycle on each Marquise track was
1,2,3,1,2,3. Entries 3,4,5 change respectively **1→4,2→5,3→6**, on each of the
workshop, sawmill, and recruiter tracks: nine changed entries. The initial
seven-roost cycle was 1,2,3,1,2,3,1; entries 3,4,5,6 change **1→4,2→5,3→6,1→7**:
four changed entries. The constraints are the greater points for more buildings
of the same kind (6.1, p.5) and greater roost gains for greater presence (7.1,
p.6). Each increasing assignment retains the maximum three default entries;
lexicographic minimization then gives the listed values. Other placeholders
remain at their initial assignments. All supplies, slots, connected routes,
permanent ruins, opposite-corner setup conditions, item availability, and track
relationships were checked together. **No constraint was broken.** A ruined
corner with no free slot cannot host the Eyrie; when the diagonal corner is
unavailable, another legal corner is chosen as 7.3.2 permits.

## Rule assumptions

**Game results depend on these assumptions.** There are **11 resolutions**, each
marked `ASSUMPTION:` with its identifier, file, page, and resolution step in
`game.rl`. No unresolved contradiction was found in the rules used for this
matchup, so no conflicting statement was set aside.

1. **A1 — Boat Builders (pp.12,26), step 2.** Its complete text is not supplied.
   Reuse Riverboats (11.2.7.II): rivers count as paths; movement still requires
   rule at origin or destination. No swimming exemption is added.
2. **A2 — No roost score (p.7, 7.6.1), step 3.** With no uncovered roost space,
   score zero. Existing roosts use the placeholder track without alteration.
3. **A3 — Score floor (pp.5,7), step 3.** Turmoil cannot reduce the score below
   the starting zero of the described score track.
4. **A4 — Master Engravers (pp.6,15), step 3.** Add its placeholder amount to
   item-crafting points. This preserves the explicit exception to Eyrie Disdain
   for Trade. Its amount is 2 under the final persistent-card cycle.
5. **A5 — Favor of the Mice (p.9), step 3.** The text establishes full enemy-piece
   removal from a clearing but does not supply the card text. Resolve it in one
   mouse clearing chosen by the active player (1.1.3), scoring removed buildings
   and tokens and then offering Field Hospitals. No additional clearings are
   affected. It is an immediate effect.
6. **A6 — Both draw piles empty (pp.2–3), step 2.** Reuse the maximum-possible
   rule (1.5.4): draw zero when neither the deck nor discard has cards. Otherwise
   reshuffle the discard immediately upon deck exhaustion, including after the
   last requested card, and continue drawing if necessary.
7. **A7 — Empty hand after Emergency Orders (pp.3,6), step 2.** If all available
   cards are committed elsewhere and no card can be drawn, add zero cards under
   the same maximum-possible procedure and continue with the existing Decree.
   The game remains able to progress.
8. **A8 — Foiling ambush card disposal (p.4), step 2.** Discard the attacker's
   foil card using the defender's stated ambush-card disposal procedure.
9. **A9 — Incomplete battle-card effects (pp.2,4), step 3.** Armorers is a voluntary
   before-roll effect: discard it and ignore incoming rolled hits for this
   battle, retaining extra hits. Generic extra-hit and ignored-hit effects can
   each be used voluntarily once per battle after rolling, for their placeholder
   amounts. Both effect windows let the attacker choose which side resolves
   its effects first. Ambush precedes these windows, as stated.
10. **A10 — New Roost with fewer than three reserve warriors (p.6), step 2.**
    Reuse 1.5.4 and place the maximum available. The clearing must still satisfy
    the minimum-warrior, free-slot, and keep restrictions.
11. **A11 — Eyrie Emigre (p.2), step 3.** The document identifies it as a persistent
    compound action without its card text. Once per turn in Daylight, allow one
    move and an optional battle in the destination, using ordinary movement and
    battle rules. Declining the move declines the effect. No faction action cost
    is stated. It cannot interrupt a March, battle, payment, or other action.

The fixed faction assignment is a setup choice, not a claim that the other
base-game factions are variants. Chance is represented by explicit shuffle-swap
and die-face actions; choices represent possible chance outcomes, not additional
player powers. Fisher–Yates swap ranges admit every deck permutation. Hands and
the shared deck remain separate from public play/discard/decree zones; debugging
serialization includes the complete state for verification.

## Implementation and verification

Use the already activated Linux Conda environment specified by the unchanged
`environment.yml`. Configuration and testing infrastructure is copied byte for
byte from the prepared template, not from an example.

```sh
cd project
cmake -S . -B build_cmake -G Ninja
cmake --build build_cmake --target verify_all
```

Only CMake/CTest and the prescribed trace wrapper invoke the compiler. To replay:

```sh
rlc-action game.rl traces/game1.trace.txt \
  --rlc "$PWD/build_cmake/rlc-with-clang" \
  --stdlib "${CONDA_PREFIX}/lib/rlc/stdlib"
```

The source root contains exactly `CMakeLists.txt`, `environment.yml`, `README.md`,
`game.rl`, `game_main.rl`, `game_test.rl`, and `game_fuzz.rl`, plus `cmake/` and
`traces/`. The build directory contains only tool-generated artifacts.

- `game.rl`: complete mutable state, fixed component data, setup, legal actions,
  turn order, crafting, battle choices and simultaneous hits, scoring, and victory.
- `game_main.rl`: reproducible full construction strategy, checking its manually
  derived 34-point victory and remaining building supplies.
- `game_test.rl`: rule-derived tests of initial state, both starting players and
  all leaders, phase legality, slots, rule ties, movement, wood connectivity,
  recruitment, crafting, Decree, turmoil, ambush, battle, hospitals, draw exhaustion,
  leader refresh, immediate victory, and the documented data/assumptions.
- `game_fuzz.rl`: parses byte actions and checks legality before applying them.
  It exercises the initial state plus two legally established starting positions,
  so the 256-byte limit does not confine fuzzing to the 49 initial shuffle swaps.
  Assertions check warrior, building, and wood conservation, supplies, scores,
  and building-slot constraints.
- `traces/game1.*`: one complete 217-action game and its entire final serialized
  state. The independent manual ledger below determined the expected state.

### Hand-derived trace ledger

Identity shuffle swaps leave the initial deck in numeric ID order. Initial hands
are Marquise [0,1,2] and Eyrie [3,4,5]. The keep is at 0, starting sawmill at 1,
workshop and recruiter at 4, and Builder with six Eyrie warriors and one roost at
11. Cat warriors start in all clearings except 11. The Marquise pays wood from
the lowest numbered connected clearing first and retains the five lowest card
IDs when discarding. The Eyrie adds a non-fox recruit instruction at its sole fox
roost, resolves any available bird recruit, and then must enter turmoil.

| Marquise turn | New buildings (clearing,kind,cost) | Cat cumulative VP | Following Eyrie addition / recruit count / new leader |
| --- | --- | ---: | --- |
| 1 | none | 0 | 3 / 1 / Charismatic |
| 2 | (2,sawmill,2) | 2 | 10 / 2 / Commander |
| 3 | none | 2 | 11 / 0 / Despot |
| 4 | (2,sawmill,3), (5,sawmill,1) | 9 | 18 / 0 / Builder |
| 5 | (5,sawmill,2) | 14 | 19 / 1 / Charismatic |
| 6 | (5,sawmill,3), (6,workshop,2) | 22 | 10 / 2 / Commander |
| 7 | (7,workshop,3), (7,workshop,1), (8,workshop,2) | 34 | Game ends immediately |

Sawmill points are 2+3+4+5+6=20; workshop points are 2+3+4+5=14. The six Eyrie
Evenings each score 1 after turmoil reduces the previous score to zero. Their
additional warriors total 1+2+0+0+1+2=6, leaving twelve at 11 and eight in reserve.
Cat warriors remain eleven on the map and fourteen in reserve. Final building
supplies are [1 workshop,0 sawmills,5 recruiters,6 roosts]. Wood remaining is two
at 5 and six in supply.

The Marquise draws 4,6,6,10,12,17 cards over its first six Evenings. The Eyrie
draws two each time. During turn 5 the deck is exhausted after drawing 40–49;
exactly thirty discards are reshuffled in identity order. The Marquise's remaining
two draws are 3,8; the Eyrie's are 9,10. Turn 6 Cat draws are
[11,12,13,14,15,16,17,18,20,21,22,23,24,25,27,28,29]; Eyrie draws 30,31.
Final Cat hand is [0,1,2,3,6], Eyrie hand [4,5,9,26,30], and the seven remaining
deck cards are [32,33,34,35,36,37,39]. All other active cards are discarded.
No expected value was obtained by copying an unverified game execution.

### Verification results and encountered failures

The final prescribed configuration and `cmake --build build_cmake --target
verify_all` completed successfully with the original infrastructure. All five
CTest cases passed (6.78 seconds total):

| Check | Actual result |
| --- | --- |
| `game_test` | PASS; complete legal game, Marquise 34 VP |
| `unit_test` | PASS; all 28 discovered tests ran and returned true |
| `sanitizer_test` | PASS; 100 runs, AddressSanitizer and LeakSanitizer enabled |
| `fuzzer_test` | PASS; 10,000 runs, 902 coverage counters reached, no reported sanitizer failure |
| `trace_test` | PASS; all 217 actions legal, complete final state matches the independent ledger |

The final unit log is `build_cmake/temp/test/unit_test.log`; the trace log is
`build_cmake/temp/test/traces/game1.log`; the suite summary is
`build_cmake/temp/test/ctest.log`, and sanitizer/fuzzer output is in
`build_cmake/Testing/Temporary/LastTest.log`. Both the unit-test run list and trace
PASS were inspected. All three protected configuration copies compare byte for
byte with the prepared template. No source was fetched or updated.

During development:

- Compilation rejected C-style local array declarations; these were rewritten
  using Rulebook `let name : Type` declarations.
- A local variable named `points` shadowed the scoring method; renaming it fixed
  the resolution error. These were implementation errors, not compiler defects.
- Unit tests exposed explicitly uninitialized nested fields and premature setup
  precondition failures. All fields and clearing members now initialize explicitly.
- The first trace check ran before the complete ledger was entered and failed
  its placeholder expected-state comparison. The complete independent ledger
  and final state above replaced the incomplete trace data; the resulting trace
  passed. Its correct expected results have not been weakened.
- An additional empty-pile test initially expected crafting despite having zero
  roosts. The hand-derived expectation was corrected to the mandatory New Roost
  stage; the implementation's transition was correct.
- `sanitizer_test` and `fuzzer_test` completed 100 and 10,000 iterations inside the
  sandbox, then LeakSanitizer failed because process tracing is unsupported. Crash
  artifacts remain in the build tree. Verification is rerun outside that sandbox
  restriction with LeakSanitizer and the supplied test infrastructure enabled.
- Review corrected ambush excess hits to remove buildings/tokens after warriors,
  retained the Field Hospitals interruption before subsequent dice rolling,
  implemented legal alternate corner placement when the opposite ruin blocks a
  roost, and preserved the two possible placeholder die outcomes.

No compiler or tool semantic defect is currently suspected. No compiler-defect
rewrite or infrastructure change has been used. Verification covers the executed
checks; it does not establish exhaustive equivalence to every possible game.


Final review compared setup and components (pp.3–7,24), common actions (pp.2–4),
both faction procedures and leaders (pp.5–7), and glossary/Autumn-map rules
(pp.25–27) with the implementation. The full input, including expansion material,
was read before implementation; unselected/optional content was excluded by
scope rather than substituted for base rules. There are no additional game-rule
assumptions beyond A1–A11 and the documented placeholder data. **No unresolved
implementation, build, or verification issue remains for this fixed matchup.**
The results are limited to the documented faction choice, placeholders,
assumptions, and checks actually run.
