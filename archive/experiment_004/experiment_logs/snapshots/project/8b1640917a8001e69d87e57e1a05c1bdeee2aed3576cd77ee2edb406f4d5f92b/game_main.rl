import game

# Hand derivation: pp.5-7. Passing changes no income, money or VP.
# 38 Canal actions (two initial discards), then 40 Rail actions.
fun main() -> Int:
    let g = play()
    g.setup(0)
    let actions = 0
    while !g.is_done():
        if !(can g.pass_turn(0)):
            return 1
        g.pass_turn(0)
        actions = actions + 1
    if actions != 78 or g.s.winner != -1:
        return 2
    if g.s.money[0] != 17 or g.s.money[1] != 17:
        return 3
    if g.s.vp[0] != 0 or g.s.vp[1] != 0:
        return 4
    return 0
