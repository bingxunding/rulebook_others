import game
import serialization.print

fun test_initial() -> Bool:
    let g = play()
    g.choose_animals(0,5)
    return g.w.tiles.size() == 7 and g.w.animals[0].pool == 50 and g.w.animals[1].pool == 50 and g.w.tiles[4].cubes[0] == 2 and g.w.tiles[2].cubes[1] == 2

# p4: seven pawns, 55 cubes minus one score marker and four starting species.
fun test_every_animal_setup() -> Bool:
    let a = 0
    while a < 6:
        let b = 0
        while b < 6:
            if a != b:
                let g = play()
                g.choose_animals(a,b)
                let p = 0
                while p < 2:
                    let total = 0
                    for t in g.w.tiles:
                        total = total+t.cubes[p]
                    if total != 4 or g.w.animals[p].pool != 50 or g.w.animals[p].pawns != 7:
                        return false
                    if element_count(g.w.animals[p]) != 2 + int(g.w.animals[p].kind == 3):
                        return false
                    p = p+1
                if g.w.animals[g.w.initiative[0]].kind < g.w.animals[g.w.initiative[1]].kind:
                    return false
            b = b+1
        a = a+1
    return true

fun test_setup_and_chance_legality() -> Bool:
    let g = play()
    if can g.choose_animals(-1,0) or can g.choose_animals(2,2) or can g.place(0):
        return false
    g.choose_animals(0,1)
    if can g.shuffle_card(13) or can g.shuffle_card(26):
        return false
    g.shuffle_card(0)
    if can g.shuffle_card(0):
        return false
    return g.w.phase == 1 and g.w.deck_size == 1

fun test_planning_order_exclusivity() -> Bool:
    let g = play()
    prepare_game(g,0,5)
    if g.w.planner != 1 or can g.place(-1) or can g.place(41):
        return false
    g.place(1)
    if g.w.planner != 0 or can g.place(1):
        return false
    g.place(2)
    return g.w.animals[0].available == 6 and g.w.animals[1].available == 6 and !(can g.adapt(0))

fun test_shared_corners_and_matching() -> Bool:
    let g = play()
    g.choose_animals(0,1)
    # Mountain has two meat, one sun, one seed. Mammal=4, reptile=2.
    if matching(g.w,0,4) != 4 or matching(g.w,1,4) != 2:
        return false
    let count = 0
    for t in g.w.tiles:
        if touches(t,g.w.disks[3]):
            count = count+1
    return count == 3 and dominant(g.w,4) == 0 and dominant(g.w,3) == 1

fun test_scoring_table_and_food_chain() -> Bool:
    let g = play()
    g.choose_animals(0,1)
    # Isolated tie: equal cubes on wetland, mammal first, reptile second.
    g.w.tiles[1].cubes[0] = 2
    g.w.tiles[1].cubes[1] = 2
    score_tile(g.w,1)
    print(g.w.animals)
    print(points(7,0))
    print(points(7,1))
    print(points(7,2))
    print(points(7,3))
    print(points(6,3))
    print(points(5,1))
    print(points(4,1))
    print(points(3,0))
    print(points(0,1))
    print(bonus(0))
    print(bonus(2))
    print(bonus(9))
    if g.w.animals[0].vp != 8 or g.w.animals[1].vp != 4:
        return false
    if points(7,0) != 9 or points(7,1) != 5 or points(7,2) != 3 or points(7,3) != 2:
        return false
    if points(6,3) != 1 or points(5,1) != 4 or points(4,1) != 3 or points(3,0) != 5:
        return false
    return points(0,1) == 0 and bonus(0) == 0 and bonus(2) == 3 and bonus(9) == 45

fun test_adaptation_limit_and_regression_defaults() -> Bool:
    let g = play()
    prepare_game(g,0,1)
    g.w.phase = 21
    g.w.cursor = 1
    g.w.actor = 0
    g.adapt(0)
    if g.w.animals[0].need[3] != 1 or g.w.leaves[0] != -1:
        return false
    # Added element can regress; printed meat cannot.
    if added(g.w.animals[0],2) != 0 or added(g.w.animals[0],3) != 1:
        return false
    g.w.phase = 21
    g.w.cursor = 1
    g.w.animals[0].need[3] = 4
    return !(can g.adapt(1))

fun test_regression_duplicate_type_and_reptile_shield() -> Bool:
    let g = play()
    prepare_game(g,1,0)
    g.w.animals[0].need[3] = 2
    g.w.animals[1].need[3] = 2
    g.w.leaves[12] = 3
    g.w.leaves[13] = 3
    start_regression(g.w)
    g.regress(3,true)
    g.regress(3,false)
    return g.w.animals[0].need[3] == 2 and g.w.animals[1].need[3] == 1 and g.w.phase != 22

fun test_abundance_depletion_shared_disk() -> Bool:
    let g = play()
    prepare_game(g,0,5)
    g.w.phase = 21
    g.w.cursor = 6
    g.w.actor = 0
    if can g.abundance(4,0,-2):
        return false
    g.abundance(4,-1,-5)
    if g.w.disks.size() != 13 or g.w.disks[12].kind != 3 or g.w.leaves[4] != -1:
        return false
    g.w.phase = 21
    g.w.cursor = 9
    g.w.leaves[20] = 3
    g.deplete(12)
    return g.w.disks[12].kind == -1

