import game

# Hand-derived regression: both employees forgo Shifts, retaining their initial
# Part and Design. Every evaluation costs 6 PP. Sandra first visits R&D on day 2,
# and every fifth day thereafter; visits 5 and 10 trigger Meetings on days 22,47.
# Nine Weeks cap at 3, two Meetings advance the Cycle to 2. No final achievements
# on tile 0 apply. 15 - 46*6 + Speech + Voucher = -259; player 1 also has a Book.
fun idle_playthrough() -> Game:
    let g = play()
    g.setup(0)
    g.orientation_slot(3)
    g.orientation_slot(1)
    g.orientation_items(2, 0)
    g.orientation_items(2, 1)
    while !g.is_done():
        if g.s.phase == 3:
            if g.s.order[g.s.cursor] == 2:
                g.sandra_select()
            else:
                g.select(g.s.day % 5, g.s.order[g.s.cursor])
        else if g.s.phase == 4:
            g.begin_turn()
        else if g.s.phase == 5:
            g.end_turn()
        else if g.s.phase == 6:
            if !g.s.played[g.s.actor]:
                g.meeting_play(0, false)
            else:
                g.meeting_pass()
        else if g.s.phase == 9:
            g.meeting_exchange(0)
        else if g.s.phase == 7:
            g.meeting_next(1)
        else if g.s.phase == 8:
            g.final_finish()
    return g

fun main() -> Int:
    let g = idle_playthrough()
    if !g.is_done() or g.s.day != 47 or g.s.week != 3 or g.s.cycle != 2:
        return 1
    if g.s.players[0].pp != -259 or g.s.players[1].pp != -258 or g.s.winner != 1:
        return 2
    if !g.s.invariant():
        return 3
    return 0
