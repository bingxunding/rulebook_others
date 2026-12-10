import game

fun test_initial_components() -> Bool:
    let g = play()
    return g.s.phase == 0 and g.s.players[0].money == 10 and g.s.players[1].influence == 10 and g.s.players[0].office == 2 and g.s.players[0].unemployed == 8 and total3(g.s.bag) == 24 and total3(g.s.box) == 30 and !g.is_done()

fun test_setup_legality() -> Bool:
    let g = play()
    if can g.choose_artist(-1):
        return false
    if can g.choose_artist(2):
        return false
    if can g.first_artist(0):
        return false
    let i = 0
    while i < 8:
        g.choose_artist(0)
        i = i + 1
    if can g.first_artist(1):
        return false
    g.first_artist(0)
    return g.s.artists[0].fame == 4 and g.s.artists[0].discovered and g.s.phase == 2 and g.s.setup_index == 1

fun test_track_relations() -> Bool:
    # RB pp.8,12-14: 9 Fame ->11 sale;12->14;13 Influence ->12->8.
    return art_value(9) == 11 and art_value(12) == 14 and art_value(19) == 20 and previous_money(13) == 12 and previous_money(12) == 8 and previous_fame(12) == 10 and previous_fame(10) == 5 and influence_value(23) == 8 and influence_value(25) == 9 and influence_value(28) == 12

fun test_payment() -> Bool:
    let s : State
    s.players[0].influence = 13
    s.players[0].money = 3
    if !can_pay(s, 0, 5, 2) or can_pay(s, 0, 5, 1) or can_pay(s, 0, 5, 6):
        return false
    pay(s, 0, 5, 2)
    return s.players[0].money == 0 and s.players[0].influence == 8

fun test_collectors_and_paths() -> Bool:
    let s : State
    s.players[0].lobby[2] = 2
    if !visitor_move_legal(s, 0, 2, 1):
        return false
    move_visitor(s, 0, 2, 1)
    if visitor_move_legal(s, 0, 2, 1):
        return false
    s.players[1].lobby[1] = 1
    move_visitor(s, 0, 1, 2)
    move_visitor(s, 0, 1, 0)
    move_visitor(s, 0, 1, 1)
    return s.players[0].gallery[1] == 1 and s.players[0].gallery[2] == 1 and s.players[1].lobby[1] == 0 and s.plaza[1] == 0

fun test_fame_and_retirement() -> Bool:
    let s : State
    s.artists[0].tile = 0
    s.artists[0].discovered = true
    s.artists[0].fame = 18
    fame_up(s, 0, 0, 4)
    if s.players[0].money != 15 or s.artists[0].fame != 19 or can_buy(s, 0, 0):
        return false
    fame_up(s, 0, 0, 3)
    s.players[0].commission = 0
    return s.players[0].money == 15 and can_buy(s, 0, 0) and buy_cost(s, 0, 0) == 4

fun test_office_limit() -> Bool:
    let s : State
    s.players[0].office = 4
    home_assistant(s, 0)
    return s.players[0].office == 4 and s.players[0].removed == 1 and !can_hire(s, 0, 1)

fun test_columns_and_middle_exclusion() -> Bool:
    let s : State
    if column_access(s, 0, 0):
        return false
    s.players[0].lobby[0] = 1
    if !column_access(s, 0, 0) or column_access(s, 0, 2):
        return false
    s.players[0].lobby[2] = 1
    return column_access(s, 0, 2) and !column_access(s, 0, 1)

fun test_ticket_rules() -> Bool:
    let s : State
    queue(s, 0, 1, 2)
    begin_effects(s, 12)
    if ticket_choice(s, 1, 0) or ticket_choice(s, 6, 0) or !ticket_choice(s, 3, 0):
        return false
    s.box[2] = 0
    s.discarded[2] = 10
    receive_tickets(s, 5, 0)
    return s.box[0] == 8 and s.box[1] == 10 and s.players[0].tickets[0] == 1 and s.players[0].tickets[2] == 1 and s.discarded[0] == 1 and s.discarded[2] == 9

fun test_reputation_formulas() -> Bool:
    let s : State
    s.players[0].gallery[2] = 2
    reputation_reward(s, 0, 1)
    if s.players[0].money != 16 or s.players[0].influence != 12:
        return false
    reputation_reward(s, 0, 0)
    return s.players[0].money == 20

