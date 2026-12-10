import collections.vector

# Spirit Island, standard cooperative base game, two players.
# All page references below refer to Spirit Island CORE Rulebook.pdf.
# Identifiers: terrains Jungle=0 Mountain=1 Sands=2 Wetland=3;
# pieces Explorer=0 Town=1 City=2 Dahan=3 Presence=4.
# Effects: Damage=0 Destroy=1 Remove=2 Replace=3 Defend=4 Fear=5,
# RemoveBlight=6 Gather=7 Push=8 Add=9 Energy=10 GainPower=11,
# Repeat=12 MakeFast=13 Range=14 SkipRavage=15 SkipBuild=16,
# SkipExplore=17 SkipAll=18 DahanHealth=19 Reclaim=20.

fun minimum(Int a, Int b) -> Int:
    if a < b:
        return a
    return b

fun maximum(Int a, Int b) -> Int:
    if a > b:
        return a
    return b

cls Effect:
    Int kind
    Int amount
    Int pieces
    Int replacement
    Bool optional

    fun init():
        self.kind = 0
        self.amount = 0
        self.pieces = 7
        self.replacement = 0
        self.optional = false

fun effect(Int kind, Int amount, Int pieces) -> Effect:
    let e : Effect
    e.kind = kind
    e.amount = amount
    e.pieces = pieces
    return e

cls Power:
    Int cost
    Int speed
    Int range
    Int source
    Int target
    Int[8] elements
    Vector<Effect> effects

    fun init():
        self.effects.init()
        self.cost = 0
        self.speed = 0
        self.range = 0
        self.source = 0
        self.target = 0
        let i = 0
        while i < 8:
            self.elements[i] = 0
            i = i + 1

cls Panel:
    Int starting
    Int starting_terrain
    Int[14] energy
    Int[14] plays
    Int energy_size
    Int plays_size
    Int special
    Int innate_kind
    Int innate_amount
    Int innate_element
    Int innate_threshold
    Int innate_speed
    Int innate_range
    Int reclaim_index
    Int bonus_index
    Int bonus_element

    fun init():
        self.starting = 1
        self.starting_terrain = 0
        self.energy_size = 7
        self.plays_size = 7
        self.special = 0
        self.innate_kind = 0
        self.innate_amount = 1
        self.innate_element = 0
        self.innate_threshold = 1
        self.innate_speed = 0
        self.innate_range = 1
        self.reclaim_index = -1
        self.bonus_index = -1
        self.bonus_element = 0
        let i = 0
        while i < 14:
            self.energy[i] = 1
            self.plays[i] = 1
            i = i + 1

cls Board:
    Int[8] terrain
    Int[8] dahan
    Int[8] towns
    Int[8] cities
    Int[8] blight
    Bool[64] adjacent

    fun init():
        let i = 0
        while i < 8:
            self.terrain[i] = 0
            self.dahan[i] = 0
            self.towns[i] = 0
            self.cities[i] = 0
            self.blight[i] = 0
            i = i + 1
        i = 0
        while i < 64:
            self.adjacent[i] = false
            i = i + 1

    fun link(Int a, Int b):
        self.adjacent[a * 8 + b] = true
        self.adjacent[b * 8 + a] = true

