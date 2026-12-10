import game

fun test_initial_state() -> Bool:
    let g = play()
    return g.state.stage == 0 and g.state.players[0].vp == 20 and !g.is_done()

# Fixtures are positions constructed by hand to isolate the stated rules.
fun fixture(Int f) -> State:
    let s : State
    s.players[0].configure(f)
    s.players[1].configure(13)
    s.stage = 6
    s.round = 1
    s.scoring[0] = 0
    s.players[0].workers = 30
    s.players[0].coins = 30
    s.players[0].priests = 4
    s.owner[2] = 0
    s.building[2] = 1
    s.players[0].buildings[1] = 1
    return s

fun test_setup_preconditions() -> Bool:
    let g = play()
    if can g.setup(6):
        return false
    if can g.setup(-1):
        return false
    if can g.setup(8):
        return false
    if can g.end_turn():
        return false
    g.setup(0)
    return !(can g.setup(0)) and !(can g.setup(6)) and (can g.setup(1))

fun test_component_inventory_and_map() -> Bool:
    let s : State
    let land = 0
    let water = 0
    let i = 0
    while i < 113:
        if s.terrain[i] == 7:
            water = water + 1
        else:
            land = land + 1
        if s.owner[i] != -1:
            return false
        i = i + 1
    return land == 77 and water == 36 and capacity(1) == 8 and capacity(2) == 4 and capacity(3) == 3 and capacity(4) == 1 and capacity(5) == 1

fun test_all_faction_setup() -> Bool:
    let f = 0
    while f < 14:
        let p : Player
        p.configure(f)
        if p.faction != f or p.vp != 20 or p.bowl1 + p.bowl2 != 12:
            return false
        if p.workers != start_workers(f) or p.coins != start_coins(f):
            return false
        let c = 0
        while c < 4:
            if p.cult[c] > 9:
                return false
            c = c + 1
        f = f + 1
    let witch : Player
    witch.configure(1)
    return witch.workers == 3 and witch.coins == 15 and witch.priests == 0 and witch.cult[3] == 2 and witch.bowl1 == 5 and witch.bowl2 == 7

fun test_power_cycle_and_capacity() -> Bool:
    let p : Player
    p.configure(1)
    p.gain(6)
    if p.bowl1 != 0 or p.bowl2 != 11 or p.bowl3 != 1:
        return false
    p.gain(20)
    if p.bowl3 != 12:
        return false
    p.spend(3)
    return p.bowl1 == 3 and p.bowl2 == 0 and p.bowl3 == 9

fun test_priest_limit() -> Bool:
    let p : Player
    p.committed = 5
    p.priest(10)
    return p.priests == 2

fun test_hex_and_shipping() -> Bool:
    let s = fixture(1)
    # Forest 2 -> river 14 -> swamp 27. Two intervening hex edges.
    if distance(2, 14) != 1 or distance(14, 27) != 1 or distance(2, 27) != 2:
        return false
    if s.reachable(0, 2, 27, false):
        return false
    s.players[0].shipping = 1
    if !s.reachable(0, 2, 27, false):
        return false
    s.players[0].shipping = 0
    s.players[0].bonus = 3
    return s.reachable(0, 2, 27, false) and !s.reachable(0, 2, 27, true)

fun test_transform_costs_and_legality() -> Bool:
    let s = fixture(1)
    # 1 mountains -> 3 forest: one spade = three workers, then 1w2c dwelling.
    if !s.move_legal(0, 1, 3, 1, 0):
        return false
    if s.move_legal(0, 2, 3, 1, 0) or s.move_legal(0, 14, 3, 1, 0):
        return false
    if s.move_legal(0, -1, 3, 1, 0) or s.move_legal(0, 113, 3, 1, 0):
        return false
    s.move(0, 1, 3, 1, 0)
    return s.terrain[1] == 3 and s.building[1] == 1 and s.players[0].workers == 26 and s.players[0].coins == 28 and s.players[0].vp == 22 and s.actions_left == 0

fun test_partial_transform_and_spade_scoring() -> Bool:
    let s = fixture(1)
    s.scoring[0] = 6
    # Plains 0 -> swamp 1 is one wheel edge; build is optional.
    s.terrain[1] = 0
    s.move(0, 1, 1, 0, 0)
    return s.terrain[1] == 1 and s.owner[1] == -1 and s.players[0].workers == 27 and s.players[0].vp == 22

