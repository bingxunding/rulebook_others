import game

fun test_initial_state() -> Bool:
    let g = play()
    return g.state.stage == 0 and g.state.players[0].vp == 20 and !g.is_done()
