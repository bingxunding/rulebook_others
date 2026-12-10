# Brass: Birmingham, Rulebook v2018.11. Printed page references are used below.
# Industry IDs: cotton=0, coal=1, iron=2, manufacturer=3, pottery=4, brewery=5.
# All open component data live exclusively in this section.
cls TileData:
    Int kind
    Int level
    Int cost
    Int coal
    Int iron
    Int beer
    Int income
    Int vp
    Int links
    Int production
    Bool canal_only
    Bool rail_only
    Bool no_develop

fun tile_data(Int id) -> TileData:
    let d : TileData
    let local = id % 45
    if local >= 0 and local < 11:
        d.kind = 0
        d.level = (local - 0) % 4 + 1
    if local >= 11 and local < 18:
        d.kind = 1
        d.level = (local - 11) % 4 + 1
    if local >= 18 and local < 22:
        d.kind = 2
        d.level = (local - 18) % 4 + 1
    if local >= 22 and local < 33:
        d.kind = 3
        d.level = (local - 22) % 8 + 1
    if local >= 33 and local < 38:
        d.kind = 4
        d.level = (local - 33) % 5 + 1
    if local >= 38 and local < 45:
        d.kind = 5
        d.level = (local - 38) % 4 + 1
    # PLACEHOLDER: Brass-Birmingham-Rulebook.pdf pp.1,5,9: within-kind quantities
    # are fixed; levels of individual copies are open. Rule d3 cycles 1..the
    # illustrated highest level; lowest-level selection below preserves stacks.
    # PLACEHOLDER: Brass-Birmingham-Rulebook.pdf pp.5,8-11: obscured reverse faces / cropped level VIII
    # fields use d3, separately per missing field, 1,2,3. Exact table in README.
    if d.kind == 0 and d.level == 1:
        d.cost = 12
        d.coal = 0
        d.iron = 0
        d.beer = 1
        d.income = 5
        d.vp = 5
        d.links = 1
        d.production = 0
    if d.kind == 0 and d.level == 2:
        d.cost = 14
        d.coal = 1
        d.iron = 0
        d.beer = 1
        d.income = 4
        d.vp = 5
        d.links = 2
        d.production = 0
    if d.kind == 0 and d.level == 3:
        d.cost = 16
        d.coal = 1
        d.iron = 1
        d.beer = 1
        d.income = 3
        d.vp = 9
        d.links = 2
        d.production = 0
    if d.kind == 0 and d.level == 4:
        d.cost = 18
        d.coal = 1
        d.iron = 1
        d.beer = 1
        d.income = 2
        d.vp = 12
        d.links = 3
        d.production = 0
    if d.kind == 1 and d.level == 1:
        d.cost = 5
        d.coal = 0
        d.iron = 0
        d.beer = 0
        d.income = 4
        d.vp = 1
        d.links = 1
        d.production = 2
    if d.kind == 1 and d.level == 2:
        d.cost = 7
        d.coal = 0
        d.iron = 1
        d.beer = 0
        d.income = 7
        d.vp = 2
        d.links = 1
        d.production = 3
    if d.kind == 1 and d.level == 3:
        d.cost = 8
        d.coal = 0
        d.iron = 1
        d.beer = 0
        d.income = 6
        d.vp = 3
        d.links = 1
        d.production = 4
    if d.kind == 1 and d.level == 4:
        d.cost = 10
        d.coal = 0
        d.iron = 1
        d.beer = 0
        d.income = 5
        d.vp = 4
        d.links = 1
        d.production = 5
    if d.kind == 2 and d.level == 1:
        d.cost = 5
        d.coal = 1
        d.iron = 0
        d.beer = 0
        d.income = 3
        d.vp = 3
        d.links = 1
        d.production = 4
    if d.kind == 2 and d.level == 2:
        d.cost = 7
        d.coal = 1
        d.iron = 0
        d.beer = 0
        d.income = 3
        d.vp = 5
        d.links = 1
        d.production = 4
    if d.kind == 2 and d.level == 3:
        d.cost = 9
        d.coal = 1
        d.iron = 0
        d.beer = 0
        d.income = 1
        d.vp = 1
        d.links = 1
        d.production = 5
    if d.kind == 2 and d.level == 4:
        d.cost = 12
        d.coal = 1
        d.iron = 0
        d.beer = 0
        d.income = 2
        d.vp = 2
        d.links = 2
        d.production = 6
    if d.kind == 3 and d.level == 1:
        d.cost = 8
        d.coal = 1
        d.iron = 0
        d.beer = 1
        d.income = 5
        d.vp = 3
        d.links = 1
        d.production = 0
    if d.kind == 3 and d.level == 2:
        d.cost = 10
        d.coal = 0
        d.iron = 1
        d.beer = 1
        d.income = 1
        d.vp = 5
        d.links = 1
        d.production = 0
    if d.kind == 3 and d.level == 3:
        d.cost = 12
        d.coal = 2
        d.iron = 0
        d.beer = 1
        d.income = 4
        d.vp = 4
        d.links = 0
        d.production = 0
    if d.kind == 3 and d.level == 4:
        d.cost = 16
        d.coal = 0
        d.iron = 1
        d.beer = 1
        d.income = 6
        d.vp = 3
        d.links = 1
        d.production = 0
    if d.kind == 3 and d.level == 5:
        d.cost = 16
        d.coal = 2
        d.iron = 0
        d.beer = 2
        d.income = 2
        d.vp = 8
        d.links = 2
        d.production = 0
    if d.kind == 3 and d.level == 6:
        d.cost = 20
        d.coal = 1
        d.iron = 1
        d.beer = 1
        d.income = 6
        d.vp = 7
        d.links = 0
        d.production = 0
    if d.kind == 3 and d.level == 7:
        d.cost = 16
        d.coal = 1
        d.iron = 2
        d.beer = 0
        d.income = 4
        d.vp = 9
        d.links = 1
        d.production = 0
    if d.kind == 3 and d.level == 8:
        d.cost = 1
        d.coal = 1
        d.iron = 1
        d.beer = 1
        d.income = 3
        d.vp = 3
        d.links = 3
        d.production = 0
    if d.kind == 4 and d.level == 1:
        d.cost = 17
        d.coal = 0
        d.iron = 1
        d.beer = 1
        d.income = 5
        d.vp = 10
        d.links = 1
        d.production = 0
    if d.kind == 4 and d.level == 2:
        d.cost = 0
        d.coal = 1
        d.iron = 0
        d.beer = 1
        d.income = 1
        d.vp = 1
        d.links = 1
        d.production = 0
    if d.kind == 4 and d.level == 3:
        d.cost = 22
        d.coal = 2
        d.iron = 0
        d.beer = 2
        d.income = 5
        d.vp = 11
        d.links = 1
        d.production = 0
    if d.kind == 4 and d.level == 4:
        d.cost = 0
        d.coal = 1
        d.iron = 0
        d.beer = 1
        d.income = 1
        d.vp = 1
        d.links = 1
        d.production = 0
    if d.kind == 4 and d.level == 5:
        d.cost = 24
        d.coal = 2
        d.iron = 0
        d.beer = 2
        d.income = 5
        d.vp = 20
        d.links = 1
        d.production = 0
    if d.kind == 5 and d.level == 1:
        d.cost = 5
        d.coal = 0
        d.iron = 1
        d.beer = 0
        d.income = 4
        d.vp = 4
        d.links = 2
        d.production = 0
    if d.kind == 5 and d.level == 2:
        d.cost = 7
        d.coal = 0
        d.iron = 1
        d.beer = 0
        d.income = 5
        d.vp = 5
        d.links = 2
        d.production = 0
    if d.kind == 5 and d.level == 3:
        d.cost = 9
        d.coal = 0
        d.iron = 1
        d.beer = 0
        d.income = 7
        d.vp = 7
        d.links = 2
        d.production = 0
    if d.kind == 5 and d.level == 4:
        d.cost = 9
        d.coal = 0
        d.iron = 1
        d.beer = 0
        d.income = 10
        d.vp = 10
        d.links = 2
        d.production = 0
    d.canal_only = d.level == 1 and d.kind != 4
    # PLACEHOLDER: Brass-Birmingham-Rulebook.pdf p.5 cropped manufacturer VIII era icon: d4 first option
    # (restricted to the Rail Era); no visible era icon elsewhere is replaced.
    d.rail_only = d.kind == 3 and d.level == 8
    d.no_develop = d.kind == 4 and (d.level == 1 or d.level == 3)
    return d

