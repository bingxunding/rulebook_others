# Dominant Species

Rulebook implementation of **Dominant Species**, GMT Games, ©2012, **3rd printing**, by Chad Jensen. Implements the standard base game with **exactly two players**, each selecting one of the six animals. Excludes the optional multiple-animal rules, random-earth setup (page 17), and shorter-deck variant (page 19). All 26 Dominance Cards and the Survival Card are included.

This is a compiler test program. Results depend on the placeholder data and rule assumptions below and **do not reproduce the published game exactly**. No game information was taken from another edition, memory, or an external game source.

## Input manifest

All nonhidden files beneath `source_template/input/` were read, including illustrations. There was one file, an official rulebook, and no nonofficial input files. Page references below are physical PDF pages, which match printed numbers. Page 5 is a graphical setup spread without extractable text.

| File | Physical pages | SHA-256 |
| --- | ---: | --- |
| `DS3_Rulebook-web_FINAL.pdf` | 20 | `a2e935b6256694655e57651a6f639d943600edc74a62bc29a65cc505e7372c48` |

The prepared template is preserved. No repository was fetched or updated, no PDF dependencies were installed, and the Conda environment was not changed. Existing Poppler executables in the Linux Conda installation were used through their absolute paths.

## Environment and verification

Use the already activated Linux x86_64 Conda environment described by `environment.yml`, with RLC 0.4.18 and LLVM 22.1.8. The three build/environment configuration files are byte-for-byte copies of the prepared template.

```sh
cd project
cmake -S . -B build_cmake -G Ninja
cmake --build build_cmake --target verify_all
```

The required checks are `game_test`, `unit_test`, `sanitizer_test` (100 runs), `fuzzer_test` (10,000 runs), and `trace_test`. Compiler invocations are made only by that build infrastructure, CTest, or the permitted trace wrapper. Manual trace replay uses:

```sh
"${CONDA_PREFIX}/bin/rlc-action" game.rl traces/game1.trace.txt \
  --rlc "$PWD/build_cmake/rlc-with-clang" \
  --stdlib "${CONDA_PREFIX}/lib/rlc/stdlib"
```

Final prescribed verification **passed all five checks** (7.59 seconds): game playthrough, **30/30 unit tests**, **100 sanitizer runs**, **10,000 fuzzer runs**, and the complete terminal trace. The unmodified `verify_all` command ran outside the restricted sandbox with leak detection intact. Logs are in `build_cmake/temp/test/ctest.log`, `unit_test.log`, and `traces/game1.log`. The first sandboxed runs of ASan/fuzzing finished their required iterations but failed during LeakSanitizer's process inspection (`LeakSanitizer does not work under ptrace`). Verification must run with leak detection intact in an environment permitting that inspection. No sanitizer option or build rule was disabled.

## Files and interfaces

- `game.rl`: state, component data, setup chance actions, all player actions, effects, and scoring.
- `game_main.rl`: reproducible complete 26-turn playthrough and independent outcome checks.
- `game_test.rl`: 30 rule-derived unit tests, including all animal choices, legality, action order, shared corners, tile scoring, special abilities, extinction, Survival, final ties, and individual card effects.
- `game_fuzz.rl`: byte parsing with `parse_actions`, guarded `can apply`, component conservation assertions, and legal setup/execution/card-choice starting campaigns.
- `traces/game1.trace.txt` and `game1.expected.txt`: complete legal setup-to-terminal trace and the complete hand-derived serialized final state.
- `cmake/`, `CMakeLists.txt`, `environment.yml`: unmodified template infrastructure.

Animal IDs are mammal, reptile, bird, amphibian, arachnid, insect = 0–5. Element IDs are grass, grub, meat, seed, sun, water = 0–5. Terrain IDs are tundra, mountain, desert, forest, jungle, savannah, wetland, sea = 0–7. Player IDs are 0 and 1, independently of animal IDs.

Card IDs, in the order the rulebook describes them, are Aquatic 0, Biodiversity 1, Biomass 2, Blight 3, Catastrophe 4, Cold Snap 5, Disease 6, Ecodiversity 7, Evolution 8, Fecundity 9, Fertile 10, Habitat 11, Hibernation 12, Ice Age 13, Ice Sheet 14, Immigrants 15, Instinct 16, Intelligence 17, Mass Exodus 18, Metamorphosis 19, Niche Biomes 20, Nocturnal 21, Omnivore 22, Parasitism 23, Predator 24, Symbiotic 25.

