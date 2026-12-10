import game
import action

fun check_invariants(Game state):
    assert(state.s.phase >= 0 and state.s.phase <= 7, "phase")
    assert(state.s.earned >= 0 and state.s.earned <= 9, "Fear deck")
    assert(state.s.blight_pool >= 0, "Blight pool")
    for p in state.s.pieces:
        assert(p.land >= -1 and p.land < 16, "piece location")
        assert(p.damage >= 0, "piece damage")
    assert(state.s.spirits[0].energy >= 0 and state.s.spirits[1].energy >= 0, "Energy")

fun fuzz(Vector<Byte> input):
    if input.size() == 0:
        return
    let action : AnyGameAction
    let trace = parse_actions(action, input)
    let setup_state = play()
    let spirit_state = play()
    setup_game(spirit_state)
    let fast_state = play()
    setup_game(fast_state)
    fast_state.grow(0, 3)
    fast_state.grow(1, 3)
    fast_state.play_card(0, 18)
    fast_state.ready(0)
    fast_state.ready(1)
    let slow_state = play()
    setup_game(slow_state)
    slow_state.grow(0, 3)
    slow_state.grow(1, 3)
    slow_state.play_card(0, 17)
    slow_state.ready(0)
    slow_state.ready(1)
    slow_state.finish_fast()
    slow_state.begin_fear()
    slow_state.begin_ravage()
    slow_state.begin_build()
    slow_state.build_and_explore()
    slow_state.use_power(0, 17, 1)
    for action in trace:
        if can apply(action, setup_state):
            apply(action, setup_state)
            check_invariants(setup_state)
        if can apply(action, spirit_state):
            apply(action, spirit_state)
            check_invariants(spirit_state)
        if can apply(action, fast_state):
            apply(action, fast_state)
            check_invariants(fast_state)
        if can apply(action, slow_state):
            apply(action, slow_state)
            check_invariants(slow_state)
