import game
import action

fun invariants(Game game):
    let cats = game.s.reserve[0]
    let birds = game.s.reserve[1]
    let wood = game.s.wood_supply
    let c = 0
    while c < 12:
        cats = cats + game.s.map[c].warriors[0]
        birds = birds + game.s.map[c].warriors[1]
        wood = wood + game.s.map[c].wood
        assert(game.s.map[c].warriors[0] >= 0 and game.s.map[c].warriors[1] >= 0, "negative warriors")
        assert(game.s.building_count(c, 0) + game.s.building_count(c, 1) + ruin(c) <= slots(c), "building slots")
        c = c + 1
    assert(cats == 25 and birds == 20 and wood == 8, "piece conservation")
    assert(game.s.reserve[0] >= 0 and game.s.reserve[1] >= 0 and game.s.wood_supply >= 0, "negative supply")
    assert(game.s.score[0] >= 0 and game.s.score[1] >= 0, "negative score")
    let kind = 0
    while kind < 4:
        let quantity = game.s.supply[kind]
        c = 0
        while c < 12:
            quantity = quantity + game.s.map[c].buildings[kind]
            c = c + 1
        let expected = 6
        if kind == 3:
            expected = 7
        assert(quantity == expected, "building conservation")
        kind = kind + 1

fun fuzz(Vector<Byte> input):
    let initial = play()
    let cats = standard_setup(0, 0)
    let eyrie = standard_setup(1, 1)
    let action : AnyGameAction
    let trace = parse_actions(action, input)
    for action in trace:
        if can apply(action, initial):
            apply(action, initial)
            invariants(initial)
        if can apply(action, cats):
            apply(action, cats)
            invariants(cats)
        if can apply(action, eyrie):
            apply(action, eyrie)
            invariants(eyrie)