cls Catalog:
    Power[90] powers
    Panel[8] panels
    Board[4] boards
    Int[15] invader_a
    Int[15] invader_b
    Int[45] fear_kind
    Int[45] fear_amount
    Bool[45] fear_each
    Int[2] healthy_blight
    Int[2] unhealthy_blight
    Int seam_a
    Int seam_b

    fun init():
        let initialize_index = 0
        while initialize_index < 90:
            self.powers[initialize_index].init()
            initialize_index = initialize_index + 1
        initialize_index = 0
        while initialize_index < 8:
            self.panels[initialize_index].init()
            initialize_index = initialize_index + 1
        initialize_index = 0
        while initialize_index < 4:
            self.boards[initialize_index].init()
            initialize_index = initialize_index + 1
        # PLACEHOLDER: pp.5,14,16-19; procedure d3. Unspecified card costs,
        # ranges, amounts: independent 1,2,3 cycles; speeds Fast,Slow cycle;
        # single elements Sun,Moon,Fire,Air,Water,Earth,Plant,Animal cycle.
        # Effect categories cycle in the order defined on pp.3-19, implemented
        # below: Damage, Destroy, Fear, Gather, Push, Defend, Remove, Replace,
        # RemoveBlight, Add Dahan, Energy, GainPower, Repeat, MakeFast,
        # Range, SkipBuild, SkipRavage, SkipAll, DahanHealth, Reclaim.
        let i = 0
        let missing_cost = 0
        let missing_range = 0
        let missing_speed = 0
        let missing_element = 0
        let missing_effect = 0
        let missing_source = 0
        let missing_land_target = 0
        let missing_spirit_target = 0
        while i < 90:
            let known_cost = i < 16 or i == 16 or i == 17 or i == 32 or i == 68
            if !known_cost:
                self.powers[i].cost = missing_cost % 3 + 1
                missing_cost = missing_cost + 1
            let known_range = i < 18 or i == 33 or i == 69 or i == 34 or i == 70
            if !known_range:
                self.powers[i].range = missing_range % 3 + 1
                missing_range = missing_range + 1
            let known_speed = i == 33 or i == 69 or i < 16 or i == 16 or i == 17 or i == 32 or i == 34 or i == 70 or i == 68
            if !known_speed:
                self.powers[i].speed = missing_speed % 2
                missing_speed = missing_speed + 1
            let known_elements = i < 16 or i == 16 or i == 17 or i == 32 or i == 68
            if !known_elements:
                self.powers[i].elements[missing_element % 8] = 1
                missing_element = missing_element + 1
            let category = missing_effect % 20
            let e = effect(0, missing_effect % 3 + 1, 7)
            if category == 1:
                e.kind = 1
            if category == 2:
                e.kind = 5
            if category == 3:
                e.kind = 7
                e.pieces = 8
            if category == 4:
                e.kind = 8
                e.pieces = 8
            if category == 5:
                e.kind = 4
            if category == 6:
                e.kind = 2
            if category == 7:
                e.kind = 3
                e.pieces = 1
                e.replacement = 3
            if category == 8:
                e.kind = 6
            if category == 9:
                e.kind = 9
                e.pieces = 3
            if category >= 10 and category <= 14:
                e.kind = category
            if category == 15:
                e.kind = 16
            if category == 16:
                e.kind = 15
            if category == 17:
                e.kind = 18
            if category == 18:
                e.kind = 19
            if category == 19:
                e.kind = 20
            if e.kind == 7 or e.kind == 8:
                e.optional = true
            let known_effect = i < 18 or i == 33 or i == 69 or i == 34 or i == 70
            if !known_effect:
                self.powers[i].effects.append(e)
                missing_effect = missing_effect + 1
            if !known_range:
                let spirit_target = e.kind >= 10 and e.kind <= 14 or e.kind == 20
                if spirit_target:
                    self.powers[i].target = 10 + missing_spirit_target % 2
                    missing_spirit_target = missing_spirit_target + 1
                else:
                    let target_kind = missing_land_target % 9
                    if target_kind == 1:
                        self.powers[i].target = 8
                    if target_kind >= 2:
                        self.powers[i].target = target_kind - 1
                    missing_land_target = missing_land_target + 1
            if !known_range:
                self.powers[i].source = missing_source % 3
                missing_source = missing_source + 1
            i = i + 1
        # PLACEHOLDER: pp.8,16,17,19 d3: six unidentified example deck
        # affiliations cycle Minor,Major,Unique,Minor,Major,Unique. They occupy
        # first unused slots: 33,69,16,34,70,17, in occurrence order.
        # Stated illustrated cards: p.16 Sap the Strength of Multitudes;
        # p.19 Call to Migrate; p.7 four exposed unique cards.
        self.powers[16].cost = 0
        self.powers[16].speed = 0
        self.powers[16].range = 1
        self.powers[16].effects.clear()
        self.powers[16].effects.append(effect(4, 5, 7))
        self.powers[16].elements[0] = 0
        self.powers[16].elements[4] = 1
        self.powers[16].elements[7] = 1
        self.powers[17].cost = 1
        self.powers[17].speed = 1
        self.powers[17].range = 1
        self.powers[17].effects.clear()
        let gather = effect(7, 3, 8)
        gather.optional = true
        self.powers[17].effects.append(gather)
        let push = effect(8, 3, 8)
        push.optional = true
        self.powers[17].effects.append(push)
        let j = 0
        while j < 8:
            self.powers[17].elements[j] = 0
            j = j + 1
        self.powers[17].elements[2] = 1
        self.powers[17].elements[3] = 1
        self.powers[17].elements[7] = 1
        self.powers[3].target = 0
        self.powers[7].target = 0
        self.powers[11].target = 0
        self.powers[15].target = 0
        self.powers[16].target = 0
        self.powers[17].target = 0
        # Shatter Homesteads, full text underneath the card-back image,
        # p.5: Slow, Sacred Site range 2, any land, 1 Fear, destroy 1 Town.
        self.powers[0].range = 2
        self.powers[0].source = 1
        self.powers[0].target = 0
        self.powers[0].effects.clear()
        self.powers[0].effects.append(effect(5, 1, 0))
        self.powers[0].effects.append(effect(1, 1, 2))
        # p.7: the four Unique costs for each displayed spirit.
        self.powers[0].cost = 2
        self.powers[1].cost = 3
        self.powers[2].cost = 1
        self.powers[3].cost = 0
        self.powers[4].cost = 3
        self.powers[5].cost = 3
        self.powers[6].cost = 3
        self.powers[7].cost = 1
        self.powers[8].cost = 2
        self.powers[9].cost = 1
        self.powers[10].cost = 0
        self.powers[11].cost = 0
        self.powers[12].cost = 0
        self.powers[13].cost = 1
        self.powers[14].cost = 1
        self.powers[15].cost = 1
        j = 0
        while j < 8:
            self.powers[0].elements[j] = 0
            j = j + 1
        self.powers[0].elements[2] = 1
        self.powers[0].elements[3] = 1
        j = 0
        while j < 8:
            self.powers[1].elements[j] = 0
            j = j + 1
        self.powers[1].elements[2] = 1
        self.powers[1].elements[3] = 1
        self.powers[1].elements[4] = 1
        j = 0
        while j < 8:
            self.powers[2].elements[j] = 0
            j = j + 1
        self.powers[2].elements[2] = 1
        self.powers[2].elements[3] = 1
        j = 0
        while j < 8:
            self.powers[3].elements[j] = 0
            j = j + 1
        self.powers[3].elements[2] = 1
        self.powers[3].elements[3] = 1
        j = 0
        while j < 8:
            self.powers[4].elements[j] = 0
            j = j + 1
        self.powers[4].elements[4] = 1
        self.powers[4].elements[5] = 1
        self.powers[4].elements[6] = 1
        j = 0
        while j < 8:
            self.powers[5].elements[j] = 0
            j = j + 1
        self.powers[5].elements[0] = 1
        self.powers[5].elements[5] = 1
        self.powers[5].elements[6] = 1
        j = 0
        while j < 8:
            self.powers[6].elements[j] = 0
            j = j + 1
        self.powers[6].elements[0] = 1
        self.powers[6].elements[1] = 1
        self.powers[6].elements[2] = 1
        self.powers[6].elements[5] = 1
        self.powers[6].elements[6] = 1
        j = 0
        while j < 8:
            self.powers[7].elements[j] = 0
            j = j + 1
        self.powers[7].elements[5] = 1
        self.powers[7].elements[6] = 1
        self.powers[7].elements[7] = 1
        j = 0
        while j < 8:
            self.powers[8].elements[j] = 0
            j = j + 1
        self.powers[8].elements[0] = 1
        self.powers[8].elements[4] = 1
        j = 0
        while j < 8:
            self.powers[9].elements[j] = 0
            j = j + 1
        self.powers[9].elements[4] = 1
        j = 0
        while j < 8:
            self.powers[10].elements[j] = 0
            j = j + 1
        self.powers[10].elements[0] = 1
        self.powers[10].elements[4] = 1
        self.powers[10].elements[6] = 1
        j = 0
        while j < 8:
            self.powers[11].elements[j] = 0
            j = j + 1
        self.powers[11].elements[0] = 1
        self.powers[11].elements[4] = 1
        self.powers[11].elements[7] = 1
        j = 0
        while j < 8:
            self.powers[12].elements[j] = 0
            j = j + 1
        self.powers[12].elements[1] = 1
        self.powers[12].elements[3] = 1
        j = 0
        while j < 8:
            self.powers[13].elements[j] = 0
            j = j + 1
        self.powers[13].elements[1] = 1
        self.powers[13].elements[3] = 1
        self.powers[13].elements[7] = 1
        j = 0
        while j < 8:
            self.powers[14].elements[j] = 0
            j = j + 1
        self.powers[14].elements[1] = 1
        self.powers[14].elements[2] = 1
        self.powers[14].elements[3] = 1
        j = 0
        while j < 8:
            self.powers[15].elements[j] = 0
            j = j + 1
        self.powers[15].elements[1] = 1
        self.powers[15].elements[2] = 1
        self.powers[15].elements[6] = 1
        self.powers[0].speed = 1
        self.powers[1].speed = 1
        self.powers[2].speed = 0
        self.powers[3].speed = 1
        self.powers[4].speed = 0
        self.powers[5].speed = 0
        self.powers[6].speed = 1
        self.powers[7].speed = 1
        self.powers[8].speed = 0
        self.powers[9].speed = 1
        self.powers[10].speed = 0
        self.powers[11].speed = 1
        self.powers[12].speed = 0
        self.powers[13].speed = 1
        self.powers[14].speed = 1
        self.powers[15].speed = 1
        # Raging Storm, complete embedded card illustration, p.7.
        self.powers[1].effects.clear()
        self.powers[1].effects.append(effect(21, 1, 7))
        # Harbingers of the Lightning, exposed card on p.7.
        self.powers[3].range = 1
        self.powers[3].effects.clear()
        let harbingers = effect(8, 2, 8)
        harbingers.optional = true
        self.powers[3].effects.append(harbingers)
        self.powers[3].effects.append(effect(22, 1, 0))
        # Draw of the Fruitful Earth, exposed card on p.7.
        self.powers[7].range = 1
        self.powers[7].effects.clear()
        let gather_explorers = effect(7, 2, 1)
        gather_explorers.optional = true
        let gather_dahan = effect(7, 2, 8)
        gather_dahan.optional = true
        self.powers[7].effects.append(gather_explorers)
        self.powers[7].effects.append(gather_dahan)
        # River's Bounty, exposed card on p.7.
        self.powers[11].target = 0
        self.powers[11].range = 0
        self.powers[11].effects.clear()
        self.powers[11].effects.append(gather_dahan)
        self.powers[11].effects.append(effect(23, 1, 0))
        # Crops Wither and Fade, exposed card on p.7.
        self.powers[15].range = 0
        self.powers[15].effects.clear()
        self.powers[15].effects.append(effect(5, 2, 0))
        let crops = effect(3, 1, 6)
        crops.replacement = -1
        self.powers[15].effects.append(crops)
        # Partly visible Steam Vents and Accelerated Rot, p.5.
        self.powers[32].cost = 1
        self.powers[32].speed = 0
        self.powers[68].cost = 4
        self.powers[68].speed = 1
        j = 0
        while j < 8:
            self.powers[32].elements[j] = 0
            self.powers[68].elements[j] = 0
            j = j + 1
        self.powers[32].elements[2] = 1
        self.powers[32].elements[3] = 1
        self.powers[32].elements[4] = 1
        self.powers[32].elements[5] = 1
        self.powers[68].elements[0] = 1
        self.powers[68].elements[4] = 1
        self.powers[68].elements[6] = 1
        # p.8 first example, Fast, Range 0, land without Blight:
        # Gather 1 Explorer OR Gather up to 2 Dahan.
        self.powers[33].speed = 0
        self.powers[33].range = 0
        self.powers[33].source = 0
        self.powers[33].target = 7
        self.powers[33].effects.clear()
        self.powers[33].effects.append(effect(27, 1, 0))
        # p.8 second example, Fast, Range 1, any land:
        # may Gather 1 Dahan; each Dahan destroys 1 Explorer.
        self.powers[69].speed = 0
        self.powers[69].range = 1
        self.powers[69].source = 0
        self.powers[69].target = 0
        self.powers[69].effects.clear()
        let optional_gather = effect(7, 1, 8)
        optional_gather.optional = true
        self.powers[69].effects.append(optional_gather)
        self.powers[69].effects.append(effect(29, 1, 1))
        # Unnamed Fast power example on p.17: 1 Fear, 1 Damage,
        # Destroy 1 Dahan; sacred-site Range 1, any land.
        self.powers[34].speed = 0
        self.powers[34].range = 1
        self.powers[34].source = 1
        self.powers[34].target = 0
        self.powers[34].effects.clear()
        self.powers[34].effects.append(effect(5, 1, 0))
        self.powers[34].effects.append(effect(0, 1, 7))
        self.powers[34].effects.append(effect(1, 1, 8))
        # Second p.17 example: replace 1 Explorer with 1 Dahan.
        self.powers[70].speed = 0
        self.powers[70].range = 1
        self.powers[70].source = 0
        self.powers[70].target = 3
        self.powers[70].effects.clear()
        let replace = effect(3, 1, 1)
        replace.replacement = 3
        self.powers[70].effects.append(replace)
        # Full card images embedded on p.7 supply these additional values.
        self.powers[0].range = 2
        self.powers[0].source = 1
        self.powers[0].target = 0
        self.powers[1].range = 1
        self.powers[1].source = 0
        self.powers[1].target = 0
        self.powers[2].range = 0
        self.powers[2].source = 0
        self.powers[2].target = 10
        self.powers[3].range = 1
        self.powers[3].source = 0
        self.powers[3].target = 0
        self.powers[4].range = 1
        self.powers[4].source = 1
        self.powers[4].target = 0
        self.powers[5].range = 1
        self.powers[5].source = 0
        self.powers[5].target = 0
        self.powers[6].range = 1
        self.powers[6].source = 1
        self.powers[6].target = 3
        self.powers[7].range = 1
        self.powers[7].source = 0
        self.powers[7].target = 0
        self.powers[8].range = 1
        self.powers[8].source = 0
        self.powers[8].target = 0
        self.powers[9].range = 1
        self.powers[9].source = 0
        self.powers[9].target = 0
        self.powers[10].range = 0
        self.powers[10].source = 0
        self.powers[10].target = 10
        self.powers[11].range = 0
        self.powers[11].source = 0
        self.powers[11].target = 0
        self.powers[12].range = 0
        self.powers[12].source = 0
        self.powers[12].target = 0
        self.powers[13].range = 1
        self.powers[13].source = 0
        self.powers[13].target = 0
        self.powers[14].range = 0
        self.powers[14].source = 0
        self.powers[14].target = 10
        self.powers[15].range = 0
        self.powers[15].source = 0
        self.powers[15].target = 0
        self.powers[5].elements[6] = 0
        self.powers[9].elements[5] = 1
        self.powers[2].effects.clear()
        self.powers[2].effects.append(effect(13, 2, 0))
        self.powers[4].effects.clear()
        self.powers[4].effects.append(effect(6, 1, 0))
        self.powers[4].effects.append(effect(4, 4, 0))
        self.powers[5].effects.clear()
        self.powers[5].effects.append(effect(18, 1, 0))
        self.powers[6].effects.clear()
        self.powers[6].effects.append(effect(0, 2, 7))
        self.powers[6].effects.append(effect(33, 3, 7))
        self.powers[6].effects.append(effect(34, 2, 0))
        self.powers[8].effects.clear()
        self.powers[8].effects.append(effect(0, 1, 7))
        self.powers[8].effects.append(effect(31, 1, 7))
        self.powers[9].effects.clear()
        let wash = effect(8, 3, 3)
        wash.optional = true
        self.powers[9].effects.append(wash)
        self.powers[10].effects.clear()
        self.powers[10].effects.append(effect(32, 1, 0))
        self.powers[12].effects.clear()
        self.powers[12].effects.append(effect(5, 1, 0))
        self.powers[12].effects.append(effect(36, 1, 0))
        self.powers[13].effects.clear()
        let favors = effect(7, 4, 8)
        favors.optional = true
        self.powers[13].effects.append(favors)
        self.powers[13].effects.append(effect(35, 3, 0))
        self.powers[14].effects.clear()
        self.powers[14].effects.append(effect(5, 2, 0))
        let own_land = effect(30, 1, 0)
        own_land.optional = true
        self.powers[14].effects.append(own_land)
        self.powers[14].effects.append(effect(8, 1, 1))
        self.powers[14].effects.append(effect(8, 1, 2))
        # PLACEHOLDER: pp.6,14; d3/d6. Unknown panel data and track sizes.
        # Thirteen Presence per spirit fixes covered track spaces after setup.
        # Unstated track numbers start with 1,2,3 cycle, adjusted to monotonic
        # benefits by d6, with the final joint solutions below and in README.
        i = 0
        while i < 8:
            self.panels[i].starting = maximum(0, i - 1) % 3 + 1
            self.panels[i].starting_terrain = maximum(0, i - 1) % 4
            self.panels[i].energy_size = 7
            self.panels[i].plays_size = 8 - self.panels[i].starting
            self.panels[i].innate_kind = i % 3
            self.panels[i].innate_amount = i % 3 + 1
            self.panels[i].innate_element = i % 8
            self.panels[i].innate_threshold = i % 3 + 1
            self.panels[i].innate_speed = i % 2
            self.panels[i].innate_range = i % 3 + 1
            j = 0
            while j < 14:
                self.panels[i].energy[j] = minimum(j + 1, 3)
                self.panels[i].plays[j] = minimum(j + 1, 3)
                j = j + 1
            i = i + 1
        # PLACEHOLDER: p.14, d3: unshown special track features cycle
        # Reclaim One / bonus element; feature position cycles 1,2,3.
        i = 4
        while i < 8:
            if i % 2 == 0:
                self.panels[i].reclaim_index = (i - 4) % 3 + 1
            else:
                self.panels[i].bonus_index = (i - 4) % 3 + 1
                self.panels[i].bonus_element = (i - 4) % 9
            i = i + 1
        i = 4
        while i < 7:
            self.panels[i].innate_kind = i - 4
            if i == 6:
                self.panels[i].innate_kind = 5
            self.panels[i].innate_amount = i - 3
            self.panels[i].innate_element = i - 4
            self.panels[i].innate_threshold = i - 3
            self.panels[i].innate_speed = (i - 4) % 2
            self.panels[i].innate_range = i - 3
            i = i + 1
        # PLACEHOLDER: p.6, d3: four unshown setup terrains J/M/S/W.
        # ASSUMPTION: pp.6,14 step 3: the unshown panels have one innate
        # each; unshown special rules add no exceptions. The anonymous
        # Gather the Warriors illustration (p.16) is the eighth panel's innate.
        self.panels[4].starting_terrain = 0
        self.panels[5].starting_terrain = 1
        self.panels[6].starting_terrain = 2
        self.panels[7].starting_terrain = 3
        self.panels[1].starting_terrain = 1
        self.panels[2].starting_terrain = 3
        self.panels[3].starting_terrain = 0
        self.panels[4].reclaim_index = 1
        self.panels[6].reclaim_index = 2
        self.panels[5].bonus_index = 1
        self.panels[5].bonus_element = 0
        self.panels[7].bonus_index = 2
        self.panels[7].bonus_element = 1
        # Lightning's Swift Strike: p.14 illustration, including setup.
        self.panels[0].starting = 2
        self.panels[0].starting_terrain = 3
        self.panels[0].energy_size = 8
        self.panels[0].plays_size = 5
        self.panels[0].energy[0] = 1
        self.panels[0].energy[1] = 1
        self.panels[0].energy[2] = 2
        self.panels[0].energy[3] = 2
        self.panels[0].energy[4] = 3
        self.panels[0].energy[5] = 4
        self.panels[0].energy[6] = 4
        self.panels[0].energy[7] = 5
        j = 0
        while j < 5:
            self.panels[0].plays[j] = j + 2
            j = j + 1
        # Other stated starts and special rules are p.7 illustrations.
        self.panels[1].starting = 3
        self.panels[1].energy_size = 6
        self.panels[1].plays_size = 6
        self.panels[2].starting = 1
        self.panels[2].energy_size = 7
        self.panels[2].plays_size = 7
        self.panels[3].starting = 3
        self.panels[3].energy_size = 6
        self.panels[3].plays_size = 6
        self.panels[1].energy[0] = 2
        self.panels[2].energy[0] = 1
        self.panels[3].energy[0] = 0
        self.panels[1].plays[0] = 1
        self.panels[2].plays[0] = 1
        self.panels[3].plays[0] = 1
        # PLACEHOLDER: pp.6,14 d3+d6: unknown Energy/Card track lengths
        # initially cycle 1,2,3,1 independently. Jointly preserving the most
        # values and then the earlier field fixes Energy lengths 1,2,3,1;
        # Card lengths become 13,11,9,13 to conserve all 13 Presence.
        # Numeric tracks must not decrease, and a multi-space track must
        # provide a greater final benefit. Final d6 solutions follow.
        self.panels[1].energy_size = 6
        self.panels[1].plays_size = 6
        self.panels[1].energy[0] = 2
        self.panels[1].energy[1] = 2
        self.panels[1].energy[2] = 2
        self.panels[1].energy[3] = 3
        self.panels[1].energy[4] = 3
        self.panels[1].energy[5] = 3
        self.panels[1].plays[0] = 1
        self.panels[1].plays[1] = 1
        self.panels[1].plays[2] = 1
        self.panels[1].plays[3] = 1
        self.panels[1].plays[4] = 1
        self.panels[1].plays[5] = 2
        self.panels[2].energy_size = 7
        self.panels[2].plays_size = 7
        self.panels[2].energy[0] = 1
        self.panels[2].energy[1] = 1
        self.panels[2].energy[2] = 1
        self.panels[2].energy[3] = 1
        self.panels[2].energy[4] = 1
        self.panels[2].energy[5] = 2
        self.panels[2].energy[6] = 3
        self.panels[2].plays[0] = 1
        self.panels[2].plays[1] = 1
        self.panels[2].plays[2] = 1
        self.panels[2].plays[3] = 1
        self.panels[2].plays[4] = 1
        self.panels[2].plays[5] = 2
        self.panels[2].plays[6] = 3
        self.panels[3].energy_size = 6
        self.panels[3].plays_size = 6
        self.panels[3].energy[0] = 0
        self.panels[3].energy[1] = 1
        self.panels[3].energy[2] = 1
        self.panels[3].energy[3] = 1
        self.panels[3].energy[4] = 1
        self.panels[3].energy[5] = 2
        self.panels[3].plays[0] = 1
        self.panels[3].plays[1] = 1
        self.panels[3].plays[2] = 1
        self.panels[3].plays[3] = 1
        self.panels[3].plays[4] = 1
        self.panels[3].plays[5] = 2
        self.panels[4].energy_size = 1
        self.panels[4].plays_size = 13
        self.panels[4].energy[0] = 1
        self.panels[4].plays[0] = 1
        self.panels[4].plays[1] = 1
        self.panels[4].plays[2] = 1
        self.panels[4].plays[3] = 1
        self.panels[4].plays[4] = 1
        self.panels[4].plays[5] = 1
        self.panels[4].plays[6] = 1
        self.panels[4].plays[7] = 1
        self.panels[4].plays[8] = 1
        self.panels[4].plays[9] = 1
        self.panels[4].plays[10] = 2
        self.panels[4].plays[11] = 3
        self.panels[4].plays[12] = 3
        self.panels[5].energy_size = 2
        self.panels[5].plays_size = 11
        self.panels[5].energy[0] = 1
        self.panels[5].energy[1] = 2
        self.panels[5].plays[0] = 1
        self.panels[5].plays[1] = 1
        self.panels[5].plays[2] = 1
        self.panels[5].plays[3] = 1
        self.panels[5].plays[4] = 1
        self.panels[5].plays[5] = 1
        self.panels[5].plays[6] = 1
        self.panels[5].plays[7] = 1
        self.panels[5].plays[8] = 1
        self.panels[5].plays[9] = 1
        self.panels[5].plays[10] = 2
        self.panels[6].energy_size = 3
        self.panels[6].plays_size = 9
        self.panels[6].energy[0] = 1
        self.panels[6].energy[1] = 2
        self.panels[6].energy[2] = 3
        self.panels[6].plays[0] = 1
        self.panels[6].plays[1] = 1
        self.panels[6].plays[2] = 1
        self.panels[6].plays[3] = 1
        self.panels[6].plays[4] = 1
        self.panels[6].plays[5] = 1
        self.panels[6].plays[6] = 1
        self.panels[6].plays[7] = 2
        self.panels[6].plays[8] = 3
        self.panels[7].energy_size = 1
        self.panels[7].plays_size = 13
        self.panels[7].energy[0] = 1
        self.panels[7].plays[0] = 1
        self.panels[7].plays[1] = 1
        self.panels[7].plays[2] = 1
        self.panels[7].plays[3] = 1
        self.panels[7].plays[4] = 1
        self.panels[7].plays[5] = 1
        self.panels[7].plays[6] = 1
        self.panels[7].plays[7] = 1
        self.panels[7].plays[8] = 1
        self.panels[7].plays[9] = 1
        self.panels[7].plays[10] = 2
        self.panels[7].plays[11] = 3
        self.panels[7].plays[12] = 3
        # PLACEHOLDER: p.14 d6: panel 7's bonus position 2 becomes 0,
        # since its single-space Energy track has only position 0.
        self.panels[7].bonus_index = 0
        # Stated number labels beneath the Presence markers, pp.4,7.
        # River's Reclaim One space preserves the preceding Card Plays value.
        self.panels[1].energy[0] = 2
        self.panels[1].energy[1] = 3
        self.panels[1].energy[2] = 4
        self.panels[1].energy[3] = 6
        self.panels[1].energy[4] = 7
        self.panels[1].energy[5] = 8
        self.panels[1].plays[0] = 1
        self.panels[1].plays[1] = 1
        self.panels[1].plays[2] = 2
        self.panels[1].plays[3] = 2
        self.panels[1].plays[4] = 3
        self.panels[1].plays[5] = 4
        self.panels[2].energy[0] = 1
        self.panels[2].energy[1] = 2
        self.panels[2].energy[2] = 2
        self.panels[2].energy[3] = 3
        self.panels[2].energy[4] = 4
        self.panels[2].energy[5] = 4
        self.panels[2].energy[6] = 5
        self.panels[2].plays[0] = 1
        self.panels[2].plays[1] = 2
        self.panels[2].plays[2] = 2
        self.panels[2].plays[3] = 3
        self.panels[2].plays[4] = 3
        self.panels[2].plays[5] = 4
        self.panels[2].plays[6] = 5
        self.panels[3].energy[0] = 0
        self.panels[3].energy[1] = 1
        self.panels[3].energy[2] = 3
        self.panels[3].energy[3] = 4
        self.panels[3].energy[4] = 5
        self.panels[3].energy[5] = 6
        self.panels[3].plays[0] = 1
        self.panels[3].plays[1] = 2
        self.panels[3].plays[2] = 3
        self.panels[3].plays[3] = 3
        self.panels[3].plays[4] = 4
        self.panels[3].plays[5] = 5
        self.panels[2].reclaim_index = 4
        # PLACEHOLDER: pp.5-6, d3. Unshown Fear effects cycle through defined
        # Remove/Defend/Fear, with amount 1,2,3; apply each player (p.9).
        i = 0
        while i < 15:
            self.invader_a[i] = i % 4
            self.invader_b[i] = -1
            i = i + 1
        # Each Fear card retains its three distinct Terror-level entries.
        # PLACEHOLDER: pp.5,9,12,18; d3: 41 unspecified entries cycle
        # Remove / Defend / Fear, amounts 1,2,3; "each player" true,false.
        let fear_entry = 0
        let missing_fear = 0
        while fear_entry < 45:
            self.fear_kind[fear_entry] = 0
            self.fear_amount[fear_entry] = 1
            self.fear_each[fear_entry] = true
            if fear_entry >= 4:
                self.fear_kind[fear_entry] = missing_fear % 3
                self.fear_amount[fear_entry] = missing_fear % 3 + 1
                self.fear_each[fear_entry] = missing_fear % 2 == 0
                missing_fear = missing_fear + 1
            fear_entry = fear_entry + 1
        # Fear of the Unseen, p.5: E/T at Sacred Site / Presence /
        # Presence, or a City at a Sacred Site. Additional guards below.
        # Unnamed example on p.20: Defend 2 in all lands.
        self.fear_kind[3] = 3
        self.fear_amount[3] = 2
        self.fear_each[3] = false
        # Four stage I terrains, four stage II terrains plus Coastal, six
        # unordered pairs of distinct terrains in stage III (pp.6,10).
        self.invader_a[4] = 0
        self.invader_a[5] = 1
        self.invader_a[6] = 2
        self.invader_a[7] = 3
        # PLACEHOLDER: p.6 Stage II fifth terrain, d3: Jungle again.
        self.invader_a[8] = 0
        self.invader_a[9] = 0
        self.invader_b[9] = 1
        self.invader_a[10] = 0
        self.invader_b[10] = 2
        self.invader_a[11] = 0
        self.invader_b[11] = 3
        self.invader_a[12] = 1
        self.invader_b[12] = 2
        self.invader_a[13] = 1
        self.invader_b[13] = 3
        self.invader_a[14] = 2
        self.invader_b[14] = 3
        # PLACEHOLDER: p.6 healthy-side amounts missing, d3: 1,2 per player.
        # Downward Spiral's 5 per player and one destroyed Presence are p.5.
        self.healthy_blight[0] = 2
        self.healthy_blight[1] = 4
        self.unhealthy_blight[0] = 10
        # PLACEHOLDER: p.5 other Blight card amount, d3: 1 per player.
        self.unhealthy_blight[1] = 2
        # ASSUMPTION: pp.5-6,15 step 2: the other Blight card reuses the
        # shown Downward Spiral procedure, with its placeholder pool size.
        # PLACEHOLDER: pp.6,13 d5: boards in player order, touching at
        # one boundary point (land 8 on first, land 1 on second). This uses
        # the printed touching-region geometry, not an Ocean or a path.
        self.seam_a = 7
        self.seam_b = 8
        # Printed balanced-board terrain, setup icons and touching, pp.4,7,13.
        self.boards[0].terrain[0] = 3
        self.boards[0].terrain[1] = 0
        self.boards[0].terrain[2] = 3
        self.boards[0].terrain[3] = 2
        self.boards[0].terrain[4] = 1
        self.boards[0].terrain[5] = 0
        self.boards[0].terrain[6] = 2
        self.boards[0].terrain[7] = 1
        self.boards[0].dahan[0] = 2
        self.boards[0].dahan[1] = 1
        self.boards[0].dahan[4] = 1
        self.boards[0].dahan[6] = 2
        self.boards[0].towns[6] = 1
        self.boards[0].cities[1] = 1
        self.boards[0].blight[4] = 1
        self.boards[0].link(0, 1)
        self.boards[0].link(0, 4)
        self.boards[0].link(0, 6)
        self.boards[0].link(0, 7)
        self.boards[0].link(1, 2)
        self.boards[0].link(1, 3)
        self.boards[0].link(1, 4)
        self.boards[0].link(2, 3)
        self.boards[0].link(3, 4)
        self.boards[0].link(3, 5)
        self.boards[0].link(4, 5)
        self.boards[0].link(4, 6)
        self.boards[0].link(5, 6)
        self.boards[0].link(6, 7)
        self.boards[1].terrain[0] = 0
        self.boards[1].terrain[1] = 2
        self.boards[1].terrain[2] = 1
        self.boards[1].terrain[3] = 0
        self.boards[1].terrain[4] = 3
        self.boards[1].terrain[5] = 2
        self.boards[1].terrain[6] = 1
        self.boards[1].terrain[7] = 3
        self.boards[1].dahan[0] = 1
        self.boards[1].dahan[2] = 2
        self.boards[1].dahan[4] = 2
        self.boards[1].dahan[5] = 1
        self.boards[1].towns[1] = 1
        self.boards[1].cities[6] = 1
        self.boards[1].blight[4] = 1
        self.boards[1].link(0, 1)
        self.boards[1].link(0, 4)
        self.boards[1].link(0, 5)
        self.boards[1].link(1, 2)
        self.boards[1].link(1, 3)
        self.boards[1].link(1, 4)
        self.boards[1].link(2, 3)
        self.boards[1].link(3, 4)
        self.boards[1].link(3, 6)
        self.boards[1].link(4, 5)
        self.boards[1].link(4, 6)
        self.boards[1].link(5, 6)
        self.boards[1].link(5, 7)
        self.boards[1].link(6, 7)
        self.boards[2].terrain[0] = 1
        self.boards[2].terrain[1] = 3
        self.boards[2].terrain[2] = 0
        self.boards[2].terrain[3] = 2
        self.boards[2].terrain[4] = 3
        self.boards[2].terrain[5] = 1
        self.boards[2].terrain[6] = 2
        self.boards[2].terrain[7] = 0
        self.boards[2].dahan[1] = 1
        self.boards[2].dahan[2] = 2
        self.boards[2].dahan[5] = 1
        self.boards[2].dahan[6] = 2
        self.boards[2].towns[1] = 1
        self.boards[2].cities[7] = 1
        self.boards[2].blight[3] = 1
        self.boards[2].link(0, 1)
        self.boards[2].link(0, 3)
        self.boards[2].link(0, 4)
        self.boards[2].link(0, 5)
        self.boards[2].link(1, 2)
        self.boards[2].link(1, 3)
        self.boards[2].link(2, 3)
        self.boards[2].link(3, 4)
        self.boards[2].link(4, 5)
        self.boards[2].link(4, 6)
        self.boards[2].link(4, 7)
        self.boards[2].link(5, 7)
        self.boards[2].link(6, 7)
        self.boards[3].terrain[0] = 3
        self.boards[3].terrain[1] = 1
        self.boards[3].terrain[2] = 2
        self.boards[3].terrain[3] = 0
        self.boards[3].terrain[4] = 2
        self.boards[3].terrain[5] = 3
        self.boards[3].terrain[6] = 1
        self.boards[3].terrain[7] = 0
        self.boards[3].dahan[0] = 1
        self.boards[3].dahan[2] = 2
        self.boards[3].dahan[6] = 1
        self.boards[3].dahan[7] = 2
        self.boards[3].towns[5] = 1
        self.boards[3].cities[1] = 1
        self.boards[3].blight[3] = 1
        self.boards[3].link(0, 1)
        self.boards[3].link(0, 3)
        self.boards[3].link(0, 4)
        self.boards[3].link(0, 5)
        self.boards[3].link(1, 2)
        self.boards[3].link(1, 3)
        self.boards[3].link(2, 3)
        self.boards[3].link(3, 4)
        self.boards[3].link(3, 6)
        self.boards[3].link(4, 5)
        self.boards[3].link(4, 6)
        self.boards[3].link(5, 6)
        self.boards[3].link(5, 7)
        self.boards[3].link(6, 7)

