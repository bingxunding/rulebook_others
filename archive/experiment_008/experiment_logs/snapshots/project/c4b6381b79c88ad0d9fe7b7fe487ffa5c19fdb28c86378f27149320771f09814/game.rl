# The Gallerist, copyright-2022 rulebook, standard two-player game.
# References below abbreviate The_Gallerist_rulebook_2022_v1_Public.pdf as RB.
# Player indices are colors, not turn order. Forms follow work numbering on p.19:
# 0 photography, 1 painting, 2 sculpture, 3 digital. Visitor colors: 0 investor,
# 1 VIP, 2 collector. Locations: 0 colony, 1 sales, 2 media, 3 market.

fun minimum(Int a, Int b) -> Int:
    if a < b:
        return a
    return b

fun maximum(Int a, Int b) -> Int:
    if a > b:
        return a
    return b

# All placeholder component data is defined in this block, and nowhere else.
# PLACEHOLDER: RB pp.1,3; d3: sixteen unnamed Artist candidates cycle
# through the eight defined color/form combinations. Storage groups the two
# candidates for each combination; one candidate per combination is selected.
# PLACEHOLDER: RB pp.3,7,8,17; d3: 16 initial Fame fields cycle 1,2,3,
# skipping illustration fixtures blue photographers=4 and 3, blue painter=3,
# red sculptor=10 (p.7). Each slot has two candidate Artist tiles.
fun initial_fame(Int tile) -> Int:
    if tile == 0:
        return 4
    if tile == 1:
        return 3
    if tile == 4:
        return 3
    if tile == 10:
        return 10
    let ordinal = tile
    if tile > 0:
        ordinal = ordinal - 1
    if tile > 1:
        ordinal = ordinal - 1
    if tile > 4:
        ordinal = ordinal - 1
    if tile > 10:
        ordinal = ordinal - 1
    return 1 + ordinal % 3

# PLACEHOLDER: RB pp.3,11,17; d3: unshown initial promotion fields cycle
# 0..5 (the depicted levels, including '-'=0); blue photographer starts at 1
# as explicitly stated in p.17's example. Tokens are shared, not unlimited.
fun initial_promotion(Int tile) -> Int:
    if tile == 0:
        return 1
    return (tile - 1) % 6

# PLACEHOLDER: RB pp.1,3,11; d3+d6: five token-stack quantities, total 20.
# Default cycle 1,2,3,1,2 sums to 9. Preserve first four values and change
# the fifth to 13; this is the lexicographically first maximum-preservation
# assignment. Initial promotions printed on tiles do not consume tokens.
fun token_supply(Int level) -> Int:
    if level == 1 or level == 4:
        return 1
    if level == 2:
        return 2
    if level == 3:
        return 3
    return 13

# PLACEHOLDER: RB pp.3,7,8,17,18; d3: per-work Fame cycles 1,2,3,
# with painting 9 fixed at 1 (p.17), photograph 1 fixed at 2 (p.8),
# and painting 10 fixed at 1 (p.18 newly uncovered painting).
fun work_fame(Int work) -> Int:
    if work == 0:
        return 2
    if work == 8 or work == 9:
        return 1
    let ordinal = work - 1
    if work > 8:
        ordinal = ordinal - 1
    if work > 9:
        ordinal = ordinal - 1
    return 1 + ordinal % 3

# PLACEHOLDER: RB pp.3,8,17,18; d3: other work ticket counts cycle 1,2,3.
# The three illustrated fixtures above have respectively 2,2,1 tickets.
# Unspecified ticket colors cycle through investor, VIP, collector, any;
# The cycle has no duplicate fixed color within a group of at most three.
fun work_ticket_count(Int work) -> Int:
    if work == 0 or work == 8:
        return 2
    if work == 9:
        return 1
    let ordinal = work - 1
    if work > 8:
        ordinal = ordinal - 1
    if work > 9:
        ordinal = ordinal - 1
    return 1 + ordinal % 3

fun work_fixed_tickets(Int work) -> Int:
    # Photograph 1: two any; painting 9: brown+any; painting 10: brown.
    if work == 0:
        return 0
    if work == 8 or work == 9:
        return 1
    # Mask of fixed colors; fourth cyclic option is an unrestricted ticket.
    let mask = 0
    let ordinal = 0
    let w = 0
    while w < work:
        if w != 0 and w != 8 and w != 9:
            ordinal = ordinal + work_ticket_count(w)
        w = w + 1
    let n = 0
    while n < work_ticket_count(work):
        let color = (ordinal + n) % 4
        if color < 3:
            mask = mask | (1 << color)
        n = n + 1
    return mask

# Effect categories: ticket, influence, two tickets, money, bag visitor,
# free assistant, contract, plaza-to-gallery visitor, three Fame.
# PLACEHOLDER: RB pp.3,6,7,11-13; d3: ten discovery bonus types cycle
# through categories in first-described order: ticket, influence, two tickets,
# money, bag visitor, assistant, contract, plaza visitor, Fame.
# Bonus 0 is the two-ticket fixture (p.17); bonus 1 is influence (p.7).
fun artist_bonus(Int tile) -> Int:
    if tile == 0:
        return 2
    if tile == 1:
        return 1
    return (tile - 2) % 9

# PLACEHOLDER: RB pp.6,9; d3: 20 contract forms cycle photo,painting,
# sculpture,digital. Bonuses cycle through the nine defined categories,
# skipping contract 0's plaza visitor and contract 1's new-contract fixtures
# shown on pp.9,6. No unsupported effect category is introduced.
fun contract_form(Int card) -> Int:
    return card % 4

fun contract_bonus(Int card) -> Int:
    if card == 0:
        return 7
    if card == 1:
        return 6
    return (card - 2) % 9

# PLACEHOLDER: RB pp.2,11,17; d3+d6: after stated first two hiring costs
# 1,2, the defaults 1,2,3,1,2,3 must increase along the queue. The joint
# maximum-preservation solution is 1,2,3,4,5,6,7,8.
fun hire_cost(Int index) -> Int:
    return index + 1

# The visible hiring bonuses on RB p.2 are: none, brown, none, pink,
# influence, white, none, money. Influence/money formula resolved below.
fun hiring_bonus(Int index) -> Int:
    if index == 1:
        return 12
    if index == 3:
        return 13
    if index == 4:
        return 1
    if index == 5:
        return 14
    if index == 7:
        return 3
    return -1

# PLACEHOLDER: RB pp.15-16; d3: four Curator cards each retain two
# independently reusable collections (pictured p.15); four Dealer cards
# each retain two sold sets (pictured p.16). Unshown set sizes cycle 1,2,3;
# forms cycle photo,painting,sculpture,digital; missing rewards cycle 1,2,3.
# Illustrated card 0: Curator photo+sculpture+digital=10, two paintings+
# sculpture+digital=15; Dealer digital=5, painting+sculpture=10 (p.16).
fun goal_size(Int card, Int goal, Bool curator) -> Int:
    if card == 0:
        if curator:
            return goal + 3
        return goal + 1
    return 1 + ((card - 1) * 2 + goal) % 3

fun goal_form(Int card, Int goal, Int item, Bool curator) -> Int:
    if card == 0:
        if curator:
            if goal == 0:
                if item == 0:
                    return 0
                return item + 1
            if item < 2:
                return 1
            return item
        if goal == 0:
            return 3
        return item + 1
    let ordinal = 0
    let previous = 1
    while previous < card:
        ordinal = ordinal + goal_size(previous, 0, curator) + goal_size(previous, 1, curator)
        previous = previous + 1
    if goal == 1:
        ordinal = ordinal + goal_size(card, 0, curator)
    return (ordinal + item) % 4

fun goal_reward(Int card, Int goal, Bool curator) -> Int:
    if card == 0:
        if curator:
            return 10 + 5 * goal
        return 5 + 5 * goal
    return 1 + ((card - 1) * 2 + goal) % 3

