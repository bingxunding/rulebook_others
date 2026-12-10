# Terra Mystica

This repository implements the standard, variable **main game** for **two players**, including selection of any of the 14 base factions. The introductory preset setup is excluded. The supplied English rulebook credits Capstone Games and ©2012 Feuerland Spiele; it does not explicitly name an edition. The filename's `3rd` is not treated as an edition statement.

## Input provenance

All rules come exclusively from the prepared local input. The entire PDF, including its illustrations and six appendices, was read. There are no FAQs, errata, nonofficial documents, or other nonhidden input files. No source was fetched or updated.

| Input file | Physical PDF pages | SHA-256 |
| --- | ---: | --- |
| `source_template/input/EN_terra_mystica_rules-3rd_CG_web.pdf` | 20 | `539a1d923c8c6d3ba72842770c44c25e202e6e9349a267937831cc7f4a77c007` |

All page references below refer to this PDF; physical and printed page numbers agree.

## Environment and verification

Use the already activated Linux Conda environment described in the unmodified `environment.yml` (Rulebook 0.4.18, LLVM 22.1.8). From this directory:

```sh
cmake -S . -B build_cmake -G Ninja
cmake --build build_cmake --target verify_all
```

The compiler is invoked only by the supplied CMake/CTest infrastructure or its permitted replay command:

```sh
rlc-action game.rl traces/game1.trace.txt \
  --rlc "$PWD/build_cmake/rlc-with-clang" \
  --stdlib "${CONDA_PREFIX}/lib/rlc/stdlib"
```

`game.rl` contains state, actions, data, legal choices, automatic effects and scoring. `game_main.rl` runs the first complete hand-calculated game. `game_test.rl` contains focused rule tests. `game_fuzz.rl` legally sets up factions before parsing input with `parse_actions`; every parsed action is checked with `can apply`. `traces/` contains complete games and their independently calculated entire final states. Build products and crash artifacts stay in `build_cmake/`.

The configuration files are exact copies of the prepared template. The template itself is untouched.

## Representation and action interface

Players are numbered relative to the starting player, who is player 0. This relabels the external gardening criterion on p.5 without changing turn order. Setup choices represent legal shuffled outcomes and player choices, not a fixed introductory setup: select six distinct scoring tiles in reverse round order (spade tile excluded from rounds 5/6), five distinct bonus cards, then the two factions, then place initial dwellings in the prescribed order, then select bonuses in reverse player order. `setup(choice)` checks the current setup stage. Two factions sharing a colour cannot coexist.

Faction IDs, in appendix order within each terrain pair: 0 Auren, 1 Witches, 2 Alchemists, 3 Darklings, 4 Halflings, 5 Cultists, 6 Engineers, 7 Dwarves, 8 Mermaids, 9 Swarmlings, 10 Chaos Magicians, 11 Giants, 12 Fakirs, 13 Nomads. Terrain IDs are plains 0, swamp 1, lakes 2, forest 3, mountains 4, wasteland 5, desert 6, river 7. Cult IDs are Fire, Water, Earth, Air (0–3).

The map is transcribed from p.5: nine staggered rows of 13/12 cells, numbered consecutively, giving 113 cells (77 land, 36 river). Terrain, river positions and hex adjacency are stated illustration data, not placeholders. Shipping crosses only rivers; bridges supply direct adjacency; flight/tunnelling supply indirect adjacency. Players may elect a valid flight/tunnel from another structure even when the target also has direct access, paying its extra cost and taking its four VP. Towns use direct connectivity, with the Mermaids' elective river exception. Final areas use each faction's permanent connectivity, excluding temporary bonus shipping.

`move(kind,a,b,c,d)` takes one main action. Unused arguments can be zero.

