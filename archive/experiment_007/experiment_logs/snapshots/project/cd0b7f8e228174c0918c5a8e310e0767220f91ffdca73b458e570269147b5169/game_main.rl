import game

fun setup_game(Game g):
    g.choose_board(0, 0)
    g.choose_board(1, 1)
    g.choose_spirit(0, 4, 0)
    g.choose_spirit(1, 7, 11)
    g.choose_blight(0)
    let i = 0
    while i < 9:
        g.choose_fear(i)
        i = i + 1
    g.choose_invader(0)
    g.choose_invader(1)
    g.choose_invader(2)
    g.choose_invader(4)
    g.choose_invader(5)
    g.choose_invader(6)
    g.choose_invader(7)
    g.choose_invader(9)
    g.choose_invader(10)
    g.choose_invader(11)
    g.choose_invader(12)
    g.choose_invader(13)
    g.start()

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
    quiet_round(g)
    g.grow(0, 3)
    g.grow(1, 3)
    g.ready(0)
    g.ready(1)
    g.finish_fast()
    # Setup has 9 pieces per board and Presence indices 18..21.
    # The first ravage destroys index 18; index 19 is the last of spirit 0.
    g.destroy_presence(19)
    if !g.is_done() or g.s.result != -1:
        return 1
    if g.s.round != 3 or g.s.presence(0) != 0:
        return 2
    return 0