cls Piece:
    Int kind
    Int land
    Int owner
    Int damage

    fun init():
        self.kind = 0
        self.land = -1
        self.owner = -1
        self.damage = 0

cls Spirit:
    Int panel
    Int energy
    Int top
    Int bottom
    Int stage
    Int played
    Int fast_used
    Int range_bonus
    Int fast_bonus
    Bool innate_used
    Bool reclaim_used
    Bool innate_fast
    Int any_element
    Int[8] elements

    fun init():
        self.panel = -1
        self.energy = 0
        self.top = 0
        self.bottom = 0
        self.stage = 0
        self.played = 0
        self.fast_used = 0
        self.range_bonus = 0
        self.fast_bonus = 0
        self.innate_used = false
        self.reclaim_used = false
        self.innate_fast = false
        self.any_element = -1
        let i = 0
        while i < 8:
            self.elements[i] = 0
            i = i + 1

cls Land:
    Int terrain
    Bool coastal
    Int blight
    Int defense
    Int dahan_health
    Bool dahan_safe
    Int skip
    Bool acted

    fun init():
        self.terrain = 0
        self.coastal = false
        self.blight = 0
        self.defense = 0
        self.dahan_health = 0
        self.dahan_safe = false
        self.skip = 0
        self.acted = false

cls RepeatGrant:
    Int player
    Int remaining
    Int cost

    fun init():
        self.player = -1
        self.remaining = 0
        self.cost = 0

