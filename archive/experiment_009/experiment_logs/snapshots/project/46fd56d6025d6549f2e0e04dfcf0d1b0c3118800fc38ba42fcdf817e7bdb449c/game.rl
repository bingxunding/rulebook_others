# Kanban EV, standard red-stripe Sandra, two players.
# Sources: Rules = Kanban EV Rules v12 Preview (1).pdf;
# Reference = Kanban EV Reference Book v14 Preview (1).pdf.
# Departments: R&D 0, Assembly 1, Logistics 2, Design 3, Administration 4.
# Models in first-mentioned order (Rules p3): Concept, Sports, Truck, SUV, City.
# Parts in Rules p5 order: Motor, Autopilot, Battery, Body, Electronics, Drivetrain.

fun minimum(Int a, Int b) -> Int:
    if a < b:
        return a
    return b

cls Deck:
    Int[40] cards
    Int n
    fun init():
        self.n = 0
        let i = 0
        while i < 40:
            self.cards[i] = -1
            i = i + 1
    fun add(Int c):
        assert(self.n < 40, "Deck capacity")
        self.cards[self.n] = c
        self.n = self.n + 1
    fun take() -> Int:
        assert(self.n > 0, "Empty deck")
        let c = self.cards[0]
        let i = 1
        while i < self.n:
            self.cards[i - 1] = self.cards[i]
            i = i + 1
        self.n = self.n - 1
        self.cards[self.n] = -1
        return c
    fun remove_at(Int i) -> Int:
        let c = self.cards[i]
        while i + 1 < self.n:
            self.cards[i] = self.cards[i + 1]
            i = i + 1
        self.n = self.n - 1
        self.cards[self.n] = -1
        return c

# All individual component data, including all placeholders, are defined here.
cls Data:
    Int[72] kanban
    Int[20] award_kind
    Int[20] award_amount
    Int[12] factory
    Int[5] demand
    Int[32] subject
    Int[32] second
    Int[30] upgrade_kind
    Int[30] upgrade_amount
    Int track_half
    fun init():
        # PLACEHOLDER: Rules pp3,5,11: ten unseen Kanban cards, six symbols
        # each, d3; cycle Motor, Autopilot, Battery, Body, Electronics, Drivetrain.
        let i = 0
        while i < 72:
            self.kanban[i] = i % 6
            i = i + 1
        # Stated illustrated card, Rules p5: row-major symbols on vertical card.
        self.kanban[0] = 2
        self.kanban[1] = 2
        self.kanban[2] = 3
        self.kanban[3] = 5
        self.kanban[4] = 4
        self.kanban[5] = 1
        # Second illustrated card, Rules p3.
        self.kanban[6] = 2
        self.kanban[7] = 2
        self.kanban[8] = 1
        self.kanban[9] = 3
        self.kanban[10] = 5
        self.kanban[11] = 4
        # Benefit kinds: 0 PP, 1 Part, 2 Book, 3 Voucher, 4 Banked Shift, 5 Speech.
        # PLACEHOLDER: Rules pp3,9: Awards 1..19, d3, cycle these defined
        # immediate resource benefits in first-description order; amounts 1,2,3.
        i = 0
        while i < 20:
            self.award_kind[i] = (i + 5) % 6
            self.award_amount[i] = (i + 2) % 3 + 1
            i = i + 1
        self.award_kind[0] = 2
        self.award_amount[0] = 1
        # Factory groups: cars, upgrades, certifications; four physical tiles each.
        # PLACEHOLDER: Rules pp3,4,16: unseen thresholds, d3 numbers 1,2,3.
        i = 0
        while i < 12:
            self.factory[i] = i % 3 + 1
            i = i + 1
        # Stated icon counts, Rules pp3,4: Cars 4,2; Upgrades 2,1,3;
        # Certifications 5,3. Unknown fields cycle 1,2,3 skipping these.
        self.factory[0] = 4
        self.factory[1] = 2
        self.factory[2] = 1
        self.factory[3] = 0
        self.factory[4] = 2
        self.factory[5] = 1
        self.factory[6] = 3
        self.factory[7] = 0
        self.factory[8] = 5
        self.factory[9] = 3
        self.factory[10] = 1
        self.factory[11] = 2
        # PLACEHOLDER: Rules pp3,4,16, d6: fourth Cars threshold 2 -> 0,
        # fourth Upgrades threshold 1 -> 0. This keeps the most d3 values
        # while all pairs in a stack have a strictly lower/higher icon count.
        # PLACEHOLDER: Rules pp3,5,13: unseen Demand amounts, d3 1,2,3;
        # one tile per Model, preserving Concept=1, Truck=2, City=3 (pp5,13).
        self.demand[0] = 1
        self.demand[1] = 1
        self.demand[2] = 2
        self.demand[3] = 2
        self.demand[4] = 3
        i = 0
        while i < 32:
            self.subject[i] = -1
            self.second[i] = -1
            i = i + 1
        # PLACEHOLDER: Reference p8: identities within the described card groups,
        # d3 first-mentioned Model/Part/Department cycles, skipping shown entries;
        # d6 retains distinct identities within the five/six singular-type sets.
        self.subject[2] = 2
        self.subject[3] = 0
        self.subject[4] = 1
        self.subject[5] = 4
        self.subject[6] = 3
        self.subject[7] = 2
        self.subject[8] = 0
        self.subject[9] = 1
        self.subject[10] = 5
        self.subject[11] = 3
        self.subject[12] = 4
        self.subject[15] = 2
        self.second[15] = 4
        self.subject[16] = 0
        self.second[16] = 1
        self.subject[17] = 2
        self.second[17] = 3
        self.subject[18] = 0
        self.second[18] = 1
        self.subject[19] = 0
        self.second[19] = 1
        self.subject[20] = 2
        self.second[20] = 3
        self.subject[21] = 2
        self.subject[22] = 0
        self.subject[23] = 1
        self.subject[24] = 4
        self.subject[25] = 3
        # PLACEHOLDER: Reference p8, d6: card 6 Truck -> City, card 11
        # Battery -> Drivetrain, card 25 Logistics -> Administration. These
        # single replacements preserve the most d3 fields and keep each
        # specified singleton category present in its deck group.
        # R&D spaces in the illustration, Rules p4: top three bank/blank,
        # bottom PP/blank/Book. Six per Model, ordered top then bottom.
        i = 0
        while i < 30:
            self.upgrade_kind[i] = -1
            self.upgrade_amount[i] = 0
            let model = i / 6
            let slot = i % 6
            if slot < 3 and slot < 3 - (model + 1) / 2:
                self.upgrade_kind[i] = 4
                self.upgrade_amount[i] = 1
            if slot == 3 and model < 4:
                self.upgrade_kind[i] = 0
                self.upgrade_amount[i] = 4 - model
            if slot == 4 and model < 2:
                self.upgrade_kind[i] = 0
                self.upgrade_amount[i] = 3 - model
            if slot == 5:
                self.upgrade_kind[i] = 2
                self.upgrade_amount[i] = 1
            i = i + 1
        # Models are reversed relative to the left-to-right upgrade illustration.
        i = 0
        while i < 12:
            let j = (4 - i / 6) * 6 + i % 6
            let k = self.upgrade_kind[i]
            let a = self.upgrade_amount[i]
            self.upgrade_kind[i] = self.upgrade_kind[j]
            self.upgrade_amount[i] = self.upgrade_amount[j]
            self.upgrade_kind[j] = k
            self.upgrade_amount[j] = a
            i = i + 1
        # ASSUMPTION: A1, Rules pp3,4,23: the reverse two-player overlay's
        # divisions are not shown. h2 reuses the illustrated overlay's circular
        # ten-space track, with the two striped spaces five steps apart.
        self.track_half = 5