fun test_intermediate_once_and_final_round() -> Bool:
    let s : State
    s.players[0].gallery[0] = 2
    s.players[0].gallery[1] = 3
    s.players[0].gallery[2] = 1
    s.box[0] = 0
    boundary(s)
    if s.players[0].money != 15 or s.players[0].influence != 17 or !s.intermediate or s.ending:
        return false
    s.bag[0] = 0
    s.bag[1] = 0
    s.bag[2] = 0
    s.box[1] = 0
    s.box[2] = 0
    boundary(s)
    return s.final_turns == 2 and s.active == 0 and s.players[0].money == 15 and s.players[0].influence == 17

fun test_shared_win() -> Bool:
    let s : State
    s.players[0].curator = 1
    s.players[1].curator = 1
    s.players[0].dealer = 1
    s.players[1].dealer = 1
    finish_scoring(s)
    return s.phase == 99 and s.winner == 2 and s.players[0].money == 13 and s.players[1].money == 13

# These unit fixtures isolate the stated rule under test. Values not relevant
# to that rule retain initialized defaults; no expected value comes from replay.
fun fixture(Int location) -> Game:
    let g = play()
    g.s.phase = 11
    g.s.location = location
    g.s.players[0].pawn = location
    let i = 0
    while i < 8:
        g.s.artists[i].tile = i * 2
        i = i + 1
    i = 0
    while i < 32:
        g.s.order[i] = i
        i = i + 1
    g.s.artists[0].discovered = true
    g.s.artists[0].fame = 4
    return g

fun test_action_order_and_illegal_bounds() -> Bool:
    let g = fixture(0)
    if can g.hire(1, 0):
        return false
    if can g.buy(-1, 0):
        return false
    if can g.buy(8, 0):
        return false
    if can g.buy(0, -1):
        return false
    if can g.end_turn():
        return false
    if can g.unable_location():
        return false
    g.buy(0, 0)
    if can g.end_turn():
        return false
    g.fame(0)
    g.take_tickets(1, 0)
    # Newly uncovered photograph 2 has two tickets, hence two draws.
    g.draw_visitor(0)
    g.draw_visitor(1)
    return (can g.end_turn()) and !(can g.buy(0, 0)) and g.s.players[0].money == 6 and g.s.artists[0].fame == 5

fun test_discovery_commission_and_red_collector() -> Bool:
    let g = fixture(0)
    g.s.artists[1].bonus = 1
    g.discover(1)
    if g.s.plaza[2] != 1 or g.s.players[0].commission != 1 or !g.s.artists[1].discovered:
        return false
    if can g.discover(2):
        return false
    g.s.artists[1].fame = 18
    return buy_cost(g.s, 0, 1) == 1 and signatures_free(g.s, 1) == 1

fun test_two_signature_limit() -> Bool:
    let g = fixture(0)
    g.s.players[0].art[0] = 1
    g.s.players[1].art[0] = 2
    g.s.works[1].artist = 0
    g.s.works[1].owner = 0
    g.s.works[2].artist = 0
    g.s.works[2].owner = 1
    if can_buy(g.s, 0, 0):
        return false
    g.s.works[2].owner = 3
    g.s.players[1].art[0] = -1
    return can_buy(g.s, 0, 0) and signatures_free(g.s, 0) == 1

fun test_fourth_slot_requires_masterpiece() -> Bool:
    let g = fixture(0)
    let i = 0
    while i < 3:
        g.s.players[0].art[i] = i + 1
        g.s.works[i + 1].artist = 0
        g.s.works[i + 1].owner = 0
        i = i + 1
    g.s.artists[2].discovered = true
    g.s.artists[2].fame = 3
    if can_buy(g.s, 0, 2):
        return false
    g.s.artists[0].fame = 19
    return can_buy(g.s, 0, 2)

fun test_hire_two_cost_and_bonus() -> Bool:
    let g = fixture(2)
    g.hire(2, 0)
    if g.s.players[0].office != 4 or g.s.players[0].unemployed != 6 or g.s.players[0].money != 7:
        return false
    g.take_tickets(1, 0)
    return g.s.players[0].tickets[0] == 1 and g.s.box[0] == 9 and g.s.phase == 12

fun test_promotion_visitor_precedes_fame() -> Bool:
    let g = fixture(2)
    g.s.artists[0].promotion = 4
    g.s.artists[0].token = 4
    g.s.promotion_tokens[3] = 0
    g.promote(0)
    if g.s.players[0].influence != 5 or g.s.promotion_tokens[3] != 1 or g.s.promotion_tokens[4] != 12:
        return false
    g.bonus_visitor(2)
    g.fame(0)
    # Promotion earns a Collector first, so the subsequent Fame gain is 2.
    return g.s.artists[0].fame == 6 and g.s.players[0].gallery[2] == 1 and g.s.phase == 12