| kind | Meaning | Arguments |
| ---: | --- | --- |
| 0 | Transform and/or build | a cell, b final terrain, c build flag, d optional flight/tunnel flag |
| 1 | Advance Shipping | none |
| 2 | Lower spade exchange rate | none |
| 3 | Upgrade | a cell, b new building (2 TP, 3 temple, 4 SH, 5 sanctuary) |
| 4 | Send priest | a cult, b order slot 0–3, or -1 to return priest for one step |
| 5 | Board Power action | a action (0 bridge, 1 priest, 2 workers, 3 coins, 4 one spade, 5 two spades), b/c bridge endpoints, d sacrifices |
| 6 | Special action | a source (0 bonus cult, 1 bonus spade, 2 favor cult, 3 faction); b cult/cell, c Nomad build flag |
| 7 | Pass | a next available bonus card; -1 in round 6 |
| 8 | Engineers' worker bridge | a/b endpoints |

`convert(kind,sacrifice)` is auxiliary: kinds 0/1/2 spend 5/3/1 Power for priest/worker/coin; 3 priest to worker; 4 worker to coin; 5/6 Alchemists' VP-to-coin/2-coins-to-VP. Sacrifice is the exact shortage, removing two Bowl II tokens for each token made spendable. Conversions remain available during one's own pending choices and after the main action. They never consume the main action.

`resolve(kind,a,b,c)` handles immediate choices. Kind 0 accepts/refuses the opponent's Power (a=1/0); 1 chooses a Cultist cult; 2 selects a favor; 3 chooses Darkling ordinations; 4 chooses town tile a for network at b with optional Mermaid river c (-1 ordinary); 5 spends free spades at cell a toward terrain b with c=build flag plus 2 to elect flight/tunnelling; 6 forfeits remaining free spades; 7 chooses a physical terrain tile a. The active player is recorded in state; leech is a decision for the other player. Newly formed ordinary towns must be resolved before play continues. Mermaid river towns are elective.

After all main actions for a turn (one, or two for Chaos Magicians) and immediate choices, `end_turn()` advances to the next unpassed player. It also leaves a window for auxiliary conversions. When both pass, the two `cleanup()` decisions acknowledge cult bonuses in next-round order; free spades must resolve before acknowledgement. No cleanup occurs in round 6.

Scoring tile IDs: dwelling/Water-priest 0, dwelling/Fire-Power 1, TP/Air-spade 2, TP/Water-spade 3, SH-or-sanctuary/Air-worker 4, SH-or-sanctuary/Fire-worker 5, spades/Earth-coins 6, towns/Earth-spade 7. Bonus IDs: priest 0, worker+Power 1, six coins 2, shipping+Power 3, spade+coins 4, cult+coins 5, dwelling pass 6, TP pass 7, SH/sanctuary pass 8. Town IDs: priest/9VP 0, four cults/8VP 1, workers/7VP 2, Power/6VP 3, coins/5VP 4.

Favor IDs 0–3 are the three-step Fire, Water, Air, Earth tiles (the illustration order on p.18). IDs 4–7 are the two-step Fire/Water/Air/Earth tiles granting the town threshold, cult action, four Power income, worker+Power income. IDs 8–11 are the one-step Fire/Water/Air/Earth tiles granting coin income, TP build VP, TP pass VP, dwelling build VP.

All component limits are retained: 8/4/3/1/1 buildings, seven priests, three bridges per faction; 12 initial Power each; 56 double-sided terrain tiles; 28 favors; ten towns; eight scoring tiles; nine bonus cards, five selected. Tile placement explicitly chooses an available physical tile and releases a replaced overlay. Unused factions' components remain outside play. Markers and the 17 action tokens are represented by tracks/flags: at most six board actions and six player-owned special-action flags can be covered simultaneously, below 17. The 65-worker supply and 40/25/20 coins of values 1/2/5 are represented as unlimited integer resources, as explicitly required when their physical supply runs out (p.8). Victory counters, starting-player and game-end markers, and presentation-only overview tiles/bags require no separate moves.

## Placeholder data

**Game results depend on these values and do not reproduce the published game exactly.** All missing data is defined in the initial data-functions block of `game.rl`, with `PLACEHOLDER:` source/procedure comments. Stated values and exact relations take priority (d1/d2). Cycles always skip stated entries; each field/track is a separate set. No outside component values were used.

