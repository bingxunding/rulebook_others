import game
import action

fun invariant(State s) -> Bool:
    if s.coal_market < 0 or s.coal_market > 14 or s.iron_market < 0 or s.iron_market > 10:
        return false
    let i = 0
    while i < 2:
        if s.progress[i] < 0 or s.progress[i] > 99 or s.vp[i] < 0:
            return false
        i = i + 1
    i = 0
    while i < 90:
        if s.tiles[i].resources < 0:
            return false
        if s.tiles[i].flipped and s.tiles[i].resources > 0:
            return false
        i = i + 1
    return true

fun fuzz(Vector<Byte> input):
    exercise_game(input)
    let g = play()
    let action : AnyGameAction
    let trace = parse_actions(action, input)
    for action in trace:
        if can apply(action, g):
            apply(action, g)
            assert(invariant(g.s), "resource, income or VP invariant")

# A compact byte-driven legal-action walk supplements raw action deserialization.
# Small fuzz inputs therefore reach both eras without requiring eight-byte Ints.
fun exercise_game(Vector<Byte> input):
    let g = play()
    let seed = 0
    if input.size() > 0:
        seed = input.get(0).as_int() + 128
    g.setup(seed)
    let step = 0
    while !g.is_done() and step < 180:
        let n = 0
        if input.size() > 0:
            n = input.get(step % input.size()).as_int() + 128
        let mode = n % 8
        let supply : Supplies
        let beer : Beer
        let played = false
        if can g.finish_sell():
            g.finish_sell()
            played = true
        if !played and mode == 1:
            if can g.take_loan(0):
                g.take_loan(0)
                played = true
        if !played and mode == 2:
            if can g.scout_cards(0, 1, 2):
                g.scout_cards(0, 1, 2)
                played = true
        if !played and mode == 3:
            if can g.build(0, (n / 8) % 6, (n / 6) % 49, supply):
                g.build(0, (n / 8) % 6, (n / 6) % 49, supply)
                played = true
        if !played and mode == 4:
            if can g.network(0, (n / 8) % 39, -1, -1, -1, -1):
                g.network(0, (n / 8) % 39, -1, -1, -1, -1)
                played = true
        if !played and mode == 5:
            if can g.develop(0, (n / 8) % 6, -1, supply):
                g.develop(0, (n / 8) % 6, -1, supply)
                played = true
        if !played and mode == 6:
            let id = (n / 8) % 45 + g.s.current * 45
            if can g.sell(0, id, n % 5, beer, (n / 8) % 6):
                g.sell(0, id, n % 5, beer, (n / 8) % 6)
                played = true
        if !played:
            if can g.pass_turn(0):
                g.pass_turn(0)
                played = true
        if !played:
            let i = 0
            while i < 90 and !played:
                if can g.sell_for_shortfall(i):
                    g.sell_for_shortfall(i)
                    played = true
                i = i + 1
        assert(played, "nonterminal state must have a legal action")
        assert(invariant(g.s), "walk resource, income or VP invariant")
        step = step + 1
    assert(g.is_done(), "finite card supply must end the game")
