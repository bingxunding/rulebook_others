import game

fun main() -> Int:
    let state = play()
    if state.is_done() or state.w.phase != 0:
        return 1
    return 0
