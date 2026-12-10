import game
import game_main

# Expected values are arithmetic from the cited rules and README tables.
# Local snapshots give resources/structures explicitly; no output is an oracle.
fun ready_game() -> Game:
    let s = play()
    s.choose_factions(0,2)
    s.place_initial(5)
    s.place_initial(12)
    s.place_initial(25)
    s.place_initial(55)
    s.place_initial(56)
    s.initial_booster(0)
    s.initial_booster(1)
    let p = 0
    while p < 2:
        let i = 0
        while i < 74:
            if can s.income(i):
                s.income(i)
            i = i+1
        s.finish_income()
        p = p+1
    s.finish_gaia()
    s.finish_gaia()
    return s

fun funded(World w, Int p):
    w.player[p].resource[0] = 15
    w.player[p].resource[1] = 30
    w.player[p].resource[2] = 15
    w.player[p].resource[3] = 10

fun no_advance(Int tile) -> TechChoice:
    let t : TechChoice
    t.tile = tile
    t.track = -1
    return t

fun test_initial_state() -> Bool:
    let s = play()
    return s.w.player[0].vp == 10 and s.w.phase == 0 and s.w.cell[132].former == -1 and !s.is_done()

fun test_map_geometry() -> Bool:
    let w : World
    let count = 0
    let i = 0
    while i < 133:
        if w.cell[i].kind >= 0:
            count = count+1
        let j = i+1
        while j < 133:
            if distance(w.cell[i],w.cell[j]) == 0:
                return false
            if w.cell[i].kind >= 0 and w.cell[i].kind == w.cell[j].kind and distance(w.cell[i],w.cell[j]) == 1:
                return false
            j = j+1
        i = i+1
    return count == 40 and distance(w.cell[55],w.cell[56]) == 1 and distance(w.cell[5],w.cell[15]) == 2

fun test_setup_legality_and_order() -> Bool:
    let s = play()
    if can s.choose_factions(0,1):
        return false
    if can s.choose_factions(-1,2):
        return false
    if can s.mine(5,0):
        return false
    s.choose_factions(0,2)
    if s.w.turn != 0 or (can s.place_initial(12)):
        return false
    s.place_initial(5)
    if s.w.turn != 1:
        return false
    s.place_initial(12)
    s.place_initial(25)
    if s.w.turn != 0:
        return false
    s.place_initial(55)
    s.place_initial(56)
    return s.w.phase == 2 and count_buildings(s.w,1,1) == 3 and s.w.turn == 1

fun test_ivits_initial_institute() -> Bool:
    let s = play()
    s.choose_factions(7,0)
    s.place_initial(5)
    s.place_initial(55)
    if s.w.turn != 0 or s.w.placement != 2:
        return false
    s.place_initial(18)
    return s.w.cell[18].building[0] == 4 and count_buildings(s.w,0,1) == 0 and s.w.phase == 2

fun test_setup_component_selections() -> Bool:
    let s = play()
    s.arrange(0,0,9)
    s.arrange(1,0,14)
    s.arrange(2,0,5)
    s.arrange(3,0,9)
    s.arrange(4,0,0)
    s.arrange(5,0,8)
    return s.w.rounds[0] == 9 and s.w.advanced_slot[0] == 14 and s.w.finals[0] == 5 and s.w.booster_owner[9] == -1 and s.w.token_stock[0] == 2 and s.w.token_stock[4] == 3 and s.w.standard_layout[8] == 0

fun test_income_and_gaia_phase_order() -> Bool:
    let s = ready_game()
    # Terrans: 4+5 ore; 15+1+2 booster+2 economy credits;
    # 3+2 knowledge; initial 1+navigation1+booster1 QIC.
    if s.w.phase != 5 or s.w.round != 1 or s.w.turn != 0:
        return false
    if s.w.player[0].resource[0] != 9 or s.w.player[0].resource[1] != 20 or s.w.player[0].resource[2] != 5 or s.w.player[0].resource[3] != 3:
        return false
    if s.w.player[1].resource[0] != 10 or s.w.player[1].resource[1] != 8 or s.w.player[1].resource[2] != 4 or s.w.player[1].vp != 12:
        return false
    return !(can s.income(0)) and !(can s.finish_gaia()) and (can s.pass_round(2))

fun test_complete_six_round_playthrough() -> Bool:
    return main() == 0