fun test_dwelling_prices() -> Bool:
    let s = fixture(6)
    s.terrain[1] = 4
    s.move(0, 1, 4, 1, 0)
    if s.players[0].coins != 29 or s.players[0].workers != 29:
        return false
    s = fixture(9)
    s.terrain[1] = 2
    s.move(0, 1, 2, 1, 0)
    return s.players[0].coins == 27 and s.players[0].workers == 28

fun test_darklings_and_giants() -> Bool:
    let s = fixture(3)
    # Mountain -> swamp is 3 wheel steps: 3 priests, 6 VP.
    if spade_cost(3, 4, 1) != 3:
        return false
    s.move(0, 1, 1, 0, 0)
    if s.players[0].priests != 1 or s.players[0].workers != 30 or s.players[0].vp != 26:
        return false
    s = fixture(11)
    if s.transform_legal(1, 0, 0, 0, 0):
        return false
    return spade_cost(11, 4, 5) == 2 and spade_cost(11, 6, 5) == 2

fun test_exchange_and_shipping_actions() -> Bool:
    let s = fixture(1)
    s.move(2, 0, 0, 0, 0)
    if s.players[0].exchange != 2 or s.players[0].vp != 26 or s.players[0].coins != 25 or s.players[0].workers != 28 or s.players[0].priests != 3:
        return false
    s.actions_left = 1
    s.move(1, 0, 0, 0, 0)
    return s.players[0].shipping == 1 and s.players[0].vp == 28 and s.players[0].coins == 21 and s.players[0].priests == 2

fun test_upgrade_discount_and_limits() -> Bool:
    let s = fixture(1)
    s.owner[1] = 1
    s.building[1] = 1
    if !s.upgrade_legal(2, 2, false) or s.upgrade_legal(2, 5, false):
        return false
    s.upgrade(2, 2, false)
    if s.players[0].workers != 28 or s.players[0].coins != 27 or s.leech != 1:
        return false
    if s.players[0].buildings[1] != 0 or s.players[0].buildings[2] != 1:
        return false
    s.players[0].buildings[3] = 3
    return !s.upgrade_legal(2, 3, false)

fun test_leech_all_or_nothing() -> Bool:
    let s = fixture(1)
    s.players[1].bowl1 = 0
    s.players[1].bowl2 = 4
    s.players[1].bowl3 = 8
    s.players[1].vp = 1
    s.owner[1] = 1
    s.building[1] = 5
    s.score_build(0, 2, 2)
    if s.leech != 2 or !s.reaction_legal(0, 1, 0, 0) or s.reaction_legal(0, 2, 0, 0):
        return false
    s.reaction(0, 1, 0, 0)
    return s.players[1].vp == 0 and s.players[1].bowl3 == 10 and s.leech == 0

fun test_cultists_accept_and_refuse() -> Bool:
    let s = fixture(5)
    s.leech = 2
    let before = s.players[0].cult[0]
    s.reaction(0, 1, 0, 0)
    if s.cult_due != 1:
        return false
    s.reaction(1, 0, 0, 0)
    if s.players[0].cult[0] != low(before+1,9):
        return false
    s.players[0].bowl1 = 1
    s.players[0].bowl2 = 11
    s.players[0].bowl3 = 0
    s.leech = 1
    s.reaction(0, 0, 0, 0)
    return s.players[0].bowl1 == 0 and s.players[0].bowl2 == 12 and s.cult_due == 0

fun test_cult_thresholds_and_keys() -> Bool:
    let s = fixture(1)
    s.players[0].cult[0] = 2
    s.players[0].bowl1 = 0
    s.players[0].bowl2 = 12
    s.players[0].bowl3 = 0
    s.advance(0, 0, 8)
    if s.players[0].cult[0] != 9 or s.players[0].bowl3 != 5:
        return false
    s.players[0].keys = 1
    s.advance(0, 0, 1)
    if s.players[0].cult[0] != 10 or s.players[0].bowl3 != 8:
        return false
    s.players[1].keys = 1
    s.advance(1, 0, 10)
    s.advance(0, 1, 10)
    return s.players[1].cult[0] == 9 and s.players[0].cult[1] == 9

