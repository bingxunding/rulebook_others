import game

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