fun test_promotion_token_exhaustion() -> Bool:
    let g = fixture(2)
    g.s.artists[0].promotion = 0
    g.s.promotion_tokens[0] = 0
    if can g.promote(0):
        return false
    g.s.promotion_tokens[0] = 1
    return can g.promote(0)

fun test_contract_bonus_once_and_return_on_sale() -> Bool:
    let g = fixture(1)
    g.s.players[0].contracts[0].id = 0
    g.s.players[0].art[0] = 1
    g.s.works[1].owner = 0
    g.s.works[1].artist = 0
    g.s.plaza[1] = 1
    g.use_contract(0, 0)
    g.bonus_visitor(1)
    if can g.use_contract(0, 0):
        return false
    g.sell(0, 0, 1, 1)
    return g.s.players[0].money == 15 and g.s.players[0].office == 2 and g.s.players[0].contracts[0].face == 1 and !g.s.players[0].contracts[0].assistant and g.s.plaza[1] == 1 and sold(g.s, 0) == 1

fun test_sale_orientation_and_collector_limit_increase() -> Bool:
    let g = fixture(1)
    g.s.players[0].contracts[0].id = 0
    g.s.players[0].art[0] = 1
    g.s.works[1].owner = 0
    g.s.works[1].artist = 0
    g.s.players[0].gallery[0] = 1
    if can g.sell(0, 0, 0, 1):
        return false
    if can g.sell(0, 0, -1, 2):
        return false
    g.sell(0, 0, 0, 2)
    g.s.players[0].gallery[2] = 1
    g.s.players[0].lobby[2] = 1
    return visitor_move_legal(g.s, 0, 2, 1) and g.s.players[0].contracts[0].face == 2

fun test_contract_refresh_covered_pile_and_decline() -> Bool:
    let g = fixture(1)
    let i = 0
    while i < 20:
        g.s.cards[i].zone = 0
        g.s.cards[i].rank = i
        i = i + 1
    i = 0
    while i < 4:
        deal_card(g.s, i)
        i = i + 1
    g.sign()
    g.refresh_contracts()
    if card_top(g.s, 1) != 4 or g.s.cards[0].zone != 1:
        return false
    g.decline_contract()
    return g.s.phase == 12 and g.s.players[0].contracts[0].id == -1

fun test_contract_reshuffle_excludes_held_cards() -> Bool:
    let g = fixture(1)
    let i = 0
    while i < 20:
        g.s.cards[i].zone = 5
        i = i + 1
    g.s.cards[19].zone = 6
    g.s.players[0].contracts[0].id = 19
    g.sign()
    g.refresh_contracts()
    if can g.recycle_contract(19):
        return false
    i = 0
    while i < 19:
        g.recycle_contract(i)
        i = i + 1
    return g.s.phase == 30 and card_top(g.s, 1) == 0 and card_top(g.s, 4) == 3 and g.s.cards[19].zone == 6

fun test_market_requires_row_and_assistant() -> Bool:
    let g = fixture(3)
    g.s.players[0].lobby[0] = 1
    g.s.reputation_layout[6] = 4
    if can g.reputation(9, 0, 0):
        return false
    g.s.works[1].owner = 2
    if !(can g.reputation(9, 0, 0)) or (can g.reputation(10, 0, 0)):
        return false
    g.s.players[0].office = 0
    return !(can g.reputation(9, 0, 0))

fun test_kicked_location_and_assistant_reuse() -> Bool:
    let g = fixture(3)
    g.s.phase = 14
    g.s.active = 1
    g.s.actor = 0
    g.s.kicked = 0
    g.s.kicked_assistant = true
    g.s.players[0].office = 0
    g.s.players[0].pawn = 2
    g.s.players[0].lobby[0] = 1
    g.kicked_location()
    if g.s.players[0].influence != 5:
        return false
    g.offer(12, 5)
    g.pay_offer(0)
    g.take_tickets(1, 0)
    # Kicked Assistant stays in the market. Pawn at media must stay there.
    return g.s.market[12] == 0 and g.s.players[0].office == 0 and g.s.players[0].pawn == 2 and g.s.kicked == -1 and g.s.active == 0

fun test_move_leave_and_kick_own_assistant() -> Bool:
    let g = fixture(0)
    g.s.phase = 10
    g.s.location_assistant[2] = 0
    g.s.players[0].office = 1
    g.move(2, 0)
    return g.s.location_assistant[0] == 0 and g.s.location_assistant[2] == -1 and g.s.players[0].office == 1 and g.s.kicked == -1 and g.s.phase == 11

fun test_executive_before_movement() -> Bool:
    let g = fixture(0)
    g.s.phase = 10
    g.s.players[0].tickets[1] = 1
    g.s.players[0].lobby[1] = 1
    g.begin_tickets()
    g.visitor(1, 1)
    g.end_tickets()
    if g.s.phase != 10 or !g.s.used_executive:
        return false
    g.move(1, -1)
    return !(can g.begin_tickets()) and g.s.players[0].gallery[1] == 1