fun card_players(Int id) -> Int:
    # PLACEHOLDER: Brass-Birmingham-Rulebook.pdf pp.1,4,6: d3 eligibility
    # cycles 2,3,4, skipping fixed teal eligibility. d6 jointly repairs eligibility
    # and location identities for the exact era sizes and banner exclusions.
    if id == 0:
        return 3
    if id == 1:
        return 4
    if id == 2:
        return 3
    if id == 3:
        return 2
    if id == 4:
        return 2
    if id == 5:
        return 2
    if id == 6:
        return 4
    if id == 7:
        return 2
    if id == 8:
        return 3
    if id == 9:
        return 2
    if id == 10:
        return 2
    if id == 11:
        return 2
    if id == 12:
        return 4
    if id == 13:
        return 2
    if id == 14:
        return 2
    if id == 15:
        return 2
    if id == 16:
        return 2
    if id == 17:
        return 2
    if id == 18:
        return 2
    if id == 19:
        return 2
    if id == 20:
        return 2
    if id == 21:
        return 2
    if id == 22:
        return 2
    if id == 23:
        return 2
    if id == 24:
        return 2
    if id == 25:
        return 2
    if id == 26:
        return 2
    if id == 27:
        return 2
    if id == 28:
        return 2
    if id == 29:
        return 2
    if id == 30:
        return 2
    if id == 31:
        return 2
    if id == 32:
        return 3
    if id == 33:
        return 2
    if id == 34:
        return 2
    if id == 35:
        return 3
    if id == 36:
        return 2
    if id == 37:
        return 2
    if id == 38:
        return 3
    if id == 39:
        return 2
    if id == 40:
        return 2
    if id == 41:
        return 3
    if id == 42:
        return 4
    if id == 43:
        return 2
    if id == 44:
        return 3
    if id == 45:
        return 2
    if id == 46:
        return 2
    if id == 47:
        return 3
    if id == 48:
        return 4
    if id == 49:
        return 2
    if id == 50:
        return 3
    if id == 51:
        return 4
    if id == 52:
        return 2
    if id == 53:
        return 3
    if id == 54:
        return 4
    if id == 55:
        return 2
    if id == 56:
        return 3
    if id == 57:
        return 4
    if id == 58:
        return 2
    if id == 59:
        return 3
    if id == 60:
        return 4
    if id == 61:
        return 2
    if id == 62:
        return 3
    if id == 63:
        return 4
    return 2

fun card_kind(Int id) -> Int:
    # PLACEHOLDER: Brass-Birmingham-Rulebook.pdf pp.1,4,9: remaining 62 regular identities, d3 alternating
    # Location/Industry. Cards 0 (Stoke) and 1 (Derby) are pictured on p.4.
    if id >= 68:
        return 3
    if id >= 64:
        return 2
    if id < 2:
        return 0
    return (id - 2) % 2

fun card_location(Int id) -> Int:
    # PLACEHOLDER: Brass-Birmingham-Rulebook.pdf pp.4,9: the other 31 Location identities, d3 cycle the
    # twenty named locations in illustrated row order, skipping Farms.
    # d6 changes are all enumerated in README; pictured cards use stated data.
    if id == 0:
        return 0
    if id == 1:
        return 5
    if id == 2:
        return 0
    if id == 4:
        return 6
    if id == 6:
        return 2
    if id == 8:
        return 3
    if id == 10:
        return 6
    if id == 12:
        return 5
    if id == 14:
        return 6
    if id == 16:
        return 7
    if id == 18:
        return 9
    if id == 20:
        return 10
    if id == 22:
        return 11
    if id == 24:
        return 12
    if id == 26:
        return 13
    if id == 28:
        return 14
    if id == 30:
        return 15
    if id == 32:
        return 16
    if id == 34:
        return 17
    if id == 36:
        return 18
    if id == 38:
        return 19
    if id == 40:
        return 21
    if id == 42:
        return 0
    if id == 44:
        return 1
    if id == 46:
        return 6
    if id == 48:
        return 3
    if id == 50:
        return 4
    if id == 52:
        return 6
    if id == 54:
        return 6
    if id == 56:
        return 7
    if id == 58:
        return 9
    if id == 60:
        return 10
    if id == 62:
        return 11
    return -1

