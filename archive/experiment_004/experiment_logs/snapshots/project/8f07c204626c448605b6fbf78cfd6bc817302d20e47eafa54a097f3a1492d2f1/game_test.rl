import game

# Expected values are arithmetic from printed pp.4-12 and the data section.
# Direct State fixtures isolate rule procedures; complete actions are tested too.
fun fixture() -> State:
    let s : State
    initialize(s, 0)
    return s

fun test_initial_state() -> Bool:
    let g = play()
    if !(can g.setup(0)) or (can g.pass_turn(0)) or (can g.setup(-1)):
        return false
    g.setup(0)
    return g.s.current == 0 and g.s.remaining == 1 and g.s.money[0] == 17 and g.s.progress[0] == 10 and g.s.cursor == 18 and g.s.deck_size == 40 and hand_count(g.s, 0) == 8 and hand_count(g.s, 1) == 8 and g.s.coal_market == 13 and g.s.iron_market == 8

fun test_turn_order_and_discard() -> Bool:
    let g = play()
    g.setup(0)
    if (can g.pass_turn(-1)) or (can g.pass_turn(8)) or (can g.setup(0)):
        return false
    g.pass_turn(0)
    if g.s.current != 1 or g.s.remaining != 1 or g.s.cursor != 19:
        return false
    g.pass_turn(0)
    if g.s.current != 0 or g.s.round != 2 or g.s.remaining != 2:
        return false
    g.pass_turn(0)
    return g.s.current == 0 and g.s.remaining == 1

fun test_complete_game() -> Bool:
    let g = play()
    g.setup(0)
    let n = 0
    while !g.is_done():
        if !(can g.pass_turn(0)):
            return false
        g.pass_turn(0)
        n = n + 1
    return n == 78 and g.s.era == 2 and g.s.round == 10 and g.s.winner == -1 and g.s.money[0] == 17 and g.s.money[1] == 17 and !(can g.pass_turn(0))

fun test_income_track_and_loans() -> Bool:
    let s = fixture()
    if income_level(0) != -10 or income_level(10) != 0 or income_level(11) != 1 or income_level(12) != 1 or income_level(30) != 10 or income_level(31) != 11 or income_level(42) != 14 or income_level(99) != 30:
        return false
    s.progress[0] = 42
    loan(s)
    if s.progress[0] != 33 or s.money[0] != 47:
        return false
    gain_income(s, 0, 100)
    if s.progress[0] != 99:
        return false
    let g = play()
    g.setup(0)
    g.take_loan(0)
    if g.s.progress[0] != 7 or g.s.money[0] != 47:
        return false
    g.pass_turn(0)
    # First round income: -3, so £44 after the loan.
    return g.s.money[0] == 44

fun test_loan_floor() -> Bool:
    let g = play()
    g.setup(0)
    g.s.progress[0] = 3
    if !(can g.take_loan(0)):
        return false
    g.s.progress[0] = 2
    return !(can g.take_loan(0)) and (can g.pass_turn(0))

fun test_scout_and_wild_return() -> Bool:
    let g = play()
    g.setup(0)
    if (can g.scout_cards(0, 0, 1)) or (can g.scout_cards(0, 1, 8)):
        return false
    g.scout_cards(0, 1, 2)
    # Three discards, two wilds, refill one: still eight cards.
    if hand_count(g.s, 0) != 8 or g.s.hand[5] != 64 or g.s.hand[6] != 68:
        return false
    g.pass_turn(0)
    if can g.scout_cards(0, 1, 2):
        return false
    g.pass_turn(5)
    if g.s.hand[5] != 68:
        return false
    return g.s.discard[3] and g.s.discard[4] and g.s.discard[5]

fun test_build_priority_and_canal_limit() -> Bool:
    let g = play()
    g.setup(0)
    let supply : Supplies
    # Card 3 is the pictured Cotton/Coal Industry card. Kidderminster has a dedicated
    # cotton slot 43 as well as shared slot 42: only 43 is legal (p.9).
    if (can g.build(0, 0, 42, supply)) or !(can g.build(0, 0, 43, supply)):
        return false
    if (can g.build(0, 0, -1, supply)) or (can g.build(1, 6, 43, supply)):
        return false
    g.build(0, 0, 43, supply)
    if g.s.money[0] != 5 or g.s.tiles[0].position != 43 or g.s.tiles[0].flipped:
        return false
    g.pass_turn(0)
    g.s.money[0] = 100
    g.s.hand[0] = 68
    # A second tile in the same Canal location is forbidden.
    return !(can g.build(0, 1, 42, supply))