cls State:
    Spirit[2] spirits
    Land[16] lands
    Vector<Piece> pieces
    Int[2] boards
    Bool[256] adjacent
    Int[90] owner
    Int[90] card_state
    Bool[90] used
    Bool[90] made_fast
    Int[12] invaders
    Bool[15] invader_selected
    Int[9] fears
    Bool[15] fear_selected
    Int fear_selected_count
    Int invader_selected_count
    Int round
    Int phase
    Int result
    Int fear
    Int earned
    Int resolved_fear
    Int fear_player
    Int fear_terror
    Int terror
    Int blight_card
    Int blight_pool
    Bool blighted
    Int ravage
    Int build
    Int explore
    Int deck_index
    Int cascade
    Int ravage_land
    Int damage_left
    Int damage_land
    Int power_player
    Int power_target
    Int active_card
    Int effect_index
    Int effect_left
    Vector<Effect> effects
    Int gain_player
    Int gain_deck
    Int[4] drawn
    Int draw_count
    Bool must_forget
    Int growth_player
    Int growth_adds
    Int growth_range
    Int[4] growth_ranges
    Int growth_power
    Int growth_energy
    Int destroy_player
    Int repeat_player
    Int repeat_remaining
    Int repeat_speed
    Bool repeating
    Bool lose_pending
    Int destroyed_by_power
    Int moved_to_buildings
    Int repeat_cost
    Vector<RepeatGrant> permissions

    fun init():
        self.pieces.init()
        self.effects.init()
        self.permissions.init()
        self.spirits[0].init()
        self.spirits[1].init()
        let initialize_index = 0
        while initialize_index < 16:
            self.lands[initialize_index].init()
            initialize_index = initialize_index + 1
        self.boards[0] = -1
        self.boards[1] = -1
        let i = 0
        while i < 256:
            self.adjacent[i] = false
            i = i + 1
        i = 0
        while i < 90:
            self.owner[i] = -1
            self.card_state[i] = 0
            self.used[i] = false
            self.made_fast[i] = false
            i = i + 1
        i = 0
        while i < 15:
            self.invader_selected[i] = false
            self.fear_selected[i] = false
            i = i + 1
        i = 0
        while i < 12:
            self.invaders[i] = -1
            i = i + 1
        i = 0
        while i < 9:
            self.fears[i] = -1
            i = i + 1
        i = 0
        while i < 4:
            self.drawn[i] = -1
            i = i + 1
        self.fear_selected_count = 0
        self.invader_selected_count = 0
        self.round = 1
        self.phase = 0
        self.result = 0
        self.fear = 0
        self.earned = 0
        self.resolved_fear = 0
        self.fear_player = 0
        self.fear_terror = 1
        self.terror = 1
        self.blight_card = -1
        self.blight_pool = 0
        self.blighted = false
        self.ravage = -1
        self.build = -1
        self.explore = -1
        self.deck_index = 0
        self.cascade = -1
        self.ravage_land = -1
        self.damage_left = 0
        self.damage_land = -1
        self.power_player = -1
        self.power_target = -1
        self.active_card = -1
        self.effect_index = 0
        self.effect_left = 0
        self.gain_player = -1
        self.gain_deck = -1
        self.draw_count = 0
        self.must_forget = false
        self.growth_player = -1
        self.growth_adds = 0
        self.growth_range = 0
        let range_index = 0
        while range_index < 4:
            self.growth_ranges[range_index] = 0
            range_index = range_index + 1
        self.growth_power = 0
        self.growth_energy = 0
        self.destroy_player = -1
        self.repeat_player = -1
        self.repeat_remaining = 0
        self.repeat_speed = 0
        self.repeating = false
        self.lose_pending = false
        self.destroyed_by_power = 0
        self.moved_to_buildings = 0
        self.repeat_cost = 100

    fun count(Int land, Int kind, Int owner) -> Int:
        let n = 0
        for p in self.pieces:
            if p.land == land and p.kind == kind and (owner == -1 or p.owner == owner):
                n = n + 1
        return n

    # ASSUMPTION: pp.4,13,15-16 step 2: token denominations are bookkeeping.
    # Energy uses an integer counter, extending the unlimited-count procedure
    # explicitly supplied for Invaders and Dahan; gains are never discarded.
    fun add(Int land, Int kind, Int owner):
        let p : Piece
        p.land = land
        p.kind = kind
        p.owner = owner
        self.pieces.append(p)

    fun invader_count(Int land) -> Int:
        return self.count(land, 0, -1) + self.count(land, 1, -1) + self.count(land, 2, -1)

    fun presence(Int player) -> Int:
        let n = 0
        for p in self.pieces:
            if p.land >= 0 and p.kind == 4 and p.owner == player:
                n = n + 1
        return n

    # ASSUMPTION: pp.8-9,12,16-19 step 3: victory is immediate; defer
    # only a loss within the current power/Ravage to allow the specifically
    # stated sacrifice victory. The loss remains pending if later steps heal
    # its cause. A different power cannot interrupt this resolution.
    fun victory_condition() -> Bool:
        let cities = 0
        let towns = 0
        let explorers = 0
        for p in self.pieces:
            if p.land >= 0:
                if p.kind == 0:
                    explorers = explorers + 1
                if p.kind == 1:
                    towns = towns + 1
                if p.kind == 2:
                    cities = cities + 1
        return self.terror >= 4 or (cities == 0 and (self.terror >= 3 or (towns == 0 and (self.terror >= 2 or explorers == 0))))

    fun check_end():
        if self.victory_condition():
            self.result = 1
        else:
            if self.lose_pending or self.presence(0) == 0 or self.presence(1) == 0:
                self.result = -1

    fun grant_repeat(Int player, Int amount, Int cost):
        let grant : RepeatGrant
        grant.player = player
        grant.remaining = amount
        grant.cost = cost
        self.permissions.append(grant)
        # Retain readable last-grant summaries as well as every live grant.
        self.repeat_player = player
        self.repeat_remaining = amount
        self.repeat_cost = cost

    fun generate_fear(Int amount):
        self.fear = self.fear + amount
        while self.fear >= 8 and self.earned < 9:
            self.fear = self.fear - 8
            self.earned = self.earned + 1
            self.terror = self.earned / 3 + 1

    # ASSUMPTION: p.9 step 3: equally efficient Dahan casualties use piece
    # order; damaged Dahan are assigned damage first. They have identical
    # effects and Health, so this selects only otherwise interchangeable pieces.
    fun remove_piece(Int index, Bool destroy):
        if destroy:
            if self.power_player >= 0 and self.pieces[index].kind < 3:
                self.destroyed_by_power = self.destroyed_by_power + 1
            if self.pieces[index].kind == 1:
                self.generate_fear(1)
            if self.pieces[index].kind == 2:
                self.generate_fear(2)
        self.pieces[index].land = -1
        self.pieces[index].damage = 0

    fun health(Int index) -> Int:
        let kind = self.pieces[index].kind
        if kind < 3:
            return kind + 1
        if kind == 3:
            return 2 + self.lands[self.pieces[index].land].dahan_health
        return 1

    fun hit(Int index, Int amount):
        self.pieces[index].damage = self.pieces[index].damage + amount
        if self.pieces[index].damage >= self.health(index):
            self.remove_piece(index, true)

    fun blight(Int land, Catalog data):
        let previous = self.lands[land].blight
        self.lands[land].blight = previous + 1
        self.blight_pool = self.blight_pool - 1
        let player = 0
        while player < 2:
            let found = false
            let i = 0
            while i < self.pieces.size():
                if !found and self.pieces[i].land == land and self.pieces[i].kind == 4 and self.pieces[i].owner == player:
                    self.remove_piece(i, true)
                    found = true
                i = i + 1
            player = player + 1
        if self.blight_pool == 0:
            if self.blighted:
                self.lose_pending = true
            else:
                self.blighted = true
                self.blight_pool = data.unhealthy_blight[self.blight_card]
        self.cascade = -1
        if previous > 0 and !self.lose_pending:
            self.cascade = land

    fun distance(Int a, Int b) -> Int:
        let distances : Int[16]
        let i = 0
        while i < 16:
            distances[i] = 100
            i = i + 1
        distances[a] = 0
        let iteration = 0
        while iteration < 16:
            i = 0
            while i < 16:
                let j = 0
                while j < 16:
                    if self.adjacent[i * 16 + j] and distances[j] > distances[i] + 1:
                        distances[j] = distances[i] + 1
                    j = j + 1
                i = i + 1
            iteration = iteration + 1
        return distances[b]

    fun in_range(Int player, Int land, Int range, Int source) -> Bool:
        let i = 0
        while i < 16:
            let required = 1
            if source == 1:
                required = 2
            let presence = self.count(i, 4, player)
            if self.spirits[player].panel == 2 and self.lands[i].terrain == 3 and presence > 0:
                presence = maximum(2, presence)
            if presence >= required and (source != 2 or self.lands[i].terrain == 1) and self.distance(i, land) <= range:
                return true
            i = i + 1
        return false

    fun target_ok(Power power, Int player, Int target) -> Bool:
        if power.target >= 10:
            return target >= 0 and target < 2 and (power.target != 11 or target != player)
        if target < 0 or target >= 16:
            return false
        if !self.in_range(player, target, power.range + self.spirits[player].range_bonus, power.source):
            return false
        if power.target == 8:
            return self.lands[target].terrain == 1 or self.lands[target].terrain == 3
        if power.target == 1:
            return self.lands[target].coastal
        if power.target == 2:
            return !self.lands[target].coastal
        if power.target == 3:
            return self.count(target, 3, -1) > 0
        if power.target == 4:
            return self.invader_count(target) > 0
        if power.target == 5:
            return self.invader_count(target) == 0
        if power.target == 6:
            return self.lands[target].blight > 0
        if power.target == 7:
            return self.lands[target].blight == 0
        return true

    fun normal_card_target_ok(Int card, Int player, Int target, Catalog data) -> Bool:
        let power = data.powers[card]
        if card == 16 and self.spirits[player].elements[3] >= 1:
            power.range = power.range + 1
        return self.target_ok(power, player, target)

    fun card_target_ok(Int card, Int player, Int target, Catalog data) -> Bool:
        if self.normal_card_target_ok(card, player, target, data):
            return true
        let power = data.powers[card]
        if self.spirits[player].panel == 3 and valid_land(target) and self.count(target, 3, -1) > 0 and self.spirits[player].energy >= 1:
            # p.7 Shadows of the Dahan: pay one Energy to ignore range
            # when targeting a land with Dahan. Paid in use_power below.
            if !self.target_ok(power, player, target):
                power.range = 100
        return self.target_ok(power, player, target)

    fun innate_target_ok(Int player, Int target, Int level, Bool city, Catalog data) -> Bool:
        let power = innate_power(self.spirits[player], level, city, data)
        if self.target_ok(power, player, target):
            return true
        if self.spirits[player].panel == 3 and valid_land(target) and self.count(target, 3, -1) > 0 and self.spirits[player].energy >= 1:
            power.range = 100
        return self.target_ok(power, player, target)

    fun matches(Int card, Int land, Catalog data) -> Bool:
        if card < 0:
            return false
        return self.lands[land].terrain == data.invader_a[card] or self.lands[land].terrain == data.invader_b[card] or (data.invader_a[card] == 4 and self.lands[land].coastal)

    fun explore_card(Int card, Catalog data):
        let i = 0
        while i < 16:
            let source = self.lands[i].coastal or self.count(i, 1, -1) + self.count(i, 2, -1) > 0
            let j = 0
            while j < 16:
                if self.adjacent[i * 16 + j] and self.count(j, 1, -1) + self.count(j, 2, -1) > 0:
                    source = true
                j = j + 1
            if source and self.matches(card, i, data) and (self.lands[i].skip / 4) % 2 == 0:
                self.add(i, 0, -1)
            i = i + 1

    fun build_land(Int land):
        if self.invader_count(land) > 0 and (self.lands[land].skip / 2) % 2 == 0:
            if self.count(land, 1, -1) > self.count(land, 2, -1):
                self.add(land, 2, -1)
            else:
                self.add(land, 1, -1)

    fun ravage_start(Int land, Catalog data):
        self.lands[land].acted = true
        if self.lands[land].skip % 2 != 0 or self.invader_count(land) == 0:
            return
        let damage = self.count(land, 0, -1) + 2 * self.count(land, 1, -1) + 3 * self.count(land, 2, -1)
        let defense = self.lands[land].defense
        let defender = 0
        while defender < 2:
            if self.spirits[defender].panel == 1 and self.count(land, 4, defender) >= 2:
                defense = defense + 3
            defender = defender + 1
        damage = maximum(0, damage - defense)
        # p.9 efficient Dahan casualties; choose the most damaged first.
        let left = damage
        if self.lands[land].dahan_safe:
            left = 0
        while left > 0 and self.count(land, 3, -1) > 0:
            let pick = -1
            let i = 0
            while i < self.pieces.size():
                if self.pieces[i].land == land and self.pieces[i].kind == 3:
                    if pick == -1:
                        pick = i
                    else:
                        if self.pieces[i].damage > self.pieces[pick].damage:
                            pick = i
                i = i + 1
            let hit_amount = minimum(left, self.health(pick) - self.pieces[pick].damage)
            self.hit(pick, hit_amount)
            left = left - hit_amount
        if damage >= 2:
            self.blight(land, data)
        self.ravage_land = land
        self.damage_land = land
        self.damage_left = 2 * self.count(land, 3, -1)

    fun fear_legal(Int land, Int piece, Catalog data) -> Bool:
        let card = self.fears[self.resolved_fear]
        let terror = self.terror
        if self.fear_player > 0:
            terror = self.fear_terror
        let entry = card * 3 + minimum(terror - 1, 2)
        if data.fear_kind[entry] != 0:
            return true
        if piece < 0 or piece >= self.pieces.size() or self.pieces[piece].land != land or self.pieces[piece].kind >= 3:
            return false
        if card != 0:
            return true
        # p.5 Fear of the Unseen: a Sacred Site/Presence of any Spirit.
        let presence = self.count(land, 4, -1) > 0
        let site = self.count(land, 4, 0) >= 2 or self.count(land, 4, 1) >= 2
        let p = 0
        while p < 2:
            if self.spirits[p].panel == 2 and self.lands[land].terrain == 3 and self.count(land, 4, p) > 0:
                site = true
            p = p + 1
        if terror == 1:
            return site and self.pieces[piece].kind < 2
        if terror == 2:
            return presence and self.pieces[piece].kind < 2
        return (presence and self.pieces[piece].kind < 2) or (site and self.pieces[piece].kind == 2)

    fun any_fear_target(Catalog data) -> Bool:
        let land = 0
        while land < 16:
            if self.fear_legal(land, -1, data):
                return true
            let piece = 0
            while piece < self.pieces.size():
                if self.fear_legal(land, piece, data):
                    return true
                piece = piece + 1
            land = land + 1
        return false

    fun advance_fear(Catalog data, Int entry):
        self.fear_player = self.fear_player + 1
        if !data.fear_each[entry] or self.fear_player == 2:
            self.fear_player = 0
            self.resolved_fear = self.resolved_fear + 1

    fun no_invaders() -> Bool:
        let i = 0
        while i < 16:
            if self.invader_count(i) > 0:
                return false
            i = i + 1
        return true

    fun all_ravaged(Catalog data) -> Bool:
        let i = 0
        while i < 16:
            if self.matches(self.ravage, i, data) and !self.lands[i].acted:
                return false
            i = i + 1
        return true

    fun deck_available(Int status) -> Int:
        let n = 0
        let i = 32
        while i < 90:
            if self.owner[i] == -1 and self.card_state[i] == status and ((self.gain_deck == 0 and i < 68) or (self.gain_deck == 1 and i >= 68)):
                n = n + 1
            i = i + 1
        return n

    fun busy() -> Bool:
        return self.cascade >= 0 or self.damage_left > 0 or self.power_player >= 0 or self.gain_player >= 0 or self.growth_player >= 0 or self.destroy_player >= 0

    fun eligible_piece(Int index, Int mask, Int land) -> Bool:
        if index < 0 or index >= self.pieces.size():
            return false
        if self.pieces[index].land != land:
            return false
        let bit = 1
        let kind = 0
        while kind < self.pieces[index].kind:
            bit = bit * 2
            kind = kind + 1
        return (mask / bit) % 2 == 1

    fun effect_available(Effect e) -> Bool:
        let i = 0
        while i < self.pieces.size():
            if e.kind == 7:
                if self.pieces[i].land >= 0 and self.adjacent[self.pieces[i].land * 16 + self.power_target] and self.eligible_piece(i, e.pieces, self.pieces[i].land):
                    return true
            else:
                if self.eligible_piece(i, e.pieces, self.power_target):
                    return true
            i = i + 1
        return false

    fun begin_effects(Int player, Int target, Power power, Int card):
        self.power_player = player
        self.power_target = target
        self.active_card = card
        self.destroyed_by_power = 0
        self.moved_to_buildings = 0
        self.effects = power.effects
        self.effect_index = 0
        self.effect_left = -1

    fun refresh_elements(Int player, Catalog data):
        let j = 0
        while j < 8:
            self.spirits[player].elements[j] = 0
            j = j + 1
        let i = 0
        while i < 90:
            if self.owner[i] == player and self.card_state[i] == 1:
                j = 0
                while j < 8:
                    self.spirits[player].elements[j] = self.spirits[player].elements[j] + data.powers[i].elements[j]
                    j = j + 1
            i = i + 1
        let panel = self.spirits[player].panel
        if data.panels[panel].bonus_index >= 0 and self.spirits[player].top >= data.panels[panel].bonus_index:
            let element = data.panels[panel].bonus_element
            if element == 8:
                element = self.spirits[player].any_element
            if element >= 0:
                self.spirits[player].elements[element] = self.spirits[player].elements[element] + 1

    fun finish_growth(Catalog data):
        if self.growth_player >= 0 and self.growth_adds == 0 and self.growth_power == 0 and self.gain_player == -1:
            let p = self.growth_player
            self.spirits[p].energy = self.spirits[p].energy + self.growth_energy + data.panels[self.spirits[p].panel].energy[self.spirits[p].top]
            self.spirits[p].stage = 1
            self.refresh_elements(p, data)
            self.growth_player = -1

    fun settle(Catalog data):
        if self.victory_condition():
            self.result = 1
            return
        if self.damage_left > 0 and self.invader_count(self.damage_land) == 0:
            self.damage_left = 0
        if self.cascade >= 0 or self.damage_left > 0 or self.gain_player >= 0:
            return
        if self.ravage_land >= 0:
            self.ravage_land = -1
            self.damage_land = -1
            self.check_end()
        let proceed = true
        while self.power_player >= 0 and proceed and self.result == 0:
            if self.victory_condition():
                self.result = 1
                return
            if self.effect_index >= self.effects.size():
                self.power_player = -1
                self.active_card = -1
                self.effects.clear()
                self.check_end()
                proceed = false
            else:
                let e = self.effects[self.effect_index]
                if self.effect_left == -1:
                    self.effect_left = e.amount
                if self.effect_left == 0:
                    self.effect_index = self.effect_index + 1
                    self.effect_left = -1
                else:
                    let target = self.power_target
                    let player = self.power_player
                    if e.kind == 29:
                        self.effects[self.effect_index].kind = 1
                        self.effects[self.effect_index].amount = self.count(target, 3, -1)
                        self.effects[self.effect_index].pieces = 1
                        self.effect_left = self.count(target, 3, -1)
                        e = self.effects[self.effect_index]
                    if e.kind == 31 or e.kind == 33:
                        let qualifies = self.lands[target].coastal
                        if e.kind == 33:
                            qualifies = self.count(target, 3, -1) >= 3
                        if qualifies:
                            e.kind = 0
                        else:
                            self.effect_left = 0
                    if e.kind == 27 or e.kind == 30:
                        proceed = false
                    else if e.kind == 0:
                        self.damage_land = target
                        self.damage_left = self.effect_left
                        self.effect_left = 0
                        if self.invader_count(target) > 0:
                            proceed = false
                        else:
                            self.damage_left = 0
                    else:
                        if e.kind == 1 or e.kind == 2 or e.kind == 3 or e.kind == 7 or e.kind == 8:
                            if self.effect_available(e):
                                proceed = false
                            else:
                                self.effect_left = 0
                        else:
                            if e.kind == 4:
                                self.lands[target].defense = self.lands[target].defense + self.effect_left
                            if e.kind == 5:
                                self.generate_fear(self.effect_left)
                            if e.kind == 6:
                                let n = minimum(self.lands[target].blight, self.effect_left)
                                self.lands[target].blight = self.lands[target].blight - n
                                self.blight_pool = self.blight_pool + n
                            if e.kind == 9:
                                let n = 0
                                while n < self.effect_left:
                                    self.add(target, e.pieces, -1)
                                    n = n + 1
                            if e.kind == 10:
                                self.spirits[target].energy = self.spirits[target].energy + self.effect_left
                            if e.kind == 11:
                                self.gain_player = target
                                self.gain_deck = -1
                                self.draw_count = 0
                                self.effect_left = self.effect_left - 1
                                proceed = false
                            # ASSUMPTION: pp.17,19,32 step 3: unspecified
                            # modifier powers target one Spirit. Range boosts
                            # apply to its Powers this turn; Make Fast grants
                            # the printed number of conversion choices; Repeat
                            # grants that many uses, consumed at original speed.
                            if e.kind == 12 and !self.repeating:
                                self.grant_repeat(target, self.effect_left, 100)
                                self.repeat_speed = self.phase
                            if e.kind == 13:
                                self.spirits[target].fast_bonus = self.spirits[target].fast_bonus + self.effect_left
                            if e.kind == 14:
                                self.spirits[target].range_bonus = self.spirits[target].range_bonus + self.effect_left
                            if e.kind == 15 and self.lands[target].skip % 2 == 0:
                                self.lands[target].skip = self.lands[target].skip + 1
                            if e.kind == 16 and (self.lands[target].skip / 2) % 2 == 0:
                                self.lands[target].skip = self.lands[target].skip + 2
                            if e.kind == 17 and (self.lands[target].skip / 4) % 2 == 0:
                                self.lands[target].skip = self.lands[target].skip + 4
                            if e.kind == 18:
                                self.lands[target].skip = 7
                            if e.kind == 19:
                                self.lands[target].dahan_health = self.lands[target].dahan_health + self.effect_left
                            if e.kind == 32:
                                let gain = 1
                                if target != player:
                                    gain = self.spirits[target].played
                                self.spirits[target].energy = self.spirits[target].energy + gain
                            if e.kind == 34 and self.count(target, 3, -1) >= 3:
                                self.generate_fear(e.amount)
                            if e.kind == 35 and self.invader_count(target) > 0 and self.count(target, 3, -1) > self.invader_count(target):
                                self.generate_fear(e.amount)
                            if e.kind == 36:
                                self.lands[target].dahan_safe = true
                            if e.kind == 21:
                                let i = 0
                                while i < self.pieces.size():
                                    if self.pieces[i].land == target and self.pieces[i].kind < 3:
                                        self.hit(i, e.amount)
                                    i = i + 1
                            if e.kind == 22 and self.moved_to_buildings > 0:
                                self.generate_fear(e.amount)
                            if e.kind == 23 and self.count(target, 3, -1) >= 2:
                                self.add(target, 3, -1)
                                self.spirits[player].energy = self.spirits[player].energy + 1
                            if e.kind == 24:
                                self.generate_fear(self.destroyed_by_power * e.amount)
                            if e.kind == 25:
                                self.destroyed_by_power = 0
                            if e.kind == 26 and !self.repeating:
                                self.grant_repeat(target, 1, e.amount)
                                self.repeat_speed = self.phase
                            if e.kind == 20:
                                let i = 0
                                while i < 90:
                                    if self.owner[i] == target and self.card_state[i] == 2:
                                        self.card_state[i] = 0
                                    i = i + 1
                            if e.kind != 11:
                                self.effect_left = 0
        self.finish_growth(data)

    fun setup_board(Int player, Int board, Catalog data):
        self.boards[player] = board
        let i = 0
        while i < 8:
            let land = player * 8 + i
            self.lands[land].terrain = data.boards[board].terrain[i]
            self.lands[land].coastal = i < 3
            self.lands[land].blight = data.boards[board].blight[i]
            let j = 0
            while j < data.boards[board].dahan[i]:
                self.add(land, 3, -1)
                j = j + 1
            j = 0
            while j < data.boards[board].towns[i]:
                self.add(land, 1, -1)
                j = j + 1
            j = 0
            while j < data.boards[board].cities[i]:
                self.add(land, 2, -1)
                j = j + 1
            j = 0
            while j < 8:
                self.adjacent[land * 16 + player * 8 + j] = data.boards[board].adjacent[i * 8 + j]
                j = j + 1
            i = i + 1
        self.adjacent[data.seam_a * 16 + data.seam_b] = true
        self.adjacent[data.seam_b * 16 + data.seam_a] = true

    fun highest_terrain(Int player, Int terrain) -> Int:
        let answer = -1
        let i = player * 8
        while i < player * 8 + 8:
            if self.lands[i].terrain == terrain:
                answer = i
            i = i + 1
        return answer

    # Setup positions are derived from the centralized terrain parameters:
    # within an unshown panel's terrain choose the lowest-numbered land (d4).
    fun setup_land(Int player, Int panel, Catalog data) -> Int:
        if panel < 4:
            return self.highest_terrain(player, data.panels[panel].starting_terrain)
        let i = player * 8
        while i < player * 8 + 8:
            if self.lands[i].terrain == data.panels[panel].starting_terrain:
                return i
            i = i + 1
        return -1

    fun setup_spirit(Int player, Int panel, Int land, Catalog data):
        self.spirits[player].panel = panel
        # ASSUMPTION: pp.6-7,14 step 2: extend the Earth/Shadows
        # illustrated split setup to other boards using the numbered-terrain
        # procedure stated for Lightning. River likewise uses highest Wetland.
        # Contradiction: p.14 Lightning's specific Wetland setup takes priority
        # over the p.7 generic setup picture showing it in Sands.
        let i = 0
        if panel == 1:
            self.add(land, 4, player)
            self.add(land, 4, player)
            self.add(self.highest_terrain(player, 0), 4, player)
        else if panel == 3:
            self.add(land, 4, player)
            self.add(land, 4, player)
            self.add(self.highest_terrain(player, 2), 4, player)
        else:
            while i < data.panels[panel].starting:
                self.add(land, 4, player)
                i = i + 1
        i = 0
        while i < 4:
            self.owner[panel * 4 + i] = player
            i = i + 1
        self.refresh_elements(player, data)

    fun clear_turn(Catalog data):
        let i = 0
        while i < 90:
            if self.card_state[i] == 1:
                self.card_state[i] = 2
            self.used[i] = false
            self.made_fast[i] = false
            i = i + 1
        i = 0
        while i < 16:
            self.lands[i].defense = 0
            self.lands[i].dahan_health = 0
            self.lands[i].dahan_safe = false
            self.lands[i].skip = 0
            self.lands[i].acted = false
            i = i + 1
        i = 0
        while i < self.pieces.size():
            self.pieces[i].damage = 0
            i = i + 1
        i = 0
        while i < 2:
            self.spirits[i].stage = 0
            self.spirits[i].played = 0
            self.spirits[i].fast_used = 0
            self.spirits[i].range_bonus = 0
            self.spirits[i].fast_bonus = 0
            self.spirits[i].innate_used = false
            self.spirits[i].reclaim_used = false
            self.spirits[i].innate_fast = false
            self.spirits[i].any_element = -1
            let j = 0
            while j < 8:
                self.spirits[i].elements[j] = 0
                j = j + 1
            if self.spirits[i].panel >= 0:
                self.refresh_elements(i, data)
            i = i + 1
        self.permissions.clear()
        self.repeat_player = -1
        self.repeat_remaining = 0
        self.repeating = false
        self.round = self.round + 1
        self.phase = 1

