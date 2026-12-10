import game
import action

fun main() -> Int:
    let g = play()
    print(g.state.stage)
    print(g.state.players[0].vp)
    g.setup(5)
    g.setup(4)
    g.setup(3)
    g.setup(2)
    g.setup(1)
    g.setup(0)
    g.setup(0)
    g.setup(1)
    g.setup(2)
    g.setup(3)
    g.setup(4)
    g.setup(1)
    g.setup(13)
    g.setup(2)
    g.setup(4)
    g.setup(20)
    g.setup(9)
    g.setup(13)
    g.setup(0)
    g.setup(2)
    let r = 1
    while r <= 6:
        let card = 1
        if r % 3 == 2:
            card = 0
        if r % 3 == 0:
            card = 2
        if r == 6:
            card = -1
        g.move(7, card, 0, 0, 0)
        g.end_turn()
        card = 2
        if r % 3 == 2:
            card = 1
        if r % 3 == 0:
            card = 0
        if r == 6:
            card = -1
        g.move(7, card, 0, 0, 0)
        g.end_turn()
        if r < 6:
            g.cleanup()
            g.cleanup()
        r = r + 1
    # Hand derivation is in README: 64/78 final coins, cults 8/16, areas 15/15.
    if !g.is_done():
        return 1
    if g.state.players[0].vp != 64 or g.state.players[1].vp != 77:
        return 2
    return 0
