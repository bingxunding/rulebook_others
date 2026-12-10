# Spirit Island — Rulebook compiler test game

This repository models the standard cooperative base game for **two players**.
It uses a Blight Card and normal draw-four/keep-one power acquisition. It
excludes power progressions, solo play, adversaries, scenarios, thematic boards,
optional scoring, easier-game bonuses and expansions. The rulebook gives no
numbered edition; its copyright is 2016–2018.

The source was the fixed local prepared template. Nothing was fetched,
installed, or updated. All 32 pages were read using the installed Ghostscript
and Poppler tools, including the illustrated panels, card text, component
images and map regions. The Kuhn Poker example supplied syntax and testing
conventions only. No other game-rule source was used.

## Input inventory

| File | Physical PDF pages | SHA-256 |
| --- | ---: | --- |
| Spirit Island CORE Rulebook.pdf | 32 | `64012c21460d3aee0f5c2c0d1048811a4dd4b4aebd03284ee4706a6a1f8e630e` |

This is the only non-hidden input file and is an official rulebook. There were
no excluded notes, audit records, unrelated games, FAQ or errata files.
Page references below are the printed page numbers, which match physical pages.

## Environment and verification

Use the existing Linux `rulebook_linux` Conda environment specified by
`environment.yml` (RLC 0.4.18 and LLVM 22.1.8). No dependency installation or
Conda modification is needed.

```
cd project
cmake -S . -B build_cmake -G Ninja
cmake --build build_cmake --target verify_all
```

`CMakeLists.txt`, `cmake/rulebook_game.cmake` and `environment.yml` are unchanged
copies from the prepared template. Compiler invocations use only its CMake /
CTest procedures and the generated compiler wrapper. In this environment the
sanitizer checks must run outside the process-inspection sandbox: LeakSanitizer
cannot inspect threads under its ptrace restrictions. Sanitizers are not disabled.

The four `game*.rl` files implement the model, deterministic executable, unit
suite and byte-action fuzzer. `traces/game1.trace.txt` and its complete one-line
expected state form the terminal replay pair. Build products, test logs, corpora
and crash artifacts are generated under `build_cmake/` and retained.

## Model and components

Setup choices representing shuffles and random board/Blight selection are
explicit environment actions. They enumerate legal chance outcomes; they are
not additional Spirit abilities. Select distinct boards and spirits, nine
Fear cards, and a 3/4/5 staged Invader deck, then take the initial Explore.
Within phases either player can act. A pending power, cascade or damage
allocation must finish before another power starts.

There are four balanced eight-land boards, eight panels, 32 Unique powers
(four per panel), 36 Minor powers, 22 Major powers, 15 Fear cards with three
Terror entries each, two Blight cards, and 15 Invader cards (4/5/6 by stage).
Two boards, 26 Presence, six optional reminder markers and eight Fear markers
are used for two players. The physical stock is 36 Dahan, 20 Cities, 32 Towns,
40 Explorers, 38 Blight, 52 Presence in four colors, 12 reminders, 20 Fear
markers and 32 Energy markers (20 ones, 12 threes). Unused colors and
player aids remain outside play; progressions/adversary/scenario components
are outside the selected scope. Invaders and Dahan are unlimited as stated;
Energy denominations are bookkeeping under assumption 3.

Piece records preserve individual damage when moving or being replaced.
The model implements growth, both Presence tracks, passive rules, elemental
thresholds, Fast/Slow timing, paid cards, gain/forget/reclaim, repeats, power
modifiers, targeting/range/sacred sites, all illustrated card effects, Blighted
Island effects, Fear/Terror, chosen Ravage order and damage allocation,
Build/Explore, cascades, temporary effects, healing, and victory/loss checks.
Destroyed Presence never returns to a track. Destroyed Towns/Cities generate
Fear; removed/replaced ones do not (a replacement subsequently killed by its
retained damage does). Powers can be foregone by finishing their phase.

Panel IDs 0–3 are Lightning, Earth, River and Shadows. IDs 4–6 stand for the
unshown Bringer of Dream and Nightmares, A Spread of Rampant Green and
Ocean's Hungry Grasp panels named in the text. ID 7 is the unnamed panel
hosting the illustrated Gather the Warriors innate. Unshown data is synthetic.
Card IDs 0–31 are Unique, 32–67 Minor, and 68–89 Major. The numeric IDs and
transparent serialization are compiler-test interfaces, not a player UI.