fun valid_player(Int p) -> Bool:
    return p >= 0 and p < 2

fun valid_land(Int land) -> Bool:
    return land >= 0 and land < 16

fun valid_card(Int c) -> Bool:
    return c >= 0 and c < 90

fun innate_level(Spirit spirit, Catalog data) -> Int:
    let p = spirit.panel
    let level = 0
    if p == 0:
        if spirit.elements[2] >= 3 and spirit.elements[3] >= 2:
            level = 1
        if spirit.elements[2] >= 4 and spirit.elements[3] >= 3:
            level = 2
        if spirit.elements[2] >= 5 and spirit.elements[3] >= 4 and spirit.elements[4] >= 1:
            level = 3
        if spirit.elements[2] >= 5 and spirit.elements[3] >= 5 and spirit.elements[4] >= 2:
            level = 4
        return level
    if p == 1:
        if spirit.elements[0] >= 1 and spirit.elements[5] >= 2 and spirit.elements[6] >= 2:
            level = 1
        if spirit.elements[0] >= 2 and spirit.elements[5] >= 3 and spirit.elements[6] >= 2:
            level = 2
        if spirit.elements[0] >= 2 and spirit.elements[5] >= 4 and spirit.elements[6] >= 3:
            level = 3
        return level
    if p == 2:
        if spirit.elements[0] >= 1 and spirit.elements[4] >= 2:
            level = 1
        if spirit.elements[0] >= 2 and spirit.elements[4] >= 3:
            level = 2
        if spirit.elements[0] >= 3 and spirit.elements[4] >= 4 and spirit.elements[5] >= 1:
            level = 3
        return level
    if p == 3:
        if spirit.elements[1] >= 2 and spirit.elements[2] >= 1:
            level = 1
        if spirit.elements[1] >= 3 and spirit.elements[2] >= 2:
            level = 2
        if spirit.elements[1] >= 4 and spirit.elements[2] >= 3 and spirit.elements[3] >= 2:
            level = 3
        return level
    if p == 7:
        if spirit.elements[7] >= 2 and spirit.elements[0] >= 1:
            return 1
        return 0
    if spirit.elements[data.panels[p].innate_element] >= data.panels[p].innate_threshold:
        return 1
    return 0