fun test_resource_caps_and_finite_tokens() -> Bool:
    let w : World
    w.player[0].resource[0] = 14
    w.player[0].resource[1] = 29
    w.player[0].resource[2] = 14
    w.player[0].resource[3] = 29
    w.player[1].resource[3] = 1
    gain(w,0,0,3)
    gain(w,0,1,3)
    gain(w,0,2,3)
    gain(w,0,3,3)
    w.player[0].power[0] = 49
    gain(w,0,6,3)
    return w.player[0].resource[0] == 15 and w.player[0].resource[1] == 30 and w.player[0].resource[2] == 15 and w.player[0].resource[3] == 29 and w.player[0].power[0] == 50

fun test_power_cycle_and_spending() -> Bool:
    let w : World
    w.player[0].power[0] = 1
    w.player[0].power[1] = 2
    gain(w,0,4,4)
    if w.player[0].power[0] != 0 or w.player[0].power[1] != 0 or w.player[0].power[2] != 3:
        return false
    spend(w,0,2,false)
    return w.player[0].power[0] == 2 and w.player[0].power[2] == 1 and !spendable(w,0,2,false)

fun test_terraform_cost_range_and_mine_scoring() -> Bool:
    let s = ready_game()
    funded(s.w,0)
    if can s.mine(15,0):
        return false
    if can s.mine(6,1):
        return false
    if !(can s.mine(15,1)):
        return false
    s.mine(15,1)
    # Volcanic is two steps from Terra, at 3 ore per step: 1+6 ore.
    if s.w.player[0].resource[0] != 8 or s.w.player[0].resource[1] != 28 or s.w.player[0].resource[3] != 9 or s.w.player[0].vp != 12:
        return false
    return s.w.acted and !(can s.mine(18,1)) and (can s.end_turn()) and !(can s.pass_round(2))

fun test_upgrade_discount_and_passive_window() -> Bool:
    let s = ready_game()
    funded(s.w,0)
    let t = no_advance(3)
    if upgrade_credit(s.w,0,5,2) != 6 or upgrade_credit(s.w,0,55,2) != 3:
        return false
    s.upgrade(55,2,t)
    if s.w.phase != 6 or s.w.player[0].resource[0] != 13 or s.w.player[0].resource[1] != 27:
        return false
    if can s.convert(6,false,false):
        return false
    s.passive_charge(true,false)
    if s.w.player[1].vp != 12 or s.w.player[1].power[2] != 4 or s.w.phase != 5:
        return false
    s.end_turn()
    return s.w.turn == 1 and !s.w.acted

fun test_lab_and_academy_tech_acquisition() -> Bool:
    let s = ready_game()
    funded(s.w,0)
    s.w.cell[55].building[0] = 2
    s.upgrade(55,3,no_advance(3))
    s.passive_charge(false,false)
    if s.w.player[0].resource[0] != 12 or s.w.player[0].resource[1] != 25 or s.w.player[0].vp != 17 or s.w.player[0].standard[3] != 1:
        return false
    s.w.acted = false
    funded(s.w,0)
    s.upgrade(55,5,no_advance(0))
    s.passive_charge(false,false)
    return s.w.cell[55].building[0] == 5 and s.w.player[0].resource[0] == 10 and s.w.player[0].resource[1] == 24 and s.w.player[0].resource[3] == 11 and count_buildings(s.w,0,3) == 0

fun test_standard_and_advanced_restrictions() -> Bool:
    let s = ready_game()
    let t = no_advance(0)
    t.track = 1
    if tech_legal(s.w,0,t):
        return false
    t.track = 0
    if !tech_legal(s.w,0,t):
        return false
    gain_tech(s.w,0,t)
    if tech_legal(s.w,0,t):
        return false
    t = no_advance(9)
    t.cover = 0
    t.flip = 1
    s.w.player[0].research[0] = 4
    s.w.player[0].green[1] = 1
    s.w.player[0].token[1] = 1
    if !tech_legal(s.w,0,t):
        return false
    gain_tech(s.w,0,t)
    return s.w.player[0].standard[0] == 2 and s.w.player[0].green[1] == 0 and s.w.advanced_slot[0] == -1 and s.w.player[0].advanced[0]

