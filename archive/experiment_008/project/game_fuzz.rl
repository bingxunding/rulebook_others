import game
import action

# An entirely legal deterministic setup reaches gameplay even for short inputs.
# Other inputs retain the initial state so setup validation remains fuzzed.
fun setup_for_fuzz() -> Game:
    let g = play()
    let i = 0
    while i < 8:
        g.choose_artist(0)
        i = i + 1
    g.first_artist(0)
    i = 0
    while i < 7:
        g.choose_bonus(i)
        i = i + 1
    i = 0
    while i < 32:
        g.arrange_work(i)
        i = i + 1
    i = 0
    while i < 12:
        g.choose_reputation(i)
        i = i + 1
    i = 0
    while i < 20:
        g.arrange_contract(i)
        i = i + 1
    g.choose_objective(0)
    g.choose_objective(1)
    g.choose_objective(0)
    g.choose_objective(1)
    g.starting_player(0)
    while g.s.phase == 20:
        let color = 0
        while g.s.bag[color] == 0:
            color = color + 1
        g.draw_visitor(color)
    g.choose_renowned(0)
    g.initial_location(2)
    g.initial_location(3)
    return g

fun invariant(State s) -> Bool:
    let p = 0
    while p < 2:
        if s.players[p].office < 0 or s.players[p].office > 4 or s.players[p].unemployed < 0 or s.players[p].unemployed > 8:
            return false
        if s.players[p].money < 0 or s.players[p].influence < 0 or s.players[p].influence > 35:
            return false
        if s.players[p].gallery[2] > sold(s, p) + 1:
            return false
        let c = 0
        while c < 3:
            if s.players[p].tickets[c] < 0 or s.players[p].gallery[c] < 0 or s.players[p].lobby[c] < 0:
                return false
            c = c + 1
        p = p + 1
    let c = 0
    while c < 3:
        if s.box[c] + s.discarded[c] + s.players[0].tickets[c] + s.players[1].tickets[c] != 10:
            return false
        c = c + 1
    let a = 0
    while a < 8:
        if s.artists[a].fame < 0 or s.artists[a].fame > 19 or signatures_free(s, a) < 0:
            return false
        a = a + 1
    return true

fun fuzz(Vector<Byte> input):
    if input.size() == 0:
        return
    let state = play()
    let mode = int(input[0]) & 3
    if mode != 0:
        state = setup_for_fuzz()
        if mode == 2:
            state.move(0, -1)
        if mode == 3:
            state.move(1, -1)
            state.sign()
    let action : AnyGameAction
    let trace = parse_actions(action, input)
    for action in trace:
        if can apply(action, state):
            apply(action, state)
            assert(invariant(state.s), "game resource and capacity invariants")
