# Ark Nova compiler experiment

English Ark Nova rulebook Version 1.2 (2021), with the supplied Glossary,
Icon Overview, and FAQ v2. Two players, standard base-game actions, Map A
starting structures. Solo rules and alternate noninteractive effects are excluded.

This is a user-authorized approximation for exercising the RLC compiler. It is
not a claim of exact published-game fidelity. All 212 Zoo card instances (128
animals, 64 sponsors, 20 projects), 12 base projects, 11 final scoring cards,
9 bonus tiles, 15 unique buildings, 5 partner zoo types, 3 university types,
and two sets of five upgradeable actions are represented. Supply tiles and
money use the rulebook's substitute-component rule rather than finite counters.

## Build and verification

Use the activated Linux Conda environment from environment.yml:

    cmake -S . -B build_cmake -G Ninja
    cmake --build build_cmake --target verify_all

Only the template's CMakeLists.txt, cmake/rulebook_game.cmake, and environment.yml
are copied, unchanged. game.rl contains rules and data; game_main.rl is a
reproducible terminal play; game_test.rl contains rule-derived tests;
game_fuzz.rl parses actions and asserts state invariants; traces contains complete
trace/expected-state pairs. Build diagnostics are retained in build_cmake.

## Placeholder data

All placeholder definitions are centralized near the start of game.rl and at
explicitly marked data functions. Original section 3d is used where practical;
the user's later authorization permits reasonable assumptions for other gaps.
Results depend on these values and do not reproduce the published game exactly.

* Animal instances 5-127: costs and appeal 1,2,3; size 1-5; category 0-6;
  continent 0-4; ability 0-29; effect amount 1,2,3; water 0,1; rocks 0,0,1,1.
  Petting animals override size to one, omit continent/terrain, and use Petting.
  Each eleventh animal requires one research icon. Rule 3d.3; rulebook pp.2,11-13.
* Known illustrated Porcupine, Flamingo, Badger, Eagle-Owl, and Lynx override these
  cycles with the values visible on pp.12-13. Other animal identities and exact
  faces are synthetic. Petting capacity, enclosures, discounts, icons, release,
  after-finishing effects, interactive tokens, extra actions, and migration remain.
* Sponsor levels cycle 1,2,3 (64 instances). Icons cycle categories and continents.
  Rule 3d.3, rulebook p.17. Sponsor indices correspond to glossary cards 201-264.
  Branches preserve the principal categories of sponsor effect; details below.
* Zoo project metadata cycle category/continent icons. All 32 projects have three
  levels. Ordinary requirements 5,4,2 and rewards 5,4,2; release sizes 4+,3,2 and
  rewards 5,4,3. Five breeding projects require three icons and award two CP.
  Rule 3d.3 and illustrated values, rulebook pp.15-16 and glossary p.1.
* Board: axial 9x8 hex rectangle, 72 cells. Rocks 8,17,54,63; water 26,35,44,53;
  upgrade-only cells 61,62,70. Bonuses at positive multiples of six above three:
  kind = 1+(cell/6)%6, cycling money5, draw1, X1, reputation1, snap1, money10.
  Rule 3d.5 approximation, rulebook pp.4-7,10. Starting enclosure cells 0,1,9,
  kiosk cell2. Remaining footprints use connected five-cell prototypes, rotation
  and reflection; unique footprints use size 1,2,3 in order (reflection forbidden).
  Exact printed tile shapes and board layout are approximated.
* Final card0 uses illustrated large-animal thresholds 1,2,4,5; card2 uses
  Sponsored Zoo's 3,6,8,10. Other nine cards cycle projects, building-count/3,
  reputation/3, and category variety; all cap at four CP. Rulebook pp.2,19 and
  glossary p.8; rule 3d.3 plus authorized scoring approximation.
* Reputation bonus positions assumed 4 (worker), 8 (upgrade), 12 (X), 15 (money5).
  Income assumed min(35,7+floor(4*appeal/7)), preserving 7 appeal -> 11 money.
  Target assumed min(114,124-3*CP), preserving rulebook p.19's 16->76,18->70,20->64.
  Rule 3d.4 plus explicit authorized interpolation.
