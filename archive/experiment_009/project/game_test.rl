import game
import game_main

fun oriented() -> Game:
    let g = play()
    g.setup(0)
    g.orientation_slot(3)
    g.orientation_slot(1)
    g.orientation_items(2, 0)
    g.orientation_items(2, 1)
    return g

# Fixtures isolate rules without obtaining expected values from executable output.
fun work_fixture(Int d) -> Game:
    let g = oriented()
    g.s.phase = 5
    g.s.actor = 0
    g.s.position[0] = d * 2
    g.s.shifts = 3
    g.s.worked = 0
    g.s.bank_available = 0
    g.s.books_available = 0
    g.s.vouchers_available = 1
    return g

fun test_setup_components() -> Bool:
    let g = play()
    if !(can g.setup(0)) or (can g.setup(-1)) or g.is_done():
        return false
    g.setup(0)
    return g.s.invariant() and g.s.players[0].pp == 15 and g.s.central.n == 9 and g.s.office[0].n == 9 and g.s.office[1].n == 9 and g.s.performance.n == 22 and g.s.orders.n == 8 and g.s.warehouse[2] == 2 and g.s.generic_supply == 10

fun test_orientation_and_refill() -> Bool:
    let g = oriented()
    return g.s.phase == 3 and g.s.order[0] == 0 and g.s.players[1].books == 1 and g.s.players[0].desk[0] == 0 and g.s.players[1].desk[0] == 1 and g.s.display[0] == 18 and g.s.display[1] == 17 and g.s.office[0].n == 7 and g.s.invariant()

fun test_selection_boundaries() -> Bool:
    let g = oriented()
    return !(can g.select(-1, 0)) and !(can g.select(5, 0)) and !(can g.select(0, -1)) and !(can g.select(0, 2)) and !(can g.select(4, 0)) and (can g.select(0, 0)) and (can g.select(1, 1))

fun test_selection_and_work_order() -> Bool:
    let g = oriented()
    g.select(1, 1)
    if can g.select(1, 1):
        return false
    g.select(1, 0)
    g.sandra_select()
    g.begin_turn()
    if g.s.actor != 1 or g.s.shifts != 2:
        return false
    g.end_turn()
    g.begin_turn()
    return g.s.actor == 0 and g.s.shifts == 3

fun test_sandra_moves_and_skips_full_department() -> Bool:
    let s : State
    s.position[0] = 0
    s.position[1] = 1
    s.sandra_select()
    return s.position[2] == 2

fun test_cross_training_and_sandra_block() -> Bool:
    let g = oriented()
    g.s.position[0] = 2
    g.s.position[2] = 4
    return !(can g.select(1, 1)) and !(can g.select(2, 1)) and (can g.select(3, 1))

fun test_training_certification_and_factory() -> Bool:
    let g = work_fixture(3)
    g.train(3, false)
    g.train(3, false)
    g.train(3, false)
    if g.s.certification != 3 or (can g.end_turn()):
        return false
    g.certify(0)
    return g.s.players[0].certified(3) and g.s.players[0].capacity(3) == 5 and g.s.players[0].cert_slot == 4 and g.s.players[0].pp == 18 and g.s.invariant()

fun test_homework_delayed_books() -> Bool:
    let g = work_fixture(3)
    g.design(3)
    if g.s.players[0].new_books != 1 or (can g.train(3, true)):
        return false
    g.s.collect_new()
    return g.s.players[0].books == 1 and g.s.players[0].new_books == 0 and g.s.invariant()

fun test_homework_before_or_after_shifts() -> Bool:
    let g = work_fixture(2)
    g.s.players[0].books = 1
    g.s.books_supply = g.s.books_supply - 1
    g.s.books_available = 1
    g.s.shifts = 0
    g.train(2, true)
    return g.s.players[0].training[2] == 1 and g.s.books_available == 0 and g.s.worked == 0 and g.s.invariant()

fun test_expert_award_and_tie_priority() -> Bool:
    let g = work_fixture(0)
    g.s.players[0].training[0] = 4
    g.train(0, false)
    if g.s.players[0].speech != 2 or g.s.award_department != 0:
        return false
    g.award(0)
    return g.s.players[0].new_books == 1 and g.s.awards[0] == -1 and !g.s.expert_speech[0] and g.s.invariant()

fun test_bank_limit_and_new_shifts() -> Bool:
    let g = work_fixture(2)
    g.kanban(0, true, false)
    if g.s.players[0].new_bank != 1 or (can g.bank_shift()):
        return false
    g.s.players[0].bank = 3
    g.s.bank_available = 3
    g.bank_shift()
    return g.s.shifts == 3 and g.s.worked == 1 and g.s.bank_available == 2 and !(can g.bank_shift()) and g.s.invariant()