## Remaining compliance issues

This is an executable implementation with substantial rule coverage, but it is
**not yet a fully compliant completion of the generation request**. The fixed
placeholder procedure still needs work:

- The effect-category cycle below is implementation-defined, rather than
  derived completely from first-description order across rule text and figures.
  Generic piece masks and some per-effect parameter choices are fixed, rather
  than independently cycling every missing field as required by section 3d.
- The chosen inter-board point-contact assembly is represented and connected,
  but has not been established as the exact row-by-row construction required
  by section 3d5 while retaining the illustrated two-board arrangement.

These issues affect generated game data and interactions. Passing tests does
not resolve them. They are not compiler failures, and no claim of complete
published-game fidelity or full procedural compliance is made.

## Placeholder data

**Results depend on these values and do not reproduce the published game
exactly.** All data definitions are centralized in `Catalog.init` in `game.rl`.
Derived setup placements and board assembly consume those definitions.
Indices in this section are zero-based. Stated data always overrides cycles.
Inactive array tails and unused cached fields are serialization scaffolding,
not additional track spaces, cards, effects or placeholder game parameters.

### Power cards (pp.5–8,16–19,32)

The printed 16 Unique cards, their elements, costs, bars and effects are used.
Additional identified entries are Steam Vents (32), Accelerated Rot (68),
Sap the Strength of Multitudes (16), and Call to Migrate (17). The last two
have unidentified deck affiliations in their examples: the six unidentified
examples in occurrence order cycle **Minor, Major, Unique** (procedure d3):

| Example | Page | Assigned existing slot |
| --- | ---: | --- |
| Gather Explorer OR Dahan, no Blight | 8 | Minor 33 |
| Gather Dahan; each destroys Explorer | 8 | Major 69 |
| Sap the Strength of Multitudes | 16 | Unique 16 |
| Fear, damage, destroy Dahan | 17 | Minor 34 |
| Replace Explorer with Dahan | 17 | Major 70 |
| Call to Migrate | 19 | Unique 17 |

These are existing inventory slots, not extra cards. Minor 32 and Major 68
are the first stated cards in their respective decks. Unknown instances use
increasing slot order and skip stated values separately for each field:

| Missing field/set | Size | Procedure and cycle |
| --- | ---: | --- |
| Energy costs | 70 | d3: 1,2,3 |
| Land range parameters | 68 | d3: 1,2,3; unused for Spirit targets |
| Speeds | 66 | d3: Fast,Slow |
| Element lists | 70 | d4: one element; d3: Sun,Moon,Fire,Air,Water,Earth,Plant,Animal |
| Effect programs | 68 | d4: one effect; d3 category cycle below |
| Effect amounts | 68 | d3: 1,2,3; unused by Boolean/all-card effects |
| Source restrictions | 68 | d3: Presence, Sacred Site, Mountain with Presence |
| Land targeting bars | 50 | d3: Any, Mountain-or-Wetland, Coastal, Inland, with Dahan, with Invaders, without Invaders, with Blight, without Blight |
| Spirit targeting bars | 18 | d3: Any Spirit, Another Spirit |

The effect cycle is Damage, Destroy, Fear, Gather, Push, Defend, Remove,
Replace, Remove Blight, Add Dahan, Energy, Gain Power, Repeat, Make Fast,
Range, Skip Build, Skip Ravage, Skip All Actions, Dahan Health, Reclaim All.
This catalog order is implementation-defined and has not been reconciled with
the required order of first description in the rulebook;
amounts are generic effect-record parameters. Gather/Push use Dahan and are
"up to" effects; direct damage/destruction/removal use Invaders. The first
replacement form is Explorer → Dahan. Add uses Dahan. Energy and modifier
powers target a Spirit; other categories target lands. These type relationships
are retained together. Printed programs retain their exact multiple effects,
conditions, alternatives, and targets. Their amounts are never adjusted.

### Unshown panels and tracks (pp.6,14,16)

For panels 4–7, starting Presence cycles **1,2,3,1** (d3), and setup terrains
cycle **Jungle, Mountain, Sands, Wetland** (d3). The lowest numbered matching
land is used (d4). There are 13 Presence per color and two tracks each with
one initially uncovered space. The initially missing Energy and Card track
lengths separately cycle **1,2,3,1**. Their sum must be `15 - starting Presence`.
The joint d6 solution preserves each Energy length and changes Card lengths:

