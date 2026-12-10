import collections.vector

# Dominant Species, GMT 2012 third printing. Rulebook page numbers are physical.
# Animals: mammal, reptile, bird, amphibian, arachnid, insect = 0..5.
# Elements: grass, grub, meat, seed, sun, water = 0..5 (p3).
# Terrain: tundra, mountain, desert, forest, jungle, savannah, wetland, sea = 0..7.
# PLACEHOLDER: P1, DS3_Rulebook-web_FINAL.pdf pp2,4: 24 unspecified extra
# tile terrains cycle mountain..sea, rule d3; one of each initial terrain stays fixed.
fun extra_terrain(Int i) -> Int:
    return 1 + i % 7

# PLACEHOLDER: P2, same file pp2,4,6: 120 physical element disks, per-type
# counts unspecified; d3 cycle 1,2,3,1,2,3 then d6 sum=120 and
# the two-of-each setup constraint change grass to 2 and seed to 108. Printed default elements are not physical disks.
fun initial_bag(Int e) -> Int:
    if e == 0:
        return 2
    if e == 3:
        return 108
    return 1 + e % 3

# PLACEHOLDER: P3, same file pp18-19: missing card quantities/thresholds are
# single numeric values with no range, d4 = 1. Shared here for all such fields:
# Aquatic added cubes; Biomass crowding threshold; Blight removals;
# Catastrophe central removals; Disease removals; Evolution replacements;
# Hibernation recovered cubes; Immigrants alternative loss.
const CARD_AMOUNT = 1

# ASSUMPTION: A1, pp3,20: bonus track stops at 9+, use printed 45 for >=9;
# zero objects gives zero; step3 keeps the printed track and adds no new scoring.
fun bonus(Int n) -> Int:
    if n >= 9:
        return 45
    return (n * (n + 1)) / 2

fun points(Int terrain, Int rank) -> Int:
    if rank == 0:
        if terrain == 0:
            return 1
        return terrain + 2
    if rank == 1 and terrain > 0:
        if terrain <= 2:
            return 2
        if terrain <= 5:
            return 3 + (terrain - 3) / 2
        return terrain - 2
    if rank == 2 and terrain >= 3:
        if terrain == 7:
            return 3
        return 2
    if rank == 3 and terrain >= 6:
        return terrain - 5
    return 0

fun default_element(Int animal) -> Int:
    if animal == 0:
        return 2
    if animal == 1:
        return 4
    if animal == 2:
        return 3
    if animal == 3:
        return 5
    if animal == 4:
        return 1
    return 0

cls Animal:
    Int kind
    Int pool
    Int dead
    Int vp
    Int pawns
    Int available
    Int[6] need
    fun init():
        self.kind = -1
        self.pool = 50
        self.dead = 0
        self.vp = 0
        self.pawns = 7
        self.available = 7
        let i = 0
        while i < 6:
            self.need[i] = 0
            i = i + 1

cls Tile:
    Int q
    Int r
    Int terrain
    Int[2] cubes
    Int marker
    Bool scored
    fun init():
        self.q = 0
        self.r = 0
        self.terrain = 0
        self.cubes[0] = 0
        self.cubes[1] = 0
        self.marker = -1
        self.scored = false

# Integer coordinates of shared hex vertices: center=(2q+r,3r), corners
# (0,-2),(1,-1),(1,1),(0,2),(-1,1),(-1,-1).
cls Disk:
    Int x
    Int y
    Int kind
    fun init():
        self.x = 0
        self.y = 0
        self.kind = -1

cls Tiles:
    Tile[31] entries
    Int count
    fun init():
        self.count = 0
        let i = 0
        while i < 31:
            self.entries[i].init()
            i = i+1
    fun size() -> Int:
        return self.count
    fun get(Int i) -> ref Tile:
        assert(i >= 0 and i < self.count, "store bounds")
        return self.entries[i]
    fun append(Tile item):
        assert(self.count < 31, "store capacity")
        self.entries[self.count] = item
        self.count = self.count+1

cls Disks:
    Disk[96] entries
    Int count
    fun init():
        self.count = 0
        let i = 0
        while i < 96:
            self.entries[i].init()
            i = i+1
    fun size() -> Int:
        return self.count
    fun get(Int i) -> ref Disk:
        assert(i >= 0 and i < self.count, "store bounds")
        return self.entries[i]
    fun append(Disk item):
        assert(self.count < 96, "store capacity")
        self.entries[self.count] = item
        self.count = self.count+1

fun abs_value(Int n) -> Int:
    if n < 0:
        return 0 - n
    return n

fun distance(Int q, Int r, Int q2, Int r2) -> Int:
    return (abs_value(q-q2) + abs_value(r-r2) + abs_value(q+r-q2-r2)) / 2

fun touches(Tile t, Disk d) -> Bool:
    let x = abs_value(d.x - (2*t.q+t.r))
    let y = abs_value(d.y - 3*t.r)
    return (x == 0 and y == 2) or (x == 1 and y == 1)

cls World:
    Animal[2] animals
    Tiles tiles
    Disks disks
    Int[6] bag
    Int[24] terrain_deck
    Int[3] stack_used
    Bool[3] revealed
    Int[26] deck
    Int[5] display
    Int deck_size
    Int deck_next
    Int terrain_size
    Int[24] leaves
    Int[41] spaces
    Int[2] initiative
    Int planner
    Int phase
    Int cursor
    Int actor
    Int round
    Int tundra_left
    Int draw_at
    Int draw_end
    Int card
    Int card_stage
    Int target
    Int pending
    Int chooser
    Int remaining
    Int mask
    Int protected_count
    Int survival
    Int winner
    Bool ice_age
    Int[31] moved
    Int[8] used_terrain
    fun init():
        self.animals[0].init()
        self.animals[1].init()
        self.tiles.init()
        self.disks.init()
        self.phase = 0
        self.cursor = 0
        self.planner = 0
        self.actor = 0
        self.round = 1
        self.tundra_left = 11
        self.deck_size = 0
        self.deck_next = 5
        self.terrain_size = 0
        self.draw_at = 0
        self.draw_end = 12
        self.card = -1
        self.card_stage = 0
        self.target = -1
        self.pending = -1
        self.chooser = 0
        self.remaining = 0
        self.mask = 0
        self.protected_count = 0
        self.survival = -1
        self.winner = -1
        self.ice_age = false
        self.initiative[0] = 1
        self.initiative[1] = 0
        let i = 0
        while i < 6:
            self.bag[i] = initial_bag(i)
            i = i+1
        i = 0
        while i < 24:
            self.terrain_deck[i] = -1
            self.leaves[i] = -1
            i = i+1
        i = 0
        while i < 26:
            self.deck[i] = -1
            i = i+1
        i = 0
        while i < 5:
            self.display[i] = -1
            i = i+1
        i = 0
        while i < 3:
            self.stack_used[i] = 0
            self.revealed[i] = true
            i = i+1
        i = 0
        while i < 41:
            self.spaces[i] = -1
            i = i+1
        i = 0
        while i < 31:
            self.moved[i] = 0
            i = i+1
        i = 0
        while i < 8:
            self.used_terrain[i] = 0
            i = i+1

