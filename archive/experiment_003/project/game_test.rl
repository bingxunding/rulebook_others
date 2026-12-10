import game

fun initialized() -> Game:
    let game = play()
    game.choose_start(0)
    let i = 49
    while i > 0:
        game.shuffle_swap(i)
        i = i - 1
    game.place_keep(0)
    game.starting_building(1)
    game.starting_building(4)
    game.starting_building(4)
    game.place_eyrie(11)
    game.choose_initial_leader(0)
    return game

fun test_initial_state() -> Bool:
    let game = play()
    return game.s.reserve[0] == 25 and game.s.reserve[1] == 20 and game.s.deck_size == 50 and game.s.zone[50] == 10 and !game.is_done() and (can game.choose_start(1)) and !(can game.place_keep(0))

fun test_standard_setup() -> Bool:
    let game = initialized()
    return game.s.stage == 10 and game.s.reserve[0] == 14 and game.s.reserve[1] == 14 and game.s.deck_size == 44 and game.s.zone[0] == 2 and game.s.zone[3] == 3 and game.s.map[11].warriors[0] == 0 and game.s.map[11].warriors[1] == 6 and game.s.map[1].wood == 1 and game.s.wood_supply == 7 and game.s.items[2] == 1 and game.s.items[3] == 1

fun test_ruins_and_building_slots() -> Bool:
    let game = initialized()
    game.finish_crafting()
    return !game.s.open_slot(0) and !game.s.open_slot(1) and !game.s.open_slot(4) and game.s.open_slot(2) and !(can game.build(0, 0)) and !(can game.build(2, 1))

fun test_rule_and_movement() -> Bool:
    let s : State
    s.map[5].warriors[0] = 2
    s.map[5].warriors[1] = 2
    if s.rule(0, 5) or !s.rule(1, 5):
        return false
    if !s.can_move(1, 5, 6, 1) or s.can_move(0, 5, 6, 1):
        return false
    s.map[6].warriors[0] = 1
    return s.can_move(0, 5, 6, 2) and !s.can_move(0, 5, 7, 1) and !s.can_move(0, -1, 0, 1) and !s.can_move(0, 5, 6, 3)

fun test_recruit_once_and_march_order() -> Bool:
    let game = initialized()
    game.finish_crafting()
    game.recruit()
    if !(can game.recruit_here(4)) or (can game.march()):
        return false
    game.recruit_here(4)
    if game.s.map[4].warriors[0] != 2 or (can game.recruit()):
        return false
    game.march()
    game.march_move(4, 5, 2)
    if game.s.stage != 12 or (can game.overwork(1, 2)):
        return false
    game.march_move(5, 4, 2)
    return game.s.stage == 11 and game.s.actions_left == 1 and game.s.map[4].warriors[0] == 2

fun test_overwork_build_cost_and_score() -> Bool:
    let game = initialized()
    game.finish_crafting()
    game.overwork(1, 2)
    if !(can game.build(2, 1)):
        return false
    game.build(2, 1)
    game.spend_wood(1)
    if game.s.score[0] != 0 or game.s.stage != 14:
        return false
    game.spend_wood(1)
    return game.s.map[2].buildings[1] == 1 and game.s.score[0] == 2 and game.s.wood_supply == 8 and game.s.actions_left == 1 and game.s.supply[1] == 4

fun test_bird_extra_action() -> Bool:
    let game = initialized()
    game.finish_crafting()
    game.spend_bird(0)
    return game.s.actions_left == 4 and game.s.zone[0] == 1 and !(can game.spend_bird(1)) and !(can game.spend_bird(0))

fun test_wood_connectivity() -> Bool:
    let s : State
    let i = 0
    while i < 12:
        s.map[i].warriors[0] = 1
        i = i + 1
    s.map[0].wood = 2
    s.map[11].wood = 3
    if s.wood_available(0) != 5:
        return false
    s.map[1].warriors[1] = 2
    s.map[4].warriors[1] = 2
    return s.wood_available(0) == 2 and s.wood_available(11) == 3