fun card_mask(Int id) -> Int:
    # The p.9 pictured Industry card features cotton and coal.
    if id == 3:
        return 3
    # PLACEHOLDER: Brass-Birmingham-Rulebook.pdf pp.1,9: the other 30
    # Industry cards' icon counts use d3's 1,2,3 cycle. Their individual icons
    # cycle the six defined industries (d3), in card/then-icon order.
    let which = ((id - 5) / 2) % 3
    if which == 0:
        return 1
    if which == 1:
        return 6
    return 56

# Merchant face identities are stated by the nine placements on p.4 and
# the component illustration on p.1. The first face of each selling category
# shows eligibility at two players (pp.1,4). Blank faces have no beer.
fun merchant_mask(Int id) -> Int:
    if id == 0:
        return 25
    if id == 1:
        return 1
    if id == 2:
        return 1
    if id == 3:
        return 8
    if id == 4:
        return 8
    if id == 5:
        return 0
    if id == 6:
        return 0
    if id == 7:
        return 0
    if id == 8:
        return 16
    return 0

fun merchant_players(Int id) -> Int:
    # PLACEHOLDER: Brass-Birmingham-Rulebook.pdf pp.1,4: d3 missing
    # eligibility fields (IDs 2,4,5,6,7) cycle 2,3,4,2,3. d6 changes ID 2
    # from 2 to 4, preserving the five/seven/nine occupied merchant spaces.
    if id == 0:
        return 2
    if id == 1:
        return 2
    if id == 2:
        return 4
    if id == 3:
        return 2
    if id == 4:
        return 3
    if id == 5:
        return 4
    if id == 6:
        return 2
    if id == 7:
        return 3
    if id == 8:
        return 2
    return 4

fun power(Int k) -> Int:
    let result = 1
    let i = 0
    while i < k:
        result = result * 2
        i = i + 1
    return result

fun has_icon(Int mask, Int k) -> Bool:
    return (mask / power(k)) % 2 == 1

# Board transcription, p.4. No layout placeholders are used.
fun slot_location(Int slot) -> Int:
    if slot == 0:
        return 0
    if slot == 1:
        return 0
    if slot == 2:
        return 0
    if slot == 3:
        return 1
    if slot == 4:
        return 1
    if slot == 5:
        return 2
    if slot == 6:
        return 2
    if slot == 7:
        return 2
    if slot == 8:
        return 3
    if slot == 9:
        return 3
    if slot == 10:
        return 4
    if slot == 11:
        return 4
    if slot == 12:
        return 5
    if slot == 13:
        return 5
    if slot == 14:
        return 5
    if slot == 15:
        return 6
    if slot == 16:
        return 6
    if slot == 17:
        return 7
    if slot == 18:
        return 7
    if slot == 19:
        return 8
    if slot == 20:
        return 9
    if slot == 21:
        return 9
    if slot == 22:
        return 10
    if slot == 23:
        return 10
    if slot == 24:
        return 10
    if slot == 25:
        return 11
    if slot == 26:
        return 11
    if slot == 27:
        return 12
    if slot == 28:
        return 12
    if slot == 29:
        return 13
    if slot == 30:
        return 13
    if slot == 31:
        return 14
    if slot == 32:
        return 14
    if slot == 33:
        return 15
    if slot == 34:
        return 15
    if slot == 35:
        return 16
    if slot == 36:
        return 16
    if slot == 37:
        return 16
    if slot == 38:
        return 16
    if slot == 39:
        return 17
    if slot == 40:
        return 17
    if slot == 41:
        return 17
    if slot == 42:
        return 18
    if slot == 43:
        return 18
    if slot == 44:
        return 19
    if slot == 45:
        return 19
    if slot == 46:
        return 20
    if slot == 47:
        return 21
    if slot == 48:
        return 21
    return -1

fun slot_mask(Int slot) -> Int:
    if slot == 0:
        return 9
    if slot == 1:
        return 20
    if slot == 2:
        return 8
    if slot == 3:
        return 9
    if slot == 4:
        return 3
    if slot == 5:
        return 9
    if slot == 6:
        return 3
    if slot == 7:
        return 16
    if slot == 8:
        return 33
    if slot == 9:
        return 10
    if slot == 10:
        return 40
    if slot == 11:
        return 33
    if slot == 12:
        return 33
    if slot == 13:
        return 9
    if slot == 14:
        return 4
    if slot == 15:
        return 40
    if slot == 16:
        return 16
    if slot == 17:
        return 10
    if slot == 18:
        return 32
    if slot == 19:
        return 32
    if slot == 20:
        return 10
    if slot == 21:
        return 2
    if slot == 22:
        return 36
    if slot == 23:
        return 4
    if slot == 24:
        return 1
    if slot == 25:
        return 8
    if slot == 26:
        return 10
    if slot == 27:
        return 12
    if slot == 28:
        return 40
    if slot == 29:
        return 3
    if slot == 30:
        return 3
    if slot == 31:
        return 40
    if slot == 32:
        return 1
    if slot == 33:
        return 2
    if slot == 34:
        return 4
    if slot == 35:
        return 9
    if slot == 36:
        return 8
    if slot == 37:
        return 4
    if slot == 38:
        return 8
    if slot == 39:
        return 16
    if slot == 40:
        return 10
    if slot == 41:
        return 12
    if slot == 42:
        return 3
    if slot == 43:
        return 1
    if slot == 44:
        return 10
    if slot == 45:
        return 4
    if slot == 46:
        return 32
    if slot == 47:
        return 1
    if slot == 48:
        return 1
    return 0

