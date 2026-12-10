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
    return art_value(9) == 11 and art_value(12) == 14 and art_value(19) == 20 and previous_money(13) == 12 and previous_money(12) == 8 and previous_fame(12) == 10 and previous_fame(10) == 5 and influence_value(23) == 8 and influence_value(25) == 10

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