fun test_glaciation_returns_excess_and_scores() -> Bool:
    let g = play()
    g.choose_animals(0,1)
    if !can_glaciate(g.w,4) or can_glaciate(g.w,0):
        return false
    glaciate(g.w,0,4)
    return g.w.tiles[4].terrain == 0 and g.w.tiles[4].cubes[0] == 1 and g.w.tiles[4].cubes[1] == 1 and g.w.animals[0].pool == 51 and g.w.animals[0].dead == 0 and g.w.animals[0].vp == 1 and g.w.tundra_left == 10

fun test_three_tundra_remove_shared_element() -> Bool:
    let g = play()
    g.choose_animals(0,1)
    glaciate(g.w,0,3)
    glaciate(g.w,0,4)
    # Disk2 at (1,1) is shared by center, desert, mountain.
    return g.w.disks[2].kind == -1 and g.w.bag[4] == 1 and g.w.animals[0].vp == 4

fun test_wasteland_affects_shared_corners_only() -> Bool:
    let g = play()
    g.choose_animals(0,1)
    g.w.leaves[16] = 4
    wasteland(g.w)
    # Inner sun removed; outer sun survives as it touches no tundra.
    return g.w.disks[2].kind == -1 and g.w.disks[7].kind == 4 and g.w.bag[4] == 1

fun test_speciation_per_tile_limits() -> Bool:
    let g = play()
    prepare_game(g,0,1)
    g.w.phase = 21
    g.w.cursor = 14
    g.w.actor = 0
    if can g.speciate_at(0):
        return false
    g.speciate_at(3)
    # Meat corner touches tundra, mountain and forest: caps 1,2,3.
    if can g.speciate(4,3) or can g.speciate(1,1):
        return false
    g.speciate(4,2)
    g.speciate(5,3)
    g.speciate(0,1)
    return g.w.animals[0].pool == 44 and g.w.tiles[4].cubes[0] == 4 and !(can g.speciate(4,1))

fun test_bird_two_tile_migration_no_double_move() -> Bool:
    let g = play()
    prepare_game(g,2,0)
    g.w.phase = 21
    g.w.cursor = 23
    g.w.actor = 0
    g.w.remaining = 7
    # Forest -> savannah crosses center, two edges.
    g.migrate(5,2,2)
    if g.w.tiles[2].cubes[0] != 2 or g.w.remaining != 5:
        return false
    return !(can g.migrate(2,3,1)) and route(g.w,5,2,0) and !route(g.w,5,2,1)

fun test_competition_terrain_and_no_repeat() -> Bool:
    let g = play()
    prepare_game(g,0,1)
    g.w.phase = 21
    g.w.cursor = 31
    g.w.actor = 0
    if can g.compete(4):
        return false
    g.compete(3)
    return g.w.animals[1].dead == 1 and g.w.tiles[3].cubes[1] == 1 and !(can g.compete(3))

fun test_domination_single_scoring_and_claims() -> Bool:
    let g = play()
    prepare_game(g,0,1)
    g.w.phase = 21
    g.w.cursor = 36
    g.w.actor = 1
    g.dominate(4)
    if g.w.animals[0].vp != 3 or g.w.animals[1].vp != 2 or g.w.actor != 0 or g.w.phase != 27:
        return false
    g.select_card(1)
    # Biodiversity gives mammal 1 per shared tile: mountain and desert.
    if g.w.animals[0].vp != 5:
        return false
    g.w.phase = 21
    g.w.cursor = 37
    return !(can g.dominate(4))

fun test_extinction_mammal_one_saved() -> Bool:
    let g = play()
    g.choose_animals(0,1)
    # Isolated extinction fixture: all disks unavailable, terminal ice age.
    for d in g.w.disks:
        d.kind = -1
    g.w.ice_age = true
    extinct(g.w,4)
    return g.w.animals[0].dead == 3 and g.w.animals[1].dead == 4 and g.w.tiles[4].cubes[0] == 1 and g.w.animals[0].vp == 3 and g.w.winner == 0 and g.w.phase == 99

fun test_survival_species_control_tile_scoring() -> Bool:
    let g = play()
    g.choose_animals(0,1)
    g.w.tiles[3].terrain = 0
    g.w.tiles[4].terrain = 0
    # Reptile 3 species versus mammal 3 is a tie: no Survival card.
    if survival_holder(g.w) != -1:
        return false
    g.w.tiles[3].cubes[1] = 3
    g.w.ice_age = true
    reset_survival(g.w)
    # Reptile occupies two tundra =3 bonus, wins desert 1 and savannah 7;
    # mammal wins mountain1 and forest5 =6, reptile total11.
    return g.w.survival == 1 and g.w.animals[1].vp == 11 and g.w.animals[0].vp == 6 and g.w.winner == 1

fun test_final_tie_food_chain() -> Bool:
    let g = play()
    g.choose_animals(5,0)
    for t in g.w.tiles:
        t.cubes[0] = 0
        t.cubes[1] = 0
    g.w.ice_age = true
    reset_survival(g.w)
    return g.w.winner == 1 and g.w.phase == 99

fun test_wanderlust_geometry_shared_new_tile() -> Bool:
    let g = play()
    prepare_game(g,0,1)
    g.w.phase = 21
    g.w.cursor = 20
    g.w.actor = 0
    g.w.target = -1
    if can g.wanderlust(0,0,0) or can g.wanderlust(0,4,0):
        return false
    g.wanderlust(0,1,-2)
    # New tile touches wetland and savannah: 3 bonus VPs.
    if g.w.tiles.size() != 8 or g.w.animals[0].vp != 3 or g.w.revealed[0]:
        return false
    g.no_wander_element()
    g.finish_wander_moves()
    g.wander_move(2,1)
    g.finish_wander_moves()
    return g.w.tiles[7].cubes[1] == 1 and g.w.tiles[2].cubes[1] == 0
