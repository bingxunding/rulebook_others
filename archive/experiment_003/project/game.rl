# Root: The Law, October 13, 2025. Fixed standard two-player matchup.
# All placeholder definitions are centralized in this section.
# Suits: bird=0, fox=1, rabbit=2, mouse=3. Buildings: workshop=0,
# sawmill=1, recruiter=2; Eyrie roost=3. Locations are numbered row-major.
# PLACEHOLDER: Root_Base_Law_Oct_2025.pdf pp.3,24,27; d5: twelve
# clearings in a 4 by 3 arrangement, orthogonal paths, six enclosed forests.
# Rivers independently link the same orthogonal neighbours. Four R slots occupy clearings 0..3.
# PLACEHOLDER: Root_Base_Law_Oct_2025.pdf pp.3,24; d3: clearing suits mouse,rabbit,fox;
# slots 1,2,3 repeated. Twelve suit markers remain 4 of each suit.
fun suit(Int c) -> Int:
    return 3 - c % 3

fun slots(Int c) -> Int:
    return 1 + c % 3

fun ruin(Int c) -> Int:
    if c < 4:
        return 1
    return 0

fun adjacent(Int a, Int b) -> Bool:
    return (a / 4 == b / 4 and (a == b + 1 or b == a + 1)) or a == b + 4 or b == a + 4

fun river(Int a, Int b) -> Bool:
    return adjacent(a, b)

fun corner(Int c) -> Bool:
    return c == 0 or c == 3 or c == 8 or c == 11

# PLACEHOLDER: Root_Base_Law_Oct_2025.pdf pp.5-7; d3: six shared column wood costs 1,2,3;
# all eighteen building scores initially 1,2,3 repeated. d6: to preserve
# strictly greater points for more buildings (6.1), each track is 1..6.
# Changed entries (zero-based) 3,4,5: 1->4,2->5,3->6 on all three tracks.
fun wood_cost(Int column) -> Int:
    return column % 3 + 1

fun building_points(Int column) -> Int:
    return column + 1

# PLACEHOLDER: Root_Base_Law_Oct_2025.pdf pp.6-7; d3: seven roost scores initially 1,2,3;
# d6 preserves greater gains (7.1): 1..7 (indices3..6:1->4,2->5,3->6,1->7).
# Draw bonuses: numbers of icons on 18 cat and 7 roost spaces cycle 1,2,3.
fun draw_icons(Int column) -> Int:
    return column % 3 + 1

# PLACEHOLDER: Root_Base_Law_Oct_2025.pdf pp.3-4,24; d3: 45 craftable cards (54 minus five
# ambushes and four dominance), suits bird,fox,rabbit,mouse repeated;
# crafting icon counts 1,2,3; icon suits mouse,rabbit,fox,any repeated;
# effects immediate,persistent repeated. Immediate item/non-item effects cycle
# item,Favor; persistent categories cycle Eyrie Emigre,Armorers,extra-hit,ignore-hit,
# Master Engravers,Boat Builders (first-description order). Items cycle boots,bag,crossbow,hammer,
# sword,tea,coins (p.5 order). Item scores cycle 1,2,3; persistent amounts are defined below.
# Persistent cards of the same category have the same placeholder name.
fun card_suit(Int card) -> Int:
    if card < 45:
        return card % 4
    if card < 48:
        return 48 - card
    if card < 50:
        return 0
    return card - 50

fun effect(Int card) -> Int:
    if card % 2 == 0:
        if (card / 2) % 2 == 0:
            return 0
        return 1
    let index = (card / 2) % 6
    if index == 0:
        return 7
    if index == 1:
        return 6
    return index

fun icons(Int card) -> Int:
    return card % 3 + 1

fun icon_suit(Int card) -> Int:
    return 3 - card % 4

fun card_item(Int card) -> Int:
    return (card / 4) % 7

fun parameter(Int card) -> Int:
    return card % 3 + 1

# PLACEHOLDER: Root_Base_Law_Oct_2025.pdf pp.4,6; d3: the numeric
# amount field of the 22 persistent cards cycles 1,2,3 in card order.
fun effect_parameter(Int card) -> Int:
    return ((card - 1) / 2) % 3 + 1

# PLACEHOLDER: Root_Base_Law_Oct_2025.pdf pp.4,24; d3: missing face
# counts for the two dice cycle 1,2. Their three missing face values, in
# die/face order, cycle 1,2,3: die0=[1], die1=[2,3].
fun die_faces(Int index) -> Int:
    return index + 1

fun die_value(Int index, Int face) -> Int:
    if index == 0:
        return 1
    return face + 2

fun minimum(Int a, Int b) -> Int:
    if a < b:
        return a
    return b

fun matches(Int cardSuit, Int clearingSuit) -> Bool:
    return cardSuit == 0 or cardSuit == clearingSuit

cls Clearing:
    Int[2] warriors
    Int[4] buildings
    Int wood
    Bool keep

    fun init():
        self.warriors[0] = 0
        self.warriors[1] = 0
        let i = 0
        while i < 4:
            self.buildings[i] = 0
            i = i + 1
        self.wood = 0
        self.keep = false