cls Player:
    Int pp
    Int bank
    Int books
    Int vouchers
    Int new_bank
    Int new_books
    Int new_vouchers
    Int speech
    Int generic
    Int[6] parts
    Int[5] training
    Int[5] trained_at
    Int cert_slot
    Int[5] garages
    Int[5] garage_tiles
    Int[5] desk
    Bool[35] upgraded
    Bool double_used
    Int[3] goals
    Int[2] orders
    Bool[3] final_scored
    fun init():
        self.pp = 15
        self.bank = 0
        self.books = 0
        self.vouchers = 1
        self.new_bank = 0
        self.new_books = 0
        self.new_vouchers = 0
        self.speech = 1
        self.generic = 0
        self.cert_slot = -1
        self.double_used = false
        let i = 0
        while i < 6:
            self.parts[i] = 0
            i = i + 1
        i = 0
        while i < 5:
            self.training[i] = 0
            self.trained_at[i] = 0
            self.garages[i] = -1
            self.garage_tiles[i] = i
            self.desk[i] = -1
            i = i + 1
        i = 0
        while i < 35:
            self.upgraded[i] = false
            i = i + 1
        i = 0
        while i < 3:
            self.goals[i] = -1
            self.final_scored[i] = false
            i = i + 1
        self.orders[0] = -1
        self.orders[1] = -1
    fun certified(Int d) -> Bool:
        return self.training[d] >= 3
    fun certifications() -> Int:
        let n = 0
        let i = 0
        while i < 5:
            if self.certified(i):
                n = n + 1
            i = i + 1
        return n
    fun part_count() -> Int:
        let n = 0
        let i = 0
        while i < 6:
            n = n + self.parts[i]
            i = i + 1
        return n
    fun desk_count() -> Int:
        let n = 0
        let i = 0
        while i < 5:
            if self.desk[i] >= 0:
                n = n + 1
            i = i + 1
        return n
    fun cars(Int model) -> Int:
        let n = 0
        let i = 0
        while i < 5:
            if self.garages[i] >= 0 and (model == -1 or self.garages[i] == model):
                n = n + 1
            i = i + 1
        return n
    fun upgrades(Int part, Int model, Bool tested) -> Int:
        let n = 0
        let i = 0
        while i < 35:
            if self.upgraded[i] and (part == -1 or i % 7 == part) and (model == -1 or i / 7 == model):
                if !tested or self.cars(i / 7) > 0:
                    n = n + 1
            i = i + 1
        return n
    fun capacity(Int department) -> Int:
        if department == 2:
            return 6 + int(self.certified(2))
        return 4 + int(self.certified(department))