fun test_starter_reputation_relocation() -> Bool:
    let g = fixture(0)
    g.s.players[0].starter_tile = 10
    g.s.players[0].relocate_tile = true
    g.s.players[0].lobby[1] = 1
    g.s.phase = 12
    g.end_turn()
    if g.s.phase != 16:
        return false
    g.relocate_reputation(5)
    g.send_lobby(1)
    return g.s.players[0].starter_tile == -1 and g.s.players[0].reputation[5] == 10 and g.s.players[0].office == 3 and g.s.players[0].unemployed == 7 and g.s.plaza[1] == 1 and g.s.active == 1

fun test_visitor_bonus_exhaustion_and_collector_cap() -> Bool:
    let g = fixture(0)
    g.s.players[0].gallery[2] = 1
    g.s.bag[0] = 0
    g.s.bag[1] = 0
    queue(g.s, 4, 0, 0)
    begin_effects(g.s, 12)
    if can g.bonus_visitor(2):
        return false
    g.unavailable_visitor()
    return g.s.phase == 12 and g.s.bag[2] == 4

fun test_majority_tie_and_auction_tiebreak() -> Bool:
    let s : State
    s.market[12] = 0
    s.market[15] = 1
    s.market[2] = 0
    s.market[14] = 1
    s.market[18] = 0
    # Left: p0 has 2, p1 has 1 =>6/3. Right tied =>12 each.
    # Offers p0=7, p1=4, hence p0 wins.
    score_before_auction(s)
    if s.players[0].money != 28 or s.players[1].money != 25 or s.actor != 0:
        return false
    let t : State
    t.market[18] = 0
    t.market[20] = 1
    score_before_auction(t)
    return t.actor == 1

fun test_all_reputation_categories() -> Bool:
    # One matching item per category: manually listed payouts on RB p.20.
    let expected_cash : Int[20]
    let expected_inf : Int[20]
    let i = 0
    while i < 20:
        expected_cash[i] = 0
        expected_inf[i] = 0
        i = i + 1
    expected_cash[0] = 3
    expected_cash[1] = 3
    expected_cash[2] = 2
    expected_cash[3] = 2
    expected_cash[4] = 3
    expected_cash[5] = 4
    expected_cash[6] = 2
    expected_cash[7] = 3
    expected_cash[8] = 2
    expected_cash[9] = 2
    expected_cash[10] = 4
    expected_cash[11] = 3
    expected_cash[12] = 3
    expected_cash[13] = 4
    expected_cash[14] = 3
    expected_cash[15] = 3
    expected_cash[18] = 2
    expected_cash[19] = 4
    i = 0
    while i < 20:
        let s : State
        s.players[0].gallery[0] = 1
        s.players[0].gallery[1] = 1
        s.players[0].gallery[2] = 1
        s.players[0].reputation[0] = i
        s.players[0].art[0] = 1
        s.works[1].owner = 0
        s.works[1].artist = 0
        s.works[8].owner = 2
        s.artists[0].fame = 19
        s.artists[0].promotion = 4
        s.market[12] = 0
        reputation_reward(s, 0, i)
        let influence = 0
        if (i >= 1 and i <= 3) or i == 6 or i == 7 or i == 11 or i == 12 or i == 14 or i == 15 or i == 18:
            influence = 1
        if i == 8 or i == 13 or i == 19:
            influence = 2
        if s.players[0].money != 10 + expected_cash[i] or s.players[0].influence != 10 + influence:
            return false
        i = i + 1
    return true

fun test_goal_overlap_and_auction_assignment() -> Bool:
    let s : State
    s.players[0].curator = 0
    s.players[0].dealer = 0
    s.works[1].owner = 0
    s.works[8].owner = 0
    s.works[9].owner = 0
    s.works[16].owner = 0
    s.players[0].auction_form = 3
    s.players[0].auction_goal = 0
    # Photo+sculpture+digital and two paintings+sculpture+digital overlap.
    if goal_score(s, 0, true) != 25:
        return false
    s.works[8].owner = 2
    s.works[16].owner = 2
    s.works[24].owner = 2
    if goal_score(s, 0, false) != 15:
        return false
    s.works[24].owner = -1
    s.players[0].auction_goal = 1
    return goal_score(s, 0, false) == 15

fun test_no_legal_location_has_fallback() -> Bool:
    let g = fixture(3)
    if !(can g.unable_location()):
        return false
    g.unable_location()
    return can g.end_turn()