# Art value and Influence track are transcribed from illustrations pp.2,8,
# 12-16. Stars occur at Fame 1,5,8,11,14,19; their sale values are below.
fun art_value(Int fame) -> Int:
    if fame >= 19:
        return 20
    if fame >= 14:
        return 17
    if fame >= 11:
        return 14
    if fame >= 8:
        return 11
    if fame >= 5:
        return 8
    if fame > 0:
        return 5
    return 0

fun money_icon(Int position) -> Bool:
    return position == 0 or position == 1 or position == 4 or position == 8 or position == 12 or position == 15 or position == 18 or position == 20 or position == 22 or position == 24 or position == 26 or position == 27 or position == 28 or position == 29 or position == 30 or position == 31 or position == 32 or position == 33 or position == 34 or position == 35

fun previous_money(Int position) -> Int:
    let at = position - 1
    while at >= 0:
        if money_icon(at):
            return at
        at = at - 1
    return -1

fun previous_fame(Int position) -> Int:
    if position <= 0:
        return -1
    return ((position - 1) / 5) * 5

fun influence_value(Int position) -> Int:
    let value = 0
    let at = 1
    while at <= position:
        if money_icon(at):
            value = value + 1
        at = at + 1
    return value

cls Contract:
    Int id
    Int face
    Bool assistant
    fun init():
        self.id = -1
        self.face = 0
        self.assistant = false

cls Player:
    Int money
    Int influence
    Int office
    Int unemployed
    Int removed
    Int pawn
    Int commission
    Int[3] tickets
    Int[3] gallery
    Int[3] lobby
    Int[4] art
    Contract[3] contracts
    Int[6] reputation
    Int starter_tile
    Bool relocate_tile
    Int curator
    Int dealer
    Int auction_form
    Int auction_goal
    fun init():
        self.money = 10
        self.influence = 10
        self.office = 2
        self.unemployed = 8
        self.removed = 0
        self.pawn = -1
        self.commission = -1
        self.starter_tile = -1
        self.relocate_tile = false
        self.curator = -1
        self.dealer = -1
        self.auction_form = -1
        self.auction_goal = -1
        let i = 0
        while i < 3:
            self.contracts[i].init()
            self.tickets[i] = 0
            self.gallery[i] = 0
            self.lobby[i] = 0
            i = i + 1
        i = 0
        while i < 4:
            self.art[i] = -1
            i = i + 1
        i = 0
        while i < 6:
            self.reputation[i] = -1
            i = i + 1

cls Artist:
    Int tile
    Int fame
    Int promotion
    Int token
    Int bonus
    Bool discovered
    fun init():
        self.tile = -1
        self.fame = 0
        self.promotion = 0
        self.token = 0
        self.bonus = -1
        self.discovered = false

cls Work:
    # owner: -1 in stack, -2 auction, -3 boxed; 0,1 displayed; 2,3 sold.
    Int owner
    Int artist
    fun init():
        self.owner = -1
        self.artist = -1

cls Card:
    # -1 awaiting shuffle; 0 deck; 1..4 display piles; 5 discard; 6..11 held.
    Int zone
    Int rank
    fun init():
        self.zone = -1
        self.rank = 0

cls Effect:
    Int kind
    Int value
    Int amount
    fun init():
        self.kind = -1
        self.value = 0
        self.amount = 0

cls State:
    Player[2] players
    Artist[8] artists
    Work[32] works
    Card[20] cards
    Int[32] order
    Int[4] next_work
    Int[12] work_visitors
    Int[3] bag
    Int[3] plaza
    Int[3] box
    Int[3] discarded
    Int[5] promotion_tokens
    Int[21] market
    Int[12] reputation_layout
    Int auction_work
    Int celebrity_tiles
    Int[4] location_assistant
    Effect[32] effects
    Int effect_count
    Int effect_index
    Int return_phase
    Int phase
    Int setup_index
    Int first
    Int active
    Int actor
    Int location
    Int kicked
    Bool kicked_assistant
    Bool used_executive
    Int executive_return
    Bool main_done
    Bool intermediate
    Bool ending
    Int final_turns
    Int turn
    Int draw_rank
    Bool refreshed
    Int contract_return
    Int shuffle_index
    Int recycle_return
    Int winner
    fun init():
        let member = 0
        while member < 2:
            self.players[member].init()
            member = member + 1
        member = 0
        while member < 8:
            self.artists[member].init()
            member = member + 1
        member = 0
        while member < 20:
            self.cards[member].init()
            member = member + 1
        member = 0
        while member < 32:
            self.works[member].init()
            self.effects[member].init()
            member = member + 1
        self.phase = 0
        self.setup_index = 0
        self.first = 0
        self.active = 0
        self.actor = 0
        self.location = -1
        self.kicked = -1
        self.kicked_assistant = false
        self.used_executive = false
        self.executive_return = 10
        self.main_done = false
        self.intermediate = false
        self.ending = false
        self.final_turns = -1
        self.turn = 0
        self.draw_rank = 0
        self.refreshed = false
        self.contract_return = 0
        self.shuffle_index = 0
        self.recycle_return = 30
        self.winner = -1
        self.auction_work = -1
        self.celebrity_tiles = 5
        self.effect_count = 0
        self.effect_index = 0
        self.return_phase = 0
        let i = 0
        while i < 32:
            self.order[i] = -1
            i = i + 1
        i = 0
        while i < 3:
            self.bag[i] = 10
            self.plaza[i] = 0
            self.box[i] = 10
            self.discarded[i] = 0
            i = i + 1
        self.bag[2] = 4
        # RB pp.1,3: 14 investors,14 VIPs,12 collectors less four each;
        # four further collectors start on the four red artists.
        i = 0
        while i < 5:
            self.promotion_tokens[i] = token_supply(i + 1)
            i = i + 1
        i = 0
        while i < 21:
            self.market[i] = -1
            i = i + 1
        i = 0
        while i < 12:
            self.reputation_layout[i] = -1
            self.work_visitors[i] = 0
            i = i + 1
        i = 0
        while i < 4:
            self.next_work[i] = 1
            self.location_assistant[i] = -1
            i = i + 1

fun total3(Int[3] values) -> Int:
    return values[0] + values[1] + values[2]

fun exhibited(State s, Int p) -> Int:
    let count = 0
    let i = 0
    while i < 4:
        if s.players[p].art[i] >= 0:
            count = count + 1
        i = i + 1
    return count

fun sold(State s, Int p) -> Int:
    let n = 0
    let i = 0
    while i < 32:
        if s.works[i].owner == p + 2:
            n = n + 1
        i = i + 1
    return n

fun acquired_form(State s, Int p, Int form) -> Int:
    let n = 0
    let i = form * 8
    while i < form * 8 + 8:
        if s.works[i].owner == p or s.works[i].owner == p + 2:
            n = n + 1
        i = i + 1
    return n

fun masterpieces(State s, Int p) -> Int:
    let n = 0
    let i = 0
    while i < 4:
        let w = s.players[p].art[i]
        if w >= 0:
            if s.artists[s.works[w].artist].fame == 19:
                n = n + 1
        i = i + 1
    return n

fun free_reputation(State s, Int p) -> Bool:
    let i = 0
    while i < 6:
        if s.players[p].reputation[i] == -1:
            return true
        i = i + 1
    return false

fun gain_influence(State s, Int p, Int n):
    s.players[p].influence = minimum(35, s.players[p].influence + n)

fun home_assistant(State s, Int p):
    if s.players[p].office < 4:
        s.players[p].office = s.players[p].office + 1
    else:
        s.players[p].removed = s.players[p].removed + 1