fun valid_tile(World w, Int t) -> Bool:
    return t >= 0 and t < w.tiles.size()

fun adjacent(World w, Int a, Int b) -> Bool:
    return distance(w.tiles[a].q,w.tiles[a].r,w.tiles[b].q,w.tiles[b].r) == 1

fun add_tile(World w, Int q, Int r, Int terrain):
    let t : Tile
    t.q = q
    t.r = r
    t.terrain = terrain
    w.tiles.append(t)

fun put_disk(World w, Int x, Int y, Int kind):
    let d : Disk
    d.x = x
    d.y = y
    d.kind = kind
    let i = 0
    while i < w.disks.size():
        if w.disks[i].x == x and w.disks[i].y == y:
            w.disks[i].kind = kind
            w.bag[kind] = w.bag[kind]-1
            return
        i = i+1
    w.disks.append(d)
    w.bag[kind] = w.bag[kind]-1

fun initial_earth(World w):
    # p5 pictured arrangement, clockwise from north: wetland, savannah,
    # desert, mountain, forest, jungle. Central sea is already tundra.
    add_tile(w,0,0,0)
    add_tile(w,0,-1,6)
    add_tile(w,1,-1,5)
    add_tile(w,1,0,2)
    add_tile(w,0,1,1)
    add_tile(w,-1,1,3)
    add_tile(w,-1,0,4)
    put_disk(w,0,-2,5)
    put_disk(w,1,-1,0)
    put_disk(w,1,1,4)
    put_disk(w,0,2,2)
    put_disk(w,-1,1,3)
    put_disk(w,-1,-1,1)
    put_disk(w,0,-4,0)
    put_disk(w,2,-2,4)
    put_disk(w,2,2,2)
    put_disk(w,0,4,3)
    put_disk(w,-2,2,1)
    put_disk(w,-2,-2,5)
    let p = 0
    while p < 2:
        let a = w.animals[p].kind
        w.animals[p].need[default_element(a)] = 2
        if a == 3:
            w.animals[p].need[5] = 3
        if a == 0:
            w.tiles[4].cubes[p] = 2
            w.tiles[3].cubes[p] = 1
            w.tiles[5].cubes[p] = 1
        if a == 1:
            w.tiles[3].cubes[p] = 2
            w.tiles[2].cubes[p] = 1
            w.tiles[4].cubes[p] = 1
        if a == 2:
            w.tiles[5].cubes[p] = 2
            w.tiles[4].cubes[p] = 1
            w.tiles[6].cubes[p] = 1
        if a == 3:
            w.tiles[1].cubes[p] = 2
            w.tiles[6].cubes[p] = 1
            w.tiles[2].cubes[p] = 1
        if a == 4:
            w.tiles[6].cubes[p] = 2
            w.tiles[5].cubes[p] = 1
            w.tiles[1].cubes[p] = 1
        if a == 5:
            w.tiles[2].cubes[p] = 2
            w.tiles[1].cubes[p] = 1
            w.tiles[3].cubes[p] = 1
        p = p+1

fun matching(World w, Int p, Int t) -> Int:
    let n = 0
    for d in w.disks:
        if d.kind >= 0 and touches(w.tiles[t],d):
            n = n+w.animals[p].need[d.kind]
    return n

fun dominant(World w, Int t) -> Int:
    let a = 0
    let b = 0
    if w.tiles[t].cubes[0] > 0:
        a = matching(w,0,t)
    if w.tiles[t].cubes[1] > 0:
        b = matching(w,1,t)
    if a > b:
        return 0
    if b > a:
        return 1
    return -1

fun survival_holder(World w) -> Int:
    let a = 0
    let b = 0
    for t in w.tiles:
        if t.terrain == 0:
            a = a+t.cubes[0]
            b = b+t.cubes[1]
    if a > b:
        return 0
    if b > a:
        return 1
    return -1

fun element_count(Animal a) -> Int:
    let n = 0
    let e = 0
    while e < 6:
        n = n+a.need[e]
        e = e+1
    return n

fun added(Animal a, Int e) -> Int:
    let n = a.need[e]
    if e == default_element(a.kind):
        n = n-2
        if a.kind == 3:
            n = n-1
    return n

fun remove_added(World w, Int p, Int e):
    w.animals[p].need[e] = w.animals[p].need[e]-1
    w.bag[e] = w.bag[e]+1

fun kill(World w, Int p, Int t, Int n):
    w.tiles[t].cubes[p] = w.tiles[t].cubes[p]-n
    w.animals[p].dead = w.animals[p].dead+n

fun spawn(World w, Int p, Int t, Int n):
    w.tiles[t].cubes[p] = w.tiles[t].cubes[p]+n
    w.animals[p].pool = w.animals[p].pool-n

fun score_tile(World w, Int t):
    let first = 0
    if w.tiles[t].cubes[1] > w.tiles[t].cubes[0] or (w.tiles[t].cubes[1] == w.tiles[t].cubes[0] and w.animals[1].kind < w.animals[0].kind):
        first = 1
    let second = 1-first
    if w.tiles[t].cubes[first] > 0:
        w.animals[first].vp = w.animals[first].vp+points(w.tiles[t].terrain,0)
    if w.tiles[t].cubes[second] > 0:
        w.animals[second].vp = w.animals[second].vp+points(w.tiles[t].terrain,1)

fun tundra_adjacent(World w, Int t) -> Int:
    let n = 0
    let i = 0
    while i < w.tiles.size():
        if w.tiles[i].terrain == 0 and adjacent(w,t,i):
            n = n+1
        i = i+1
    return n