cls Line:
    Int a
    Int b
    Int c
    Bool canal
    Bool rail

fun line_data(Int edge) -> Line:
    let e : Line
    e.a = -1
    e.b = -1
    e.c = -1
    if edge == 0:
        e.a = 22
        e.b = 0
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 1:
        e.a = 0
        e.b = 1
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 2:
        e.a = 1
        e.b = 2
        e.c = -1
        e.canal = false
        e.rail = true
    if edge == 3:
        e.a = 0
        e.b = 3
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 4:
        e.a = 2
        e.b = 5
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 5:
        e.a = 3
        e.b = 4
        e.c = -1
        e.canal = false
        e.rail = true
    if edge == 6:
        e.a = 4
        e.b = 5
        e.c = -1
        e.canal = false
        e.rail = true
    if edge == 7:
        e.a = 5
        e.b = 23
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 8:
        e.a = 3
        e.b = 6
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 9:
        e.a = 3
        e.b = 7
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 10:
        e.a = 5
        e.b = 7
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 11:
        e.a = 6
        e.b = 9
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 12:
        e.a = 9
        e.b = 7
        e.c = -1
        e.canal = false
        e.rail = true
    if edge == 13:
        e.a = 9
        e.b = 8
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 14:
        e.a = 9
        e.b = 11
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 15:
        e.a = 9
        e.b = 12
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 16:
        e.a = 7
        e.b = 13
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 17:
        e.a = 7
        e.b = 12
        e.c = -1
        e.canal = true
        e.rail = false
    if edge == 18:
        e.a = 24
        e.b = 10
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 19:
        e.a = 10
        e.b = 11
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 20:
        e.a = 10
        e.b = 18
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 21:
        e.a = 11
        e.b = 12
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 22:
        e.a = 11
        e.b = 15
        e.c = -1
        e.canal = false
        e.rail = true
    if edge == 23:
        e.a = 12
        e.b = 13
        e.c = -1
        e.canal = false
        e.rail = true
    if edge == 24:
        e.a = 12
        e.b = 16
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 25:
        e.a = 13
        e.b = 14
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 26:
        e.a = 13
        e.b = 16
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 27:
        e.a = 14
        e.b = 16
        e.c = -1
        e.canal = false
        e.rail = true
    if edge == 28:
        e.a = 14
        e.b = 17
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 29:
        e.a = 15
        e.b = 16
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 30:
        e.a = 15
        e.b = 18
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 31:
        e.a = 16
        e.b = 17
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 32:
        e.a = 16
        e.b = 21
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 33:
        e.a = 16
        e.b = 19
        e.c = -1
        e.canal = false
        e.rail = true
    if edge == 34:
        e.a = 16
        e.b = 25
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 35:
        e.a = 18
        e.b = 21
        e.c = 20
        e.canal = true
        e.rail = true
    if edge == 36:
        e.a = 21
        e.b = 26
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 37:
        e.a = 19
        e.b = 26
        e.c = -1
        e.canal = true
        e.rail = true
    if edge == 38:
        e.a = 19
        e.b = 25
        e.c = -1
        e.canal = true
        e.rail = true
    return e

fun merchant_location(Int m) -> Int:
    if m == 0:
        return 24
    if m < 3:
        return 25
    return 26

# End of component data. Remaining code implements procedures only.
cls Tile:
    Int position
    Int resources
    Bool flipped
    fun init():
        self.position = -1
        self.resources = 0
        self.flipped = false

cls Supplies:
    Int[3] coal
    Int[3] iron
    fun init():
        let i = 0
        while i < 3:
            self.coal[i] = -1
            self.iron[i] = -1
            i = i + 1

cls Beer:
    Int[3] source
    fun init():
        let i = 0
        while i < 3:
            self.source[i] = -1
            i = i + 1

cls State:
    Int era
    Int round
    Int[2] order
    Int turn
    Int current
    Int remaining
    # ASSUMPTION: A6. Brass-Birmingham-Rulebook.pdf pp.4-5, step 2:
    # money denomination change and Bank exhaustion reuse the General Supply
    # substitution procedure. Preserve currency amounts with substitute tokens.
    Int[2] money
    Int[2] progress
    Int[2] vp
    Int[2] spent
    Tile[90] tiles
    Int[39] links
    Int[16] hand
    Int[64] deck
    Int cursor
    Int deck_size
    Bool[64] discard
    Int[5] merchants
    Int[5] merchant_beer
    Int coal_market
    Int iron_market
    Bool selling
    Int income_player
    Int winner

fun hand_count(State s, Int p) -> Int:
    let n = 0
    let i = p * 8
    while i < p * 8 + 8:
        if s.hand[i] >= 0:
            n = n + 1
        i = i + 1
    return n

fun refill(State s, Int p):
    let i = p * 8
    while i < p * 8 + 8 and s.cursor < s.deck_size:
        if s.hand[i] < 0:
            s.hand[i] = s.deck[s.cursor]
            s.deck[s.cursor] = -1
            s.cursor = s.cursor + 1
        i = i + 1

fun income_level(Int space) -> Int:
    if space <= 10:
        return space - 10
    if space <= 30:
        return (space - 11) / 2 + 1
    if space <= 60:
        return (space - 31) / 3 + 11
    return (space - 61) / 4 + 21

fun gain_income(State s, Int p, Int amount):
    s.progress[p] = s.progress[p] + amount
    if s.progress[p] > 99:
        s.progress[p] = 99

fun loan(State s):
    let target = income_level(s.progress[s.current]) - 3
    let top = 0
    while top < 99 and income_level(top + 1) <= target:
        top = top + 1
    s.progress[s.current] = top
    s.money[s.current] = s.money[s.current] + 30

fun valid_card(State s, Int slot) -> Bool:
    if slot < 0 or slot >= 8:
        return false
    return s.hand[s.current * 8 + slot] >= 0