fun test_priest_orders() -> Bool:
    let s = fixture(1)
    s.move(4, 0, 0, 0, 0)
    if s.players[0].cult[0] != 3 or s.players[0].committed != 1 or s.orders[0] != 0:
        return false
    s.actions_left = 1
    if s.move_legal(4, 0, 0, 0, 0):
        return false
    s.move(4, 0, -1, 0, 0)
    return s.players[0].cult[0] == 4 and s.players[0].committed == 1 and s.players[0].priests == 2

fun test_power_actions_and_sacrifices() -> Bool:
    let s = fixture(1)
    s.players[0].bowl1 = 0
    s.players[0].bowl2 = 8
    s.players[0].bowl3 = 4
    if !s.move_legal(5, 3, 0, 0, 0):
        return false
    s.move(5, 3, 0, 0, 0)
    if s.players[0].coins != 37 or !s.power_used[3] or s.players[0].bowl1 != 4:
        return false
    s.actions_left = 1
    if s.move_legal(5, 3, 0, 0, 4):
        return false
    if !s.conversion_legal(1, 3):
        return false
    s.convert(1, 3)
    return s.players[0].workers == 31 and s.players[0].bowl2 == 2 and s.players[0].bowl3 == 0 and s.players[0].bowl1 == 7

fun test_all_conversions() -> Bool:
    let s = fixture(2)
    s.players[0].bowl1 = 0
    s.players[0].bowl2 = 0
    s.players[0].bowl3 = 12
    s.convert(0, 0)
    s.convert(1, 0)
    s.convert(2, 0)
    s.convert(3, 0)
    s.convert(4, 0)
    s.convert(5, 0)
    s.convert(6, 0)
    return s.players[0].priests == 4 and s.players[0].workers == 31 and s.players[0].coins == 31 and s.players[0].vp == 20 and s.players[0].bowl3 == 3 and s.actions_left == 1

fun test_favors_and_duplicate_exclusion() -> Bool:
    let s = fixture(10)
    s.building[2] = 2
    s.players[0].buildings[1] = 0
    s.players[0].buildings[2] = 1
    s.upgrade(2, 3, false)
    if s.favors_due != 2:
        return false
    s.reaction(2, 4, 0, 0)
    if s.reaction_legal(2, 4, 0, 0) or s.favor_supply[4] != 2 or s.players[0].cult[0] != low(start_cult(10,0)+2,9):
        return false
    s.reaction(2, 11, 0, 0)
    return s.favors_due == 0 and s.players[0].favors[11]

fun town_fixture(Int f) -> State:
    let s = fixture(f)
    # Four connected land hexes 0,1,2,13, power 1+2+1+3=7.
    s.owner[0] = 0
    s.owner[1] = 0
    s.owner[13] = 0
    s.building[0] = 1
    s.building[1] = 2
    s.building[13] = 4
    return s

fun test_town_rewards_and_expansion() -> Bool:
    let s = town_fixture(1)
    if !s.needs_town(0) or s.active():
        return false
    s.reaction(4, 0, 0, -1)
    if s.players[0].vp != 34 or s.players[0].keys != 1 or s.town_supply[0] != 1:
        return false
    if s.needs_town(0):
        return false
    s.owner[3] = 0
    s.building[3] = 1
    s.extend_towns()
    return s.town_member[3] and !s.needs_town(0)

fun test_all_town_tile_effects() -> Bool:
    let t = 0
    while t < 5:
        let s = town_fixture(9)
        s.players[0].priests = 0
        s.players[0].bowl1 = 0
        s.players[0].bowl2 = 12
        s.players[0].bowl3 = 0
        s.reaction(4, t, 0, -1)
        if s.players[0].vp != 29-t or s.players[0].keys != 1:
            return false
        let workers = 33
        if t == 2:
            workers = 35
        if s.players[0].workers != workers:
            return false
        if t == 0 and s.players[0].priests != 1:
            return false
        if t == 3 and s.players[0].bowl3 != 8:
            return false
        if t == 4 and s.players[0].coins != 36:
            return false
        t = t + 1
    return true