fun test_advanced_and_top_level_need_two_green_tokens() -> Bool:
    let s = ready_game()
    s.w.player[0].standard[3] = 1
    s.w.player[0].research[0] = 4
    s.w.player[0].research[5] = 4
    s.w.player[0].green[1] = 1
    let t = no_advance(9)
    t.cover = 3
    t.flip = 1
    t.track = 5
    if tech_legal(s.w,0,t):
        return false
    s.w.player[0].green[1] = 2
    return tech_legal(s.w,0,t)

fun test_research_bonuses_exclusivity_and_scoring() -> Bool:
    let s = ready_game()
    s.w.player[0].research[0] = 2
    s.w.player[0].power[0] = 1
    s.w.player[0].power[1] = 2
    s.w.player[0].power[2] = 0
    s.research(0,0,0,0)
    if s.w.player[0].resource[2] != 1 or s.w.player[0].research[0] != 3 or s.w.player[0].power[2] != 2:
        return false
    s.w.player[0].research[0] = 4
    if can_advance(s.w,0,0,1,0,0):
        return false
    s.w.player[0].green[1] = 1
    s.w.player[1].research[0] = 5
    if can_advance(s.w,0,0,1,0,0):
        return false
    s.w.player[1].research[0] = 0
    advance(s.w,0,0,1,0,0)
    return s.w.player[0].research[0] == 5 and s.w.top_token == -1 and s.w.player[0].token[4] == 1 and s.w.player[0].resource[2] == 3

fun test_lost_planet() -> Bool:
    let s = ready_game()
    s.w.player[0].research[1] = 4
    s.w.player[0].token[1] = 1
    s.w.player[0].green[1] = 1
    if !can_advance(s.w,0,1,1,0,0):
        return false
    s.research(1,1,0,0)
    if s.w.phase == 6:
        s.passive_charge(false,false)
    return s.w.cell[0].kind == 9 and s.w.cell[0].lost == 0 and s.w.player[0].satellites == 1 and types(s.w,0) == 2 and s.w.player[0].vp == 12 and !(can s.upgrade(0,2,no_advance(3)))

fun test_gaia_project_completion_and_reserved_mine() -> Bool:
    let s = ready_game()
    let pay : Payment
    pay.bowl[0] = 3
    pay.bowl[1] = 3
    if !(can s.gaia_project(6,0,pay)):
        return false
    s.gaia_project(6,0,pay)
    if s.w.cell[6].kind != 8 or s.w.cell[6].former != 0 or s.w.player[0].formers != 0 or s.w.player[0].power[3] != 6:
        return false
    start_gaia(s.w,0)
    if s.w.cell[6].kind != 7 or mine_legal(s.w,1,6,0,0,0):
        return false
    funded(s.w,0)
    s.w.player[0].resource[3] = 0
    build_mine(s.w,0,6,0,0)
    return s.w.cell[6].former == -1 and s.w.player[0].formers == 1 and s.w.player[0].resource[0] == 14 and s.w.player[0].resource[3] == 0

fun test_shared_power_actions_and_free_steps() -> Bool:
    let s = ready_game()
    funded(s.w,0)
    s.w.player[0].power[2] = 8
    s.power_action(1,false,15,1)
    if s.w.player[0].resource[0] != 14 or s.w.player[0].power[2] != 3 or !s.w.shared_used[1]:
        return false
    s.w.acted = false
    return !(can s.power_action(1,false,18,1)) and (can s.power_action(6,false,0,0))

fun test_qic_actions_rescore_and_types() -> Bool:
    let s = ready_game()
    s.w.player[0].resource[3] = 5
    s.w.player[0].token[4] = 1
    s.qic_rescore(4)
    if s.w.player[0].vp != 16 or s.w.player[0].resource[2] != 7 or s.w.player[0].green[4] != 0:
        return false
    s.w.acted = false
    s.qic_types()
    return s.w.player[0].vp == 20 and s.w.player[0].resource[3] == 0

fun test_booster_special_actions() -> Bool:
    let s = ready_game()
    funded(s.w,0)
    s.w.player[0].booster = 3
    s.booster_mine(15,1)
    if s.w.player[0].resource[0] != 11 or !s.w.player[0].used[24]:
        return false
    s.w.acted = false
    if can s.booster_mine(18,1):
        return false
    s.w.player[0].used[24] = false
    s.w.player[0].booster = 4
    return can s.booster_mine(18,0)