fun can_glaciate(World w, Int t) -> Bool:
    return valid_tile(w,t) and w.tiles[t].terrain != 0 and w.tundra_left > 0 and tundra_adjacent(w,t) > 0

fun glaciate(World w, Int p, Int t):
    w.animals[p].vp = w.animals[p].vp+bonus(tundra_adjacent(w,t))
    w.tiles[t].terrain = 0
    w.tundra_left = w.tundra_left-1
    let a = 0
    while a < 2:
        if w.tiles[t].cubes[a] > 1:
            w.animals[a].pool = w.animals[a].pool+w.tiles[t].cubes[a]-1
            w.tiles[t].cubes[a] = 1
        a = a+1
    let d = 0
    while d < w.disks.size():
        if w.disks[d].kind >= 0:
            let count = 0
            for tile in w.tiles:
                if tile.terrain == 0 and touches(tile,w.disks[d]):
                    count = count+1
            if count == 3:
                w.bag[w.disks[d].kind] = w.bag[w.disks[d].kind]+1
                w.disks[d].kind = -1
        d = d+1

fun vacant_corner(World w, Int x, Int y, Int t) -> Bool:
    let d : Disk
    d.x = x
    d.y = y
    let found = false
    let i = 0
    while i < w.tiles.size():
        if (t == -1 or t == i) and touches(w.tiles[i],d):
            found = true
        i = i+1
    if !found:
        return false
    for disk in w.disks:
        if disk.x == x and disk.y == y and disk.kind >= 0:
            return false
    return true

fun displayed(World w, Int base, Int e) -> Bool:
    let i = base
    while i < base+4:
        if w.leaves[i] == e:
            return true
        i = i+1
    return false

fun take_leaf(World w, Int index):
    w.leaves[index] = -1

fun clear_moves(World w):
    let i = 0
    while i < 31:
        w.moved[i] = 0
        i = i+1
    i = 0
    while i < 8:
        w.used_terrain[i] = 0
        i = i+1

fun next_execution(World w):
    w.phase = 20
    w.cursor = w.cursor+1

fun start_card(World w, Int c):
    w.card = c
    w.card_stage = 0
    w.target = -1
    w.chooser = 0
    w.pending = -1
    w.phase = 30
    clear_moves(w)

fun finish_card(World w):
    w.card = -1
    w.card_stage = 0
    w.target = -1
    w.pending = -1
    next_execution(w)

fun add_pawn(World w, Int p):
    # p2 specifies ten cylinders per animal. Cards use the ones set aside.
    # ASSUMPTION: A15, pp2,19: step3 an exhausted cylinder supply
    # grants no additional pawn, as exhausted species supplies do.
    if w.animals[p].pawns < 10:
        w.animals[p].pawns = w.animals[p].pawns+1
        w.animals[p].available = w.animals[p].available+1

fun card_automatic(World w):
    let c = w.card
    let p = w.actor
    if c == 1:
        for t in w.tiles:
            if t.cubes[p] > 0 and t.cubes[1-p] > 0:
                w.animals[p].vp = w.animals[p].vp+1
        finish_card(w)
    if c == 5:
        let t = 0
        while t < w.tiles.size():
            if w.tiles[t].terrain == 0 and w.tiles[t].cubes[1-p] > 0:
                kill(w,1-p,t,1)
            t = t+1
        finish_card(w)
    # ASSUMPTION: A2, p18 Ecodiversity: step2 reuse Biodiversity, 1 VP per distinct
    # element type on the selecting animal; keeps the explicit sun example.
    if c == 7:
        let e = 0
        while e < 6:
            if w.animals[p].need[e] > 0:
                w.animals[p].vp = w.animals[p].vp+1
            e = e+1
        finish_card(w)
    # ASSUMPTION: A3, pp13,19 Hibernation: step2 recovered species return
    # to the gene pool, reusing Glaciation's return-to-pool procedure.
    if c == 12:
        let n = CARD_AMOUNT
        if w.animals[p].dead < n:
            n = w.animals[p].dead
        w.animals[p].dead = w.animals[p].dead-n
        w.animals[p].pool = w.animals[p].pool+n
        finish_card(w)
    if c == 13:
        w.ice_age = true
        finish_card(w)
    if c == 17 or c == 22 or c == 23:
        let a = 0
        while a < 2:
            if a == p or (c == 17 and w.animals[a].kind < w.animals[p].kind) or (c == 23 and w.animals[a].kind > w.animals[p].kind):
                add_pawn(w,a)
            a = a+1
        finish_card(w)
    # ASSUMPTION: A4, p19 Niche Biomes: step3 selecting animal receives
    # the first-place VP value of the tile just scored; no scoring is undone.
    if c == 20:
        w.animals[p].vp = w.animals[p].vp+points(w.tiles[w.pending].terrain,0)
        finish_card(w)
    # ASSUMPTION: A16, pp10,19 Nocturnal: step2 reuse Initiative's
    # one-place advance; in a two-player game this moves to the front.
    if c == 21:
        w.initiative[0] = p
        w.initiative[1] = 1-p
        finish_card(w)
    # ASSUMPTION: A5, pp18-19 Symbiotic: step2 reuse Biodiversity, 1 VP per element on
    # the selecting animal, including the printed elements as stated.
    if c == 25:
        w.animals[p].vp = w.animals[p].vp+element_count(w.animals[p])
        finish_card(w)

fun regression_next(World w):
    let e = 0
    let found = false
    while e < 6:
        if displayed(w,12,e) and added(w.animals[w.chooser],e) > 0 and (w.mask & (1 << e)) == 0:
            found = true
        e = e+1
    if !found:
        w.chooser = w.chooser+1
        w.mask = 0
        w.protected_count = 0
        if w.chooser < 2:
            if w.animals[w.chooser].kind == 1:
                w.protected_count = 1
            let i = 4
            while i < 6:
                if w.spaces[i] == w.chooser:
                    w.protected_count = w.protected_count+1
                i = i+1
        else:
            let i = 4
            while i < 6:
                if w.spaces[i] >= 0:
                    w.animals[w.spaces[i]].available = w.animals[w.spaces[i]].available+1
                    w.spaces[i] = -1
                i = i+1
            w.cursor = 6
            w.phase = 20

fun start_regression(World w):
    w.phase = 22
    w.chooser = 0
    w.mask = 0
    w.protected_count = 0
    if w.animals[0].kind == 1:
        w.protected_count = 1
    let i = 4
    while i < 6:
        if w.spaces[i] == 0:
            w.protected_count = w.protected_count+1
        i = i+1