fun source_available(State s, Int p, Int source) -> Bool:
    if source == 0:
        return s.players[p].office > 0
    if source >= 1 and source <= 4:
        return s.location_assistant[source - 1] == p
    if source == 5:
        return s.kicked == p and s.kicked_assistant
    return false

fun take_assistant(State s, Int p, Int source):
    if source == 0:
        s.players[p].office = s.players[p].office - 1
    else if source == 5:
        s.kicked_assistant = false
    else:
        s.location_assistant[source - 1] = -1

fun any_assistant(State s, Int p) -> Bool:
    let i = 0
    while i < 6:
        if source_available(s, p, i):
            return true
        i = i + 1
    return false

fun queue(State s, Int kind, Int value, Int amount):
    assert(s.effect_count < 32, "effect queue capacity")
    s.effects[s.effect_count].kind = kind
    s.effects[s.effect_count].value = value
    s.effects[s.effect_count].amount = amount
    s.effect_count = s.effect_count + 1

fun insert_effect(State s, Int at, Int kind, Int value, Int amount):
    queue(s, kind, value, amount)
    let e = s.effects[s.effect_count - 1]
    let i = s.effect_count - 1
    while i > at:
        s.effects[i] = s.effects[i - 1]
        i = i - 1
    s.effects[at] = e

fun insert_bonus(State s, Int at, Int kind):
    let e : Effect
    e.kind = kind
    if kind == 0 or kind == 2:
        e.kind = 0
        e.amount = 1
        if kind == 2:
            e.amount = 2
    if kind >= 12 and kind <= 14:
        e.kind = 0
        e.value = 1 << (kind - 12)
        e.amount = 1
    insert_effect(s, at, e.kind, e.value, e.amount)

fun begin_effects(State s, Int after):
    s.return_phase = after
    s.phase = 20

fun add_bonus(State s, Int kind):
    if kind == 0:
        queue(s, 0, 0, 1)
    else if kind == 2:
        queue(s, 0, 0, 2)
    else if kind >= 12 and kind <= 14:
        queue(s, 0, 1 << (kind - 12), 1)
    else:
        queue(s, kind, 0, 0)

fun fame_up(State s, Int p, Int artist, Int amount):
    let old = s.artists[artist].fame
    s.artists[artist].fame = minimum(19, old + amount)
    if old < 19 and s.artists[artist].fame == 19:
        # ASSUMPTION: A10, RB pp.1-2,14, step 3: after all five physical
        # Celebrity tiles are used, Fame 19 itself still records retirement.
        # No extra tile is created; the stated retirement and reward remain.
        if s.celebrity_tiles > 0:
            s.celebrity_tiles = s.celebrity_tiles - 1
        s.players[p].money = s.players[p].money + 5

fun can_pay(State s, Int p, Int cost, Int coins) -> Bool:
    if coins < 0 or coins > cost:
        return false
    if s.players[p].money < cost - coins:
        return false
    let pos = s.players[p].influence
    let i = 0
    while i < coins:
        pos = previous_money(pos)
        if pos < 0:
            return false
        i = i + 1
    return true

fun pay(State s, Int p, Int cost, Int coins):
    s.players[p].money = s.players[p].money - cost + coins
    let i = 0
    while i < coins:
        s.players[p].influence = previous_money(s.players[p].influence)
        i = i + 1

fun affordable(State s, Int p, Int cost) -> Bool:
    let coins = maximum(0, cost - s.players[p].money)
    return can_pay(s, p, cost, coins)

fun card_top(State s, Int zone) -> Int:
    let result = -1
    let i = 0
    while i < 20:
        if s.cards[i].zone == zone:
            if result == -1:
                result = i
            else if zone == 0 and s.cards[i].rank < s.cards[result].rank:
                result = i
            else if zone != 0 and s.cards[i].rank > s.cards[result].rank:
                result = i
        i = i + 1
    return result

fun deal_card(State s, Int pile):
    let card = card_top(s, 0)
    assert(card >= 0, "deck must be refilled before dealing")
    s.draw_rank = s.draw_rank + 1
    s.cards[card].zone = pile + 1
    s.cards[card].rank = s.draw_rank

fun can_sign(State s, Int p) -> Bool:
    let i = 0
    while i < 3:
        if s.players[p].contracts[i].id < 0 or s.players[p].contracts[i].face > 0:
            return true
        i = i + 1
    return false

fun location_action(State s, Int location) -> Bool:
    return (s.phase == 11 or s.phase == 15) and s.location == location and !s.main_done

fun action_finished(State s):
    s.main_done = true
    if s.actor == s.active:
        begin_effects(s, 12)
    else:
        begin_effects(s, 18)

fun signatures_free(State s, Int artist) -> Int:
    let n = 2
    let i = 0
    while i < 2:
        if s.players[i].commission == artist:
            n = n - 1
        i = i + 1
    i = 0
    while i < 32:
        if s.works[i].artist == artist and s.works[i].owner >= 0 and s.works[i].owner < 2:
            n = n - 1
        i = i + 1
    return n

fun buy_cost(State s, Int p, Int artist) -> Int:
    if s.players[p].commission == artist:
        return initial_fame(s.artists[artist].tile)
    return s.artists[artist].fame

fun can_buy(State s, Int p, Int artist) -> Bool:
    if artist < 0 or artist >= 8:
        return false
    if !s.artists[artist].discovered:
        return false
    if s.players[p].commission != artist:
        if signatures_free(s, artist) <= 0 or s.artists[artist].fame == 19:
            return false
    let form = artist / 2
    if s.next_work[form] >= 8:
        return false
    let capacity = 3
    if masterpieces(s, p) > 0:
        capacity = 4
    return exhibited(s, p) < capacity and affordable(s, p, buy_cost(s, p, artist))

fun hire_total(State s, Int p, Int n) -> Int:
    let total = 0
    let i = 0
    while i < n:
        total = total + hire_cost(8 - s.players[p].unemployed + i)
        i = i + 1
    return total

fun can_hire(State s, Int p, Int n) -> Bool:
    if n < 1 or n > 4 - s.players[p].office or n > s.players[p].unemployed:
        return false
    return affordable(s, p, hire_total(s, p, n))

fun can_promote(State s, Int p, Int artist) -> Bool:
    if artist < 0 or artist >= 8:
        return false
    let level = s.artists[artist].promotion + 1
    if !s.artists[artist].discovered or level > 5:
        return false
    return s.players[p].influence >= level and s.promotion_tokens[level - 1] > 0

fun column_access(State s, Int p, Int column) -> Bool:
    if column == 0:
        return total3(s.players[p].lobby) > 0
    if column == 2:
        return s.players[p].lobby[2] > 0 and s.players[p].lobby[0] + s.players[p].lobby[1] > 0
    return false

fun row_form(Int row) -> Int:
    # RB p.12 table: digital, painting, sculpture, photography.
    if row == 0:
        return 3
    if row == 3:
        return 0
    return row

fun bid_cost(Int row) -> Int:
    if row == 4:
        return 1
    if row == 5:
        return 3
    return 6

fun can_market(State s, Int p, Int cell) -> Bool:
    if cell < 0 or cell >= 21:
        return false
    let row = cell / 3
    let col = cell % 3
    if !column_access(s, p, col) or s.market[cell] != -1 or !any_assistant(s, p):
        return false
    if row < 4:
        let tile_index = row * 2 + col / 2
        return s.reputation_layout[tile_index] >= 0 and free_reputation(s, p) and acquired_form(s, p, row_form(row)) > 0
    # Influence is gained before paying the bid.
    let copy = s
    gain_influence(copy, p, 3 - col)
    return affordable(copy, p, bid_cost(row))