fun test_location_and_network_cards() -> Bool:
    let s = fixture()
    let supply : Supplies
    s.hand[0] = 64
    s.money[0] = 100
    if legal_build(s, 0, 5, 19, supply):
        return false
    s.hand[0] = 68
    if !legal_build(s, 0, 5, 19, supply):
        return false
    # The farm has no Location card; a Wild Industry can build it.
    if !do_build(s, 0, 5, 19, supply):
        return false
    s.hand[0] = 3
    # Industry cards subsequently require the player's network.
    if legal_build(s, 0, 0, 43, supply):
        return false
    s.hand[0] = 64
    return legal_build(s, 0, 0, 43, supply)

fun test_rail_era_and_development() -> Bool:
    let s = fixture()
    let supply : Supplies
    s.era = 1
    s.money[0] = 100
    s.hand[0] = 68
    if legal_build(s, 0, 0, 43, supply):
        return false
    # Three level-1 cotton copies (IDs 0,4,8) must be developed first.
    if !do_develop(s, 0, 0, supply):
        return false
    if s.tiles[0].position != -2 or s.tiles[4].position != -2 or s.iron_market != 6:
        return false
    if !do_develop(s, 0, -1, supply):
        return false
    if lowest(s, 0, 0) != 1 or s.tiles[8].position != -2:
        return false
    # Pottery I and III carry the pictured prohibited-development icon.
    return !do_develop(s, 4, -1, supply)

fun test_nearest_coal_and_market() -> Bool:
    let s = fixture()
    # Coal mines at Cannock (0 links away) and Wolverhampton (1 away).
    s.tiles[11].position = 21
    s.tiles[11].resources = 1
    s.tiles[56].position = 26
    s.tiles[56].resources = 2
    s.links[14] = 0
    if consume(s, 9, 1, 56) or consume(s, 9, 1, -1):
        return false
    if !consume(s, 9, 1, 11):
        return false
    if s.tiles[11].resources != 0 or !s.tiles[11].flipped or s.progress[0] != 14:
        return false
    if !consume(s, 9, 1, 56):
        return false
    # Market coal requires merchant connection, including empty merchants.
    let empty = fixture()
    if consume(empty, 0, 1, -1):
        return false
    empty.links[0] = 1
    if !consume(empty, 0, 1, -1):
        return false
    return empty.money[0] == 16 and empty.coal_market == 12 and empty.spent[0] == 1

fun test_iron_priority_and_price() -> Bool:
    let s = fixture()
    s.tiles[63].position = 14
    s.tiles[63].resources = 1
    if consume(s, 21, 2, -1):
        return false
    if !consume(s, 21, 2, 63):
        return false
    if !s.tiles[63].flipped or s.progress[1] != 13:
        return false
    if !consume(s, 21, 2, -1):
        return false
    # Initially the two £1 spaces are empty: cheapest occupied iron is £2.
    if s.iron_market != 7 or s.money[0] != 15:
        return false
    s.iron_market = 0
    return consume(s, 21, 2, -1) and s.money[0] == 9

fun test_auto_market_and_flip() -> Bool:
    let s = fixture()
    s.tiles[18].position = 14
    s.tiles[18].resources = 4
    move_to_market(s, 18)
    # Two vacant £1 spaces take 2 cubes; two remain on the Iron Works.
    if s.iron_market != 10 or s.money[0] != 19 or s.tiles[18].resources != 2 or s.tiles[18].flipped:
        return false
    s.tiles[11].position = 0
    s.tiles[11].resources = 2
    move_to_market(s, 11)
    if s.coal_market != 13:
        return false
    s.links[0] = 1
    move_to_market(s, 11)
    return s.coal_market == 14 and s.tiles[11].resources == 1 and s.money[0] == 20