fun test_free_actions_before_and_after_main() -> Bool:
    let s = ready_game()
    s.w.player[0].power[2] = 8
    s.convert(3,false,false)
    if s.w.player[0].resource[3] != 4 or s.w.acted:
        return false
    s.qic_types()
    s.convert(2,false,false)
    if s.w.player[0].resource[2] != 6 or !(can s.end_turn()):
        return false
    s.end_turn()
    return s.w.turn == 1

fun test_burning_itars_and_nevlas() -> Bool:
    let w : World
    w.player[0].faction = 13
    w.player[0].power[1] = 2
    burn(w,0,false,false)
    if w.player[0].power[1] != 0 or w.player[0].power[2] != 1 or w.player[0].power[3] != 1:
        return false
    w.player[0].faction = 12
    w.cell[18].building[0] = 4
    w.player[0].power[2] = 2
    if !spendable(w,0,3,false):
        return false
    spend(w,0,3,false)
    return w.player[0].power[2] == 0 and w.player[0].power[0] == 2

fun test_taklons_brainstone_and_passive() -> Bool:
    let w : World
    w.player[0].faction = 4
    w.player[0].brain = 2
    if !spendable(w,0,3,true):
        return false
    spend(w,0,3,true)
    if w.player[0].brain != 0 or w.player[0].power[0] != 0:
        return false
    w.turn = 1
    w.phase = 6
    w.return_phase = 5
    w.passive = 3
    w.player[0].vp = 1
    w.cell[18].building[0] = 4
    resolve_passive(w,true,true)
    # New token receives first charge, brainstone receives second; cost 1 VP.
    return w.player[0].vp == 0 and w.player[0].brain == 1 and w.player[0].power[1] == 1 and w.phase == 5

fun test_lantids_shared_mines() -> Bool:
    let s = ready_game()
    s.w.player[0].faction = 1
    funded(s.w,0)
    if !mine_legal(s.w,0,56,0,0,0):
        return false
    s.mine(56,0)
    if s.w.phase == 6:
        s.passive_charge(false,false)
    if s.w.player[0].resource[0] != 14 or types(s.w,0) != 1:
        return false
    s.w.acted = false
    return !(can s.upgrade(56,2,no_advance(3)))

fun test_gleens_qic_and_institute_token() -> Bool:
    let w : World
    w.player[0].faction = 3
    gain(w,0,3,2)
    if w.player[0].resource[0] != 2 or w.player[0].resource[3] != 0:
        return false
    w.cell[12].building[0] = 6
    gain(w,0,3,1)
    return w.player[0].resource[3] == 1 and w.player[0].resource[0] == 2

fun test_hadsch_hallas_and_bal_taks_free_actions() -> Bool:
    let s = ready_game()
    s.w.player[0].faction = 6
    s.w.cell[5].building[0] = 4
    s.convert(0,false,true)
    if s.w.player[0].resource[0] != 10 or s.w.player[0].resource[1] != 17:
        return false
    s.w.player[0].faction = 9
    s.w.cell[5].building[0] = 1
    s.convert(8,false,false)
    if s.w.player[0].formers != 0 or s.w.player[0].resting_formers != 1 or can_advance(s.w,0,1,0,0,0):
        return false
    start_gaia(s.w,0)
    return s.w.player[0].formers == 1 and s.w.player[0].resting_formers == 0

fun test_geodens_type_history_and_ambas_swap() -> Bool:
    let s = ready_game()
    funded(s.w,0)
    s.w.player[0].faction = 8
    s.w.cell[55].building[0] = 4
    s.w.player[0].resource[2] = 0
    build_mine(s.w,0,15,2,0)
    if s.w.player[0].resource[2] != 3:
        return false
    s.w.phase = 5
    s.w.passive = -1
    s.w.acted = false
    s.w.player[0].faction = 5
    s.ambas_swap(5,55)
    return s.w.cell[5].building[0] == 4 and s.w.cell[55].building[0] == 1 and s.w.player[0].used[25]

fun test_firaks_and_bescods_actions() -> Bool:
    let s = ready_game()
    s.w.player[0].faction = 10
    s.w.cell[5].building[0] = 4
    s.w.cell[55].building[0] = 3
    s.firaks_downgrade(55,5,0,0,0)
    s.passive_charge(false,false)
    if s.w.cell[55].building[0] != 2 or s.w.player[0].research[5] != 1:
        return false
    s.w.acted = false
    s.w.player[0].faction = 11
    if can s.bescods_research(1,0,0,0):
        return false
    s.bescods_research(0,0,0,0)
    return s.w.player[0].research[0] == 1 and s.w.player[0].used[25]

