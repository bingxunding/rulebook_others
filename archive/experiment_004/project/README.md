# Brass: Birmingham — compiler verification game

Implements the standard two-player base game, both the Canal Era (1770–1830)
and Rail Era (1830–1870), from **Brass: Birmingham, Rulebook v2018.11**.
The introductory Canal-only variant on printed p.12 is excluded. No online
rules, other editions, FAQs, or remembered component values are rule sources.

## Rule source inventory

| File under source_template/input | Physical PDF pages | Printed pages | SHA-256 |
|---|---:|---|---|
| Brass-Birmingham-Rulebook.pdf | 7 | 1–12 (five two-page spreads) | bb627a11c769957fbb5f26a210e3957ae27a2bad054ba9cb3b4fadc6c2ba73e5 |

This is the only non-hidden input file and is an official rulebook. No
non-official documents or documents for another game were present. The PDF text was read in full, including its historical material and variant;
its diagrams were examined while transcribing and reviewing the implementation. Page references below are **printed** page numbers.

## Build and environment

Use the activated Linux Conda environment from `environment.yml`, with
rl-language-core 0.4.18 and LLVM/Clang 22.1.8. The shell's PATH must include
`$CONDA_PREFIX/bin` (the supplied session had Conda variables but omitted that
bin directory). The three protected build/environment files were copied from
the prepared template without modification. The template was not fetched,
updated, or edited.

```sh
export PATH="$CONDA_PREFIX/bin:$PATH"
cd project
cmake -S . -B build_cmake -G Ninja
cmake --build build_cmake --target verify_all
```

Compiler invocations use only the template's CMake/CTest infrastructure, or its
`rlc-action` trace runner with the generated Clang wrapper and explicit stdlib.
No direct `rlc` invocation is required or was used.

The sandbox used in this session prevents LeakSanitizer's process inspection.
Its unchanged checks must run outside that sandbox. No sanitizer option, test,
assertion, build configuration, or crash artifact was removed to accommodate it.

## Source structure and interface

The seven root files are CMakeLists.txt, README.md, environment.yml, game.rl,
game_main.rl, game_test.rl, and game_fuzz.rl. The only root source directories
are cmake/ (one unchanged rulebook_game.cmake) and traces/ (complete numbered
trace/expected pairs). Automatically generated build_cmake/ is build output.

`game.rl` defines `play() -> Game`, whose `setup(seed)` performs reproducible
shuffles and chooses initial player order. Seed zero selects the identity
permutation. Other permitted nonnegative seeds select Fisher–Yates permutations.
The seed is also used when shuffling the Rail deck. Randomness is explicit test
input, not a new game action during a turn. State is in `game.s`.

Turn actions are `build`, `network`, `develop`, `sell`, `take_loan`,
`scout_cards`, and `pass_turn`. `sell_more` repeats sales under the same discarded
card and `finish_sell` ends that action. `sell_for_shortfall` is available only
during mandatory income liquidation. Argument indices and component ownership
are checked before access. Every ordinary action discards one card; Scout
exchanges three ordinary cards for two Wilds. Wilds return to their supplies.

Hand arguments are zero-based positions in the current player's compacted
8-card hand. Tile IDs 0–44 belong to player 0; 45–89 belong to player 1.
Kinds are cotton=0, coal=1, iron=2, manufacturer=3, pottery=4, brewery=5.
`Supplies.coal` and `.iron` list each individual source in consumption order:
-1 means Market; 0–89 means that tile. `Beer.source` uses tile IDs, or -1 for
the selected Merchant. Unused source entries have no effect. Three entries
cover every component cost in this data set. `network` takes one or two line
indices, with second=-1 for one link; coal1/coal2 and beer identify its sources.

Preconditions simulate the whole proposed action on a copy, including all
costs, changing nearest-resource choices, immediate flips and network effects.
A failed legality query never changes the real state. Resource sources are
chosen by the player; the implementation does not silently choose another
mine, works, brewery, merchant, liquidation tile, or development.

## Rules represented