fun wasteland(World w):
    let d = 0
    while d < w.disks.size():
        let e = w.disks[d].kind
        if e >= 0 and displayed(w,16,e):
            let found = false
            for t in w.tiles:
                if t.terrain == 0 and touches(t,w.disks[d]):
                    found = true
            if found:
                w.bag[e] = w.bag[e]+1
                w.disks[d].kind = -1
        d = d+1

fun reset_survival(World w):
    w.survival = survival_holder(w)
    if w.survival >= 0:
        let count = 0
        for t in w.tiles:
            if t.terrain == 0 and t.cubes[w.survival] > 0:
                count = count+1
        w.animals[w.survival].vp = w.animals[w.survival].vp+bonus(count)
    if w.ice_age:
        let t = 0
        while t < w.tiles.size():
            w.tiles[t].marker = -1
            score_tile(w,t)
            t = t+1
        w.winner = 0
        if w.animals[1].vp > w.animals[0].vp or (w.animals[1].vp == w.animals[0].vp and w.animals[1].kind < w.animals[0].kind):
            w.winner = 1
        w.phase = 99
    else:
        let i = 0
        while i < 5:
            if w.display[i] == -1 and w.deck_next < 26:
                w.display[i] = w.deck[w.deck_next]
                w.deck_next = w.deck_next+1
            i = i+1
        i = 11
        while i < 14:
            if w.spaces[i] >= 0 and w.spaces[i-1] == -1:
                w.spaces[i-1] = w.spaces[i]
                w.spaces[i] = -1
            i = i+1
        i = 12
        while i < 16:
            if w.leaves[i] >= 0:
                w.bag[w.leaves[i]] = w.bag[w.leaves[i]]+1
            w.leaves[i] = w.leaves[i-12]
            w.leaves[i-12] = -1
            i = i+1
        i = 20
        while i < 24:
            if w.leaves[i] >= 0:
                w.bag[w.leaves[i]] = w.bag[w.leaves[i]]+1
            w.leaves[i] = w.leaves[i-4]
            w.leaves[i-4] = w.leaves[i-16]
            w.leaves[i-16] = -1
            i = i+1
        i = 8
        while i < 12:
            if w.leaves[i] >= 0:
                w.bag[w.leaves[i]] = w.bag[w.leaves[i]]+1
            w.leaves[i] = -1
            i = i+1
        for t in w.tiles:
            t.scored = false
        w.draw_at = 0
        w.phase = 3
        w.round = w.round+1
        i = 0
        while i < 3:
            w.revealed[i] = true
            i = i+1

fun extinct(World w, Int save):
    let p = 0
    while p < 2:
        let t = 0
        while t < w.tiles.size():
            if w.tiles[t].cubes[p] > 0 and matching(w,p,t) == 0:
                let n = w.tiles[t].cubes[p]
                if w.animals[p].kind == 0 and t == save:
                    n = n-1
                kill(w,p,t,n)
            t = t+1
        p = p+1
    reset_survival(w)

fun dispatch_slot(World w):
    if w.spaces[w.cursor] == -1:
        w.cursor = w.cursor+1
        w.phase = 20
    else:
        w.actor = w.spaces[w.cursor]
        w.spaces[w.cursor] = -1
        w.animals[w.actor].available = w.animals[w.actor].available+1
        w.phase = 21
        w.remaining = 0
        w.target = -1
        clear_moves(w)
        if w.cursor >= 23 and w.cursor <= 28:
            w.remaining = 30-w.cursor

fun advance(World w):
    let again = true
    while again:
        again = false
        if w.phase == 22:
            let previous = w.chooser
            regression_next(w)
            if w.phase != 22 or w.chooser != previous:
                again = true
        if w.phase == 30:
            card_automatic(w)
            if w.phase != 30:
                again = true
        if w.phase == 20:
            again = true
            if w.cursor == 4:
                start_regression(w)
            else if w.cursor == 20:
                w.phase = 24
                w.actor = -1
                let p = 0
                while p < 2:
                    if w.animals[p].kind == 5:
                        w.actor = p
                    p = p+1
                if w.actor == -1:
                    dispatch_slot(w)
                    if w.phase == 21:
                        again = false
                else:
                    again = false
            else if w.cursor == 29:
                w.phase = 25
                w.actor = -1
                let p = 0
                while p < 2:
                    if w.animals[p].kind == 4:
                        w.actor = p
                    p = p+1
                if w.actor == -1:
                    dispatch_slot(w)
                    if w.phase == 21:
                        again = false
                else:
                    again = false
            else if w.cursor >= 41:
                w.phase = 40
                again = false
            else:
                if w.cursor == 10:
                    let s = 10
                    while s < 14 and w.spaces[s] == -1:
                        s = s+1
                    if s < 14:
                        w.spaces[10] = w.spaces[s]
                        if s != 10:
                            w.spaces[s] = -1
                if w.cursor >= 11 and w.cursor <= 13:
                    w.cursor = 14
                else if w.spaces[w.cursor] == -1:
                    if w.cursor == 8:
                        wasteland(w)
                    w.cursor = w.cursor+1
                else:
                    w.actor = w.spaces[w.cursor]
                    w.spaces[w.cursor] = -1
                    w.animals[w.actor].available = w.animals[w.actor].available+1
                    w.phase = 21
                    w.remaining = 0
                    w.target = -1
                    clear_moves(w)
                    if w.cursor >= 23 and w.cursor <= 28:
                        w.remaining = 30-w.cursor
                    again = false
        if w.phase == 40:
            let found = false
            let p = 0
            while p < 2:
                if w.animals[p].kind == 0:
                    let t = 0
                    while t < w.tiles.size():
                        if w.tiles[t].cubes[p] > 0 and matching(w,p,t) == 0:
                            found = true
                        t = t+1
                p = p+1
            if !found:
                extinct(w,-1)
                again = true
    if w.phase >= 10:
        w.survival = survival_holder(w)

fun has_card(World w, Int c) -> Bool:
    let i = 0
    while i < w.deck_size:
        if w.deck[i] == c:
            return true
        i = i+1
    return false

