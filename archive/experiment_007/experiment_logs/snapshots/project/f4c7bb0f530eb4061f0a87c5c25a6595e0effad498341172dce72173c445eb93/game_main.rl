import game

fun quiet_round(Game g):
    g.grow(0, 3)
    g.grow(1, 3)
    g.ready(0)
    g.ready(1)
    g.finish_fast()
    g.begin_fear()
    g.begin_ravage()
    let i = 0
    while i < 16:
        if can g.ravage_land(i):
            g.ravage_land(i)
        i = i + 1
    g.begin_build()
    g.build_and_explore()
    g.finish_slow()

fun main() -> Int:
    let g = play()
    setup_game(g)
    quiet_round(g)
    g.grow(0, 3)
    g.grow(1, 3)
    g.ready(0)
    g.ready(1)
    g.finish_fast()
    g.begin_fear()
    g.begin_ravage()
    g.ravage_land(0)
    # p.11A: one surviving Dahan deals 2 damage to the newly built Town.
    g.allocate_damage(22, 2)
    if !g.is_done() or g.s.result != -1:
        return 1
    if g.s.round != 2 or g.s.presence(0) != 0 or g.s.fear != 1:
        return 2
    return 0