All six action categories and passing remain in play. This includes both eras'
build restrictions, lowest-level stock, dedicated-space priority, shared spaces,
one tile per player/location in the Canal Era, multiple Rail tiles, both kinds
of overbuilding, two farm breweries, coal distance ties, iron's global sourcing,
merchant-connected market coal, unlimited resources and empty-market purchases,
automatic production sales only on building, immediate resource-exhaustion
flips, all applicable merchant beer bonuses, disconnected own beer, connected
opponent beer, sequential double rails, link stock, prohibited Pottery
development, Scout's Wild restriction, loans by income **level**, flip income by
**space**, stable spending order, refill, negative-income liquidation and VP
loss, obsolete industries, persistent industries, both scoring passes and all
three winner comparisons.

The physical inventory is retained in the representation: 45 industries and
14 reusable links for each of the two active colours; 64 regular cards with
player-count eligibility and four of each Wild kind; nine Merchant tiles with
eligibility; one board with 20 named industrial locations, two farms, five
Merchant locations, 49 industry spaces and 39 transport lines. Higher-player
colours, markers, mats, aids and tiles are inactive in this two-player scope.
The rulebook lists 30 coal cubes, 18 iron cubes, 15 beer barrels and 77 money
tokens (Deluxe alternative 78 clays); these are resource/currency counters,
not artificial supply limits. P.4 explicitly makes the resource supply limitless.
Player markers and character tiles are represented by progress, VP and order.

The board's space masks, line endpoints and canal/rail flags are transcribed
from p.4; no placeholder geometry is used. The southern farm is the third
incident location of the Kidderminster–Worcester line. Merchant banners retain
their two link symbols and market access even at excluded Merchant locations.
Initially coal has 13 of 14 spaces occupied and iron 8 of 10; the missing spaces
are £1 spaces. Market purchases use cheapest occupied spaces and production
sales fill the most expensive vacancy. Empty-market prices are £8 coal/£6 iron.
The progress track has -10..0 on spaces 0..10, two spaces per level 1..10,
three per level 11..20, then four per level 21..29 and spaces 97..99 at level 30.

## Placeholder data

**Game results depend on these values and do not reproduce the published game
exactly.** All placeholder definitions are centralized in the opening component
data section of `game.rl`. Everything outside this section is procedure code.
The rule file for every entry below is Brass-Birmingham-Rulebook.pdf.

Individual copies' levels (pp.1,5,9, rule d3) cycle in the following table.
These are stable component IDs; selecting the lowest remaining level (then
lowest ID among identical copies) supplies the required stack order. The second
player repeats exactly the first player's 45 components.

| Kind | Number per player | Local IDs | Level cycle |
|---|---:|---|---|
| Cotton Mill | 11 | 0–10 | 1..4 |
| Coal Mine | 7 | 11–17 | 1..4 |
| Iron Works | 4 | 18–21 | 1..4 |
| Manufacturer | 11 | 22–32 | 1..8 |
| Pottery | 5 | 33–37 | 1..5 |
| Brewery | 7 | 38–44 | 1..4 |

The following missing fields use d3's numeric 1,2,3 cycle, skipping stated fields,
separately for each column in component-definition order (pp.5,8–11). Every
listed field is the value for that level's stack, so copies in that slot share
its printed-parameter surrogate.

| Kind / level | Open field | Placeholder value |
|---|---|---:|
| Manufacturer 8 | Money cost | 1 |
| Manufacturer 8 | Coal cost | 1 |
| Manufacturer 8 | Iron cost | 1 |
| Manufacturer 8 | Beer cost | 1 |
| Iron Works 3 | Income spaces | 1 |
| Iron Works 4 | Income spaces | 2 |
| Manufacturer 8 | Income spaces | 3 |
| Iron Works 3 | VP | 1 |
| Iron Works 4 | VP | 2 |
| Manufacturer 8 | VP | 3 |
| Iron Works 3 | Link symbols | 1 |
| Iron Works 4 | Link symbols | 2 |
| Manufacturer 8 | Link symbols | 3 |