fun remaining_terrain(World w, Int terrain) -> Int:
    let n = 0
    let i = 0
    while i < 24:
        if extra_terrain(i) == terrain:
            n = n+1
        i = i+1
    i = 0
    while i < w.terrain_size:
        if w.terrain_deck[i] == terrain:
            n = n-1
        i = i+1
    return n

# ASSUMPTION: A6, pp4-6: step3 assign axial labels to the pictured hexes.
# The p5 board has radius-three hexes except the two north/south tips
# (q=0,r=+/-3). Labels only; retain the pictured boundary and shared corners.
fun vacant_hex(World w, Int q, Int r) -> Bool:
    if distance(0,0,q,r) > 3 or (q == 0 and abs_value(r) == 3):
        return false
    let adjacent_count = 0
    for t in w.tiles:
        let d = distance(q,r,t.q,t.r)
        if d == 0:
            return false
        if d == 1:
            adjacent_count = adjacent_count+1
    return adjacent_count > 0

fun terrain_cap(Int terrain) -> Int:
    if terrain == 0:
        return 1
    if terrain <= 2:
        return 2
    if terrain <= 5:
        return 3
    return 4

fun competition_terrain(Int slot, Int terrain) -> Bool:
    # p8: each space includes tundra plus the depicted consecutive pair:
    # jungle/wetland, wetland/desert, desert/forest, forest/savannah,
    # savannah/mountain, mountain/sea, sea/jungle.
    if terrain == 0:
        return true
    let index = slot-29
    if index == 0:
        return terrain == 4 or terrain == 6
    if index == 1:
        return terrain == 6 or terrain == 2
    if index == 2:
        return terrain == 2 or terrain == 3
    if index == 3:
        return terrain == 3 or terrain == 5
    if index == 4:
        return terrain == 5 or terrain == 1
    if index == 5:
        return terrain == 1 or terrain == 7
    return terrain == 7 or terrain == 4

fun route(World w, Int a, Int b, Int p) -> Bool:
    if adjacent(w,a,b):
        return true
    if w.animals[p].kind == 2 and a != b:
        let t = 0
        while t < w.tiles.size():
            if adjacent(w,a,t) and adjacent(w,t,b):
                return true
            t = t+1
    return false

fun ordered_player(World w, Int index) -> Int:
    if w.animals[0].kind < w.animals[1].kind:
        return index
    return 1-index

fun bag_total(World w) -> Int:
    let n = 0
    let e = 0
    while e < 6:
        n = n+w.bag[e]
        e = e+1
    return n

fun any_corner(World w, Bool aquatic) -> Bool:
    for t in w.tiles:
        if !aquatic or t.terrain >= 6:
            let k = 0
            while k < 6:
                let x = 2*t.q+t.r
                let y = 3*t.r
                if k == 0:
                    y = y-2
                if k == 1:
                    x = x+1
                    y = y-1
                if k == 2:
                    x = x+1
                    y = y+1
                if k == 3:
                    y = y+2
                if k == 4:
                    x = x-1
                    y = y+1
                if k == 5:
                    x = x-1
                    y = y-1
                if vacant_corner(w,x,y,-1):
                    return true
                k = k+1
    return false

fun card_can_finish(World w) -> Bool:
    let c = w.card
    let p = w.actor
    if c == 2 or c == 9 or c == 24:
        let t = 0
        while t < w.tiles.size():
            if w.moved[t] == 0:
                if c == 2 and w.tiles[t].cubes[0]+w.tiles[t].cubes[1] > CARD_AMOUNT:
                    return false
                if c == 9 and w.tiles[t].cubes[p] > 0 and w.animals[p].pool > 0:
                    return false
                if c == 24 and w.tiles[t].cubes[p] > 0 and w.tiles[t].cubes[1-p] > 0:
                    return false
            t = t+1
        return true
    if c == 6 or c == 15:
        if w.chooser >= 2:
            return true
        return false
    if c == 8:
        if w.card_stage >= CARD_AMOUNT or w.animals[p].pool == 0:
            return true
        for t in w.tiles:
            if t.cubes[1-p] > 0:
                return false
        return true
    if c == 19:
        let e = 0
        while e < 6:
            if added(w.animals[p],e) > 0:
                return w.card_stage == 1 or bag_total(w) == 0
            e = e+1
        return true
    if c == 14:
        let t = 0
        while t < w.tiles.size():
            if can_glaciate(w,t):
                return false
            t = t+1
        return true
    if c == 16:
        if w.animals[p].pawns >= 10:
            return true
        let s = 0
        while s < 41:
            if w.spaces[s] == -1:
                return false
            s = s+1
        return true
    if c == 18:
        if w.target == -1:
            return false
        return w.tiles[w.target].cubes[0]+w.tiles[w.target].cubes[1] == 0
    if c == 4 and w.target >= 0:
        if w.remaining > 0:
            return false
        let t = 0
        while t < w.tiles.size():
            if w.moved[t] == 0 and adjacent(w,t,w.target) and w.tiles[t].cubes[0]+w.tiles[t].cubes[1] > 0:
                return false
            t = t+1
        return true
    if c == 3 and w.target >= 0:
        if w.card_stage >= CARD_AMOUNT:
            return true
        for d in w.disks:
            if d.kind >= 0 and touches(w.tiles[w.target],d):
                return false
        return true
    if c == 11:
        return bag_total(w) == 0 or !any_corner(w,false)
    if c == 0:
        if w.card_stage == 0:
            return false
        if w.card_stage >= 2 or w.animals[p].pool == 0:
            return true
        for t in w.tiles:
            if t.terrain >= 6:
                return false
        return true
    return false

