import game

# Hand derivation: pp.5-7. Passing changes no income, money or VP.
# 38 Canal action_count (two initial discards), then 40 Rail action_count.
fun main() -> Int:
    let g = play()
    g.setup(0)
    let action_count = 0
    while !g.is_done():
        if !(can g.pass_turn(0)):
            return 1
        g.pass_turn(0)
        action_count = action_count + 1
    if action_count != 78 or g.s.winner != -1:
        return 2
    if g.s.money[0] != 17 or g.s.money[1] != 17:
        return 3
    if g.s.vp[0] != 0 or g.s.vp[1] != 0:
        return 4
    return 0
