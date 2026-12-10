# Gaia Project

Two-player standard base game from the English **Gaia Project** rules, copyright
2017 Feuerland. The files do not name an edition number. Both players choose
among all fourteen factions on different faction boards. This implementation
uses the seven-sector, outlined-side two-player board on rulebook page 4,
ordinary clockwise turns, neutral final-scoring satellites, and six rounds.
The first-game faction/placement preset, variable-board and variable-turn-order
options, and solitaire Automa are excluded. The general faction selection and
initial-placement procedures on page 19 are used rather than the first-game
preset. There is no expansion or FAQ/errata in the input.

## Input documents

Physical PDF pages, including covers; SHA-256 recorded before implementation:

| File in `../source_template/input/` | Pages | SHA-256 |
| --- | ---: | --- |
| `Gaia-Project-Rules-CG.0609sm2_1.pdf` | 24 | `3d3202b1783227e219203d88ec97e92e1a663bcc9a1af516641fe6a013ec2a26` |
| `Gaia_Project_Automa_rules_EN_Web.pdf` | 8 | `3117492183ae3349ff33f54eae3351737a2f8cb430cacf1b0e8683885d810604` |

Both are official rule documents and were read completely. No non-official
input documents were present. Automa is an explicitly separate solo variant;
its simplified mechanics and faction-card values do not apply to this game.
All page references below are physical pages of the main rulebook unless a
filename is given. No external game information was used. The prepared template
was neither fetched nor updated.

## Environment and verification

Use the already activated Linux Conda environment described by `environment.yml`
(Rulebook 0.4.18 and LLVM 22.1.8). Its `bin` directory must be on `PATH`:

```sh
export PATH="$CONDA_PREFIX/bin:$PATH"
cmake -S . -B build_cmake -G Ninja
cmake --build build_cmake --target verify_all
```

Compiler invocations use only the copied CMake infrastructure, CTest, and the
build-local compiler wrapper. To replay the trace separately:

```sh
rlc-action game.rl traces/game1.trace.txt \
  --rlc "$PWD/build_cmake/rlc-with-clang" \
  --stdlib "$CONDA_PREFIX/lib/rlc/stdlib"
```

`CMakeLists.txt`, `cmake/rulebook_game.cmake`, and `environment.yml` are unchanged
copies of the prepared template. `game.rl` contains the state machine and rules;
`game_main.rl` checks a complete reproducible game; `game_test.rl` contains
rule-derived unit tests; `game_fuzz.rl` replays parsed legal actions against
both setup and a fully initialized first-round state. `traces/` contains a
complete terminal trace and its independently derived complete final state.
Build products, test logs, corpora and any crash artifacts stay in `build_cmake/`.

## Representation and actions

Faction IDs, in the order of the faction descriptions (left column then right):
0 Terrans, 1 Lantids, 2 Xenos, 3 Gleens, 4 Taklons, 5 Ambas,
6 Hadsch Hallas, 7 Ivits, 8 Geodens, 9 Bal T'aks, 10 Firaks,
11 Bescods, 12 Nevlas, 13 Itars.
Planet IDs follow the illustrated terraforming cycle:
Terra 0, Ice 1, Titanium 2, Swamp 3, Desert 4, Volcanic 5, Oxide 6;
Gaia 7, Transdim 8, Lost 9; empty space -1.

The map has 133 hexes (19 per sector), including 40 illustrated planets.
Coordinates, planet types, sector membership and relative positions are
transcribed from page 4, not placeholders. Axial hex distance is
`max(abs(dq),abs(dr),abs(dq+dr))`. Cells are indexed in sector order 01–07,
then by local row `r=-2..2`, then `q=-2..2` within radius two.
The sector centers are `(-2,-3),(-5,2),(0,0),(-3,5),(3,-5),(5,-2),(2,3)`.
Paths may cross occupied planets. Gaiaformers do not originate range.

The state includes eight mines, four trading stations, three labs, one institute,
two distinct academies, three Gaiaformers and twenty-five satellites per color.
Two satellites mark final scores, leaving twenty-three for federation and Lost
Planet markers. The seven player markers are represented by six research levels
and VP. Resource-track markers, fifteen federation record tokens and twenty
action tokens are represented by their recorded state. The common supplies
retain thirty QIC, fifty ordinary power tokens, twelve Gaia overlays and one
Lost Planet. Seven faction boards, six Ivits stations and the Taklons brainstone
are represented; unused factions' pieces are outside play. Components needed
only for other player counts and the Automa are excluded.