Manufacturer VIII's cropped era icon uses d4's first defined restriction:
Rail-only (p.5; the two restriction categories are described on p.10). No
other visible era restriction or Pottery prohibition is changed. Brewery
production is the stated 1 in Canal / 2 in Rail, rather than a placeholder.

For clarity, these are the final tile parameter tables, in the order
**money / coal / iron / beer / income spaces / VP / link symbols / production**.
Only fields enumerated above are placeholders; the other values are taken from
the p.1 component reverses, p.5 player-mat illustration and p.6–11 examples. The level-3 Cotton
Mill's 9 VP is also fixed by the p.12 example of 18 VP across two eras (d2).

| Kind | Level | Parameters |
|---|---:|---|
| Cotton Mill | 1 | 12 / 0 / 0 / 1 / 5 / 5 / 1 / 0 |
| Cotton Mill | 2 | 14 / 1 / 0 / 1 / 4 / 5 / 2 / 0 |
| Cotton Mill | 3 | 16 / 1 / 1 / 1 / 3 / 9 / 2 / 0 |
| Cotton Mill | 4 | 18 / 1 / 1 / 1 / 2 / 12 / 3 / 0 |
| Coal Mine | 1 | 5 / 0 / 0 / 0 / 4 / 1 / 1 / 2 |
| Coal Mine | 2 | 7 / 0 / 1 / 0 / 7 / 2 / 1 / 3 |
| Coal Mine | 3 | 8 / 0 / 1 / 0 / 6 / 3 / 1 / 4 |
| Coal Mine | 4 | 10 / 0 / 1 / 0 / 5 / 4 / 1 / 5 |
| Iron Works | 1 | 5 / 1 / 0 / 0 / 3 / 3 / 1 / 4 |
| Iron Works | 2 | 7 / 1 / 0 / 0 / 3 / 5 / 1 / 4 |
| Iron Works | 3 | 9 / 1 / 0 / 0 / 1 / 1 / 1 / 5 |
| Iron Works | 4 | 12 / 1 / 0 / 0 / 2 / 2 / 2 / 6 |
| Manufacturer | 1 | 8 / 1 / 0 / 1 / 5 / 3 / 1 / 0 |
| Manufacturer | 2 | 10 / 0 / 1 / 1 / 1 / 5 / 1 / 0 |
| Manufacturer | 3 | 12 / 2 / 0 / 1 / 4 / 4 / 0 / 0 |
| Manufacturer | 4 | 16 / 0 / 1 / 1 / 6 / 3 / 1 / 0 |
| Manufacturer | 5 | 16 / 2 / 0 / 2 / 2 / 8 / 2 / 0 |
| Manufacturer | 6 | 20 / 1 / 1 / 1 / 6 / 7 / 0 / 0 |
| Manufacturer | 7 | 16 / 1 / 2 / 0 / 4 / 9 / 1 / 0 |
| Manufacturer | 8 | 1 / 1 / 1 / 1 / 3 / 3 / 3 / 0 |
| Pottery | 1 | 17 / 0 / 1 / 1 / 5 / 10 / 1 / 0 |
| Pottery | 2 | 0 / 1 / 0 / 1 / 1 / 1 / 1 / 0 |
| Pottery | 3 | 22 / 2 / 0 / 2 / 5 / 11 / 1 / 0 |
| Pottery | 4 | 0 / 1 / 0 / 1 / 1 / 1 / 1 / 0 |
| Pottery | 5 | 24 / 2 / 0 / 2 / 5 / 20 / 1 / 0 |
| Brewery | 1 | 5 / 0 / 1 / 0 / 4 / 4 / 2 / 0 |
| Brewery | 2 | 7 / 0 / 1 / 0 / 5 / 5 / 2 / 0 |
| Brewery | 3 | 9 / 0 / 1 / 0 / 7 / 7 / 2 / 0 |
| Brewery | 4 | 9 / 0 / 1 / 0 / 10 / 10 / 2 / 0 |

