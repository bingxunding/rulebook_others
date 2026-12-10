import collections.vector
import string

# Ark Nova, English rulebook version 1.2, two players.
# User-authorized compiler experiment: approximations are enumerated in README.
const ZOO_CARDS = 212
const ANIMAL_CARDS = 128
const SPONSOR_CARDS = 64
const PROJECT_CARDS = 32
const MAP_CELLS = 72

# PLACEHOLDER: rules.pdf pp.2-7, 11, 15, 17, 19 omit most component
# faces. Central deterministic data uses procedure 3d.3 cycles, with known
# illustrated values overridden. The later user instruction permits assumptions.
cls Card:
    Int kind
    Int cost
    Int size
    Int appeal
    Int conservation
    Int reputation
    Int category
    Int continent
    Int water
    Int rock
    Int ability
    Int parameter
    Int level
    Int condition
    Int threshold

    fun init():
        self.kind = 0
        self.cost = 0
        self.size = 1
        self.appeal = 1
        self.conservation = 0
        self.reputation = 0
        self.category = 0
        self.continent = 0
        self.water = 0
        self.rock = 0
        self.ability = 0
        self.parameter = 1
        self.level = 1
        self.condition = -1
        self.threshold = 1

# Ability codes: none, Action, Assertion, Boost, Clever, Constriction,
# Determination, Digging, Dominance, Flock, Full-throated, Hunter, Hypnosis,
# Jumping, Multiplier, Peacocking, Petting, Pilfering, Posturing, Pouch,
# Resistance, Scavenging, Snapping, Sponsor Magnet, Sunbathing, Venom,
# Iconic Animal, Pack, Sprinting, Perception.
fun card_data(Int id) -> Card:
    let c : Card
    if id < 128:
        c.cost = 1 + id % 3
        c.size = 1 + id % 5
        c.appeal = 1 + id % 3
        c.category = id % 7
        c.continent = id % 5
        c.ability = id % 30
        c.parameter = 1 + id % 3
        c.water = id % 2
        c.rock = (id / 2) % 2
        if c.category == 6:
            c.ability = 16
            c.size = 1
            c.water = 0
            c.rock = 0
            c.continent = -1
        # PLACEHOLDER: glossary p.2 requires flock animals to be herbivores.
        # Procedure 3d.6 changes IDs 9 and 39 from categories 2 and 4 to 1.
        if c.ability == 9:
            c.category = 1
        if id % 11 == 0:
            c.condition = 12
        # Illustrated Crested Porcupine: rulebook p.13.
        if id == 0:
            c.cost = 8
            c.size = 1
            c.appeal = 3
            c.category = 1
            c.continent = 4
            c.ability = 7
            c.parameter = 2
            c.water = 0
            c.rock = 0
            c.condition = -1
        # Lesser Flamingo: rulebook p.13, Posturing 1.
        if id == 1:
            c.cost = 19
            c.size = 2
            c.appeal = 3
            c.category = 0
            c.continent = 0
            c.ability = 18
            c.parameter = 1
            c.water = 1
            c.rock = 0
        # European Badger: rulebook p.13.
        if id == 2:
            c.cost = 5
            c.size = 2
            c.appeal = 3
            c.category = 2
            c.continent = 4
            c.ability = 3
            c.parameter = 0
            c.water = 0
            c.rock = 0
        # Eurasian Eagle-Owl and Lynx: rulebook p.12.
        if id == 3:
            c.cost = 10
            c.size = 2
            c.appeal = 4
            c.category = 0
            c.continent = 4
            c.ability = 29
            c.parameter = 4
            c.water = 0
            c.rock = 0
        if id == 4:
            c.cost = 11
            c.size = 3
            c.appeal = 2
            c.category = 2
            c.continent = 4
            c.ability = 26
            c.parameter = 1
            c.water = 0
            c.rock = 0
    else:
        if id < 192:
            c.kind = 1
            c.cost = 0
            c.level = 1 + (id - 128) % 3
            c.category = (id - 128) % 7
            c.continent = (id - 128) % 5
            c.appeal = 0
            c.ability = 0
        else:
            c.kind = 2
            c.category = (id - 192) % 7
            c.continent = (id - 192) % 5
            c.parameter = (id - 192) % 3
            c.appeal = 0
    return c

# PLACEHOLDER: rules.pdf pp.4-7, 10. Axial hexagon rectangle, 9 by 8.
# Map A's starting kiosk/enclosure and all general placement rules are retained.
# Fixed terrain/bonus placements are an authorized layout approximation (3d.5).
fun terrain(Int cell) -> Int:
    if cell == 8 or cell == 17 or cell == 54 or cell == 63:
        return 1
    if cell == 26 or cell == 35 or cell == 44 or cell == 53:
        return 2
    if cell == 61 or cell == 62 or cell == 70:
        return 3
    return 0

fun placement_bonus(Int cell) -> Int:
    if cell > 3 and cell % 6 == 0:
        return 1 + (cell / 6) % 6
    return 0

fun adjacent(Int a, Int b) -> Bool:
    let dx = a % 9 - b % 9
    let dy = a / 9 - b / 9
    return (dy == 0 and (dx == 1 or dx == -1)) or (dx == 0 and (dy == 1 or dy == -1)) or (dx == 1 and dy == -1) or (dx == -1 and dy == 1)

fun distance(Int a, Int b) -> Int:
    let dx = a % 9 - b % 9
    let dy = a / 9 - b / 9
    let dz = dx + dy
    if dx < 0:
        dx = 0 - dx
    if dy < 0:
        dy = 0 - dy
    if dz < 0:
        dz = 0 - dz
    return (dx + dy + dz) / 2

fun building_size(Int kind) -> Int:
    if kind >= 1 and kind <= 5:
        return kind
    if kind == 8:
        return 3
    if kind == 9 or kind == 10:
        return 5
    if kind >= 11:
        return 1 + (kind - 11) % 3
    return 1

# PLACEHOLDER: rulebook pp.2-3, 10 and glossary p.4; known standard and
# special sizes retained, unique building footprints use a 1,2,3 size cycle.
# Footprints rotate by 60 degrees; reflected standard/special tiles allowed.
fun footprint(Int anchor, Int kind, Int rotation, Int part) -> Int:
    let q = 0
    let r = 0
    if part == 1:
        q = 1
    if part == 2:
        r = 1
    if part == 3:
        q = 1
        r = 1
    if part == 4:
        q = 2
        r = 0
    let rot = 0
    while rot < rotation % 6:
        let old = q
        q = 0 - r
        r = old + r
        rot = rot + 1
    if rotation >= 6:
        q = 0 - q - r
    q = q + anchor % 9
    r = r + anchor / 9
    if q < 0 or q >= 9 or r < 0 or r >= 8:
        return -1
    return r * 9 + q

cls Zoo:
    Int money
    Int appeal
    Int conservation
    Int reputation
    Int xtokens
    Int workers
    Int hired
    Int supported
    Int buildings
    Int petting
    Int reptile
    Int aviary
    Int[5] slots
    Int[5] upgraded
    Int[5] venom
    Int[5] constriction
    Int[5] multiplier
    Int[5] partners
    Int[3] universities
    Int[4] deployed
    Int[7] activated
    Int[15] icons
    Int[72] cells
    Int[72] kinds
    Int[72] anchors
    Int[72] rotations
    Int[72] occupants
    Int[128] housing
    Int[11] finals
    Int[64] charges

    fun init():
        self.money = 25
        self.appeal = 0
        self.conservation = 0
        self.reputation = 1
        self.xtokens = 0
        self.workers = 1
        self.hired = 1
        self.supported = 0
        self.buildings = 2
        self.petting = 0
        self.reptile = 0
        self.aviary = 0
        let i = 0
        while i < 5:
            self.slots[i] = i
            self.upgraded[i] = 0
            self.venom[i] = 0
            self.constriction[i] = 0
            self.multiplier[i] = 0
            self.partners[i] = 0
            i = i + 1
        i = 0
        while i < 3:
            self.universities[i] = 0
            i = i + 1
        i = 0
        while i < 4:
            self.deployed[i] = 0
            i = i + 1
        i = 0
        while i < 7:
            self.activated[i] = 0
            i = i + 1
        i = 0
        while i < 15:
            self.icons[i] = 0
            i = i + 1
        i = 0
        while i < 72:
            self.cells[i] = -1
            self.kinds[i] = 0
            self.anchors[i] = 0
            self.rotations[i] = 0
            self.occupants[i] = 0
            i = i + 1
        self.cells[0] = 0
        self.cells[1] = 0
        self.cells[9] = 0
        self.kinds[0] = 3
        self.kinds[1] = 6
        self.cells[2] = 1
        self.anchors[1] = 2
        i = 0
        while i < 128:
            self.housing[i] = -1
            i = i + 1
        i = 0
        while i < 11:
            self.finals[i] = 0
            i = i + 1
        i = 0
        while i < 64:
            self.charges[i] = 0
            i = i + 1