fun any_location_action(State s) -> Bool:
    let p = s.actor
    if s.location == 0:
        let a = 0
        while a < 8:
            if !s.artists[a].discovered and s.players[p].commission < 0:
                return true
            if can_buy(s, p, a):
                return true
            a = a + 1
    if s.location == 1:
        if can_sign(s, p):
            return true
        let w = 0
        while w < 4:
            let id = s.players[p].art[w]
            if id >= 0:
                let c = 0
                while c < 3:
                    let card = s.players[p].contracts[c]
                    if card.id >= 0 and card.face == 0:
                        if contract_form(card.id) == id / 8:
                            return true
                    c = c + 1
            w = w + 1
    if s.location == 2:
        if can_hire(s, p, 1):
            return true
        let a = 0
        while a < 8:
            if can_promote(s, p, a):
                return true
            a = a + 1
    if s.location == 3:
        let c = 0
        while c < 21:
            if can_market(s, p, c):
                return true
            c = c + 1
    return false

fun executive_possible(State s) -> Bool:
    return (s.phase == 10 or s.phase == 11 or s.phase == 12 or s.phase == 14) and !s.used_executive

fun visitor_move_legal(State s, Int p, Int color, Int origin) -> Bool:
    if color < 0 or color >= 3 or origin < 0 or origin > 2:
        return false
    if origin == 0:
        return s.plaza[color] > 0
    if origin == 1:
        if color == 2 and s.players[p].gallery[2] >= sold(s, p) + 1:
            return false
        return s.players[p].lobby[color] > 0
    return s.players[1 - p].lobby[color] > 0

fun move_visitor(State s, Int p, Int color, Int origin):
    if origin == 0:
        s.plaza[color] = s.plaza[color] - 1
        s.players[p].lobby[color] = s.players[p].lobby[color] + 1
    else if origin == 1:
        s.players[p].lobby[color] = s.players[p].lobby[color] - 1
        s.players[p].gallery[color] = s.players[p].gallery[color] + 1
    else:
        s.players[1 - p].lobby[color] = s.players[1 - p].lobby[color] - 1
        s.plaza[color] = s.plaza[color] + 1

fun celebrity_count(State s) -> Int:
    let n = 0
    let a = 0
    while a < 8:
        if s.artists[a].fame == 19:
            n = n + 1
        a = a + 1
    return n

fun end_conditions(State s) -> Int:
    let n = 0
    if total3(s.box) == 0:
        n = n + 1
    if total3(s.bag) == 0:
        n = n + 1
    if celebrity_count(s) >= 2:
        n = n + 1
    return n

fun queue_reputation_bonus(State s, Int slot):
    # RB pp.2,12: 2x3 spaces; top: Influence, money,3 Fame;
    # bottom: plaza visitor,2 tickets,free assistant.
    if slot == 0:
        add_bonus(s, 1)
    else if slot == 1:
        add_bonus(s, 3)
    else if slot == 2:
        add_bonus(s, 8)
    else if slot == 3:
        add_bonus(s, 7)
    else if slot == 4:
        add_bonus(s, 2)
    else:
        add_bonus(s, 5)

fun queue_auction_bonus(State s, Int cell):
    # RB pp.2,12,13. Middle column remains represented but is unused.
    if cell == 12:
        add_bonus(s, 0)
    else if cell == 14:
        add_bonus(s, 2)
    else if cell == 15:
        add_bonus(s, 5)
    else if cell == 17 or cell == 19:
        add_bonus(s, 3)
    else if cell == 18:
        add_bonus(s, 4)
    else:
        add_bonus(s, 1)

fun in_play(State s, Int p) -> Int:
    return 10 - s.players[p].unemployed - s.players[p].removed

fun market_count(State s, Int p, Int column, Bool auction_only) -> Int:
    let i = column
    if auction_only:
        i = i + 12
    let count = 0
    while i < 21:
        if s.market[i] == p:
            count = count + 1
        i = i + 3
    return count

fun auction_offer(State s, Int p, Int column) -> Int:
    let total = 0
    let cell = 12 + column
    while cell < 21:
        if s.market[cell] == p:
            total = total + bid_cost(cell / 3)
        cell = cell + 3
    return total

fun reputation_reward(State s, Int p, Int tile):
    let count = 0
    let cash = 0
    let influence = 0
    if tile == 0:
        cash = s.players[p].influence / 3
    else if tile >= 1 and tile <= 3:
        let color = 3 - tile
        count = s.players[p].gallery[color]
        cash = 2 * count
        if tile == 1:
            cash = 3 * count
        influence = count
    else if tile == 4:
        cash = total3(s.players[p].gallery)
    else if tile == 5:
        cash = 4 * minimum(s.players[p].gallery[0], minimum(s.players[p].gallery[1], s.players[p].gallery[2]))
    else if tile == 6:
        let i = 0
        while i < 6:
            if s.players[p].reputation[i] >= 0:
                count = count + 1
            i = i + 1
        cash = 2 * count
        influence = count
    else if tile == 7:
        count = market_count(s, p, 0, true) + market_count(s, p, 2, true)
        cash = 3 * count
        influence = count
    else if tile == 8:
        count = in_play(s, p)
        cash = count
        influence = count
    else if tile == 9 or tile == 18:
        let a = 0
        while a < 8:
            if tile == 9 and s.artists[a].promotion >= 4:
                count = count + 1
            if tile == 18 and s.artists[a].fame >= 15:
                count = count + 1
            a = a + 1
        cash = 2 * count
        if tile == 18:
            influence = count
    else if tile == 10:
        cash = 2 * (exhibited(s, p) + sold(s, p))
    else if tile == 11:
        count = sold(s, p)
        influence = count
        cash = 3 * count
    else if tile == 12:
        count = exhibited(s, p)
        influence = count
        cash = 3 * count
    else if tile == 13:
        let f = 0
        while f < 4:
            if acquired_form(s, p, f) > 0:
                count = count + 1
            f = f + 1
        influence = count
        cash = 2 * count
    else if tile >= 14 and tile <= 17:
        let form = tile - 14
        if tile == 16:
            form = 3
        if tile == 17:
            form = 2
        count = acquired_form(s, p, form)
        influence = count
        cash = 3 * count
    else if tile == 19:
        count = masterpieces(s, p)
        influence = 2 * count
        cash = 4 * count
    s.players[p].money = s.players[p].money + cash
    gain_influence(s, p, influence)

fun exhibition_value(State s, Int p) -> Int:
    let total = 0
    let i = 0
    while i < 4:
        let w = s.players[p].art[i]
        if w >= 0:
            total = total + art_value(s.artists[s.works[w].artist].fame)
        i = i + 1
    return total

fun goal_score(State s, Int p, Bool curator) -> Int:
    let card = s.players[p].dealer
    if curator:
        card = s.players[p].curator
    let counts : Int[4]
    let i = 0
    while i < 4:
        counts[i] = 0
        i = i + 1
    i = 0
    while i < 32:
        let include = s.works[i].owner == p + 2
        if curator:
            include = s.works[i].owner == p
        if include:
            counts[i / 8] = counts[i / 8] + 1
        i = i + 1
    if s.players[p].auction_form >= 0:
        if (curator and s.players[p].auction_goal == 0) or (!curator and s.players[p].auction_goal == 1):
            let f = s.players[p].auction_form
            counts[f] = counts[f] + 1
    let reward = 0
    let goal = 0
    while goal < 2:
        let required : Int[4]
        i = 0
        while i < 4:
            required[i] = 0
            i = i + 1
        i = 0
        while i < goal_size(card, goal, curator):
            let f = goal_form(card, goal, i, curator)
            required[f] = required[f] + 1
            i = i + 1
        let complete = true
        i = 0
        while i < 4:
            if counts[i] < required[i]:
                complete = false
            i = i + 1
        if complete:
            reward = reward + goal_reward(card, goal, curator)
        goal = goal + 1
    return reward

