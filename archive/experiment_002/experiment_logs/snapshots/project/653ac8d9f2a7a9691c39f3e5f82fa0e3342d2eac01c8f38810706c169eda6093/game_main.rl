import game
import serialization.print

fun main() -> Int:
    let g = play()
    print(g.state.zoos[0].slots)
    print(g.state.zoos[0].money)
    g.begin_action(0, 4, 0, 0, false)
    print(g.state.action)
    print(g.state.strength)
    print(g.state.zoos[0].slots)
    print(g.state.stage)
    print(g.state.budget)
    print(g.state.owner[133])
    print(g.state.effects.size())
    print(sponsor_level(133))
    print(can_sponsor(g.state, 0, 133, 0, 0))
    g.sponsor_card(133, 0, 0)
    g.end_action()
    g.end_turn()
    g.begin_action(1, 4, 0, 0, false)
    g.sponsor_money()
    g.end_action()
    g.end_turn()
    g.begin_action(0, 3, 0, 0, false)
    g.build_tile(7, 3, 0)
    g.end_action()
    g.end_turn()
    # Medical Breakthrough supplies one conservation point each break.
    # One pavilion supplies one appeal; CP41 has target 1.
    let steps = 0
    while !g.is_done() and steps < 1000:
        if g.state.discard_milestone == 1:
            if g.state.zoos[0].finals[1] == 1:
                g.discard_final(0, 1)
            if g.state.zoos[1].finals[3] == 1:
                g.discard_final(1, 3)
        while !g.state.effects.empty():
            # Hire at CP2, take five money at CP5 and CP8.
            let kind = g.state.effects.back().kind
            let option = 0
            if kind == 31:
                option = 1
            g.effect(option, 0, 0)
        if g.state.stage == 0:
            let p = g.state.turn
            let slot = position(g.state.zoos[p], 4) - 1
            g.begin_action(p, slot, 0, 0, false)
            g.sponsor_money()
            g.end_action()
            g.end_turn()
        if g.state.stage == 3:
            if hand_count(g.state, 1) > 3:
                g.discard_hand(1, 144)
            g.income()
        steps = steps + 1
    if !g.is_done():
        return 1
    if g.state.zoos[0].conservation != 41 or g.state.zoos[0].appeal != 1:
        return 2
    if g.state.victory[0] != 0 or g.state.victory[1] != -113 or g.state.winner != 0:
        return 3
    if g.state.breaks != 41:
        return 4
    return 0