| Panel | Default lengths Energy/Card | Final lengths | Reason |
| ---: | --- | --- | --- |
| 4 | 1/1 | 1/13 | Preserve all 13 Presence |
| 5 | 2/2 | 2/11 | Preserve all 13 Presence |
| 6 | 3/3 | 3/9 | Preserve all 13 Presence |
| 7 | 1/1 | 1/13 | Preserve all 13 Presence |

Each unshown panel has one track feature (d4); kind cycles Reclaim One / bonus
element (d3). Reclaim One is on panels 4 and 6 at bottom positions 1 and 2.
Bonus elements are Sun on panel 5 at top position 1 and Moon on panel 7 at
top position **0**. This last position changes from the cycle's **2 → 0**
under d6 because its Energy track has only position 0. Each bonus provides
one element (d4). River's printed Reclaim One at bottom position 4 is retained.

For panels 4–6, single innates cycle Damage/Destroy/Fear, amount 1/2/3,
required element Sun/Moon/Fire, threshold 1/2/3, speed Fast/Slow/Fast,
and range 1/2/3 (d3). They originate at Presence and target any land (d4).
Panel 7 uses the stated Gather the Warriors thresholds/effects (p.16).

The unknown numeric track entries initially cycle 1,2,3 (d3). Under d6,
benefits cannot decrease, and a multi-space track must provide a greater
final benefit. The following are the jointly selected actual track values.
The first four panels are entirely stated data (River's nonnumeric Reclaim
One space retains the preceding Card Plays value by d2):

| Panel | Energy track | Card Plays track |
| ---: | --- | --- |
| 0 | 1, 1, 2, 2, 3, 4, 4, 5 | 2, 3, 4, 5, 6 |
| 1 | 2, 3, 4, 6, 7, 8 | 1, 1, 2, 2, 3, 4 |
| 2 | 1, 2, 2, 3, 4, 4, 5 | 1, 2, 2, 3, 3, 4, 5 |
| 3 | 0, 1, 3, 4, 5, 6 | 1, 2, 3, 3, 4, 5 |
| 4 | 1 | 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 3, 3 |
| 5 | 1, 2 | 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2 |
| 6 | 1, 2, 3 | 1, 1, 1, 1, 1, 1, 1, 2, 3 |
| 7 | 1 | 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 3, 3 |

Every numeric change from d3 is listed below as `position: default → final`.
The constraints are nondecreasing benefits and a greater final benefit:

- Panel 4, Card Plays: 1: 2 → 1, 2: 3 → 1, 4: 2 → 1, 5: 3 → 1, 7: 2 → 1, 8: 3 → 1, 12: 1 → 3.
- Panel 5, Card Plays: 1: 2 → 1, 2: 3 → 1, 4: 2 → 1, 5: 3 → 1, 7: 2 → 1, 8: 3 → 1.
- Panel 6, Card Plays: 1: 2 → 1, 2: 3 → 1, 4: 2 → 1, 5: 3 → 1.
- Panel 7, Card Plays: 1: 2 → 1, 2: 3 → 1, 4: 2 → 1, 5: 3 → 1, 7: 2 → 1, 8: 3 → 1, 12: 1 → 3.

No Energy numeric entry changes. No stated number, range or printed track
value changes. There are **no broken constraints** after the joint selections.

### Fear, Blight and Invader data (pp.5–6,9–10,12,15,18,20)

Fear card 0 is Fear of the Unseen with its three printed removal conditions.
Card 1, Terror I, uses the stated unnamed "Defend 2 in all lands" example
(p.20). The **41 other Terror entries**, in card/level order, cycle
Remove/Defend/Fear, amount 1/2/3, and each-player yes/no (d3). Removal affects
one Invader in a chosen land; Defend affects the chosen land; Fear advances
the common pool. Inapplicable removal is skipped. The 9-card deck and
three-card Terror dividers, 8-Fear threshold, carryover and resolution order
are stated values.

Healthy pools for the two Blight cards cycle **1,2 per player**, hence **2,4**
(d3, p.6). Downward Spiral's Blighted pool is the stated **5/player = 10**.
The other card has **1/player = 2** (d4, p.5); its missing procedure is resolved
under assumption 2. Initial board Blight comes from the box, not these pools.