fun innate_timing(Spirit spirit, Int phase, Catalog data) -> Bool:
    let speed = data.panels[spirit.panel].innate_speed
    if spirit.panel == 0 or spirit.panel == 2:
        speed = 1
    if spirit.panel == 1 or spirit.panel == 3:
        speed = 0
    if spirit.panel == 7:
        speed = 1
        if spirit.elements[7] >= 1:
            speed = 0
    if spirit.innate_fast:
        speed = 0
    return (phase == 2 and speed == 0) or (phase == 7 and speed == 1)

fun innate_power(Spirit spirit, Int level, Bool city, Catalog data) -> Power:
    let power : Power
    let panel = spirit.panel
    power.range = 1
    if panel == 0:
        power.source = 1
        let mask = 2
        if level >= 2 and city:
            mask = 4
        power.effects.append(effect(1, 1, mask))
        if level >= 3:
            power.effects.append(effect(1, level - 2, 6))
        return power
    if panel == 1:
        power.target = 10
        let cost = 1
        if level == 2:
            cost = 3
        if level == 3:
            cost = 6
        power.effects.append(effect(26, cost, 0))
        return power
    if panel == 2:
        power.source = 1
        if level == 3:
            power.effects.append(effect(21, 2, 7))
        else:
            if level == 2:
                power.effects.append(effect(0, 2, 7))
            let e = effect(8, 1, 3)
            if level == 2:
                e.amount = 3
            e.optional = true
            power.effects.append(e)
        return power
    if panel == 3:
        power.source = 1
        let gather = effect(7, 1, 1)
        power.effects.append(gather)
        if level >= 2:
            let destroy = effect(1, 2, 1)
            destroy.optional = true
            power.effects.append(destroy)
            power.effects.append(effect(24, 1, 0))
        if level >= 3:
            power.effects.append(effect(25, 1, 0))
            power.effects.append(effect(0, 3, 7))
            power.effects.append(effect(24, 1, 0))
        return power
    if panel == 7:
        let e = effect(7, spirit.elements[0], 8)
        e.optional = true
        power.effects.append(e)
        e.kind = 8
        power.effects.append(e)
        return power
    power.range = data.panels[panel].innate_range
    power.effects.append(effect(data.panels[panel].innate_kind, data.panels[panel].innate_amount, 7))
    return power