fun score_before_auction(State s):
    let col = 0
    while col < 3:
        let a = market_count(s, 0, col, false)
        let b = market_count(s, 1, col, false)
        let first_prize = 6
        let second_prize = 3
        if col == 2:
            first_prize = 15
            second_prize = 10
        if a > 0 and a == b:
            let split = (first_prize + second_prize) / 2
            s.players[0].money = s.players[0].money + split
            s.players[1].money = s.players[1].money + split
        else:
            if a > 0:
                let prize = second_prize
                if a > b:
                    prize = first_prize
                s.players[0].money = s.players[0].money + prize
            if b > 0:
                let prize = second_prize
                if b > a:
                    prize = first_prize
                s.players[1].money = s.players[1].money + prize
        col = col + 2
    let p = 0
    while p < 2:
        s.players[p].starter_tile = -1
        let i = 0
        while i < 6:
            if s.players[p].reputation[i] == 0:
                reputation_reward(s, p, 0)
            i = i + 1
        i = 0
        while i < 6:
            if s.players[p].reputation[i] > 0:
                reputation_reward(s, p, s.players[p].reputation[i])
            i = i + 1
        s.players[p].money = s.players[p].money + exhibition_value(s, p)
        p = p + 1
    let bid0 = auction_offer(s, 0, 0) + auction_offer(s, 0, 2)
    let bid1 = auction_offer(s, 1, 0) + auction_offer(s, 1, 2)
    s.actor = -1
    # ASSUMPTION: A8, RB p.15, step 3: an auction requires a positive bid.
    # If neither player made an offer, the renowned Work stays on its easel.
    if bid0 + bid1 > 0:
        s.actor = s.first
        if bid0 > bid1:
            s.actor = 0
        if bid1 > bid0:
            s.actor = 1
        # ASSUMPTION: A1, RB p.15, step 3: a complete auction tie after
        # comparing every used column is won by the Starting Player.
        if bid0 == bid1:
            let right0 = auction_offer(s, 0, 2)
            let right1 = auction_offer(s, 1, 2)
            if right0 > right1:
                s.actor = 0
            if right1 > right0:
                s.actor = 1
    if s.actor >= 0:
        s.phase = 40
    else:
        s.phase = 41

fun finish_scoring(State s):
    let p = 0
    while p < 2:
        s.players[p].money = s.players[p].money + goal_score(s, p, true) + goal_score(s, p, false) + influence_value(s.players[p].influence)
        p = p + 1
    let a = s.players[0].money
    let b = s.players[1].money
    if a == b:
        a = exhibited(s, 0) + sold(s, 0)
        b = exhibited(s, 1) + sold(s, 1)
    if a == b:
        a = total3(s.players[0].gallery)
        b = total3(s.players[1].gallery)
    if a == b:
        a = in_play(s, 0)
        b = in_play(s, 1)
    s.winner = 2
    if a > b:
        s.winner = 0
    if b > a:
        s.winner = 1
    s.phase = 99

fun boundary(State s):
    if !s.intermediate and (s.box[0] == 0 or s.box[1] == 0 or s.box[2] == 0):
        let p = 0
        while p < 2:
            gain_influence(s, p, 2 * s.players[p].gallery[1] + s.players[p].gallery[2])
            s.players[p].money = s.players[p].money + 2 * s.players[p].gallery[0] + s.players[p].gallery[2]
            p = p + 1
        s.intermediate = true
    if end_conditions(s) >= 2:
        s.ending = true
    s.turn = s.turn + 1
    if s.final_turns > 0:
        s.final_turns = s.final_turns - 1
        if s.final_turns == 0:
            score_before_auction(s)
            return
    else if s.ending and s.active != s.first:
        s.final_turns = 2
    s.active = 1 - s.active
    s.actor = s.active
    s.phase = 10
    s.main_done = false
    s.used_executive = false
    s.location = -1

fun finish_activity(State s):
    let p = s.actor
    if s.players[p].relocate_tile:
        s.players[p].relocate_tile = false
        if free_reputation(s, p):
            s.phase = 16
            return
        s.players[p].starter_tile = -1
    if p == s.active:
        if s.kicked >= 0:
            s.actor = s.kicked
            s.main_done = false
            s.used_executive = false
            if s.final_turns > 0:
                s.phase = 19
            else:
                s.phase = 14
        else:
            boundary(s)
    else:
        s.phase = 19

fun normalize(State s):
    let again = true
    while again:
        again = false
        if s.phase == 20:
            if s.effect_index == s.effect_count:
                let i = 0
                while i < s.effect_count:
                    s.effects[i].kind = -1
                    s.effects[i].value = 0
                    s.effects[i].amount = 0
                    i = i + 1
                s.effect_count = 0
                s.effect_index = 0
                s.phase = s.return_phase
                again = true
            else:
                let e = s.effects[s.effect_index]
                let p = s.actor
                let automatic = true
                # ASSUMPTION: A2, RB pp.6,11-13, step 2: unresolved meeting
                # and party icons use the identical illustrated intermediate
                # formulas on p.14 (2 Investors+Collectors; 2 VIPs+Collectors).
                if e.kind == 1:
                    gain_influence(s, p, 2 * s.players[p].gallery[1] + s.players[p].gallery[2])
                else if e.kind == 3:
                    s.players[p].money = s.players[p].money + 2 * s.players[p].gallery[0] + s.players[p].gallery[2]
                else if e.kind == 5:
                    # ASSUMPTION: A3, RB pp.11-13, step 2: free Assistant
                    # uses the next unemployed worker and the four-desk limit,
                    # like hiring; only payment is waived, hiring bonuses apply.
                    if s.players[p].unemployed > 0 and s.players[p].office < 4:
                        let index = 8 - s.players[p].unemployed
                        s.players[p].unemployed = s.players[p].unemployed - 1
                        s.players[p].office = s.players[p].office + 1
                        let bonus = hiring_bonus(index)
                        if bonus >= 0:
                            insert_bonus(s, s.effect_index + 1, bonus)
                else if e.kind == 6:
                    if can_sign(s, p):
                        s.contract_return = 20
                        s.refreshed = false
                        s.phase = 30
                else if e.kind == 9 and total3(s.bag) == 0:
                    # RB p.8: draw as many visitors as possible.
                    automatic = true
                else if e.kind == 10 and total3(s.players[p].lobby) == 0:
                    automatic = true
                else if e.kind == 11:
                    let source = e.value % 10
                    let cell = e.value / 10
                    take_assistant(s, p, source)
                    s.market[cell] = p
                else if e.kind == 15:
                    s.plaza[2] = s.plaza[2] + 1
                else if e.kind == 16:
                    s.artists[e.value].discovered = true
                    s.artists[e.value].fame = initial_fame(s.artists[e.value].tile)
                    s.artists[e.value].promotion = initial_promotion(s.artists[e.value].tile)
                    s.players[p].commission = e.value
                else:
                    automatic = false
                if automatic:
                    s.effect_index = s.effect_index + 1
                    again = true
        if s.phase == 18:
            finish_activity(s)
            again = true
        if s.phase == 19:
            if s.kicked_assistant:
                home_assistant(s, s.kicked)
            s.kicked = -1
            s.kicked_assistant = false
            boundary(s)
            again = true
        if s.phase == 41:
            finish_scoring(s)
        if s.phase == 2 and s.setup_index < 8:
            if s.artists[s.setup_index].discovered:
                s.setup_index = s.setup_index + 1
                again = true
        if s.phase == 2 and s.setup_index == 8:
            s.setup_index = 0
            s.phase = 3
        if s.phase == 9:
            # Initial draws have completed; choose the one renowned work.
            s.setup_index = 0

fun effect_kind(State s, Int kind) -> Bool:
    return s.phase == 20 and s.effect_index < s.effect_count and s.effects[s.effect_index].kind == kind