* Four active conservation bonus tiles are indexed 0-3; the other five are stored
  but unselected. The bonus choices currently map to existing free-build effects.
  Fixed setup order replaces shuffling: card at deck position k has ID (127+k)%212.
  First six form the display. Each player takes the next eight, retaining the
  first four. Final cards initially 0,1 versus 2,3. Setup randomness is therefore
  reproducible; choices and variable draws during play remain represented.
* Section 3d.6 changes animal ID9 category 2 (predator) to 1 (herbivore), and
  ID39 category 4 (reptile) to 1, because the Flock category in glossary p.2
  consists of herbivores. No other rule-6 cycle changes were made. Other
  special cases are stated-data overrides or authorized approximations; this
  is not a claim that every published component constraint is met.

## Assumptions and approximations

Sponsor Magnet takes all Sponsor cards in the display into hand. Resistance takes
the lowest unused Final Scoring card. Zoo deck exhaustion recycles discarded cards
in ascending cyclic ID order; if none exists a draw returns no card. These resolve
the three previously reported gaps under the user's later authorization.

Immediate effects are a selectable effect queue; after-finishing effects are
separate. Numeric effect choices use deterministic fallbacks when invalid for the
particular ability. Extra actions reuse the same action machine. Hypnosis uses an
opponent's low action slot but approximates inherited upgrade/penalty treatment.
Venom reserves two money for end-turn payment rather than rolling back a turn.
Interactive target/tie selection and Pilfering payments use deterministic policy.
Hunter, Scavenging and Perception keep the earliest eligible draws, rather than
presenting every possible keep/discard selection. Flock eligibility checks a played herbivore with a sufficiently large size
requirement. Standard-enclosure release first prefers enclosures meeting terrain
requirements, then falls back to size, following the FAQ. Special-enclosure
migration repeats for a selected subset until the player chooses option zero.

Sponsor costs and conditions are synthetic. Sponsor 201's card income, 206's CP
income, 209's X income, 220's money income, 231-235's tiered incomes, discount,
engineer, expert, research, immunity, bonus-building, and token-charge categories
are represented. Some permanent and endgame formulas use shared generic thresholds
and some individual sponsors use a one-appeal effect instead of their exact
published formula. Card223 is synthetic. WAZA and icon-trigger filters, border and
isolated-space sponsors, Side Entrance behavior, breeding wildcards, and some
building-specific requirements are approximated. Supporting projects deducts
workers and enforces occupied levels and seven map bonuses; some project icon,
release-category, and newly played display surcharge conditions are approximated. Association
tasks must be distinct within an upgraded action. Universities use the illustrated
bonuses: hand limit five/+1 reputation; two research; one research/+2 reputation.
Bonus-trigger order is queued rather than allowing every permutation.

These limitations are retained openly; passing tests only verifies the implemented
model and tested official rules, not complete Ark Nova semantic fidelity.

Additional model limits: Assertion and Dominance directly activate a chosen
hidden base project rather than representing its intermediate hand-card state.
All birds are treated as eligible for the aviary. Animal records currently carry
one animal-category and one continent icon, so the rare printed double icons and
bear subcategories are approximated. Extra-action target restrictions and upgrade
inheritance use the simplified shared action machine. Animal cards' special
enclosure occupancy uses their common effect-amount parameter. Repeated Cards
and Animals actions use a simplified repeated-action budget. An impossible
effect choice can resolve without a benefit; paid primary actions still require
a legal concrete target. These are semantic limitations, not failing checks.
The experiment retains the named effect categories and component instances, but
does not claim their complete physical-card detail.

## Hand-derived checks and terminal play

