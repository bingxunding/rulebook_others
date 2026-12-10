import game
import action

fun fuzz_ready() -> Game:
    let state = play()
    state.choose_factions(0,2)
    state.place_initial(5)
    state.place_initial(12)
    state.place_initial(25)
    state.place_initial(55)
    state.place_initial(56)
    state.initial_booster(0)
    state.initial_booster(1)
    let p = 0
    while p < 2:
        let i = 0
        while i < 74:
            if can state.income(i):
                state.income(i)
            i = i+1
        state.finish_income()
        p = p+1
    state.finish_gaia()
    state.finish_gaia()
    return state

fun invariant(Game state):
    let p = 0
    let power = 0
    let qic = 0
    while p < 2:
        assert(state.w.player[p].vp >= 0,"nonnegative VP")
        assert(state.w.player[p].resource[0] >= 0 and state.w.player[p].resource[0] <= 15,"ore cap")
        assert(state.w.player[p].resource[1] >= 0 and state.w.player[p].resource[1] <= 30,"credit cap")
        assert(state.w.player[p].resource[2] >= 0 and state.w.player[p].resource[2] <= 15,"knowledge cap")
        assert(state.w.player[p].resource[3] >= 0,"nonnegative QIC")
        qic = qic+state.w.player[p].resource[3]
        let i = 0
        while i < 4:
            assert(state.w.player[p].power[i] >= 0,"nonnegative power")
            power = power+state.w.player[p].power[i]
            i = i+1
        p = p+1
    assert(power <= 50 and qic <= 30,"physical token supplies")
    if state.w.phase == 5:
        if state.w.acted:
            assert(can state.end_turn(),"main action always finishes")
        else:
            let available = false
            let b = -1
            while b < 10:
                if can state.pass_round(b):
                    available = true
                b = b+1
            assert(available,"passing remains available")

fun fuzz(Vector<Byte> input):
    let setup = play()
    let state = fuzz_ready()
    let action : AnyGameAction
    let trace = parse_actions(action,input)
    for action in trace:
        if can apply(action,setup):
            apply(action,setup)
            invariant(setup)
        if can apply(action,state):
            apply(action,state)
            invariant(state)