# All finite supplies are explicitly conserved; discarded cards remain in decks.
cls State:
    Data data
    Player[2] players
    Deck central
    Deck[2] office
    Deck performance
    Deck discarded
    Deck orders
    Deck demands
    Int[8] display
    Int[6] supply
    Int[6] warehouse
    Bool[6] recycling
    Int books_supply
    Int voucher_supply
    Int generic_supply
    Int[5] car_supply
    Int[13] conveyor
    Int[30] assembly
    Int[30] upgrades
    Int[6] value
    Bool[6] doubled
    Int[10] awards
    Bool[5] expert_speech
    Int[6] factory_ids
    Bool[6] factory_available
    Int[2] demand_ids
    Int[2] demand_left
    Int final_goal
    Int pace
    Int week
    Int cycle
    Bool meeting_pending
    Int day
    Int[3] position
    Int[3] order
    Int cursor
    Int actor
    Int phase
    Int shifts
    Int worked
    Int bank_available
    Int books_available
    Int vouchers_available
    Int remote
    Bool assembly_cleaned
    Bool order_used
    Bool voucher_used
    Int claimed
    Int claim_mask
    Int push_position
    Int push_car
    Int new_car_model
    Int certification
    Int award_department
    Int part_rewards
    Int garage_choices
    Int garage_choice_mask
    Int clock
    Int[6] meeting_cards
    Int[6] meeting_used
    Bool[12] spoken
    Bool[2] played
    Int passes
    Int refill_cursor
    Int winner
    Int random_state
    Bool shuffled
    fun init():
        self.data.init()
        self.players[0].init()
        self.players[1].init()
        self.central.init()
        self.office[0].init()
        self.office[1].init()
        self.performance.init()
        self.discarded.init()
        self.orders.init()
        self.demands.init()
        self.track.init()
        self.books_supply = 16
        self.voucher_supply = 9
        self.generic_supply = 12
        self.final_goal = 0
        self.pace = 0
        self.week = 0
        self.cycle = 0
        self.meeting_pending = false
        self.day = 1
        self.cursor = 0
        self.actor = 0
        self.phase = 0
        self.shifts = 0
        self.worked = 0
        self.bank_available = 0
        self.books_available = 0
        self.vouchers_available = 0
        self.remote = -1
        self.assembly_cleaned = false
        self.order_used = false
        self.voucher_used = false
        self.claimed = 0
        self.claim_mask = 0
        self.push_position = -1
        self.push_car = -1
        self.new_car_model = -1
        self.certification = -1
        self.award_department = -1
        self.part_rewards = 0
        self.garage_choices = 0
        self.garage_choice_mask = 0
        self.clock = 0
        self.passes = 0
        self.refill_cursor = 0
        self.winner = -1
        self.random_state = 0
        self.shuffled = false
        let i = 0
        while i < 8:
            self.display[i] = -1
            i = i + 1
        i = 0
        while i < 6:
            self.supply[i] = 10
            self.warehouse[i] = 0
            self.recycling[i] = false
            self.value[i] = 1
            self.doubled[i] = false
            self.factory_ids[i] = -1
            self.factory_available[i] = true
            self.meeting_cards[i] = -1
            self.meeting_used[i] = 0
            i = i + 1
        i = 0
        while i < 5:
            self.car_supply[i] = 6
            self.expert_speech[i] = true
            i = i + 1
        i = 0
        while i < 13:
            self.conveyor[i] = -1
            i = i + 1
        i = 0
        while i < 30:
            self.assembly[i] = -1
            self.upgrades[i] = -1
            i = i + 1
        i = 0
        while i < 10:
            self.awards[i] = -1
            i = i + 1
        i = 0
        while i < 12:
            self.spoken[i] = false
            i = i + 1
        i = 0
        while i < 3:
            self.position[i] = -1
            self.order[i] = i
            i = i + 1
        self.position[2] = 10
        self.played[0] = false
        self.played[1] = false
        self.demand_ids[0] = -1
        self.demand_ids[1] = -1
        self.demand_left[0] = 0
        self.demand_left[1] = 0

    # ASSUMPTION: A2, Rules pp4-7: randomness is exposed as a setup seed;
    # zero denotes the unshuffled permutation, others shuffle every setup deck.
    # h3 adds no extra player powers or game effects. LCG arithmetic stays bounded.
    fun random(Int n) -> Int:
        self.random_state = (self.random_state * 25173 + 13849) % 65521
        return self.random_state % n
    fun shuffle(Deck deck):
        if !self.shuffled:
            return
        let i = deck.n - 1
        while i > 0:
            let j = self.random(i + 1)
            let c = deck.cards[i]
            deck.cards[i] = deck.cards[j]
            deck.cards[j] = c
            i = i - 1
    fun get_goal() -> Int:
        # ASSUMPTION: A3, Rules p21: exhausted Performance deck reuses discarded
        # cards, h2 following Demand replacement's shuffle-and-reuse (p13).
        if self.performance.n == 0:
            while self.discarded.n > 0:
                self.performance.add(self.discarded.take())
            self.shuffle(self.performance)
        return self.performance.take()
    fun setup(Int seed):
        self.random_state = seed % 65521
        self.shuffled = seed != 0
        let deck : Deck
        let i = 0
        while i < 35:
            deck.add(i)
            i = i + 1
        self.shuffle(deck)
        i = 0
        while i < 8:
            self.display[i] = deck.take()
            i = i + 1
        i = 0
        while i < 9:
            self.central.add(deck.take())
            i = i + 1
        let row = 0
        while row < 2:
            i = 0
            while i < 9:
                self.office[row].add(deck.take())
                i = i + 1
            row = row + 1
        i = 0
        while i < 32:
            self.performance.add(i)
            i = i + 1
        self.shuffle(self.performance)
        i = 0
        while i < 4:
            self.meeting_cards[i] = self.get_goal()
            i = i + 1
        i = 0
        while i < 12:
            self.orders.add(i)
            i = i + 1
        self.shuffle(self.orders)
        let card = self.orders.take()
        i = 0
        while i < 6:
            let part = self.data.kanban[card * 6 + i]
            self.supply[part] = self.supply[part] - 1
            self.warehouse[part] = self.warehouse[part] + 1
            i = i + 1
        self.orders.add(card)
        i = 0
        while i < 5:
            self.demands.add(i)
            self.conveyor[i] = self.row_model(i)
            self.conveyor[5 + i] = self.row_model(i)
            i = i + 1
        self.shuffle(self.demands)
        i = 0
        while i < 2:
            self.demand_ids[i] = self.demands.take()
            self.demand_left[i] = self.data.demand[self.demand_ids[i]]
            self.generic_supply = self.generic_supply - self.demand_left[i]
            i = i + 1
        i = 0
        while i < 20:
            deck.add(i)
            i = i + 1
        self.shuffle(deck)
        i = 0
        while i < 10:
            self.awards[i] = deck.take()
            i = i + 1
        let group = 0
        while group < 3:
            let choice : Deck
            i = 0
            while i < 4:
                choice.add(group * 4 + i)
                i = i + 1
            self.shuffle(choice)
            self.factory_ids[group * 2] = choice.take()
            self.factory_ids[group * 2 + 1] = choice.take()
            if self.data.factory[self.factory_ids[group * 2]] > self.data.factory[self.factory_ids[group * 2 + 1]]:
                let t = self.factory_ids[group * 2]
                self.factory_ids[group * 2] = self.factory_ids[group * 2 + 1]
                self.factory_ids[group * 2 + 1] = t
            group = group + 1
        self.final_goal = 0
        if self.shuffled:
            self.final_goal = self.random(11)
        # Three distinct Recycling Parts. No arbitrary component data involved.
        let parts : Deck
        i = 0
        while i < 6:
            parts.add(i)
            i = i + 1
        self.shuffle(parts)
        i = 0
        while i < 3:
            let part = parts.take()
            self.recycling[part] = true
            self.supply[part] = self.supply[part] - 1
            i = i + 1
        i = 0
        while i < 2:
            let j = 0
            while j < 3:
                self.players[i].goals[j] = self.get_goal()
                j = j + 1
            self.players[i].orders[0] = self.orders.take()
            self.players[i].orders[1] = self.orders.take()
            i = i + 1
        if self.shuffled:
            self.actor = self.random(2)
        # ASSUMPTION: A8, Rules pp4,7,16: a zero-threshold placeholder Goal
        # is already met at setup. h2 resolves simultaneous eligibility in
        # start-player order, reusing New Employee Orientation priority.
        self.factory_check()
        self.actor = 1 - self.actor
        self.factory_check()
        self.actor = 1 - self.actor
        self.phase = 1

    fun row_model(Int row) -> Int:
        if row == 0:
            return 0
        if row == 1:
            return 3
        if row == 2:
            return 4
        if row == 3:
            return 2
        return 1
    fun model_row(Int model) -> Int:
        if model == 0:
            return 0
        if model == 1:
            return 4
        if model == 2:
            return 3
        if model == 3:
            return 1
        return 2
    fun part_capacity() -> Int:
        return self.players[self.actor].capacity(2)
    fun add_speech(Int p):
        if self.players[p].speech < self.players[p].capacity(4):
            self.players[p].speech = self.players[p].speech + 1
            self.generic_supply = self.generic_supply + 1
        else:
            self.players[p].generic = self.players[p].generic + 1
    fun benefit(Int kind, Int amount):
        ref p = self.players[self.actor]
        if kind == 0:
            p.pp = p.pp + amount
        if kind == 1:
            self.part_rewards = self.part_rewards + minimum(amount, self.part_capacity() - p.part_count() - self.part_rewards)
        if kind == 2:
            let n = minimum(amount, self.books_supply)
            self.books_supply = self.books_supply - n
            p.new_books = p.new_books + n
        if kind == 3:
            let n = minimum(amount, self.voucher_supply)
            self.voucher_supply = self.voucher_supply - n
            p.new_vouchers = p.new_vouchers + n
        if kind == 4:
            let n = minimum(amount, 10 - p.bank - p.new_bank)
            p.new_bank = p.new_bank + n
        if kind == 5:
            let n = minimum(amount, self.generic_supply)
            self.generic_supply = self.generic_supply - n
            while n > 0:
                self.add_speech(self.actor)
                n = n - 1
    fun collect_new():
        ref p = self.players[self.actor]
        p.bank = p.bank + p.new_bank
        p.books = p.books + p.new_books
        p.vouchers = p.vouchers + p.new_vouchers
        p.new_bank = 0
        p.new_books = 0
        p.new_vouchers = 0
    fun cert_benefit(Int level, Int slot):
        # Printed track, Rules pp4,7,8. Slots numbered left to right.
        if level == 0:
            if slot == 0:
                self.benefit(4, 1)
            if slot == 1:
                self.benefit(2, 1)
            if slot == 2:
                self.benefit(3, 1)
        if level == 1 or level == 3:
            if slot == 0:
                self.benefit(0, level + 2)
            if slot == 1:
                self.benefit(4, level)
            if slot == 2:
                self.benefit(2, 1)
            if slot == 3:
                self.benefit(3, (level + 1) / 2)
        if level == 2 or level == 4:
            self.benefit(5, 1)
            if slot == 0:
                self.benefit(0, 2)
            if slot == 1:
                self.benefit(4, 1)
            if slot == 2:
                self.benefit(0, 1)
        if level == 5 and slot < 3:
            self.benefit(0, 5 - 2 * slot)
    fun cert_slot_legal(Int slot, Int level) -> Bool:
        if slot < 0 or slot >= 4:
            return false
        return self.players[1 - self.actor].cert_slot != level * 4 + slot
    fun factory_check():
        let i = 0
        while i < 6:
            if self.factory_available[i]:
                let n = self.players[self.actor].cars(-1)
                if i / 2 == 1:
                    n = self.players[self.actor].upgrades(-1, -1, false)
                if i / 2 == 2:
                    n = self.players[self.actor].certifications()
                if n >= self.data.factory[self.factory_ids[i]]:
                    self.factory_available[i] = false
                    self.add_speech(self.actor)
            i = i + 1
    fun train(Int d):
        ref p = self.players[self.actor]
        p.training[d] = p.training[d] + 1
        self.clock = self.clock + 1
        p.trained_at[d] = self.clock
        if p.training[d] == 3:
            self.certification = d
        if p.training[d] == 5:
            if self.expert_speech[d]:
                self.expert_speech[d] = false
                self.add_speech(self.actor)
            if self.awards[d * 2] >= 0 or self.awards[d * 2 + 1] >= 0:
                self.award_department = d
    fun take_design(Int source) -> Int:
        if source < 8:
            let c = self.display[source]
            self.display[source] = -1
            return c
        if source == 8:
            return self.central.take()
        let c = self.office[source - 9].take()
        if self.office[source - 9].n == 0 and self.central.n > 0:
            self.office[source - 9].add(self.central.take())
        return c
    fun design_present(Int source) -> Bool:
        if source < 0 or source > 10:
            return false
        if source < 8:
            return self.display[source] >= 0
        if source == 8:
            return self.central.n > 0
        return self.office[source - 9].n > 0
    fun refill_design():
        let row = 0
        while row < 2:
            let target = row * 4 + 3
            let i = target
            while i >= row * 4:
                if self.display[i] >= 0:
                    let c = self.display[i]
                    self.display[i] = -1
                    self.display[target] = c
                    target = target - 1
                i = i - 1
            while target >= row * 4:
                if self.office[row].n > 0:
                    self.display[target] = self.office[row].take()
                else if self.central.n > 0:
                    self.display[target] = self.central.take()
                target = target - 1
            row = row + 1
    fun insert_desk(Int card):
        let i = 0
        while self.players[self.actor].desk[i] >= 0:
            i = i + 1
        self.players[self.actor].desk[i] = card
    fun available_position(Int pos) -> Bool:
        let i = 0
        while i < 3:
            if self.position[i] == pos:
                return false
            i = i + 1
        return true
    fun sorted_order():
        self.order[0] = 0
        self.order[1] = 1
        self.order[2] = 2
        let i = 0
        while i < 3:
            let j = i + 1
            while j < 3:
                if self.position[self.order[j]] < self.position[self.order[i]]:
                    let t = self.order[i]
                    self.order[i] = self.order[j]
                    self.order[j] = t
                j = j + 1
            i = i + 1
    fun sandra_select():
        let d = self.position[2] / 2 + 1
        if d >= 5:
            d = 0
        while d < 4 and !self.available_position(d * 2) and !self.available_position(d * 2 + 1):
            d = d + 1
        if d == 4:
            self.position[2] = 10
        else if self.available_position(d * 2):
            self.position[2] = d * 2
        else:
            self.position[2] = d * 2 + 1
    fun clean_assembly():
        let m = 0
        while m < 5:
            let count = 0
            let i = 0
            while i < 6:
                if self.assembly[m * 6 + i] >= 0:
                    count = count + 1
                i = i + 1
            # 4 Concept, 4 Sports, 3 Truck, 3 SUV, 3 City; Rules pp5,12 figures.
            if count == self.assembly_capacity(m):
                i = 0
                while i < 6:
                    let part = self.assembly[m * 6 + i]
                    if part >= 0:
                        self.supply[part] = self.supply[part] + 1
                        self.assembly[m * 6 + i] = -1
                    i = i + 1
            m = m + 1
        self.assembly_cleaned = true
    fun assembly_capacity(Int m) -> Int:
        if m <= 1:
            return 4
        return 3
    fun working_in(Int department) -> Bool:
        let d = self.position[self.actor] / 2
        return d == department or (d == 4 and self.remote == department)
    fun ready() -> Bool:
        return self.phase == 5 and self.certification == -1 and self.award_department == -1 and self.part_rewards == 0 and self.garage_choices == 0 and self.push_car == -1
    fun cost(Int amount):
        self.shifts = self.shifts - amount
        self.worked = self.worked + amount
    fun usable_part(Int part, Bool voucher) -> Bool:
        if part < 0 or part >= 6:
            return false
        if voucher:
            return self.vouchers_available > 0 and self.supply[part] > 0
        return self.players[self.actor].parts[part] > 0
    fun spend_part(Int part, Bool voucher):
        if voucher:
            self.players[self.actor].vouchers = self.players[self.actor].vouchers - 1
            self.vouchers_available = self.vouchers_available - 1
            self.voucher_supply = self.voucher_supply + 1
            self.supply[part] = self.supply[part] - 1
        else:
            self.players[self.actor].parts[part] = self.players[self.actor].parts[part] - 1
    fun provide_legal(Int m, Int part) -> Bool:
        if m < 0 or m >= 5 or part < 0 or part >= 6:
            return false
        let i = 0
        let count = 0
        let missing_upgrade = false
        let chosen_upgrade = false
        while i < 6:
            if self.assembly[m * 6 + i] == part:
                return false
            if self.assembly[m * 6 + i] >= 0:
                count = count + 1
            let up = self.upgrades[m * 6 + i]
            if up == part:
                chosen_upgrade = true
            if up >= 0:
                let present = false
                let j = 0
                while j < 6:
                    if self.assembly[m * 6 + j] == up:
                        present = true
                    j = j + 1
                if !present:
                    missing_upgrade = true
            i = i + 1
        return count < self.assembly_capacity(m) and (!missing_upgrade or chosen_upgrade)
    # Directed assembly paths traced from the figures on Rules pp5,12,13.
    # Starts 0..4; first yellow plates 5..9; left plates 10..12.
    fun next_position(Int pos, Int choice) -> Int:
        if pos < 5:
            return pos + 5
        if pos == 5:
            return 6
        if pos == 9:
            return 8
        if pos == 6:
            if choice == 0:
                return 10
            return 7
        if pos == 8:
            if choice == 0:
                return 12
            return 7
        if pos == 7:
            return 11
        if pos == 11:
            if choice == 1:
                return 10
            if choice == 2:
                return 12
            return 14
        if pos == 10:
            return 13
        return 15
    fun route_legal(Int choice) -> Bool:
        if choice < 0 or choice > 2:
            return false
        if self.push_position == 11:
            return true
        if self.push_position == 6 or self.push_position == 8:
            return choice <= 1
        return choice == 0
    fun deliver(Int model, Int pp):
        self.players[self.actor].pp = self.players[self.actor].pp + pp
        let i = 0
        while i < 2:
            if self.demand_ids[i] == model and self.demand_left[i] > 0:
                self.demand_left[i] = self.demand_left[i] - 1
                self.add_speech(self.actor)
            i = i + 1
        # Test track uses separate queue slots in a Deck; its size cannot exceed 4.
        if self.track.n == 4:
            let c = self.track.take()
            self.car_supply[c] = self.car_supply[c] + 1
        self.track.add(model)
    Deck track
    fun push(Int choice):
        let dest = self.next_position(self.push_position, choice)
        if dest >= 13:
            let pp = 1
            if dest == 14:
                pp = 2
            self.deliver(self.push_car, pp)
            self.push_car = -1
        else:
            let displaced = self.conveyor[dest]
            self.conveyor[dest] = self.push_car
            self.push_car = displaced
            self.push_position = dest
        if self.push_car == -1:
            let m = self.new_car_model
            let row = self.model_row(m)
            if self.car_supply[m] > 0:
                self.conveyor[row] = m
                self.car_supply[m] = self.car_supply[m] - 1
            self.new_car_model = -1
            self.push_position = -1
    fun advance_pace(Int n):
        while n > 0:
            self.pace = (self.pace + 1) % (self.data.track_half * 2)
            if self.pace % self.data.track_half == 0:
                self.meeting_pending = true
            n = n - 1
    fun week_score():
        let p = 0
        while p < 2:
            let m = 0
            while m < 5:
                let n = 0
                let i = 0
                while i < 6:
                    if self.upgrades[m * 6 + i] >= 0:
                        n = n + 1
                    i = i + 1
                self.players[p].pp = self.players[p].pp + self.players[p].cars(m) * (n + self.players[p].upgrades(-1, m, true))
                m = m + 1
            p = p + 1
        self.week = minimum(3, self.week + 1)
    fun sandra_work():
        if self.day == 1:
            return
        let d = self.position[2] / 2
        if d >= 4:
            d = 4
        let lowest = minimum(self.players[0].training[d], self.players[1].training[d])
        let i = 0
        while i < 2:
            if self.players[i].training[d] == lowest:
                let n = self.players[i].upgrades(-1, -1, false)
                if d == 1:
                    n = self.players[i].cars(-1)
                if d == 2:
                    n = self.players[i].part_count()
                if d == 3:
                    n = self.players[i].desk_count()
                if d == 4:
                    n = self.players[i].certifications()
                if n <= 2:
                    let penalty = 1
                    if self.players[i].bank < 5:
                        penalty = penalty + 5 - self.players[i].bank
                    self.players[i].pp = self.players[i].pp - penalty
            i = i + 1
        if d == 0:
            self.advance_pace(1)
        if d == 1:
            i = 0
            while i < 30:
                let part = self.assembly[i]
                if part >= 0:
                    self.supply[part] = self.supply[part] + 1
                    self.assembly[i] = -1
                i = i + 1
        if d == 2:
            i = 0
            while i < 6:
                if self.warehouse[i] > 1:
                    self.supply[i] = self.supply[i] + self.warehouse[i] - 1
                    self.warehouse[i] = 1
                i = i + 1
        if d == 3:
            let removed : Deck
            i = 0
            while i < 8:
                if self.display[i] >= 0:
                    removed.add(self.display[i])
                    self.display[i] = -1
                i = i + 1
            self.shuffle(removed)
            while removed.n > 0:
                self.central.add(removed.take())
            self.refill_design()
        if d == 4:
            self.week_score()
    fun begin_work():
        self.sorted_order()
        self.cursor = 0
        self.phase = 4
    fun proceed_work():
        while self.cursor < 3 and self.order[self.cursor] == 2:
            self.sandra_work()
            self.cursor = self.cursor + 1
        if self.cursor == 3:
            self.end_day()
            return
        self.actor = self.order[self.cursor]
        self.phase = 5
        self.shifts = 2 + self.position[self.actor] % 2
        if self.position[self.actor] / 2 == 4:
            self.shifts = self.shifts - 1
        self.worked = 0
        self.bank_available = self.players[self.actor].bank
        self.books_available = self.players[self.actor].books
        self.vouchers_available = self.players[self.actor].vouchers
        self.remote = -1
        self.order_used = false
        self.voucher_used = false
        self.claimed = 0
        self.claim_mask = 0
        self.assembly_cleaned = false
        if self.position[self.actor] / 2 == 1:
            self.clean_assembly()
    fun end_work():
        self.refill_design()
        self.advance_pace(self.claimed)
        self.claimed = 0
        let empty : Deck
        let i = 0
        while i < 2:
            if self.demand_left[i] == 0:
                empty.add(self.demand_ids[i])
                self.demand_ids[i] = self.demands.take()
                self.demand_left[i] = minimum(self.data.demand[self.demand_ids[i]], self.generic_supply)
                self.generic_supply = self.generic_supply - self.demand_left[i]
            i = i + 1
        if empty.n > 0:
            while empty.n > 0:
                self.demands.add(empty.take())
            self.shuffle(self.demands)
        self.collect_new()
        self.cursor = self.cursor + 1
        self.phase = 4
    fun cert_first() -> Int:
        if self.players[0].cert_slot > self.players[1].cert_slot:
            return 0
        return 1
    fun ended() -> Bool:
        return (self.week >= 2 and self.cycle >= 3) or (self.week >= 3 and self.cycle >= 2)
    fun end_day():
        if self.meeting_pending:
            self.actor = self.cert_first()
            self.played[0] = false
            self.played[1] = false
            self.passes = 0
            self.phase = 6
        else if self.ended():
            self.actor = 0
            self.phase = 8
        else:
            self.day = self.day + 1
            self.sorted_order()
            self.cursor = 0
            self.phase = 3
    fun meeting_quantity(Int card, Int p) -> Int:
        ref player = self.players[p]
        if card == 0:
            return player.cars(-1)
        if card == 1:
            let n = 0
            let i = 0
            while i < 5:
                if player.cars(i) > 0:
                    n = n + 1
                i = i + 1
            return n
        if card >= 2 and card <= 6:
            return player.cars(self.data.subject[card])
        if card >= 7 and card <= 12:
            return player.upgrades(self.data.subject[card], -1, false)
        if card == 13:
            return player.upgrades(-1, -1, false)
        if card == 14:
            return player.upgrades(-1, -1, true)
        if card >= 15 and card <= 17:
            return player.parts[self.data.subject[card]] + player.parts[self.data.second[card]]
        if card >= 18 and card <= 20:
            return int(player.garages[self.data.subject[card]] >= 0) + int(player.garages[self.data.second[card]] >= 0)
        if card >= 21 and card <= 25:
            return int(player.certified(self.data.subject[card]))
        if card == 26:
            return player.desk_count()
        if card == 27:
            return player.books
        if card == 28:
            return player.certifications()
        if card == 29:
            return player.vouchers
        if card == 30:
            return player.bank
        return player.speech
    fun meeting_max(Int card) -> Int:
        if card >= 21 and card <= 25:
            return 1
        if (card >= 2 and card <= 12) or card == 14 or (card >= 18 and card <= 20):
            return 2
        return 3
    fun meeting_pp(Int card) -> Int:
        if card == 1 or card == 28 or card == 31:
            return 3
        if (card >= 2 and card <= 12) or card == 14 or (card >= 18 and card <= 25):
            return 4
        return 2
    fun may_speak(Int slot) -> Bool:
        if slot < 0 or slot >= 6 or self.meeting_cards[slot] < 0:
            return false
        if self.spoken[self.actor * 6 + slot] or self.players[self.actor].speech == 0:
            return false
        # Every illustrated card has 4 speech spaces; 3,2,1,1 / 2,1,1,1 /
        # 1,1,1,1 respectively. Reference p8 and Rules p20.
        return self.meeting_used[slot] < 4
    fun speak(Int slot):
        let card = self.meeting_cards[slot]
        let mult = self.meeting_max(card) - self.meeting_used[slot]
        if mult < 1:
            mult = 1
        self.players[self.actor].speech = self.players[self.actor].speech - 1
        self.spoken[self.actor * 6 + slot] = true
        self.meeting_used[slot] = self.meeting_used[slot] + 1
        self.players[self.actor].pp = self.players[self.actor].pp + self.meeting_pp(card) * minimum(mult, self.meeting_quantity(card, self.actor))
    fun finish_meeting():
        let i = 0
        while i < 6:
            if self.meeting_cards[i] >= 0:
                self.discarded.add(self.meeting_cards[i])
            self.meeting_cards[i] = -1
            self.meeting_used[i] = 0
            self.spoken[i] = false
            self.spoken[i + 6] = false
            i = i + 1
        self.actor = self.cert_first()
        self.refill_cursor = 0
        self.phase = 9
    fun final_quantity(Int goal, Int achievement, Int p) -> Bool:
        ref q = self.players[p]
        let nc = q.certifications()
        let nu = q.upgrades(-1, -1, false)
        let diff = 0
        let maxcars = 0
        let maxparts = 0
        let diffparts = 0
        let testedparts = 0
        let experts = 0
        let i = 0
        while i < 6:
            if i < 5:
                if q.cars(i) > 0:
                    diff = diff + 1
                if q.cars(i) > maxcars:
                    maxcars = q.cars(i)
                if q.training[i] == 5:
                    experts = experts + 1
            let n = q.upgrades(i, -1, false)
            if n > 0:
                diffparts = diffparts + 1
            if q.upgrades(i, -1, true) > 0:
                testedparts = testedparts + 1
            if n > maxparts:
                maxparts = n
            i = i + 1
        if goal == 0:
            if achievement == 0:
                return maxcars >= 3
            if achievement == 1:
                return diffparts >= 3
            return nc == 5
        if goal == 1:
            if achievement == 0:
                return q.cars(-1) == 5
            if achievement == 1:
                return nu >= 4
            return nc >= 4
        if goal == 2:
            if achievement == 0:
                return diff >= 4
            if achievement == 1:
                return maxparts >= 3
            return q.certified(2) and q.certified(1)
        if goal == 3:
            if achievement == 0:
                return q.cars(1) >= 2
            if achievement == 1:
                return nu >= 5
            return q.certified(4)
        if goal == 4:
            if achievement == 0:
                return q.cars(0) >= 2
            if achievement == 1:
                return q.upgrades(3, -1, false) >= 2
            return q.certified(0) and q.certified(3)
        if goal == 5:
            if achievement == 0:
                return q.bank >= 7
            if achievement == 1:
                return q.books >= 3
            return experts >= 2
        if goal == 6:
            if achievement == 0:
                return q.cars(4) >= 2
            if achievement == 1:
                return q.upgrades(2, -1, false) >= 2
            return q.certified(0) and q.certified(1)
        if goal == 7:
            if achievement == 0:
                return q.cars(3) >= 2
            if achievement == 1:
                return q.upgrades(5, -1, false) >= 2
            return q.certified(2) and q.certified(3)
        if goal == 8:
            if achievement == 0:
                return q.cars(2) >= 2
            if achievement == 1:
                return q.upgrades(4, -1, false) >= 2
            return q.certified(1) and q.certified(3)
        if goal == 9:
            if achievement == 0:
                return maxcars >= 3
            if achievement == 1:
                return q.upgrades(-1, -1, true) >= 5
            return nc <= 3
        if achievement == 0:
            return diff == 5
        if achievement == 1:
            return testedparts >= 5
        return experts <= 1
    fun final_pp(Int goal, Int achievement) -> Int:
        if goal == 0:
            if achievement == 0:
                return 7
            if achievement == 1:
                return 6
            return 8
        if goal == 1:
            if achievement == 0:
                return 8
            if achievement == 1:
                return 6
            return 7
        if goal == 2:
            return 8 - achievement
        if goal == 3:
            if achievement == 0:
                return 7
            if achievement == 1:
                return 8
            return 6
        if goal == 5:
            if achievement == 0:
                return 6
            if achievement == 1:
                return 8
            return 7
        if goal == 9:
            return 7
        if goal == 10:
            return 8
        return 8 - achievement
    fun final_score(Int p):
        ref q = self.players[p]
        q.pp = q.pp + q.bank + q.speech + q.generic + q.books + q.vouchers
        let i = 0
        while i < 5:
            if q.garages[i] >= 0:
                q.pp = q.pp + 6 - q.garages[i]
            if q.training[i] > 0:
                let other = 1 - p
                if q.training[i] > self.players[other].training[i] or (q.training[i] == self.players[other].training[i] and q.trained_at[i] > self.players[other].trained_at[i]):
                    q.pp = q.pp + 5
                else:
                    q.pp = q.pp + 3
            i = i + 1
        i = 0
        while i < 35:
            if q.upgraded[i] and q.cars(i / 7) > 0:
                q.pp = q.pp + self.value[i % 7]
            i = i + 1
    fun determine_winner():
        let a = self.players[0].pp
        let b = self.players[1].pp
        if a == b:
            a = self.players[0].cars(-1)
            b = self.players[1].cars(-1)
        if a == b:
            a = self.players[0].upgrades(-1, -1, true)
            b = self.players[1].upgrades(-1, -1, true)
        if a == b:
            a = self.players[0].bank
            b = self.players[1].bank
        self.winner = -1
        if a > b:
            self.winner = 0
        if b > a:
            self.winner = 1

    fun claim_cost(Int rank) -> Int:
        if rank == 0:
            return 1
        if rank == 3:
            return 3
        return 2
    fun queue_index(Int rank) -> Int:
        let i = 0
        let index = rank
        while i < rank:
            if (self.claim_mask & (1 << i)) != 0:
                index = index - 1
            i = i + 1
        return index

    fun invariant() -> Bool:
        if self.phase == 0:
            return true
        if self.track.n > 4 or self.generic_supply < 0 or self.books_supply < 0 or self.voucher_supply < 0:
            return false
        let totalbooks = self.books_supply
        let totalvouchers = self.voucher_supply
        let generic = self.generic_supply
        let i = 0
        while i < 2:
            ref p = self.players[i]
            if p.bank < 0 or p.bank + p.new_bank > 10 or p.speech < 0 or p.speech > p.capacity(4) or p.generic < 0:
                return false
            if p.part_count() > p.capacity(2) or p.desk_count() > p.capacity(3):
                return false
            totalbooks = totalbooks + p.books + p.new_books
            totalvouchers = totalvouchers + p.vouchers + p.new_vouchers
            generic = generic + p.generic
            i = i + 1
        if totalbooks != 16 or totalvouchers != 11:
            return false
        i = 0
        while i < 6:
            if self.factory_available[i]:
                generic = generic + 1
            i = i + 1
        i = 0
        while i < 5:
            if self.expert_speech[i]:
                generic = generic + 1
            i = i + 1
        generic = generic + self.demand_left[0] + self.demand_left[1]
        if generic != 23:
            return false
        let part = 0
        while part < 6:
            let n = self.supply[part] + self.warehouse[part] + int(self.recycling[part]) + self.players[0].parts[part] + self.players[1].parts[part]
            i = 0
            while i < 30:
                n = n + int(self.assembly[i] == part) + int(self.upgrades[i] == part)
                i = i + 1
            if n != 10 or self.supply[part] < 0 or self.warehouse[part] < 0:
                return false
            part = part + 1
        let m = 0
        while m < 5:
            let n = self.car_supply[m] + self.players[0].cars(m) + self.players[1].cars(m) + int(self.push_car == m)
            i = 0
            while i < 13:
                n = n + int(self.conveyor[i] == m)
                i = i + 1
            i = 0
            while i < self.track.n:
                n = n + int(self.track.cards[i] == m)
                i = i + 1
            if n != 8:
                return false
            m = m + 1
        return true