Action spaces are Initiative 0; Adaptation 1–3; Regression 4–5; Abundance 6–7; Wasteland 8; Depletion 9; Glaciation 10–13; Speciation 14–19 (meat, sun, seed, water, grub, grass); Wanderlust 20–22; Migration 23–28 (7 down to 2 species); Competition 29–35; Domination 36–40. Free animal abilities are separate choices and do not consume an eyeball space. Slots and action substeps are checked against the phase and execution cursor. `forfeit` completes the current voluntary action, including declining any remaining optional placements or movements.

Shuffle actions enumerate permutations; `draw_element` selects a possible draw from the actual finite bag. A random scheduler may sample these chance choices uniformly without replacement. The stored order of each of the three eight-tile stacks is never changed during play. A newly exposed stack tile is available only after reset. Dominance markers require explicit `claim` actions after changes; Survival ownership updates immediately. Dominance and species-majority scoring are independent, as required on pages 7 and 16.

The board uses axial hex coordinates with the page 5 boundary: the radius-three set excluding the two north/south tips, 35 available hexes, of which at most 31 receive the large terrain tiles. The initial center is (0,0); clockwise starting tiles are (0,-1) wetland, (1,-1) savannah, (1,0) desert, (0,1) mountain, (-1,1) forest, (-1,0) jungle. The sea underneath the central tundra is already consumed. Shared vertices have integer coordinates; one element is counted on every touching tile, never copied per tile. Fixed stores hold the 31 large tiles and up to 96 unique vertices. Vacated disk positions are reused. Unused storage is explicitly initialized and serialized as part of the expected state; it is not an additional game component.

## Placeholder data

All actual placeholder constants are centralized near the start of `game.rl`, with `PLACEHOLDER:` comments naming the document, pages, and procedure. No stated component value was changed.

| ID | Missing field | Procedure and values | Source |
| --- | --- | --- | --- |
| P1 | Terrain of the 24 extra large tiles | d3: cycle mountain, desert, forest, jungle, savannah, wetland, sea, repeated, ending mountain, desert, forest. Thus counts 4,4,4,3,3,3,3. The seven stated initial tiles are separate. The three stacks contain eight each after shuffling. | PDF pp2,4,6 |
| P2 | Physical element supply counts by type | d3 initial cycle 1,2,3,1,2,3 in element order. d6 imposes 120 total and the stated two-of-each earth setup: final counts **2,2,3,108,2,3**. | PDF pp2,4,6 |
| P3 | Missing card parameters | d4: each of the following individual missing values is **1**: Aquatic species quantity; Biomass overcrowding threshold (total species greater than 1); Blight disk removals; Catastrophe central removals; Disease added-element removals per animal; Evolution replacements; Hibernation recovered species; Immigrants species-loss quantity. Stated quantities elsewhere, including Fecundity +1 per tile and Catastrophe's one species per adjacent tile, remain stated data. | PDF pp18–19 |

P2 is the only application of d6 that changes default-cycle values: **grass 1 → 2** and **seed 1 → 108**. Two changed values are necessary because both default values violate the two-of-each setup. Keep the other four defaults, minimize grass first (2), then set seed to the remaining 108. This is the lexicographically smallest assignment with the maximum number of preserved defaults. The physical disks sum to 120. Printed default animal elements are not movable physical disks. No constraints are broken. P1 satisfies the stated total, terrain categories and three equal stack sizes. The layout is taken from the illustration, so there is no invented placeholder layout or connection.

## Rule assumptions

There are **16 numbered resolutions**. Each has an `ASSUMPTION:` comment at the relevant code. Unless explicitly stated otherwise, numbers in these procedures use P3. All source references below mean `DS3_Rulebook-web_FINAL.pdf`. Game results depend on these assumptions.