fun discard_card(State s, Int slot):
    let index = s.current * 8 + slot
    let id = s.hand[index]
    if id < 64:
        s.discard[id] = true
    s.hand[index] = -1
    let i = index
    while i < s.current * 8 + 7:
        s.hand[i] = s.hand[i + 1]
        i = i + 1
    s.hand[s.current * 8 + 7] = -1

fun spend(State s, Int amount) -> Bool:
    if s.money[s.current] < amount:
        return false
    s.money[s.current] = s.money[s.current] - amount
    s.spent[s.current] = s.spent[s.current] + amount
    return true

fun flip_tile(State s, Int id):
    if !s.tiles[id].flipped:
        s.tiles[id].flipped = true
        let d = tile_data(id)
        gain_income(s, id / 45, d.income)

fun lowest(State s, Int player, Int kind) -> Int:
    let found = -1
    let level = 100
    let i = player * 45
    while i < player * 45 + 45:
        let d = tile_data(i)
        if s.tiles[i].position == -1 and d.kind == kind and d.level < level:
            found = i
            level = d.level
        i = i + 1
    return found

fun occupant(State s, Int slot) -> Int:
    let i = 0
    while i < 90:
        if s.tiles[i].position == slot:
            return i
        i = i + 1
    return -1

fun incident(Line e, Int loc) -> Bool:
    return e.a == loc or e.b == loc or (e.c >= 0 and e.c == loc)

fun owns_network(State s, Int player, Int loc) -> Bool:
    let i = player * 45
    while i < player * 45 + 45:
        if s.tiles[i].position >= 0 and slot_location(s.tiles[i].position) == loc:
            return true
        i = i + 1
    i = 0
    while i < 39:
        let e = line_data(i)
        if s.links[i] == player and incident(e, loc):
            return true
        i = i + 1
    return false

fun no_network(State s) -> Bool:
    let i = 0
    while i < 27:
        if owns_network(s, s.current, i):
            return false
        i = i + 1
    return true

fun distance(State s, Int a, Int b) -> Int:
    # BFS with one unit per Link tile; the southern farm shares its single link.
    let dist : Int[27]
    let i = 0
    while i < 27:
        dist[i] = 100
        i = i + 1
    dist[a] = 0
    let depth = 0
    while depth < 27:
        if dist[b] <= depth:
            return dist[b]
        i = 0
        while i < 39:
            if s.links[i] >= 0:
                let e = line_data(i)
                let near = 100
                if dist[e.a] < near:
                    near = dist[e.a]
                if dist[e.b] < near:
                    near = dist[e.b]
                if e.c >= 0:
                    if dist[e.c] < near:
                        near = dist[e.c]
                if near == depth:
                    if dist[e.a] > depth + 1:
                        dist[e.a] = depth + 1
                    if dist[e.b] > depth + 1:
                        dist[e.b] = depth + 1
                    if e.c >= 0:
                        if dist[e.c] > depth + 1:
                            dist[e.c] = depth + 1
            i = i + 1
        depth = depth + 1
    return dist[b]

fun connected(State s, Int a, Int b) -> Bool:
    # ASSUMPTION: A1. Brass-Birmingham-Rulebook.pdf pp.8-9, step 3: being in the same location counts as
    # connected (zero links), consistent with the 'fewest Link tiles' measure.
    return distance(s, a, b) < 100

fun merchant_access(State s, Int loc) -> Bool:
    let i = 22
    while i < 27:
        if connected(s, loc, i):
            return true
        i = i + 1
    return false

fun consume(State s, Int loc, Int kind, Int source) -> Bool:
    let closest = 100
    let any = false
    let i = 0
    while i < 90:
        let d = tile_data(i)
        if d.kind == kind and s.tiles[i].position >= 0 and s.tiles[i].resources > 0:
            if kind == 2:
                any = true
            else:
                let away = distance(s, loc, slot_location(s.tiles[i].position))
                if away < closest:
                    closest = away
        i = i + 1
    if source >= 0 and source < 90:
        let d = tile_data(source)
        if d.kind != kind or s.tiles[source].position < 0 or s.tiles[source].resources <= 0:
            return false
        if kind == 1:
            if closest == 100 or distance(s, loc, slot_location(s.tiles[source].position)) != closest:
                return false
        s.tiles[source].resources = s.tiles[source].resources - 1
        if s.tiles[source].resources == 0:
            flip_tile(s, source)
        return true
    if source != -1:
        return false
    if kind == 1:
        if closest != 100 or !merchant_access(s, loc):
            return false
        let price = 8
        if s.coal_market > 0:
            price = (14 - s.coal_market) / 2 + 1
        if !spend(s, price):
            return false
        if s.coal_market > 0:
            s.coal_market = s.coal_market - 1
    else:
        if any:
            return false
        let price = 6
        if s.iron_market > 0:
            price = (10 - s.iron_market) / 2 + 1
        if !spend(s, price):
            return false
        if s.iron_market > 0:
            s.iron_market = s.iron_market - 1
    return true

# ASSUMPTION: A5. Brass-Birmingham-Rulebook.pdf p.9, step 3: pay the money cost, then coal, then iron,
# in the order the procedures are presented. All sourcing rules and immediate
# flip income still apply to every individual resource.
fun pay_materials(State s, Int loc, Int coal, Int iron, Supplies choice) -> Bool:
    let i = 0
    while i < coal:
        if !consume(s, loc, 1, choice.coal[i]):
            return false
        i = i + 1
    i = 0
    while i < iron:
        if !consume(s, loc, 2, choice.iron[i]):
            return false
        i = i + 1
    return true

fun move_to_market(State s, Int id):
    let d = tile_data(id)
    if d.kind == 1 and !merchant_access(s, slot_location(s.tiles[id].position)):
        return
    if d.kind != 1 and d.kind != 2:
        return
    let capacity = 14
    let count = s.coal_market
    if d.kind == 2:
        capacity = 10
        count = s.iron_market
    while s.tiles[id].resources > 0 and count < capacity:
        let price = (capacity - count - 1) / 2 + 1
        s.money[id / 45] = s.money[id / 45] + price
        s.tiles[id].resources = s.tiles[id].resources - 1
        count = count + 1
    if d.kind == 1:
        s.coal_market = count
    else:
        s.iron_market = count
    if s.tiles[id].resources == 0:
        flip_tile(s, id)