@classes
act play() -> Game:
    frm s : State
    while s.phase != 99:
        actions:
            act setup(Int seed) {s.phase == 0 and seed >= 0}
                s.setup(seed)
            act orientation_slot(Int slot) {s.phase == 1 and s.cert_slot_legal(slot, 0)}
                s.players[s.actor].cert_slot = slot
                s.cert_benefit(0, slot)
                s.collect_new()
                s.cursor = s.cursor + 1
                s.actor = 1 - s.actor
                if s.cursor == 2:
                    s.actor = s.cert_first()
                    s.cursor = 0
                    s.phase = 2
            act orientation_items(Int part, Int design) {
                s.phase == 2 and part >= 0 and part < 6 and s.warehouse[part] > 0 and s.design_present(design)
            }
                s.players[s.actor].parts[part] = s.players[s.actor].parts[part] + 1
                s.warehouse[part] = s.warehouse[part] - 1
                s.insert_desk(s.take_design(design))
                s.cursor = s.cursor + 1
                s.actor = 1 - s.actor
                if s.cursor == 2:
                    s.refill_design()
                    s.order[0] = s.cert_first()
                    s.order[1] = 1 - s.order[0]
                    s.order[2] = 2
                    s.cursor = 0
                    s.phase = 3
            act garage_order(Int a, Int b, Int c, Int d) {
                s.phase == 2 and a >= 0 and a < 4 and b >= 0 and b < 4 and c >= 0 and c < 4 and d >= 0 and d < 4 and a != b and a != c and a != d and b != c and b != d and c != d
            }
                s.players[s.actor].garage_tiles[0] = a
                s.players[s.actor].garage_tiles[1] = b
                s.players[s.actor].garage_tiles[2] = c
                s.players[s.actor].garage_tiles[3] = d
            act select(Int department, Int station) {
                s.phase == 3 and s.order[s.cursor] != 2 and department >= 0 and department < 5 and station >= 0 and station < 2 and (s.position[s.order[s.cursor]] < 0 or s.position[s.order[s.cursor]] / 2 != department) and (s.position[2] / 2 != department and !(department == 4 and s.position[2] == 10)) and s.available_position(department * 2 + station)
            }
                s.position[s.order[s.cursor]] = department * 2 + station
                s.cursor = s.cursor + 1
            act sandra_select() {s.phase == 3 and s.order[s.cursor] == 2}
                if s.day > 1:
                    s.sandra_select()
                s.cursor = s.cursor + 1
            act begin_turn() {s.phase == 4}
                s.proceed_work()
            act remote_department(Int department) {
                s.ready() and s.position[s.actor] / 2 == 4 and s.remote == -1 and department >= 0 and department < 4
            }
                s.remote = department
                if department == 1:
                    s.clean_assembly()
            act bank_shift() {s.ready() and s.bank_available > 0 and s.worked + s.shifts < 4}
                s.bank_available = s.bank_available - 1
                s.players[s.actor].bank = s.players[s.actor].bank - 1
                s.shifts = s.shifts + 1
            act train(Int department, Bool book) {
                s.ready() and department >= 0 and department < 5 and s.working_in(department) and s.players[s.actor].training[department] < 5 and ((book and s.books_available > 0) or (!book and s.shifts > 0))
            }
                if book:
                    s.players[s.actor].books = s.players[s.actor].books - 1
                    s.books_available = s.books_available - 1
                    s.books_supply = s.books_supply + 1
                else:
                    s.cost(1)
                s.train(department)
            act certify(Int slot) {s.phase == 5 and s.certification >= 0 and s.cert_slot_legal(slot, s.players[s.actor].certifications())}
                let level = s.players[s.actor].certifications()
                s.players[s.actor].cert_slot = level * 4 + slot
                s.cert_benefit(level, slot)
                s.certification = -1
                s.factory_check()
            act award(Int choice) {s.phase == 5 and s.award_department >= 0 and choice >= 0 and choice < 2 and s.awards[s.award_department * 2 + choice] >= 0}
                let index = s.award_department * 2 + choice
                let id = s.awards[index]
                s.awards[index] = -1
                s.award_department = -1
                s.benefit(s.data.award_kind[id], s.data.award_amount[id])
            # ASSUMPTION: A4, Rules pp4,9: benefits have finite supplies; take
            # as many as available, h3. Choice of Part follows Logistics storage.
            act reward_part(Int part) {s.phase == 5 and s.part_rewards > 0 and part >= 0 and part < 6 and s.supply[part] > 0}
                s.players[s.actor].parts[part] = s.players[s.actor].parts[part] + 1
                s.supply[part] = s.supply[part] - 1
                s.part_rewards = s.part_rewards - 1
            act no_part_available() {s.phase == 5 and s.part_rewards > 0 and s.supply[0] + s.supply[1] + s.supply[2] + s.supply[3] + s.supply[4] + s.supply[5] == 0}
                s.part_rewards = 0
            act recycle(Int give, Int take) {
                s.phase == 5 and give >= 0 and give < 6 and take >= 0 and take < 6 and !s.recycling[give] and s.recycling[take] and s.players[s.actor].parts[give] > 0
            }
                s.players[s.actor].parts[give] = s.players[s.actor].parts[give] - 1
                s.players[s.actor].parts[take] = s.players[s.actor].parts[take] + 1
                s.recycling[give] = true
                s.recycling[take] = false
            act design(Int source) {
                s.ready() and s.working_in(3) and s.shifts > 0 and s.design_present(source) and (source < 8 or s.players[s.actor].certified(3)) and s.players[s.actor].desk_count() < s.players[s.actor].capacity(3)
            }
                s.cost(1)
                s.insert_desk(s.take_design(source))
                if source < 8 and source % 4 == 2:
                    s.benefit(4, 1)
                if source < 8 and source % 4 == 3:
                    s.benefit(2, 1)
            act collect(Int part, Int amount) {
                s.ready() and s.working_in(2) and s.shifts > 0 and part >= 0 and part < 6 and amount > 0 and amount <= s.warehouse[part] and s.players[s.actor].part_count() + amount <= s.part_capacity()
            }
                s.cost(1)
                s.warehouse[part] = s.warehouse[part] - amount
                s.players[s.actor].parts[part] = s.players[s.actor].parts[part] + amount
            act kanban(Int hand, Bool four_above, Bool rotate) {
                s.ready() and s.working_in(2) and s.shifts > 0 and !s.order_used and hand >= 0 and hand < 2
            }
                s.cost(1)
                s.order_used = true
                s.benefit(4, 1)
                let card = s.players[s.actor].orders[hand]
                let boundary = 2
                if four_above:
                    boundary = 4
                let i = 0
                while i < 6:
                    let index = i
                    if rotate:
                        index = 5 - i
                    let part = s.data.kanban[card * 6 + index]
                    if ((i < boundary and part < 3) or (i >= boundary and part >= 3)) and s.supply[part] > 0:
                        s.supply[part] = s.supply[part] - 1
                        s.warehouse[part] = s.warehouse[part] + 1
                    i = i + 1
                s.orders.add(card)
                s.players[s.actor].orders[hand] = s.orders.take()
            act voucher() {
                s.ready() and s.working_in(2) and s.players[s.actor].certified(2) and s.shifts > 0 and !s.voucher_used and s.voucher_supply > 0
            }
                s.cost(1)
                s.voucher_used = true
                s.benefit(3, 1)
            act provide(Int model, Int part, Bool voucher) {
                s.ready() and s.working_in(1) and s.shifts > 0 and s.provide_legal(model, part) and s.usable_part(part, voucher)
            }
                s.cost(1)
                s.spend_part(part, voucher)
                let i = model * 6
                while s.assembly[i] >= 0:
                    i = i + 1
                s.assembly[i] = part
                let row = s.model_row(model)
                s.push_position = row
                s.push_car = s.conveyor[row]
                s.conveyor[row] = -1
                s.new_car_model = model
                # ASSUMPTION: A5, Rules p12: if the supply is depleted and the
                # starting conveyor is empty, providing a Part still resolves;
                # h3 it moves no Car and refills only if a Car is available.
                if s.push_car == -1:
                    if s.car_supply[model] > 0:
                        s.conveyor[row] = model
                        s.car_supply[model] = s.car_supply[model] - 1
                    s.new_car_model = -1
                    s.push_position = -1
            act route(Int choice) {s.phase == 5 and s.push_car >= 0 and s.route_legal(choice)}
                s.push(choice)
            act upgrade(Int desk, Int slot, Bool voucher, Bool double) {
                s.ready() and s.working_in(0) and s.shifts > 0 and desk >= 0 and desk < 5 and s.players[s.actor].desk[desk] >= 0 and s.players[s.actor].desk[desk] % 7 < 6 and slot >= 0 and slot < 6 and s.upgrades[(s.players[s.actor].desk[desk] / 7) * 6 + slot] == -1 and s.usable_part(s.players[s.actor].desk[desk] % 7, voucher) and (!double or (s.players[s.actor].certified(0) and !s.players[s.actor].double_used and !s.doubled[s.players[s.actor].desk[desk] % 7]))
            }
                s.cost(1)
                let id = s.players[s.actor].desk[desk]
                let part = id % 7
                let index = (id / 7) * 6 + slot
                s.spend_part(part, voucher)
                s.upgrades[index] = part
                s.benefit(s.data.upgrade_kind[index], s.data.upgrade_amount[index])
                s.value[part] = minimum(6, s.value[part] + 1 + int(double))
                if double:
                    s.doubled[part] = true
                    s.players[s.actor].double_used = true
                    s.players[s.actor].pp = s.players[s.actor].pp + s.value[part]
                s.players[s.actor].desk[desk] = -1
                s.players[s.actor].upgraded[id] = true
                s.players[s.actor].pp = s.players[s.actor].pp + 2
                s.factory_check()
            # Claims preserve the original queue ranks for the whole turn.
            # ASSUMPTION: A6, Rules p14: sequential selections are one Claim Cars
            # task; h3 removes gaps only at the end as explicitly instructed.
            act claim(Int rank, Int desk, Int garage) {
                s.ready() and s.working_in(0) and rank >= 0 and rank < s.track.n + s.claimed and (s.claim_mask & (1 << rank)) == 0 and s.claim_cost(rank) <= s.shifts and desk >= 0 and desk < 5 and s.players[s.actor].desk[desk] >= 0 and garage >= 0 and garage < s.players[s.actor].capacity(1) and s.players[s.actor].garages[garage] == -1 and s.players[s.actor].desk[desk] / 7 == s.track.cards[s.queue_index(rank)]
            }
                let index = s.queue_index(rank)
                let car = s.track.remove_at(index)
                s.cost(s.claim_cost(rank))
                s.claim_mask = s.claim_mask | (1 << rank)
                s.claimed = s.claimed + 1
                s.central.add(s.players[s.actor].desk[desk])
                s.players[s.actor].desk[desk] = -1
                s.players[s.actor].garages[garage] = car
                let bonus = s.players[s.actor].garage_tiles[garage]
                if bonus == 0:
                    s.benefit(5, 1)
                if bonus == 1:
                    s.benefit(2, 2)
                if bonus == 2:
                    s.benefit(3, 2)
                if bonus == 3:
                    s.benefit(4, 2)
                if bonus == 4:
                    s.garage_choices = 2
                    s.garage_choice_mask = 0
                s.factory_check()
            act garage_bonus(Int choice) {s.phase == 5 and s.garage_choices > 0 and choice >= 0 and choice < 4 and (s.garage_choice_mask & (1 << choice)) == 0}
                # Printed order: Speech, Bank, Voucher, Book (Rules p6).
                s.garage_choices = s.garage_choices - 1
                s.garage_choice_mask = s.garage_choice_mask | (1 << choice)
                if choice == 0:
                    s.benefit(5, 1)
                if choice == 1:
                    s.benefit(4, 1)
                if choice == 2:
                    s.benefit(3, 1)
                if choice == 3:
                    s.benefit(2, 1)
            # ASSUMPTION: A7, Rules p8: unused Shifts may be forfeited, h3;
            # this preserves a legal turn when supplies or training are exhausted.
            act end_turn() {s.ready()}
                s.end_work()
            act meeting_play(Int hand, Bool speech) {
                s.phase == 6 and !s.played[s.actor] and hand >= 0 and hand < 3 and s.players[s.actor].goals[hand] >= 0 and (!speech or s.players[s.actor].speech > 0)
            }
                let slot = 4 + s.actor
                s.meeting_cards[slot] = s.players[s.actor].goals[hand]
                s.players[s.actor].goals[hand] = -1
                s.played[s.actor] = true
                if speech:
                    s.speak(slot)
                s.passes = 0
                s.actor = 1 - s.actor
            act meeting_speak(Int slot) {s.phase == 6 and s.may_speak(slot)}
                s.speak(slot)
                s.passes = 0
                s.actor = 1 - s.actor
            act meeting_pass() {s.phase == 6 and s.played[s.actor]}
                s.passes = s.passes + 1
                s.actor = 1 - s.actor
                if s.passes == 2:
                    s.finish_meeting()
            act meeting_exchange(Int amount) {
                s.phase == 9 and amount >= 0 and amount <= s.players[s.actor].generic and amount + s.players[s.actor].speech <= s.players[s.actor].capacity(4)
            }
                s.players[s.actor].speech = s.players[s.actor].speech + amount
                s.players[s.actor].generic = s.players[s.actor].generic - amount
                s.generic_supply = s.generic_supply + amount
                s.refill_cursor = s.refill_cursor + 1
                s.actor = 1 - s.actor
                if s.refill_cursor == 2:
                    s.refill_cursor = 0
                    s.phase = 7
            act meeting_next(Int hand) {s.phase == 7 and hand >= 0 and hand < 3 and s.players[s.actor].goals[hand] >= 0}
                s.meeting_cards[s.refill_cursor] = s.players[s.actor].goals[hand]
                s.players[s.actor].goals[hand] = -1
                s.refill_cursor = s.refill_cursor + 1
                s.actor = 1 - s.actor
                if s.refill_cursor == 2:
                    # Rules p21 steps 4 and 5: first complete the four public
                    # Goals, then each employee draws two private Goals.
                    s.meeting_cards[2] = s.get_goal()
                    s.meeting_cards[3] = s.get_goal()
                    let p = s.cert_first()
                    let count = 0
                    while count < 2:
                        let i = 0
                        while i < 3:
                            if s.players[p].goals[i] == -1:
                                s.players[p].goals[i] = s.get_goal()
                            i = i + 1
                        p = 1 - p
                        count = count + 1
                    s.meeting_pending = false
                    s.cycle = minimum(3, s.cycle + 1)
                    s.end_day()
            act final_achievement(Int achievement, Bool generic) {
                s.phase == 8 and achievement >= 0 and achievement < 3 and !s.players[s.actor].final_scored[achievement] and s.final_quantity(s.final_goal, achievement, s.actor) and ((!generic and s.players[s.actor].speech > 0) or (generic and s.players[s.actor].generic > 0))
            }
                s.players[s.actor].final_scored[achievement] = true
                if generic:
                    s.players[s.actor].generic = s.players[s.actor].generic - 1
                    s.generic_supply = s.generic_supply + 1
                else:
                    s.players[s.actor].speech = s.players[s.actor].speech - 1
                s.players[s.actor].pp = s.players[s.actor].pp + s.final_pp(s.final_goal, achievement)
            act final_finish() {s.phase == 8}
                s.final_score(s.actor)
                s.actor = s.actor + 1
                if s.actor == 2:
                    s.determine_winner()
                    s.phase = 99
        if s.phase == 3 and s.cursor == 3:
            s.begin_work()