Stage I uses the four terrains in rule order. Stage II uses those four and
then Jungle again (d3 for its unspecified fifth entry). Stage III uses the
six unordered pairs of distinct terrains in their listed order:
Jungle+Mountain, Jungle+Sands, Jungle+Wetland, Mountain+Sands,
Mountain+Wetland, Sands+Wetland (d3/d6 distinctness). The 3/4/5 deck quantities
and affecting both Stage III terrains are stated. Adversary flags have no
base-game effect. No field is filled from another edition or from memory.

### Layout (pp.6–7,13)

The four internal balanced-board regions, terrain types, setup icons, touching
relationships, numbered lands, six Dahan per board and first three Coastal
lands are transcribed from the component illustrations. Board IDs follow the p.7 setup illustration: top right, bottom right,
top left, bottom left.
For the remaining placement of the selected pair, d5 places boards in player
order as a two-position row, touching at one boundary point between the first
board's land 8 and the second's land 1. Touching at a point is adjacent under
p.13. This is the placeholder inter-board assembly; internal connections are
preserved, both boards are connected, and Ocean is never a land or destination.
No constraint required extra connections or a broken constraint.

## Rule assumptions

**Game results depend on these ten assumptions.** Corresponding
`ASSUMPTION:` comments identify each resolution in `game.rl`.

1. **Unshown panels (pp.6,14,16; step 3):** each has one innate and no additional
   unprinted special-rule exceptions. The anonymous Gather the Warriors
   example supplies panel 7's innate. Other missing parameters follow the
   placeholder procedure above; all stated rules on the four shown panels apply.
2. **Other Blight card (pp.5–6,15; step 2):** reuse Downward Spiral's shown
   destroy-one-Presence-per-Spirit procedure and empty-pool loss with the other
   card's placeholder pool. Flipping never heals the Island back to Healthy.
3. **Energy token exhaustion (pp.4,13,15–16; step 2):** denominations are
   bookkeeping; use a numeric counter, extending the expressly unlimited
   Invader/Dahan counting procedure. Never discard earned Energy for lack of tokens.
4. **Outcome timing (pp.8–9,12,16–19; step 3):** victory is immediate,
   including during a power. Defer only a loss within the current power or
   one-land Ravage so a sacrifice victory remains possible; a triggered loss
   stays pending even if later steps heal its cause. The specific sacrifice
   exception takes priority over general immediate loss. A Fear card selects
   its level when it starts, and newly earned cards join the current queue.
   Separate powers cannot interrupt one another.
5. **Equal Dahan casualties (p.9; step 3):** damage the most wounded first, then
   use piece order to select among otherwise interchangeable Dahan, preserving
   the mandated maximum number of casualties. Surviving damage clears at Time Passes.
6. **Unshown modifier details (pp.17,19,32; step 3):** target one Spirit;
   Range modifies its Powers for the turn, Make Fast supplies that many conversion
   choices, and Repeat supplies that many uses at the original power's speed.
   Repeated powers grant no elements and ignore Repeat-granting effects.
7. **Setup extrapolation and contradiction (pp.6–7,14; step 2/specificity):**
   apply the shown numbered-terrain procedure to unshown backs. Earth places
   two Presence in its highest Mountain and one in its highest Jungle; Shadows
   two in highest Jungle and one in highest Sands; River one in highest Wetland.
   These reproduce their illustrated starting-board placements. **Follow**
   Lightning's specific p.14 back-panel instruction: two in highest Wetland;
   **set aside** the generic p.7 setup illustration showing Lightning in Sands.
8. **Unshown Growth groups (pp.6,14; step 2):** reuse the four illustrated common
   choices separately: reclaim all, add Presence at range 2, gain one Power,
   or gain 2 Energy. The four fully illustrated panels retain their stated
   three grouped choices, mandatory sub-effects, and selectable sub-effect order.
9. **Repeat ordering (p.19; step 3):** an in-play card may be repeated before
   or after its normal use. The two uses have separate limits and no extra
   card-play or element gain. Repeat permissions expire with the turn.
10. **Depleted Power deck (p.18; step 3):** reshuffle discard only when needed;
    if fewer than four cards remain, offer all remaining; if none, gain nothing
    and continue. A Major still requires forgetting a card when one is gained.

