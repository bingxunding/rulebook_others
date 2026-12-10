import game
import action

fun fuzz(Vector<Byte> input):
    let state = play()
    let action : AnyGameAction
    let trace = parse_actions(action, input)
    for action in trace:
        if can apply(action, state):
            apply(action, state)
            let p = 0
            while p < 2:
                assert(state.state.players[p].workers >= 0, "negative workers")
                assert(state.state.players[p].coins >= 0, "negative coins")
                assert(state.state.players[p].priests >= 0, "negative priests")
                assert(state.state.players[p].priests + state.state.players[p].committed <= 7, "priest supply")
                assert(state.state.players[p].bowl1 >= 0 and state.state.players[p].bowl2 >= 0 and state.state.players[p].bowl3 >= 0, "power supply")
                assert(state.state.players[p].vp >= 0, "negative victory points")
                p = p + 1