Tests use rulebook setup pp.4-5 (25 money, four retained cards, blocked two-player
levels), turns p.8, hex/build pp.6,10, association pp.14-16, illustrated Porcupine
and Flamingo p.13, kiosk income p.18, final scoring p.19, and FAQ track caps.
Expected arithmetic is stated in tests: pavilion 25-2=23 and +1 appeal; donation
25-5=20 and +1 CP; Porcupine 25-8=17 and +3 appeal, reversed by release.

Terminal fixture: player0 plays Medical Breakthrough (internal ID133), then builds
one pavilion at cell3. Players repeatedly use Sponsors for money, deliberately
triggering breaks. Medical Breakthrough grants player0 one CP per break; at CP2
choose a worker, at CP5 and CP8 take five money. At CP10 discard final cards1,3.
Retain large-animal and sponsored-zoo finals, both worth zero in this play.
At CP41, target=1 and appeal=1 triggers the end during a break. Both take their
last turn. Player0 scores 1-1=0, player1 scores 1-114=-113; player0 wins.
The trace contains 368 completed turns and 41 breaks. After the initial three
turns, break n occurs at turn 5+9*(n-1), with turns indexed from zero. The last
break is at turn365; turns366 and367 finish the game. Sponsor money totals are
183 (player0) and188 (player1). Player0 money is 25-2+183+41*(7+1)+5+5=544;
player1 money is 25+188+41*7=500. Remaining display IDs are13-18 and deck position
is104. Player0 hires one worker at CP2, so the final worker totals are2 and1.
Both have five X-tokens. The complete expected state is independently assembled
from these calculations and unchanged setup fields. It is not copied from runtime
output. Effect queues use 256 fixed slots each, canonicalized to zero on removal;
expected serialization includes these slots and count zero.

## Verification and collected diagnostics

The final protected verify_all run passed all five tests (7.52 seconds):
game_test, unit_test (all 15 discovered tests), sanitizer_test (100 runs),
fuzzer_test (10,000 runs), and trace_test (the complete 1,560-action trace). No tests or assertions have been removed or weakened.
Compiler invocations use only the template CMake targets or configured trace tools.
The active monitor records compiler diagnostics and source snapshots under
/home/bingxunding/rulebook_experiments/logs/experiment_002/.

Observed diagnostics: RLC rejected reserved variable name actions in main/fuzz;
renamed to steps/trace. A temporary diagnostic print needed serialization.print.
Runtime investigation found zero-initialized nested class-array elements; explicit
Zoo/Project initialization restored the expected setup. A vector-backed nested
state copy timed out inside Vector<Effect>.drop/assign under ASan, and unit tests
hung. The implementation now uses explicitly initialized fixed-capacity queues;
overflow asserts rather than silently dropping effects. These observations are
not claimed to be confirmed compiler defects. Parenthesizing the multiplication
in the income formula fixed the rulebook's 7 appeal -> 11 money regression.

Inside the sandbox, LeakSanitizer could not inspect processes. The suite is run
outside that sandbox with approval, with sanitizers fully enabled and no build
configuration changes. Historical timeout/crash artifacts are retained in the
build directory. The sole compiler warning is LLVM's target-triple override.
Scoring chooses the highest numeric score, including zero/negative totals, with
project count as the tiebreaker and winner=-1 for shared victory.

## Input inventory

| File | Physical pages | SHA-256 |
|---|---:|---|
| rules.pdf | 20 | f6b4eedc68e993f61b4c5cb5d99bb4af399da0be3de4781321bcba1ba44516f6 |
| Ark-Nova-Glossary.pdf | 8 | 3fbaeaa69b489cfb0bfa2410137c910cfb926731dabbdf3b4c2285c1f2fc525e |
| Ark-Nova-Icon-Overview.pdf | 2 | 990847b22feb32f6febb19e3643d5bda5260de3908bebce353dd698cecf0ae16 |
| Ark-Nova-FAQ-v2.pdf | 3 | 20b66dc9a3db83518127192e219f57d3dd8fbdc1b298662d00c808d4d922a8cd |

All four supplied files are official rule documents for this game. FAQ overrides
are applied where represented. No external game sources were used.