fun test_federation_connection_and_minimality() -> Bool:
    let w : World
    w.phase = 5
    w.round = 1
    w.cell[55].building[0] = 4
    w.cell[56].building[0] = 5
    w.cell[48].building[0] = 1
    w.player[0].power[0] = 2
    let selected : Bool[133]
    selected[55] = true
    selected[56] = true
    selected[48] = true
    selected[52] = true
    let pay : Payment
    pay.bowl[0] = 1
    if !federation_legal(w,0,selected,4,pay):
        return false
    form_federation(w,0,selected,4,pay)
    if w.player[0].vp != 16 or w.player[0].resource[2] != 2 or w.player[0].green[4] != 1 or w.player[0].power[0] != 1 or w.player[0].satellites != 1:
        return false
    return w.cell[52].satellite[0] and w.cell[55].federation[0] == 1 and !federation_legal(w,0,selected,4,pay)

fun test_xenos_six_power_federation() -> Bool:
    let w : World
    w.player[0].faction = 2
    w.cell[55].building[0] = 4
    w.cell[56].building[0] = 5
    let selected : Bool[133]
    selected[55] = true
    selected[56] = true
    let pay : Payment
    if !federation_legal(w,0,selected,0,pay):
        return false
    w.player[0].faction = 0
    return !federation_legal(w,0,selected,0,pay)

fun test_ivits_station_and_extension() -> Bool:
    let s = ready_game()
    s.w.player[0].faction = 7
    s.w.cell[5].building[0] = 4
    s.ivits_station(0,1)
    if s.w.cell[0].station != 0 or s.w.player[0].stations != 1 or s.w.phase != 5:
        return false
    return reachable(s.w,0,1,0) and !(can s.ivits_station(1,0))

fun test_pass_scoring_all_boosters_and_tiles() -> Bool:
    let w : World
    w.cell[55].building[0] = 1
    w.cell[56].building[0] = 2
    w.cell[48].building[0] = 3
    w.cell[5].building[0] = 4
    w.cell[12].building[0] = 5
    w.cell[24].building[0] = 6
    let b = 5
    while b <= 9:
        w.player[0].booster = b
        pass_score(w,0)
        b = b+1
    # one mine + one lab*3 + one station*2 + three big structures*4 = 18.
    if w.player[0].vp != 28:
        return false
    w.player[0].advanced[0] = true
    w.player[0].advanced[4] = true
    w.player[0].advanced[6] = true
    w.player[0].token[1] = 2
    pass_score(w,0)
    return w.player[0].vp == 28+6+3+3

fun test_final_ties_neutral_research_and_resources() -> Bool:
    if final_points(3,3,3) != 12 or final_points(3,3,2) != 15 or final_points(0,0,1) != 9:
        return false
    let w : World
    w.player[0].research[0] = 5
    w.player[0].research[5] = 3
    w.player[0].resource[0] = 2
    w.player[0].resource[1] = 2
    w.player[0].resource[2] = 2
    finish_game(w)
    # Both have no structures: neutral wins each tile, players tie for 9 each.
    return w.player[0].vp == 46 and w.player[1].vp == 28 and w.winner == 0 and w.phase == 7

fun test_passed_players_and_cleanup() -> Bool:
    let s = ready_game()
    s.w.shared_used[0] = true
    s.w.player[0].used[1] = true
    s.pass_round(2)
    if s.w.turn != 1 or s.w.first != 0 or !s.w.player[0].passed:
        return false
    if can s.pass_round(0):
        return false
    s.pass_round(1)
    return s.w.round == 2 and s.w.phase == 3 and !s.w.shared_used[0] and !s.w.player[0].used[1] and !s.w.player[0].passed

