import game

fun test_initial_state() -> Bool:
    let g = play()
    return invariant(g.state) and g.state.zoos[0].money == 25 and g.state.zoos[1].appeal == 1 and hand_count(g.state, 0) == 4 and g.state.deck_position == 22 and g.state.projects[0].claimed[0] == 2 and !g.is_done()

fun test_action_order_and_illegality() -> Bool:
    let g = play()
    if can g.begin_action(1, 4, 0, 0, false):
        return false
    if can g.build_tile(7, 3, 0):
        return false
    if can g.begin_action(0, -1, 0, 0, false):
        return false
    if can g.begin_action(0, 4, 1, 0, false):
        return false
    g.begin_action(0, 4, 0, 0, false)
    if can g.end_action():
        return false
    g.sponsor_money()
    g.end_action()
    g.end_turn()
    return g.state.turn == 1 and g.state.zoos[0].money == 30 and g.state.break_left == 4 and g.state.zoos[0].slots[0] == 4

fun test_hex_geometry_and_build() -> Bool:
    let g = play()
    if !adjacent(1, 9) or adjacent(0, 10) or distance(0, 3) != 3:
        return false
    g.begin_action(0, 2, 0, 0, false)
    if can g.build_tile(7, 8, 0):
        return false
    if can g.build_tile(6, 3, 0):
        return false
    g.build_tile(7, 3, 0)
    if g.state.zoos[0].money != 23 or g.state.zoos[0].appeal != 1:
        return false
    g.end_action()
    g.end_turn()
    return g.state.zoos[0].cells[3] == 2 and g.state.zoos[0].buildings == 3 and invariant(g.state)

fun test_x_tokens_and_constriction() -> Bool:
    let g = play()
    g.state.zoos[0].constriction[0] = 1
    if can g.begin_action(0, 0, 0, 0, false):
        return false
    g.begin_action(0, 0, 0, 0, true)
    g.end_turn()
    return g.state.zoos[0].xtokens == 1 and g.state.zoos[0].constriction[0] == 0

fun test_university_and_workers() -> Bool:
    let g = play()
    g.begin_action(0, 3, 0, 0, false)
    g.association(2, 0)
    if g.state.zoos[0].workers != 0 or g.state.zoos[0].universities[0] != 1:
        return false
    if can g.association(0, 0):
        return false
    g.end_action()
    g.end_turn()
    return g.state.university_supply[0] == 0 and g.state.zoos[0].reputation == 2

fun test_donation_and_project_constraints() -> Bool:
    let g = play()
    g.state.zoos[0].upgraded[3] = 1
    g.begin_action(0, 3, 0, 0, false)
    if can g.donate():
        return false
    if can g.conservation_project(0, 0, 0, 0):
        return false
    g.association(0, 0)
    g.donate()
    if can g.donate():
        return false
    return g.state.zoos[0].money == 20 and g.state.zoos[0].conservation == 1 and g.state.donation_index == 1

fun test_card_data_and_special_enclosures() -> Bool:
    let g = play()
    let c = card_data(0)
    if c.cost != 8 or c.ability != 7 or c.parameter != 2:
        return false
    if building_size(8) != 3 or building_size(9) != 5 or building_size(10) != 5:
        return false
    g.state.owner[0] = 2
    if !can_animal(g.state, 0, 0, 0):
        return false
    play_animal(g.state, 0, 0, 0)
    if g.state.zoos[0].money != 17 or g.state.zoos[0].appeal != 3:
        return false
    release_animal(g.state, 0, 0)
    return g.state.zoos[0].appeal == 0 and g.state.zoos[0].occupants[0] == 0 and g.state.owner[0] == 6 and g.state.zoos[0].icons[1] == 0

fun test_posturing_and_digging_effects() -> Bool:
    let g = play()
    enqueue(g.state, 18, 0, 1, false)
    g.effect(1, 0, 3)
    if g.state.zoos[0].money != 25 or g.state.zoos[0].appeal != 1:
        return false
    enqueue(g.state, 7, 0, 2, false)
    g.effect(0, 127, 0)
    if g.state.owner[127] != 6 or g.state.display[5] != 149:
        return false
    g.effect(1, 133, 0)
    return g.state.owner[133] == 6 and g.state.owner[150] == 2 and hand_count(g.state, 0) == 4 and g.state.effects.empty()