@classes
act play() -> Game:
    frm w : World
    while w.phase != 99:
        actions:
            act choose_animals(Int a, Int b) { w.phase == 0, a >= 0, a < 6, b >= 0, b < 6, a != b }
                w.animals[0].kind = a
                w.animals[1].kind = b
                if a > b:
                    w.initiative[0] = 0
                    w.initiative[1] = 1
                initial_earth(w)
                let t = 0
                while t < w.tiles.size():
                    w.tiles[t].marker = dominant(w,t)
                    t = t+1
                w.phase = 1
            # Chance actions enumerate every permutation/outcome rather than
            # encoding a deterministic substitute for shuffling/random draws.
            act shuffle_card(Int c) { w.phase == 1, c >= 0, c < 26, c != 13, !has_card(w,c) }
                w.deck[w.deck_size] = c
                w.deck_size = w.deck_size+1
                if w.deck_size == 25:
                    w.deck[25] = 13
                    w.deck_size = 26
                    let i = 0
                    while i < 5:
                        w.display[i] = w.deck[i]
                        i = i+1
                    w.phase = 2
            act shuffle_tile(Int terrain) { w.phase == 2, terrain >= 1, terrain <= 7, remaining_terrain(w,terrain) > 0 }
                w.terrain_deck[w.terrain_size] = terrain
                w.terrain_size = w.terrain_size+1
                if w.terrain_size == 24:
                    w.phase = 3
            # ASSUMPTION: A7, pp4,20: if a draw bag is exhausted, leave the
            # unfillable leaf squares vacant (step2, same as exhausted cards).
            act draw_element(Int e) { w.phase == 3, e >= 0, e < 6, w.bag[e] > 0 }
                w.leaves[w.draw_at] = e
                w.bag[e] = w.bag[e]-1
                w.draw_at = w.draw_at+1
                if w.draw_at == 12:
                    w.planner = w.initiative[0]
                    if w.animals[w.planner].available == 0:
                        w.planner = 1-w.planner
                    w.phase = 10
            act empty_bag() { w.phase == 3, w.bag[0]+w.bag[1]+w.bag[2]+w.bag[3]+w.bag[4]+w.bag[5] == 0 }
                w.draw_at = 12
                w.planner = w.initiative[0]
                if w.animals[w.planner].available == 0:
                    w.planner = 1-w.planner
                w.phase = 10
            act place(Int s) { w.phase == 10, s >= 0, s < 41, w.spaces[s] == -1, w.animals[w.planner].available > 0 }
                w.spaces[s] = w.planner
                w.animals[w.planner].available = w.animals[w.planner].available-1
                if w.animals[1-w.planner].available > 0:
                    w.planner = 1-w.planner
                if w.animals[0].available+w.animals[1].available == 0:
                    w.phase = 20
                    w.cursor = 0
            act claim(Int t) { w.phase >= 10, valid_tile(w,t), w.tiles[t].marker != dominant(w,t) }
                w.tiles[t].marker = dominant(w,t)
            act forfeit() { w.phase == 21 }
                if w.cursor == 8:
                    wasteland(w)
                next_execution(w)
            act initiative(Int s) { w.phase == 21, w.cursor == 0, s >= 0, s < 41, w.spaces[s] == -1 }
                if w.initiative[1] == w.actor:
                    w.initiative[0] = w.actor
                    w.initiative[1] = 1-w.actor
                # ASSUMPTION: A8, pp10,19: APs placed in a space whose
                # execution has passed wait until next turn; step3.
                w.spaces[s] = w.actor
                w.animals[w.actor].available = w.animals[w.actor].available-1
                next_execution(w)
            act adapt(Int leaf) { w.phase == 21, w.cursor >= 1, w.cursor <= 3, leaf >= 0, leaf < 4, w.leaves[leaf] >= 0, element_count(w.animals[w.actor]) < 6 }
                w.animals[w.actor].need[w.leaves[leaf]] = w.animals[w.actor].need[w.leaves[leaf]]+1
                take_leaf(w,leaf)
                next_execution(w)
            act regress(Int e, Bool protect) { w.phase == 22, e >= 0, e < 6, displayed(w,12,e), added(w.animals[w.chooser],e) > 0, (w.mask & (1 << e)) == 0, !protect or w.protected_count > 0 }
                if protect:
                    w.protected_count = w.protected_count-1
                else:
                    remove_added(w,w.chooser,e)
                w.mask = w.mask | (1 << e)
            act abundance(Int leaf, Int x, Int y) { w.phase == 21, w.cursor >= 6, w.cursor <= 7, leaf >= 4, leaf < 8, w.leaves[leaf] >= 0, vacant_corner(w,x,y,-1) }
                # put_disk takes from bag; this disk is already on the display.
                w.bag[w.leaves[leaf]] = w.bag[w.leaves[leaf]]+1
                put_disk(w,x,y,w.leaves[leaf])
                take_leaf(w,leaf)
                next_execution(w)
            act save_element(Int leaf) { w.phase == 21, w.cursor == 8, leaf >= 16, leaf < 20, w.leaves[leaf] >= 0 }
                w.bag[w.leaves[leaf]] = w.bag[w.leaves[leaf]]+1
                take_leaf(w,leaf)
                wasteland(w)
                next_execution(w)
            act deplete(Int d) { w.phase == 21, w.cursor == 9, d >= 0, d < w.disks.size(), w.disks[d].kind >= 0, displayed(w,20,w.disks[d].kind) }
                w.bag[w.disks[d].kind] = w.bag[w.disks[d].kind]+1
                w.disks[d].kind = -1
                next_execution(w)
            act glaciation(Int t) { w.phase == 21, w.cursor == 10, can_glaciate(w,t) }
                glaciate(w,w.actor,t)
                next_execution(w)
            act speciate_at(Int d) { w.phase == 21, w.cursor >= 14, w.cursor <= 19, w.target == -1, d >= 0, d < w.disks.size(), w.disks[d].kind == default_element(w.cursor-14) }
                # p8 element order at eyeballs: meat,sun,seed,water,grub,grass.
                w.target = d
            act speciate(Int t, Int n) { w.phase == 21, w.cursor >= 14, w.cursor <= 19, w.target >= 0, valid_tile(w,t), touches(w.tiles[t],w.disks[w.target]), n > 0, w.moved[t]+n <= terrain_cap(w.tiles[t].terrain), n <= w.animals[w.actor].pool }
                spawn(w,w.actor,t,n)
                w.moved[t] = w.moved[t]+n
            act insect(Int t) { w.phase == 24, t == -1 or (valid_tile(w,t) and w.animals[w.actor].pool > 0) }
                if t >= 0:
                    spawn(w,w.actor,t,1)
                # Enter first wanderlust space, without skipping it.
                w.cursor = 20
                w.phase = 20
                # process the slot explicitly; advance treats cursor20 as the
                # insect boundary, so use a separate dispatch below.
                if w.spaces[20] == -1:
                    w.cursor = 21
                else:
                    w.actor = w.spaces[20]
                    w.spaces[20] = -1
                    w.animals[w.actor].available = w.animals[w.actor].available+1
                    w.phase = 21
                    w.target = -1
                    clear_moves(w)
            act wanderlust(Int stack, Int q, Int r) { w.phase == 21, w.cursor >= 20, w.cursor <= 22, w.target == -1, stack >= 0, stack < 3, w.stack_used[stack] < 8, w.revealed[stack], vacant_hex(w,q,r), w.tiles.size() < 31 }
                let terrain = w.terrain_deck[stack*8+w.stack_used[stack]]
                w.stack_used[stack] = w.stack_used[stack]+1
                # ASSUMPTION: A9, pp14,20: newly uncovered tile is not
                # available until reset flips it; step3 track by used_terrain.
                w.revealed[stack] = false
                add_tile(w,q,r,terrain)
                w.target = w.tiles.size()-1
                let n = 0
                let t = 0
                while t < w.target:
                    if adjacent(w,t,w.target):
                        n = n+1
                    t = t+1
                w.animals[w.actor].vp = w.animals[w.actor].vp+bonus(n)
                w.card_stage = 0
                w.chooser = 0
                if w.animals[1].kind < w.animals[0].kind:
                    w.chooser = 1
                w.phase = 26
            act wander_element(Int leaf, Int x, Int y) { w.phase == 26, w.card_stage == 0, leaf >= 8, leaf < 12, w.leaves[leaf] >= 0, vacant_corner(w,x,y,w.target) }
                w.bag[w.leaves[leaf]] = w.bag[w.leaves[leaf]]+1
                put_disk(w,x,y,w.leaves[leaf])
                take_leaf(w,leaf)
                w.card_stage = 1
            act no_wander_element() { w.phase == 26, w.card_stage == 0 }
                w.card_stage = 1
            act wander_move(Int t, Int n) { w.phase == 26, w.card_stage == 1, valid_tile(w,t), adjacent(w,t,w.target), n > 0, n <= w.tiles[t].cubes[w.chooser] }
                w.tiles[t].cubes[w.chooser] = w.tiles[t].cubes[w.chooser]-n
                w.tiles[w.target].cubes[w.chooser] = w.tiles[w.target].cubes[w.chooser]+n
            act finish_wander_moves() { w.phase == 26, w.card_stage == 1 }
                let first = 0
                if w.animals[1].kind < w.animals[0].kind:
                    first = 1
                if w.chooser == first:
                    w.chooser = 1-first
                else:
                    next_execution(w)
            act migrate(Int a, Int b, Int n) { w.phase == 21, w.cursor >= 23, w.cursor <= 28, valid_tile(w,a), valid_tile(w,b), route(w,a,b,w.actor), n > 0, n <= w.remaining, n <= w.tiles[a].cubes[w.actor]-w.moved[a] }
                w.tiles[a].cubes[w.actor] = w.tiles[a].cubes[w.actor]-n
                w.tiles[b].cubes[w.actor] = w.tiles[b].cubes[w.actor]+n
                w.moved[b] = w.moved[b]+n
                w.remaining = w.remaining-n
            act arachnid(Int t) { w.phase == 25, t == -1 or (valid_tile(w,t) and w.tiles[t].cubes[w.actor] > 0 and w.tiles[t].cubes[1-w.actor] > 0) }
                if t >= 0:
                    kill(w,1-w.actor,t,1)
                w.cursor = 29
                w.phase = 20
                if w.spaces[29] == -1:
                    w.cursor = 30
                else:
                    w.actor = w.spaces[29]
                    w.spaces[29] = -1
                    w.animals[w.actor].available = w.animals[w.actor].available+1
                    w.phase = 21
                    clear_moves(w)
            act compete(Int t) { w.phase == 21, w.cursor >= 29, w.cursor <= 35, valid_tile(w,t), competition_terrain(w.cursor,w.tiles[t].terrain), w.used_terrain[w.tiles[t].terrain] == 0, w.tiles[t].cubes[w.actor] > 0, w.tiles[t].cubes[1-w.actor] > 0 }
                kill(w,1-w.actor,t,1)
                w.used_terrain[w.tiles[t].terrain] = 1
            act dominate(Int t) { w.phase == 21, w.cursor >= 36, w.cursor <= 40, valid_tile(w,t), !w.tiles[t].scored }
                score_tile(w,t)
                w.tiles[t].scored = true
                w.pending = t
                if w.tiles[t].marker >= 0:
                    w.actor = w.tiles[t].marker
                    w.phase = 27
                    let any_card = false
                    let i = 0
                    while i < 5:
                        if w.display[i] >= 0:
                            any_card = true
                        i = i+1
                    if !any_card:
                        next_execution(w)
                else:
                    next_execution(w)
            act select_card(Int slot) { w.phase == 27, slot >= 0, slot < 5, w.display[slot] >= 0 }
                let t = w.pending
                start_card(w,w.display[slot])
                w.pending = t
                w.display[slot] = -1
            act save_mammal(Int t) { w.phase == 40, t == -1 or (valid_tile(w,t) and ((w.animals[0].kind == 0 and w.tiles[t].cubes[0] > 0 and matching(w,0,t) == 0) or (w.animals[1].kind == 0 and w.tiles[t].cubes[1] > 0 and matching(w,1,t) == 0))) }
                extinct(w,t)
            act card_done() { w.phase == 30, card_can_finish(w) }
                finish_card(w)
            act card_target(Int t) { w.phase == 30, w.target == -1, valid_tile(w,t), w.card == 3 or w.card == 4 or w.card == 10 or w.card == 18 }
                w.target = t
                if w.card == 10:
                    w.animals[w.actor].vp = w.animals[w.actor].vp+w.tiles[t].cubes[0]+w.tiles[t].cubes[1]
                    finish_card(w)
                else if w.card == 4:
                    # ASSUMPTION: A10, p18 Catastrophe: step3 remove the
                    # placeholder amount centrally, then one on every adjacent
                    # occupied tile. Choices remain with the selecting player.
                    w.remaining = CARD_AMOUNT
                    if w.tiles[t].cubes[0]+w.tiles[t].cubes[1] < w.remaining:
                        w.remaining = w.tiles[t].cubes[0]+w.tiles[t].cubes[1]
            act card_kill(Int t, Int victim) { w.phase == 30, valid_tile(w,t), victim >= 0, victim < 2, w.tiles[t].cubes[victim] > 0, (w.card == 2 and w.moved[t] == 0 and w.tiles[t].cubes[0]+w.tiles[t].cubes[1] > CARD_AMOUNT) or (w.card == 4 and w.target >= 0 and ((t == w.target and w.remaining > 0) or (w.remaining == 0 and adjacent(w,t,w.target) and w.moved[t] == 0))) or (w.card == 24 and w.moved[t] == 0 and victim != w.actor and w.tiles[t].cubes[w.actor] > 0) }
                kill(w,victim,t,1)
                if w.card == 4 and t == w.target:
                    w.remaining = w.remaining-1
                else:
                    w.moved[t] = 1
            act blight(Int d) { w.phase == 30, w.card == 3, valid_tile(w,w.target), d >= 0, d < w.disks.size(), w.disks[d].kind >= 0, touches(w.tiles[w.target],w.disks[d]), w.card_stage < CARD_AMOUNT }
                w.bag[w.disks[d].kind] = w.bag[w.disks[d].kind]+1
                w.disks[d].kind = -1
                w.card_stage = w.card_stage+1
            act card_element(Int t, Int x, Int y, Int e) { w.phase == 30, w.card == 0 or w.card == 11, w.card_stage == 0, e >= 0, e < 6, w.bag[e] > 0, valid_tile(w,t), vacant_corner(w,x,y,t), w.card == 11 or w.tiles[t].terrain >= 6 }
                # ASSUMPTION: A11, p18 Aquatic and p19 Habitat: step2 use
                # Abundance's placement procedure. Aquatic's second part adds
                # CARD_AMOUNT species to any sea/wetland (step3).
                put_disk(w,x,y,e)
                w.card_stage = 1
                if w.card == 11:
                    finish_card(w)
            act aquatic_no_element() { w.phase == 30, w.card == 0, w.card_stage == 0, bag_total(w) == 0 or !any_corner(w,true) }
                w.card_stage = 1
            act aquatic_species(Int t) { w.phase == 30, w.card == 0, w.card_stage == 1, valid_tile(w,t), w.tiles[t].terrain >= 6, w.animals[w.actor].pool > 0 }
                spawn(w,w.actor,t,CARD_AMOUNT)
                w.card_stage = 2
            act evolve(Int t) { w.phase == 30, w.card == 8, valid_tile(w,t), w.card_stage < CARD_AMOUNT, w.animals[w.actor].pool > 0, w.tiles[t].cubes[1-w.actor] > 0 }
                kill(w,1-w.actor,t,1)
                spawn(w,w.actor,t,1)
                w.card_stage = w.card_stage+1
            act fecundity(Int t) { w.phase == 30, w.card == 9, valid_tile(w,t), w.moved[t] == 0, w.tiles[t].cubes[w.actor] > 0, w.animals[w.actor].pool > 0 }
                spawn(w,w.actor,t,1)
                w.moved[t] = 1
            act disease(Int e) { w.phase == 30, w.card == 6, w.chooser < 2, e >= 0, e < 6, added(w.animals[ordered_player(w,w.chooser)],e) > 0 }
                # ASSUMPTION: A12, p18 Disease: step3 remove CARD_AMOUNT
                # added elements per animal, in food chain order.
                remove_added(w,ordered_player(w,w.chooser),e)
                w.chooser = w.chooser+1
            act disease_unaffected() { w.phase == 30, w.card == 6, w.chooser < 2, element_count(w.animals[ordered_player(w,w.chooser)]) == 2 + int(w.animals[ordered_player(w,w.chooser)].kind == 3) }
                w.chooser = w.chooser+1
            act immigrant_element(Int e) { w.phase == 30, w.card == 15, w.chooser < 2, e >= 0, e < 6, added(w.animals[ordered_player(w,w.chooser)],e) > 0 }
                # ASSUMPTION: A13, p19 Immigrants: step3 first option loses
                # one added element; other option loses one own species.
                remove_added(w,ordered_player(w,w.chooser),e)
                w.chooser = w.chooser+1
            act immigrant_species(Int t) { w.phase == 30, w.card == 15, w.chooser < 2, valid_tile(w,t), w.tiles[t].cubes[ordered_player(w,w.chooser)] > 0 }
                kill(w,ordered_player(w,w.chooser),t,CARD_AMOUNT)
                w.chooser = w.chooser+1
            act immigrant_empty() { w.phase == 30, w.card == 15, w.chooser < 2, w.animals[ordered_player(w,w.chooser)].pool+w.animals[ordered_player(w,w.chooser)].dead == 54 }
                w.chooser = w.chooser+1
            act instinct(Int s) { w.phase == 30, w.card == 16, s >= 0, s < 41, w.spaces[s] == -1, w.animals[w.actor].pawns < 10 }
                # ASSUMPTION: A14, p19 Instinct: step2 draw an unused pawn
                # from the set-aside supply, as Omnivore/Intelligence do.
                add_pawn(w,w.actor)
                w.animals[w.actor].available = w.animals[w.actor].available-1
                w.spaces[s] = w.actor
                finish_card(w)
            act ice_sheet(Int t) { w.phase == 30, w.card == 14, can_glaciate(w,t) }
                glaciate(w,w.actor,t)
                finish_card(w)
            act exodus(Int p, Int t, Int n) { w.phase == 30, w.card == 18, valid_tile(w,w.target), p >= 0, p < 2, valid_tile(w,t), adjacent(w,w.target,t), n > 0, n <= w.tiles[w.target].cubes[p] }
                w.tiles[w.target].cubes[p] = w.tiles[w.target].cubes[p]-n
                w.tiles[t].cubes[p] = w.tiles[t].cubes[p]+n
            act metamorphosis(Int old, Int e) { w.phase == 30, w.card == 19, w.card_stage == 0, old >= 0, old < 6, e >= 0, e < 6, added(w.animals[w.actor],old) > 0, w.bag[e] > 0 }
                remove_added(w,w.actor,old)
                w.animals[w.actor].need[e] = w.animals[w.actor].need[e]+1
                w.bag[e] = w.bag[e]-1
                w.card_stage = 1
        advance(w)

# Reproducible legal setup for examples, unit tests and fuzzing. Each chance
# choice below is permitted by the bag and the two shuffled supplies.
fun prepare_game(Game g, Int a, Int b):
    g.choose_animals(a,b)
    let c = 0
    while c < 26:
        if c != 13:
            g.shuffle_card(c)
        c = c+1
    c = 0
    while c < 24:
        g.shuffle_tile(extra_terrain(c))
        c = c+1
    c = 0
    while c < 12:
        g.draw_element(3)
        c = c+1