fun test_sanctuary_and_six_power_towns() -> Bool:
    let s = fixture(1)
    s.owner[0] = 0
    s.owner[1] = 0
    s.building[0] = 5
    s.building[1] = 2
    # Three structures total power6; needs sanctuary and favor.
    if s.town_qualifies(0, 0, -1):
        return false
    s.players[0].favors[4] = true
    return s.town_qualifies(0, 0, -1)

fun test_free_spades_split_and_cult_restrictions() -> Bool:
    let s = fixture(1)
    s.terrain[1] = 4
    s.terrain[3] = 2
    s.add_spades(0, 2, 0)
    s.reaction(5, 1, 3, 1)
    s.reaction(7, 0, 0, 0)
    if s.free_spades != 1 or s.reaction_legal(5, 3, 3, 1):
        return false
    if !s.reaction_legal(5, 3, 3, 0):
        return false
    s.reaction(5, 3, 3, 0)
    s.reaction(7, 10, 0, 0)
    if s.free_spades != 0 or s.terrain[3] != 3:
        return false
    s.add_spades(0, 1, 1)
    return !s.reaction_legal(5, 0, 3, 1) and !s.reaction_legal(5, 0, 3, 0) and s.reaction_legal(6, 0, 0, 0)

fun test_bonus_and_favor_specials() -> Bool:
    let s = fixture(1)
    s.players[0].bonus = 5
    s.move(6, 0, 0, 0, 0)
    if s.players[0].cult[0] != 1 or !s.players[0].bonus_used:
        return false
    s.actions_left = 1
    if s.move_legal(6, 0, 0, 0, 0):
        return false
    s.players[0].favors[5] = true
    s.move(6, 2, 0, 0, 0)
    return s.players[0].cult[0] == 2 and s.players[0].favor_used

fun test_faction_specials() -> Bool:
    let s = fixture(1)
    s.players[0].buildings[4] = 1
    # Witches ignore adjacency, do not transform or pay.
    if !s.move_legal(6, 3, 111, 0, 0):
        return false
    s.move(6, 3, 111, 0, 0)
    if s.building[111] != 1 or s.players[0].workers != 30 or s.players[0].coins != 30:
        return false
    s = fixture(0)
    s.players[0].buildings[4] = 1
    let before = s.players[0].cult[0]
    s.move(6, 3, 0, 0, 0)
    if s.players[0].cult[0] != low(9,before+2):
        return false
    s = fixture(9)
    s.players[0].buildings[4] = 1
    s.move(6, 3, 2, 0, 0)
    if s.building[2] != 2 or s.players[0].coins != 30:
        return false
    s = fixture(10)
    s.players[0].buildings[4] = 1
    s.move(6, 3, 0, 0, 0)
    if s.actions_left != 2:
        return false
    s = fixture(11)
    s.players[0].buildings[4] = 1
    s.move(6, 3, 0, 0, 0)
    return s.free_spades == 2 and s.players[0].special_used

fun test_nomads_and_travel() -> Bool:
    let s = fixture(13)
    s.players[0].buildings[4] = 1
    s.scoring[0] = 6
    if !s.move_legal(6, 3, 1, 1, 0):
        return false
    s.move(6, 3, 1, 1, 0)
    if s.terrain[1] != 6 or s.players[0].vp != 20 or s.players[0].workers != 29:
        return false
    s = fixture(7)
    s.terrain[27] = 4
    s.move(0, 27, 4, 1, 0)
    if s.players[0].vp != 26 or s.players[0].workers != 27:
        return false
    s = fixture(12)
    s.terrain[27] = 6
    s.move(0, 27, 6, 1, 0)
    return s.players[0].vp == 26 and s.players[0].priests == 3

fun test_stronghold_immediate_rewards() -> Bool:
    let s = fixture(0)
    s.score_build(0, 2, 4)
    if s.favors_due != 1:
        return false
    s = fixture(2)
    s.players[0].bowl1 = 0
    s.players[0].bowl2 = 12
    s.players[0].bowl3 = 0
    s.score_build(0, 2, 4)
    if s.players[0].bowl3 != 12:
        return false
    s = fixture(3)
    s.score_build(0, 2, 4)
    if s.ordination != 3:
        return false
    s.reaction(3, 3, 0, 0)
    if s.players[0].priests != 7 or s.players[0].workers != 27:
        return false
    s = fixture(4)
    s.score_build(0, 2, 4)
    if s.free_spades != 3 or s.players[0].vp != 23:
        return false
    s = fixture(5)
    s.score_build(0, 2, 4)
    if s.players[0].vp != 27:
        return false
    s = fixture(8)
    s.score_build(0, 2, 4)
    return s.players[0].shipping == low(2, shipping_max(8))