1. **A1, pp3,20 — bonus endpoints.** Use the pictured 1,3,6,10,15,21,28,36,45 track. Zero objects gives zero; the illustrated 9+ entry gives 45 for every count of at least 9. Step 3 supplies the zero case without adding a bonus.
2. **A2, p18 — Ecodiversity's incomplete effect.** Count distinct element types on the selecting animal (duplicates such as printed sun count once), and award 1 VP per type. Step 2 reuses Biodiversity's stated 1-VP-per-counted-object procedure.
3. **A3, pp13,19 — Hibernation's recovery destination.** Recover previously eliminated species only, to the gene pool. Step 2 reuses Glaciation's stated return-to-pool procedure. Never recover cubes initially set aside or the VP marker.
4. **A4, pp16,19 — Niche Biomes' incomplete effect.** After the original tile scoring, give the selecting animal that tile's first-place VP value. Step 3 preserves the explicitly mentioned first-place value and timing without changing any prior awards.
5. **A5, pp18–19 — Symbiotic's incomplete effect.** Award 1 VP per element on the selecting animal, including defaults and duplicates. Step 2 reuses the per-object VP procedure, retaining the explicit inclusion of default elements.
6. **A6, pp4–6 — coordinate interpretation.** Step 3 assigns axial labels to the pictured cells and shared corners. Retain the illustrated central layout and finite board boundary; do not introduce movement over vacant hexes. This is a coordinate convention, not a random-earth variant.
7. **A7, pp4,20 — exhausted bag on reseeding.** Leave unfillable element squares vacant. Step 2 reuses the explicit exhausted-card/deck refill procedure on page 20.
8. **A8, pp10,19 — placement into an already executed space.** The pawn remains there until that action in the following turn. Step 3 preserves top-to-bottom execution and Instinct's stated early-placement use. Future spaces can still act this turn.
9. **A9, pp14,20 — visibility after consuming a tile.** The next tile is face down until reset turns it up. Step 3 follows the stated reset flip instruction; consuming two tiles from the same stack in a turn is consequently unavailable.
10. **A10, p18 — Catastrophe central procedure.** Choose a tile and remove the central P3 quantity (or all available if fewer); then obligatorily remove exactly one species from each occupied adjacent tile. The selecting player chooses each victim, including own species when necessary. Step 3 fills only the incomplete central part, retaining the mandatory adjacent part.
11. **A11, pp11,18–19 — Aquatic/Habitat placements.** Step 2 uses Abundance's vacant-corner placement. Habitat chooses any available bag element and any earth corner. Aquatic restricts the first part to sea/wetland, and its second part adds the P3 quantity to a sea/wetland tile (step 3). Resolve the second part even when the first is impossible, and vice versa.
12. **A12, p18 — Disease's incomplete effect.** Remove the P3 quantity of added elements per animal, in food-chain order, with choices made by the selecting player. Never remove printed defaults; return disks to the bag. Step 3 retains every stated restriction and the order.
13. **A13, p19 — Immigrants' incomplete alternatives.** Each animal in food-chain order chooses either one added-element loss or the P3 own-species loss. An animal with only defaults cannot choose the former. Empty animals can resolve their impossible species loss without removing anything. Step 3 supplies a minimal alternative using the already defined elimination procedure.
14. **A14, p19 — Instinct pawn source.** Use a cylinder initially set aside, as for Omnivore and Intelligence (step 2); place it in an empty eyeball. The new pawn joins the animal's active supply and follows A8 for execution timing.
15. **A15, pp2,19 — exhausted cylinder supply.** An animal can use its ten physical cylinders; if all are already active, an extra-pawn effect adds none. Step 3 applies finite physical supply consistently with the species-pool restriction. This is separate from dominance cones, whose printed ten-marker count is explicitly not a hard limit (page 7).
16. **A16, pp10,19 — Nocturnal movement.** Step 2 reuses Initiative's one-place forward move. In this two-player implementation that moves the animal to the front, or has no effect if it is already first.

No contradictory official rule statements required setting one aside. No other rule sources or hidden house rules were used. Card text that is only partially given is implemented with the partial text intact and the above resolutions, rather than silently omitted.

## Hand derivation of the terminal trace

The trace selects insects (player 0) and mammals (player 1). Deck order is 0–12,14–25,13, with Ice Age at the bottom. It consumes the five display slots cyclically, one per turn. Extra tile order is P1's cycle, and every chance element draw is seed, which P2 supplies in sufficient quantity. No Wanderlust action is taken. All normal AP actions except one savannah Domination per turn are voluntarily forfeited; insects add one free species to savannah each turn. Instinct also places a pawn at the final Domination space on turn 16, which is then forfeited. All other added pawns enter the next planning phase.

Initial insects: wetland 1, savannah 2, desert 1; mammals: mountain 2, desert 1, forest 1. Both pools are 50.

