import game
import action

fun fuzz(Vector<Byte> input):
    let state = play()
    # Exercise the action phase for every input, including empty input. Setup
    # choices are legal chance/selection outcomes, not alternate game rules.
    state.setup(5)
    state.setup(4)
    state.setup(3)
    state.setup(2)
    state.setup(1)
    state.setup(0)
    let i = 0
    while i < 5:
        state.setup(i)
        i = i + 1
    let f = 1
    if input.size() > 0:
        f = (int(input.get(0)) & 127) % 14
    state.setup(f)
    let other = (f + 2) % 14
    state.setup(other)
    while state.state.stage == 3:
        let c = 0
        while c < 113:
            if can state.setup(c):
                state.setup(c)
                c = 113
            else:
                c = c + 1
    state.setup(0)
    state.setup(2)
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
