import game
import action

fun invariant(State s) -> Bool:
    if s.coal_market < 0 or s.coal_market > 14 or s.iron_market < 0 or s.iron_market > 10:
        return false
    let i = 0
    while i < 2:
        if s.progress[i] < 0 or s.progress[i] > 99 or s.vp[i] < 0:
            return false
        i = i + 1
    i = 0
    while i < 90:
        if s.tiles[i].resources < 0:
            return false
        if s.tiles[i].flipped and s.tiles[i].resources > 0:
            return false
        i = i + 1
    return true

fun fuzz(Vector<Byte> input):
    let g = play()
    let action : AnyGameAction
    let trace = parse_actions(action, input)
    for action in trace:
        if can apply(action, g):
            apply(action, g)
            assert(invariant(g.s), "resource, income or VP invariant")
