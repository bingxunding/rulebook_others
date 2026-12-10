import game

# A reproducible full six-round game. All scores below are derived in README.
fun main() -> Int:
    let state = play()
    state.choose_factions(0,2)
    state.place_initial(5)
    state.place_initial(12)
    state.place_initial(25)
    state.place_initial(55)
    state.place_initial(56)
    state.initial_booster(0)
    state.initial_booster(1)
    let round = 1
    while round <= 6:
        let p = 0
        while p < 2:
            let source = 0
            while source < 74:
                if can state.income(source):
                    state.income(source)
                source = source+1
            if !(can state.finish_income()):
                return 1
            state.finish_income()
            p = p+1
        state.finish_gaia()
        state.finish_gaia()
        let a = (round+1)%3
        let b = round%3
        if round == 6:
            a = -1
            b = -1
        if !(can state.pass_round(a)):
            return 2
        state.pass_round(a)
        if !(can state.pass_round(b)):
            return 3
        state.pass_round(b)
        round = round+1
    if !state.is_done() or state.w.winner != 1:
        return 4
    if state.w.player[0].vp != 48 or state.w.player[1].vp != 67:
        return 5
    if state.w.player[0].resource[0] != 15 or state.w.player[1].resource[2] != 10:
        return 6
    return 0