1. **Starting resources (pp.4–5; d3).** Missing factions, in order, are Auren, Alchemists, Darklings, Cultists, Engineers, Dwarves, Swarmlings, Chaos Magicians, Giants, Fakirs (10 entries). Each of workers, coins and priests independently uses `1,2,3` repeated. Witches/Halflings/Mermaids retain 3 workers, 15 coins, 0 priests; Nomads retain 2 workers, 15 coins, 0 priests from the illustrations.
2. **Initial Power distribution (p.5; d3/d2).** Missing Bowl I counts for all factions except Witches cycle through the allowed distribution range 0–12, giving 0 through 12 once in faction order. Bowl II is exactly `12 - Bowl I`. Witches retain 5/7; Bowl III starts empty.
3. **Initial cults (pp.4–5; d3/d6).** The ten missing factions above supply 40 entries in faction/Fire/Water/Earth/Air order, cycling through track levels 0–10. Four illustrated factions retain their stated levels. The no-town/no-key constraint changes three entries from 10 to 9: Darklings' Earth, Dwarves' Water, Giants' Fire. These are all d6 changes for this set.
4. **Income tracks (pp.3–5,8; d3).** Missing slots independently cycle 1/2/3 in faction then slot order. Dwelling worker track has nine slots per missing faction (base plus eight buildings: 117 missing slots); TP coin and TP Power tracks each have four (52 each); temple priest track three (39). The Witches' visible track is fixed: base 1, seven dwelling workers of 1, last dwelling 0; TP coins 2/2/2/2, TP Power 1/1/2/2; temples one priest each; SH two Power, sanctuary one priest. The eleven missing sanctuary priest entries skip Witches and the stated two-priest Darkling/Swarmling sanctuaries; they cycle 1/2/3. Ten missing SH Power entries skip Witches, Alchemists (six coins), Chaos Magicians (two workers), and Fakirs (one priest); they cycle 1/2/3. The Engineers' three temple Power entries cycle 1/2/3. Known exceptions keep their effect category and stated amount.
5. **SH/sanctuary prices (pp.3,12; d3).** For each of workers and coins independently: 26 missing entries, faction then SH/sanctuary order, cycle 1/2/3. Witches retain 4 workers and 6 coins for each endpoint as illustrated.
6. **Engineer/Swarmling TP/temple prices (pp.11–12; d3/d6).** In faction then TP/temple order, each field starts with 1/2/3/1. Workers become **1/2/3/3**; the Swarmling temple changes **1→3**, as it must exceed the standard 2 workers. Coins become **1/2/7/6**; Swarmling TP changes **3→7** and temple **1→6**, exceeding standard 6/5 coins. Engineers remain below the standard prices. Neighbor TP discounts follow assumption 1 below.
7. **Halfling exchange improvement price (p.11; d4).** One coin, satisfying the explicit cheaper-than-five relation. Other costs and six VP are stated and unchanged.
8. **Shipping endpoints/rewards (pp.4,11,20; d3/d6).** Twelve endpoints are present: Witches' endpoint 3 is illustrated, while the other eleven cycle 1/2/3 after skipping no-Shipping Dwarves and Fakirs. Their values in order Auren/Alchemists/Darklings/Halflings/Cultists/Engineers/Mermaids/Swarmlings/Chaos Magicians/Giants/Nomads are **1/2/3/1/2/3/2/2/3/1/2**. Mermaids' value changes **1→2** under d6 so the stated SH advance can occur from starting level 1. Rewards for every reachable level cycle 1/2/3 in faction/level order, skipping the stated Auren first reward 3 and Witches rewards 2/3/4. Starting shipping 0 (Mermaids 1) and improvement cost one priest/four coins are stated.
9. **Terrain tile faces (pp.3,10; d3).** 56 double-sided tiles give 112 faces. The first seven illustrated front faces are forest/lakes/mountains/swamp/wasteland/desert/plains. The other 105 faces, ordered by tile then side, cycle plains/swamp/lakes/forest/mountains/wasteland/desert. Thus the first seven backs are 0–6; for tile t≥7, faces are `(2*(t-7)) mod 7` and `(2*(t-7)+1) mod 7`. Each terrain has 16 faces across the set. No effect categories are added.

