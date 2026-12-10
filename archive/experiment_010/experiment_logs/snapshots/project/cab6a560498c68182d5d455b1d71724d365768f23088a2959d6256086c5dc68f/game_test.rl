import game

fun test_initial_state() -> Bool:
    let s = play()
    return s.w.player[0].vp == 10 and s.w.phase == 0 and !s.is_done()