fun test_design_limits_and_advanced_stack() -> Bool:
    let g = work_fixture(3)
    if can g.design(8):
        return false
    g.s.players[0].training[3] = 3
    g.design(8)
    return g.s.players[0].desk[1] == 8 and g.s.central.n == 8 and !(can g.design(-1)) and !(can g.design(11)) and g.s.invariant()

fun test_design_benefits() -> Bool:
    let g = work_fixture(3)
    g.design(2)
    g.design(3)
    return g.s.players[0].new_bank == 1 and g.s.players[0].new_books == 1 and g.s.shifts == 1 and g.s.invariant()

fun test_kanban_rotations_and_once() -> Bool:
    let g = work_fixture(2)
    # Illustrated card 1: Battery,Battery,Autopilot,Body,Drivetrain,Electronics.
    # Four above: both Batteries and Autopilot match; Body does not.
    g.kanban(0, true, false)
    return g.s.warehouse[0] == 0 and g.s.warehouse[1] == 2 and g.s.warehouse[2] == 2 and g.s.warehouse[3] == 1 and g.s.warehouse[4] == 2 and g.s.warehouse[5] == 2 and !(can g.kanban(1, false, true)) and g.s.invariant()

fun test_collect_capacity_and_quantity() -> Bool:
    let g = work_fixture(2)
    if (can g.collect(0, 1)) or (can g.collect(1, 0)) or (can g.collect(1, 2)):
        return false
    g.collect(1, 1)
    return g.s.players[0].parts[1] == 1 and g.s.shifts == 2 and g.s.warehouse[1] == 0 and g.s.invariant()

fun test_voucher_certification_once_and_delay() -> Bool:
    let g = work_fixture(2)
    if can g.voucher():
        return false
    g.s.players[0].training[2] = 3
    g.voucher()
    return g.s.players[0].new_vouchers == 1 and g.s.vouchers_available == 1 and !(can g.voucher()) and g.s.invariant()

fun test_recycling_and_meeting_prohibition() -> Bool:
    let g = work_fixture(2)
    # Battery is initially in Recycling, so use a collected Body as the offer.
    g.collect(3, 1)
    g.recycle(3, 0)
    if g.s.players[0].parts[0] != 1 or !g.s.recycling[3] or g.s.recycling[0] or !g.s.invariant():
        return false
    g.s.phase = 6
    return !(can g.recycle(0, 3))

fun test_assembly_moves_every_part_and_branches() -> Bool:
    let g = work_fixture(1)
    g.provide(4, 2, false)
    g.route(0)
    if g.s.push_position != 7 or g.s.push_car != 4:
        return false
    g.route(0)
    return g.s.conveyor[11] == 4 and g.s.push_car == -1 and g.s.car_supply[4] == 5 and g.s.assembly[24] == 2 and g.s.invariant()

fun test_assembly_unique_and_upgraded_first() -> Bool:
    let g = work_fixture(1)
    g.s.upgrades[24] = 0
    g.s.supply[0] = g.s.supply[0] - 1
    if can g.provide(4, 2, false):
        return false
    g.provide(4, 0, true)
    g.route(0)
    g.route(0)
    return !(can g.provide(4, 0, true)) and (can g.provide(4, 2, false)) and g.s.invariant()

fun test_assembly_cleanup_only_full() -> Bool:
    let s : State
    s.setup(0)
    s.assembly[24] = 0
    s.assembly[25] = 1
    s.assembly[26] = 3
    s.supply[3] = s.supply[3] - 1
    s.supply[0] = s.supply[0] - 1
    s.supply[1] = s.supply[1] - 1
    s.assembly[18] = 2
    s.supply[2] = s.supply[2] - 1
    s.clean_assembly()
    return s.assembly[24] == -1 and s.assembly[25] == -1 and s.assembly[26] == -1 and s.assembly[18] == 2 and s.invariant()

fun test_delivery_demand_overflow() -> Bool:
    let s : State
    s.setup(0)
    s.actor = 0
    let i = 0
    while i < 5:
        s.car_supply[0] = s.car_supply[0] - 1
        s.deliver(0, 2)
        i = i + 1
    return s.players[0].pp == 25 and s.players[0].speech == 2 and s.demand_left[0] == 0 and s.track.n == 4 and s.car_supply[0] == 2 and s.invariant()

fun test_upgrade_and_double() -> Bool:
    let g = work_fixture(0)
    g.s.players[0].training[0] = 3
    g.upgrade(0, 0, true, true)
    return g.s.value[0] == 3 and g.s.doubled[0] and g.s.players[0].double_used and g.s.players[0].upgraded[0] and g.s.players[0].pp == 20 and g.s.players[0].new_bank == 1 and g.s.invariant()

