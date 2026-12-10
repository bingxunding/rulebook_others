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
    let data : Catalog
    s.clear_turn(data)
    return s.card_state[0] == 2 and !s.used[0] and s.pieces[0].damage == 0 and s.lands[0].defense == 0 and s.spirits[0].elements[0] == 0 and s.spirits[0].energy == 7 and s.round == 2

fun test_play_pay_elements_and_fast_slow_legality() -> Bool:
    # The reference spirit owns the illustrated Sap (slot 16, cost 0,
    # Water+Animal, Fast) and Call to Migrate (slot 17, cost 1, Slow).
    let g = play()
    setup_game(g)
    g.grow(0, 3)
    g.grow(1, 3)
    if g.s.spirits[0].energy != 3:
        return false
    g.play_card(0, 16)
    if g.s.spirits[0].elements[4] != 1 or g.s.spirits[0].elements[7] != 1:
        return false
    if can g.play_card(0, 17):
        return false
    g.ready(0)
    g.ready(1)
    if !(can g.use_power(0, 16, 1)) or (can g.use_power(1, 16, 1)):
        return false
    g.use_power(0, 16, 1)
    return g.s.lands[1].defense == 5 and !(can g.use_power(0, 16, 1)) and g.s.spirits[0].energy == 3

fun test_slow_power_cannot_be_used_fast_or_converted_without_ability() -> Bool:
    let g = play()
    setup_game(g)
    g.grow(0, 3)
    g.grow(1, 3)
    g.play_card(0, 17)
    g.ready(0)
    g.ready(1)
    # Air on a card grants conversion only to Lightning, not every spirit.
    return g.s.spirits[0].energy == 2 and !(can g.use_power(0, 17, 1)) and !(can g.make_fast(0, 17))

fun test_gain_major_can_forget_itself() -> Bool:
    # p.18: draw four, keep one, discard three, then forget ANY owned
    # card, including the just-gained Major. The four Unique cards survive.
    let g = play()
    setup_game(g)
    g.grow(0, 2)
    g.growth_gain()
    g.gain_deck(1)
    g.draw_power(68)
    g.draw_power(69)
    g.draw_power(70)
    g.draw_power(71)
    if can g.draw_power(72):
        return false
    g.keep_power(0)
    if can g.keep_power(1):
        return false
    g.forget(68)
    if g.s.owner[68] != -1 or g.s.card_state[68] != 2 or g.s.spirits[0].stage != 1:
        return false
    let card = 16
    while card < 20:
        if g.s.owner[card] != 0 or g.s.card_state[card] != 0:
            return false
        card = card + 1
    return g.s.spirits[0].energy == 1 and !g.s.must_forget

fun test_all_terror_victory_conditions_and_presence_loss() -> Bool:
    let terror = 1
    while terror <= 3:
        let s : State
        s.add(0, 4, 0)
        s.add(8, 4, 1)
        # A piece just below the threat threshold may remain.
        if terror >= 2:
            s.add(0, 0, -1)
        if terror >= 3:
            s.add(0, 1, -1)
        s.terror = terror
        s.check_end()
        if s.result != 1:
            return false
        terror = terror + 1
    let lost : State
    lost.add(0, 2, -1)
    lost.add(8, 4, 1)
    lost.check_end()
    return lost.result == -1

fun test_invader_deck_exhaustion_is_loss() -> Bool:
    let g = play()
    setup_game(g)
    # Fixture: at the Build/Explore transition with all 12 cards drawn.
    g.s.phase = 6
    g.s.deck_index = 12
    g.build_and_explore()
    return g.is_done() and g.s.result == -1

fun test_innate_thresholds_are_not_spent() -> Bool:
    let spirit : Spirit
    let data : Catalog
    spirit.panel = 0
    spirit.elements[2] = 5
    spirit.elements[3] = 5
    spirit.elements[4] = 2
    if innate_level(spirit, data) != 4:
        return false
    let town_power = innate_power(spirit, 4, false, data)
    let city_power = innate_power(spirit, 4, true, data)
    return town_power.effects[0].pieces == 2 and city_power.effects[0].pieces == 4 and city_power.effects[1].amount == 2 and innate_level(spirit, data) == 4 and spirit.elements[2] == 5