All ten boosters, ten round tiles, six final tiles, nine standard tile types
(four copies each), fifteen advanced tiles and nineteen federation tokens are
represented. Six advanced tiles, six round tiles, two final tiles and five
boosters enter play. One of the eighteen ordinary federation tokens is reserved
at Terraforming 5; the special nineteenth token is reserved for the Gleens.
Technology and federation values are taken from pages 2, 4, 8, 23 and 24,
including their illustrations. Covered standard tiles retain their identity
while losing all effects. Previously formed federations retain their identity
when structure power changes.

Before `choose_factions`, `arrange(group,slot,tile)` selects a realization of the
random setup: groups 0 rounds, 1 advanced tiles, 2 final tiles, 3 exchange a
selected/unselected booster, 4 Terraforming federation token, 5 standard tile
placement. A selected duplicate swaps positions. Default draws select the first
eligible IDs. These are choices of legal random outcomes, not placeholder tile
data. Player zero holds the initial first-player marker (page 4 allows choosing
its holder by any method). Initial structure placement and booster selection
then follow their required orders.

Round phases are income, Gaia, actions and cleanup. Each income icon is a
separate collectible source so charging and gaining power can be ordered.
`finish_income` requires all applicable sources. Gaia allows the Terrans and
Itars their institute choices before tokens return to the cycle.
A main action leaves an after-action free-action window. `end_turn` closes it;
passing closes the turn immediately. A passive charging window temporarily
suspends the acting player's turn, including compound upgrade/technology effects.
A passed opponent can still charge. Free conversions never replace the main
action. A player can always pass before the game ends.

Building, Gaia projects, all upgrade branches, federation formation, research,
power/QIC spaces, all special actions, all listed free conversions, faction
abilities, passing, scoring and tied victories are implemented.
`TechChoice.track=-1` declines optional tech research; a direct research action
always advances. `Payment.bowl` selects individual tokens from areas I/II/III;
the brainstone can be selected separately. Power spending supports the
brainstone's value of three and the Nevlas' doubled tokens.

Federations validate connectivity, nonadjacency to old federations, structure
power, the satellite supply and payment. Node-weighted Steiner dynamic
programming finds the minimum satellite cost among subsets of the chosen
structures meeting the power threshold. Directly connected structures are
grouped before that search. A redundant planet is permitted when it adds no
satellite, as in page 15's allowed example. Ivits extensions include their
existing federation and must add a new planet or station. This exact search is
exponential in the number of disconnected selected groups; the tests exercise
small networks, not its worst-case performance.

## Placeholder data

All placeholders are centralized between `initial_resource` and `neutral_target`
in `game.rl`, under `PLACEHOLDER:` comments. Source:
`Gaia-Project-Rules-CG.0609sm2_1.pdf`, with pages below.
Game results depend on these values and **do not reproduce the published game
exactly**. No values were supplied from memory or another edition.

| Set | Missing values and fixed procedure | Source pages |
| --- | --- | --- |
| Starting ore, credits, knowledge and QIC | Four independent sets of 13 values; cycle 1,2,3 across factions 1–13, skipping stated Terran values 4,15,3,1. Thus each missing field is `1+(f-1)%3`. Apply faction abilities and stated level-one research bonuses afterward. | 6,20–21 |
| Starting ordinary power | 39 values in faction order, then bowls I/II/III; cycle 1,2,3. Terrans' stated 4,4,0 are skipped. | 6 |
| Starting research | 77 values, faction order then Terraforming, Navigation, AI, Gaia, Economy, Science. Cycle 0,1 through the starting levels allowed on page 6. Skip Terrans Gaia=1 and all six Ivits levels=0. Bal T'aks Navigation is already 0. | 6,21 |
| Faction income amounts | 264 values. Nineteen slots per faction: three base ore/credit/knowledge icons, eight mine slots, four trading slots, three lab slots, one institute slot. Cycle 1,2,3 in faction/slot order, skipping stated Terran base ore=1 and Xenos institute QIC=1. Slot `s` uses index `19*f+s-1`, subtracting one more after faction 2; amount `1+index%3`. Stated icons override the formula. | 6,10,20–21 |
| Faction income categories | 208 values. Among sixteen structure slots per faction (mine, trading, lab, institute order), skip the fifteen illustrated Terran mine/trading/lab categories and Xenos institute QIC. Cycle ore,credits,knowledge,QIC,charge power,VP, the six resource-effect categories described on page 24. The first open icon is the Terran institute; then continue with faction 1's mine slots. Base icons use the pattern in assumption 11. | 6,10,20–21,24 |
| Neutral final-score targets | Five missing numbers in final-tile order: federation structures, total structures, types, Gaia, sectors, satellites. Cycle 1,2,3, skipping the stated satellite target 8. Full values: **1,2,3,1,2,8**. | 7,18 |