fun lightning_air(Spirit spirit) -> Int:
    if spirit.panel == 0:
        return spirit.elements[3]
    return 0

@classes
act play() -> Game:
    frm s : State
    frm data : Catalog
    while s.result == 0:
        actions:
            act choose_board(Int player, Int board) { s.phase == 0 and valid_player(player) and board >= 0 and board < 4 and s.boards[player] == -1 and s.boards[1 - player] != board }
                s.setup_board(player, board, data)
            act choose_spirit(Int player, Int panel, Int land) { s.phase == 0 and valid_player(player) and panel >= 0 and panel < 8 and valid_land(land) and s.boards[player] >= 0 and s.spirits[player].panel == -1 and s.spirits[1 - player].panel != panel and land / 8 == player and land == s.setup_land(player, panel, data) }
                s.setup_spirit(player, panel, land, data)
            act choose_blight(Int card) { s.phase == 0 and s.blight_card == -1 and card >= 0 and card < 2 }
                s.blight_card = card
                s.blight_pool = data.healthy_blight[card]
            act choose_fear(Int card) { s.phase == 0 and s.fear_selected_count < 9 and card >= 0 and card < 15 and !s.fear_selected[card] }
                s.fears[s.fear_selected_count] = card
                s.fear_selected_count = s.fear_selected_count + 1
                s.fear_selected[card] = true
            act choose_invader(Int card) { s.phase == 0 and s.invader_selected_count < 12 and card >= 0 and card < 15 and !s.invader_selected[card] and ((s.invader_selected_count < 3 and card < 4) or (s.invader_selected_count >= 3 and s.invader_selected_count < 7 and card >= 4 and card < 9) or (s.invader_selected_count >= 7 and card >= 9)) }
                s.invaders[s.invader_selected_count] = card
                s.invader_selected_count = s.invader_selected_count + 1
                s.invader_selected[card] = true
            act start() { s.phase == 0 and s.spirits[0].panel >= 0 and s.spirits[1].panel >= 0 and s.blight_card >= 0 and s.fear_selected_count == 9 and s.invader_selected_count == 12 }
                s.explore_card(s.invaders[0], data)
                s.build = s.invaders[0]
                s.deck_index = 1
                s.phase = 1
                s.check_end()
            act grow(Int player, Int option) { s.phase == 1 and !s.busy() and valid_player(player) and s.spirits[player].stage == 0 and option >= 0 and ((s.spirits[player].panel < 4 and option < 3) or (s.spirits[player].panel >= 4 and option < 4)) }
                # ASSUMPTION: pp.6,14 step 2: unshown Growth groups reuse
                # the four common Growth choices illustrated on p.14.
                s.growth_player = player
                s.growth_adds = 0
                s.growth_power = 0
                s.growth_energy = 0
                let i = 0
                while i < 4:
                    s.growth_ranges[i] = 0
                    i = i + 1
                let panel = s.spirits[player].panel
                let reclaim = option == 0
                if panel >= 4:
                    if option == 1:
                        s.growth_ranges[2] = 1
                    if option == 2:
                        s.growth_power = 1
                    if option == 3:
                        s.growth_energy = 2
                if panel == 0:
                    if option == 0:
                        s.growth_power = 1
                        s.growth_energy = 1
                    if option == 1:
                        s.growth_ranges[2] = 1
                        s.growth_ranges[0] = 1
                    if option == 2:
                        s.growth_ranges[1] = 1
                        s.growth_energy = 3
                if panel == 1:
                    if option == 0:
                        s.growth_ranges[2] = 1
                    if option == 1:
                        s.growth_power = 1
                        s.growth_ranges[0] = 1
                    if option == 2:
                        s.growth_ranges[1] = 1
                        s.growth_energy = 2
                if panel == 2:
                    if option == 0:
                        s.growth_power = 1
                        s.growth_energy = 1
                    if option == 1:
                        s.growth_ranges[1] = 2
                    if option == 2:
                        s.growth_power = 1
                        s.growth_ranges[2] = 1
                if panel == 3:
                    if option == 0:
                        s.growth_power = 1
                    if option == 1:
                        s.growth_power = 1
                        s.growth_ranges[1] = 1
                    if option == 2:
                        s.growth_ranges[3] = 1
                        s.growth_energy = 3
                if reclaim:
                    i = 0
                    while i < 90:
                        if s.owner[i] == player and s.card_state[i] == 2:
                            s.card_state[i] = 0
                        i = i + 1
                i = 0
                while i < 4:
                    s.growth_adds = s.growth_adds + s.growth_ranges[i]
                    i = i + 1
                s.settle(data)
            act growth_gain() { s.growth_player >= 0 and s.growth_power > 0 and s.gain_player == -1 }
                s.gain_player = s.growth_player
                s.gain_deck = -1
                s.draw_count = 0
            act add_presence(Int land, Int track, Int reposition, Int range) { s.growth_player >= 0 and s.growth_adds > 0 and s.gain_player == -1 and valid_land(land) and range >= 0 and range < 4 and s.growth_ranges[range] > 0 and s.in_range(s.growth_player, land, range, 0) and track >= 0 and track < 2 and ((reposition == -1 and ((track == 0 and s.spirits[s.growth_player].top + 1 < data.panels[s.spirits[s.growth_player].panel].energy_size) or (track == 1 and s.spirits[s.growth_player].bottom + 1 < data.panels[s.spirits[s.growth_player].panel].plays_size))) or (reposition >= 0 and reposition < s.pieces.size() and s.pieces[reposition].land >= 0 and s.pieces[reposition].kind == 4 and s.pieces[reposition].owner == s.growth_player)) }
                if reposition == -1:
                    s.add(land, 4, s.growth_player)
                    if track == 0:
                        s.spirits[s.growth_player].top = s.spirits[s.growth_player].top + 1
                    else:
                        s.spirits[s.growth_player].bottom = s.spirits[s.growth_player].bottom + 1
                else:
                    s.pieces[reposition].land = land
                s.refresh_elements(s.growth_player, data)
                s.growth_adds = s.growth_adds - 1
                s.growth_ranges[range] = s.growth_ranges[range] - 1
                s.settle(data)
            act reclaim_one(Int player, Int card) { s.phase == 1 and s.gain_player == -1 and valid_player(player) and valid_card(card) and !s.spirits[player].reclaim_used and s.spirits[player].stage < 2 and data.panels[s.spirits[player].panel].reclaim_index >= 0 and s.spirits[player].bottom >= data.panels[s.spirits[player].panel].reclaim_index and s.owner[card] == player and s.card_state[card] == 2 }
                s.card_state[card] = 0
                s.spirits[player].reclaim_used = true
            act choose_any_element(Int player, Int element) { valid_player(player) and s.spirits[player].panel >= 0 and element >= 0 and element < 8 and s.spirits[player].any_element == -1 and data.panels[s.spirits[player].panel].bonus_element == 8 and data.panels[s.spirits[player].panel].bonus_index >= 0 and s.spirits[player].top >= data.panels[s.spirits[player].panel].bonus_index }
                s.spirits[player].any_element = element
                s.refresh_elements(player, data)
            act play_card(Int player, Int card) { s.phase == 1 and !s.busy() and valid_player(player) and valid_card(card) and s.spirits[player].stage == 1 and s.owner[card] == player and s.card_state[card] == 0 and s.spirits[player].played < data.panels[s.spirits[player].panel].plays[s.spirits[player].bottom] and s.spirits[player].energy >= data.powers[card].cost }
                s.card_state[card] = 1
                s.spirits[player].energy = s.spirits[player].energy - data.powers[card].cost
                s.spirits[player].played = s.spirits[player].played + 1
                let i = 0
                while i < 8:
                    s.spirits[player].elements[i] = s.spirits[player].elements[i] + data.powers[card].elements[i]
                    i = i + 1
            act ready(Int player) { s.phase == 1 and !s.busy() and valid_player(player) and s.spirits[player].stage == 1 }
                s.spirits[player].stage = 2
                if s.spirits[0].stage == 2 and s.spirits[1].stage == 2:
                    s.phase = 2
            act use_power(Int player, Int card, Int target) { (s.phase == 2 or s.phase == 7) and !s.busy() and valid_player(player) and valid_card(card) and s.owner[card] == player and s.card_state[card] == 1 and !s.used[card] and ((s.phase == 2 and (data.powers[card].speed == 0 or s.made_fast[card])) or (s.phase == 7 and data.powers[card].speed == 1 and !s.made_fast[card])) and s.card_target_ok(card, player, target, data) }
                if s.spirits[player].panel == 3 and !s.normal_card_target_ok(card, player, target, data):
                    s.spirits[player].energy = s.spirits[player].energy - 1
                s.used[card] = true
                s.repeating = false
                s.begin_effects(player, target, data.powers[card], card)
                s.settle(data)
            act make_fast(Int player, Int card) { s.phase == 2 and !s.busy() and valid_player(player) and valid_card(card) and s.owner[card] == player and s.card_state[card] == 1 and !s.used[card] and !s.made_fast[card] and data.powers[card].speed == 1 and s.spirits[player].fast_used < s.spirits[player].fast_bonus + lightning_air(s.spirits[player]) }
                s.made_fast[card] = true
                s.spirits[player].fast_used = s.spirits[player].fast_used + 1
            act make_innate_fast(Int player) { s.phase == 2 and !s.busy() and valid_player(player) and innate_timing(s.spirits[player], 7, data) and !s.spirits[player].innate_fast and !s.spirits[player].innate_used and s.spirits[player].fast_used < s.spirits[player].fast_bonus + lightning_air(s.spirits[player]) }
                s.spirits[player].innate_fast = true
                s.spirits[player].fast_used = s.spirits[player].fast_used + 1
            act innate(Int player, Int target, Int level, Bool city) { (s.phase == 2 or s.phase == 7) and !s.busy() and valid_player(player) and !s.spirits[player].innate_used and (!city or (s.spirits[player].panel == 0 and level >= 2)) and level > 0 and level <= innate_level(s.spirits[player], data) and innate_timing(s.spirits[player], s.phase, data) and s.innate_target_ok(player, target, level, city, data) }
                let power = innate_power(s.spirits[player], level, city, data)
                if s.spirits[player].panel == 3 and !s.target_ok(power, player, target):
                    s.spirits[player].energy = s.spirits[player].energy - 1
                s.spirits[player].innate_used = true
                s.repeating = false
                s.begin_effects(player, target, power, -1)
                s.settle(data)
            # ASSUMPTION: p.19 step 3: an in-play Power can be repeated
            # before or after its normal use; both uses keep their own limit.
            act repeat_power(Int permission, Int card, Int target) { (s.phase == 2 or s.phase == 7) and !s.busy() and permission >= 0 and permission < s.permissions.size() and s.permissions[permission].remaining > 0 and valid_card(card) and s.owner[card] == s.permissions[permission].player and s.card_state[card] == 1 and ((s.phase == 2 and (data.powers[card].speed == 0 or s.made_fast[card])) or (s.phase == 7 and data.powers[card].speed == 1 and !s.made_fast[card])) and data.powers[card].cost <= s.permissions[permission].cost and s.card_target_ok(card, s.permissions[permission].player, target, data) }
                let player = s.permissions[permission].player
                if s.spirits[player].panel == 3 and !s.normal_card_target_ok(card, player, target, data):
                    s.spirits[player].energy = s.spirits[player].energy - 1
                s.permissions[permission].remaining = s.permissions[permission].remaining - 1
                s.repeat_player = player
                s.repeat_remaining = s.permissions[permission].remaining
                s.repeat_cost = s.permissions[permission].cost
                s.repeating = true
                s.begin_effects(player, target, data.powers[card], card)
                s.settle(data)
            act allocate_damage(Int piece, Int amount) { s.damage_left > 0 and s.cascade == -1 and piece >= 0 and piece < s.pieces.size() and s.pieces[piece].land == s.damage_land and s.pieces[piece].kind < 3 and amount > 0 and amount <= s.damage_left and amount <= s.health(piece) - s.pieces[piece].damage }
                s.hit(piece, amount)
                s.damage_left = s.damage_left - amount
                s.settle(data)
            act cascade_blight(Int land) { s.cascade >= 0 and valid_land(land) and s.adjacent[s.cascade * 16 + land] }
                s.blight(land, data)
                s.settle(data)
            act choose_spirit_land(Int land) { s.power_player >= 0 and s.gain_player == -1 and s.damage_left == 0 and s.cascade == -1 and s.effect_index < s.effects.size() and s.effects[s.effect_index].kind == 30 and valid_land(land) and s.count(land, 4, s.power_target) > 0 }
                s.power_target = land
                s.effect_left = 0
                s.settle(data)
            act gather_choice(Int mode) { s.power_player >= 0 and s.gain_player == -1 and s.damage_left == 0 and s.cascade == -1 and s.effect_index < s.effects.size() and s.effects[s.effect_index].kind == 27 and mode >= 0 and mode < 2 }
                let e = effect(7, 1, 1)
                if mode == 1:
                    e.amount = 2
                    e.pieces = 8
                    e.optional = true
                s.effects[s.effect_index] = e
                s.effect_left = e.amount
                s.settle(data)
            act choose_piece(Int piece, Int destination) { s.power_player >= 0 and s.cascade == -1 and s.damage_left == 0 and s.gain_player == -1 and s.effect_index < s.effects.size() and s.effect_left > 0 and piece >= 0 and piece < s.pieces.size() and ((s.effects[s.effect_index].kind == 7 and s.pieces[piece].land >= 0 and s.adjacent[s.pieces[piece].land * 16 + s.power_target] and s.eligible_piece(piece, s.effects[s.effect_index].pieces, s.pieces[piece].land)) or ((s.effects[s.effect_index].kind == 1 or s.effects[s.effect_index].kind == 2 or s.effects[s.effect_index].kind == 3 or s.effects[s.effect_index].kind == 8) and s.eligible_piece(piece, s.effects[s.effect_index].pieces, s.power_target))) and (s.effects[s.effect_index].kind != 8 or (valid_land(destination) and s.adjacent[s.power_target * 16 + destination])) }
                let e = s.effects[s.effect_index]
                if e.kind == 1 or e.kind == 2:
                    s.remove_piece(piece, e.kind == 1)
                if e.kind == 3:
                    if e.replacement == -1:
                        s.pieces[piece].kind = s.pieces[piece].kind - 1
                    else:
                        s.pieces[piece].kind = e.replacement
                    if s.pieces[piece].damage >= s.health(piece):
                        s.remove_piece(piece, true)
                if e.kind == 7:
                    s.pieces[piece].land = s.power_target
                if e.kind == 8:
                    if s.count(destination, 1, -1) + s.count(destination, 2, -1) > 0:
                        s.moved_to_buildings = s.moved_to_buildings + 1
                    s.pieces[piece].land = destination
                s.effect_left = s.effect_left - 1
                s.settle(data)
            act stop_optional() { s.power_player >= 0 and s.gain_player == -1 and s.damage_left == 0 and s.cascade == -1 and s.effect_index < s.effects.size() and s.effects[s.effect_index].optional }
                if s.effects[s.effect_index].kind == 30:
                    s.effect_index = s.effects.size()
                s.effect_left = 0
                s.settle(data)
            act gain_deck(Int deck) { s.gain_player >= 0 and s.gain_deck == -1 and deck >= 0 and deck < 2 }
                s.gain_deck = deck
            act draw_power(Int card) { s.gain_player >= 0 and s.gain_deck >= 0 and !s.must_forget and s.draw_count < 4 and card >= 32 and card < 90 and ((s.gain_deck == 0 and card < 68) or (s.gain_deck == 1 and card >= 68)) and s.owner[card] == -1 and s.card_state[card] == 0 }
                s.drawn[s.draw_count] = card
                s.draw_count = s.draw_count + 1
                s.card_state[card] = 3
            act reshuffle() { s.gain_player >= 0 and s.gain_deck >= 0 and !s.must_forget and s.draw_count < 4 and s.deck_available(0) == 0 and s.deck_available(2) > 0 }
                # ASSUMPTION: p.18 step 3: when fewer than four cards remain
                # after reshuffling, offer all remaining cards; do not stall.
                let i = 32
                while i < 90:
                    if s.owner[i] == -1 and s.card_state[i] == 2 and ((s.gain_deck == 0 and i < 68) or (s.gain_deck == 1 and i >= 68)):
                        s.card_state[i] = 0
                    i = i + 1
            act keep_power(Int index) { s.gain_player >= 0 and !s.must_forget and s.draw_count > 0 and (s.draw_count == 4 or (s.deck_available(0) == 0 and s.deck_available(2) == 0)) and index >= 0 and index < s.draw_count }
                let card = s.drawn[index]
                s.owner[card] = s.gain_player
                let i = 0
                while i < s.draw_count:
                    s.card_state[s.drawn[i]] = 2
                    i = i + 1
                s.card_state[card] = 0
                if s.gain_deck == 1:
                    s.must_forget = true
                else:
                    if s.growth_player >= 0:
                        s.growth_power = 0
                    s.gain_player = -1
                s.settle(data)
            act exhausted_power_deck() { s.gain_player >= 0 and s.gain_deck >= 0 and !s.must_forget and s.draw_count == 0 and s.deck_available(0) == 0 and s.deck_available(2) == 0 }
                s.growth_power = 0
                s.gain_player = -1
                s.settle(data)
            act forget(Int card) { s.gain_player >= 0 and s.must_forget and valid_card(card) and s.owner[card] == s.gain_player }
                if s.card_state[card] == 1:
                    let i = 0
                    while i < 8:
                        s.spirits[s.gain_player].elements[i] = s.spirits[s.gain_player].elements[i] - data.powers[card].elements[i]
                        i = i + 1
                s.owner[card] = -1
                s.card_state[card] = 2
                s.refresh_elements(s.gain_player, data)
                s.must_forget = false
                if s.growth_player >= 0:
                    s.growth_power = 0
                s.gain_player = -1
                s.settle(data)
            act finish_fast() { s.phase == 2 and !s.busy() }
                s.phase = 3
                if s.blighted:
                    s.destroy_player = 0
            act destroy_presence(Int piece) { s.phase == 3 and s.destroy_player >= 0 and piece >= 0 and piece < s.pieces.size() and s.pieces[piece].land >= 0 and s.pieces[piece].kind == 4 and s.pieces[piece].owner == s.destroy_player }
                s.remove_piece(piece, true)
                s.destroy_player = s.destroy_player + 1
                s.check_end()
                if s.destroy_player == 2:
                    s.destroy_player = -1
            act begin_fear() { s.phase == 3 and !s.busy() }
                s.phase = 4
                s.fear_player = 0
            act fear_effect(Int target, Int piece) { s.phase == 4 and !s.busy() and s.resolved_fear < s.earned and valid_land(target) and s.fear_legal(target, piece, data) }
                if s.fear_player == 0:
                    s.fear_terror = s.terror
                let entry = s.fears[s.resolved_fear] * 3 + minimum(s.fear_terror - 1, 2)
                if data.fear_kind[entry] == 0:
                    s.remove_piece(piece, false)
                if data.fear_kind[entry] == 1:
                    s.lands[target].defense = s.lands[target].defense + data.fear_amount[entry]
                if data.fear_kind[entry] == 2:
                    s.generate_fear(data.fear_amount[entry])
                if data.fear_kind[entry] == 3:
                    let i = 0
                    while i < 16:
                        s.lands[i].defense = s.lands[i].defense + data.fear_amount[entry]
                        i = i + 1
                s.advance_fear(data, entry)
                s.check_end()
            act skip_empty_fear() { s.phase == 4 and !s.busy() and s.resolved_fear < s.earned and !s.any_fear_target(data) }
                if s.fear_player == 0:
                    s.fear_terror = s.terror
                let entry = s.fears[s.resolved_fear] * 3 + minimum(s.fear_terror - 1, 2)
                s.advance_fear(data, entry)
            act begin_ravage() { s.phase == 4 and !s.busy() and s.resolved_fear == s.earned }
                s.phase = 5
            act ravage_land(Int land) { s.phase == 5 and !s.busy() and valid_land(land) and !s.lands[land].acted and s.matches(s.ravage, land, data) }
                s.ravage_start(land, data)
                s.settle(data)
            act begin_build() { s.phase == 5 and !s.busy() and s.all_ravaged(data) }
                s.phase = 6
                s.settle(data)
            act build_and_explore() { s.phase == 6 and !s.busy() }
                let i = 0
                while i < 16:
                    if s.matches(s.build, i, data):
                        s.build_land(i)
                    i = i + 1
                if s.deck_index == 12:
                    s.lose_pending = true
                    s.check_end()
                else:
                    s.explore = s.invaders[s.deck_index]
                    s.deck_index = s.deck_index + 1
                    s.explore_card(s.explore, data)
                    s.ravage = s.build
                    s.build = s.explore
                    s.explore = -1
                    s.phase = 7
                    s.check_end()
            act finish_slow() { s.phase == 7 and !s.busy() }
                s.clear_turn(data)

fun setup_game(Game g):
    g.choose_board(0, 0)
    g.choose_board(1, 1)
    g.choose_spirit(0, 4, 1)
    g.choose_spirit(1, 7, 12)
    g.choose_blight(0)
    let i = 0
    while i < 9:
        g.choose_fear(i)
        i = i + 1
    g.choose_invader(0)
    g.choose_invader(1)
    g.choose_invader(2)
    g.choose_invader(4)
    g.choose_invader(5)
    g.choose_invader(6)
    g.choose_invader(7)
    g.choose_invader(9)
    g.choose_invader(10)
    g.choose_invader(11)
    g.choose_invader(12)
    g.choose_invader(13)
    g.start()

