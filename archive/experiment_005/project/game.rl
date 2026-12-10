# Terra Mystica, standard main game, two players. Source: rulebook pp. 1-20.
# Factions: Auren, Witches, Alchemists, Darklings, Halflings, Cultists,
# Engineers, Dwarves, Mermaids, Swarmlings, Chaos Magicians, Giants, Fakirs, Nomads.
# Terrain: plains=0 swamp=1 lakes=2 forest=3 mountains=4 wasteland=5 desert=6 river=7.
# ASSUMPTION: rulebook p.17 versus pp.18-19, contradictory appendix numbers;
# follow the specific headings III=scoring and V=towns over the p.17 roadmap
# III=towns and V=scoring (specific-over-general contradiction rule).
# Buildings: empty=0 dwelling=1 trading house=2 temple=3 stronghold=4 sanctuary=5.

fun low(Int a, Int b) -> Int:
    if a < b:
        return a
    return b

fun high(Int a, Int b) -> Int:
    if a > b:
        return a
    return b

fun absolute(Int a) -> Int:
    if a < 0:
        return 0 - a
    return a

fun home(Int f) -> Int:
    if f < 2:
        return 3
    if f < 4:
        return 1
    if f < 6:
        return 0
    if f < 8:
        return 4
    if f < 10:
        return 2
    if f < 12:
        return 5
    return 6

# All placeholder data is defined here, independently of the transition code.
# PLACEHOLDER: rulebook pp.4-5, faction starting workers; procedure d3, 1/2/3
# across the missing entries in faction order. Illustrated entries stay fixed.
fun start_workers(Int f) -> Int:
    if f == 1 or f == 4 or f == 8:
        return 3
    if f == 13:
        return 2
    let index = f
    if f > 1:
        index = index - 1
    if f > 4:
        index = index - 1
    if f > 8:
        index = index - 1
    return index % 3 + 1

# PLACEHOLDER: rulebook pp.4-5, starting coins and priests, d3 independent
# cycles 1/2/3, skipping the four illustrated factions (15 coins, 0 priests).
fun missing_start(Int f) -> Int:
    if f == 1 or f == 4 or f == 8 or f == 13:
        return 0
    return start_workers(f)

fun start_coins(Int f) -> Int:
    if missing_start(f) == 0:
        return 15
    return missing_start(f)

# PLACEHOLDER: rulebook p.5, Bowl I distribution, d3 cycle 0..12 for
# the 13 missing factions; d2 Bowl II=12-I. Witches explicitly 5/7.
fun start_bowl(Int f) -> Int:
    if f == 1:
        return 5
    if f > 1:
        return f - 1
    return 0

# PLACEHOLDER: rulebook pp.4-5, missing initial cult levels, d3 cycle 0..10
# across faction then Fire/Water/Earth/Air; d6 caps at 9 without a key.
# Illustrated Witches, Nomads, Halflings and Mermaids are fixed and skipped.
fun start_cult(Int f, Int c) -> Int:
    if f == 1:
        if c == 3:
            return 2
        return 0
    if f == 4:
        if c == 2 or c == 3:
            return 1
        return 0
    if f == 8:
        if c == 1:
            return 2
        return 0
    if f == 13:
        if c == 0 or c == 2:
            return 1
        return 0
    let index = f
    if f > 1:
        index = index - 1
    if f > 4:
        index = index - 1
    if f > 8:
        index = index - 1
    return low((index * 4 + c) % 11, 9)

# PLACEHOLDER: rulebook pp.8,11 and faction boards illustrated pp.3-5.
# Missing income fields cycle 1/2/3 over faction then left-to-right slots (d3).
# Each track is its own set. Base worker income is the first slot.
# Witches' illustrated track is fixed: 1 base, seven 1s then 0; TP coins
# 2/2/2/2 and power 1/1/2/2; temples 1/1/1; SH 2 power; sanctuary 1 priest.
fun track_income(Int f, Int track, Int slot) -> Int:
    if f == 1:
        if track == 0:
            if slot == 8:
                return 0
            return 1
        if track == 1:
            return 2
        if track == 2:
            if slot < 2:
                return 1
            return 2
        if track == 4:
            return 2
        return 1
    if track == 6:
        return slot % 3 + 1
    let width = 1
    if track == 0:
        width = 9
    if track == 1 or track == 2:
        width = 4
    if track == 3:
        width = 3
    if track == 5 and (f == 3 or f == 9):
        return 2
    if track == 4:
        if f == 2:
            return 6
        if f == 10:
            return 2
        if f == 12:
            return 1
    let index = 0
    let i = 0
    while i < f:
        let fixed = i == 1
        if track == 5 and (i == 3 or i == 9):
            fixed = true
        if track == 4 and (i == 2 or i == 10 or i == 12):
            fixed = true
        if !fixed:
            index = index + width
        i = i + 1
    return (index + slot) % 3 + 1

# PLACEHOLDER: rulebook p.12, SH/sanctuary costs, d3 independent 1/2/3
# cycles over faction then SH/sanctuary. Witches' illustrated 4 workers/6 coins
# for both sacred/stronghold endpoints remain fixed (p.3).
fun large_cost(Int f, Int building, Bool coins) -> Int:
    if f == 1:
        if coins:
            return 6
        return 4
    let index = f
    if f > 1:
        index = index - 1
    return (index * 2 + building - 4) % 3 + 1

# PLACEHOLDER: rulebook pp.11-12, Engineers and Swarmlings TP/temple
# costs, d3 cycle 1/2/3 for each field. d6 makes Swarmlings workers 3/3,
# coins 7/6 (strictly above normal 2 workers and 6/5 coins).
fun upgrade_workers(Int f, Int building) -> Int:
    if building >= 4:
        return large_cost(f, building, false)
    if f == 6:
        return building - 1
    if f == 9:
        return 3
    return 2

fun upgrade_coins(Int f, Int building, Bool neighbour) -> Int:
    if building >= 4:
        return large_cost(f, building, true)
    let result = 5
    if building == 2:
        result = 6
    if f == 6:
        result = building - 1
    if f == 9:
        result = 9 - building
    # ASSUMPTION: p.11, faction TP price and neighbour reduction interaction;
    # step 2 reuse the normal half-price procedure, rounding down.
    if building == 2 and neighbour:
        result = result / 2
    return result

# PLACEHOLDER: rulebook p.11 Halflings exchange-upgrade coin price,
# d4 gives 1 (also satisfies the stated less-than-5 constraint).
fun exchange_coins(Int f) -> Int:
    if f == 4:
        return 1
    return 5

# PLACEHOLDER: rulebook pp.4,11 Shipping endpoints/rewards for boards not
# illustrated, d3 cycle 1/2/3 for max level, constrained to >=starting level.
# d3 reward cycle 1/2/3, except Auren's stated first reward 3.
fun shipping_max(Int f) -> Int:
    if f == 7 or f == 12:
        return 0
    if f == 1:
        return 3
    let index = f
    if f > 1:
        index = index - 1
    if f > 7:
        index = index - 1
    if f > 12:
        index = index - 1
    let value = index % 3 + 1
    # PLACEHOLDER: p.20 Mermaids must be able to advance once from starting
    # Shipping 1 when building their SH; d6 changes their endpoint 1 to 2.
    if f == 8:
        value = high(value, 2)
    return value