fun test_overbuilding() -> Bool:
    let s = fixture()
    let supply : Supplies
    s.money[0] = 100
    s.hand[0] = 68
    # Remove all cotton I stock; level II can replace one's own level I.
    s.tiles[0].position = 43
    s.tiles[4].position = -2
    s.tiles[8].position = -2
    if !legal_build(s, 0, 0, 43, supply):
        # Cotton II needs coal, so add merchant links before retrying.
        s.links[35] = 0
        s.links[36] = 0
    if !do_build(s, 0, 0, 43, supply):
        return false
    if s.tiles[0].position != -2 or s.tiles[1].position != 43:
        return false
    # An opponent's cotton may never be overbuilt.
    s.current = 1
    s.money[1] = 100
    s.hand[8] = 68
    s.tiles[45].position = -2
    s.tiles[49].position = -2
    s.tiles[53].position = -2
    s.tiles[46].position = -2
    s.tiles[50].position = -2
    s.tiles[54].position = -2
    return !legal_build(s, 0, 0, 43, supply)

fun test_network_era_and_farms() -> Bool:
    let s = fixture()
    if !do_network(s, 35, -1, -1, -1, -1):
        return false
    if s.money[0] != 14 or !owns_network(s, 0, 20) or !connected(s, 18, 20) or distance(s, 21, 20) != 1:
        return false
    if do_network(s, 35, -1, -1, -1, -1):
        return false
    if do_network(s, 1, 3, -1, -1, -1):
        return false
    let rail = fixture()
    rail.era = 1
    rail.money[0] = 100
    rail.links[37] = 0
    # Southern double rail: Gloucester-Worcester, then Worcester-Kidderminster.
    rail.tiles[38].position = 19
    rail.tiles[38].resources = 1
    if !do_network(rail, 36, 35, -1, -1, 38):
        return false
    # £15 + £1 + £2 coal, consuming own disconnected beer is legal.
    return rail.money[0] == 82 and rail.spent[0] == 18 and rail.coal_market == 11 and rail.tiles[38].flipped and rail.progress[0] == 14

fun test_beer_sources_and_merchant_bonuses() -> Bool:
    let s = fixture()
    s.tiles[38].position = 19
    s.tiles[38].resources = 1
    s.tiles[83].position = 46
    s.tiles[83].resources = 1
    if consume_beer(s, 0, 83, -1, -1):
        return false
    if !consume_beer(s, 0, 38, -1, -1):
        return false
    if !s.tiles[38].flipped or s.progress[0] != 14:
        return false
    if !consume_beer(s, 24, -1, 0, -1) or s.vp[0] != 4:
        return false
    if !consume_beer(s, 25, -1, 1, -1) or s.progress[0] != 16:
        return false
    # Gloucester's active slot 4 removes the lowest cotton without iron.
    if !consume_beer(s, 26, -1, 4, 0):
        return false
    return s.tiles[0].position == -2 and s.iron_market == 8

fun test_selling_and_repeat() -> Bool:
    let g = play()
    g.setup(0)
    g.s.tiles[0].position = 43
    g.s.tiles[4].position = 47
    g.s.links[35] = 0
    g.s.links[36] = 0
    g.s.tiles[38].position = 19
    g.s.tiles[38].resources = 2
    # Use a cotton merchant at Gloucester in this isolated sale fixture.
    g.s.merchants[3] = 0
    g.s.merchant_beer[3] = 1
    let beer : Beer
    if !(can g.sell(0, 0, 3, beer, 1)):
        return false
    g.sell(0, 0, 3, beer, 1)
    if !g.s.tiles[0].flipped or g.s.tiles[11].position != -2 or g.s.progress[0] != 15:
        return false
    beer.source[0] = 38
    if !(can g.sell_more(4, 3, beer, -1)):
        return false
    g.sell_more(4, 3, beer, -1)
    if !g.s.tiles[4].flipped or g.s.progress[0] != 20:
        return false
    g.finish_sell()
    return g.s.current == 1 and !g.s.selling and !(can g.sell_more(4, 3, beer, -1))