cls Project:
    Int active
    Int kind
    Int icon
    Int[3] claimed
    fun init():
        self.active = 0
        self.kind = 0
        self.icon = 0
        self.claimed[0] = -1
        self.claimed[1] = -1
        self.claimed[2] = -1

cls Effect:
    Int kind
    Int player
    Int amount
    fun init():
        self.kind = 0
        self.player = 0
        self.amount = 0

cls EffectQueue:
    Effect[256] values
    Int count

    fun init():
        self.count = 0
        let i = 0
        while i < 256:
            self.values[i].init()
            i = i + 1

    fun empty() -> Bool:
        return self.count == 0

    fun size() -> Int:
        return self.count

    fun append(Effect value):
        assert(self.count < 256, "effect queue capacity")
        self.values[self.count] = value
        self.count = self.count + 1

    fun pop() -> Effect:
        assert(self.count > 0, "empty effect queue")
        self.count = self.count - 1
        let result = self.values[self.count]
        self.values[self.count].init()
        return result

    fun back() -> ref Effect:
        assert(self.count > 0, "empty effect queue")
        return self.values[self.count - 1]

    fun clear():
        while self.count > 0:
            self.count = self.count - 1
            self.values[self.count].init()

    fun append_to_string(String output):
        output.append('[')
        let i = 0
        while i < self.count:
            if i > 0:
                output.append(", ")
            to_string(self.values[i], output)
            i = i + 1
        output.append(']')

cls Match:
    Zoo[2] zoos
    Int[212] owner
    Int[6] display
    Project[32] projects
    Int[2] project_row
    Int[5] partner_supply
    Int[3] university_supply
    Int[9] bonus_tiles
    Int[11] final_owner
    EffectQueue effects
    EffectQueue deferred
    Int deck_position
    Int recycle_cursor
    Int breaks
    Int break_left
    Int turn
    Int turns
    Int stage
    Int action
    Int action_owner
    Int strength
    Int budget
    Int performed
    Int used_kinds
    Int repeated
    Int donations
    Int donation_index
    Int income_player
    Int discard_milestone
    Int final_remaining
    Int final_trigger
    Int finished
    Int[2] victory
    Int winner

    fun init():
        self.effects.init()
        self.deferred.init()
        self.zoos[0].init()
        self.zoos[1].init()
        self.zoos[1].appeal = 1
        self.zoos[0].finals[0] = 1
        self.zoos[0].finals[1] = 1
        self.zoos[1].finals[2] = 1
        self.zoos[1].finals[3] = 1
        let i = 0
        while i < 212:
            self.owner[i] = 0
            i = i + 1
        i = 0
        while i < 6:
            self.display[i] = 127 + i
            self.owner[127 + i] = 1
            i = i + 1
        i = 0
        while i < 8:
            self.owner[133 + i] = 6
            self.owner[141 + i] = 6
            if i < 4:
                self.owner[133 + i] = 2
                self.owner[141 + i] = 3
            i = i + 1
        i = 0
        while i < 32:
            self.projects[i].init()
            self.projects[i].icon = i % 12
            self.projects[i].kind = 0
            if i >= 17 and i < 27:
                self.projects[i].kind = 1
            if i >= 27:
                self.projects[i].kind = 2
            if i < 3:
                self.projects[i].active = 1
                self.projects[i].claimed[i] = 2
            i = i + 1
        self.project_row[0] = -1
        self.project_row[1] = -1
        i = 0
        while i < 5:
            self.partner_supply[i] = 1
            i = i + 1
        i = 0
        while i < 3:
            self.university_supply[i] = 1
            i = i + 1
        i = 0
        while i < 9:
            self.bonus_tiles[i] = 0
            if i < 4:
                self.bonus_tiles[i] = i + 1
            i = i + 1
        i = 0
        while i < 11:
            self.final_owner[i] = -1
            if i < 4:
                self.final_owner[i] = i / 2
            i = i + 1
        self.deck_position = 22
        self.recycle_cursor = 0
        self.breaks = 0
        self.break_left = 9
        self.turn = 0
        self.turns = 0
        self.stage = 0
        self.action = -1
        self.action_owner = 0
        self.strength = 0
        self.budget = 0
        self.performed = 0
        self.used_kinds = 0
        self.repeated = 0
        self.donations = 0
        self.donation_index = 0
        self.income_player = 0
        self.discard_milestone = 0
        self.final_remaining = -1
        self.final_trigger = -1
        self.finished = 0
        self.victory[0] = 0
        self.victory[1] = 0
        self.winner = -1

fun sponsor(Match s, Int p, Int n) -> Bool:
    return s.owner[128 + n] == 4 + p

fun total(Int[5] values) -> Int:
    let answer = 0
    let i = 0
    while i < 5:
        answer = answer + values[i]
        i = i + 1
    return answer

fun hand_count(Match s, Int p) -> Int:
    let answer = 0
    let i = 0
    while i < 212:
        if s.owner[i] == 2 + p:
            answer = answer + 1
        i = i + 1
    return answer

fun final_count(Zoo z) -> Int:
    let answer = 0
    let i = 0
    while i < 11:
        answer = answer + z.finals[i]
        i = i + 1
    return answer

fun ready(Match s) -> Bool:
    if s.discard_milestone == 1:
        return final_count(s.zoos[0]) <= 1 and final_count(s.zoos[1]) <= 1
    return true

fun enqueue(Match s, Int kind, Int p, Int amount, Bool after):
    let e : Effect
    e.kind = kind
    e.player = p
    e.amount = amount
    if after:
        s.deferred.append(e)
    else:
        s.effects.append(e)

fun gain_x(Zoo z, Int amount):
    z.xtokens = z.xtokens + amount
    if z.xtokens > 5:
        z.xtokens = 5

fun gain_appeal(Zoo z, Int amount):
    z.appeal = z.appeal + amount
    if z.appeal > 113:
        z.appeal = 113
    if z.appeal < 0:
        z.appeal = 0

fun gain_reputation(Match s, Int p, Int amount):
    let old = s.zoos[p].reputation
    let cap = 9
    if s.zoos[p].upgraded[1] == 1:
        cap = 15
    s.zoos[p].reputation = old + amount
    if s.zoos[p].reputation > cap:
        if cap == 15:
            gain_appeal(s.zoos[p], s.zoos[p].reputation - 15)
        s.zoos[p].reputation = cap
    # PLACEHOLDER: rulebook pp.4-5,9, board illustration: bonus positions 4,8,12,15.
    if old < 4 and s.zoos[p].reputation >= 4:
        enqueue(s, 10, p, 1, false)
    if old < 8 and s.zoos[p].reputation >= 8:
        enqueue(s, 30, p, 1, false)
    if old < 12 and s.zoos[p].reputation >= 12:
        gain_x(s.zoos[p], 1)
    if old < 15 and s.zoos[p].reputation >= 15:
        s.zoos[p].money = s.zoos[p].money + 5

fun gain_conservation(Match s, Int p, Int amount):
    let old = s.zoos[p].conservation
    s.zoos[p].conservation = old + amount
    if s.zoos[p].conservation > 41:
        s.zoos[p].conservation = 41
    if old < 2 and s.zoos[p].conservation >= 2:
        enqueue(s, 31, p, 1, false)
    if old < 5 and s.zoos[p].conservation >= 5:
        enqueue(s, 32, p, 0, false)
    if old < 8 and s.zoos[p].conservation >= 8:
        enqueue(s, 32, p, 2, false)
    if old < 10 and s.zoos[p].conservation >= 10:
        s.discard_milestone = 1