fun mask_count(Int mask) -> Int:
    let n = 0
    let c = 0
    while c < 3:
        if (mask & (1 << c)) != 0:
            n = n + 1
        c = c + 1
    return n

fun ticket_choice(State s, Int mask, Int replacements) -> Bool:
    if !effect_kind(s, 0) or mask < 1 or mask > 7 or replacements < 0 or replacements >= 27:
        return false
    let e = s.effects[s.effect_index]
    if mask_count(mask) != e.amount or (mask & e.value) != e.value:
        return false
    let box = s.box
    let c = 0
    while c < 3:
        if (mask & (1 << c)) != 0:
            if box[c] > 0:
                box[c] = box[c] - 1
            else if total3(box) > 0:
                let sub = replacements % 3
                if box[sub] == 0:
                    return false
                box[sub] = box[sub] - 1
        replacements = replacements / 3
        c = c + 1
    return true

fun receive_tickets(State s, Int mask, Int replacements):
    let c = 0
    while c < 3:
        if (mask & (1 << c)) != 0:
            if s.box[c] > 0:
                s.box[c] = s.box[c] - 1
                s.players[s.actor].tickets[c] = s.players[s.actor].tickets[c] + 1
            else:
                if total3(s.box) > 0:
                    let sub = replacements % 3
                    s.box[sub] = s.box[sub] - 1
                    s.discarded[sub] = s.discarded[sub] + 1
                # ASSUMPTION: A4, RB pp.2,14, step 3: if every physical
                # ticket of the desired color is in players' hands, the
                # exhausted supply cannot grant it; the box removal stands.
                if s.discarded[c] > 0:
                    s.discarded[c] = s.discarded[c] - 1
                    s.players[s.actor].tickets[c] = s.players[s.actor].tickets[c] + 1
        replacements = replacements / 3
        c = c + 1

fun fame_boost_legal(State s, Int boosts) -> Bool:
    if boosts < 0 or boosts > 7:
        return false
    let pos = s.players[s.actor].influence
    let i = 0
    while i < boosts:
        pos = previous_fame(pos)
        if pos < 0:
            return false
        i = i + 1
    return true

fun apply_fame_effect(State s, Int artist, Int boosts, Int base):
    let i = 0
    while i < boosts:
        s.players[s.actor].influence = previous_fame(s.players[s.actor].influence)
        i = i + 1
    fame_up(s, s.actor, artist, base + boosts)

fun start_recycle(State s, Int after):
    # RB p.9: all discarded AND displayed cards are reshuffled.
    let i = 0
    while i < 20:
        if s.cards[i].zone <= 5:
            s.cards[i].zone = -1
            s.cards[i].rank = 0
        i = i + 1
    s.shuffle_index = 0
    s.recycle_return = after
    s.phase = 31

fun refill_display(State s):
    let i = 0
    while i < 4:
        if card_top(s, i + 1) < 0:
            if card_top(s, 0) < 0:
                start_recycle(s, 20)
                return
            deal_card(s, i)
        i = i + 1

fun setup_used(State s, Int group, Int value) -> Bool:
    let i = 0
    while i < s.setup_index:
        if group == 3 and s.order[i] == value:
            return true
        if group == 4 and s.reputation_layout[i] == value:
            return true
        i = i + 1
    if group == 2:
        i = 0
        while i < 8:
            if s.artists[i].bonus == value:
                return true
            i = i + 1
    return false