fun shipping_reward(Int f, Int level) -> Int:
    if f == 1:
        return level + 1
    if f == 0 and level == 1:
        return 3
    let index = 0
    let i = 0
    while i < f:
        if i != 1:
            index = index + shipping_max(i)
            if i == 0:
                index = index - 1
        i = i + 1
    if f == 0:
        index = index - 1
    return (index + level - 1) % 3 + 1

# PLACEHOLDER: rulebook pp.3,10, 56 double-sided terrain tiles. Seven
# illustrated front faces are stated. d3 fills all other faces in tile/side
# order with plains/swamp/lakes/forest/mountains/wasteland/desert (0..6).
fun tile_face(Int tile, Int side) -> Int:
    if tile < 7:
        if side == 1:
            return tile
        if tile == 0:
            return 3
        if tile == 1:
            return 2
        if tile == 2:
            return 4
        if tile == 3:
            return 1
        if tile == 4:
            return 5
        if tile == 5:
            return 6
        return 0
    return ((tile-7)*2 + side) % 7

fun capacity(Int building) -> Int:
    if building == 1:
        return 8
    if building == 2:
        return 4
    if building == 3:
        return 3
    return 1

fun strength(Int building) -> Int:
    if building == 1:
        return 1
    if building == 2 or building == 3:
        return 2
    if building >= 4:
        return 3
    return 0

fun valid_cell(Int c) -> Bool:
    return c >= 0 and c < 113

# Map transcribed from rulebook p.5, nine staggered rows, 13/12 cells.
fun row(Int c) -> Int:
    let r = (c / 25) * 2
    if c % 25 >= 13:
        r = r + 1
    return r

fun column(Int c) -> Int:
    if c % 25 < 13:
        return c % 25
    return c % 25 - 13

fun distance(Int a, Int b) -> Int:
    let ar = row(a)
    let br = row(b)
    let aq = column(a) - ar / 2
    let bq = column(b) - br / 2
    return (absolute(aq - bq) + absolute(ar - br) + absolute(aq + ar - bq - br)) / 2

fun wheel(Int terrain) -> Int:
    if terrain < 3:
        return terrain + 4
    return terrain - 3

fun spade_cost(Int faction, Int before, Int after) -> Int:
    if before == after:
        return 0
    if faction == 11:
        return 2
    let d = absolute(wheel(before) - wheel(after))
    return low(d, 7 - d)

cls Player:
    Int faction
    Int workers
    Int coins
    Int priests
    Int committed
    Int bowl1
    Int bowl2
    Int bowl3
    Int vp
    Int shipping
    Int exchange
    Int[4] cult
    Int keys
    Int[6] buildings
    Bool[12] favors
    Int bonus
    Bool passed
    Bool special_used
    Bool favor_used
    Bool bonus_used
    Int bridges
    Int area

    fun init():
        self.faction = -1
        self.bonus = -1
        self.vp = 20
        self.exchange = 3
        self.keys = 0
        self.workers = 0
        self.coins = 0
        self.priests = 0
        self.committed = 0
        self.bowl1 = 0
        self.bowl2 = 0
        self.bowl3 = 0
        self.shipping = 0
        self.bridges = 0
        self.area = 0
        self.passed = false
        self.special_used = false
        self.favor_used = false
        self.bonus_used = false
        let i = 0
        while i < 12:
            self.favors[i] = false
            i = i + 1
        i = 0
        while i < 6:
            self.buildings[i] = 0
            i = i + 1
        i = 0
        while i < 4:
            self.cult[i] = 0
            i = i + 1

    fun gain(Int n):
        let i = 0
        while i < n:
            if self.bowl1 > 0:
                self.bowl1 = self.bowl1 - 1
                self.bowl2 = self.bowl2 + 1
            else if self.bowl2 > 0:
                self.bowl2 = self.bowl2 - 1
                self.bowl3 = self.bowl3 + 1
            i = i + 1

    fun priest(Int n):
        self.priests = low(7 - self.committed, self.priests + n)

    fun spend(Int n):
        self.bowl3 = self.bowl3 - n
        self.bowl1 = self.bowl1 + n

    fun configure(Int f):
        self.faction = f
        self.workers = start_workers(f)
        self.coins = start_coins(f)
        self.priests = missing_start(f)
        self.bowl1 = start_bowl(f)
        self.bowl2 = 12 - self.bowl1
        if f == 8:
            self.shipping = 1
        # ASSUMPTION: rulebook p.5, starting cults precede distribution of
        # Power tokens; step 3 initialize the markers without pre-setup Power.
        let c = 0
        while c < 4:
            self.cult[c] = start_cult(f, c)
            c = c + 1