fun do_build(State s, Int card, Int kind, Int slot, Supplies choice) -> Bool:
    if !valid_card(s, card) or kind < 0 or kind >= 6:
        return false
    if slot < 0 or slot >= 49:
        return false
    let id = lowest(s, s.current, kind)
    if id < 0:
        return false
    let d = tile_data(id)
    if (s.era == 0 and d.rail_only) or (s.era == 1 and d.canal_only):
        return false
    if !has_icon(slot_mask(slot), kind):
        return false
    let loc = slot_location(slot)
    let card_id = s.hand[s.current * 8 + card]
    let category = card_kind(card_id)
    if loc == 8 or loc == 20:
        if category != 1 and category != 3:
            return false
    if category == 0:
        if card_location(card_id) != loc:
            return false
    if category == 1:
        if !has_icon(card_mask(card_id), kind):
            return false
    if category == 1 or category == 3:
        if !no_network(s) and !owns_network(s, s.current, loc):
            return false
    let old = occupant(s, slot)
    if old >= 0:
        let old_data = tile_data(old)
        if old_data.kind != kind or old_data.level >= d.level:
            return false
        if old / 45 != s.current:
            if kind != 1 and kind != 2:
                return false
            if (kind == 1 and s.coal_market > 0) or (kind == 2 and s.iron_market > 0):
                return false
            let i = 0
            while i < 90:
                let other = tile_data(i)
                if other.kind == kind and s.tiles[i].position >= 0 and s.tiles[i].resources > 0:
                    return false
                i = i + 1
    else:
        # Prefer single-icon spaces whenever one is undeveloped (p.9).
        if slot_mask(slot) != power(kind):
            let i = 0
            while i < 49:
                if slot_location(i) == loc and slot_mask(i) == power(kind) and occupant(s, i) < 0:
                    return false
                i = i + 1
    if s.era == 0:
        let i = s.current * 45
        while i < s.current * 45 + 45:
            if i != old and s.tiles[i].position >= 0 and slot_location(s.tiles[i].position) == loc:
                return false
            i = i + 1
    if old >= 0:
        s.tiles[old].position = -2
        s.tiles[old].resources = 0
    s.tiles[id].position = slot
    if !spend(s, d.cost) or !pay_materials(s, loc, d.coal, d.iron, choice):
        return false
    s.tiles[id].resources = d.production
    if kind == 5:
        s.tiles[id].resources = s.era + 1
    move_to_market(s, id)
    discard_card(s, card)
    return true

fun legal_build(State original, Int card, Int kind, Int slot, Supplies choice) -> Bool:
    let copy = original
    return do_build(copy, card, kind, slot, choice)

fun do_develop(State s, Int kind, Int second, Supplies choice) -> Bool:
    if kind < 0 or kind >= 6 or second < -1 or second >= 6:
        return false
    let id = lowest(s, s.current, kind)
    if id < 0:
        return false
    let d = tile_data(id)
    if d.no_develop:
        return false
    s.tiles[id].position = -2
    # ASSUMPTION: A2. Brass-Birmingham-Rulebook.pdf p.11, step 2: resolve each development and its iron
    # separately, reusing the explicitly separate tile-removal procedure.
    if !consume(s, 0, 2, choice.iron[0]):
        return false
    if second >= 0:
        id = lowest(s, s.current, second)
        if id < 0:
            return false
        d = tile_data(id)
        if d.no_develop:
            return false
        s.tiles[id].position = -2
        if !consume(s, 0, 2, choice.iron[1]):
            return false
    return true

fun legal_develop(State original, Int card, Int kind, Int second, Supplies choice) -> Bool:
    if !valid_card(original, card):
        return false
    let copy = original
    return do_develop(copy, kind, second, choice)

fun consume_beer(State s, Int loc, Int source, Int merchant, Int develop_kind) -> Bool:
    if source >= 0 and source < 90:
        let d = tile_data(source)
        if d.kind != 5 or s.tiles[source].position < 0 or s.tiles[source].resources <= 0:
            return false
        if source / 45 != s.current and !connected(s, loc, slot_location(s.tiles[source].position)):
            return false
        s.tiles[source].resources = s.tiles[source].resources - 1
        if s.tiles[source].resources == 0:
            flip_tile(s, source)
        return true
    if source != -1 or merchant < 0 or merchant >= 5:
        return false
    if s.merchant_beer[merchant] == 0:
        return false
    s.merchant_beer[merchant] = 0
    if merchant == 0:
        s.vp[s.current] = s.vp[s.current] + 4
    if merchant == 1 or merchant == 2:
        gain_income(s, s.current, 2)
    if merchant == 3 or merchant == 4:
        let id = -1
        if develop_kind >= 0 and develop_kind < 6:
            id = lowest(s, s.current, develop_kind)
        if id >= 0:
            let d = tile_data(id)
            if d.no_develop:
                return false
            s.tiles[id].position = -2
        else:
            # ASSUMPTION: A3. Brass-Birmingham-Rulebook.pdf p.10, step 3: an impossible Gloucester bonus
            # is forfeited, keeping the otherwise legal sale in play.
            let k = 0
            while k < 6:
                let other = lowest(s, s.current, k)
                if other >= 0:
                    let d = tile_data(other)
                    if !d.no_develop:
                        return false
                k = k + 1
    return true

fun do_sale(State s, Int id, Int merchant, Beer beer, Int develop_kind) -> Bool:
    if id < s.current * 45 or id >= s.current * 45 + 45 or merchant < 0 or merchant >= 5:
        return false
    let d = tile_data(id)
    if d.kind != 0 and d.kind != 3 and d.kind != 4:
        return false
    if s.tiles[id].position < 0 or s.tiles[id].flipped:
        return false
    let loc = slot_location(s.tiles[id].position)
    if !has_icon(merchant_mask(s.merchants[merchant]), d.kind) or !connected(s, loc, merchant_location(merchant)):
        return false
    let i = 0
    while i < d.beer:
        if !consume_beer(s, loc, beer.source[i], merchant, develop_kind):
            return false
        i = i + 1
    flip_tile(s, id)
    return true

