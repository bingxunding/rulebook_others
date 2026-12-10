import game
import action

fun fuzz(Vector<Byte> input):
    let state = play()
    let action : AnyGameAction
    let trace = parse_actions(action, input)
    for action in trace:
        if can apply(action, state):
            apply(action, state)
            assert(state.s.reserve[0] >= 0 and state.s.reserve[1] >= 0, "negative warrior supply")
            assert(state.s.wood_supply >= 0 and state.s.wood_supply <= 8, "wood supply")
            assert(state.s.score[0] >= 0 and state.s.score[1] >= 0, "negative score")