fun advance_break(Match s, Int amount):
    if s.break_left > 0:
        s.break_left = s.break_left - amount
        if s.break_left <= 0:
            s.break_left = 0
            gain_x(s.zoos[s.turn], 1)

fun draw_id(Match s) -> Int:
    while s.deck_position < 212:
        let card = (127 + s.deck_position) % 212
        s.deck_position = s.deck_position + 1
        if s.owner[card] == 0:
            return card
    # ASSUMPTION: recycle discards in ascending cyclic ID order, without shuffling.
    let checked = 0
    while checked < 212:
        let card = s.recycle_cursor
        s.recycle_cursor = (s.recycle_cursor + 1) % 212
        checked = checked + 1
        if s.owner[card] == 6:
            return card
    return -1

fun draw_hand(Match s, Int p, Int count):
    let n = 0
    while n < count:
        let card = draw_id(s)
        if card != -1:
            s.owner[card] = 2 + p
        n = n + 1

fun replenish(Match s):
    let write = 0
    let read = 0
    while read < 6:
        if s.display[read] >= 0:
            s.display[write] = s.display[read]
            write = write + 1
        read = read + 1
    while write < 6:
        let card = draw_id(s)
        s.display[write] = card
        if card >= 0:
            s.owner[card] = 1
        write = write + 1

fun folder(Match s, Int card) -> Int:
    let i = 0
    while i < 6:
        if s.display[i] == card:
            return i
        i = i + 1
    return -1

fun within_reputation(Match s, Int p, Int card) -> Bool:
    let f = folder(s, card)
    return f >= 0 and f <= s.zoos[p].reputation / 2

fun remove_display(Match s, Int card):
    let f = folder(s, card)
    if f >= 0:
        s.display[f] = -1

fun shift_card(Zoo z, Int action):
    let at = 0
    while at < 5 and z.slots[at] != action:
        at = at + 1
    while at > 0:
        z.slots[at] = z.slots[at - 1]
        at = at - 1
    z.slots[0] = action

fun position(Zoo z, Int action) -> Int:
    let i = 0
    while i < 5:
        if z.slots[i] == action:
            return i + 1
        i = i + 1
    return 0

fun reserve(Match s, Int p) -> Int:
    if s.action < 0 or s.action >= 5:
        return 0
    let i = 0
    while i < 5:
        if i != s.action and s.zoos[p].venom[i] == 1:
            if s.zoos[p].venom[s.action] == 0:
                return 2
        i = i + 1
    return 0

fun can_build(Match s, Int p, Int kind, Int anchor, Int rotation, Bool free) -> Bool:
    if kind < 1 or kind > 25 or anchor < 0 or anchor >= 72 or rotation < 0 or rotation >= 12:
        return false
    if kind >= 11 and rotation >= 6:
        return false
    let z = s.zoos[p]
    let size = building_size(kind)
    if !free and z.money < size * 2 + reserve(s, p):
        return false
    if kind == 8 and z.petting > 0:
        return false
    if kind == 9 and z.reptile > 0:
        return false
    if kind == 10 and z.aviary > 0:
        return false
    let touches = false
    let i = 0
    while i < size:
        let cell = footprint(anchor, kind, rotation, i)
        if cell < 0:
            return false
        if z.cells[cell] != -1:
            return false
        if terrain(cell) == 1 or terrain(cell) == 2:
            if !sponsor(s, p, 18):
                return false
        if terrain(cell) == 3 and z.upgraded[2] == 0:
            return false
        let j = 0
        while j < 72:
            if z.cells[j] >= 0 and adjacent(cell, j):
                touches = true
            if kind == 6 and z.cells[j] >= 0:
                if z.kinds[z.cells[j]] == 6 and distance(cell, j) < 3:
                    return false
            j = j + 1
        i = i + 1
    return touches and z.buildings < 72

fun enclosure_water(Zoo z, Int building, Int what) -> Int:
    let counted : Int[72]
    let i = 0
    while i < 72:
        counted[i] = 0
        i = i + 1
    i = 0
    while i < 72:
        if z.cells[i] == building:
            let j = 0
            while j < 72:
                if adjacent(i, j) and terrain(j) == what:
                    counted[j] = 1
                j = j + 1
        i = i + 1
    let result = 0
    i = 0
    while i < 72:
        result = result + counted[i]
        i = i + 1
    return result

fun build(Match s, Int p, Int kind, Int anchor, Int rotation, Bool free):
    let b = s.zoos[p].buildings
    if !free:
        s.zoos[p].money = s.zoos[p].money - building_size(kind) * 2
    s.zoos[p].kinds[b] = kind
    s.zoos[p].anchors[b] = anchor
    s.zoos[p].rotations[b] = rotation
    s.zoos[p].buildings = b + 1
    let i = 0
    while i < building_size(kind):
        let cell = footprint(anchor, kind, rotation, i)
        s.zoos[p].cells[cell] = b
        let bonus = placement_bonus(cell)
        if bonus == 1:
            s.zoos[p].money = s.zoos[p].money + 5
        if bonus == 2:
            draw_hand(s, p, 1)
        if bonus == 3:
            gain_x(s.zoos[p], 1)
        if bonus == 4:
            gain_reputation(s, p, 1)
        if bonus == 5:
            enqueue(s, 22, p, 1, false)
        if bonus == 6:
            s.zoos[p].money = s.zoos[p].money + 10
        if sponsor(s, p, 40):
            if enclosure_water(s.zoos[p], b, 2) > 0:
                s.zoos[p].money = s.zoos[p].money + 1
        if sponsor(s, p, 41):
            if enclosure_water(s.zoos[p], b, 1) > 0:
                s.zoos[p].money = s.zoos[p].money + 1
        i = i + 1
    if kind == 7:
        gain_appeal(s.zoos[p], 1)
    if kind == 8:
        s.zoos[p].petting = b + 1
    if kind == 9:
        s.zoos[p].reptile = b + 1
        enqueue(s, 33, p, b, false)
    if kind == 10:
        s.zoos[p].aviary = b + 1
        enqueue(s, 33, p, b, false)
    let full = true
    i = 0
    while i < 72:
        if terrain(i) != 1 and terrain(i) != 2 and s.zoos[p].cells[i] == -1:
            full = false
        i = i + 1
    if full:
        gain_appeal(s.zoos[p], 7)

fun animal_cost(Match s, Int p, Int id) -> Int:
    let c = card_data(id)
    let cost = c.cost
    if c.continent >= 0:
        if s.zoos[p].partners[c.continent] == 1:
            cost = cost - 3
    if c.size <= 2 and sponsor(s, p, 28):
        cost = cost - 3
    if c.size >= 4 and sponsor(s, p, 29):
        cost = cost - 4
    let f = folder(s, id)
    if f >= 0:
        cost = cost + f + 1
    if cost < 0:
        cost = 0
    return cost

fun available_card(Match s, Int p, Int id, Int action) -> Bool:
    if id < 0 or id >= 212:
        return false
    if s.owner[id] == 2 + p:
        return true
    return s.zoos[p].upgraded[action] == 1 and s.owner[id] == 1 and within_reputation(s, p, id)

fun can_animal(Match s, Int p, Int id, Int housing) -> Bool:
    if id < 0 or id >= 128:
        return false
    if !available_card(s, p, id, 0):
        return false
    let c = card_data(id)
    if c.condition >= 0 and s.zoos[p].icons[c.condition] < c.threshold:
        if !sponsor(s, p, 62):
            return false
    if sponsor(s, p, 26):
        if s.zoos[p].charges[26] == 1 and c.size >= 4:
            return false
        if s.zoos[p].charges[26] == 2 and c.size <= 2:
            return false
    if s.zoos[p].money < animal_cost(s, p, id) + reserve(s, p):
        return false
    if housing == -1:
        if c.ability != 9:
            return false
        let host = 0
        while host < 128:
            if s.owner[host] == 4 + p and card_data(host).category == 1 and card_data(host).size >= c.size:
                return true
            host = host + 1
        return false
    if housing < 0 or housing >= s.zoos[p].buildings:
        return false
    let k = s.zoos[p].kinds[housing]
    if c.category == 6:
        return k == 8 and s.zoos[p].occupants[housing] < 3
    if k <= 5:
        if k < c.size or s.zoos[p].occupants[housing] != 0:
            return false
    else:
        if !((k == 9 and c.category == 4) or (k == 10 and c.category == 0)):
            return false
        if s.zoos[p].occupants[housing] + c.parameter > 5:
            return false
    if !sponsor(s, p, 18):
        if enclosure_water(s.zoos[p], housing, 2) < c.water or enclosure_water(s.zoos[p], housing, 1) < c.rock:
            return false
    return true