fun test_fear_of_the_unseen_uses_current_terror_and_real_sites() -> Bool:
    let s : State
    let data : Catalog
    s.fears[0] = 0
    s.earned = 1
    s.add(0, 1, -1)
    s.add(0, 2, -1)
    s.add(0, 4, 0)
    s.add(0, 4, 1)
    # Two different Spirits' Presence do not form a Sacred Site.
    if s.fear_legal(0, 0, data):
        return false
    s.add(0, 4, 0)
    if !s.fear_legal(0, 0, data) or s.fear_legal(0, 1, data):
        return false
    s.terror = 3
    return s.fear_legal(0, 1, data)

fun test_river_wetland_site_and_mountain_origin() -> Bool:
    let s : State
    s.spirits[0].panel = 2
    s.lands[0].terrain = 3
    s.lands[1].terrain = 1
    s.adjacent[1] = true
    s.adjacent[16] = true
    s.add(0, 4, 0)
    return s.in_range(0, 1, 1, 1) and !s.in_range(0, 1, 1, 2)

fun test_card_catalog_quantities_and_presence_conservation() -> Bool:
    let data : Catalog
    let panel = 0
    while panel < 8:
        let p = data.panels[panel]
        if p.starting + p.energy_size - 1 + p.plays_size - 1 != 13:
            return false
        panel = panel + 1
    let board = 0
    while board < 4:
        let dahan = 0
        let terrain = 0
        while terrain < 4:
            let n = 0
            let land = 0
            while land < 8:
                if data.boards[board].terrain[land] == terrain:
                    n = n + 1
                if terrain == 0:
                    dahan = dahan + data.boards[board].dahan[land]
                land = land + 1
            if n != 2:
                return false
            terrain = terrain + 1
        if dahan != 6:
            return false
        board = board + 1
    return true

fun test_shadow_range_requires_energy_and_dahan() -> Bool:
    let s : State
    let data : Catalog
    s.spirits[0].panel = 3
    s.spirits[0].energy = 1
    s.add(0, 4, 0)
    s.add(15, 3, -1)
    let i = 0
    while i < 15:
        s.adjacent[i * 16 + i + 1] = true
        s.adjacent[(i + 1) * 16 + i] = true
        i = i + 1
    if s.normal_card_target_ok(16, 0, 15, data) or !s.card_target_ok(16, 0, 15, data):
        return false
    s.spirits[0].energy = 0
    return !s.card_target_ok(16, 0, 15, data)

fun test_permanent_element_survives_time_passes() -> Bool:
    let g = play()
    setup_game(g)
    if g.s.spirits[1].elements[1] != 1:
        return false
    g.s.clear_turn(g.data)
    return g.s.spirits[1].elements[1] == 1 and g.s.spirits[1].elements[0] == 0

fun test_printed_tracks_enable_printed_innates() -> Bool:
    # Earth needs four Earth-bearing cards. River can use three Sun/Water
    # Unique cards plus Steam Vents for 3 Sun, 4 Water, 1 Earth. Shadows
    # needs its four Moon-bearing Unique cards plus Steam Vents for a
    # third Fire. These require at least 4,4,5 simultaneous card plays.
    let d : Catalog
    return d.panels[1].plays[5] == 4 and d.panels[2].plays[6] == 5 and d.panels[3].plays[5] == 5

fun test_concealing_shadows_protects_dahan_but_not_land() -> Bool:
    let s : State
    let d : Catalog
    s.blight_card = 0
    s.blight_pool = 2
    s.add(0, 0, -1)
    s.add(0, 1, -1)
    s.add(0, 3, -1)
    s.add(0, 3, -1)
    s.lands[0].dahan_safe = true
    s.ravage_start(0, d)
    return s.count(0, 3, -1) == 2 and s.pieces[2].damage == 0 and s.lands[0].blight == 1 and s.damage_left == 4

fun test_mantle_chooses_one_of_target_spirits_lands() -> Bool:
    let g = play()
    setup_game(g)
    # Effect fixture: Mantle targets spirit 1, whose Presence is in land 12.
    g.s.phase = 7
    g.s.add(12, 0, -1)
    g.s.add(12, 1, -1)
    g.s.begin_effects(0, 1, g.data.powers[14], 14)
    g.s.settle(g.data)
    if g.s.fear != 2 or (can g.choose_spirit_land(1)) or !(can g.choose_spirit_land(12)):
        return false
    g.choose_spirit_land(12)
    g.choose_piece(22, 11)
    g.choose_piece(23, 13)
    return g.s.power_player == -1 and g.s.pieces[22].land == 11 and g.s.pieces[23].land == 13 and g.s.fear == 2