There are no other intentionally introduced rule exceptions. Layout and
individual component parameters are disclosed separately as placeholder data.

## Hand-derived verification

The unit suite checks initial state, legality and action order, card bounds,
card play/payment/elements, Fast/Slow restrictions, gaining/forgetting a Major,
Fear/Terror, all victory levels, loss conditions, efficient Dahan casualties,
Defend versus skipped Ravage, Blight destruction/cascading, single-turn healing,
repeat/innate thresholds, permanent elements, sacred sites, targeting, component
counts, and the stated illustrated card effects. Expected values are derived
from the rulebook, the tables above and the numbered assumptions, never from
unverified program output.

The complete trace deliberately declines powers. Initial Jungle Explore adds
Explorers to global lands **1,5,8,11**. First Build adds one Town in each;
Mountain Explore adds Explorers to **4,7,10,14**. Each Spirit gains 3 Energy
in each of two turns, retaining **6**. On the first Jungle Ravage, land 1 has
one City, Town and Explorer: **3+2+1 = 6 damage**. Its sole Dahan dies, one
Blight is added (pool **2→1**), and spirit 0's sole Presence is destroyed.
No Dahan survive there to retaliate, so Fear stays **0**. The game ends in
**defeat in round 2**, before the other Jungles or later Invader actions.
Panel 7 retains its permanent Moon. The expected file includes the complete
piece ledger, all state fields, and all immutable catalog values expanded from
the documented data; it was not copied from a replay.

The fuzzer parses bytes using `parse_actions`, checks `can apply` before every
application, and checks phase, piece-location, damage, Energy and Fear invariants.
Legal prefixes exercise setup, planning, Fast damage powers and a pending Slow
Gather/Push resolution without requiring a random input to encode the whole setup.

## Verification results and failures

The exact required commands were run from `project/`. Configuration succeeded
and `cmake --build build_cmake --target verify_all` returned **0**:

| Check | Actual final result |
| --- | --- |
| game_test | PASS; deterministic round-2 loss |
| unit_test | PASS; 30 discovered cases, 30 OK |
| sanitizer_test | PASS; 100 runs, sanitizers enabled |
| fuzzer_test | PASS; 10,000 runs, sanitizers enabled |
| trace_test | PASS; game1 complete terminal replay and full state match |

CTest reported **5/5 passed**, total 25.94 seconds. The unit and trace logs
were inspected to confirm cases ran. Configuration copies were compared byte
for byte and the source input SHA-256 rechecked unchanged. Source structure is
exactly seven root files plus `cmake/` and `traces/`, excluding generated build
products. Tests establish only the exercised cases. **The procedural compliance
issues listed above remain unresolved, so this is not a completed task.**

During development, compilation rejected an incorrect array declaration, a
reserved local name, and a local name shadowing a method. These were source
errors and were corrected. Runtime game/unit/sanitizer/fuzzer failures came from
missing explicit initialization of nested containers in custom constructors;
initializing every nested array element and vector fixed them. The sandbox
then caused LeakSanitizer's process-inspection failure after 100/10,000 runs;
the same enabled checks passed outside it. One trace expectation transcribed
the p.8 no-Blight target as Any; the expectation was corrected against that
printed target bar. Static-catalog comparisons also caught two incorrectly
transcribed inactive storage values; these were corrected from initialization
definitions, without changing the hand-derived terminal game outcome. Later data changes replaced provisional values with fully
readable embedded component images and re-derived the expected ledger.
No correct assertion was removed or weakened. No compiler/tool defect has
been established; no behavior-changing workaround or infrastructure edit was used.


Final logs: `build_cmake/temp/test/ctest.log`,
`build_cmake/temp/test/unit_test.log`,
`build_cmake/temp/test/traces/game1.log`. Sanitizer/fuzzer artifacts from failed
development runs remain in their build subdirectories. No additional error
record files were created. No protected configuration was modified.

Unresolved: exact section-3d effect ordering/per-field placeholder cycling,
and section-3d5 inter-board assembly validation. These must be resolved and the
expected catalog re-derived before the requested repository can be called
complete. There are no unresolved compilation failures or established compiler
defects. The ten numbered rule assumptions are the other rule resolutions used.