fun add_icons(Match s, Int p, Card c, Int sign):
    s.zoos[p].icons[c.category] = s.zoos[p].icons[c.category] + sign
    if c.continent >= 0:
        s.zoos[p].icons[7 + c.continent] = s.zoos[p].icons[7 + c.continent] + sign
    s.zoos[p].icons[13] = s.zoos[p].icons[13] + c.rock * sign
    s.zoos[p].icons[14] = s.zoos[p].icons[14] + c.water * sign

# Deterministic simultaneous sponsor reactions; interactive decisions are effects.
fun reactions(Match s, Int p, Card c):
    if sponsor(s, p, 1) and c.category == 0:
        gain_reputation(s, p, 1)
    if c.continent >= 0:
        let expert = 9 + c.continent
        if sponsor(s, p, expert):
            if c.continent == 0:
                enqueue(s, 4, p, 1, true)
            if c.continent == 1:
                enqueue(s, 18, p, 6, false)
            if c.continent == 2:
                enqueue(s, 18, p, 7, false)
            if c.continent == 3:
                enqueue(s, 19, p, 1, false)
            if c.continent == 4:
                enqueue(s, 18, p, 1, false)
    let category = c.category
    if category < 5:
        if sponsor(s, p, 42 + category):
            gain_appeal(s.zoos[p], 2)
        let who = 0
        while who < 2:
            if sponsor(s, who, 35 + category):
                s.zoos[who].money = s.zoos[who].money + 3
            who = who + 1
    if sponsor(s, p, 47) and category == 3:
        gain_x(s.zoos[p], 1)
    if sponsor(s, p, 48) and category == 0:
        enqueue(s, 29, p, 2, false)
    if sponsor(s, p, 49) and category == 4:
        enqueue(s, 24, p, 2, false)
    if sponsor(s, p, 51) and category == 2:
        enqueue(s, 11, p, s.zoos[p].icons[2], false)
    if sponsor(s, p, 52) and category == 1 and s.zoos[p].charges[52] > 0:
        enqueue(s, 34, p, 1, false)
    if sponsor(s, p, 61):
        gain_appeal(s.zoos[p], 1)
        s.zoos[p].money = s.zoos[p].money + 2

fun play_animal(Match s, Int p, Int id, Int housing):
    let c = card_data(id)
    s.zoos[p].money = s.zoos[p].money - animal_cost(s, p, id)
    remove_display(s, id)
    s.owner[id] = 4 + p
    s.zoos[p].housing[id] = housing
    if housing >= 0:
        let use = 1
        if s.zoos[p].kinds[housing] >= 9:
            use = c.parameter
        s.zoos[p].occupants[housing] = s.zoos[p].occupants[housing] + use
    add_icons(s, p, c, 1)
    if c.category != 6:
        gain_appeal(s.zoos[p], c.appeal)
    gain_conservation(s, p, c.conservation)
    gain_reputation(s, p, c.reputation)
    reactions(s, p, c)
    let after = c.ability == 1 or c.ability == 3 or c.ability == 4 or c.ability == 6
    enqueue(s, c.ability, p, c.parameter, after)

fun smallest_enclosure(Match s, Int p, Card c) -> Int:
    let best = -1
    let i = 0
    while i < s.zoos[p].buildings:
        let kind = s.zoos[p].kinds[i]
        if kind >= c.size and kind <= 5 and s.zoos[p].occupants[i] > 0:
            if best == -1:
                best = i
            else:
                if kind < s.zoos[p].kinds[best]:
                    best = i
        i = i + 1
    let matching = -1
    i = 0
    while i < s.zoos[p].buildings:
        let kind = s.zoos[p].kinds[i]
        if kind >= c.size and kind <= 5 and s.zoos[p].occupants[i] > 0:
            if enclosure_water(s.zoos[p], i, 2) >= c.water and enclosure_water(s.zoos[p], i, 1) >= c.rock:
                if matching == -1:
                    matching = i
                else:
                    if kind < s.zoos[p].kinds[matching]:
                        matching = i
        i = i + 1
    if matching >= 0:
        return matching
    return best

fun release_animal(Match s, Int p, Int id):
    let c = card_data(id)
    let h = s.zoos[p].housing[id]
    if h >= 0 and s.zoos[p].kinds[h] >= 8:
        let amount = 1
        if s.zoos[p].kinds[h] >= 9:
            amount = c.parameter
        s.zoos[p].occupants[h] = s.zoos[p].occupants[h] - amount
    else:
        let smallest = smallest_enclosure(s, p, c)
        if smallest >= 0:
            s.zoos[p].occupants[smallest] = 0
    gain_appeal(s.zoos[p], 0 - c.appeal)
    add_icons(s, p, c, -1)
    s.owner[id] = 6
    s.zoos[p].housing[id] = -1

fun sponsor_level(Int id) -> Int:
    return card_data(id).level

fun can_sponsor(Match s, Int p, Int id, Int anchor, Int rot) -> Bool:
    if id < 128 or id >= 192:
        return false
    if !available_card(s, p, id, 4):
        return false
    let f = folder(s, id)
    if f >= 0 and s.zoos[p].money < f + 1 + reserve(s, p):
        return false
    let n = id - 128
    if n >= 42 and n <= 56:
        return can_build(s, p, 11 + n - 42, anchor, rot, true)
    return true

fun play_sponsor(Match s, Int p, Int id, Int anchor, Int rot):
    let n = id - 128
    let f = folder(s, id)
    if f >= 0:
        s.zoos[p].money = s.zoos[p].money - f - 1
    remove_display(s, id)
    s.owner[id] = 4 + p
    let c = card_data(id)
    add_icons(s, p, c, 1)
    reactions(s, p, c)
    if n >= 42 and n <= 56:
        build(s, p, 11 + n - 42, anchor, rot, true)
    # The 64 sponsor instances are retained. Individual approximations are
    # documented in README; these branches encode distinct official categories.
    if n == 0:
        draw_hand(s, p, 1)
    if n == 2:
        s.zoos[p].money = s.zoos[p].money + 2
    if n == 3:
        s.zoos[p].money = s.zoos[p].money + s.zoos[p].icons[12] * 2
    if n == 4 or n == 25:
        gain_reputation(s, p, 2)
    if n == 4 or n == 60:
        gain_conservation(s, p, 1)
    if n == 5:
        gain_appeal(s.zoos[p], s.zoos[p].supported * 2)
    if n == 6 or n == 21:
        let amount = 0
        let i = 0
        while i < 12:
            if s.zoos[p].icons[i] > 0:
                amount = amount + 1
            i = i + 1
        amount = amount / 2
        gain_conservation(s, p, amount)
        s.zoos[1 - p].money = s.zoos[1 - p].money + amount * 2
    if n == 7:
        gain_appeal(s.zoos[p], s.zoos[p].icons[12])
    if n == 8 or n == 23 or n == 24:
        gain_x(s.zoos[p], 1)
    if n >= 9 and n <= 13:
        gain_appeal(s.zoos[p], s.zoos[p].icons[7 + (n - 9) % 5])
    if n == 14 or n == 17:
        s.zoos[p].charges[n] = 2
    if n == 15:
        enqueue(s, 10, p, 1, false)
    if n == 18:
        s.zoos[p].money = s.zoos[p].money + 2 * (s.zoos[p].icons[13] + s.zoos[p].icons[14])
    if n == 19:
        s.zoos[p].money = s.zoos[p].money + 3
    if n == 26:
        s.zoos[p].charges[n] = 1
        enqueue(s, 11, p, 3, false)
    if n == 27 or n == 28:
        s.zoos[p].money = s.zoos[p].money + 2
    if n == 29:
        gain_appeal(s.zoos[p], 2)
    if n >= 30 and n <= 34:
        gain_appeal(s.zoos[p], s.zoos[p].icons[(n - 30) % 5])
    if n == 40:
        gain_appeal(s.zoos[p], s.zoos[p].icons[14])
    if n == 41:
        gain_appeal(s.zoos[p], (s.zoos[p].icons[13] / 2) * 3)
    if n == 52:
        s.zoos[p].charges[n] = 3
    if n == 53:
        gain_reputation(s, p, 1)
        gain_conservation(s, p, 1)
        draw_hand(s, p, 1)
    if n == 54 or n == 55:
        gain_appeal(s.zoos[p], 4)
    if n == 60:
        gain_appeal(s.zoos[p], 1)
    if n == 61:
        s.zoos[p].money = s.zoos[p].money + 2
    if n == 62:
        enqueue(s, 35, p, 5, false)
    if n == 20 or n == 22 or n == 57 or n == 58 or n == 59 or n == 63:
        gain_appeal(s.zoos[p], 1)

