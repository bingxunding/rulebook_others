import game
import action

fun fuzz(Vector<Byte> input):
    let state = play()
    let action : AnyGameAction
    let actions = parse_actions(action, input)
    for action in actions:
        if can apply(action, state):
            apply(action, state)
            assert(invariant(state.state), "Ark Nova state invariant")