fun test_passing_bonuses() -> Bool:
    let s = fixture(1)
    s.players[0].buildings[1] = 3
    s.players[0].buildings[2] = 4
    s.players[0].buildings[4] = 1
    s.players[0].buildings[5] = 1
    s.players[0].bonus = 6
    s.pass_score(0)
    s.players[0].bonus = 7
    s.pass_score(0)
    s.players[0].bonus = 8
    s.players[0].favors[10] = true
    s.pass_score(0)
    return s.players[0].vp == 43

fun test_cult_bonus_effects() -> Bool:
    let t = 0
    while t < 8:
        let s = fixture(1)
        s.scoring[0] = t
        s.players[0].cult[0] = 8
        s.players[0].cult[1] = 8
        s.players[0].cult[2] = 8
        s.players[0].cult[3] = 8
        s.players[0].priests = 0
        s.players[0].bowl1 = 0
        s.players[0].bowl2 = 12
        s.players[0].bowl3 = 0
        s.cleanup_award()
        if t == 0 and s.players[0].priests != 2:
            return false
        if t == 1 and s.players[0].bowl3 != 8:
            return false
        if (t == 2 or t == 3 or t == 7) and s.free_spades != 2:
            return false
        if (t == 4 or t == 5) and s.players[0].workers != 34:
            return false
        if t == 6 and s.players[0].coins != 38:
            return false
        t = t + 1
    return true

fun test_final_ties_and_zero_cults() -> Bool:
    let s = fixture(1)
    s.players[0].workers = 0
    s.players[0].coins = 0
    s.players[0].priests = 0
    s.players[0].bowl1 = 12
    s.players[0].bowl2 = 0
    s.players[0].bowl3 = 0
    s.players[1].workers = 0
    s.players[1].coins = 0
    s.players[1].priests = 0
    s.players[1].bowl1 = 12
    s.players[1].bowl2 = 0
    s.players[1].bowl3 = 0
    let c = 0
    while c < 4:
        s.players[0].cult[c] = 0
        s.players[1].cult[c] = 0
        c = c + 1
    s.players[0].cult[3] = 2
    s.players[1].cult[3] = 2
    s.owner[9] = 1
    s.building[9] = 1
    s.final_score()
    return s.players[0].vp == 41 and s.players[1].vp == 41 and s.winner == 2

fun test_bridge_supply_and_direct_adjacency() -> Bool:
    let s = fixture(6)
    # 2 and 27 are nonadjacent banks of river 14 (angled span, p.17).
    if !s.bridge_legal(2, 27):
        return false
    s.move(8, 2, 27, 0, 0)
    if !s.direct(2, 27) or s.players[0].bridges != 1 or s.players[0].workers != 28:
        return false
    if s.bridge_legal(2, 27):
        return false
    s.players[0].bridges = 3
    return !s.bridge_legal(2, 16)

fun test_engineer_bridge_pass_score() -> Bool:
    let s = fixture(6)
    s.bridge(2, 27)
    s.owner[27] = 0
    s.building[27] = 1
    s.players[0].buildings[4] = 1
    s.pass_score(0)
    return s.players[0].vp == 23

fun test_mermaid_optional_river_town() -> Bool:
    let s = fixture(8)
    # Three structures with sanctuary separated across river 14.
    s.owner[1] = 0
    s.building[1] = 5
    s.building[2] = 2
    s.owner[27] = 0
    s.building[27] = 2
    if s.town_qualifies(0, 1, -1) or !s.town_qualifies(0, 1, 14):
        return false
    s.reaction(4, 4, 1, 14)
    return s.town_member[27] and s.town_river[14] and s.players[0].keys == 1 and s.players[0].coins == 36