fun test_crafting_activation_items_and_no_duplicates() -> Bool:
    let s : State
    s.current = 0
    s.zone[0] = 2
    s.map[6].buildings[0] = 1
    if !s.can_craft(0, 6, -1, -1):
        return false
    s.craft(0, 6, -1, -1)
    if s.score[0] != 1 or s.items[0] != 1 or s.crafted_items[0] != 1 or s.activated[6] != 1:
        return false
    s.zone[12] = 2
    if s.can_craft(12, 6, -1, -1):
        return false
    s.activated[6] = 0
    s.items[3] = 0
    if s.can_craft(12, 6, -1, -1):
        return false
    s.zone[1] = 4
    s.zone[13] = 2
    return !s.can_craft(13, 6, 6, -1)

fun test_eyrie_item_points_and_builder() -> Bool:
    let s : State
    s.current = 1
    s.leader = 1
    s.zone[8] = 3
    s.map[6].buildings[3] = 3
    s.craft(8, 6, 6, 6)
    if s.score[1] != 1:
        return false
    s.leader = 0
    s.zone[20] = 3
    s.activated[6] = 0
    s.craft(20, 6, 6, 6)
    return s.score[1] == 4

fun test_emergency_decree_and_turmoil() -> Bool:
    let game = initialized()
    game.finish_crafting()
    game.end_daylight()
    # Cat draws four cards: workshop1+sawmill1+recruiter1+base1.
    game.discard_excess(9)
    game.discard_excess(8)
    if game.s.stage != 30 or game.s.current != 1:
        return false
    game.add_decree(3, 0)
    game.finish_decree_additions()
    game.finish_crafting()
    if can game.enter_turmoil():
        return false
    game.decree_action(0, 11, 0, 1)
    if !(can game.enter_turmoil()):
        return false
    game.enter_turmoil()
    if game.s.score[1] != 0 or game.s.zone[3] != 1 or game.s.available_leader[0]:
        return false
    game.choose_new_leader(1)
    return game.s.score[1] == 1 and game.s.leader == 1 and game.s.vizier[0] == 0 and game.s.vizier[1] == 2

fun test_charismatic_full_recruit_and_keep() -> Bool:
    let s : State
    s.set_leader(1)
    s.column = 0
    s.map[11].buildings[3] = 1
    s.reserve[1] = 1
    if s.legal_decree(0, 11, 0, 1):
        return false
    s.reserve[1] = 2
    if !s.legal_decree(0, 11, 0, 1):
        return false
    s.map[11].keep = true
    return !s.legal_decree(0, 11, 0, 1)

fun test_battle_rolls_defenseless_commander_and_simultaneity() -> Bool:
    let s : State
    s.current = 1
    s.leader = 2
    s.map[5].warriors[1] = 4
    s.map[5].warriors[0] = 1
    s.start_battle(5, 34)
    s.roll_hits(0, 0)
    s.count_hits()
    if s.hits[1] != 3 or s.hits[0] != 1:
        return false
    s.map[5].warriors[0] = 0
    s.start_battle(5, 34)
    s.roll_hits(0, 0)
    s.count_hits()
    return s.hits[1] == 4 and s.hits[0] == 0

fun test_warriors_first_despot_and_return_tracks() -> Bool:
    let s : State
    s.leader = 3
    s.current = 0
    s.map[2].warriors[0] = 1
    s.map[2].buildings[1] = 2
    s.supply[1] = 4
    s.start_battle(2, 11)
    s.stage = 27
    if s.can_remove(0, 2, 2):
        return false
    s.remove_piece(0, 2, 0)
    s.remove_piece(0, 2, 2)
    s.remove_piece(0, 2, 2)
    return s.score[1] == 3 and s.supply[1] == 6 and s.hospital_count == 1

fun test_ambush_hospitals_and_matching() -> Bool:
    let s : State
    s.current = 0
    s.keep_location = 0
    s.map[0].keep = true
    s.map[6].warriors[0] = 3
    s.zone[45] = 3
    s.zone[48] = 2
    s.start_battle(6, 11)
    if !s.ambush_card(1, 45) or !s.ambush_card(0, 48):
        return false
    s.ambush()
    return s.hospital_count == 2 and s.stage == 27 and s.ambushing and s.map[6].warriors[0] == 1