fun test_terran_gaia_exchange_and_itar_tech() -> Bool:
    let s = ready_game()
    s.w.phase = 4
    s.w.cell[5].building[0] = 4
    s.w.player[0].power[3] = 4
    s.w.player[0].resource[0] = 0
    s.w.player[0].resource[1] = 0
    start_gaia(s.w,0)
    s.terran_gaia_exchange(0)
    s.terran_gaia_exchange(1)
    s.finish_gaia()
    if s.w.player[0].resource[0] != 1 or s.w.player[0].resource[1] != 1 or s.w.player[0].power[3] != 0 or s.w.player[0].power[1] != 9:
        return false
    s.w.turn = 0
    s.w.player[0].faction = 13
    s.w.player[0].power[3] = 4
    s.itar_gaia_tech(no_advance(3))
    return s.w.player[0].power[3] == 0 and s.w.player[0].standard[3] == 1 and s.w.player[0].vp == 17

fun test_ivits_extends_instead_of_reusing_federation() -> Bool:
    let w : World
    w.phase = 5
    w.player[0].faction = 7
    w.player[0].federations = 1
    w.cell[55].building[0] = 4
    w.cell[56].building[0] = 5
    w.cell[48].building[0] = 6
    w.cell[52].satellite[0] = true
    w.cell[55].federation[0] = 1
    w.cell[56].federation[0] = 1
    w.cell[48].federation[0] = 1
    w.cell[52].federation[0] = 1
    w.player[0].standard[2] = 1
    # Existing federation now has 12 power. Connect a new 2-power lab.
    w.cell[44].building[0] = 3
    w.player[0].resource[3] = 1
    let selected : Bool[133]
    selected[44] = true
    let pay : Payment
    if !federation_legal(w,0,selected,1,pay):
        return false
    form_federation(w,0,selected,1,pay)
    if w.player[0].federations != 2 or w.player[0].token[1] != 1:
        return false
    return !federation_legal(w,0,selected,1,pay)

fun test_round_events_and_all_research_tables() -> Bool:
    let w : World
    w.round = 1
    let tile = 0
    while tile < 10:
        w.rounds[0] = tile
        let event = 0
        while event < 7:
            round_event(w,0,event,1)
            event = event+1
        tile = tile+1
    # 2 + 3 + 4 + 5 + 5 + 3 + 4 + 2 + 5 + 2 = 35 VP.
    if w.player[0].vp != 45:
        return false
    w.round = 0
    advance(w,0,2,0,0,0)
    advance(w,0,2,0,0,0)
    advance(w,0,2,0,0,0)
    advance(w,0,2,0,0,0)
    w.player[0].green[1] = 1
    advance(w,0,2,1,0,0)
    if w.player[0].resource[3] != 10:
        return false
    w.player[0].research[4] = 4
    w.player[0].green[1] = 1
    advance(w,0,4,1,0,0)
    w.player[0].research[5] = 4
    w.player[0].green[1] = 1
    advance(w,0,5,1,0,0)
    return w.player[0].resource[0] == 3 and w.player[0].resource[1] == 6 and w.player[0].resource[2] == 9 and income_item(w,0,70).amount == 0 and income_item(w,0,73).amount == 0

fun test_two_passive_triggers_are_both_resolved() -> Bool:
    let s = ready_game()
    passive_offer(s.w,0,55)
    passive_offer(s.w,0,55)
    if s.w.passive_count != 1:
        return false
    s.passive_charge(false,false)
    if s.w.phase != 6 or s.w.passive_count != 0:
        return false
    s.passive_charge(false,false)
    return s.w.phase == 5 and s.w.passive == -1

fun test_neutral_satellite_example() -> Bool:
    # Physical page 7 shows the satellite tile, not the Gaia tile.
    return neutral_target(5) == 8 and neutral_target(3) == 1 and neutral_target(4) == 2

fun test_tech_immediate_qic_can_pay_lost_planet_range() -> Bool:
    let s = ready_game()
    s.w.standard_layout[0] = 6
    s.w.standard_layout[6] = 0
    s.w.player[0].research[1] = 4
    s.w.player[0].green[1] = 1
    s.w.player[0].token[1] = 1
    s.w.player[0].resource[3] = 4
    let target = -1
    let i = 0
    while i < 133:
        if s.w.cell[i].q == 4 and s.w.cell[i].r == -5:
            target = i
        i = i+1
    if target < 0:
        return false
    let t = no_advance(0)
    t.track = 1
    t.flip = 1
    t.lost = target
    t.qic = 1
    if !(can s.qic_tech(t)):
        return false
    s.qic_tech(t)
    return s.w.cell[target].lost == 0 and s.w.player[0].resource[3] == 0 and s.w.player[0].research[1] == 5