cls State:
    Clearing[12] map
    # Card zones: 0 deck, 1 discard, 2/3 hand, 4/5 persistent area,
    # 6..9 decree columns, 10 removed (four dominance cards).
    Int[54] zone
    Int[50] deck
    Int deck_size
    Int[2] score
    Int[2] reserve
    Int[7] items
    Int[14] crafted_items
    Int[4] supply
    Int wood_supply
    Int first
    Int current
    Int stage
    Int winner
    Int keep_location
    Int setup_building
    Int leader
    Bool[4] available_leader
    Int[2] vizier
    Int[16] resolved
    Int column
    Int added
    Bool added_bird
    Int actions_left
    Bool recruited
    Int moves_left
    Int[12] activated
    Bool[54] effect_used
    Int shuffle_i
    Int shuffle_return
    Int draw_player
    Int draw_left
    Int draw_return
    Int battle_clearing
    Int attacker
    Int battle_return
    Int battle_step
    Int[2] hits
    Int[2] extra
    Int[2] ignore
    Bool[2] armor
    Int hospital_count
    Int hospital_location
    Bool despot_scored
    Bool ambushing
    Int favor_suit
    Int favor_return
    Int emigre_return
    Int emigre_destination
    Int hospital_return
    Int effect_player
    Bool[54] battle_used
    Int[12] wood_produced
    Int[12] recruit_placed
    Int build_location
    Int build_kind
    Int build_cost

    fun init():
        let clearing = 0
        while clearing < 12:
            self.map[clearing].init()
            clearing = clearing + 1
        let zero_zone = 0
        while zero_zone < 54:
            self.zone[zero_zone] = 0
            zero_zone = zero_zone + 1
        let zero_deck = 0
        while zero_deck < 50:
            self.deck[zero_deck] = 0
            zero_deck = zero_deck + 1
        self.deck_size = 0
        let zero_score = 0
        while zero_score < 2:
            self.score[zero_score] = 0
            zero_score = zero_score + 1
        let zero_reserve = 0
        while zero_reserve < 2:
            self.reserve[zero_reserve] = 0
            zero_reserve = zero_reserve + 1
        let zero_items = 0
        while zero_items < 7:
            self.items[zero_items] = 0
            zero_items = zero_items + 1
        let zero_crafted_items = 0
        while zero_crafted_items < 14:
            self.crafted_items[zero_crafted_items] = 0
            zero_crafted_items = zero_crafted_items + 1
        let zero_supply = 0
        while zero_supply < 4:
            self.supply[zero_supply] = 0
            zero_supply = zero_supply + 1
        self.wood_supply = 0
        self.first = 0
        self.current = 0
        self.stage = 0
        self.winner = 0
        self.keep_location = 0
        self.setup_building = 0
        self.leader = 0
        let zero_available_leader = 0
        while zero_available_leader < 4:
            self.available_leader[zero_available_leader] = false
            zero_available_leader = zero_available_leader + 1
        let zero_vizier = 0
        while zero_vizier < 2:
            self.vizier[zero_vizier] = 0
            zero_vizier = zero_vizier + 1
        let zero_resolved = 0
        while zero_resolved < 16:
            self.resolved[zero_resolved] = 0
            zero_resolved = zero_resolved + 1
        self.column = 0
        self.added = 0
        self.added_bird = false
        self.actions_left = 0
        self.recruited = false
        self.moves_left = 0
        let zero_activated = 0
        while zero_activated < 12:
            self.activated[zero_activated] = 0
            zero_activated = zero_activated + 1
        let zero_effect_used = 0
        while zero_effect_used < 54:
            self.effect_used[zero_effect_used] = false
            zero_effect_used = zero_effect_used + 1
        self.shuffle_i = 0
        self.shuffle_return = 0
        self.draw_player = 0
        self.draw_left = 0
        self.draw_return = 0
        self.battle_clearing = 0
        self.attacker = 0
        self.battle_return = 0
        self.battle_step = 0
        let zero_hits = 0
        while zero_hits < 2:
            self.hits[zero_hits] = 0
            zero_hits = zero_hits + 1
        let zero_extra = 0
        while zero_extra < 2:
            self.extra[zero_extra] = 0
            zero_extra = zero_extra + 1
        let zero_ignore = 0
        while zero_ignore < 2:
            self.ignore[zero_ignore] = 0
            zero_ignore = zero_ignore + 1
        let zero_armor = 0
        while zero_armor < 2:
            self.armor[zero_armor] = false
            zero_armor = zero_armor + 1
        self.hospital_count = 0
        self.hospital_location = 0
        self.despot_scored = false
        self.ambushing = false
        self.favor_suit = 0
        self.favor_return = 0
        self.emigre_return = 0
        self.emigre_destination = 0
        self.hospital_return = 0
        self.effect_player = 0
        let zero_battle_used = 0
        while zero_battle_used < 54:
            self.battle_used[zero_battle_used] = false
            zero_battle_used = zero_battle_used + 1
        let zero_wood_produced = 0
        while zero_wood_produced < 12:
            self.wood_produced[zero_wood_produced] = 0
            zero_wood_produced = zero_wood_produced + 1
        let zero_recruit_placed = 0
        while zero_recruit_placed < 12:
            self.recruit_placed[zero_recruit_placed] = 0
            zero_recruit_placed = zero_recruit_placed + 1
        self.build_location = 0
        self.build_kind = 0
        self.build_cost = 0
        self.deck_size = 50
        self.winner = -1
        self.keep_location = -1
        self.leader = -1
        self.reserve[0] = 25
        self.reserve[1] = 20
        self.wood_supply = 8
        let i = 0
        while i < 54:
            if i < 50:
                self.deck[i] = i
            else:
                self.zone[i] = 10
            i = i + 1
        i = 0
        while i < 4:
            self.available_leader[i] = true
            self.supply[i] = 6
            i = i + 1
        self.supply[3] = 7
        i = 0
        while i < 7:
            self.items[i] = 2
            i = i + 1
        self.items[2] = 1
        self.items[3] = 1

    fun count_hand(Int p) -> Int:
        let n = 0
        let i = 0
        while i < 50:
            if self.zone[i] == 2 + p:
                n = n + 1
            i = i + 1
        return n

    fun building_count(Int c, Int p) -> Int:
        if p == 1:
            return self.map[c].buildings[3]
        return self.map[c].buildings[0] + self.map[c].buildings[1] + self.map[c].buildings[2]

    fun rule(Int p, Int c) -> Bool:
        let own = self.map[c].warriors[p] + self.building_count(c, p)
        let other = self.map[c].warriors[1 - p] + self.building_count(c, 1 - p)
        return own > other or (p == 1 and own > 0 and own == other)

    fun open_slot(Int c) -> Bool:
        return self.building_count(c, 0) + self.building_count(c, 1) + ruin(c) < slots(c)

    fun enemy_present(Int p, Int c) -> Bool:
        return self.map[c].warriors[1 - p] > 0 or self.building_count(c, 1 - p) > 0 or (p == 1 and (self.map[c].wood > 0 or self.map[c].keep))

    fun has_effect(Int p, Int kind) -> Bool:
        let i = 0
        while i < 45:
            if self.zone[i] == 4 + p and effect(i) == kind:
                return true
            i = i + 1
        return false

    # ASSUMPTION: A1, Root_Base_Law_Oct_2025.pdf pp.26 and 12, Boat Builders, step2: reuse Riverboats'
    # treatment of rivers as paths; the normal rule requirement remains.
    fun path(Int p, Int a, Int b) -> Bool:
        return adjacent(a, b) or (river(a, b) and self.has_effect(p, 5))

    fun can_move(Int p, Int a, Int b, Int n) -> Bool:
        if a < 0 or a >= 12 or b < 0 or b >= 12 or n <= 0:
            return false
        return self.map[a].warriors[p] >= n and self.path(p, a, b) and (self.rule(p, a) or self.rule(p, b))

    fun move(Int p, Int a, Int b, Int n):
        self.map[a].warriors[p] = self.map[a].warriors[p] - n
        self.map[b].warriors[p] = self.map[b].warriors[p] + n

    fun place_warriors(Int p, Int c, Int n):
        let quantity = minimum(self.reserve[p], n)
        self.reserve[p] = self.reserve[p] - quantity
        self.map[c].warriors[p] = self.map[c].warriors[p] + quantity

    fun points(Int p, Int n):
        self.score[p] = self.score[p] + n

    fun check_win():
        if self.score[self.current] >= 30:
            self.winner = self.current
        else if self.score[1 - self.current] >= 30:
            self.winner = 1 - self.current

    fun discard(Int card):
        self.zone[card] = 1

    fun shuffle_discard(Int destination):
        self.deck_size = 0
        let i = 0
        while i < 50:
            if self.zone[i] == 1:
                self.zone[i] = 0
                self.deck[self.deck_size] = i
                self.deck_size = self.deck_size + 1
            i = i + 1
        self.shuffle_i = self.deck_size - 1
        self.shuffle_return = destination
        self.stage = 1

    fun start_draw(Int p, Int n, Int destination):
        self.draw_player = p
        self.draw_left = n
        self.draw_return = destination
        self.stage = 5

    fun draw_one():
        let card = self.deck[0]
        self.zone[card] = 2 + self.draw_player
        let i = 1
        while i < self.deck_size:
            self.deck[i - 1] = self.deck[i]
            i = i + 1
        self.deck_size = self.deck_size - 1
        self.deck[self.deck_size] = 0
        self.draw_left = self.draw_left - 1
        # 2.1 requires immediate reshuffling even after the last requested draw.
        if self.deck_size == 0:
            self.shuffle_discard(5)

    fun set_leader(Int l):
        self.leader = l
        self.vizier[0] = 0
        self.vizier[1] = 1
        if l == 1:
            self.vizier[1] = 2
        if l == 2:
            self.vizier[0] = 1
            self.vizier[1] = 2
        if l == 3:
            self.vizier[0] = 1
            self.vizier[1] = 3

    fun reset_turn():
        let i = 0
        while i < 12:
            self.activated[i] = 0
            self.wood_produced[i] = 0
            i = i + 1
        i = 0
        while i < 54:
            self.effect_used[i] = false
            i = i + 1
        i = 0
        while i < 16:
            self.resolved[i] = 0
            i = i + 1
        self.actions_left = 3
        self.recruited = false
        self.added = 0
        self.added_bird = false
        self.column = 0
        if self.current == 0:
            self.stage = 9
        else:
            self.stage = 30
            if self.count_hand(1) == 0:
                self.start_draw(1, 1, 30)

    fun evening():
        let n = 1
        if self.current == 0:
            let kind = 0
            while kind < 3:
                let c = 0
                while c < 6 - self.supply[kind]:
                    n = n + draw_icons(c)
                    c = c + 1
                kind = kind + 1
        else:
            let roosts = 7 - self.supply[3]
            # ASSUMPTION: A2, Root_Base_Law_Oct_2025.pdf p.7 (7.6.1), step3: no uncovered roost space scores 0.
            if roosts > 0:
                self.points(1, roosts)
            let i = 0
            while i < roosts:
                n = n + draw_icons(i)
                i = i + 1
        self.check_win()
        if self.winner < 0:
            self.start_draw(self.current, n, 36)

    fun pending(Int col, Int s) -> Int:
        let n = 0
        let i = 0
        while i < 50:
            if self.zone[i] == 6 + col and card_suit(i) == s:
                n = n + 1
            i = i + 1
        if s == 0:
            if self.vizier[0] == col:
                n = n + 1
            if self.vizier[1] == col:
                n = n + 1
        return n - self.resolved[col * 4 + s]

    fun decree_match(Int s, Int c) -> Bool:
        return s >= 0 and s < 4 and self.pending(self.column, s) > 0 and matches(s, suit(c))

    fun legal_decree(Int s, Int a, Int b, Int n) -> Bool:
        if a < 0 or a >= 12 or s < 0 or s >= 4:
            return false
        if !self.decree_match(s, a):
            return false
        if self.column == 0:
            let quantity = 1
            if self.leader == 1:
                quantity = 2
            return self.map[a].buildings[3] > 0 and !self.map[a].keep and self.reserve[1] >= quantity
        if self.column == 1:
            return self.can_move(1, a, b, n)
        if self.column == 2:
            return self.map[a].warriors[1] > 0 and self.enemy_present(1, a)
        return self.rule(1, a) and self.map[a].buildings[3] == 0 and self.open_slot(a) and !self.map[a].keep and self.supply[3] > 0

    fun any_decree() -> Bool:
        let s = 0
        while s < 4:
            let a = 0
            while a < 12:
                let b = 0
                while b < 12:
                    if self.legal_decree(s, a, b, 1):
                        return true
                    b = b + 1
                a = a + 1
            s = s + 1
        return false

    fun bird_decree() -> Int:
        let n = 2
        let i = 0
        while i < 50:
            if self.zone[i] >= 6 and self.zone[i] <= 9 and card_suit(i) == 0:
                n = n + 1
            i = i + 1
        return n

    fun turmoil():
        # ASSUMPTION: A3, Root_Base_Law_Oct_2025.pdf pp.5,7, step3: losing points stops at the score
        # track's starting zero; there is no negative track defined.
        self.score[1] = self.score[1] - minimum(self.score[1], self.bird_decree())
        let i = 0
        while i < 50:
            if self.zone[i] >= 6 and self.zone[i] <= 9:
                self.discard(i)
            i = i + 1
        self.available_leader[self.leader] = false
        if !self.available_leader[0] and !self.available_leader[1] and !self.available_leader[2] and !self.available_leader[3]:
            i = 0
            while i < 4:
                self.available_leader[i] = true
                i = i + 1
        self.stage = 35

    fun connected(Int c, Int target) -> Bool:
        let visited : Bool[12]
        let clear = 0
        while clear < 12:
            visited[clear] = false
            clear = clear + 1
        visited[target] = self.rule(0, target)
        let repeat = 0
        while repeat < 12:
            let a = 0
            while a < 12:
                let b = 0
                while b < 12:
                    if visited[a] and self.path(0, a, b) and self.rule(0, b):
                        visited[b] = true
                    b = b + 1
                a = a + 1
            repeat = repeat + 1
        return visited[c]

    fun wood_available(Int c) -> Int:
        let n = 0
        let i = 0
        while i < 12:
            if self.connected(i, c):
                n = n + self.map[i].wood
            i = i + 1
        return n

    fun crafting_pieces(Int p, Int c) -> Int:
        let kind = 0
        if p == 1:
            kind = 3
        return self.map[c].buildings[kind] - self.activated[c]

    fun can_craft(Int card, Int a, Int b, Int c) -> Bool:
        if card < 0 or card >= 45:
            return false
        if self.zone[card] != 2 + self.current:
            return false
        if effect(card) >= 2 and self.has_effect(self.current, effect(card)):
            return false
        if effect(card) == 0 and self.items[card_item(card)] == 0:
            return false
        let places : Int[3]
        places[0] = a
        places[1] = b
        places[2] = c
        let i = 0
        while i < icons(card):
            let loc = places[i]
            if loc < 0 or loc >= 12:
                return false
            if icon_suit(card) != 0 and icon_suit(card) != suit(loc):
                return false
            let used = 1
            let j = 0
            while j < i:
                if places[j] == loc:
                    used = used + 1
                j = j + 1
            if self.crafting_pieces(self.current, loc) < used:
                return false
            i = i + 1
        return true

    fun craft(Int card, Int a, Int b, Int c):
        let places : Int[3]
        places[0] = a
        places[1] = b
        places[2] = c
        let i = 0
        while i < icons(card):
            self.activated[places[i]] = self.activated[places[i]] + 1
            i = i + 1
        if effect(card) >= 2:
            self.zone[card] = 4 + self.current
        else:
            self.discard(card)
            if effect(card) == 0:
                let item = card_item(card)
                self.items[item] = self.items[item] - 1
                self.crafted_items[self.current * 7 + item] = self.crafted_items[self.current * 7 + item] + 1
                let awarded = parameter(card)
                if self.current == 1 and self.leader != 0:
                    awarded = 1
                # ASSUMPTION: A4, Root_Base_Law_Oct_2025.pdf pp.6,15, Master Engravers, step3: add the
                # card's placeholder amount whenever crafting an item.
                let j = 0
                while j < 45:
                    if self.zone[j] == 4 + self.current and effect(j) == 4:
                        awarded = awarded + effect_parameter(j)
                    j = j + 1
                self.points(self.current, awarded)
            else:
                # ASSUMPTION: A5, Root_Base_Law_Oct_2025.pdf p.9 Favor of the Mice, step3: remove all
                # enemy pieces in one mouse clearing chosen by the active
                # player (1.1.3). Offer Field Hospitals after removal.
                self.favor_suit = 3
                        self.favor_return = self.stage
                self.stage = 40

    fun start_battle(Int c, Int destination):
        self.battle_clearing = c
        self.attacker = self.current
        self.battle_return = destination
        self.stage = 20
        self.battle_step = 0
        self.hits[0] = 0
        self.hits[1] = 0
        self.extra[0] = 0
        self.extra[1] = 0
        self.ignore[0] = 0
        self.ignore[1] = 0
        self.armor[0] = false
        self.armor[1] = false
        self.despot_scored = false
        self.ambushing = false
        let i = 0
        while i < 54:
            self.battle_used[i] = false
            i = i + 1
        self.hospital_count = 0
        self.hospital_location = c

    fun ambush_card(Int p, Int card) -> Bool:
        return card >= 45 and card < 50 and self.zone[card] == 2 + p and matches(card_suit(card), suit(self.battle_clearing))

    fun ambush():
        let n = minimum(2, self.map[self.battle_clearing].warriors[self.attacker])
        self.map[self.battle_clearing].warriors[self.attacker] = self.map[self.battle_clearing].warriors[self.attacker] - n
        self.reserve[self.attacker] = self.reserve[self.attacker] + n
        if self.attacker == 0:
            self.hospital_count = n
        self.hits[1 - self.attacker] = 2 - n
        self.hits[self.attacker] = 0
        self.battle_step = 1
        self.ambushing = true
        self.stage = 27

    fun roll_hits(Int first_face, Int second_face):
        let c = self.battle_clearing
        let first = die_value(0, first_face)
        let second = die_value(1, second_face)
        let low = minimum(first, second)
        let high = first + second - low
        self.hits[self.attacker] = minimum(high, self.map[c].warriors[self.attacker])
        self.hits[1 - self.attacker] = minimum(low, self.map[c].warriors[1 - self.attacker])
        self.stage = 24
        self.battle_step = 0

    fun count_hits():
        if self.map[self.battle_clearing].warriors[1 - self.attacker] == 0:
            self.extra[self.attacker] = self.extra[self.attacker] + 1
        if self.attacker == 1 and self.leader == 2:
            self.extra[1] = self.extra[1] + 1
        let p = 0
        while p < 2:
            if self.armor[p]:
                self.hits[1 - p] = 0
            p = p + 1
        p = 0
        while p < 2:
            self.hits[p] = self.hits[p] + self.extra[p] - minimum(self.hits[p] + self.extra[p], self.ignore[1 - p])
            p = p + 1
        self.stage = 27
        self.battle_step = 0

    fun can_remove(Int p, Int c, Int kind) -> Bool:
        if kind == 0:
            return self.map[c].warriors[p] > 0
        if self.map[c].warriors[p] > 0:
            return false
        if kind >= 1 and kind <= 4:
            if (p == 0 and kind == 4) or (p == 1 and kind != 4):
                return false
            return self.map[c].buildings[kind - 1] > 0
        if p != 0:
            return false
        if kind == 5:
            return self.map[c].wood > 0
        if kind == 6:
            return self.map[c].keep
        return false

    fun remove_piece(Int p, Int c, Int kind):
        if kind == 0:
            self.map[c].warriors[p] = self.map[c].warriors[p] - 1
            self.reserve[p] = self.reserve[p] + 1
            if p == 0:
                self.hospital_count = self.hospital_count + 1
                self.hospital_location = c
        else:
            if kind < 5:
                self.map[c].buildings[kind - 1] = self.map[c].buildings[kind - 1] - 1
                self.supply[kind - 1] = self.supply[kind - 1] + 1
            else if kind == 5:
                self.map[c].wood = self.map[c].wood - 1
                self.wood_supply = self.wood_supply + 1
            else:
                self.map[c].keep = false
            self.points(1 - p, 1)
            if self.stage == 27 and p == 0 and self.leader == 3 and !self.despot_scored:
                self.points(1, 1)
                self.despot_scored = true

    fun target_present(Int p, Int c) -> Bool:
        return self.map[c].warriors[p] > 0 or self.building_count(c, p) > 0 or (p == 0 and (self.map[c].wood > 0 or self.map[c].keep))

    fun hit_target() -> Int:
        if self.battle_step == 0:
            return 1 - self.attacker
        return self.attacker

    fun new_roost_legal(Int c) -> Bool:
        if c < 0 or c >= 12 or self.map[c].keep or !self.open_slot(c):
            return false
        let n = self.map[c].warriors[0] + self.map[c].warriors[1]
        let i = 0
        while i < 12:
            if !self.map[i].keep and self.open_slot(i) and self.map[i].warriors[0] + self.map[i].warriors[1] < n:
                return false
            i = i + 1
        return true

    # Resolve automatic transitions; every choice remains an action.
    fun settle():
        let again = true
        while again and self.winner < 0:
            again = false
            if self.stage == 1 and self.shuffle_i < 1:
                self.stage = self.shuffle_return
                again = true
            else if self.stage == 5:
                if self.draw_left == 0:
                    self.stage = self.draw_return
                    again = true
                else if self.deck_size > 0:
                    self.draw_one()
                    again = true
                else:
                    # ASSUMPTION: A6, Root_Base_Law_Oct_2025.pdf pp.2-3, 1.5.4 and 2.1, step2: drawing
                    # from two empty piles takes the maximum possible (zero).
                    self.draw_left = 0
                    self.stage = self.draw_return
                    again = true
            else if self.stage == 6:
                self.start_draw(1, 3, 2)
                again = true
            else if self.stage == 9:
                # If wood is scarce, current player chooses allocation.
                let needed = 0
                let c = 0
                while c < 12:
                    needed = needed + self.map[c].buildings[1]
                    c = c + 1
                if needed <= self.wood_supply:
                    c = 0
                    while c < 12:
                        self.map[c].wood = self.map[c].wood + self.map[c].buildings[1]
                        self.wood_supply = self.wood_supply - self.map[c].buildings[1]
                        c = c + 1
                    self.stage = 10
                else:
                    self.stage = 8
                again = true
            else if self.stage == 8 and self.wood_supply == 0:
                self.stage = 10
                again = true
            else if self.stage == 13:
                let possible = false
                let c = 0
                while c < 12:
                    if self.recruit_placed[c] < self.map[c].buildings[2] and self.reserve[0] > 0:
                        possible = true
                    c = c + 1
                if !possible:
                    self.stage = 11
                    again = true
            else if self.stage == 30 and self.count_hand(1) == 0:
                # ASSUMPTION: A7, Root_Base_Law_Oct_2025.pdf pp.3,6 emergency orders and 1.5.4, step2:
                # if every card is committed and nothing can be drawn, add
                # zero cards and resolve the existing decree (no deadlock).
                self.stage = 32
                again = true
            else if self.stage == 32 and self.supply[3] < 7:
                self.stage = 33
                again = true
            else if self.stage == 34:
                let n = 0
                let s = 0
                while s < 4:
                    n = n + self.pending(self.column, s)
                    s = s + 1
                if n == 0:
                    self.column = self.column + 1
                    if self.column == 4:
                        self.evening()
                    again = true
            else if self.stage == 36 and self.count_hand(self.current) <= 5:
                self.current = 1 - self.current
                self.reset_turn()
                again = true
            else if self.stage == 27:
                let target = 1 - self.attacker
                if self.battle_step == 1:
                    target = self.attacker
                if self.hits[1 - target] <= 0 or !self.target_present(target, self.battle_clearing):
                    self.battle_step = self.battle_step + 1
                    if self.battle_step == 2:
                        self.hospital_return = self.battle_return
                        if self.ambushing and self.map[self.battle_clearing].warriors[self.attacker] > 0:
                            self.hospital_return = 22
                        self.ambushing = false
                        self.stage = 28
                        self.check_win()
                    again = true
            else if self.stage == 28 and (self.hospital_count == 0 or self.keep_location < 0 or !self.map[self.keep_location].keep):
                self.hospital_count = 0
                self.stage = self.hospital_return
                self.check_win()
                again = true