fun legal_sale(State original, Int id, Int merchant, Beer beer, Int develop_kind) -> Bool:
    let copy = original
    return do_sale(copy, id, merchant, beer, develop_kind)

fun add_link(State s, Int edge, Int source) -> Bool:
    if edge < 0 or edge >= 39:
        return false
    let e = line_data(edge)
    if s.links[edge] >= 0 or (s.era == 0 and !e.canal) or (s.era == 1 and !e.rail):
        return false
    if !no_network(s) and !owns_network(s, s.current, e.a) and !owns_network(s, s.current, e.b):
        # Southern farm is an incident location on the shared line.
        if e.c < 0:
            return false
        if !owns_network(s, s.current, e.c):
            return false
    let count = 0
    let i = 0
    while i < 39:
        if s.links[i] == s.current:
            count = count + 1
        i = i + 1
    if count >= 14:
        return false
    s.links[edge] = s.current
    if s.era == 1:
        if !consume(s, e.a, 1, source):
            return false
    return true

fun do_network(State s, Int first, Int second, Int coal1, Int coal2, Int beer) -> Bool:
    if second < -1:
        return false
    if s.era == 0 and second != -1:
        return false
    let price = 3
    if s.era == 1:
        price = 5
        if second >= 0:
            price = 15
    if !spend(s, price) or !add_link(s, first, coal1):
        return false
    if second >= 0:
        if !add_link(s, second, coal2):
            return false
        let e = line_data(second)
        if !consume_beer(s, e.a, beer, -1, -1):
            return false
    return true

fun legal_network(State original, Int card, Int first, Int second, Int coal1, Int coal2, Int beer) -> Bool:
    if !valid_card(original, card):
        return false
    let copy = original
    return do_network(copy, first, second, coal1, coal2, beer)

fun can_scout(State s, Int a, Int b, Int c) -> Bool:
    if a == b or a == c or b == c:
        return false
    if !valid_card(s, a) or !valid_card(s, b) or !valid_card(s, c):
        return false
    let i = 0
    while i < 8:
        if s.hand[s.current * 8 + i] >= 64:
            return false
        i = i + 1
    return true

fun scout(State s, Int a, Int b, Int c):
    # Remove descending hand positions, then take two available Wild cards.
    let top = a
    let mid = b
    let bot = c
    let temp = 0
    if top < mid:
        temp = top
        top = mid
        mid = temp
    if mid < bot:
        temp = mid
        mid = bot
        bot = temp
    if top < mid:
        temp = top
        top = mid
        mid = temp
    discard_card(s, top)
    discard_card(s, mid)
    discard_card(s, bot)
    let category = 0
    while category < 2:
        let id = 64 + category * 4
        let available = false
        while !available:
            available = true
            let i = 0
            while i < 16:
                if s.hand[i] == id:
                    available = false
                i = i + 1
            if !available:
                id = id + 1
        let index = s.current * 8 + hand_count(s, s.current)
        s.hand[index] = id
        category = category + 1

fun shuffle_deck(State s, Int seed):
    # Setup randomness is explicit input. Seed 0 is the identity permutation.
    let random = seed
    let i = s.deck_size - 1
    while i > 0 and seed > 0:
        random = (random * 48271) % 2147483647
        let j = random % (i + 1)
        let temp = s.deck[i]
        s.deck[i] = s.deck[j]
        s.deck[j] = temp
        i = i - 1

fun initialize(State s, Int seed):
    s.era = 0
    s.round = 1
    s.order[0] = 0
    s.order[1] = 1
    s.winner = -1
    s.progress[0] = 10
    s.progress[1] = 10
    s.money[0] = 17
    s.money[1] = 17
    s.coal_market = 13
    s.iron_market = 8
    let i = 0
    while i < 39:
        s.links[i] = -1
        i = i + 1
    i = 0
    while i < 16:
        s.hand[i] = -1
        i = i + 1
    i = 0
    while i < 64:
        s.deck[i] = -1
        if card_players(i) == 2:
            s.deck[s.deck_size] = i
            s.deck_size = s.deck_size + 1
        i = i + 1
    shuffle_deck(s, seed)
    refill(s, 0)
    s.discard[s.deck[s.cursor]] = true
    s.deck[s.cursor] = -1
    s.cursor = s.cursor + 1
    refill(s, 1)
    s.discard[s.deck[s.cursor]] = true
    s.deck[s.cursor] = -1
    s.cursor = s.cursor + 1
    let candidates : Int[5]
    let n = 0
    i = 0
    while i < 9:
        if merchant_players(i) == 2:
            candidates[n] = i
            n = n + 1
        i = i + 1
    let random = seed
    i = 4
    while i > 0 and seed > 0:
        random = (random * 48271) % 2147483647
        let j = random % (i + 1)
        let temp = candidates[i]
        candidates[i] = candidates[j]
        candidates[j] = temp
        i = i - 1
    i = 0
    while i < 5:
        s.merchants[i] = candidates[i]
        if merchant_mask(candidates[i]) != 0:
            s.merchant_beer[i] = 1
        i = i + 1
    if seed % 2 == 1:
        s.order[0] = 1
        s.order[1] = 0

fun empty_hands(State s) -> Bool:
    return s.cursor == s.deck_size and hand_count(s, 0) == 0 and hand_count(s, 1) == 0

fun reorder(State s):
    if s.spent[s.order[0]] > s.spent[s.order[1]]:
        let temp = s.order[0]
        s.order[0] = s.order[1]
        s.order[1] = temp
    s.spent[0] = 0
    s.spent[1] = 0