fun test_upgrade_value_cap_and_no_part_design() -> Bool:
    let g = work_fixture(0)
    g.s.value[0] = 6
    g.upgrade(0, 5, true, false)
    if g.s.value[0] != 6 or g.s.players[0].pp != 17 or g.s.players[0].new_books != 1:
        return false
    g.s.players[0].desk[0] = 6
    return !(can g.upgrade(0, 1, true, false))

# Initial Speech + garage Speech = 2; the smallest selected Car Goal needs 2 Cars.
fun test_claim_costs_and_garage() -> Bool:
    let g = work_fixture(0)
    g.s.car_supply[0] = g.s.car_supply[0] - 1
    g.s.track.add(0)
    g.claim(0, 0, 0)
    return g.s.shifts == 2 and g.s.claimed == 1 and g.s.players[0].garages[0] == 0 and g.s.players[0].speech == 2 and g.s.central.n == 10 and g.s.track.n == 0 and g.s.invariant()

fun test_claim_original_ranks_and_pace() -> Bool:
    let g = work_fixture(0)
    g.s.players[0].desk[1] = 1
    let i = 0
    while i < 3:
        g.s.car_supply[0] = g.s.car_supply[0] - 1
        g.s.track.add(0)
        i = i + 1
    g.claim(0, 0, 0)
    if g.s.claim_cost(2) != 2 or g.s.queue_index(2) != 1:
        return false
    g.claim(2, 1, 1)
    g.s.advance_pace(g.s.claimed)
    return g.s.pace == 2 and g.s.players[0].new_books == 2 and g.s.players[0].cars(0) == 2 and g.s.track.n == 1

fun test_administration_split_and_one_remote() -> Bool:
    let g = work_fixture(4)
    g.remote_department(2)
    g.train(4, false)
    g.collect(1, 1)
    return g.s.players[0].training[4] == 1 and g.s.players[0].parts[1] == 1 and !(can g.remote_department(0)) and !(can g.design(0)) and g.s.invariant()

fun test_weekly_score_multiplies_tested_designs() -> Bool:
    let s : State
    s.setup(0)
    s.players[0].garages[0] = 4
    s.players[0].garages[1] = 4
    s.players[0].upgraded[28] = true
    s.upgrades[24] = 0
    s.upgrades[25] = 1
    s.week_score()
    # Two City Cars, two global upgrades, one personal tested upgrade: 2*(2+1).
    return s.players[0].pp == 21 and s.week == 1 and s.players[1].pp == 15

fun test_sandra_penalty_minimum_and_tasks() -> Bool:
    let s : State
    s.setup(0)
    s.day = 2
    s.position[2] = 4
    s.players[0].bank = 2
    s.players[1].bank = 8
    s.sandra_work()
    return s.players[0].pp == 11 and s.players[1].pp == 14 and s.warehouse[2] == 1 and s.supply[2] == 8 and s.invariant()

fun test_sandra_training_avoids_evaluation() -> Bool:
    let s : State
    s.setup(0)
    s.day = 2
    s.position[2] = 0
    s.players[0].training[0] = 1
    s.sandra_work()
    return s.players[0].pp == 15 and s.players[1].pp == 9 and s.pace == 1

fun test_meeting_play_required_and_scoring() -> Bool:
    let g = work_fixture(0)
    g.s.phase = 6
    g.s.players[0].goals[0] = 30
    g.s.players[0].bank = 5
    if can g.meeting_pass():
        return false
    g.meeting_play(0, true)
    # Banked Shifts card: min(5,3)*2 = 6 PP.
    return g.s.players[0].pp == 21 and g.s.players[0].speech == 0 and g.s.played[0] and g.s.actor == 1 and !(can g.recycle(0, 3))

fun test_meeting_speech_counts_remaining_speech() -> Bool:
    let g = work_fixture(0)
    g.s.phase = 6
    g.s.players[0].speech = 3
    g.s.players[0].goals[0] = 31
    g.meeting_play(0, true)
    # The token just placed is no longer on the Player board: 2*3 = 6 PP.
    return g.s.players[0].pp == 21

fun test_meeting_pass_reentry_and_duplicate_prevention() -> Bool:
    let g = work_fixture(0)
    g.s.phase = 6
    g.s.players[0].speech = 2
    g.meeting_play(0, false)
    g.meeting_play(0, false)
    g.meeting_speak(0)
    g.meeting_pass()
    return !(can g.meeting_speak(0)) and (can g.meeting_speak(1)) and g.s.passes == 1

fun test_end_condition_and_final_scoring() -> Bool:
    let s : State
    s.setup(0)
    s.week = 3
    s.cycle = 1
    if s.ended():
        return false
    s.cycle = 2
    if !s.ended():
        return false
    s.players[0].bank = 2
    s.players[0].garages[0] = 0
    s.players[0].training[0] = 1
    s.players[0].trained_at[0] = 1
    s.players[0].upgraded[0] = true
    s.value[0] = 4
    s.final_score(0)
    # 15 + bank2 + speech1 + voucher1 + Concept6 + training5 + tested4 = 34.
    return s.players[0].pp == 34