@classes
act play() -> Game:
    frm s : State
    while s.phase != 99:
        actions:
            act choose_artist(Int variant) {s.phase == 0 and variant >= 0 and variant < 2}
                let a = s.setup_index
                s.artists[a].tile = a * 2 + variant
                s.setup_index = s.setup_index + 1
                if s.setup_index == 8:
                    s.setup_index = 0
                    s.phase = 1

            act first_artist(Int artist) {s.phase == 1 and artist >= 0 and artist < 8 and artist % 2 == 0}
                s.artists[artist].discovered = true
                s.artists[artist].fame = initial_fame(s.artists[artist].tile)
                s.artists[artist].promotion = initial_promotion(s.artists[artist].tile)
                s.phase = 2

            act choose_bonus(Int bonus) {s.phase == 2 and bonus >= 0 and bonus < 10 and !setup_used(s, 2, bonus)}
                s.artists[s.setup_index].bonus = bonus
                s.setup_index = s.setup_index + 1

            act arrange_work(Int work) {s.phase == 3 and work >= 0 and work < 32 and work / 8 == s.setup_index / 8 and !setup_used(s, 3, work)}
                s.order[s.setup_index] = work
                s.setup_index = s.setup_index + 1
                if s.setup_index == 32:
                    s.setup_index = 0
                    s.phase = 4

            act choose_reputation(Int tile) {s.phase == 4 and tile >= 0 and tile < 20 and !setup_used(s, 4, tile)}
                s.reputation_layout[s.setup_index] = tile
                s.setup_index = s.setup_index + 1
                if s.setup_index == 12:
                    s.setup_index = 0
                    s.phase = 5

            act arrange_contract(Int card) {s.phase == 5 and card >= 0 and card < 20 and s.cards[card].zone == -1}
                s.cards[card].zone = 0
                s.cards[card].rank = s.setup_index
                s.setup_index = s.setup_index + 1
                if s.setup_index == 20:
                    s.draw_rank = 20
                    let i = 0
                    while i < 4:
                        deal_card(s, i)
                        i = i + 1
                    s.setup_index = 0
                    s.phase = 6

            act choose_objective(Int card) {s.phase == 6 and card >= 0 and card < 4 and !(s.setup_index == 1 and s.players[0].curator == card) and !(s.setup_index == 3 and s.players[0].dealer == card)}
                if s.setup_index < 2:
                    s.players[s.setup_index].curator = card
                else:
                    s.players[s.setup_index - 2].dealer = card
                s.setup_index = s.setup_index + 1
                if s.setup_index == 4:
                    s.phase = 7
                    s.setup_index = 0

            act starting_player(Int player) {s.phase == 7 and player >= 0 and player < 2}
                s.first = player
                s.active = player
                s.actor = player
                let f = 0
                while f < 4:
                    let w = s.order[f * 8 + 1]
                    let n = 0
                    while n < work_ticket_count(w):
                        queue(s, 9, f, 1)
                        n = n + 1
                    f = f + 1
                let i = 0
                while i < 4:
                    queue(s, 9, 4, 1)
                    i = i + 1
                queue(s, 9, 5, 1)
                queue(s, 9, 6, 1)
                begin_effects(s, 9)

            act choose_renowned(Int form) {s.phase == 9 and form >= 0 and form < 4}
                let f = 0
                while f < 4:
                    let w = s.order[f * 8]
                    s.works[w].owner = -3
                    if f == form:
                        s.works[w].owner = -2
                        s.auction_work = w
                    f = f + 1
                s.setup_index = 0
                s.phase = 8

            act initial_location(Int location) {s.phase == 8 and location >= 0 and location < 4 and s.reputation_layout[8 + location] >= 0}
                let p = 1 - s.first
                if s.setup_index == 1:
                    p = s.first
                s.players[p].pawn = location
                s.players[p].starter_tile = s.reputation_layout[8 + location]
                s.reputation_layout[8 + location] = -1
                s.setup_index = s.setup_index + 1
                if s.setup_index == 2:
                    let i = 8
                    while i < 12:
                        s.reputation_layout[i] = -1
                        i = i + 1
                    s.phase = 10

            act move(Int destination, Int leave_source) {s.phase == 10 and destination >= 0 and destination < 4 and destination != s.players[s.active].pawn and leave_source >= -1 and leave_source <= 4 and (leave_source == -1 or (s.players[s.active].pawn >= 0 and source_available(s, s.active, leave_source)))}
                let p = s.active
                if leave_source >= 0:
                    take_assistant(s, p, leave_source)
                    s.location_assistant[s.players[p].pawn] = p
                s.actor = p
                s.location = destination
                if s.location_assistant[destination] >= 0:
                    let owner = s.location_assistant[destination]
                    s.location_assistant[destination] = -1
                    if owner == p:
                        home_assistant(s, p)
                    else:
                        s.kicked = owner
                        s.kicked_assistant = true
                let other = 1 - p
                if s.players[other].pawn == destination:
                    s.kicked = other
                    s.kicked_assistant = false
                    s.players[other].pawn = -1
                s.players[p].pawn = destination
                s.phase = 11

            act discover(Int artist) {location_action(s, 0) and artist >= 0 and artist < 8 and !s.artists[artist].discovered and s.players[s.actor].commission < 0}
                let p = s.actor
                let bonus = s.artists[artist].bonus
                s.artists[artist].bonus = -1
                add_bonus(s, artist_bonus(bonus))
                if artist % 2 == 1:
                    queue(s, 15, 0, 0)
                queue(s, 16, artist, 0)
                action_finished(s)

            act buy(Int artist, Int coins) {location_action(s, 0) and can_buy(s, s.actor, artist) and can_pay(s, s.actor, buy_cost(s, s.actor, artist), coins)}
                let p = s.actor
                let form = artist / 2
                let w = s.order[form * 8 + s.next_work[form]]
                let c = 0
                while c < 3:
                    s.plaza[c] = s.plaza[c] + s.work_visitors[form * 3 + c]
                    s.work_visitors[form * 3 + c] = 0
                    c = c + 1
                pay(s, p, buy_cost(s, p, artist), coins)
                queue(s, 13, artist, work_fame(w) + s.players[p].gallery[2])
                queue(s, 0, work_fixed_tickets(w), work_ticket_count(w))
                let slot = exhibited(s, p)
                s.players[p].art[slot] = w
                s.works[w].owner = p
                s.works[w].artist = artist
                if s.players[p].commission == artist:
                    s.players[p].commission = -1
                if slot == 2 and s.players[p].starter_tile >= 0:
                    s.players[p].relocate_tile = true
                s.next_work[form] = s.next_work[form] + 1
                if s.next_work[form] < 8:
                    let top = s.order[form * 8 + s.next_work[form]]
                    let n = 0
                    while n < work_ticket_count(top):
                        queue(s, 9, form, 1)
                        n = n + 1
                action_finished(s)

            act sign() {location_action(s, 1) and can_sign(s, s.actor)}
                s.refreshed = false
                s.contract_return = 12
                if s.actor != s.active:
                    s.contract_return = 18
                s.main_done = true
                s.phase = 30

            act refresh_contracts() {s.phase == 30 and !s.refreshed}
                s.refreshed = true
                let i = 0
                let exhausted = false
                while i < 4 and !exhausted:
                    if card_top(s, 0) < 0:
                        start_recycle(s, 30)
                        exhausted = true
                    else:
                        deal_card(s, i)
                    i = i + 1

            act recycle_contract(Int card) {s.phase == 31 and card >= 0 and card < 20 and s.cards[card].zone == -1}
                s.cards[card].zone = 0
                s.cards[card].rank = s.shuffle_index
                s.shuffle_index = s.shuffle_index + 1
                let left = false
                let i = 0
                while i < 20:
                    if s.cards[i].zone == -1:
                        left = true
                    i = i + 1
                if !left:
                    i = 0
                    while i < 4:
                        deal_card(s, i)
                        i = i + 1
                    # ASSUMPTION: A6, RB p.9, step 3: a reshuffle during
                    # refresh replaces the interrupted refresh with the new
                    # four-card display, rather than drawing four twice.
                    s.phase = s.recycle_return

            act take_contract(Int pile, Int slot) {s.phase == 30 and pile >= 0 and pile < 4 and slot >= 0 and slot < 3 and card_top(s, pile + 1) >= 0 and (s.players[s.actor].contracts[slot].id < 0 or s.players[s.actor].contracts[slot].face > 0)}
                let p = s.actor
                let old = s.players[p].contracts[slot].id
                if old >= 0:
                    s.cards[old].zone = 5
                    if s.players[p].contracts[slot].assistant:
                        home_assistant(s, p)
                else:
                    let fixed = 1
                    if slot == 1:
                        fixed = 2
                    if slot == 2:
                        fixed = 0
                    if s.contract_return == 20:
                        insert_effect(s, s.effect_index, 0, fixed, 1)
                    else:
                        queue(s, 0, fixed, 1)
                let card = card_top(s, pile + 1)
                s.players[p].contracts[slot].id = card
                s.players[p].contracts[slot].face = 0
                s.players[p].contracts[slot].assistant = false
                s.cards[card].zone = 6 + p * 3 + slot
                s.phase = 20
                # Card rewards must resolve before the original continuation.
                if s.contract_return != 20:
                    s.return_phase = s.contract_return
                refill_display(s)

            act decline_contract() {s.phase == 30 and s.refreshed}
                s.phase = s.contract_return

            act sell(Int slot, Int contract, Int visitor, Int orientation) {location_action(s, 1) and slot >= 0 and slot < 4 and contract >= 0 and contract < 3 and s.players[s.actor].art[slot] >= 0 and s.players[s.actor].contracts[contract].id >= 0 and s.players[s.actor].contracts[contract].face == 0 and contract_form(s.players[s.actor].contracts[contract].id) == s.players[s.actor].art[slot] / 8 and visitor >= -1 and visitor < 3 and ((visitor == -1 and total3(s.players[s.actor].gallery) == 0) or (visitor >= 0 and s.players[s.actor].gallery[visitor] > 0)) and orientation >= 1 and orientation <= 2 and (visitor != 1 or orientation == 1) and (visitor != 0 or orientation == 2)}
                let p = s.actor
                let w = s.players[p].art[slot]
                s.players[p].money = s.players[p].money + art_value(s.artists[s.works[w].artist].fame)
                s.works[w].owner = p + 2
                let i = slot
                while i < 3:
                    s.players[p].art[i] = s.players[p].art[i + 1]
                    i = i + 1
                s.players[p].art[3] = -1
                if visitor >= 0:
                    s.players[p].gallery[visitor] = s.players[p].gallery[visitor] - 1
                    s.plaza[visitor] = s.plaza[visitor] + 1
                if s.players[p].contracts[contract].assistant:
                    home_assistant(s, p)
                    s.players[p].contracts[contract].assistant = false
                s.players[p].contracts[contract].face = orientation
                action_finished(s)

            act hire(Int count, Int coins) {location_action(s, 2) and can_hire(s, s.actor, count) and can_pay(s, s.actor, hire_total(s, s.actor, count), coins)}
                let p = s.actor
                pay(s, p, hire_total(s, p, count), coins)
                let i = 0
                while i < count:
                    let index = 8 - s.players[p].unemployed
                    s.players[p].unemployed = s.players[p].unemployed - 1
                    s.players[p].office = s.players[p].office + 1
                    let bonus = hiring_bonus(index)
                    if bonus >= 0:
                        add_bonus(s, bonus)
                    i = i + 1
                action_finished(s)

            act promote(Int artist) {location_action(s, 2) and can_promote(s, s.actor, artist)}
                let level = s.artists[artist].promotion + 1
                s.players[s.actor].influence = s.players[s.actor].influence - level
                if s.artists[artist].token > 0:
                    let old = s.artists[artist].token
                    s.promotion_tokens[old - 1] = s.promotion_tokens[old - 1] + 1
                s.promotion_tokens[level - 1] = s.promotion_tokens[level - 1] - 1
                s.artists[artist].token = level
                s.artists[artist].promotion = level
                add_bonus(s, level - 1)
                queue(s, 17, artist, 1)
                action_finished(s)

            act reputation(Int cell, Int slot, Int source) {location_action(s, 3) and cell >= 0 and cell < 12 and can_market(s, s.actor, cell) and slot >= 0 and slot < 6 and s.players[s.actor].reputation[slot] < 0 and source_available(s, s.actor, source)}
                let p = s.actor
                let tile_index = (cell / 3) * 2 + (cell % 3) / 2
                gain_influence(s, p, 3 - cell % 3)
                s.players[p].reputation[slot] = s.reputation_layout[tile_index]
                s.reputation_layout[tile_index] = -1
                queue_reputation_bonus(s, slot)
                queue(s, 10, 0, 0)
                queue(s, 11, cell * 10 + source, 0)
                action_finished(s)

            act offer(Int cell, Int source) {location_action(s, 3) and cell >= 12 and cell < 21 and can_market(s, s.actor, cell) and source_available(s, s.actor, source)}
                # Payment choice is checked against the Influence gained first.
                gain_influence(s, s.actor, 3 - cell % 3)
                s.phase = 32
                s.setup_index = cell * 10 + source

            act pay_offer(Int coins) {s.phase == 32 and can_pay(s, s.actor, bid_cost(s.setup_index / 30), coins)}
                let cell = s.setup_index / 10
                let source = s.setup_index % 10
                pay(s, s.actor, bid_cost(cell / 3), coins)
                queue_auction_bonus(s, cell)
                queue(s, 11, cell * 10 + source, 0)
                action_finished(s)

            act unable_location() {(s.phase == 11 or s.phase == 15) and !any_location_action(s)}
                # ASSUMPTION: A7, RB p.5, step 3: if the chosen Location
                # has no legal action (even after an optional Executive),
                # finish that mandatory action without an effect. This is
                # only available when every action there is impossible.
                action_finished(s)

            act begin_tickets() {executive_possible(s)}
                s.executive_return = s.phase
                if s.phase == 14:
                    s.executive_return = 18
                s.used_executive = true
                s.phase = 13

            act visitor(Int color, Int origin) {s.phase == 13 and color >= 0 and color < 3 and s.players[s.actor].tickets[color] > 0 and visitor_move_legal(s, s.actor, color, origin)}
                s.players[s.actor].tickets[color] = s.players[s.actor].tickets[color] - 1
                s.discarded[color] = s.discarded[color] + 1
                move_visitor(s, s.actor, color, origin)

            act end_tickets() {s.phase == 13}
                s.phase = s.executive_return

            act use_contract(Int slot, Int source) {executive_possible(s) and slot >= 0 and slot < 3 and s.players[s.actor].contracts[slot].id >= 0 and !s.players[s.actor].contracts[slot].assistant and source_available(s, s.actor, source)}
                let p = s.actor
                take_assistant(s, p, source)
                s.players[p].contracts[slot].assistant = true
                s.used_executive = true
                let card = s.players[p].contracts[slot]
                if card.face == 0:
                    add_bonus(s, contract_bonus(card.id))
                else if card.face == 1:
                    add_bonus(s, 1)
                else:
                    add_bonus(s, 3)
                let after = 11
                if s.phase == 10:
                    after = 10
                if s.main_done:
                    after = 12
                if p != s.active:
                    after = 18
                begin_effects(s, after)

            act end_turn() {s.phase == 12}
                s.phase = 18

            act skip_kicked() {s.phase == 14}
                s.phase = 19

            act kicked_location() {s.phase == 14 and previous_fame(s.players[s.actor].influence) >= 0}
                s.players[s.actor].influence = previous_fame(s.players[s.actor].influence)
                s.phase = 15

            act relocate_reputation(Int slot) {s.phase == 16 and slot >= 0 and slot < 6 and s.players[s.actor].reputation[slot] == -1}
                let p = s.actor
                s.players[p].reputation[slot] = s.players[p].starter_tile
                s.players[p].starter_tile = -1
                queue_reputation_bonus(s, slot)
                queue(s, 10, 0, 0)
                begin_effects(s, 18)

            act take_tickets(Int mask, Int replacements) {ticket_choice(s, mask, replacements)}
                receive_tickets(s, mask, replacements)
                s.effect_index = s.effect_index + 1

            act draw_visitor(Int color) {effect_kind(s, 9) and color >= 0 and color < 3 and s.bag[color] > 0}
                s.bag[color] = s.bag[color] - 1
                let target = s.effects[s.effect_index].value
                if target < 4:
                    s.work_visitors[target * 3 + color] = s.work_visitors[target * 3 + color] + 1
                else if target == 4:
                    s.plaza[color] = s.plaza[color] + 1
                else:
                    s.players[target - 5].lobby[color] = s.players[target - 5].lobby[color] + 1
                s.effect_index = s.effect_index + 1

            act bonus_visitor(Int color) {s.phase == 20 and s.effect_index < s.effect_count and (effect_kind(s, 4) or effect_kind(s, 7)) and color >= 0 and color < 3 and (color != 2 or s.players[s.actor].gallery[2] < sold(s, s.actor) + 1) and ((effect_kind(s, 4) and s.bag[color] > 0) or (effect_kind(s, 7) and s.plaza[color] > 0))}
                if effect_kind(s, 4):
                    s.bag[color] = s.bag[color] - 1
                else:
                    s.plaza[color] = s.plaza[color] - 1
                s.players[s.actor].gallery[color] = s.players[s.actor].gallery[color] + 1
                s.effect_index = s.effect_index + 1

            act unavailable_visitor() {s.phase == 20 and (effect_kind(s, 4) or effect_kind(s, 7)) and !bonus_visitor_available(s)}
                s.effect_index = s.effect_index + 1

            act send_lobby(Int color) {effect_kind(s, 10) and color >= 0 and color < 3 and s.players[s.actor].lobby[color] > 0}
                s.players[s.actor].lobby[color] = s.players[s.actor].lobby[color] - 1
                s.plaza[color] = s.plaza[color] + 1
                s.effect_index = s.effect_index + 1

            act fame(Int boosts) {(effect_kind(s, 13) or effect_kind(s, 17)) and fame_boost_legal(s, boosts)}
                let e = s.effects[s.effect_index]
                let base = e.amount
                if e.kind == 17:
                    base = base + s.players[s.actor].gallery[2]
                apply_fame_effect(s, e.value, boosts, base)
                s.effect_index = s.effect_index + 1

            act bonus_fame(Int artist, Int boosts) {effect_kind(s, 8) and artist >= 0 and artist < 8 and s.artists[artist].discovered and fame_boost_legal(s, boosts)}
                # ASSUMPTION: A5, RB pp.2,7,12, step 3: the pictured '3 Fame'
                # bonus chooses one already discovered Artist. It permits
                # spending Influence, as p.13 allows on any Fame increase.
                apply_fame_effect(s, artist, boosts, 3)
                s.effect_index = s.effect_index + 1

            act auction(Int goal) {s.phase == 40 and goal >= 0 and goal < 2}
                let form = s.auction_work / 8
                s.players[s.actor].auction_form = form
                s.players[s.actor].auction_goal = goal
                let f = maximum(s.artists[form * 2].fame, s.artists[form * 2 + 1].fame)
                # ASSUMPTION: A9, RB p.15, step 3: if this form has no
                # discovered Artist, its auction money value is zero; the
                # renowned Work still helps the chosen objective normally.
                s.players[s.actor].money = s.players[s.actor].money + art_value(f)
                s.phase = 41
        normalize(s)

fun bonus_visitor_available(State s) -> Bool:
    let color = 0
    while color < 3:
        if color != 2 or s.players[s.actor].gallery[2] < sold(s, s.actor) + 1:
            if effect_kind(s, 4) and s.bag[color] > 0:
                return true
            if effect_kind(s, 7) and s.plaza[color] > 0:
                return true
        color = color + 1
    return false