fun test_halfling_build_on_later_spade_space() -> Bool:
    let s = fixture(4)
    s.terrain[1] = 6
    s.terrain[3] = 1
    s.add_spades(0, 3, 2)
    s.reaction(5, 1, 0, 0)
    s.reaction(7, 6, 0, 0)
    if !s.reaction_legal(5, 3, 0, 1):
        return false
    s.reaction(5, 3, 0, 1)
    return s.spade_build and s.building[3] == 1 and s.players[0].vp == 25

fun test_terrain_token_inventory_and_recycling() -> Bool:
    let s = fixture(1)
    if tile_face(0,0) != 3 or tile_face(0,1) != 0 or tile_face(55,1) != 6:
        return false
    s.move(0, 1, 3, 0, 0)
    if s.tile_due != 1 or !s.reaction_legal(7, 0, 0, 0) or s.reaction_legal(7, 1, 0, 0):
        return false
    s.reaction(7, 0, 0, 0)
    if s.tile_free(0, -1):
        return false
    s.place_terrain(1, 4)
    return s.tile_at[1] == -1 and s.tile_due == -1 and s.tile_free(0,-1)

fun test_conversions_during_free_spade_resolution() -> Bool:
    let s = fixture(1)
    s.add_spades(0, 1, 0)
    return s.conversion_legal(3, 0) and !s.active() and s.actions_left == 1

fun test_action_turn_and_round_order() -> Bool:
    let s = fixture(1)
    s.players[0].bonus = 0
    s.players[1].bonus = 1
    s.bonus_owner[0] = 0
    s.bonus_owner[1] = 1
    s.bonus_owner[2] = -1
    s.bonus_owner[3] = -1
    s.bonus_owner[4] = -1
    s.bonus_coins[2] = 3
    if s.move_legal(7, 0, 0, 0, 0):
        return false
    s.move(7, 2, 0, 0, 0)
    if s.next_starter != 0 or s.players[0].coins != 33 or s.bonus_coins[2] != 0:
        return false
    if s.move_legal(1, 0, 0, 0, 0):
        return false
    s.finish_turn()
    if s.current != 1 or s.stage != 6:
        return false
    s.move(7, 0, 0, 0, 0)
    s.finish_turn()
    if s.stage != 7 or s.current != 0:
        return false
    s.cleanup_next()
    if s.current != 1:
        return false
    s.cleanup_next()
    return s.round == 2 and s.current == 0 and !s.players[0].passed and s.bonus_coins[1] == 1 and s.bonus_coins[3] == 1

fun test_income_favors_and_structure_return() -> Bool:
    let s = fixture(1)
    s.players[0].bonus = -1
    s.players[0].favors[6] = true
    s.players[0].favors[7] = true
    s.players[0].favors[8] = true
    s.players[0].bowl1 = 0
    s.players[0].bowl2 = 12
    s.players[0].bowl3 = 0
    s.income(0)
    # Base+dwelling two workers, favor one. 3 coins, 5 power.
    if s.players[0].workers != 33 or s.players[0].coins != 33 or s.players[0].bowl3 != 5:
        return false
    s.upgrade(2, 2, false)
    s.income(0)
    # Returned dwelling removes its worker: base+favor two workers.
    return s.players[0].workers == 33 and s.players[0].coins == 32 and s.players[0].bowl3 == 11

fun test_elective_travel_despite_direct_access() -> Bool:
    let s = fixture(7)
    s.owner[0] = 0
    s.building[0] = 1
    s.players[0].buildings[1] = 2
    s.terrain[3] = 4
    # Cell3 is adjacent to structure2, but exactly two from structure0? 0->3
    # is three, so add structure1: 1->3 is two, giving a valid alternate source.
    s.owner[1] = 0
    s.building[1] = 1
    if !s.move_legal(0, 3, 4, 1, 1):
        return false
    s.move(0, 3, 4, 1, 1)
    return s.players[0].workers == 27 and s.players[0].vp == 26

fun test_mermaid_town_link_is_not_shared() -> Bool:
    let s = fixture(1)
    s.owner[1] = 0
    s.building[1] = 5
    s.building[2] = 2
    s.owner[27] = 0
    s.building[27] = 2
    # A Mermaid's town marker never provides another faction with a bridge.
    s.town_river[14] = true
    return !s.town_qualifies(0, 1, -1) and !s.direct(2,27)