fun test_final_goals_all_eleven() -> Bool:
    let s : State
    s.setup(0)
    let p = 0
    while p < 5:
        s.players[0].garages[p] = p
        s.players[0].training[p] = 5
        p = p + 1
    s.players[0].bank = 7
    s.players[0].books = 3
    p = 0
    while p < 35:
        if p % 7 < 6:
            s.players[0].upgraded[p] = true
        p = p + 1
    return s.final_quantity(0, 1, 0) and s.final_quantity(1, 0, 0) and s.final_quantity(2, 0, 0) and s.final_quantity(3, 1, 0) and s.final_quantity(4, 1, 0) and s.final_quantity(5, 2, 0) and s.final_quantity(6, 1, 0) and s.final_quantity(7, 1, 0) and s.final_quantity(8, 1, 0) and s.final_quantity(9, 1, 0) and s.final_quantity(10, 1, 0) and !s.final_quantity(10, 2, 0)

fun test_tiebreakers() -> Bool:
    let s : State
    s.setup(0)
    s.determine_winner()
    if s.winner != -1:
        return false
    s.players[1].garages[0] = 0
    s.determine_winner()
    if s.winner != 1:
        return false
    s.players[0].garages[0] = 0
    s.players[0].upgraded[0] = true
    s.determine_winner()
    return s.winner == 0

fun test_reproducible_complete_game() -> Bool:
    let g = idle_playthrough()
    return g.is_done() and g.s.day == 47 and g.s.week == 3 and g.s.cycle == 2 and g.s.players[0].pp == -259 and g.s.players[1].pp == -258 and g.s.invariant() and !(can g.end_turn()) and !(can g.final_finish())

fun test_setup_many_seeds_and_goal_constraints() -> Bool:
    let seed = 1
    while seed <= 50:
        let s : State
        s.setup(seed)
        if !s.invariant():
            return false
        let i = 0
        while i < 3:
            if s.data.factory[s.factory_ids[i * 2]] >= s.data.factory[s.factory_ids[i * 2 + 1]]:
                return false
            i = i + 1
        seed = seed + 1
    return true

fun test_meeting_replenishment_order() -> Bool:
    let g = work_fixture(0)
    g.s.phase = 6
    g.meeting_play(0, false)
    g.meeting_play(0, false)
    g.meeting_pass()
    g.meeting_pass()
    g.meeting_exchange(0)
    g.meeting_exchange(0)
    g.meeting_next(1)
    if g.s.players[0].goals[0] != -1:
        return false
    g.meeting_next(1)
    # Deck starts at 10: public 10,11 first; private 12,13 and 14,15 next.
    return g.s.meeting_cards[2] == 10 and g.s.meeting_cards[3] == 11 and g.s.players[0].goals[0] == 12 and g.s.players[1].goals[0] == 14 and g.s.cycle == 1 and g.s.invariant()

fun test_optional_generic_exchange() -> Bool:
    let g = work_fixture(0)
    g.s.phase = 9
    g.s.actor = 0
    g.s.players[0].generic = 2
    g.s.generic_supply = g.s.generic_supply - 2
    g.meeting_exchange(1)
    return g.s.players[0].speech == 2 and g.s.players[0].generic == 1 and g.s.invariant()

fun test_part_bonus_storage_and_supplies() -> Bool:
    let g = work_fixture(2)
    g.s.benefit(1, 2)
    g.reward_part(0)
    g.reward_part(3)
    return g.s.players[0].parts[0] == 1 and g.s.players[0].parts[3] == 1 and g.s.part_rewards == 0 and g.s.invariant()

fun test_locked_garage_and_distinct_bonus_choices() -> Bool:
    let g = work_fixture(0)
    g.s.track.add(0)
    g.s.car_supply[0] = g.s.car_supply[0] - 1
    if can g.claim(0, 0, 4):
        return false
    g.s.players[0].training[1] = 3
    g.claim(0, 0, 4)
    g.garage_bonus(0)
    if can g.garage_bonus(0):
        return false
    g.garage_bonus(1)
    return g.s.garage_choices == 0 and g.s.players[0].new_bank == 1 and g.s.players[0].speech == 2 and g.s.invariant()

fun test_final_goal_spending_is_optional_and_once() -> Bool:
    let g = work_fixture(0)
    g.s.phase = 8
    g.s.final_goal = 9
    g.final_achievement(2, false)
    # At most three certifications, Goal 9 achievement 2: 7 PP for one Speech.
    return g.s.players[0].pp == 22 and g.s.players[0].speech == 0 and !(can g.final_achievement(2, false)) and g.s.players[0].final_scored[2]