fun test_scoring_and_obsolescence() -> Bool:
    let s = fixture()
    s.tiles[0].position = 43
    s.tiles[0].flipped = true
    s.tiles[1].position = 47
    s.tiles[1].flipped = true
    s.tiles[11].position = 33
    s.tiles[11].resources = 1
    s.links[35] = 0
    s.links[36] = 1
    score_era(s)
    # Link 35 joins cotton I (1) and cotton II (2); link 36 joins II (2)
    # and Gloucester banner (2). Both cotton tiles score 5 VP each.
    if s.vp[0] != 13 or s.vp[1] != 4 or s.tiles[0].position != -2 or s.tiles[11].position != -2 or s.tiles[1].position != 47:
        return false
    s.era = 1
    score_era(s)
    return s.vp[0] == 18 and s.vp[1] == 4

fun test_reorder_shortfall_and_tiebreaks() -> Bool:
    let s = fixture()
    s.spent[0] = 5
    s.spent[1] = 3
    reorder(s)
    if s.order[0] != 1 or s.order[1] != 0 or s.spent[0] != 0:
        return false
    reorder(s)
    if s.order[0] != 1:
        return false
    s.income_player = 0
    s.money[0] = -3
    s.tiles[0].position = 43
    if !can_liquidate(s, 0) or can_liquidate(s, 45):
        return false
    liquidate(s, 0)
    if s.money[0] != 3 or s.tiles[0].position != -2:
        return false
    s.vp[0] = 10
    s.vp[1] = 10
    s.progress[0] = 11
    s.progress[1] = 10
    determine_winner(s)
    if s.winner != 0:
        return false
    s.progress[1] = 12
    determine_winner(s)
    return s.winner == 1

fun test_shortfall_action_stage() -> Bool:
    let g = play()
    g.setup(0)
    g.s.money[0] = 0
    g.s.progress[0] = 0
    g.s.vp[0] = 8
    g.s.tiles[0].position = 24
    g.pass_turn(0)
    g.pass_turn(0)
    if (can g.pass_turn(0)) or !(can g.sell_for_shortfall(0)) or (can g.sell_for_shortfall(45)):
        return false
    # £10 shortfall, forced sale of £12 Cotton yields £6; remaining £4
    # is paid in VP, dropping from 8 to 4, with no negative money retained.
    g.sell_for_shortfall(0)
    return g.s.tiles[0].position == -2 and g.s.money[0] == 0 and g.s.vp[0] == 4 and (can g.pass_turn(0)) and !(can g.sell_for_shortfall(0))

fun test_opponent_resource_overbuild_restrictions() -> Bool:
    let s = fixture()
    let supply : Supplies
    s.money[0] = 100
    s.hand[0] = 68
    s.tiles[11].position = -2
    s.tiles[15].position = -2
    s.tiles[56].position = 21
    # Next coal is level II; the opponent's level I is empty but the market
    # must also be empty. No connection is needed for the iron build cost.
    if legal_build(s, 0, 1, 21, supply):
        return false
    s.coal_market = 0
    if !legal_build(s, 0, 1, 21, supply):
        return false
    s.tiles[60].position = 26
    s.tiles[60].resources = 1
    return !legal_build(s, 0, 1, 21, supply)

fun test_market_exhaustion_and_cash_checks() -> Bool:
    let s = fixture()
    s.links[0] = 0
    s.coal_market = 0
    s.money[0] = 7
    if consume(s, 0, 1, -1):
        return false
    s.money[0] = 8
    if !consume(s, 0, 1, -1) or s.money[0] != 0:
        return false
    s.iron_market = 0
    s.money[0] = 5
    if consume(s, 0, 2, -1):
        return false
    s.money[0] = 6
    return consume(s, 0, 2, -1) and s.money[0] == 0

fun test_link_stock_and_opponent_beer() -> Bool:
    let s = fixture()
    s.money[0] = 100
    let i = 0
    while i < 14:
        s.links[i] = 0
        i = i + 1
    if do_network(s, 14, -1, -1, -1, -1):
        return false
    let other = fixture()
    other.tiles[83].position = 19
    other.tiles[83].resources = 1
    if consume_beer(other, 9, 83, -1, -1):
        return false
    other.links[13] = 0
    return consume_beer(other, 9, 83, -1, -1) and other.tiles[83].flipped and other.progress[1] == 14