fun can_liquidate(State s, Int id) -> Bool:
    if id < s.income_player * 45 or id >= s.income_player * 45 + 45:
        return false
    return s.tiles[id].position >= 0

fun has_industry(State s, Int player) -> Bool:
    let i = player * 45
    while i < player * 45 + 45:
        if s.tiles[i].position >= 0:
            return true
        i = i + 1
    return false

fun liquidate(State s, Int id):
    let d = tile_data(id)
    s.tiles[id].position = -2
    s.tiles[id].resources = 0
    s.money[s.income_player] = s.money[s.income_player] + d.cost / 2

fun adjacent_symbols(State s, Line e) -> Int:
    let points = 0
    let i = 0
    while i < 90:
        if s.tiles[i].position >= 0 and s.tiles[i].flipped:
            if incident(e, slot_location(s.tiles[i].position)):
                let d = tile_data(i)
                points = points + d.links
        i = i + 1
    # Merchant location banners show two link symbols, even without tiles (p.4).
    i = 22
    while i < 27:
        if incident(e, i):
            points = points + 2
        i = i + 1
    # ASSUMPTION: A4. Brass-Birmingham-Rulebook.pdf pp.7,9 step 3: the southern farm's symbols count on
    # its shared Link tile, since that tile is adjacent to all three locations.
    return points

fun score_era(State s):
    let i = 0
    while i < 39:
        if s.links[i] >= 0:
            let e = line_data(i)
            s.vp[s.links[i]] = s.vp[s.links[i]] + adjacent_symbols(s, e)
            s.links[i] = -1
        i = i + 1
    i = 0
    while i < 90:
        if s.tiles[i].position >= 0:
            let d = tile_data(i)
            if s.tiles[i].flipped:
                s.vp[i / 45] = s.vp[i / 45] + d.vp
            if s.era == 0 and d.level == 1:
                s.tiles[i].position = -2
                s.tiles[i].resources = 0
        i = i + 1

fun next_era(State s, Int seed):
    score_era(s)
    s.era = s.era + 1
    if s.era == 2:
        return
    s.round = 1
    s.cursor = 0
    s.deck_size = 0
    let i = 0
    while i < 64:
        s.deck[i] = -1
        if s.discard[i]:
            s.deck[s.deck_size] = i
            s.deck_size = s.deck_size + 1
            s.discard[i] = false
        i = i + 1
    shuffle_deck(s, seed)
    refill(s, 0)
    refill(s, 1)
    i = 0
    while i < 5:
        if merchant_mask(s.merchants[i]) != 0:
            s.merchant_beer[i] = 1
        i = i + 1

fun determine_winner(State s):
    s.winner = -1
    s.winner = -1
    if s.vp[0] > s.vp[1]:
        s.winner = 0
    if s.vp[1] > s.vp[0]:
        s.winner = 1
    if s.vp[0] == s.vp[1]:
        let a = income_level(s.progress[0])
        let b = income_level(s.progress[1])
        if a > b or (a == b and s.money[0] > s.money[1]):
            s.winner = 0
        if b > a or (a == b and s.money[1] > s.money[0]):
            s.winner = 1

@classes
act play() -> Game:
    frm s : State
    frm shuffle_seed = 0
    act setup(Int seed) {seed >= 0 and seed < 2147483647}
        shuffle_seed = seed
        initialize(s, seed)
    while s.era < 2:
        s.turn = 0
        while s.turn < 2:
            s.current = s.order[s.turn]
            s.remaining = 2
            if s.era == 0 and s.round == 1:
                s.remaining = 1
            while s.remaining > 0 and hand_count(s, s.current) > 0:
                actions:
                    act pass_turn(Int card) {valid_card(s, card)}
                        discard_card(s, card)
                    act take_loan(Int card) {valid_card(s, card) and income_level(s.progress[s.current]) >= -7}
                        discard_card(s, card)
                        loan(s)
                    act scout_cards(Int a, Int b, Int c) {can_scout(s, a, b, c)}
                        scout(s, a, b, c)
                    act build(Int card, Int kind, Int slot, Supplies supply) {legal_build(s, card, kind, slot, supply)}
                        do_build(s, card, kind, slot, supply)
                    act develop(Int card, Int kind, Int second, Supplies supply) {legal_develop(s, card, kind, second, supply)}
                        do_develop(s, kind, second, supply)
                        discard_card(s, card)
                    act network(Int card, Int first, Int second, Int coal1, Int coal2, Int beer) {legal_network(s, card, first, second, coal1, coal2, beer)}
                        do_network(s, first, second, coal1, coal2, beer)
                        discard_card(s, card)
                    act sell(Int card, Int tile, Int merchant, Beer beer, Int bonus) {valid_card(s, card) and legal_sale(s, tile, merchant, beer, bonus)}
                        discard_card(s, card)
                        do_sale(s, tile, merchant, beer, bonus)
                        s.selling = true
                        while s.selling:
                            actions:
                                act sell_more(Int tile, Int merchant, Beer beer, Int bonus) {legal_sale(s, tile, merchant, beer, bonus)}
                                    do_sale(s, tile, merchant, beer, bonus)
                                act finish_sell()
                                    s.selling = false
                s.remaining = s.remaining - 1
            refill(s, s.current)
            s.turn = s.turn + 1
        reorder(s)
        if !(s.era == 1 and empty_hands(s)):
            s.income_player = 0
            while s.income_player < 2:
                s.money[s.income_player] = s.money[s.income_player] + income_level(s.progress[s.income_player])
                while s.money[s.income_player] < 0 and has_industry(s, s.income_player):
                    act sell_for_shortfall(Int tile) {can_liquidate(s, tile)}
                        liquidate(s, tile)
                if s.money[s.income_player] < 0:
                    s.vp[s.income_player] = s.vp[s.income_player] + s.money[s.income_player]
                    if s.vp[s.income_player] < 0:
                        s.vp[s.income_player] = 0
                    s.money[s.income_player] = 0
                s.income_player = s.income_player + 1
        if empty_hands(s):
            next_era(s, shuffle_seed)
        else:
            s.round = s.round + 1
    determine_winner(s)