Regular-card identities (pp.1,4,9): the illustrated Stoke-on-Trent and Derby
Location cards are IDs 0,1; Stoke must require at least three players and
Derby four because of their blue/teal banners; the illustrated cotton/coal Industry card is ID 3. Other
62 categories cycle Location,Industry (d3). This yields 33 Location and
31 Industry cards. The other 31 Location identities cycle the following
20 named locations (d3, in p.4 row order), before d6 repairs:

Stoke-on-Trent, Leek, Belper, Stone, Uttoxeter, Derby, Stafford,
Burton-on-Trent, Cannock, Coalbrookdale, Wolverhampton, Walsall, Tamworth,
Nuneaton, Dudley, Birmingham, Coventry, Kidderminster, Redditch, Worcester.

The other 30 Industry cards have icon counts cycling 1,2,3 (d3). Individual
icons cycle cotton,coal,iron,manufacturer,pottery,brewery (d3) in card/then-icon
order. Thus their masks cycle cotton-only (1), coal/iron (6), and
manufacturer/pottery/brewery (56). No new effect or industry category is added. Wild cards retain the stated four copies of
each kind.

Missing regular-card minimum-player counts cycle 2,3,4 (d3), skipping Derby's fixed eligibility.
D6 checks these jointly with Location identities. The required deck sizes are
40/54/64: for P players and R stated rounds the Canal Era uses
P*(1+2*(R-1)) actions plus P initial discards; the Rail Era uses 2*P*R actions.
Blue locations 0,1,3,4 cannot occur on two-player cards, and teal 2,5 cannot
occur below four. A joint minimum-change assignment retains all but 25 of the
cycling fields, with the earlier eligibility then earlier location at the
first difference breaking ties. All 25 repaired values follow (IDs are regular
card IDs; all changes are to placeholders):

| Card | Field | d3 value | d6 value | Required constraint |
|---:|---|---|---|---|
| 0 | players | 2 | 3 | 40/54/64 deck sizes, jointly with banner eligibility |
| 3 | players | 4 | 2 | 40/54/64 deck sizes, jointly with banner eligibility |
| 4 | location | Leek | Stafford | Banner-colour eligibility |
| 5 | players | 3 | 2 | 40/54/64 deck sizes, jointly with banner eligibility |
| 9 | players | 4 | 2 | 40/54/64 deck sizes, jointly with banner eligibility |
| 10 | location | Uttoxeter | Stafford | Banner-colour eligibility |
| 11 | players | 3 | 2 | 40/54/64 deck sizes, jointly with banner eligibility |
| 14 | players | 3 | 2 | 40/54/64 deck sizes, jointly with banner eligibility |
| 15 | players | 4 | 2 | 40/54/64 deck sizes, jointly with banner eligibility |
| 17 | players | 3 | 2 | 40/54/64 deck sizes, jointly with banner eligibility |
| 18 | players | 4 | 2 | 40/54/64 deck sizes, jointly with banner eligibility |
| 20 | players | 3 | 2 | 40/54/64 deck sizes, jointly with banner eligibility |
| 21 | players | 4 | 2 | 40/54/64 deck sizes, jointly with banner eligibility |
| 23 | players | 3 | 2 | 40/54/64 deck sizes, jointly with banner eligibility |
| 24 | players | 4 | 2 | 40/54/64 deck sizes, jointly with banner eligibility |
| 26 | players | 3 | 2 | 40/54/64 deck sizes, jointly with banner eligibility |
| 27 | players | 4 | 2 | 40/54/64 deck sizes, jointly with banner eligibility |
| 29 | players | 3 | 2 | 40/54/64 deck sizes, jointly with banner eligibility |
| 30 | players | 4 | 2 | 40/54/64 deck sizes, jointly with banner eligibility |
| 33 | players | 4 | 2 | 40/54/64 deck sizes, jointly with banner eligibility |
| 36 | players | 4 | 2 | 40/54/64 deck sizes, jointly with banner eligibility |
| 39 | players | 4 | 2 | 40/54/64 deck sizes, jointly with banner eligibility |
| 45 | players | 4 | 2 | 40/54/64 deck sizes, jointly with banner eligibility |
| 46 | location | Belper | Stafford | Banner-colour eligibility |
| 52 | location | Derby | Stafford | Banner-colour eligibility |