All cycles use procedure **3d(3)**, after retaining stated data under **3d(1)**.
There are no exact-relation, single-value or placeholder-layout substitutions.
The cycles satisfy the resource caps, initial research restrictions, component
counts and map constraints together. **Rule 6 changed no placeholder values;
no constraint had to be broken.** Effects such as the Gleens converting incoming
QIC to ore are applied as mechanics, not changes to their placeholder fields.

The first-round trace uses these explicit faction entries:

| Faction | Resources before research (ore,credits,knowledge,QIC) | Power I/II/III | Starting research |
| --- | --- | --- | --- |
| Terrans | 4,15,3,1 (stated) | 4,4,0 (stated) | 0,1,0,1,1,0 |
| Xenos | 2,2,2,2 | 1,2,3 | 1,0,1,0,1,0 |

## Rule assumptions

All eleven resolutions below are marked `ASSUMPTION:` in `game.rl`; pages refer
to `Gaia-Project-Rules-CG.0609sm2_1.pdf`. Results depend on these assumptions.
No FAQ overrides or unresolved contradictions were identified. These are all
the additional rule interpretations used.

1. **Brainstone charging order (9,20; step 3).** When ordinary tokens and the
   brainstone share a bowl, charge ordinary tokens first. Normal bowl priority
   and the brainstone's stated spending value remain in force.
2. **Exhausted supplies and markers (3,9; step 2).** Gain only the available
   ordinary-power/QIC tokens, following charging's stop-at-capacity procedure.
   Spending/discarding returns tokens to the common supply. Track, action and
   federation record markers record state and impose no additional action cap.
3. **Optional technology advancement (13; step 3).** The statement that a player
   "may advance" permits declining that advancement. Tile acquisition remains
   mandatory when an upgrade grants one; exhaustion/prohibitions never block
   acquiring a restricted standard tile just because its research cannot advance.
4. **Automatic federation enlargement (14–15,22; step 2).** Apply the adjacency
   rule to the Lost Planet, connected new structures and Ivits stations as to
   ordinary colonization. Joining two old federations does not merge their labels.
5. **Bescods swapped positions (20–21; step 3).** Swap the institute/academy
   upgrade branches and trading/lab income rows. Named buildings retain the
   explicit costs given on page 13 and their specified technology acquisition.
6. **Geodens history (21; step 3).** Record types colonized before the institute,
   so its parenthetical exclusion continues to apply even if those planets'
   structures change later. A later first colonization of another type gains 3
   knowledge as stated.
7. **Ivits extensions (20; step 3).** Preserve one federation label, require a
   connected addition, and measure its current structure power against 7X.
   The Terraforming token is excluded from X. Previously enlarged planets
   cannot be presented again as a new addition.
8. **Lost Planet marker (22; step 2).** Use an available personal satellite for
   its marker, following the personal-supply procedure used for satellites.
   That marker counts as a mine/structure and does not score as a built satellite.
9. **Multiple passive offers (13,17; step 3).** Resolve compound-action triggers
   in their effect order, each in a separate response window. No offer is lost.
10. **Taklons optional passive charge (20; step 3).** The extra institute token
    is gained when its owner accepts the charge offer, before or after charging
    as that player chooses. Declining the offer also declines this token.
11. **Unshown faction-income structure (6,10; step 2).** Reuse the illustrated
    faction-board pattern for base ore/credit/knowledge income and one income
    icon per uncovered mine/trading/lab/institute slot. Missing values and icon
    categories use the placeholder sets above. Keep the two expressly stated
    academy effects; the Xenos institute's expressly stated QIC replaces its
    power-token income. The Bescods exchange the two indicated income rows.

## Independent expected-state derivation

`game1.trace.txt` and `main()` place Terran mines at cells 5 and 55 and Xenos
mines at 12,25,56, following forward/reverse/extra-Xenos placement order.
Xenos take booster 0, Terrans booster 1. Neither player builds or researches;
both take all income, finish Gaia, then pass in player order each round.
The boosters held in rounds 1–6 are Terrans `[1,2,0,1,2,0]` and
Xenos `[0,1,2,0,1,2]`. Only boosters 0,1,2 exchange; there is no pass VP.