# PLACEHOLDER: rules.pdf pp.15-16 and glossary p.1: thresholds 2,4,5,
# ordinary rewards 2,4,5; releases use sizes 2,3,4+ and rewards 3,4,5.
fun can_project(Match s, Int p, Int project, Int level, Int animal) -> Bool:
    if project < 0 or project >= 32 or level < 0 or level >= 3:
        return false
    if s.zoos[p].supported >= 7:
        return false
    if s.projects[project].claimed[level] != -1:
        return false
    let i = 0
    while i < 3:
        if s.projects[project].claimed[i] == p and !sponsor(s, p, 23):
            return false
        i = i + 1
    let kind = s.projects[project].kind
    if s.projects[project].active == 0:
        if project < 12:
            return false
        if !available_card(s, p, 192 + project - 12, 3):
            return false
    if kind == 1:
        if animal < 0 or animal >= 128:
            return false
        if s.owner[animal] != 4 + p:
            return false
        let c = card_data(animal)
        let required = 4 - level
        if level == 0:
            return c.size >= 4
        return c.size == required
    let required = 5 - level
    if level == 2:
        required = 2
    if kind == 2:
        required = 3
    return s.zoos[p].icons[s.projects[project].icon] >= required

fun support(Match s, Int p, Int project, Int level, Int animal, Int bonus):
    if s.projects[project].active == 0:
        let card = 192 + project - 12
        remove_display(s, card)
        s.owner[card] = 9
        if s.project_row[1] >= 0:
            let old = s.project_row[1]
            s.projects[old].active = 0
            s.owner[192 + old - 12] = 6
        s.project_row[1] = s.project_row[0]
        s.project_row[0] = project
        s.projects[project].active = 1
        if s.projects[project].kind == 1:
            gain_reputation(s, p, 1)
    s.projects[project].claimed[level] = p
    s.zoos[p].supported = s.zoos[p].supported + 1
    s.zoos[p].activated[bonus] = 1
    if s.projects[project].kind == 1:
        release_animal(s, p, animal)
        gain_conservation(s, p, 5 - level)
    else:
        let award = 5 - level
        if level == 2:
            award = 2
        if s.projects[project].kind == 2:
            award = 2
            if level == 2:
                award = 1
            if level != 1:
                gain_reputation(s, p, 2)
        gain_conservation(s, p, award)
    if bonus == 0:
        draw_hand(s, p, 1)
    if bonus == 1:
        enqueue(s, 35, p, 2, false)
    if bonus == 2:
        s.zoos[p].money = s.zoos[p].money + 5
    if bonus == 3:
        gain_conservation(s, p, 1)
    if bonus == 4:
        gain_reputation(s, p, 2)
    if bonus == 5:
        s.zoos[p].money = s.zoos[p].money + 12
    if bonus == 6:
        gain_x(s.zoos[p], 3)

fun donation_cost(Int step) -> Int:
    if step == 0:
        return 5
    if step == 1:
        return 7
    if step == 2:
        return 10
    return 12

fun task_cost(Match s, Int p, Int task) -> Int:
    if task == 3 and sponsor(s, p, 2):
        return 4
    return task + 2

fun worker_cost(Zoo z, Int task) -> Int:
    if z.deployed[task] == 0:
        return 1
    if z.deployed[task] == 1:
        return 2
    return 5

fun task_unused(Match s, Int task) -> Bool:
    let bit = 1
    let i = 0
    while i < task:
        bit = bit * 2
        i = i + 1
    return (s.used_kinds / bit) % 2 == 0

fun mark_task(Match s, Int task):
    let bit = 1
    let i = 0
    while i < task:
        bit = bit * 2
        i = i + 1
    s.used_kinds = s.used_kinds + bit

fun can_begin(Match s, Int who, Int slot, Int boost, Int copies, Bool alternative) -> Bool:
    if s.stage != 0 or !ready(s) or s.finished == 1 or !s.effects.empty():
        return false
    if who != s.turn or slot < 0 or slot >= 5 or boost < 0 or boost > s.zoos[who].xtokens:
        return false
    let kind = s.zoos[who].slots[slot]
    if copies < 0 or copies > s.zoos[who].multiplier[kind]:
        return false
    if alternative:
        return boost == 0 and s.zoos[who].xtokens < 5
    if kind == 0 and slot + 1 + boost - s.zoos[who].constriction[kind] * 2 < 2:
        return false
    return slot + 1 + boost - s.zoos[who].constriction[kind] * 2 > 0

fun begin(Match s, Int slot, Int boost, Int copies, Bool alternative):
    let p = s.turn
    s.action = s.zoos[p].slots[slot]
    s.action_owner = p
    s.strength = slot + 1 + boost - 2 * s.zoos[p].constriction[s.action]
    s.zoos[p].xtokens = s.zoos[p].xtokens - boost
    s.repeated = copies
    s.zoos[p].multiplier[s.action] = s.zoos[p].multiplier[s.action] - copies
    s.performed = 0
    s.used_kinds = 0
    s.donations = 0
    s.budget = s.strength
    s.stage = 1
    if s.action == 0:
        s.budget = 1
        if s.strength >= 5 or (s.strength >= 4 and s.zoos[p].upgraded[0] == 1):
            s.budget = 2
        if s.strength >= 5:
            if s.zoos[p].upgraded[0] == 1:
                gain_reputation(s, p, 1)
    if s.action == 1:
        advance_break(s, 2)
        s.budget = (s.strength + 1) / 2
        if s.budget > 3:
            s.budget = 3
        if s.zoos[p].upgraded[1] == 1:
            s.budget = s.budget + 1
    if s.action == 4 and s.zoos[p].upgraded[4] == 1:
        s.budget = s.budget + 1
    if alternative:
        s.stage = 2
        gain_x(s.zoos[p], 1 + copies)
        shift_card(s.zoos[p], s.action)
        s.zoos[p].venom[s.action] = 0
        s.zoos[p].constriction[s.action] = 0
        s.repeated = 0

fun running(Match s, Int action) -> Bool:
    return s.stage == 1 and s.action == action and s.effects.empty() and ready(s)

fun can_build_action(Match s, Int kind, Int cell, Int rotation) -> Bool:
    if !running(s, 2):
        return false
    if kind < 1 or kind > 10 or building_size(kind) > s.budget:
        return false
    let p = s.turn
    if s.zoos[p].upgraded[2] == 0:
        if s.performed > 0 or kind >= 9:
            return false
    let mask = 1
    let i = 0
    while i < kind:
        mask = mask * 2
        i = i + 1
    if (s.used_kinds / mask) % 2 != 0:
        return false
    return can_build(s, p, kind, cell, rotation, false)

fun finish_action(Match s):
    let p = s.turn
    if s.action == 1 and s.performed != 100:
        # Cards I at strengths 1,3,5 and Cards II at every strength discard one.
        if s.zoos[p].upgraded[1] == 1 or s.strength % 2 == 1:
            enqueue(s, 36, p, 1, false)
    if s.action == 0 and sponsor(s, p, 27):
        enqueue(s, 11, p, 1, false)
    if s.repeated > 0:
        s.repeated = s.repeated - 1
        s.budget = s.strength
        s.performed = 0
        s.used_kinds = 0
        s.donations = 0
        if s.action == 0:
            s.budget = 2
        if s.action == 1:
            advance_break(s, 2)
            s.budget = 3
    else:
        shift_card(s.zoos[s.action_owner], s.action)
        if s.zoos[p].venom[s.action] == 0:
            let i = 0
            let poisoned = false
            while i < 5:
                if s.zoos[p].venom[i] == 1:
                    poisoned = true
                i = i + 1
            if poisoned:
                s.zoos[p].money = s.zoos[p].money - 2
        s.zoos[p].venom[s.action] = 0
        s.zoos[p].constriction[s.action] = 0
        while !s.deferred.empty():
            s.effects.append(s.deferred.pop())
        s.stage = 2

