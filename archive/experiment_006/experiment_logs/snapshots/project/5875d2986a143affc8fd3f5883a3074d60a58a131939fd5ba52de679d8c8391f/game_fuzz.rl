import game
import action

fun invariant(World w) -> Bool:
    let p = 0
    while p < 2:
        if w.animals[p].pool < 0 or w.animals[p].dead < 0 or w.animals[p].vp < 0:
            return false
        let total = w.animals[p].pool+w.animals[p].dead
        for t in w.tiles:
            if t.cubes[p] < 0:
                return false
            total = total+t.cubes[p]
        if total != 54:
            return false
        p = p+1
    let e = 0
    while e < 6:
        if w.bag[e] < 0:
            return false
        let total = w.bag[e]
        for d in w.disks:
            if d.kind == e:
                total = total+1
        let i = 0
        while i < 24:
            if w.leaves[i] == e:
                total = total+1
            i = i+1
        p = 0
        while p < 2:
            if w.animals[p].kind >= 0:
                total = total+added(w.animals[p],e)
            p = p+1
        if total != initial_bag(e):
            return false
        e = e+1
    return true

fun fuzz(Vector<Byte> input):
    let state = play()
    prepare_game(state,0,5)
    let setup_state = play()
    let action : AnyGameAction
    let trace = parse_actions(action,input)
    for action in trace:
        if can apply(action,setup_state):
            apply(action,setup_state)
            if setup_state.w.phase != 0:
                assert(invariant(setup_state.w), "setup conservation")
        if can apply(action,state):
            apply(action,state)
            # Species are only assigned after animal selection.
            if state.w.phase != 0:
                assert(invariant(state.w), "component conservation")