Merchant face identities are stated in the p.1 component illustration and the
nine face-up tiles on the p.4 board: three blanks, two cotton-only, two
manufacturer-only, one pottery-only, and one all-three-industries tile. These
are not placeholders. The final masks by ID 0..8 are 25,1,1,8,8,0,0,0,16;
bit values are cotton=1, manufacturer=8, pottery=16. The illustrated first face
of each selling category shows eligibility at two players (IDs 0,1,3,8).
The other five tiles' eligibility fields (IDs 2,4,5,6,7) cycle 2,3,4,2,3 (d3).
D6 preserves the five/seven/nine occupied Merchant spaces by changing
**tile 2 from 2 to 4 players**. This retains four of the five missing fields;
it is the only one-change repair that satisfies all three player counts.
Final eligibility is 2,2,4,2,3,4,2,3,2. The two-player set is IDs 0,1,3,6,8,
shuffled onto Shrewsbury, Oxford, Oxford, Gloucester, Gloucester. Blank merchants
have no beer. The visible £5 Warrington, 4 VP Shrewsbury, 3 VP Nottingham and
+2 Oxford bonuses are stated data, not placeholders; Warrington and Nottingham
have no Merchant tiles in this scope.

No other placeholder is changed by d6 and **no constraint is broken**.
There are no layout placeholders. Resource counters, unused source-array
entries, component IDs and the shuffle seed are representation choices rather
than substitute game values.

## Rule assumptions

**Game results depend on these assumptions.** There are six resolutions,
separate from component placeholders. No contradictory rule statements needed
to be set aside; the following close procedures or edge cases left open by the
rule file.

| Number | Rule file and printed page | Gap and resolution |
|---|---|---|
| A1 | Brass-Birmingham-Rulebook.pdf, pp.8–9 | A route within one location uses zero links and counts as connected. Step 3: this is consistent with the fewest-links metric, and adds no new movement. |
| A2 | Brass-Birmingham-Rulebook.pdf, p.11 | Develop's individual removals and iron consumption are resolved together, one tile at a time. Step 2: reuse its expressly separate tile-removal procedure. |
| A3 | Brass-Birmingham-Rulebook.pdf, p.10 | If no remaining tile can legally receive Gloucester's free development, forfeit that impossible bonus and retain the legal sale. Step 3: add no alternative reward and keep the merchant and sale usable. Otherwise exactly one eligible lowest tile must be removed. |
| A4 | Brass-Birmingham-Rulebook.pdf, pp.7,9 | The southern farm's link symbols count on the single shared Kidderminster–Worcester link. Step 3: that tile is incident to all three locations, as required by the farm connection rule. |
| A5 | Brass-Birmingham-Rulebook.pdf, p.9 | Resolve a building's payment as money, coal, then iron. Step 3: use the presentation order where no separate order is specified; retain every sourcing restriction and immediate flip. |
| A6 | Brass-Birmingham-Rulebook.pdf, pp.4–5 | Bank exhaustion and denomination change are unspecified. Step 2: reuse the General Supply substitution procedure, preserving currency amounts with substitute tokens. The stated starting token inventory is retained as physical inventory rather than an artificial currency cap. |

Additional implementation choices: duplicate copies with equal parameters use
the lowest ID first; random shuffles are reproducible from explicit seeds;
money tokens and supply pieces are represented by amounts. These do not add
player powers, new effect categories, or a variant's rules.

## Hand-derived verification cases

`game1` is 38 Canal passes plus 40 Rail passes. The two initial discards account
for the other two regular cards. No money, income or VP changes, so both
players finish with £17, progress space 10, VP 0, and a draw. All hands and
deck entries are -1; all 40 eligible regular cards are in discard, all other
regular cards remain inactive; no tile has left stock and no link is placed.
After the Canal reset the initial merchant beer configuration is unchanged.
The final bookkeeping is era=2, round=10, turn=2, current=1, remaining=0,
order=[0,1], cursor=deck_size=40, income_player=2, winner=-1, seed=0.

