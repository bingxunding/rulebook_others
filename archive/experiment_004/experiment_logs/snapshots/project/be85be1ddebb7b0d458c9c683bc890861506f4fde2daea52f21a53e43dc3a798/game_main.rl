import game

# Hand derivation: pp.5-10. See README, game2 trace proof.
fun main() -> Int:
    let g = play()
    let supply : Supplies
    let beer : Beer
    g.setup(0)
    if !(can g.build(0, 0, 24, supply)):
        return 1
    g.build(0, 0, 24, supply)
    g.pass_turn(0)
    g.pass_turn(0)
    g.pass_turn(0)
    g.network(0, 18, -1, -1, -1, -1)
    g.sell(0, 0, 0, beer, -1)
    g.finish_sell()
    let remaining_actions = 0
    while !g.is_done():
        if !(can g.pass_turn(0)):
            return 2
        g.pass_turn(0)
        remaining_actions = remaining_actions + 1
    if remaining_actions != 72 or g.s.winner != 0:
        return 3
    if g.s.money[0] != 56 or g.s.money[1] != 17:
        return 4
    if g.s.vp[0] != 12 or g.s.vp[1] != 0 or g.s.progress[0] != 15:
        return 5
    return 0