@classes
act play() -> Game:
    frm s : State
    while s.winner < 0:
        actions:
            act choose_start(Int player) {s.stage == 0 and player >= 0 and player < 2}
                s.first = player
                s.current = player
                s.shuffle_i = 49
                s.shuffle_return = 7
                s.stage = 1

            act shuffle_swap(Int index) {s.stage == 1 and index >= 0 and index <= s.shuffle_i}
                let other = s.deck[index]
                s.deck[index] = s.deck[s.shuffle_i]
                s.deck[s.shuffle_i] = other
                s.shuffle_i = s.shuffle_i - 1
                if s.shuffle_i == 0 and s.shuffle_return == 7:
                    s.start_draw(0, 3, 6)

            act place_keep(Int clearing) {s.stage == 2 and corner(clearing)}
                s.keep_location = clearing
                s.map[clearing].keep = true
                let c = 0
                while c < 12:
                    if c != 11 - clearing:
                        s.place_warriors(0, c, 1)
                    c = c + 1
                s.stage = 3

            act starting_building(Int clearing) {s.stage == 3 and clearing >= 0 and clearing < 12 and (clearing == s.keep_location or adjacent(clearing, s.keep_location)) and s.open_slot(clearing)}
                # 6.3.4 order: sawmill, workshop, recruiter.
                let kind = 1
                if s.setup_building == 1:
                    kind = 0
                if s.setup_building == 2:
                    kind = 2
                s.map[clearing].buildings[kind] = s.map[clearing].buildings[kind] + 1
                s.supply[kind] = s.supply[kind] - 1
                s.setup_building = s.setup_building + 1
                if s.setup_building == 3:
                    s.stage = 4

            act place_eyrie(Int clearing) {s.stage == 4 and clearing >= 0 and clearing < 12 and corner(clearing) and clearing != s.keep_location and s.open_slot(clearing) and (clearing == 11 - s.keep_location or !s.open_slot(11 - s.keep_location))}
                s.map[clearing].buildings[3] = 1
                s.supply[3] = 6
                s.place_warriors(1, clearing, 6)
                s.stage = 15

            act choose_initial_leader(Int leader) {s.stage == 15 and leader >= 0 and leader < 4}
                s.set_leader(leader)
                s.reset_turn()

            act produce_wood(Int clearing) {s.stage == 8 and clearing >= 0 and clearing < 12 and s.wood_produced[clearing] < s.map[clearing].buildings[1] and s.wood_supply > 0}
                s.map[clearing].wood = s.map[clearing].wood + 1
                s.wood_produced[clearing] = s.wood_produced[clearing] + 1
                s.wood_supply = s.wood_supply - 1

            act craft(Int card, Int a, Int b, Int c) {(s.stage == 10 or s.stage == 33) and s.can_craft(card, a, b, c)}
                s.craft(card, a, b, c)
                s.check_win()

            act finish_crafting() {s.stage == 10 or s.stage == 33}
                if s.stage == 10:
                    s.stage = 11
                else:
                    s.stage = 34

            act spend_bird(Int card) {s.stage == 11 and card >= 0 and card < 50 and s.zone[card] == 2 and card_suit(card) == 0}
                s.discard(card)
                s.actions_left = s.actions_left + 1

            act march() {s.stage == 11 and s.actions_left > 0}
                s.actions_left = s.actions_left - 1
                s.moves_left = 2
                s.stage = 12

            act march_move(Int origin, Int destination, Int quantity) {s.stage == 12 and s.moves_left > 0 and s.can_move(0, origin, destination, quantity)}
                s.move(0, origin, destination, quantity)
                s.moves_left = s.moves_left - 1
                if s.moves_left == 0:
                    s.stage = 11

            act finish_march() {s.stage == 12}
                s.stage = 11

            act recruit() {s.stage == 11 and s.actions_left > 0 and !s.recruited}
                s.recruited = true
                s.actions_left = s.actions_left - 1
                let c = 0
                while c < 12:
                    s.recruit_placed[c] = 0
                    c = c + 1
                s.stage = 13

            act recruit_here(Int clearing) {s.stage == 13 and clearing >= 0 and clearing < 12 and s.reserve[0] > 0 and s.recruit_placed[clearing] < s.map[clearing].buildings[2]}
                s.place_warriors(0, clearing, 1)
                s.recruit_placed[clearing] = s.recruit_placed[clearing] + 1

            act build(Int clearing, Int kind) {s.stage == 11 and s.actions_left > 0 and clearing >= 0 and clearing < 12 and kind >= 0 and kind < 3 and s.rule(0, clearing) and s.open_slot(clearing) and s.supply[kind] > 0 and s.wood_available(clearing) >= wood_cost(6 - s.supply[kind])}
                s.actions_left = s.actions_left - 1
                s.build_location = clearing
                s.build_kind = kind
                s.build_cost = wood_cost(6 - s.supply[kind])
                s.stage = 14

            act spend_wood(Int clearing) {s.stage == 14 and clearing >= 0 and clearing < 12 and s.map[clearing].wood > 0 and s.connected(clearing, s.build_location)}
                s.map[clearing].wood = s.map[clearing].wood - 1
                s.wood_supply = s.wood_supply + 1
                s.build_cost = s.build_cost - 1
                if s.build_cost == 0:
                    s.points(0, building_points(6 - s.supply[s.build_kind]))
                    s.map[s.build_location].buildings[s.build_kind] = s.map[s.build_location].buildings[s.build_kind] + 1
                    s.supply[s.build_kind] = s.supply[s.build_kind] - 1
                    s.stage = 11
                    s.check_win()

            act overwork(Int clearing, Int card) {s.stage == 11 and s.actions_left > 0 and clearing >= 0 and clearing < 12 and s.map[clearing].buildings[1] > 0 and s.wood_supply > 0 and card >= 0 and card < 50 and s.zone[card] == 2 and matches(card_suit(card), suit(clearing))}
                s.actions_left = s.actions_left - 1
                s.discard(card)
                s.map[clearing].wood = s.map[clearing].wood + 1
                s.wood_supply = s.wood_supply - 1

            act battle(Int clearing) {s.stage == 11 and s.actions_left > 0 and clearing >= 0 and clearing < 12 and s.map[clearing].warriors[0] > 0 and s.enemy_present(0, clearing)}
                s.actions_left = s.actions_left - 1
                s.start_battle(clearing, 11)

            act end_daylight() {s.stage == 11}
                s.evening()

            act defend_ambush(Int card) {s.stage == 20 and s.ambush_card(1 - s.attacker, card)}
                s.discard(card)
                s.stage = 21

            act decline_ambush() {s.stage == 20}
                s.stage = 22

            # ASSUMPTION: A8, Root_Base_Law_Oct_2025.pdf p.4 (4.3.1.I), step2: the attacking foil card
            # is discarded like the defending ambush card.
            act foil_ambush(Int card) {s.stage == 21 and s.ambush_card(s.attacker, card)}
                s.discard(card)
                s.stage = 22

            act accept_ambush() {s.stage == 21}
                s.ambush()

            # ASSUMPTION: A9, Root_Base_Law_Oct_2025.pdf pp.2,4, Armorers and unspecified before/after-roll
            # effects, step3: extra/ignored-hit cards may be used once per
            # battle after rolling; Armorers is a voluntary once-per-battle
            # before-roll effect that ignores rolled hits and discards itself.
            # Attacker chooses which side uses effects first at each window.
            act effect_order(Int player) {(s.stage == 22 or s.stage == 24) and player >= 0 and player < 2}
                s.effect_player = player
                s.battle_step = 0
                s.stage = s.stage + 1

            act battle_effect(Int card) {(s.stage == 23 or s.stage == 25) and card >= 0 and card < 45 and s.zone[card] == 4 + s.effect_player and !s.battle_used[card] and ((s.stage == 23 and effect(card) == 6) or (s.stage == 25 and (effect(card) == 2 or effect(card) == 3)))}
                s.battle_used[card] = true
                if effect(card) == 6:
                    s.armor[s.effect_player] = true
                    s.discard(card)
                if effect(card) == 2:
                    s.extra[s.effect_player] = s.extra[s.effect_player] + effect_parameter(card)
                if effect(card) == 3:
                    s.ignore[s.effect_player] = s.ignore[s.effect_player] + effect_parameter(card)

            act finish_battle_effects() {s.stage == 23 or s.stage == 25}
                s.effect_player = 1 - s.effect_player
                s.battle_step = s.battle_step + 1
                if s.battle_step == 2:
                    if s.stage == 23:
                        s.stage = 16
                    else:
                        s.count_hits()

            act roll_dice(Int first_face, Int second_face) {s.stage == 16 and first_face >= 0 and first_face < die_faces(0) and second_face >= 0 and second_face < die_faces(1)}
                s.roll_hits(first_face, second_face)

            act take_hit(Int kind) {s.stage == 27 and s.can_remove(s.hit_target(), s.battle_clearing, kind)}
                let target = s.hit_target()
                s.remove_piece(target, s.battle_clearing, kind)
                s.hits[1 - target] = s.hits[1 - target] - 1

            act field_hospital(Int card) {s.stage == 28 and s.keep_location >= 0 and s.map[s.keep_location].keep and card >= 0 and card < 50 and s.zone[card] == 2 and matches(card_suit(card), suit(s.hospital_location))}
                s.discard(card)
                s.place_warriors(0, s.keep_location, s.hospital_count)
                s.hospital_count = 0
                s.stage = s.hospital_return
                s.check_win()

            act decline_hospital() {s.stage == 28}
                s.hospital_count = 0
                s.stage = s.hospital_return
                s.check_win()

            act add_decree(Int card, Int column) {(s.stage == 30 or s.stage == 31) and card >= 0 and card < 50 and s.zone[card] == 3 and column >= 0 and column < 4 and (!s.added_bird or card_suit(card) != 0)}
                s.zone[card] = 6 + column
                s.added = s.added + 1
                if card_suit(card) == 0:
                    s.added_bird = true
                s.stage = 31
                if s.added == 2:
                    s.stage = 32

            act finish_decree_additions() {s.stage == 31}
                s.stage = 32

            act new_roost(Int clearing) {s.stage == 32 and s.new_roost_legal(clearing)}
                # ASSUMPTION: A10, Root_Base_Law_Oct_2025.pdf p.6 (7.4.3), step2: supply shortage uses
                # maximum-placement rule 1.5.4, as for other placement effects.
                s.place_warriors(1, clearing, 3)
                s.map[clearing].buildings[3] = 1
                s.supply[3] = 6
                s.stage = 33

            act decree_action(Int suit, Int origin, Int destination, Int quantity) {s.stage == 34 and s.legal_decree(suit, origin, destination, quantity)}
                s.resolved[s.column * 4 + suit] = s.resolved[s.column * 4 + suit] + 1
                if s.column == 0:
                    let n = 1
                    if s.leader == 1:
                        n = 2
                    s.place_warriors(1, origin, n)
                else if s.column == 1:
                    s.move(1, origin, destination, quantity)
                else if s.column == 2:
                    s.start_battle(origin, 34)
                else:
                    s.map[origin].buildings[3] = 1
                    s.supply[3] = s.supply[3] - 1

            act enter_turmoil() {s.stage == 34 and !s.any_decree()}
                s.turmoil()

            act choose_new_leader(Int leader) {s.stage == 35 and leader >= 0 and leader < 4 and s.available_leader[leader]}
                s.set_leader(leader)
                s.evening()

            act discard_excess(Int card) {s.stage == 36 and s.count_hand(s.current) > 5 and card >= 0 and card < 50 and s.zone[card] == 2 + s.current}
                s.discard(card)

            # ASSUMPTION: A11, Root_Base_Law_Oct_2025.pdf p.2 Eyrie Emigre, step3: one compound move and
            # optional battle per turn in Daylight. No action-budget cost is
            # stated. It cannot interrupt another action (1.4.2).
            act favor_target(Int clearing) {s.stage == 40 and clearing >= 0 and clearing < 12 and suit(clearing) == s.favor_suit}
                s.hospital_count = 0
                s.hospital_location = clearing
                let kind = 0
                while kind < 7:
                    while s.can_remove(1 - s.current, clearing, kind):
                        s.remove_piece(1 - s.current, clearing, kind)
                    kind = kind + 1
                s.hospital_return = s.favor_return
                s.stage = 28
                s.check_win()

            act emigre(Int card) {(s.stage == 11 or s.stage == 33 or s.stage == 34) and card >= 0 and card < 45 and s.zone[card] == 4 + s.current and effect(card) == 7 and !s.effect_used[card]}
                s.effect_used[card] = true
                s.emigre_return = s.stage
                s.stage = 41

            act emigre_move(Int origin, Int destination, Int quantity) {s.stage == 41 and s.can_move(s.current, origin, destination, quantity)}
                s.move(s.current, origin, destination, quantity)
                s.emigre_destination = destination
                s.stage = 42

            act decline_emigre_move() {s.stage == 41}
                s.stage = s.emigre_return

            act emigre_battle() {s.stage == 42 and s.enemy_present(s.current, s.emigre_destination)}
                s.start_battle(s.emigre_destination, s.emigre_return)

            act decline_emigre_battle() {s.stage == 42}
                s.stage = s.emigre_return
        s.settle()


# Reproducible legal setup used as a substantive starting position for fuzzing.
fun standard_setup(Int starter, Int leader) -> Game:
    let game = play()
    game.choose_start(starter)
    let i = 49
    while i > 0:
        game.shuffle_swap(i)
        i = i - 1
    game.place_keep(0)
    game.starting_building(1)
    game.starting_building(4)
    game.starting_building(4)
    game.place_eyrie(11)
    game.choose_initial_leader(leader)
    return game