After level-one bonuses, starting resources are Terrans `(4,15,3,2)` and
Xenos `(4,2,2,3)`. The Terrans' fixed base/structure/economy income per round is
`(5 ore,3 credits,2 knowledge)`, plus one charge. The Xenos' is
`(5 ore,6 credits,1 knowledge,2 VP)`, plus one charge. Booster 0 adds ore and
knowledge, booster 1 adds two credits and one QIC, and booster 2 adds one ore
and two new power tokens. Each booster occurs twice for each player.
Applying resource caps gives Terrans `(15,30,15,4)` and Xenos `(15,30,10,5)`.
Charging after receiving the new power tokens gives final power bowls
Terrans `(2,10,0,0)` and Xenos `(1,4,5,0)`.

Before final scoring, VP is 10 and 22. Neither player reaches research level 3.
Resource scoring gives `floor(60/3)=20` and `floor(55/3)=18` VP. For federation
structures both have zero behind the neutral target 1, so each receives
`(12+6)/2=9`. For total structures the Xenos have 3 and earn 18; the Terrans
have 2, tied with the neutral target 2, and earn 9. Totals are therefore
**Terrans 48, Xenos 67; player 1 wins**.

The expected file records every field, not just those totals: unchanged map and
supplies, the five mines, starting research, final resources/power, current-round
income flags, both passed flags, returned boosters, zero unused counters,
round 6/terminal phase, and the winner. It was constructed from the values and
arithmetic above before replay; program output was not used as its oracle.
Unit-test fixtures likewise specify their own initial values and calculate
costs, bonuses, range and scores directly from the rules and these tables.

## Verification record

The main playthrough, unit suite and complete trace passed during development.
The first complete verification exposed a sandbox limitation: LeakSanitizer
cannot operate under ptrace. Its crash artifacts were retained. Final results
are recorded below after rerunning the prescribed target without that sandbox
restriction; sanitizer instrumentation and all test definitions remain enabled.

Development failures and corrections:

- A comment immediately after `actions:` was rejected as an empty expression;
  moved it outside that syntax position.
- Incomplete custom constructors left nested fields uninitialized, failing the
  initial-state unit test, main outcome and trace. Explicitly initialize every
  player, cell, array and world field. The hand-derived trace state stayed fixed.
- The passive-cost unit test found mutation of a referenced numeric argument in
  the power helper. Copy its inputs before consuming the charge, preserving the
  amount used to pay VP.
- Corrected test fixtures that accidentally enabled the Bal T'aks institute or
  attempted a range-two station with basic range one. Corrected a test's count
  of distinct fixture planet types from four to three by inspecting its inputs.
- Final illustration review corrected the page 7 neutral-target example: its
  value 8 belongs to satellites, rather than Gaia planets. The five missing
  values were cycled again with that stated field skipped; the trace uses
  the unchanged first two targets.
- The first sanitizer/fuzzer runs completed their iteration counts but failed
  LeakSanitizer's process-inspection check under ptrace; no instrumentation was
  disabled. Those artifacts remain under the build directory.

No compiler defect has been established. The constructor and parameter issues
were addressed in game-specific code. The diagnostic Clang target-triple warning
comes from linking the generated IR to the configured Conda target.

Final prescribed verification passed after the final source changes:

| Check | Actual result |
| --- | --- |
| `cmake -S . -B build_cmake -G Ninja` | Passed; configured Conda LLVM 22.1.8 and the template's RLC monitor |
| `cmake --build build_cmake --target verify_all` | Passed; 5/5 CTest cases, 10.94 seconds |
| `game_test` | Passed; full six-round playthrough, 48–67, player 1 wins |
| `unit_test` | Passed; all 40 discovered `test_...` functions ran and reported OK |
| `sanitizer_test` | Passed; 100 ASan/LeakSanitizer-enabled runs |
| `fuzzer_test` | Passed; 10,000 runs, seed 418, legal-action checks and invariants |
| `trace_test` | Passed; complete terminal trace matches the full hand-derived state |

The final unit log is `build_cmake/temp/test/unit_test.log`; trace log is
`build_cmake/temp/test/traces/game1.log`; summary is
`build_cmake/temp/test/ctest.log`. The three protected build/environment files
were compared byte-for-byte with the source template and match.

A possible comment-parser compatibility issue was avoided by relocating the
comment after `actions:`; no compiler defect is confirmed or left unresolved.
The final review also added a regression for technology's immediate QIC paying
for its own research-granted Lost Planet placement. No tests or assertions were
removed, and no correct expected result was changed to obtain a pass.

There are no unresolved build/test failures or known omitted in-scope actions.
Testing establishes the cases exercised; it does not prove semantic correctness
for every possible play or the worst-case cost of the federation search.
