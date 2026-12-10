import game
import action

fun fuzz(Vector<Byte> input):
    let state = play()
    let action : AnyGameAction
    let trace = parse_actions(action,input)
    for action in trace:
        if can apply(action,state):
            apply(action,state)
            assert(state.w.player[0].vp >= 0 and state.w.player[1].vp >= 0,"nonnegative VP")