The only d6 changes are the three initial cult levels, the three Swarmling price values, and the Mermaid endpoint explicitly listed above (seven changed values total). No stated constraint had to be broken. All other placeholders remain at their prescribed cycle/single defaults. All layout positions are stated illustration data; no d5 placeholder map is used.

## Rule assumptions

**Game results depend on these assumptions.** Each resolution is marked `ASSUMPTION:` in `game.rl`. There are **ten** resolutions:

1. **Faction TP price/neighbor interaction (p.11, h2):** apply the ordinary half-price neighbor procedure to the faction's own TP coin price, rounding down. This retains both the faction exception and neighbor benefit.
2. **Mermaid SH at an already reached Shipping endpoint (pp.11,20, h3):** stop at that endpoint without inventing another level or award. The ordinary automatic SH advance and its reward apply whenever another level exists.
3. **Bridge bank pairing (p.17, h3):** interpret the unfinished bank markings and illustrated angled spans as pairs of nonadjacent land hexes sharing a river hex, at hex distance two. No extra movement geometry is introduced.
4. **Giants' other-terrain transformations (p.10, h3):** retain the stated two-spade price and the illustration/story's inability to produce other terrain; Giants transform only into their home terrain. A single cult-bonus spade is forfeited as explicitly stated on p.15.
5. **Unused free spades (pp.10,15, h3):** allow immediate forfeiture, including when there is no legal target; they can never be stored. Halflings/Alchemists still receive their stated acquisition benefits. This prevents unresolved choices from leaving the game without a legal action.
6. **Final optional resource conversions (p.16, h3):** perform all permitted resource-to-coin conversions and legal Bowl II sacrifices before scoring. Their rates are stated on p.13; no new exchange rate is introduced. Integer coin remainders remain visible in state.
7. **Replacing/restoring terrain overlays (pp.10–11, h2):** reuse the structure replacement procedure: return the old tile to supply; use the printed board face when restored, otherwise choose an available matching tile. Tiles retain both their faces and their physical quantity.
8. **Starting cult thresholds before Power setup (p.5, h3):** set the initial cult markers before distributing Power, in the stated setup order; do not award Power before any tokens exist in bowls. Later advances always award the stated threshold Power.

9. **Alchemist exchange timing (pp.13,20, h2):** reuse the general own-turn conversion window for the faction's anytime exchanges, including before/after the main action and during its immediate choices.

10. **Appendix numbering contradiction (p.17 versus pp.18–19):** follow the specific headings **III = Scoring tiles**, **V = Town tiles** on pp.18–19; set aside the p.17 general roadmap's **III = Town tiles**, **V = Scoring tiles**. Named-subject cross-references retain the actual tile effects. This applies the specific-over-general contradiction rule.

No other rule assumptions or unresolved contradictions were identified. Internal choice acknowledgements and action IDs encode the printed procedures; they do not add game effects.

## Hand-derived verification oracles

The unit fixtures construct positions by hand and calculate expected differences from the stated costs, Power flow, connectivity, tile rewards and documented data above. They cover all factions, both adjacency kinds, finite supplies, legal/illegal actions, income changes when buildings return, leech limits/refusal, keys, order slots, all conversion categories, all town bonuses, special actions, double turns, spade splits, terrain tile recycling, phase order, scoring and ties. No expected value is taken from an unverified run.

**Game 1** selects scoring tiles 0–5 in round order; bonus pool 0–4; Witches then Nomads; dwellings at 2/9 for Witches and 4/20/13 for Nomads. Initial bonuses are 2/0. Both pass every round; bonus pairs after rounds 1–5 are (1,2), (0,1), (2,0), (1,2), (0,1). Player 0 always passes first and collects five accumulated coins; player 1 collects none. Each receives the priest, worker/Power and six-coin bonus twice. Witches receive 18 dwelling/base workers plus two bonus workers plus one Air cleanup worker, with their initial three: 24 workers. Nomads receive 42 dwelling/base workers plus two bonus workers plus their initial two: 46. Coins before conversions are 32/27; priests 2/2. Six gained Power leaves Witches I/II/III = 0/11/1 and Nomads 6/6/0. Final sacrifices and conversions give **64/78 coins**, bowls **6/1/0 and 9/0/0**, resource VP **21/26**, cult VP **8/16**, area VP **15/15**. Final scores are **64/77**. All final-state arrays are the stated initial data with the five placements, five cleanup coin increments, and these arithmetically derived changes.

