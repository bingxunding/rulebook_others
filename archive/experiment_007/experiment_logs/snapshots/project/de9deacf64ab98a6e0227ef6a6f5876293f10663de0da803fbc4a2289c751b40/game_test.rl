import game

fun test_initial_state() -> Bool:
    let g = play()
    return !g.is_done() and g.s.phase == 0 and g.s.round == 1 and g.s.terror == 1 and g.s.earned == 0 and !(can g.start())

fun test_setup_guards() -> Bool:
    let g = play()
    if can g.choose_board(-1, 0):
        return false
    g.choose_board(0, 0)
    if can g.choose_board(1, 0):
        return false
    if can g.choose_invader(4):
        return false
    g.choose_invader(0)
    return !(can g.choose_invader(0)) and !(can g.play_card(0, 0))

fun test_fear_thresholds() -> Bool:
    let s : State
    s.generate_fear(7)
    if s.fear != 7 or s.earned != 0:
        return false
    s.generate_fear(18)
    return s.fear == 1 and s.earned == 3 and s.terror == 2

fun test_build_city_and_town() -> Bool:
    let s : State
    s.add(0, 0, -1)
    s.build_land(0)
    if s.count(0, 1, -1) != 1:
        return false
    s.build_land(0)
    if s.count(0, 2, -1) != 1 or s.count(0, 1, -1) != 1:
        return false
    s.build_land(1)
    return s.invader_count(1) == 0

fun test_damage_combines_and_movement_preserves_it() -> Bool:
    let s : State
    s.add(0, 2, -1)
    s.hit(0, 1)
    s.pieces[0].land = 1
    if s.pieces[0].damage != 1:
        return false
    s.hit(0, 2)
    return s.pieces[0].land == -1 and s.fear == 2

fun test_remove_has_no_fear() -> Bool:
    let s : State
    s.add(0, 1, -1)
    s.remove_piece(0, false)
    return s.fear == 0 and s.count(0, 1, -1) == 0

fun test_ravage_rulebook_example() -> Bool:
    # p.11A: 1 Explorer + 1 Town, 2 Dahan. Three damage kills one
    # Dahan, wounds the other; its two retaliation damage can kill Town.
    let s : State
    let data : Catalog
    s.blight_card = 0
    s.blight_pool = 5
    s.add(0, 0, -1)
    s.add(0, 1, -1)
    s.add(0, 3, -1)
    s.add(0, 3, -1)
    s.ravage_start(0, data)
    if s.count(0, 3, -1) != 1 or s.pieces[3].damage != 1:
        return false
    if s.lands[0].blight != 1 or s.blight_pool != 4 or s.damage_left != 2:
        return false
    s.hit(1, 2)
    return s.fear == 1 and s.count(0, 1, -1) == 0

fun test_defend_and_skipped_ravage() -> Bool:
    let s : State
    let data : Catalog
    s.add(0, 2, -1)
    s.add(0, 3, -1)
    s.lands[0].defense = 3
    s.ravage_start(0, data)
    if s.damage_left != 2 or s.lands[0].blight != 0:
        return false
    s.damage_left = 0
    s.lands[0].skip = 1
    s.ravage_start(0, data)
    return s.damage_left == 0

fun test_blight_presence_and_cascade() -> Bool:
    let s : State
    let data : Catalog
    s.blight_card = 0
    s.blight_pool = 3
    s.add(0, 4, 0)
    s.add(0, 4, 0)
    s.add(0, 4, 1)
    s.lands[0].blight = 1
    s.blight(0, data)
    return s.blight_pool == 2 and s.cascade == 0 and s.lands[0].blight == 2 and s.presence(0) == 1 and s.presence(1) == 0

fun test_sacrifice_victory() -> Bool:
    let s : State
    s.lose_pending = true
    s.terror = 4
    s.check_end()
    return s.result == 1

fun test_time_passes() -> Bool:
    let s : State
    s.card_state[0] = 1
    s.used[0] = true
    s.add(0, 1, -1)
    s.hit(0, 1)
    s.lands[0].defense = 2
    s.spirits[0].energy = 7
    s.spirits[0].elements[0] = 2
    s.clear_turn()
    return s.card_state[0] == 2 and !s.used[0] and s.pieces[0].damage == 0 and s.lands[0].defense == 0 and s.spirits[0].elements[0] == 0 and s.spirits[0].energy == 7 and s.round == 2
