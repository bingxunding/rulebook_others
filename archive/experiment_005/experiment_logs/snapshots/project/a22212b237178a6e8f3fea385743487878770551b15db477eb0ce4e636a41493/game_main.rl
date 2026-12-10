import game

fun main() -> Int:
    let g = play()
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
        if r % 2 == 0:
            card = 2
        if r == 6:
            card = -1
        g.move(7, card, 0, 0, 0)
        g.end_turn()
        card = 0
        if r % 2 == 0:
            card = 1
        if r == 6:
            card = -1
        g.move(7, card, 0, 0, 0)
        g.end_turn()
        if r < 6:
            g.cleanup()
            g.cleanup()
        r = r + 1
    # Hand derivation is in README. Final incomes and conversions give 36/41
    # coins; cults give Witches 8, Nomads 16; each largest area is one.
    if !g.is_done():
        return 1
    if g.state.players[0].vp != 55 or g.state.players[1].vp != 64:
        return 2
    return 0