fun income_value(Int appeal) -> Int:
    # PLACEHOLDER: rulebook p.18 states 7 appeal yields 11; extrapolated
    # monotone income schedule, capped at 35 (authorized approximation).
    let value = 7 + (appeal * 4) / 7
    if value > 35:
        value = 35
    return value

fun kiosk_income(Zoo z) -> Int:
    let result = 0
    let k = 0
    while k < z.buildings:
        if z.kinds[k] == 6:
            let b = 0
            while b < z.buildings:
                if b != k and z.kinds[b] != 6:
                    if z.kinds[b] >= 7 or z.occupants[b] > 0:
                        let found = false
                        let i = 0
                        while i < 72:
                            if z.cells[i] == k:
                                let j = 0
                                while j < 72:
                                    if z.cells[j] == b and adjacent(i, j):
                                        found = true
                                    j = j + 1
                            i = i + 1
                        if found:
                            result = result + 1
                b = b + 1
        k = k + 1
    return result

fun start_break(Match s):
    let p = 0
    while p < 2:
        let i = 0
        while i < 5:
            s.zoos[p].venom[i] = 0
            s.zoos[p].constriction[i] = 0
            s.zoos[p].multiplier[i] = 0
            s.partner_supply[i] = 1
            i = i + 1
        i = 0
        while i < 3:
            s.university_supply[i] = 1
            i = i + 1
        i = 0
        while i < 4:
            s.zoos[p].deployed[i] = 0
            i = i + 1
        s.zoos[p].workers = s.zoos[p].hired
        p = p + 1
    let i = 0
    while i < 2:
        if s.display[i] >= 0:
            s.owner[s.display[i]] = 6
            s.display[i] = -1
        i = i + 1
    replenish(s)
    s.income_player = s.turn
    s.stage = 3

fun take_income(Match s, Int p):
    s.zoos[p].money = s.zoos[p].money + income_value(s.zoos[p].appeal) + kiosk_income(s.zoos[p])
    if sponsor(s, p, 0):
        draw_hand(s, p, 1)
    if sponsor(s, p, 5):
        gain_conservation(s, p, 1)
    if sponsor(s, p, 8):
        gain_x(s.zoos[p], 1)
    if sponsor(s, p, 19):
        s.zoos[p].money = s.zoos[p].money + 3
    let n = 30
    while n < 35:
        if sponsor(s, p, n):
            let count = s.zoos[p].icons[(n - 30) % 5]
            if count > 0:
                let amount = 3
                if count >= 3:
                    amount = 6
                if count >= 5:
                    amount = 9
                s.zoos[p].money = s.zoos[p].money + amount
        n = n + 1
    if s.zoos[p].activated[0] == 1:
        draw_hand(s, p, 1)
    if s.zoos[p].activated[1] == 1:
        s.zoos[p].money = s.zoos[p].money + 2
    if s.zoos[p].activated[2] == 1:
        s.zoos[p].money = s.zoos[p].money + 5

fun target_number(Int conservation) -> Int:
    # PLACEHOLDER: rulebook p.19 fixes 16->76,18->70,20->64.
    # Approximation preserves those examples, caps the lower end at 114.
    let value = 124 - conservation * 3
    if value > 114:
        value = 114
    return value

fun crossing(Match s) -> Bool:
    return s.zoos[0].appeal >= target_number(s.zoos[0].conservation) or s.zoos[1].appeal >= target_number(s.zoos[1].conservation)

fun final_points(Match s, Int p, Int card) -> Int:
    let metric = 0
    if card == 0:
        let i = 0
        while i < 128:
            if s.owner[i] == 4 + p and card_data(i).size >= 4:
                metric = metric + 1
            i = i + 1
        if metric >= 5:
            return 4
        if metric >= 4:
            return 3
        if metric >= 2:
            return 2
        return metric
    if card == 2:
        let i = 128
        while i < 192:
            if s.owner[i] == 4 + p:
                metric = metric + 1
            i = i + 1
        if metric >= 10:
            return 4
        if metric >= 8:
            return 3
        if metric >= 6:
            return 2
        if metric >= 3:
            return 1
        return 0
    # PLACEHOLDER: rulebook p.19, glossary p.8. Remaining nine scoring
    # cards cycle supported projects, category variety, buildings, reputation.
    if card % 4 == 0:
        metric = s.zoos[p].supported
    if card % 4 == 1:
        metric = s.zoos[p].buildings / 3
    if card % 4 == 2:
        metric = s.zoos[p].reputation / 3
    if card % 4 == 3:
        let i = 0
        while i < 7:
            if s.zoos[p].icons[i] > 0:
                metric = metric + 1
            i = i + 1
    if metric > 4:
        metric = 4
    return metric

fun score(Match s):
    let p = 0
    while p < 2:
        let i = 0
        while i < 11:
            if s.zoos[p].finals[i] == 1:
                gain_conservation(s, p, final_points(s, p, i))
            i = i + 1
        # Endgame sponsors: data-complete generic thresholds keep all instances.
        i = 0
        while i < 64:
            if sponsor(s, p, i) and i != 5:
                if s.zoos[p].icons[i % 15] >= 3:
                    gain_conservation(s, p, 1)
            i = i + 1
        s.victory[p] = s.zoos[p].appeal - target_number(s.zoos[p].conservation)
        p = p + 1
    s.winner = -1
    if s.victory[0] > s.victory[1]:
        s.winner = 0
    if s.victory[1] > s.victory[0]:
        s.winner = 1
    if s.victory[0] == s.victory[1]:
        if s.zoos[0].supported > s.zoos[1].supported:
            s.winner = 0
        if s.zoos[1].supported > s.zoos[0].supported:
            s.winner = 1
    s.effects.clear()
    s.finished = 1
    s.stage = 5

fun complete_turn(Match s):
    replenish(s)
    if s.final_remaining >= 0:
        s.final_remaining = s.final_remaining - 1
        if s.final_remaining == 0:
            if s.discard_milestone == 0:
                s.discard_milestone = 1
            if ready(s):
                score(s)
            else:
                s.stage = 4
            return
    if s.final_remaining < 0 and crossing(s):
        s.final_remaining = 1
        s.final_trigger = s.turn
    if s.break_left == 0:
        start_break(s)
    else:
        s.turn = 1 - s.turn
        s.turns = s.turns + 1
        s.stage = 0
        s.action = -1

# Low-level invariant checks run after every fuzzed legal transition.
fun invariant(Match s) -> Bool:
    if s.turn < 0 or s.turn > 1 or s.break_left < 0 or s.break_left > 9:
        return false
    let p = 0
    while p < 2:
        let z = s.zoos[p]
        if z.money < 0 or z.appeal < 0 or z.appeal > 113 or z.conservation < 0 or z.conservation > 41:
            return false
        if z.xtokens < 0 or z.xtokens > 5 or z.hired < 1 or z.hired > 4 or z.workers < 0 or z.workers > z.hired:
            return false
        let i = 0
        while i < 5:
            let j = i + 1
            if z.slots[i] < 0 or z.slots[i] >= 5:
                return false
            while j < 5:
                if z.slots[i] == z.slots[j]:
                    return false
                j = j + 1
            i = i + 1
        i = 0
        while i < 72:
            if z.cells[i] < -1 or z.cells[i] >= z.buildings:
                return false
            i = i + 1
        p = p + 1
    let i = 0
    while i < 6:
        if s.display[i] >= 0:
            if s.display[i] >= 212 or s.owner[s.display[i]] != 1:
                return false
            let j = i + 1
            while j < 6:
                if s.display[i] == s.display[j]:
                    return false
                j = j + 1
        i = i + 1
    return true