fun test_raging_storm_hits_each_invader() -> Bool:
    let s : State
    let d : Catalog
    s.add(0, 0, -1)
    s.add(0, 1, -1)
    s.add(0, 2, -1)
    s.add(0, 4, 0)
    s.add(8, 4, 1)
    s.begin_effects(0, 0, d.powers[1], 1)
    s.settle(d)
    return s.pieces[0].land == -1 and s.pieces[1].damage == 1 and s.pieces[2].damage == 1 and s.fear == 0

fun test_flash_floods_coastal_bonus_combines_damage() -> Bool:
    let coastal = 0
    while coastal < 2:
        let s : State
        let d : Catalog
        s.add(0, 1, -1)
        s.add(0, 4, 0)
        s.add(8, 4, 1)
        s.lands[0].coastal = coastal == 1
        s.begin_effects(0, 0, d.powers[8], 8)
        s.settle(d)
        if s.damage_left != 1:
            return false
        s.hit(0, 1)
        s.damage_left = 0
        s.settle(d)
        if coastal == 0:
            if s.pieces[0].damage != 1 or s.pieces[0].land != 0:
                return false
        else:
            if s.damage_left != 1:
                return false
            s.hit(0, 1)
            s.damage_left = 0
            s.settle(d)
            if s.pieces[0].land != -1 or s.fear != 1:
                return false
        coastal = coastal + 1
    return true

fun test_rituals_three_dahan_bonus() -> Bool:
    # p.7: 2 + 3 damage kill a Town and City. Destruction gives 1+2 Fear,
    # p.12 ends the game immediately when the City falls: Fear is 1+2 = 3,
    # before the printed extra 2 Fear can resolve.
    let s : State
    let d : Catalog
    s.add(0, 1, -1)
    s.add(0, 2, -1)
    s.add(0, 3, -1)
    s.add(0, 3, -1)
    s.add(0, 3, -1)
    s.add(0, 4, 0)
    s.add(0, 4, 0)
    s.add(8, 4, 1)
    s.begin_effects(0, 0, d.powers[6], 6)
    s.settle(d)
    if s.damage_left != 2:
        return false
    s.hit(0, 2)
    s.damage_left = 0
    s.settle(d)
    if s.damage_left != 3:
        return false
    s.hit(1, 3)
    s.damage_left = 0
    s.settle(d)
    return s.result == 1 and s.fear == 3 and s.count(0, 3, -1) == 3

fun test_boon_of_vigor_uses_played_cards_not_repeats() -> Bool:
    let s : State
    let d : Catalog
    s.add(0, 1, -1)
    s.add(0, 4, 0)
    s.add(8, 4, 1)
    s.spirits[1].played = 3
    s.begin_effects(0, 1, d.powers[10], 10)
    s.settle(d)
    if s.spirits[1].energy != 3:
        return false
    s.repeating = true
    s.begin_effects(0, 0, d.powers[10], 10)
    s.settle(d)
    return s.spirits[0].energy == 1 and s.spirits[1].played == 3

fun test_repeat_permissions_stack_and_do_not_grant_elements() -> Bool:
    let g = play()
    setup_game(g)
    # Fixture: an in-play Sap and two independently granted repeat uses.
    g.s.phase = 2
    g.s.card_state[16] = 1
    g.s.spirits[0].played = 1
    g.s.refresh_elements(0, g.data)
    g.s.grant_repeat(0, 1, 0)
    g.s.grant_repeat(0, 1, 6)
    g.repeat_power(0, 16, 1)
    if g.s.permissions[0].remaining != 0 or g.s.permissions[1].remaining != 1:
        return false
    g.repeat_power(1, 16, 1)
    return g.s.lands[1].defense == 10 and g.s.spirits[0].elements[4] == 1 and g.s.spirits[0].elements[7] == 1 and g.s.spirits[0].played == 1 and !(can g.repeat_power(0, 16, 1))