fun test_victory_tie_and_zero_roost_scoring() -> Bool:
    let s : State
    s.current = 1
    s.score[0] = 30
    s.score[1] = 30
    s.check_win()
    if s.winner != 1:
        return false
    let t : State
    t.current = 1
    t.evening()
    return t.score[1] == 0 and t.stage == 5

fun test_placeholder_constraints_and_conservation() -> Bool:
    let game = initialized()
    let warriors0 = game.s.reserve[0]
    let warriors1 = game.s.reserve[1]
    let wood = game.s.wood_supply
    let c = 0
    while c < 12:
        warriors0 = warriors0 + game.s.map[c].warriors[0]
        warriors1 = warriors1 + game.s.map[c].warriors[1]
        wood = wood + game.s.map[c].wood
        if !game.s.connected(c, 0) and c != 11:
            return false
        c = c + 1
    let i = 1
    while i < 6:
        if building_points(i) <= building_points(i - 1):
            return false
        i = i + 1
    return warriors0 == 25 and warriors1 == 20 and wood == 8

fun test_all_initial_leaders_and_starting_players() -> Bool:
    let starter = 0
    while starter < 2:
        let leader = 0
        while leader < 4:
            let game = standard_setup(starter, leader)
            if game.s.current != starter or game.s.leader != leader:
                return false
            if starter == 0 and game.s.stage != 10:
                return false
            if starter == 1 and game.s.stage != 30:
                return false
            if leader == 0 and (game.s.vizier[0] != 0 or game.s.vizier[1] != 1):
                return false
            if leader == 1 and (game.s.vizier[0] != 0 or game.s.vizier[1] != 2):
                return false
            if leader == 2 and (game.s.vizier[0] != 1 or game.s.vizier[1] != 2):
                return false
            if leader == 3 and (game.s.vizier[0] != 1 or game.s.vizier[1] != 3):
                return false
            leader = leader + 1
        starter = starter + 1
    return true

fun test_unavailable_diagonal_corner() -> Bool:
    let game = play()
    game.choose_start(1)
    let i = 49
    while i > 0:
        game.shuffle_swap(i)
        i = i - 1
    game.place_keep(11)
    game.starting_building(11)
    game.starting_building(11)
    game.starting_building(11)
    if can game.place_eyrie(0):
        return false
    if !(can game.place_eyrie(8)) or (can game.place_eyrie(11)):
        return false
    game.place_eyrie(8)
    game.choose_initial_leader(3)
    return game.s.map[8].warriors[1] == 6 and game.s.map[8].buildings[3] == 1

fun test_complete_battle_action_windows_and_hospitals() -> Bool:
    let game = standard_setup(0, 0)
    game.finish_crafting()
    game.march()
    game.march_move(10, 11, 1)
    game.finish_march()
    if !(can game.battle(11)):
        return false
    game.battle(11)
    if can game.end_daylight():
        return false
    game.decline_ambush()
    game.effect_order(0)
    game.finish_battle_effects()
    game.finish_battle_effects()
    game.roll_dice(0, 0)
    game.effect_order(1)
    game.finish_battle_effects()
    game.finish_battle_effects()
    # Cat's single warrior limits high=2 to 1; Eyrie deals low=1.
    game.take_hit(0)
    game.take_hit(0)
    if game.s.stage != 28 or game.s.hospital_count != 1:
        return false
    if !(can game.field_hospital(1)) or (can game.field_hospital(2)):
        return false
    game.field_hospital(1)
    return game.s.stage == 11 and game.s.map[0].warriors[0] == 2 and game.s.map[11].warriors[0] == 0 and game.s.map[11].warriors[1] == 5 and game.s.reserve[0] == 14 and game.s.zone[1] == 1