@classes
act play() -> Game:
    frm state : Match
    while state.finished == 0:
        actions:
            act begin_action(Int player, Int slot, Int boost, Int copies, Bool alternative) {can_begin(state, player, slot, boost, copies, alternative)}
                begin(state, slot, boost, copies, alternative)

            act build_tile(Int kind, Int cell, Int rotation) {can_build_action(state, kind, cell, rotation)}
                build(state, state.turn, kind, cell, rotation, false)
                state.budget = state.budget - building_size(kind)
                state.performed = state.performed + 1
                let mask = 1
                let i = 0
                while i < kind:
                    mask = mask * 2
                    i = i + 1
                state.used_kinds = state.used_kinds + mask
                if sponsor(state, state.turn, 16):
                    enqueue(state, 35, state.turn, kind, false)

            act animal(Int card, Int enclosure) {running(state, 0) and state.budget > 0 and can_animal(state, state.turn, card, enclosure)}
                play_animal(state, state.turn, card, enclosure)
                state.budget = state.budget - 1
                state.performed = state.performed + 1

            act draw_card(Int card) {running(state, 1) and state.budget > 0 and available_card(state, state.turn, card, 1) and state.owner[card] == 1}
                remove_display(state, card)
                state.owner[card] = 2 + state.turn
                state.budget = state.budget - 1
                state.performed = state.performed + 1

            act draw_deck() {running(state, 1) and state.budget > 0}
                draw_hand(state, state.turn, 1)
                state.budget = state.budget - 1
                state.performed = state.performed + 1

            act snap(Int card) {running(state, 1) and state.performed == 0 and card >= 0 and card < 212 and folder(state, card) >= 0 and state.strength >= 5 - state.zoos[state.turn].upgraded[1] * 2}
                remove_display(state, card)
                state.owner[card] = 2 + state.turn
                state.budget = 0
                state.performed = 100

            act sponsor_card(Int card, Int cell, Int rotation) {running(state, 4) and can_sponsor(state, state.turn, card, cell, rotation) and sponsor_level(card) <= state.budget and (state.performed == 0 or state.zoos[state.turn].upgraded[4] == 1)}
                play_sponsor(state, state.turn, card, cell, rotation)
                state.budget = state.budget - sponsor_level(card)
                state.performed = state.performed + 1

            act sponsor_money() {running(state, 4) and state.performed == 0}
                advance_break(state, state.strength)
                state.zoos[state.turn].money = state.zoos[state.turn].money + state.strength * (1 + state.zoos[state.turn].upgraded[4])
                state.performed = 1
                state.budget = 0

            act association(Int task, Int choice) {running(state, 3) and task >= 0 and task < 3 and task_unused(state, task) and choice >= 0 and choice < 5 and state.budget >= task_cost(state, state.turn, task) and state.zoos[state.turn].workers >= worker_cost(state.zoos[state.turn], task) and (state.performed == 0 or state.zoos[state.turn].upgraded[3] == 1) and (task == 0 or (task == 1 and state.partner_supply[choice] == 1 and state.zoos[state.turn].partners[choice] == 0 and total(state.zoos[state.turn].partners) < 2 + 2 * state.zoos[state.turn].upgraded[3]) or (task == 2 and choice < 3 and state.university_supply[choice] == 1 and state.zoos[state.turn].universities[choice] == 0))}
                let p = state.turn
                let workers = worker_cost(state.zoos[p], task)
                mark_task(state, task)
                state.zoos[p].workers = state.zoos[p].workers - workers
                state.zoos[p].deployed[task] = state.zoos[p].deployed[task] + workers
                state.budget = state.budget - task_cost(state, p, task)
                state.performed = state.performed + 1
                if task == 0:
                    gain_reputation(state, p, 2)
                if task == 1:
                    state.partner_supply[choice] = 0
                    state.zoos[p].partners[choice] = 1
                    state.zoos[p].icons[7 + choice] = state.zoos[p].icons[7 + choice] + 1
                    if total(state.zoos[p].partners) == 2:
                        enqueue(state, 30, p, 1, false)
                    if total(state.zoos[p].partners) == 3:
                        enqueue(state, 10, p, 1, false)
                    if total(state.zoos[p].partners) == 4:
                        gain_conservation(state, p, 2)
                if task == 2:
                    state.university_supply[choice] = 0
                    state.zoos[p].universities[choice] = 1
                    if choice == 0:
                        gain_reputation(state, p, 1)
                    if choice == 1:
                        state.zoos[p].icons[12] = state.zoos[p].icons[12] + 2
                    if choice == 2:
                        state.zoos[p].icons[12] = state.zoos[p].icons[12] + 1
                        gain_reputation(state, p, 2)
                    if state.zoos[p].universities[0] + state.zoos[p].universities[1] + state.zoos[p].universities[2] == 2:
                        enqueue(state, 30, p, 1, false)
                    if state.zoos[p].universities[0] + state.zoos[p].universities[1] + state.zoos[p].universities[2] == 3:
                        gain_conservation(state, p, 2)

            act conservation_project(Int project, Int level, Int animal_card, Int bonus) {running(state, 3) and task_unused(state, 3) and state.budget >= task_cost(state, state.turn, 3) and state.zoos[state.turn].workers >= worker_cost(state.zoos[state.turn], 3) and bonus >= 0 and bonus < 7 and state.zoos[state.turn].activated[bonus] == 0 and can_project(state, state.turn, project, level, animal_card) and (state.performed == 0 or state.zoos[state.turn].upgraded[3] == 1)}
                let p = state.turn
                let workers = worker_cost(state.zoos[p], 3)
                mark_task(state, 3)
                state.zoos[p].workers = state.zoos[p].workers - workers
                state.zoos[p].deployed[3] = state.zoos[p].deployed[3] + workers
                state.budget = state.budget - task_cost(state, p, 3)
                state.performed = state.performed + 1
                support(state, p, project, level, animal_card, bonus)

            act donate() {running(state, 3) and state.performed > 0 and state.donations == 0 and state.zoos[state.turn].upgraded[3] == 1 and state.zoos[state.turn].money >= donation_cost(state.donation_index) + reserve(state, state.turn)}
                state.zoos[state.turn].money = state.zoos[state.turn].money - donation_cost(state.donation_index)
                state.donation_index = state.donation_index + 1
                state.donations = 1
                gain_conservation(state, state.turn, 1)

            act end_action() {state.stage == 1 and ready(state) and state.performed > 0 and state.effects.empty() and (state.action != 1 or state.budget == 0)}
                finish_action(state)

            act discard_final(Int player, Int card) {player >= 0 and player < 2 and card >= 0 and card < 11 and state.discard_milestone == 1 and state.zoos[player].finals[card] == 1 and final_count(state.zoos[player]) > 1}
                state.zoos[player].finals[card] = 0
                state.final_owner[card] = 2
                if state.stage == 4 and ready(state):
                    score(state)

            act effect(Int option, Int target, Int value) {ready(state) and !state.effects.empty() and option >= 0 and option <= 5 and target >= 0 and target < 212 and value >= 0 and value < 72}
                let e = state.effects.pop()
                let p = e.player
                let kind = e.kind
                let amount = e.amount
                # Deterministic fallback choices never invent additional effects.
                if kind == 10:
                    if state.zoos[p].hired < 4:
                        state.zoos[p].hired = state.zoos[p].hired + 1
                        state.zoos[p].workers = state.zoos[p].workers + 1
                if kind == 30 or kind == 31:
                    let card = target % 5
                    if kind == 31 and option == 1 and state.zoos[p].hired < 4:
                        state.zoos[p].hired = state.zoos[p].hired + 1
                        state.zoos[p].workers = state.zoos[p].workers + 1
                    else:
                        state.zoos[p].upgraded[card] = 1
                if kind == 32:
                    if option == 0:
                        state.zoos[p].money = state.zoos[p].money + 5
                    else:
                        let tile = amount + option - 1
                        if tile >= 0 and tile < 4 and state.bonus_tiles[tile] > 0:
                            state.bonus_tiles[tile] = 0
                            enqueue(state, 18, p, 1 + tile, false)
                if kind == 4 or kind == 3:
                    let card = target % 5
                    if kind == 4 or option == 0:
                        shift_card(state.zoos[p], card)
                    else:
                        let at = position(state.zoos[p], card) - 1
                        while at < 4:
                            state.zoos[p].slots[at] = state.zoos[p].slots[at + 1]
                            at = at + 1
                        state.zoos[p].slots[4] = card
                if kind == 2 or kind == 8:
                    let project = target % 12
                    if state.projects[project].active == 0:
                        state.projects[project].active = 1
                        state.project_row[0] = project
                if kind == 5 or kind == 25:
                    let other = 1 - p
                    if state.zoos[other].appeal >= 5 and !sponsor(state, other, 24):
                        if state.zoos[other].appeal > state.zoos[p].appeal or state.zoos[other].conservation > state.zoos[p].conservation:
                            let n = 0
                            while n < amount and n < 5:
                                let slot = n
                                if kind == 5:
                                    slot = 4 - n
                                let card = state.zoos[other].slots[slot]
                                if kind == 5:
                                    state.zoos[other].constriction[card] = 1
                                else:
                                    state.zoos[other].venom[card] = 1
                                n = n + 1
                if kind == 7:
                    if option == 0:
                        let f = folder(state, target)
                        if f >= 0:
                            state.owner[target] = 6
                            state.display[f] = -1
                            replenish(state)
                    else:
                        if state.owner[target] == 2 + p:
                            state.owner[target] = 6
                            draw_hand(state, p, 1)
                    if amount > 1:
                        enqueue(state, kind, p, amount - 1, false)
                if kind == 11 or kind == 21 or kind == 28 or kind == 29:
                    let kept = 0
                    let n = 0
                    while n < amount:
                        let card = -1
                        if kind == 21:
                            let j = 0
                            while j < 212 and card == -1:
                                if state.owner[j] == 6:
                                    card = j
                                j = j + 1
                        else:
                            card = draw_id(state)
                        if card >= 0:
                            let keep = kind == 28 or (kind == 11 and card < 128 and kept == 0) or (kind == 21 and kept == 0) or (kind == 29 and n < amount / 2)
                            if keep:
                                state.owner[card] = 2 + p
                                kept = kept + 1
                            else:
                                state.owner[card] = 6
                        n = n + 1
                if kind == 13:
                    advance_break(state, amount)
                    state.zoos[p].money = state.zoos[p].money + amount
                if kind == 14:
                    state.zoos[p].multiplier[target % 5] = state.zoos[p].multiplier[target % 5] + 1
                if kind == 15:
                    if can_build(state, p, 10, value, option, true):
                        build(state, p, 10, value, option, true)
                if kind == 16:
                    let count = 0
                    let i = 0
                    while i < 128:
                        if state.owner[i] == 4 + p and card_data(i).category == 6:
                            count = count + 1
                        i = i + 1
                    gain_appeal(state.zoos[p], count * 3)
                if kind == 17:
                    let other = 1 - p
                    if state.zoos[other].appeal >= 5 and !sponsor(state, other, 24):
                        if state.zoos[other].money >= 5:
                            state.zoos[other].money = state.zoos[other].money - 5
                            state.zoos[p].money = state.zoos[p].money + 5
                        else:
                            let i = 0
                            let taken = false
                            while i < 212 and !taken:
                                if state.owner[i] == 2 + other:
                                    state.owner[i] = 2 + p
                                    taken = true
                                i = i + 1
                if kind == 18 or kind == 35:
                    let building = 6 + option % 2
                    if kind == 35:
                        building = amount
                    if amount == 6 or amount == 7:
                        building = amount
                    if can_build(state, p, building, value, target % 12, true):
                        build(state, p, building, value, target % 12, true)
                    if kind == 18 and amount > 1 and amount < 6:
                        enqueue(state, 18, p, amount - 1, false)
                if kind == 19:
                    if state.owner[target] == 2 + p:
                        state.owner[target] = 7 + p
                        gain_appeal(state.zoos[p], 2)
                    if amount > 1:
                        enqueue(state, kind, p, amount - 1, false)
                if kind == 20:
                    let i = 0
                    let taken = false
                    while i < 11 and !taken:
                        if state.final_owner[i] == -1:
                            state.final_owner[i] = p
                            state.zoos[p].finals[i] = 1
                            taken = true
                        i = i + 1
                if kind == 22:
                    let f = folder(state, target)
                    if f >= 0:
                        state.display[f] = -1
                        state.owner[target] = 2 + p
                if kind == 23:
                    let i = 0
                    while i < 6:
                        let card = state.display[i]
                        if card >= 128 and card < 192:
                            state.owner[card] = 2 + p
                            state.display[i] = -1
                        i = i + 1
                if kind == 24:
                    if state.owner[target] == 2 + p:
                        state.owner[target] = 6
                        state.zoos[p].money = state.zoos[p].money + 4
                    if amount > 1:
                        enqueue(state, kind, p, amount - 1, false)
                if kind == 26:
                    let count = state.zoos[0].icons[7 + amount % 5] + state.zoos[1].icons[7 + amount % 5]
                    if count > 8:
                        count = 8
                    gain_appeal(state.zoos[p], count)
                if kind == 27:
                    gain_appeal(state.zoos[p], state.zoos[p].icons[2])
                if kind == 33:
                    let i = target % 128
                    if option != 0 and state.owner[i] == 4 + p and state.zoos[p].housing[i] != amount:
                        let c = card_data(i)
                        let b = amount
                        if b >= 0 and b < state.zoos[p].buildings:
                            let k = state.zoos[p].kinds[b]
                            if ((k == 9 and c.category == 4) or (k == 10 and c.category == 0)) and state.zoos[p].occupants[b] + c.parameter <= 5:
                                let old = smallest_enclosure(state, p, c)
                                if old >= 0:
                                    state.zoos[p].occupants[old] = 0
                                state.zoos[p].occupants[b] = state.zoos[p].occupants[b] + c.parameter
                                state.zoos[p].housing[i] = b
                                enqueue(state, 33, p, b, false)
                if kind == 34:
                    let card = 128 + target % 64
                    if state.owner[card] == 2 + p and state.zoos[p].money >= sponsor_level(card):
                        if can_sponsor(state, p, card, value, option):
                            state.zoos[p].money = state.zoos[p].money - sponsor_level(card)
                            state.zoos[p].charges[52] = state.zoos[p].charges[52] - 1
                            play_sponsor(state, p, card, value, option)
                if kind == 36:
                    if state.owner[target] == 2 + p:
                        state.owner[target] = 6
                    else:
                        let i = 0
                        let discarded = false
                        while i < 212 and !discarded:
                            if state.owner[i] == 2 + p:
                                state.owner[i] = 6
                                discarded = true
                            i = i + 1
                if kind == 1 or kind == 6 or kind == 12:
                    # Extra actions use this same transition machine, avoiding
                    # recursion in the coroutine and preserving the active actor.
                    let action_owner = p
                    let slot = target % 5
                    if kind == 12:
                        action_owner = 1 - p
                        slot = target % 3
                    let actor = state.turn
                    state.turn = p
                    begin(state, slot, 0, 0, false)
                    state.action_owner = action_owner
                    state.action = state.zoos[action_owner].slots[slot]
                    state.strength = slot + 1
                    state.turn = actor

            act discard_hand(Int player, Int card) {state.stage == 3 and ready(state) and player >= 0 and player < 2 and card >= 0 and card < 212 and state.owner[card] == 2 + player and hand_count(state, player) > 3 + 2 * state.zoos[player].universities[0]}
                state.owner[card] = 6

            act income() {state.stage == 3 and ready(state) and state.effects.empty() and hand_count(state, 0) <= 3 + 2 * state.zoos[0].universities[0] and hand_count(state, 1) <= 3 + 2 * state.zoos[1].universities[0]}
                take_income(state, state.income_player)
                replenish(state)
                if state.income_player == state.turn:
                    state.income_player = 1 - state.turn
                else:
                    if state.final_remaining < 0 and crossing(state):
                        state.final_remaining = 2
                        state.final_trigger = state.turn
                    state.breaks = state.breaks + 1
                    state.break_left = 9
                    state.turn = 1 - state.turn
                    state.turns = state.turns + 1
                    state.stage = 0
                    state.action = -1

            act end_turn() {state.stage == 2 and ready(state) and state.effects.empty() and state.deferred.empty()}
                complete_turn(state)
