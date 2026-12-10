import game

fun main() -> Int:
    let g = play()
    # Reproducible full playthrough is supplied below after rule-level tests.
    if g.w.phase != 0:
        return 1
    return 0
