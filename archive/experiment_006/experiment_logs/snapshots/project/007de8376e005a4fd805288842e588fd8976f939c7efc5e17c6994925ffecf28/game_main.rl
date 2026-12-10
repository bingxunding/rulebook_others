import game
import serialization.print

# The terminal trace uses insect / mammal, all unused action opportunities
# voluntarily forfeited, and one scored savannah per turn. Its VP ledger is
# 26*7 + Biodiversity 1 + Ecodiversity 1 + Fertile 12 + Ice Sheet 1
# + Niche Biomes 7 + Symbiotic 2 + final savannah 7 = 213.
fun run_turn(Game g, Int c, Int slot):
    print(c)
    let next_space = 1
    print(g.w.phase)
    print(g.w.planner)
    print(can g.place(36))
    g.place(36)
    print("placed first")
    while g.w.phase == 10:
        if next_space == 10:
            next_space = 14
        assert(can g.place(next_space), "planned space legal")
        print(next_space)
        print(g.w.phase)
        g.place(next_space)
        next_space = next_space+1
    while g.w.phase == 21 and g.w.cursor < 36:
        g.forfeit()
    print(g.w.phase)
    print(g.w.cursor)
    g.insect(2)
    print("insect done")
    while g.w.phase == 21 and g.w.cursor < 36:
        g.forfeit()
    if can g.claim(2):
        g.claim(2)
    print(g.w.phase)
    print(g.w.cursor)
    g.dominate(2)
    print("scored")
    g.select_card(slot)
    print("selected")
    if c == 0:
        g.card_element(1,-1,-5,3)
        g.aquatic_species(1)
        g.card_done()
    if c == 2:
        g.card_kill(1,0)
        g.card_kill(2,0)
        g.card_kill(3,1)
        g.card_kill(4,1)
        g.card_done()
    if c == 3:
        g.card_target(6)
        g.blight(11)
        g.card_done()
    if c == 4:
        g.card_target(0)
        g.card_kill(1,0)
        g.card_kill(2,0)
        g.card_kill(3,0)
        g.card_kill(4,1)
        g.card_kill(5,1)
        g.card_done()
    if c == 6:
        g.disease_unaffected()
        g.disease_unaffected()
        g.card_done()
    if c == 8:
        g.card_done()
    if c == 9:
        g.fecundity(2)
        g.card_done()
    if c == 10:
        g.card_target(2)
    if c == 11:
        g.card_element(6,-3,1,3)
    if c == 14:
        g.ice_sheet(5)
    if c == 15:
        g.immigrant_empty()
        g.immigrant_species(2)
        g.card_done()
    if c == 16:
        g.instinct(40)
    if c == 18:
        g.card_target(0)
        g.card_done()
    if c == 19 or c == 24:
        g.card_done()
    while can g.forfeit():
        g.forfeit()
    if !g.is_done():
        let i = 0
        while i < 12:
            g.draw_element(3)
            i = i+1

fun main() -> Int:
    let g = play()
    print("before")
    prepare_game(g,5,0)
    print("after")
    print(g.w.animals)
    print(g.w.spaces)
    print(g.w.initiative)
    print(g.resume_index)
    let turn = 0
    while turn < 26:
        let c = turn
        if turn >= 13:
            c = turn+1
        if turn == 25:
            c = 13
        run_turn(g,c,turn%5)
        turn = turn+1
    if !g.is_done() or g.w.winner != 0:
        return 1
    if g.w.animals[0].vp != 213 or g.w.animals[1].vp != 0:
        return 2
    if g.w.animals[0].pool != 23 or g.w.animals[0].dead != 5 or g.w.tiles[2].cubes[0] != 26:
        return 3
    return 0