fun test_ambush_remaining_hit_removes_building_and_ends_battle() -> Bool:
    let s : State
    s.current = 0
    s.map[6].warriors[0] = 1
    s.map[6].buildings[0] = 1
    s.map[6].warriors[1] = 1
    s.start_battle(6, 11)
    s.ambush()
    if s.hits[1] != 1 or s.map[6].warriors[0] != 0:
        return false
    if !s.can_remove(0, 6, 1):
        return false
    s.remove_piece(0, 6, 1)
    s.hits[1] = 0
    s.settle()
    return s.stage == 11 and s.score[1] == 1 and s.map[6].warriors[1] == 1

fun test_armor_and_ignored_hits_do_not_ignore_extra_hits() -> Bool:
    let s : State
    s.current = 0
    s.map[5].warriors[0] = 5
    s.map[5].warriors[1] = 5
    s.start_battle(5, 11)
    s.roll_hits(0, 0)
    s.armor[0] = true
    s.extra[1] = 3
    s.ignore[0] = 1
    s.count_hits()
    return s.hits[1] == 2 and s.hits[0] == 2

fun test_new_roost_minimum_and_keep_restrictions() -> Bool:
    let s : State
    s.map[0].keep = true
    s.map[4].warriors[0] = 1
    if s.new_roost_legal(0) or s.new_roost_legal(4):
        return false
    return s.new_roost_legal(2) and s.new_roost_legal(5)

fun test_immediate_reshuffle_and_empty_draw() -> Bool:
    let s : State
    let i = 0
    while i < 50:
        s.zone[i] = 2
        i = i + 1
    s.deck_size = 1
    s.deck[0] = 49
    s.zone[49] = 0
    s.zone[48] = 1
    s.start_draw(0, 1, 10)
    s.settle()
    if s.stage != 10 or s.deck_size != 1 or s.deck[0] != 48 or s.zone[48] != 0 or s.zone[49] != 2:
        return false
    s.deck_size = 0
    s.zone[48] = 2
    s.start_draw(1, 1, 30)
    s.settle()
    return s.stage == 32 and s.count_hand(1) == 0

fun test_all_leaders_refresh_after_deposition() -> Bool:
    let s : State
    s.current = 1
    s.leader = 3
    s.available_leader[0] = false
    s.available_leader[1] = false
    s.available_leader[2] = false
    s.turmoil()
    return s.available_leader[0] and s.available_leader[1] and s.available_leader[2] and s.available_leader[3] and s.stage == 35

fun test_crafting_wild_icons_and_multiple_pieces() -> Bool:
    let s : State
    s.zone[3] = 2
    s.map[1].buildings[0] = 1
    # Card3 is one any-suit icon (3%3+1), a persistent Armorers effect.
    if !s.can_craft(3, 1, -1, -1):
        return false
    s.craft(3, 1, -1, -1)
    if s.zone[3] != 4 or s.activated[1] != 1:
        return false
    s.zone[1] = 2
    s.map[1].buildings[0] = 2
    # Card1 requires two rabbit icons; only one remains unused.
    if s.can_craft(1, 1, 1, -1):
        return false
    s.map[7].buildings[0] = 1
    return s.can_craft(1, 1, 7, -1)

fun test_favor_and_crafting_bonus_assumptions() -> Bool:
    let s : State
    s.current = 0
    s.stage = 10
    s.zone[2] = 2
    s.map[2].buildings[0] = 3
    # Favor card2 uses three fox crafting pieces, then chooses a mouse target.
    if !s.can_craft(2, 2, 2, 2):
        return false
    s.craft(2, 2, 2, 2)
    if s.stage != 40 or s.favor_suit != 3 or s.favor_return != 10:
        return false
    let t : State
    t.current = 1
    t.leader = 1
    t.zone[9] = 5
    t.zone[8] = 3
    t.craft(8, 6, 6, 6)
    return t.score[1] == 3


fun test_both_placeholder_die_outcomes() -> Bool:
    let s : State
    s.current = 0
    s.map[5].warriors[0] = 4
    s.map[5].warriors[1] = 4
    s.start_battle(5, 11)
    s.roll_hits(0, 1)
    if s.hits[0] != 3 or s.hits[1] != 1:
        return false
    return die_faces(0) == 1 and die_faces(1) == 2 and die_value(0, 0) == 1 and die_value(1, 0) == 2 and die_value(1, 1) == 3
