import game

# A deterministic, legal construction strategy. Its hand-derived scoring is
# 2+3+4+5+6 for five new sawmills, then 2+3+4+5 for four workshops = 34.
# Eyrie additions require a non-fox recruit at their sole fox roost, forcing
# turmoil after any bird recruit. The Eyrie therefore never move or build.
fun construction_strategy(Game game, Int built) -> Int:
    if game.s.stage == 0:
        game.choose_start(0)
    else if game.s.stage == 1:
        game.shuffle_swap(game.s.shuffle_i)
    else if game.s.stage == 2:
        game.place_keep(0)
    else if game.s.stage == 3:
        if game.s.setup_building == 0:
            game.starting_building(1)
        else:
            game.starting_building(4)
    else if game.s.stage == 4:
        game.place_eyrie(11)
    else if game.s.stage == 15:
        game.choose_initial_leader(0)
    else if game.s.stage == 8:
        let c = 0
        while c < 12:
            if can game.produce_wood(c):
                game.produce_wood(c)
                return built
            c = c + 1
    else if game.s.stage == 10 or game.s.stage == 33:
        game.finish_crafting()
    else if game.s.stage == 11:
        let kind = 1
        let c = 2
        if built >= 2:
            c = 5
        if built >= 5:
            kind = 0
            c = 6
        if built >= 6:
            c = 7
        if built >= 8:
            c = 8
        if built < 9 and (can game.build(c, kind)):
            game.build(c, kind)
            return built + 1
        game.end_daylight()
    else if game.s.stage == 14:
        let c = 0
        while c < 12:
            if can game.spend_wood(c):
                game.spend_wood(c)
                return built
            c = c + 1
    else if game.s.stage == 30:
        let card = 0
        while card < 50:
            if game.s.zone[card] == 3 and card_suit(card) != 0 and card_suit(card) != 1:
                game.add_decree(card, 0)
                return built
            card = card + 1
    else if game.s.stage == 31:
        game.finish_decree_additions()
    else if game.s.stage == 34:
        if can game.decree_action(0, 11, 0, 1):
            game.decree_action(0, 11, 0, 1)
        else if can game.enter_turmoil():
            game.enter_turmoil()
    else if game.s.stage == 35:
        let leader = 0
        while leader < 4:
            if can game.choose_new_leader(leader):
                game.choose_new_leader(leader)
                return built
            leader = leader + 1
    else if game.s.stage == 36:
        let card = 49
        while card >= 0:
            if can game.discard_excess(card):
                game.discard_excess(card)
                return built
            card = card - 1
    return built

fun main() -> Int:
    let game = play()
    let built = 0
    let steps = 0
    while !game.is_done() and steps < 10000:
        built = construction_strategy(game, built)
        steps = steps + 1
    if !game.is_done():
        return 1
    if built != 9 or game.s.score[0] != 34 or game.s.winner != 0:
        return 2
    if game.s.supply[1] != 0 or game.s.supply[0] != 1:
        return 3
    return 0