cls State:
    Player[2] players
    Int[113] terrain
    Int[113] printed_terrain
    Int[113] tile_at
    Int tile_due
    Int[113] owner
    Int[113] building
    Bool[113] town_member
    Bool[113] town_river
    Int[6] bridge_a
    Int[6] bridge_b
    Int[6] bridge_owner
    Int[6] scoring
    Int[9] bonus_owner
    Int[9] bonus_coins
    Int[12] favor_supply
    Int[5] town_supply
    Int[16] orders
    Bool[6] power_used
    Int stage
    Int index
    Int round
    Int current
    Int starter
    Int next_starter
    Int actions_left
    Int leech
    Int favors_due
    Int cult_due
    Int ordination
    Int free_spades
    Int spade_mode
    Bool spade_first
    Bool spade_build
    Int cleanup_player
    Int cleanup_done
    Int winner

    fun init():
        self.players[0].init()
        self.players[1].init()
        self.tile_due = -1
        self.stage = 0
        self.index = 0
        self.round = 0
        self.current = 0
        self.starter = 0
        self.next_starter = -1
        self.actions_left = 1
        self.leech = 0
        self.favors_due = 0
        self.cult_due = 0
        self.ordination = 0
        self.free_spades = 0
        self.spade_mode = 0
        self.spade_first = true
        self.spade_build = false
        self.cleanup_player = 0
        self.cleanup_done = 0
        self.winner = -1
        let i = 0
        while i < 113:
            self.tile_at[i] = -1
            self.owner[i] = -1
            self.building[i] = 0
            self.town_member[i] = false
            self.town_river[i] = false
            i = i + 1
        i = 0
        while i < 6:
            self.bridge_a[i] = -1
            self.bridge_b[i] = -1
            self.bridge_owner[i] = -1
            self.scoring[i] = -1
            self.power_used[i] = false
            i = i + 1
        i = 0
        while i < 9:
            self.bonus_owner[i] = -2
            self.bonus_coins[i] = 0
            i = i + 1
        i = 0
        while i < 12:
            self.favor_supply[i] = 3
            if i < 4:
                self.favor_supply[i] = 1
            i = i + 1
        i = 0
        while i < 5:
            self.town_supply[i] = 2
            i = i + 1
        i = 0
        while i < 16:
            self.orders[i] = -1
            i = i + 1
        self.terrain[0] = 0
        self.terrain[1] = 4
        self.terrain[2] = 3
        self.terrain[3] = 2
        self.terrain[4] = 6
        self.terrain[5] = 5
        self.terrain[6] = 0
        self.terrain[7] = 1
        self.terrain[8] = 5
        self.terrain[9] = 3
        self.terrain[10] = 2
        self.terrain[11] = 5
        self.terrain[12] = 1
        self.terrain[13] = 6
        self.terrain[14] = 7
        self.terrain[15] = 7
        self.terrain[16] = 0
        self.terrain[17] = 1
        self.terrain[18] = 7
        self.terrain[19] = 7
        self.terrain[20] = 6
        self.terrain[21] = 1
        self.terrain[22] = 7
        self.terrain[23] = 7
        self.terrain[24] = 6
        self.terrain[25] = 7
        self.terrain[26] = 7
        self.terrain[27] = 1
        self.terrain[28] = 7
        self.terrain[29] = 4
        self.terrain[30] = 7
        self.terrain[31] = 3
        self.terrain[32] = 7
        self.terrain[33] = 3
        self.terrain[34] = 7
        self.terrain[35] = 4
        self.terrain[36] = 7
        self.terrain[37] = 7
        self.terrain[38] = 3
        self.terrain[39] = 2
        self.terrain[40] = 6
        self.terrain[41] = 7
        self.terrain[42] = 7
        self.terrain[43] = 5
        self.terrain[44] = 2
        self.terrain[45] = 7
        self.terrain[46] = 5
        self.terrain[47] = 7
        self.terrain[48] = 5
        self.terrain[49] = 0
        self.terrain[50] = 1
        self.terrain[51] = 0
        self.terrain[52] = 5
        self.terrain[53] = 2
        self.terrain[54] = 1
        self.terrain[55] = 0
        self.terrain[56] = 4
        self.terrain[57] = 6
        self.terrain[58] = 7
        self.terrain[59] = 7
        self.terrain[60] = 3
        self.terrain[61] = 1
        self.terrain[62] = 2
        self.terrain[63] = 4
        self.terrain[64] = 3
        self.terrain[65] = 7
        self.terrain[66] = 7
        self.terrain[67] = 6
        self.terrain[68] = 3
        self.terrain[69] = 7
        self.terrain[70] = 7
        self.terrain[71] = 7
        self.terrain[72] = 0
        self.terrain[73] = 4
        self.terrain[74] = 0
        self.terrain[75] = 7
        self.terrain[76] = 7
        self.terrain[77] = 7
        self.terrain[78] = 4
        self.terrain[79] = 7
        self.terrain[80] = 5
        self.terrain[81] = 7
        self.terrain[82] = 3
        self.terrain[83] = 7
        self.terrain[84] = 6
        self.terrain[85] = 1
        self.terrain[86] = 2
        self.terrain[87] = 6
        self.terrain[88] = 6
        self.terrain[89] = 2
        self.terrain[90] = 0
        self.terrain[91] = 7
        self.terrain[92] = 7
        self.terrain[93] = 7
        self.terrain[94] = 2
        self.terrain[95] = 1
        self.terrain[96] = 7
        self.terrain[97] = 4
        self.terrain[98] = 0
        self.terrain[99] = 4
        self.terrain[100] = 5
        self.terrain[101] = 1
        self.terrain[102] = 4
        self.terrain[103] = 2
        self.terrain[104] = 5
        self.terrain[105] = 3
        self.terrain[106] = 6
        self.terrain[107] = 0
        self.terrain[108] = 4
        self.terrain[109] = 7
        self.terrain[110] = 2
        self.terrain[111] = 3
        self.terrain[112] = 5

        i = 0
        while i < 113:
            self.printed_terrain[i] = self.terrain[i]
            i = i + 1

    fun tile_free(Int tile, Int cell) -> Bool:
        let i = 0
        while i < 113:
            if self.tile_at[i] == tile and i != cell:
                return false
            i = i + 1
        return true

    fun tile_possible(Int cell, Int target) -> Bool:
        if self.printed_terrain[cell] == target:
            return true
        let t = 0
        while t < 56:
            if tile_face(t, 0) == target or tile_face(t, 1) == target:
                if self.tile_free(t, cell):
                    return true
            t = t + 1
        return false

    fun place_terrain(Int cell, Int target):
        # ASSUMPTION: rulebook pp.10-11, replacement of terrain overlays,
        # step 2 reuse structure replacement: return the old tile to supply.
        # When the printed terrain is restored, its overlay is unnecessary.
        self.tile_at[cell] = -1
        self.terrain[cell] = target
        if self.printed_terrain[cell] != target:
            self.tile_due = cell

    fun direct(Int a, Int b) -> Bool:
        if distance(a, b) == 1:
            return true
        let i = 0
        while i < 6:
            if (self.bridge_a[i] == a and self.bridge_b[i] == b) or (self.bridge_a[i] == b and self.bridge_b[i] == a):
                return true
            i = i + 1
        return false

    fun shipping(Int p, Bool final) -> Int:
        if self.players[p].faction == 7 or self.players[p].faction == 12:
            return 0
        let n = self.players[p].shipping
        if !final and self.players[p].bonus == 3:
            n = n + 1
        return n

    fun reachable(Int p, Int start, Int end, Bool final) -> Bool:
        if self.direct(start, end):
            return true
        let f = self.players[p].faction
        if f == 7 or f == 12:
            let span = 2
            if f == 12 and self.players[p].buildings[4] > 0:
                span = 3
            return distance(start, end) <= span
        let ship = self.shipping(p, final)
        if ship == 0 or distance(start, end) > ship + 1:
            return false
        let dist : Int[113]
        let queue : Int[113]
        let i = 0
        while i < 113:
            dist[i] = -1
            i = i + 1
        let head = 0
        let tail = 1
        queue[0] = start
        dist[start] = 0
        while head < tail:
            let a = queue[head]
            head = head + 1
            i = 0
            while i < 113:
                if distance(a, i) == 1:
                    if i == end and dist[a] > 0:
                        return true
                    if self.terrain[i] == 7 and dist[i] == -1 and dist[a] < ship:
                        dist[i] = dist[a] + 1
                        queue[tail] = i
                        tail = tail + 1
                i = i + 1
        return false

    fun adjacent_to_player(Int p, Int c, Bool direct_only) -> Bool:
        let i = 0
        while i < 113:
            if self.owner[i] == p:
                if direct_only:
                    if self.direct(i, c):
                        return true
                else:
                    if self.reachable(p, i, c, false):
                        return true
            i = i + 1
        return false

    fun edge_to_player(Int p, Int c) -> Bool:
        let i = 0
        while i < 113:
            if self.owner[i] == p and distance(i, c) == 1:
                return true
            i = i + 1
        return false

    fun travel_needed(Int p, Int c) -> Bool:
        let f = self.players[p].faction
        return (f == 7 or f == 12) and !self.adjacent_to_player(p, c, true)

    fun flight_source(Int p, Int c) -> Bool:
        let f = self.players[p].faction
        if f != 7 and f != 12:
            return false
        let span = 2
        if f == 12 and self.players[p].buildings[4] > 0:
            span = 3
        let i = 0
        while i < 113:
            if self.owner[i] == p and distance(i, c) >= 2 and distance(i, c) <= span:
                return true
            i = i + 1
        return false

    fun pay_travel(Int p, Int c, Bool force):
        if force or self.travel_needed(p, c):
            if self.players[p].faction == 7:
                let cost = 2
                if self.players[p].buildings[4] > 0:
                    cost = 1
                self.players[p].workers = self.players[p].workers - cost
            else:
                self.players[p].priests = self.players[p].priests - 1
            self.players[p].vp = self.players[p].vp + 4

    fun advance(Int p, Int cult, Int n):
        let before = self.players[p].cult[cult]
        let after = low(10, before + n)
        if after == 10:
            let used = 0
            let i = 0
            while i < 4:
                if self.players[p].cult[i] == 10:
                    used = used + 1
                i = i + 1
            if self.players[1-p].cult[cult] == 10 or (before < 10 and used >= self.players[p].keys):
                after = 9
        self.players[p].cult[cult] = after
        let power = 0
        if before < 3 and after >= 3:
            power = power + 1
        if before < 5 and after >= 5:
            power = power + 2
        if before < 7 and after >= 7:
            power = power + 2
        if before < 10 and after >= 10:
            power = power + 3
        self.players[p].gain(power)

    fun income(Int p):
        let f = self.players[p].faction
        self.players[p].workers = self.players[p].workers + track_income(f, 0, 0)
        let i = 0
        while i < self.players[p].buildings[1]:
            self.players[p].workers = self.players[p].workers + track_income(f, 0, i + 1)
            i = i + 1
        i = 0
        while i < self.players[p].buildings[2]:
            self.players[p].coins = self.players[p].coins + track_income(f, 1, i)
            self.players[p].gain(track_income(f, 2, i))
            i = i + 1
        i = 0
        while i < self.players[p].buildings[3]:
            self.players[p].priest(track_income(f, 3, i))
            if f == 6:
                self.players[p].gain(track_income(f, 6, i))
            i = i + 1
        if self.players[p].buildings[5] > 0:
            self.players[p].priest(track_income(f, 5, 0))
        if self.players[p].buildings[4] > 0:
            let n = track_income(f, 4, 0)
            if f == 2:
                self.players[p].coins = self.players[p].coins + n
            else if f == 10:
                self.players[p].workers = self.players[p].workers + n
            else if f == 12:
                self.players[p].priest(n)
            else:
                self.players[p].gain(n)
        let b = self.players[p].bonus
        if b == 0:
            self.players[p].priest(1)
        if b == 1:
            self.players[p].workers = self.players[p].workers + 1
            self.players[p].gain(3)
        if b == 2:
            self.players[p].coins = self.players[p].coins + 6
        if b == 3:
            self.players[p].gain(3)
        if b == 4 or b == 6:
            self.players[p].coins = self.players[p].coins + 2
        if b == 5:
            self.players[p].coins = self.players[p].coins + 4
        if b == 7:
            self.players[p].workers = self.players[p].workers + 1
        if b == 8:
            self.players[p].workers = self.players[p].workers + 2
        if self.players[p].favors[6]:
            self.players[p].gain(4)
        if self.players[p].favors[7]:
            self.players[p].gain(1)
            self.players[p].workers = self.players[p].workers + 1
        if self.players[p].favors[8]:
            self.players[p].coins = self.players[p].coins + 3

    fun begin_round():
        self.round = self.round + 1
        self.stage = 6
        self.current = self.starter
        self.actions_left = 1
        self.next_starter = -1
        let p = 0
        while p < 2:
            self.players[p].passed = false
            self.players[p].special_used = false
            self.players[p].favor_used = false
            self.players[p].bonus_used = false
            self.income(p)
            p = p + 1
        let i = 0
        while i < 6:
            self.power_used[i] = false
            i = i + 1

    fun score_build(Int p, Int c, Int target):
        let old = self.building[c]
        if old > 0:
            self.players[p].buildings[old] = self.players[p].buildings[old] - 1
        self.players[p].buildings[target] = self.players[p].buildings[target] + 1
        self.owner[c] = p
        self.building[c] = target
        let tile = self.scoring[self.round-1]
        if target == 1:
            if tile == 0 or tile == 1:
                self.players[p].vp = self.players[p].vp + 2
            if self.players[p].favors[11]:
                self.players[p].vp = self.players[p].vp + 2
        if target == 2:
            if tile == 2 or tile == 3:
                self.players[p].vp = self.players[p].vp + 3
            if self.players[p].favors[9]:
                self.players[p].vp = self.players[p].vp + 3
        if target >= 4 and (tile == 4 or tile == 5):
            self.players[p].vp = self.players[p].vp + 5
        if target == 3 or target == 5:
            self.favors_due = self.favors_due + 1
            if self.players[p].faction == 10:
                self.favors_due = self.favors_due + 1
        self.leech = 0
        let i = 0
        while i < 113:
            if self.owner[i] == 1-p and self.direct(i, c):
                self.leech = self.leech + strength(self.building[i])
            i = i + 1
        # No offer is possible when all Power is in III.
        self.leech = low(self.leech, 2*self.players[1-p].bowl1 + self.players[1-p].bowl2)
        self.leech = low(self.leech, self.players[1-p].vp + 1)
        if target == 4:
            let f = self.players[p].faction
            if f == 0:
                self.favors_due = self.favors_due + 1
            if f == 2:
                self.players[p].gain(12)
            if f == 3:
                self.ordination = low(3, low(self.players[p].workers, 7-self.players[p].committed-self.players[p].priests))
            if f == 4:
                self.add_spades(p, 3, 2)
            if f == 5:
                self.players[p].vp = self.players[p].vp + 7
            if f == 8:
                # ASSUMPTION: p.20 automatic Mermaids advancement at endpoint;
                # step 3 stop at the existing endpoint, without creating a level.
                if self.players[p].shipping < shipping_max(f):
                    self.players[p].shipping = self.players[p].shipping + 1
                    self.players[p].vp = self.players[p].vp + shipping_reward(f, self.players[p].shipping)

    fun add_spades(Int p, Int n, Int mode):
        self.free_spades = n
        self.spade_mode = mode
        self.spade_first = true
        self.spade_build = false
        if self.players[p].faction == 4:
            self.players[p].vp = self.players[p].vp + n
        if self.players[p].faction == 2 and self.players[p].buildings[4] > 0:
            self.players[p].gain(2*n)
        if self.players[p].faction == 11 and mode == 1 and n == 1:
            self.free_spades = 0

    fun group(Int p, Int start, Int mode, Int river) -> Group:
        let g : Group
        g.seen[start] = true
        let queue : Int[113]
        queue[0] = start
        let head = 0
        let tail = 1
        while head < tail:
            let c = queue[head]
            head = head + 1
            g.count = g.count + 1
            g.power = g.power + strength(self.building[c])
            if self.building[c] == 5:
                g.sanctuary = true
            if self.town_member[c]:
                g.existing = true
            let i = 0
            while i < 113:
                if !g.seen[i] and self.owner[i] == p:
                    let link = self.direct(c, i)
                    if mode == 1:
                        link = self.reachable(p, c, i, true)
                    if mode == 0 and !link and self.players[p].faction == 8:
                        let water = 0
                        while water < 113:
                            if self.town_river[water] and distance(c, water) == 1 and distance(i, water) == 1:
                                link = true
                            water = water + 1
                    if river >= 0:
                        if distance(c, river) == 1 and distance(i, river) == 1:
                            link = true
                    if link:
                        g.seen[i] = true
                        queue[tail] = i
                        tail = tail + 1
                i = i + 1
        return g

    fun town_qualifies(Int p, Int c, Int river) -> Bool:
        if !valid_cell(c):
            return false
        if self.owner[c] != p:
            return false
        if river != -1:
            if !valid_cell(river):
                return false
            if self.players[p].faction != 8 or self.terrain[river] != 7:
                return false
        let g = self.group(p, c, 0, river)
        let threshold = 7
        if self.players[p].favors[4]:
            threshold = 6
        return !g.existing and g.power >= threshold and (g.count >= 4 or (g.count >= 3 and g.sanctuary))

    fun needs_town(Int p) -> Bool:
        let remaining = 0
        let i = 0
        while i < 5:
            remaining = remaining + self.town_supply[i]
            i = i + 1
        if remaining == 0:
            return false
        i = 0
        while i < 113:
            if self.owner[i] == p and !self.town_member[i]:
                if self.town_qualifies(p, i, -1):
                    return true
            i = i + 1
        return false

    fun extend_towns():
        let p = 0
        while p < 2:
            let i = 0
            while i < 113:
                if self.owner[i] == p and self.town_member[i]:
                    let g = self.group(p, i, 0, -1)
                    let j = 0
                    while j < 113:
                        if g.seen[j]:
                            self.town_member[j] = true
                        j = j + 1
                i = i + 1
            p = p + 1

    fun pending() -> Bool:
        return self.tile_due >= 0 or self.leech > 0 or self.favors_due > 0 or self.cult_due > 0 or self.ordination > 0 or self.free_spades > 0

    fun active() -> Bool:
        return self.stage == 6 and !self.pending() and !self.needs_town(self.current) and !self.needs_town(1-self.current)

    fun placement_player(Int n) -> Int:
        let order : Int[6]
        let count = 0
        let p = 0
        while p < 2:
            if self.players[p].faction != 10:
                order[count] = p
                count = count + 1
            p = p + 1
        p = 1
        while p >= 0:
            if self.players[p].faction != 10:
                order[count] = p
                count = count + 1
            p = p - 1
        p = 0
        while p < 2:
            if self.players[p].faction == 13:
                order[count] = p
                count = count + 1
            p = p + 1
        p = 0
        while p < 2:
            if self.players[p].faction == 10:
                order[count] = p
                count = count + 1
            p = p + 1
        if n >= count:
            return -1
        return order[n]

    fun setup_legal(Int choice) -> Bool:
        if self.stage == 0:
            if choice < 0 or choice >= 8:
                return false
            if choice == 6 and self.index < 2:
                return false
            let i = 0
            while i < 6:
                if self.scoring[i] == choice:
                    return false
                i = i + 1
            return true
        if self.stage == 1:
            if choice < 0 or choice >= 9:
                return false
            return self.bonus_owner[choice] == -2
        if self.stage == 2:
            if choice < 0 or choice >= 14:
                return false
            return self.index == 0 or choice / 2 != self.players[0].faction / 2
        if self.stage == 3:
            if !valid_cell(choice):
                return false
            return self.owner[choice] == -1 and self.terrain[choice] == home(self.players[self.current].faction)
        if self.stage == 4:
            if choice < 0 or choice >= 9:
                return false
            return self.bonus_owner[choice] == -1
        return false

    fun setup(Int choice):
        if self.stage == 0:
            self.scoring[5-self.index] = choice
            self.index = self.index + 1
            if self.index == 6:
                self.stage = 1
                self.index = 0
        else if self.stage == 1:
            self.bonus_owner[choice] = -1
            self.index = self.index + 1
            if self.index == 5:
                self.stage = 2
                self.index = 0
        else if self.stage == 2:
            self.players[self.index].configure(choice)
            self.index = self.index + 1
            if self.index == 2:
                self.stage = 3
                self.index = 0
                self.current = self.placement_player(0)
        else if self.stage == 3:
            self.owner[choice] = self.current
            self.building[choice] = 1
            self.players[self.current].buildings[1] = self.players[self.current].buildings[1] + 1
            self.index = self.index + 1
            self.current = self.placement_player(self.index)
            if self.current == -1:
                self.stage = 4
                self.current = 1
                self.index = 0
        else if self.stage == 4:
            self.players[self.current].bonus = choice
            self.bonus_owner[choice] = self.current
            self.current = self.current - 1
            self.index = self.index + 1
            if self.current == -1:
                let i = 0
                while i < 9:
                    if self.bonus_owner[i] == -1:
                        self.bonus_coins[i] = 1
                    i = i + 1
                self.begin_round()

    fun power_payable(Int cost, Int sacrifice) -> Bool:
        let p = self.current
        if sacrifice < 0 or sacrifice > 6:
            return false
        if self.players[p].bowl3 >= cost:
            return sacrifice == 0
        return sacrifice == cost - self.players[p].bowl3 and self.players[p].bowl2 >= sacrifice * 2

    fun pay_power(Int cost, Int sacrifice):
        let p = self.current
        self.players[p].bowl2 = self.players[p].bowl2 - sacrifice * 2
        self.players[p].bowl3 = self.players[p].bowl3 + sacrifice
        self.players[p].spend(cost)

    fun conversion_legal(Int kind, Int sacrifice) -> Bool:
        if self.stage != 6 or self.players[self.current].passed:
            return false
        let p = self.current
        if kind == 0:
            return self.players[p].priests + self.players[p].committed < 7 and self.power_payable(5, sacrifice)
        if kind == 1:
            return self.power_payable(3, sacrifice)
        if kind == 2:
            return self.power_payable(1, sacrifice)
        if sacrifice != 0:
            return false
        if kind == 3:
            return self.players[p].priests > 0
        if kind == 4:
            return self.players[p].workers > 0
        # ASSUMPTION: rulebook pp.13,20, "anytime" Alchemist exchanges;
        # step 2 reuse the general conversion window during one's own turn.
        if self.players[p].faction == 2:
            if kind == 5:
                return self.players[p].vp > 0
            if kind == 6:
                return self.players[p].coins >= 2
        return false

    fun convert(Int kind, Int sacrifice):
        let p = self.current
        if kind == 0:
            self.pay_power(5, sacrifice)
            self.players[p].priest(1)
        if kind == 1:
            self.pay_power(3, sacrifice)
            self.players[p].workers = self.players[p].workers + 1
        if kind == 2:
            self.pay_power(1, sacrifice)
            self.players[p].coins = self.players[p].coins + 1
        if kind == 3:
            self.players[p].priests = self.players[p].priests - 1
            self.players[p].workers = self.players[p].workers + 1
        if kind == 4:
            self.players[p].workers = self.players[p].workers - 1
            self.players[p].coins = self.players[p].coins + 1
        if kind == 5:
            self.players[p].vp = self.players[p].vp - 1
            self.players[p].coins = self.players[p].coins + 1
        if kind == 6:
            self.players[p].coins = self.players[p].coins - 2
            self.players[p].vp = self.players[p].vp + 1

    fun bridge_legal(Int a, Int b) -> Bool:
        if !valid_cell(a) or !valid_cell(b) or a == b:
            return false
        if self.terrain[a] == 7 or self.terrain[b] == 7 or self.players[self.current].bridges >= 3:
            return false
        if self.owner[a] != self.current and self.owner[b] != self.current:
            return false
        if self.direct(a, b):
            return false
        # ASSUMPTION: rulebook p.17, exact pairing of bank markings;
        # step 3 interpret illustrated spans (including angled spans) as
        # nonadjacent land hexes on the banks of a common river hex.
        if distance(a, b) != 2:
            return false
        let i = 0
        while i < 113:
            if self.terrain[i] == 7 and distance(a, i) == 1 and distance(b, i) == 1:
                return true
            i = i + 1
        return false

    fun bridge(Int a, Int b):
        let slot = self.current*3 + self.players[self.current].bridges
        self.bridge_a[slot] = a
        self.bridge_b[slot] = b
        self.bridge_owner[slot] = self.current
        self.players[self.current].bridges = self.players[self.current].bridges + 1
        self.extend_towns()

    fun transform_legal(Int c, Int target, Int build, Int free, Int mode) -> Bool:
        return self.transform_legal(c, target, build, free, mode, false)

    fun transform_legal(Int c, Int target, Int build, Int free, Int mode, Bool force) -> Bool:
        if !valid_cell(c) or target < 0 or target >= 7 or build < 0 or build > 1:
            return false
        let p = self.current
        let f = self.players[p].faction
        if self.terrain[c] == 7 or self.owner[c] != -1 or !self.tile_possible(c, target):
            return false
        if !self.adjacent_to_player(p, c, false):
            return false
        if force and !self.flight_source(p, c):
            return false
        if mode == 1 and (force or self.travel_needed(p, c)):
            return false
        if f == 11 and target != home(f):
            # ASSUMPTION: p.10 Giants' inability to make other terrain, step 3
            # restrict their transformations to their stated home terrain.
            return false
        let cost = spade_cost(f, self.terrain[c], target)
        if cost == 0 and build == 0:
            return false
        if mode == 1 and (cost > free or build != 0):
            return false
        if build == 1:
            if target != home(f) or self.players[p].buildings[1] == 8:
                return false
        let w = 0
        let coins = 0
        let priests = 0
        if build == 1:
            w = 1
            coins = 2
            if f == 6:
                coins = 1
            if f == 9:
                w = 2
                coins = 3
        let extra = high(0, cost-free)
        if mode != 1 and free > 0 and extra > 0 and target != home(f):
            return false
        if f == 3:
            priests = extra
        else:
            w = w + extra*self.players[p].exchange
        if force or self.travel_needed(p, c):
            if f == 7:
                let travel = 2
                if self.players[p].buildings[4] > 0:
                    travel = 1
                w = w + travel
            else:
                priests = priests + 1
        return self.players[p].workers >= w and self.players[p].coins >= coins and self.players[p].priests >= priests

    fun transform(Int c, Int target, Int build, Int free, Int mode):
        self.transform(c, target, build, free, mode, false)

    fun transform(Int c, Int target, Int build, Int free, Int mode, Bool force):
        let p = self.current
        let f = self.players[p].faction
        let used = spade_cost(f, self.terrain[c], target)
        let extra = high(0, used-free)
        self.pay_travel(p, c, force)
        if f == 3:
            self.players[p].priests = self.players[p].priests - extra
            self.players[p].vp = self.players[p].vp + 2*used
        else:
            self.players[p].workers = self.players[p].workers - extra*self.players[p].exchange
        if f == 4:
            self.players[p].vp = self.players[p].vp + extra
        if f == 2 and self.players[p].buildings[4] > 0:
            self.players[p].gain(2*extra)
        if mode != 1 and self.scoring[self.round-1] == 6:
            self.players[p].vp = self.players[p].vp + 2*used
        self.place_terrain(c, target)
        if build == 1:
            self.pay_dwelling()
            self.score_build(p, c, 1)
            self.extend_towns()

    fun pay_dwelling():
        let p = self.current
        let w = 1
        let c = 2
        if self.players[p].faction == 6:
            c = 1
        if self.players[p].faction == 9:
            w = 2
            c = 3
        self.players[p].workers = self.players[p].workers - w
        self.players[p].coins = self.players[p].coins - c

    fun upgrade_legal(Int c, Int target, Bool free) -> Bool:
        if !valid_cell(c) or target < 2 or target > 5:
            return false
        let p = self.current
        if self.owner[c] != p or self.players[p].buildings[target] >= capacity(target):
            return false
        let old = self.building[c]
        if !((old == 1 and target == 2) or (old == 2 and (target == 3 or target == 4)) or (old == 3 and target == 5)):
            return false
        if free:
            return true
        return self.players[p].workers >= upgrade_workers(self.players[p].faction, target) and self.players[p].coins >= upgrade_coins(self.players[p].faction, target, self.adjacent_to_player(1-p, c, true))

    fun upgrade(Int c, Int target, Bool free):
        let p = self.current
        if !free:
            self.players[p].workers = self.players[p].workers - upgrade_workers(self.players[p].faction, target)
            self.players[p].coins = self.players[p].coins - upgrade_coins(self.players[p].faction, target, self.adjacent_to_player(1-p, c, true))
        self.score_build(p, c, target)
        self.extend_towns()

    fun move_legal(Int kind, Int a, Int b, Int c, Int d) -> Bool:
        if !self.active() or self.actions_left == 0 or self.players[self.current].passed:
            return false
        let p = self.current
        let f = self.players[p].faction
        if kind == 0:
            return (d == 0 or d == 1) and self.transform_legal(a, b, c, 0, 0, d == 1)
        if kind == 1:
            return self.players[p].shipping < shipping_max(f) and self.players[p].priests >= 1 and self.players[p].coins >= 4
        if kind == 2:
            return f != 3 and self.players[p].exchange > 1 and self.players[p].workers >= 2 and self.players[p].priests >= 1 and self.players[p].coins >= exchange_coins(f)
        if kind == 3:
            return self.upgrade_legal(a, b, false)
        if kind == 4:
            if a < 0 or a >= 4 or b < -1 or b >= 4 or self.players[p].priests == 0:
                return false
            return b == -1 or self.orders[a*4+b] == -1
        if kind == 5:
            if a < 0 or a >= 6:
                return false
            let cost = 4
            if a < 2:
                cost = 3
            if a == 5:
                cost = 6
            if self.power_used[a] or !self.power_payable(cost, d):
                return false
            if a == 0:
                return self.bridge_legal(b, c)
            if a == 1:
                return self.players[p].priests + self.players[p].committed < 7
            return true
        if kind == 6:
            if a == 0:
                return self.players[p].bonus == 5 and !self.players[p].bonus_used and b >= 0 and b < 4
            if a == 1:
                return self.players[p].bonus == 4 and !self.players[p].bonus_used
            if a == 2:
                return self.players[p].favors[5] and !self.players[p].favor_used and b >= 0 and b < 4
            if a != 3 or self.players[p].buildings[4] == 0 or self.players[p].special_used:
                return false
            if f == 0:
                return b >= 0 and b < 4
            if f == 1:
                if !valid_cell(b):
                    return false
                return self.owner[b] == -1 and self.terrain[b] == 3 and self.players[p].buildings[1] < 8
            if f == 9:
                return self.upgrade_legal(b, 2, true)
            if f == 10 or f == 11:
                return true
            if f == 13:
                if !valid_cell(b) or c < 0 or c > 1:
                    return false
                if self.owner[b] != -1 or self.terrain[b] == 7 or self.terrain[b] == home(f) or !self.edge_to_player(p, b) or !self.tile_possible(b, home(f)):
                    return false
                return c == 0 or (self.players[p].buildings[1] < 8 and self.players[p].workers >= 1 and self.players[p].coins >= 2)
            return false
        if kind == 7:
            if self.round == 6:
                return a == -1
            if a < 0 or a >= 9:
                return false
            return self.bonus_owner[a] == -1
        if kind == 8:
            return f == 6 and self.players[p].workers >= 2 and self.bridge_legal(a, b)
        return false

    fun pass_score(Int p):
        let b = self.players[p].bonus
        if b == 6:
            self.players[p].vp = self.players[p].vp + self.players[p].buildings[1]
        if b == 7:
            self.players[p].vp = self.players[p].vp + 2*self.players[p].buildings[2]
        if b == 8:
            self.players[p].vp = self.players[p].vp + 4*(self.players[p].buildings[4]+self.players[p].buildings[5])
        if self.players[p].favors[10]:
            let n = self.players[p].buildings[2]
            if n > 0:
                self.players[p].vp = self.players[p].vp + 2
                if n > 1:
                    self.players[p].vp = self.players[p].vp + 1
                if n == 4:
                    self.players[p].vp = self.players[p].vp + 1
        if self.players[p].faction == 6 and self.players[p].buildings[4] > 0:
            let i = 0
            while i < 6:
                if self.bridge_owner[i] == p:
                    if self.owner[self.bridge_a[i]] == p and self.owner[self.bridge_b[i]] == p:
                        self.players[p].vp = self.players[p].vp + 3
                i = i + 1

    fun move(Int kind, Int a, Int b, Int c, Int d):
        let p = self.current
        let f = self.players[p].faction
        self.actions_left = self.actions_left - 1
        if kind == 0:
            self.transform(a, b, c, 0, 0, d == 1)
        if kind == 1:
            self.players[p].priests = self.players[p].priests - 1
            self.players[p].coins = self.players[p].coins - 4
            self.players[p].shipping = self.players[p].shipping + 1
            self.players[p].vp = self.players[p].vp + shipping_reward(f, self.players[p].shipping)
        if kind == 2:
            self.players[p].workers = self.players[p].workers - 2
            self.players[p].coins = self.players[p].coins - exchange_coins(f)
            self.players[p].priests = self.players[p].priests - 1
            self.players[p].exchange = self.players[p].exchange - 1
            self.players[p].vp = self.players[p].vp + 6
        if kind == 3:
            self.upgrade(a, b, false)
        if kind == 4:
            self.players[p].priests = self.players[p].priests - 1
            let n = 1
            if b >= 0:
                self.orders[a*4+b] = p
                self.players[p].committed = self.players[p].committed + 1
                n = 2
                if b == 0:
                    n = 3
            self.advance(p, a, n)
        if kind == 5:
            let cost = 4
            if a < 2:
                cost = 3
            if a == 5:
                cost = 6
            self.pay_power(cost, d)
            self.power_used[a] = true
            if a == 0:
                self.bridge(b, c)
            if a == 1:
                self.players[p].priest(1)
            if a == 2:
                self.players[p].workers = self.players[p].workers + 2
            if a == 3:
                self.players[p].coins = self.players[p].coins + 7
            if a >= 4:
                self.add_spades(p, a-3, 0)
        if kind == 6:
            if a == 0:
                self.players[p].bonus_used = true
                self.advance(p, b, 1)
            if a == 1:
                self.players[p].bonus_used = true
                self.add_spades(p, 1, 0)
            if a == 2:
                self.players[p].favor_used = true
                self.advance(p, b, 1)
            if a == 3:
                self.players[p].special_used = true
                if f == 0:
                    self.advance(p, b, 2)
                if f == 1:
                    self.score_build(p, b, 1)
                    self.extend_towns()
                if f == 9:
                    self.upgrade(b, 2, true)
                if f == 10:
                    self.actions_left = 2
                if f == 11:
                    self.add_spades(p, 2, 0)
                if f == 13:
                    self.place_terrain(b, home(f))
                    if c == 1:
                        self.pay_dwelling()
                        self.score_build(p, b, 1)
                        self.extend_towns()
        if kind == 7:
            self.pass_score(p)
            self.bonus_owner[self.players[p].bonus] = -1
            self.players[p].bonus = -1
            if self.round < 6:
                self.bonus_owner[a] = p
                self.players[p].bonus = a
                self.players[p].coins = self.players[p].coins + self.bonus_coins[a]
                self.bonus_coins[a] = 0
            self.players[p].passed = true
            self.actions_left = 0
            if self.next_starter == -1:
                self.next_starter = p
        if kind == 8:
            self.players[p].workers = self.players[p].workers - 2
            self.bridge(a, b)

    fun reaction_legal(Int kind, Int a, Int b, Int c) -> Bool:
        if self.stage != 6 and self.stage != 7:
            return false
        let p = self.current
        if self.tile_due >= 0:
            if kind != 7 or a < 0 or a >= 56:
                return false
            return self.tile_free(a, self.tile_due) and (tile_face(a, 0) == self.terrain[self.tile_due] or tile_face(a, 1) == self.terrain[self.tile_due])
        if self.leech > 0:
            return kind == 0 and (a == 0 or a == 1)
        if self.cult_due > 0:
            return kind == 1 and a >= 0 and a < 4
        if self.favors_due > 0:
            if kind != 2 or a < 0 or a >= 12:
                return false
            return self.favor_supply[a] > 0 and !self.players[p].favors[a]
        if self.ordination > 0:
            return kind == 3 and a >= 0 and a <= self.ordination
        # Towns resolve before remaining spades, as their effects are immediate.
        if kind == 4:
            if a < 0 or a >= 5 or self.town_supply[a] == 0:
                return false
            if !valid_cell(b) or self.owner[b] < 0:
                return false
            return self.town_qualifies(self.owner[b], b, c)
        if self.needs_town(p):
            return false
        if self.free_spades > 0:
            # ASSUMPTION: pp.10,15 unspendable or unwanted free spades,
            # step 3 allow immediate forfeiture, never storage or forced deadlock.
            if kind == 6:
                return true
            if kind != 5:
                return false
            if c < 0 or c > 3:
                return false
            if c % 2 == 1 and (self.spade_build or (self.spade_mode == 0 and !self.spade_first)):
                return false
            if !self.transform_legal(a, b, c % 2, self.free_spades, self.spade_mode, c >= 2):
                return false
            return spade_cost(self.players[p].faction, self.terrain[a], b) > 0
        return false

    fun reaction(Int kind, Int a, Int b, Int c):
        let p = self.current
        if kind == 7:
            self.tile_at[self.tile_due] = a
            self.tile_due = -1
        if kind == 0:
            if a == 1:
                self.players[1-p].gain(self.leech)
                self.players[1-p].vp = self.players[1-p].vp - self.leech + 1
                if self.players[p].faction == 5:
                    self.cult_due = 1
            else:
                if self.players[p].faction == 5:
                    self.players[p].gain(1)
            self.leech = 0
        if kind == 1:
            self.advance(p, a, 1)
            self.cult_due = 0
        if kind == 2:
            self.favor_supply[a] = self.favor_supply[a] - 1
            self.players[p].favors[a] = true
            self.favors_due = self.favors_due - 1
            let cult = a % 4
            if cult == 2:
                cult = 3
            else if cult == 3:
                cult = 2
            let n = 1
            if a < 4:
                n = 3
            else if a < 8:
                n = 2
            self.advance(p, cult, n)
        if kind == 3:
            self.players[p].workers = self.players[p].workers - a
            self.players[p].priest(a)
            self.ordination = 0
        if kind == 4:
            p = self.owner[b]
            let g = self.group(p, b, 0, c)
            let i = 0
            while i < 113:
                if g.seen[i]:
                    self.town_member[i] = true
                i = i + 1
            if c >= 0:
                self.town_river[c] = true
            self.town_supply[a] = self.town_supply[a] - 1
            self.players[p].keys = self.players[p].keys + 1
            self.players[p].vp = self.players[p].vp + 9-a
            if self.scoring[self.round-1] == 7:
                self.players[p].vp = self.players[p].vp + 5
            if self.players[p].faction == 1:
                self.players[p].vp = self.players[p].vp + 5
            if self.players[p].faction == 9:
                self.players[p].workers = self.players[p].workers + 3
            if a == 0:
                self.players[p].priest(1)
            if a == 1:
                i = 0
                while i < 4:
                    self.advance(p, i, 1)
                    i = i + 1
            if a == 2:
                self.players[p].workers = self.players[p].workers + 2
            if a == 3:
                self.players[p].gain(8)
            if a == 4:
                self.players[p].coins = self.players[p].coins + 6
        if kind == 5:
            let used = spade_cost(self.players[p].faction, self.terrain[a], b)
            self.transform(a, b, c % 2, self.free_spades, self.spade_mode, c >= 2)
            self.free_spades = high(0, self.free_spades-used)
            if c % 2 == 1:
                self.spade_build = true
            if self.spade_mode != 1 and b != home(self.players[p].faction):
                self.free_spades = 0
            self.spade_first = false
        if kind == 6:
            self.free_spades = 0

    fun cleanup_award():
        let p = self.current
        let t = self.scoring[self.round-1]
        if t == 0:
            self.players[p].priest(self.players[p].cult[1]/4)
        if t == 1:
            self.players[p].gain((self.players[p].cult[0]/4)*4)
        if t == 2:
            self.add_spades(p, self.players[p].cult[3]/4, 1)
        if t == 3:
            self.add_spades(p, self.players[p].cult[1]/4, 1)
        if t == 4:
            self.players[p].workers = self.players[p].workers + self.players[p].cult[3]/2
        if t == 5:
            self.players[p].workers = self.players[p].workers + self.players[p].cult[0]/2
        if t == 6:
            self.players[p].coins = self.players[p].coins + self.players[p].cult[2]
        if t == 7:
            self.add_spades(p, self.players[p].cult[2]/4, 1)

    fun cleanup_next():
        self.cleanup_done = self.cleanup_done + 1
        if self.cleanup_done == 1:
            self.current = 1-self.starter
            self.cleanup_player = self.current
            self.cleanup_award()
        else:
            let i = 0
            while i < 9:
                if self.bonus_owner[i] == -1:
                    self.bonus_coins[i] = self.bonus_coins[i] + 1
                i = i + 1
            self.begin_round()

    fun finish_turn():
        if self.players[0].passed and self.players[1].passed:
            if self.round == 6:
                self.final_score()
                self.stage = 8
            else:
                self.stage = 7
                self.starter = self.next_starter
                self.current = self.starter
                self.cleanup_player = self.current
                self.cleanup_done = 0
                self.cleanup_award()
        else:
            self.current = 1-self.current
            if self.players[self.current].passed:
                self.current = 1-self.current
            self.actions_left = 1

    fun final_score():
        let c = 0
        while c < 4:
            let a = self.players[0].cult[c]
            let b = self.players[1].cult[c]
            if a > b:
                self.players[0].vp = self.players[0].vp + 8
                if b > 0:
                    self.players[1].vp = self.players[1].vp + 4
            else if b > a:
                self.players[1].vp = self.players[1].vp + 8
                if a > 0:
                    self.players[0].vp = self.players[0].vp + 4
            else if a > 0:
                self.players[0].vp = self.players[0].vp + 6
                self.players[1].vp = self.players[1].vp + 6
            c = c + 1
        let p = 0
        while p < 2:
            let i = 0
            let visited : Bool[113]
            while i < 113:
                visited[i] = false
                i = i + 1
            i = 0
            while i < 113:
                if self.owner[i] == p and !visited[i]:
                    let g = self.group(p, i, 1, -1)
                    self.players[p].area = high(self.players[p].area, g.count)
                    let j = 0
                    while j < 113:
                        if g.seen[j]:
                            visited[j] = true
                        j = j + 1
                i = i + 1
            # ASSUMPTION: p.16 optional final conversions, step 3 use all
            # permitted resource-to-coin conversions, including legal sacrifices.
            let burn = self.players[p].bowl2/2
            self.players[p].bowl2 = self.players[p].bowl2 - burn*2
            self.players[p].bowl3 = self.players[p].bowl3 + burn
            self.players[p].coins = self.players[p].coins + self.players[p].workers + self.players[p].priests + self.players[p].bowl3
            self.players[p].workers = 0
            self.players[p].priests = 0
            let remaining_power = self.players[p].bowl3
            self.players[p].spend(remaining_power)
            let rate = 3
            if self.players[p].faction == 2:
                rate = 2
            self.players[p].vp = self.players[p].vp + self.players[p].coins/rate
            p = p + 1
        if self.players[0].area > self.players[1].area:
            self.players[0].vp = self.players[0].vp + 18
            self.players[1].vp = self.players[1].vp + 12
        else if self.players[0].area < self.players[1].area:
            self.players[1].vp = self.players[1].vp + 18
            self.players[0].vp = self.players[0].vp + 12
        else:
            self.players[0].vp = self.players[0].vp + 15
            self.players[1].vp = self.players[1].vp + 15
        self.winner = 2
        if self.players[0].vp > self.players[1].vp:
            self.winner = 0
        if self.players[1].vp > self.players[0].vp:
            self.winner = 1

cls Group:
    Bool[113] seen
    Int count
    Int power
    Bool sanctuary
    Bool existing

    fun init():
        self.count = 0
        self.power = 0
        self.sanctuary = false
        self.existing = false
        let i = 0
        while i < 113:
            self.seen[i] = false
            i = i + 1

@classes
act play() -> Game:
    frm state : State
    while state.stage != 8:
        actions:
            act setup(Int choice) {state.setup_legal(choice)}
                state.setup(choice)
            act move(Int kind, Int a, Int b, Int c, Int d) {state.move_legal(kind, a, b, c, d)}
                state.move(kind, a, b, c, d)
            act convert(Int kind, Int sacrifice) {state.conversion_legal(kind, sacrifice)}
                state.convert(kind, sacrifice)
            act resolve(Int kind, Int a, Int b, Int c) {state.reaction_legal(kind, a, b, c)}
                state.reaction(kind, a, b, c)
            act end_turn() {state.active() and state.actions_left == 0}
                state.finish_turn()
            act cleanup() {state.stage == 7 and !state.pending()}
                state.cleanup_next()
