import game

fun test_initial() -> Bool:
    let g = play()
    g.choose_animals(0,5)
    return g.w.tiles.size() == 7 and g.w.animals[0].pool == 50 and g.w.animals[1].pool == 50 and g.w.tiles[4].cubes[0] == 2 and g.w.tiles[2].cubes[1] == 2