`game2` builds Cotton I at Coalbrookdale for £12, links Shrewsbury for £3,
and sells to its Cotton merchant using its beer. The sale grants 4 VP and
advances progress 10→15 (income £3). The spending order becomes [1,0].
There are nine Canal income payments after that sale and nine Rail payments;
no final-round Rail income. Final money is 17−12−3+18*3 = **£56**, against
player 1's £17. Canal scoring gives 3 link VP (two banner symbols plus the
Cotton's one) and 5 industry VP, for **12 VP** including the bonus. Cotton I
is removed, so Rail scoring adds zero. Player 0 wins. Relative to game1, the
only final differences are order=[1,0], current=0, money=[56,17],
progress=[15,10], VP=[12,0], tile 0 removed/flipped, and winner=0.
The full single-line states were written from these derivations; they were not
captured from unverified game output.

`game_main.rl` checks game2's outcome. Unit tests cover setup, turn order,
card bounds, complete termination, progress bands, loans and floor,
Scout/Wild rules, space priority, Canal occupancy, Location/Industry/Farm
cards, Rail restrictions, sequential development and Pottery prohibition,
closest coal, global iron, market priority/prices/exhaustion/cash,
automatic production sales, both overbuilding cases, farms and double rails,
link stock, own/opponent beer, all two-player merchant bonuses, repeated
sales, both scoring passes, obsolete/persistent industries, spending ties,
mandatory shortfall actions, VP shortfall loss and winner tie-breaks.
Expected arithmetic is stated in test comments; fixtures isolate rules and
are supplemented by the two complete legal traces.

The fuzzer uses `parse_actions` and `can apply` before applying every parsed
action. An additional compact byte-driven walk selects among all six action
categories and passing, checks legality, resolves sale/shortfall stages, asserts
resource/income/VP invariants and that a nonterminal game always has a legal
action, and reaches a terminal state. This gives short fuzz inputs meaningful
transition coverage as well as action-parser coverage.

## Verification results and encountered failures

The prescribed `cmake -S . -B build_cmake -G Ninja` configuration succeeded.
The final `cmake --build build_cmake --target verify_all` passed all five checks:

| Check | Actual result |
|---|---|
| game_test | PASS; reproducible construction/sale game, £56/£17 and 12/0 VP |
| unit_test | PASS; all 22 discovered test functions ran and reported OK |
| sanitizer_test | PASS; 100 runs, AddressSanitizer and LeakSanitizer enabled |
| fuzzer_test | PASS; 10,000 runs, AddressSanitizer and LeakSanitizer enabled |
| trace_test | PASS; both complete traces matched their hand-derived full states |

Final CTest summary: 100% passed, 0 failed out of 5; 38.68 seconds.
The final semantic code, including the illustrated Iron Works production
corrections, was built and checked. Subsequent source edits only clarify the
Bank-substitution assumption in a comment; no behavior was changed.
Logs: build_cmake/temp/test/ctest.log, unit_test.log, and traces/game1.log and
game2.log. Passing checks establish the exercised cases, not exhaustive fidelity
for every strategy or every placeholder assignment.

Failures encountered during development:

- Initial compilation rejected `actions` and `type` used as variable names.
  Renamed them; no game behavior changed.
- One unit test initially supplied a disconnected first rail while expecting it
  to be legal. Added the required existing network link to that test fixture;
  retained the £18 expected double-rail cost and all assertions.
- Both sandboxed fuzz checks completed 100/10,000 runs but LeakSanitizer failed
  at shutdown with its ptrace/process-inspection diagnostic. Repeating the
  unchanged checks outside the sandbox passed. Empty-input crash artifacts from that
  environmental failure were retained in their build artifact directories.
- Broader fuzz-walk compilation rejected an unsupported Byte.as_int() call.
  Used the installed standard library's `int(Byte)` conversion instead.

No suspected compiler defect has been established. No compiler workaround that
changes game behavior was needed. No testing infrastructure was edited or
bypassed. Remaining limitations are the documented placeholder data, six rule
resolutions, and the finite verification coverage.