**Game 2** uses the same setup. In round 1 Witches upgrade cell 2 to TP, then temple, choosing Fire+3 favor; Nomads pass first. In round 2 Witches send a priest to Fire's three-step order, then upgrade cell 9 to TP. In round 3 Witches improve Shipping. Otherwise both pass, Nomads first from round 1 onwards. Bonus pairs after rounds 1–5 are (0,1), (1,2), (2,0), (0,1), (1,2). Witches' worker income totals nine, plus two bonus workers and one Air cleanup worker; initial three minus six spent leaves **9 workers**. Coins are 15+12 bonus+8 TP−17 buildings−4 shipping = **14**. Two bonus priests plus five temple priests minus two spent leaves **5 priests**, with one committed. Fire advances 0→3→6, adding one then two Power; round-2 Fire cleanup adds four; four TP incomes add four and the two worker/Power bonuses add six, resulting in all **12 Power in III**. Final coins are 14+9+5+12 = **40**, yielding 13 VP. Shipping yields 2 VP, cults 16, area 15, hence **66 VP**. Nomads have 46 workers, 32 coins, two priests and three spendable Power after sacrifice: **83 final coins**, 27 resource VP, 12 cult VP, 15 area VP, hence **74 VP**. The final Fire order is occupied, favor 0 is exhausted, and Witches have temple 2 and TP 9. These are the only changes to buildings/favor/order arrays. Both full expectations were authored from this arithmetic before replay.

## Verification results and failure history

Final results are recorded after the last prescribed `verify_all` run below. The suite is unchanged: game execution, discovered unit tests, 100 ASan runs, 10,000 fuzzer runs, and complete trace replays. Logs are `build_cmake/temp/test/ctest.log`, `unit_test.log`, and `traces/gameN.log`.

During development:

- Compilation rejected a method name shadowed by a Boolean parameter; renaming the parameter fixed it. Temporary diagnostic printing also required an import, subsequently removed with the diagnostics.
- Initial execution/unit tests and a fuzzer invariant found that nested fixed-array player elements had not received the intended initialization. Calling each player's initialization explicitly fixed all those symptoms. The initial trace timed out in that state. This is a possible compiler/language initialization issue, avoided by an equivalent explicit initialization rewrite; it is not claimed as a confirmed compiler defect.
- Trace comparison found lost final Power tokens caused by passing a field by reference to a method that modifies that field. Copying the amount into a local before spending preserves the intended complete expected state. The correct expectation was retained.
- LeakSanitizer could not inspect processes under the sandbox's ptrace restriction; rerunning the unchanged verification outside that sandbox resolved it. The sanitizer and fuzzer themselves were not disabled or reconfigured. All crash/corpus artifacts were retained.
- The added bridge unit test exposed an overly restrictive straight-centre bridge interpretation. The p.17 illustration includes angled spans. The implementation was corrected to retain these spans; the expected adjacency and cost assertions were retained.

The final implementation review also restored elective flight/tunnelling from a valid alternate structure when the destination already has direct access, and restricted a Mermaid's persistent river-town link to her own faction. Regression tests retain both interactions. These review fixes were made before the final verification run.

Final verification: the prescribed CMake configuration succeeded and `cmake --build build_cmake --target verify_all` passed **all five CTest cases** in **6.80 seconds**: `game_test`, `unit_test` (**41 discovered tests, 41 passed**), `sanitizer_test` (**100 runs**), `fuzzer_test` (**10,000 runs**), and `trace_test` (**both complete trace pairs passed**). Final trace scores are 64/77 and 66/74. The unit and trace logs were inspected to confirm that the intended cases actually ran. No unresolved implementation or verification failures remain. The initialization behavior noted above remains an unconfirmed compiler/toolchain suspicion with an effective explicit-initialization workaround. Passing this suite establishes the checks exercised, not exhaustive correctness over every possible play.