fun test_milestones_and_scoring_examples() -> Bool:
    let g = play()
    gain_conservation(g.state, 0, 10)
    if g.state.discard_milestone != 1 or g.state.effects.size() != 3:
        return false
    g.discard_final(0, 1)
    g.discard_final(1, 3)
    if !ready(g.state):
        return false
    return 72 - target_number(16) == -4 and 79 - target_number(18) == 9 and 64 == target_number(20) and income_value(7) == 11

fun test_recycling_and_track_caps() -> Bool:
    let g = play()
    g.state.deck_position = 212
    g.state.recycle_cursor = 0
    g.state.owner[0] = 6
    if draw_id(g.state) != 0:
        return false
    gain_appeal(g.state.zoos[0], 200)
    gain_conservation(g.state, 0, 100)
    return g.state.zoos[0].appeal == 113 and g.state.zoos[0].conservation == 41

fun test_kiosk_counts_distinct_buildings() -> Bool:
    let g = play()
    if kiosk_income(g.state.zoos[0]) != 0:
        return false
    build(g.state, 0, 7, 3, 0, true)
    return kiosk_income(g.state.zoos[0]) == 1

fun test_animal_strength_and_mandatory_card_draws() -> Bool:
    let g = play()
    if can g.begin_action(0, 0, 0, 0, false):
        return false
    g.state.zoos[0].xtokens = 1
    if !(can g.begin_action(0, 0, 1, 0, false)):
        return false
    g.state.zoos[0].slots[1] = 2
    g.state.zoos[0].slots[2] = 3
    g.state.zoos[0].slots[3] = 4
    g.state.zoos[0].slots[4] = 1
    g.begin_action(0, 4, 0, 0, false)
    g.draw_deck()
    if can g.end_action():
        return false
    g.draw_deck()
    g.draw_deck()
    g.end_action()
    g.effect(0, 133, 0)
    g.end_turn()
    return hand_count(g.state, 0) == 6 and g.state.deck_position == 25 and g.state.owner[133] == 6 and invariant(g.state)

fun test_distinct_upgraded_association_tasks() -> Bool:
    let g = play()
    g.state.zoos[0].hired = 3
    g.state.zoos[0].workers = 3
    g.state.zoos[0].upgraded[3] = 1
    g.state.zoos[0].xtokens = 5
    g.begin_action(0, 3, 5, 0, false)
    g.association(0, 0)
    if can g.association(0, 0):
        return false
    g.association(1, 0)
    g.association(2, 1)
    g.end_action()
    g.end_turn()
    return g.state.zoos[0].workers == 0 and g.state.zoos[0].icons[12] == 2 and g.state.zoos[0].reputation == 3 and g.state.zoos[0].partners[0] == 1 and invariant(g.state)

fun test_multiplier_two_actions_then_break() -> Bool:
    let g = play()
    g.state.zoos[0].multiplier[4] = 1
    g.begin_action(0, 4, 0, 1, false)
    g.sponsor_money()
    g.end_action()
    if g.state.stage != 1 or g.state.zoos[0].money != 30 or g.state.break_left != 4:
        return false
    g.sponsor_money()
    g.end_action()
    if g.state.zoos[0].money != 35 or g.state.break_left != 0:
        return false
    g.end_turn()
    g.discard_hand(0, 136)
    g.discard_hand(1, 144)
    g.income()
    g.income()
    return g.state.breaks == 1 and g.state.turn == 1 and g.state.zoos[0].money == 42 and g.state.zoos[0].xtokens == 1 and g.state.zoos[0].multiplier[4] == 0

fun test_venom_payment_and_break_cleanup() -> Bool:
    let g = play()
    g.state.zoos[1].appeal = 10
    enqueue(g.state, 25, 0, 2, false)
    g.effect(0, 0, 0)
    if g.state.zoos[1].venom[0] != 1 or g.state.zoos[1].venom[1] != 1:
        return false
    g.begin_action(0, 4, 0, 0, false)
    g.sponsor_money()
    g.end_action()
    g.end_turn()
    g.begin_action(1, 4, 0, 0, false)
    g.sponsor_money()
    g.end_action()
    if g.state.zoos[1].money != 28:
        return false
    g.end_turn()
    return g.state.stage == 3 and g.state.zoos[1].venom[0] == 0 and g.state.zoos[1].venom[1] == 0 and invariant(g.state)