| Turn | Card/event | Additional state change beyond the free insect and 7 savannah VPs |
| ---: | --- | --- |
| 1 | Aquatic | Seed at (-1,-5), one insect on wetland. Savannah ends at 3. |
| 2 | Biodiversity | Desert still shared: insects gain 1 VP. Savannah 4. |
| 3 | Biomass | Remove one insect from wetland and savannah, and one mammal from desert and mountain. Savannah 4. |
| 4 | Blight | Remove disk 11 (outer jungle/wetland water corner at (-2,-2)). Savannah 5. |
| 5 | Catastrophe | Empty central tile; adjacent losses remove insects from wetland, desert, savannah and mammals from mountain, forest. Only insects on savannah remain. Savannah 5. |
| 6–9 | Cold Snap, Disease, Ecodiversity, Evolution | Only Ecodiversity changes points: +1. Savannah rises to 9. |
| 10 | Fecundity | Add one further insect on its sole occupied tile. Savannah 11. |
| 11 | Fertile | Savannah has 12 insects: +12 VP. |
| 12 | Habitat | Seed at (-3,1), outside tundra. Savannah 13. |
| 13 | Hibernation | One eliminated insect returns to the pool. Savannah 14. |
| 14 | Ice Sheet | Empty forest becomes tundra; one existing adjacent tundra gives +1 VP. Savannah 15. |
| 15 | Immigrants | Mammals have no species; insects lose one savannah species. Savannah remains 15. Wasteland removes seed disks 4 and 9, now touching forest tundra. |
| 16 | Instinct | One new insect pawn is placed at space40 and forfeited. Savannah 16. |
| 17 | Intelligence | Insect and higher-food-chain mammal each gain one pawn. Savannah 17. |
| 18–19 | Mass Exodus, Metamorphosis | Exodus selects empty center; insects have no added elements to swap. Savannah 19. |
| 20 | Niche Biomes | +7 VP after the ordinary tile award. Savannah 20. |
| 21–23 | Nocturnal, Omnivore, Parasitism | Insects stay first; Omnivore supplies their tenth pawn; Parasitism cannot supply an eleventh. Savannah 23. |
| 24–25 | Predator, Symbiotic | No opponents remain; Symbiotic gives +2 VP for default grass. Savannah 25. |
| 26 | Ice Age | Savannah 26; extinction removes none, no one controls Survival. Final scoring adds 7 for savannah; all other tiles are empty. |

Insect VP = 26×7 + 1 + 1 + 12 + 1 + 7 + 2 + 7 = **213**. Mammal VP = **0**. Insects spent 26 free-speciation cubes, 1 Aquatic cube and 1 Fecundity cube, and recovered 1: pool 50−26−1−1+1 = **23**. They lost six species and recovered one: dead **5**, leaving **26** on savannah. Mammals have pool **50**, dead **4**, and no species on earth. Pawns finish 10 and 8, all available. Eleven initial unused tundra become ten after Ice Sheet. No large stack is consumed.

Final seed bag: 108−2 starting disks−2 card placements−24 action-display disks+2 Wasteland removals = **82**. Other bag counts are grass0, grub0, meat1, sun0, water2 (one water returned by Blight). There are 14 vertex records, with disks 4,9,11 removed. All 24 display leaves are seed. All 26 cards have been consumed. Every ordinary tile is empty except savannah; the former forest and central sea are tundra. Final dominance markers are all removed. Unused fixed-store entries retain their explicitly initialized values. This derives the complete expected-state line without accepting program output as an oracle.

## Development failures and limitations

- Early native/trace runs crashed or hung while board state used nested heap-backed collections and nested animal records were not explicitly initialized. Fixed-capacity stores, explicit nested initialization, and an in-place setup helper replaced that representation without removing components or interactions. The separate causes of the early heap-copy symptoms were not proven to be compiler defects.
- A temporary diagnostic print required importing `serialization.print`; the initial diagnostic build failed until that import was supplied. Diagnostic prints have been removed.
- Focused tests caught two transcribed outer-corner coordinates. They were corrected to the page 5 shared vertices.
- `n * (n + 1) / 2` evaluated as 2 for n=2 in this toolchain. Explicit grouping `(n * (n + 1)) / 2` gives the required 3 and fixes bonus scoring. This is a suspected precedence/compiler discrepancy, avoided by a behavior-preserving rewrite. No confirmed compiler defect is claimed.
- Two unit fixtures accidentally allowed the automatic reset to occur before checking the same-turn state. Pending later APs were added to keep those checks within the intended execution phase; their correct scoring/movement assertions were retained.
- The initial hand-derived trace ledger missed Wasteland removing two seed disks after forest glaciation. The rule-derived ledger and expected state were corrected; the actual trace was not used as the expected-state oracle.
- ASan and fuzzing initially failed at LeakSanitizer process inspection in the restricted sandbox, after completing their iterations. All emitted crash artifacts and corpora are retained under `build_cmake/`.

The base-game implementation includes every action section and named card, but the assumption-resolved card effects are only as faithful as the partial rules supplied. Passing tests cover the scenarios described above and are not a mathematical proof of every possible play sequence. No optional variant is used to avoid a mechanic.

No unresolved build or test failures remain. The numbered rule assumptions and placeholder data are the explicit limits on published-game fidelity.
