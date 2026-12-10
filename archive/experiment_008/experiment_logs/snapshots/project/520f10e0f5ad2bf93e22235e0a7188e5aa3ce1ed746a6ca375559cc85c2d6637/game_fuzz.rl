import game
import action

fun fuzz(Vector<Byte> input):
    if input.size() == 0:
        return
    let state = play()
    let action : AnyGameAction
    let trace = parse_actions(action, input)
    for action in trace:
        if can apply(action, state):
            apply(action, state)
            assert(state.s.players[0].office >= 0 and state.s.players[0].office <= 4, "office capacity")
            assert(state.s.players[1].influence >= 0 and state.s.players[1].influence <= 35, "Influence bounds")
