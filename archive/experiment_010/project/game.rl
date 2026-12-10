import collections.vector

# Gaia Project, English rulebook, copyright 2017; physical pages cited throughout.
# Planet types: Terra, Ice, Titanium, Swamp, Desert, Volcanic, Oxide, Gaia,
# Transdim, Lost = 0..9. Empty space = -1. Axial hex distance uses q,r,q+r.
# Factions: Terrans, Lantids, Xenos, Gleens, Taklons, Ambas, Hadsch Hallas,
# Ivits, Geodens, Bal T'aks, Firaks, Bescods, Nevlas, Itars = 0..13.
# Structures: absent, mine, trading station, lab, institute, income academy,
# QIC academy = 0..6. Lost-planet mine is represented separately.
fun low(Int a, Int b) -> Int:
    if a < b:
        return a
    return b

fun high(Int a, Int b) -> Int:
    if a > b:
        return a
    return b

fun magnitude(Int a) -> Int:
    if a < 0:
        return 0 - a
    return a

fun home(Int faction) -> Int:
    if faction < 2:
        return 0
    if faction < 4:
        return 4
    if faction < 6:
        return 3
    if faction < 8:
        return 6
    if faction < 10:
        return 5
    if faction < 12:
        return 2
    return 1

cls Cell:
    Int q
    Int r
    Int sector
    Int kind
    Int[2] building
    Bool[2] satellite
    Int[2] federation
    Int former
    Int station
    Int lost
    fun init():
        self.q = 0
        self.r = 0
        self.sector = 0
        let p = 0
        while p < 2:
            self.building[p] = 0
            self.satellite[p] = false
            self.federation[p] = 0
            p = p+1
        self.kind = -1
        self.former = -1
        self.station = -1
        self.lost = -1

fun distance(Cell a, Cell b) -> Int:
    return high(high(magnitude(a.q - b.q), magnitude(a.r - b.r)), magnitude(a.q + a.r - b.q - b.r))

cls Player:
    Int faction
    # Resource order: ore, credits, knowledge, QIC, charged power, VP, new power.
    Int[4] resource
    Int vp
    Int[4] power
    Int brain
    Int[6] research
    Int formers
    Int resting_formers
    Int booster
    Bool passed
    Bool[74] collected
    # Standard tiles: 0 absent, 1 active, 2 covered. Advanced tiles: owned flag.
    Int[9] standard
    Bool[15] advanced
    Int[7] token
    Int[7] green
    Bool[26] used
    Bool[10] seen_type
    Int federations
    Int satellites
    Int stations
    Int gaia_budget
    fun init():
        self.faction = 0
        self.formers = 0
        self.resting_formers = 0
        self.passed = false
        self.federations = 0
        self.satellites = 0
        self.stations = 0
        self.gaia_budget = 0
        let i = 0
        while i < 4:
            self.resource[i] = 0
            self.power[i] = 0
            i = i+1
        i = 0
        while i < 6:
            self.research[i] = 0
            i = i+1
        i = 0
        while i < 74:
            self.collected[i] = false
            i = i+1
        i = 0
        while i < 9:
            self.standard[i] = 0
            i = i+1
        i = 0
        while i < 15:
            self.advanced[i] = false
            i = i+1
        i = 0
        while i < 7:
            self.token[i] = 0
            self.green[i] = 0
            i = i+1
        i = 0
        while i < 26:
            self.used[i] = false
            i = i+1
        i = 0
        while i < 10:
            self.seen_type[i] = false
            i = i+1
        self.vp = 10
        self.brain = -1
        self.booster = -1

cls TechChoice:
    Int tile
    Int cover
    Int track
    Int flip
    Int lost
    Int qic

cls Payment:
    Int[3] bowl
    Bool brain

cls World:
    Player[2] player
    Cell[133] cell
    Int phase
    Int turn
    Int first
    Int round
    Bool acted
    Int passive
    Int return_phase
    Int placement
    Int[6] placement_order
    Int placements
    Int[10] booster_owner
    Int[9] standard_stock
    Int[9] standard_layout
    Int[4] passive_queue
    Int passive_count
    Int[6] advanced_slot
    Int[6] token_stock
    Int top_token
    Int[6] rounds
    Int[2] finals
    Bool[10] shared_used
    Int winner
    fun init():
        self.player[0].init()
        self.player[1].init()
        self.phase = 0
        self.turn = 0
        self.first = 0
        self.round = 0
        self.acted = false
        self.return_phase = 0
        self.placement = 0
        self.placements = 0
        self.passive_count = 0
        let index = 0
        while index < 133:
            self.cell[index].init()
            index = index+1
        index = 0
        while index < 6:
            self.placement_order[index] = 0
            index = index+1
        index = 0
        while index < 4:
            self.passive_queue[index] = 0
            index = index+1
        index = 0
        while index < 10:
            self.shared_used[index] = false
            index = index+1
        self.passive = -1
        self.winner = -1
        self.top_token = 4
        let i = 0
        while i < 10:
            self.booster_owner[i] = -2
            if i < 5:
                self.booster_owner[i] = -1
            i = i + 1
        i = 0
        while i < 9:
            self.standard_stock[i] = 4
            self.standard_layout[i] = i
            i = i + 1
        i = 0
        while i < 6:
            self.token_stock[i] = 3
            self.advanced_slot[i] = i
            self.rounds[i] = i
            i = i + 1
        self.token_stock[4] = 2
        self.finals[0] = 0
        self.finals[1] = 1
        self.cell[0].q = -2
        self.cell[0].r = -5
        self.cell[0].sector = 0
        self.cell[0].kind = -1
        self.cell[1].q = -1
        self.cell[1].r = -5
        self.cell[1].sector = 0
        self.cell[1].kind = -1
        self.cell[2].q = 0
        self.cell[2].r = -5
        self.cell[2].sector = 0
        self.cell[2].kind = -1
        self.cell[3].q = -3
        self.cell[3].r = -4
        self.cell[3].sector = 0
        self.cell[3].kind = -1
        self.cell[4].q = -2
        self.cell[4].r = -4
        self.cell[4].sector = 0
        self.cell[4].kind = -1
        self.cell[5].q = -1
        self.cell[5].r = -4
        self.cell[5].sector = 0
        self.cell[5].kind = 0
        self.cell[6].q = 0
        self.cell[6].r = -4
        self.cell[6].sector = 0
        self.cell[6].kind = 8
        self.cell[7].q = -4
        self.cell[7].r = -3
        self.cell[7].sector = 0
        self.cell[7].kind = -1
        self.cell[8].q = -3
        self.cell[8].r = -3
        self.cell[8].sector = 0
        self.cell[8].kind = 3
        self.cell[9].q = -2
        self.cell[9].r = -3
        self.cell[9].sector = 0
        self.cell[9].kind = -1
        self.cell[10].q = -1
        self.cell[10].r = -3
        self.cell[10].sector = 0
        self.cell[10].kind = -1
        self.cell[11].q = 0
        self.cell[11].r = -3
        self.cell[11].sector = 0
        self.cell[11].kind = -1
        self.cell[12].q = -4
        self.cell[12].r = -2
        self.cell[12].sector = 0
        self.cell[12].kind = 4
        self.cell[13].q = -3
        self.cell[13].r = -2
        self.cell[13].sector = 0
        self.cell[13].kind = -1
        self.cell[14].q = -2
        self.cell[14].r = -2
        self.cell[14].sector = 0
        self.cell[14].kind = -1
        self.cell[15].q = -1
        self.cell[15].r = -2
        self.cell[15].sector = 0
        self.cell[15].kind = 5
        self.cell[16].q = -4
        self.cell[16].r = -1
        self.cell[16].sector = 0
        self.cell[16].kind = -1
        self.cell[17].q = -3
        self.cell[17].r = -1
        self.cell[17].sector = 0
        self.cell[17].kind = -1
        self.cell[18].q = -2
        self.cell[18].r = -1
        self.cell[18].sector = 0
        self.cell[18].kind = 6
        self.cell[19].q = -5
        self.cell[19].r = 0
        self.cell[19].sector = 1
        self.cell[19].kind = 2
        self.cell[20].q = -4
        self.cell[20].r = 0
        self.cell[20].sector = 1
        self.cell[20].kind = -1
        self.cell[21].q = -3
        self.cell[21].r = 0
        self.cell[21].sector = 1
        self.cell[21].kind = -1
        self.cell[22].q = -6
        self.cell[22].r = 1
        self.cell[22].sector = 1
        self.cell[22].kind = 5
        self.cell[23].q = -5
        self.cell[23].r = 1
        self.cell[23].sector = 1
        self.cell[23].kind = -1
        self.cell[24].q = -4
        self.cell[24].r = 1
        self.cell[24].sector = 1
        self.cell[24].kind = 1
        self.cell[25].q = -3
        self.cell[25].r = 1
        self.cell[25].sector = 1
        self.cell[25].kind = 4
        self.cell[26].q = -7
        self.cell[26].r = 2
        self.cell[26].sector = 1
        self.cell[26].kind = -1
        self.cell[27].q = -6
        self.cell[27].r = 2
        self.cell[27].sector = 1
        self.cell[27].kind = -1
        self.cell[28].q = -5
        self.cell[28].r = 2
        self.cell[28].sector = 1
        self.cell[28].kind = -1
        self.cell[29].q = -4
        self.cell[29].r = 2
        self.cell[29].sector = 1
        self.cell[29].kind = -1
        self.cell[30].q = -3
        self.cell[30].r = 2
        self.cell[30].sector = 1
        self.cell[30].kind = -1
        self.cell[31].q = -7
        self.cell[31].r = 3
        self.cell[31].sector = 1
        self.cell[31].kind = -1
        self.cell[32].q = -6
        self.cell[32].r = 3
        self.cell[32].sector = 1
        self.cell[32].kind = 3
        self.cell[33].q = -5
        self.cell[33].r = 3
        self.cell[33].sector = 1
        self.cell[33].kind = -1
        self.cell[34].q = -4
        self.cell[34].r = 3
        self.cell[34].sector = 1
        self.cell[34].kind = 8
        self.cell[35].q = -7
        self.cell[35].r = 4
        self.cell[35].sector = 1
        self.cell[35].kind = -1
        self.cell[36].q = -6
        self.cell[36].r = 4
        self.cell[36].sector = 1
        self.cell[36].kind = 6
        self.cell[37].q = -5
        self.cell[37].r = 4
        self.cell[37].sector = 1
        self.cell[37].kind = -1
        self.cell[38].q = 0
        self.cell[38].r = -2
        self.cell[38].sector = 2
        self.cell[38].kind = 8
        self.cell[39].q = 1
        self.cell[39].r = -2
        self.cell[39].sector = 2
        self.cell[39].kind = -1
        self.cell[40].q = 2
        self.cell[40].r = -2
        self.cell[40].sector = 2
        self.cell[40].kind = -1
        self.cell[41].q = -1
        self.cell[41].r = -1
        self.cell[41].sector = 2
        self.cell[41].kind = -1
        self.cell[42].q = 0
        self.cell[42].r = -1
        self.cell[42].sector = 2
        self.cell[42].kind = -1
        self.cell[43].q = 1
        self.cell[43].r = -1
        self.cell[43].sector = 2
        self.cell[43].kind = -1
        self.cell[44].q = 2
        self.cell[44].r = -1
        self.cell[44].sector = 2
        self.cell[44].kind = 2
        self.cell[45].q = -2
        self.cell[45].r = 0
        self.cell[45].sector = 2
        self.cell[45].kind = -1
        self.cell[46].q = -1
        self.cell[46].r = 0
        self.cell[46].sector = 2
        self.cell[46].kind = 7
        self.cell[47].q = 0
        self.cell[47].r = 0
        self.cell[47].sector = 2
        self.cell[47].kind = -1
        self.cell[48].q = 1
        self.cell[48].r = 0
        self.cell[48].sector = 2
        self.cell[48].kind = 1
        self.cell[49].q = 2
        self.cell[49].r = 0
        self.cell[49].sector = 2
        self.cell[49].kind = -1
        self.cell[50].q = -2
        self.cell[50].r = 1
        self.cell[50].sector = 2
        self.cell[50].kind = -1
        self.cell[51].q = -1
        self.cell[51].r = 1
        self.cell[51].sector = 2
        self.cell[51].kind = -1
        self.cell[52].q = 0
        self.cell[52].r = 1
        self.cell[52].sector = 2
        self.cell[52].kind = -1
        self.cell[53].q = 1
        self.cell[53].r = 1
        self.cell[53].sector = 2
        self.cell[53].kind = -1
        self.cell[54].q = -2
        self.cell[54].r = 2
        self.cell[54].sector = 2
        self.cell[54].kind = -1
        self.cell[55].q = -1
        self.cell[55].r = 2
        self.cell[55].sector = 2
        self.cell[55].kind = 0
        self.cell[56].q = 0
        self.cell[56].r = 2
        self.cell[56].sector = 2
        self.cell[56].kind = 4
        self.cell[57].q = -3
        self.cell[57].r = 3
        self.cell[57].sector = 3
        self.cell[57].kind = 2
        self.cell[58].q = -2
        self.cell[58].r = 3
        self.cell[58].sector = 3
        self.cell[58].kind = -1
        self.cell[59].q = -1
        self.cell[59].r = 3
        self.cell[59].sector = 3
        self.cell[59].kind = -1
        self.cell[60].q = -4
        self.cell[60].r = 4
        self.cell[60].sector = 3
        self.cell[60].kind = -1
        self.cell[61].q = -3
        self.cell[61].r = 4
        self.cell[61].sector = 3
        self.cell[61].kind = 6
        self.cell[62].q = -2
        self.cell[62].r = 4
        self.cell[62].sector = 3
        self.cell[62].kind = -1
        self.cell[63].q = -1
        self.cell[63].r = 4
        self.cell[63].sector = 3
        self.cell[63].kind = -1
        self.cell[64].q = -5
        self.cell[64].r = 5
        self.cell[64].sector = 3
        self.cell[64].kind = -1
        self.cell[65].q = -4
        self.cell[65].r = 5
        self.cell[65].sector = 3
        self.cell[65].kind = -1
        self.cell[66].q = -3
        self.cell[66].r = 5
        self.cell[66].sector = 3
        self.cell[66].kind = -1
        self.cell[67].q = -2
        self.cell[67].r = 5
        self.cell[67].sector = 3
        self.cell[67].kind = 3
        self.cell[68].q = -1
        self.cell[68].r = 5
        self.cell[68].sector = 3
        self.cell[68].kind = 0
        self.cell[69].q = -5
        self.cell[69].r = 6
        self.cell[69].sector = 3
        self.cell[69].kind = 1
        self.cell[70].q = -4
        self.cell[70].r = 6
        self.cell[70].sector = 3
        self.cell[70].kind = 5
        self.cell[71].q = -3
        self.cell[71].r = 6
        self.cell[71].sector = 3
        self.cell[71].kind = -1
        self.cell[72].q = -2
        self.cell[72].r = 6
        self.cell[72].sector = 3
        self.cell[72].kind = -1
        self.cell[73].q = -5
        self.cell[73].r = 7
        self.cell[73].sector = 3
        self.cell[73].kind = -1
        self.cell[74].q = -4
        self.cell[74].r = 7
        self.cell[74].sector = 3
        self.cell[74].kind = -1
        self.cell[75].q = -3
        self.cell[75].r = 7
        self.cell[75].sector = 3
        self.cell[75].kind = -1
        self.cell[76].q = 3
        self.cell[76].r = -7
        self.cell[76].sector = 4
        self.cell[76].kind = 1
        self.cell[77].q = 4
        self.cell[77].r = -7
        self.cell[77].sector = 4
        self.cell[77].kind = -1
        self.cell[78].q = 5
        self.cell[78].r = -7
        self.cell[78].sector = 4
        self.cell[78].kind = 8
        self.cell[79].q = 2
        self.cell[79].r = -6
        self.cell[79].sector = 4
        self.cell[79].kind = -1
        self.cell[80].q = 3
        self.cell[80].r = -6
        self.cell[80].sector = 4
        self.cell[80].kind = -1
        self.cell[81].q = 4
        self.cell[81].r = -6
        self.cell[81].sector = 4
        self.cell[81].kind = -1
        self.cell[82].q = 5
        self.cell[82].r = -6
        self.cell[82].sector = 4
        self.cell[82].kind = 6
        self.cell[83].q = 1
        self.cell[83].r = -5
        self.cell[83].sector = 4
        self.cell[83].kind = -1
        self.cell[84].q = 2
        self.cell[84].r = -5
        self.cell[84].sector = 4
        self.cell[84].kind = 7
        self.cell[85].q = 3
        self.cell[85].r = -5
        self.cell[85].sector = 4
        self.cell[85].kind = -1
        self.cell[86].q = 4
        self.cell[86].r = -5
        self.cell[86].sector = 4
        self.cell[86].kind = -1
        self.cell[87].q = 5
        self.cell[87].r = -5
        self.cell[87].sector = 4
        self.cell[87].kind = -1
        self.cell[88].q = 1
        self.cell[88].r = -4
        self.cell[88].sector = 4
        self.cell[88].kind = -1
        self.cell[89].q = 2
        self.cell[89].r = -4
        self.cell[89].sector = 4
        self.cell[89].kind = -1
        self.cell[90].q = 3
        self.cell[90].r = -4
        self.cell[90].sector = 4
        self.cell[90].kind = -1
        self.cell[91].q = 4
        self.cell[91].r = -4
        self.cell[91].sector = 4
        self.cell[91].kind = -1
        self.cell[92].q = 1
        self.cell[92].r = -3
        self.cell[92].sector = 4
        self.cell[92].kind = -1
        self.cell[93].q = 2
        self.cell[93].r = -3
        self.cell[93].sector = 4
        self.cell[93].kind = 5
        self.cell[94].q = 3
        self.cell[94].r = -3
        self.cell[94].sector = 4
        self.cell[94].kind = -1
        self.cell[95].q = 5
        self.cell[95].r = -4
        self.cell[95].sector = 5
        self.cell[95].kind = -1
        self.cell[96].q = 6
        self.cell[96].r = -4
        self.cell[96].sector = 5
        self.cell[96].kind = 8
        self.cell[97].q = 7
        self.cell[97].r = -4
        self.cell[97].sector = 5
        self.cell[97].kind = -1
        self.cell[98].q = 4
        self.cell[98].r = -3
        self.cell[98].sector = 5
        self.cell[98].kind = -1
        self.cell[99].q = 5
        self.cell[99].r = -3
        self.cell[99].sector = 5
        self.cell[99].kind = -1
        self.cell[100].q = 6
        self.cell[100].r = -3
        self.cell[100].sector = 5
        self.cell[100].kind = 0
        self.cell[101].q = 7
        self.cell[101].r = -3
        self.cell[101].sector = 5
        self.cell[101].kind = -1
        self.cell[102].q = 3
        self.cell[102].r = -2
        self.cell[102].sector = 5
        self.cell[102].kind = -1
        self.cell[103].q = 4
        self.cell[103].r = -2
        self.cell[103].sector = 5
        self.cell[103].kind = -1
        self.cell[104].q = 5
        self.cell[104].r = -2
        self.cell[104].sector = 5
        self.cell[104].kind = -1
        self.cell[105].q = 6
        self.cell[105].r = -2
        self.cell[105].sector = 5
        self.cell[105].kind = -1
        self.cell[106].q = 7
        self.cell[106].r = -2
        self.cell[106].sector = 5
        self.cell[106].kind = 4
        self.cell[107].q = 3
        self.cell[107].r = -1
        self.cell[107].sector = 5
        self.cell[107].kind = -1
        self.cell[108].q = 4
        self.cell[108].r = -1
        self.cell[108].sector = 5
        self.cell[108].kind = -1
        self.cell[109].q = 5
        self.cell[109].r = -1
        self.cell[109].sector = 5
        self.cell[109].kind = 7
        self.cell[110].q = 6
        self.cell[110].r = -1
        self.cell[110].sector = 5
        self.cell[110].kind = 8
        self.cell[111].q = 3
        self.cell[111].r = 0
        self.cell[111].sector = 5
        self.cell[111].kind = -1
        self.cell[112].q = 4
        self.cell[112].r = 0
        self.cell[112].sector = 5
        self.cell[112].kind = -1
        self.cell[113].q = 5
        self.cell[113].r = 0
        self.cell[113].sector = 5
        self.cell[113].kind = -1
        self.cell[114].q = 2
        self.cell[114].r = 1
        self.cell[114].sector = 6
        self.cell[114].kind = -1
        self.cell[115].q = 3
        self.cell[115].r = 1
        self.cell[115].sector = 6
        self.cell[115].kind = -1
        self.cell[116].q = 4
        self.cell[116].r = 1
        self.cell[116].sector = 6
        self.cell[116].kind = -1
        self.cell[117].q = 1
        self.cell[117].r = 2
        self.cell[117].sector = 6
        self.cell[117].kind = -1
        self.cell[118].q = 2
        self.cell[118].r = 2
        self.cell[118].sector = 6
        self.cell[118].kind = 7
        self.cell[119].q = 3
        self.cell[119].r = 2
        self.cell[119].sector = 6
        self.cell[119].kind = -1
        self.cell[120].q = 4
        self.cell[120].r = 2
        self.cell[120].sector = 6
        self.cell[120].kind = -1
        self.cell[121].q = 0
        self.cell[121].r = 3
        self.cell[121].sector = 6
        self.cell[121].kind = 8
        self.cell[122].q = 1
        self.cell[122].r = 3
        self.cell[122].sector = 6
        self.cell[122].kind = -1
        self.cell[123].q = 2
        self.cell[123].r = 3
        self.cell[123].sector = 6
        self.cell[123].kind = -1
        self.cell[124].q = 3
        self.cell[124].r = 3
        self.cell[124].sector = 6
        self.cell[124].kind = 3
        self.cell[125].q = 4
        self.cell[125].r = 3
        self.cell[125].sector = 6
        self.cell[125].kind = -1
        self.cell[126].q = 0
        self.cell[126].r = 4
        self.cell[126].sector = 6
        self.cell[126].kind = -1
        self.cell[127].q = 1
        self.cell[127].r = 4
        self.cell[127].sector = 6
        self.cell[127].kind = 7
        self.cell[128].q = 2
        self.cell[128].r = 4
        self.cell[128].sector = 6
        self.cell[128].kind = -1
        self.cell[129].q = 3
        self.cell[129].r = 4
        self.cell[129].sector = 6
        self.cell[129].kind = -1
        self.cell[130].q = 0
        self.cell[130].r = 5
        self.cell[130].sector = 6
        self.cell[130].kind = -1
        self.cell[131].q = 1
        self.cell[131].r = 5
        self.cell[131].sector = 6
        self.cell[131].kind = -1
        self.cell[132].q = 2
        self.cell[132].r = 5
        self.cell[132].sector = 6
        self.cell[132].kind = 2

# All open physical-component values are centralized here.
# PLACEHOLDER: Gaia-Project-Rules-CG.0609sm2_1.pdf pp.6,10,20-21; procedure d3. Missing faction fields
# cycle independently in faction order, skipping stated Terran values.
fun initial_resource(Int f, Int kind) -> Int:
    if f == 0:
        if kind == 0:
            return 4
        if kind == 1:
            return 15
        if kind == 2:
            return 3
        return 1
    return 1 + (f - 1) % 3

fun initial_power(Int f, Int bowl) -> Int:
    if f == 0:
        if bowl < 2:
            return 4
        return 0
    return 1 + ((f - 1) * 3 + bowl) % 3

# PLACEHOLDER: Gaia-Project-Rules-CG.0609sm2_1.pdf p.6; d3, starting track levels cycle 0,1 in
# faction/track order, skipping Terrans Gaia=1 and Ivits all=0.
# The cycle already gives Bal T'aks Navigation=0, respecting p.21.
fun initial_track(Int f, Int track) -> Int:
    if f == 7:
        return 0
    if f == 0 and track == 3:
        return 1
    let preceding = f * 6 + track
    if f > 0 or track > 3:
        preceding = preceding - 1
    if f > 7:
        preceding = preceding - 6
    return preceding % 2

# PLACEHOLDER: Gaia-Project-Rules-CG.0609sm2_1.pdf pp.6,10,20-21; d3. Income icons on faction boards
# missing from the PDF: base ore/credits/knowledge amounts and one icon per
# uncovered mine, trading-station, lab, institute slot. Values cycle 1,2,3;
# missing icon categories cycle ore,credits,knowledge,QIC,power,VP (p.24).
# Terran mine slots visibly produce ore; trading slots credits; labs knowledge.
fun board_income_amount(Int f, Int slot) -> Int:
    if f == 0 and slot == 0:
        return 1
    if f == 2 and slot == 18:
        return 1
    let index = f*19+slot-1
    if f > 2:
        index = index-1
    return 1 + index % 3

fun board_income_kind(Int f, Int slot) -> Int:
    if slot < 3:
        return slot
    if f == 0:
        if slot < 11:
            return 0
        if slot < 15:
            return 1
        if slot < 18:
            return 2
    let index = 1 + (f-1)*16 + slot-3
    if f > 2:
        index = index - 1
    if f == 0:
        index = 0
    return index % 6

# PLACEHOLDER: Gaia-Project-Rules-CG.0609sm2_1.pdf p.7; d3. Neutral final-scoring targets in tile order:
# 1,2,3,1,2,8; satellites=8 is stated and skipped in the cycle.
fun neutral_target(Int tile) -> Int:
    if tile == 5:
        return 8
    return 1 + tile % 3

fun count_buildings(World w, Int p, Int kind) -> Int:
    let n = 0
    let i = 0
    while i < 133:
        if w.cell[i].building[p] == kind:
            n = n + 1
        i = i + 1
    return n

fun has_pi(World w, Int p) -> Bool:
    return count_buildings(w, p, 4) > 0

fun colonized(World w, Int p, Int i) -> Bool:
    return w.cell[i].building[p] > 0 or w.cell[i].lost == p

fun types(World w, Int p) -> Int:
    let seen : Bool[10]
    let i = 0
    while i < 133:
        if colonized(w, p, i):
            if (w.cell[i].building[1-p] == 0 and w.cell[i].lost != 1-p) or w.player[p].faction != 1:
                if w.cell[i].kind >= 0:
                    seen[w.cell[i].kind] = true
        i = i + 1
    let n = 0
    i = 0
    while i < 10:
        if seen[i]:
            n = n + 1
        i = i + 1
    return n

fun gaia_count(World w, Int p) -> Int:
    let n = 0
    let i = 0
    while i < 133:
        if w.cell[i].kind == 7 and w.cell[i].building[p] > 0:
            if w.player[p].faction != 1 or (w.cell[i].building[1-p] == 0 and w.cell[i].lost != 1-p):
                n = n + 1
        i = i + 1
    return n

fun sectors(World w, Int p) -> Int:
    let seen : Bool[7]
    let n = 0
    let i = 0
    while i < 133:
        if colonized(w, p, i):
            seen[w.cell[i].sector] = true
        i = i + 1
    i = 0
    while i < 7:
        if seen[i]:
            n = n + 1
        i = i + 1
    return n

fun token_count(Player p) -> Int:
    let i = 0
    let n = 0
    while i < 7:
        n = n + p.token[i]
        i = i + 1
    return n

fun gain(World w, Int p, Int kind, Int amount):
    let effect_kind = kind
    let remaining = amount
    if effect_kind < 4:
        if effect_kind == 3 and w.player[p].faction == 3 and count_buildings(w,p,6) == 0:
            effect_kind = 0
        if effect_kind == 3:
            remaining = low(remaining,30-w.player[0].resource[3]-w.player[1].resource[3])
        w.player[p].resource[effect_kind] = w.player[p].resource[effect_kind] + remaining
        if effect_kind == 1:
            w.player[p].resource[effect_kind] = low(30, w.player[p].resource[effect_kind])
        if effect_kind == 0 or effect_kind == 2:
            w.player[p].resource[effect_kind] = low(15, w.player[p].resource[effect_kind])
    else if effect_kind == 5:
        w.player[p].vp = w.player[p].vp + remaining
    else if effect_kind == 6:
        let total = 0
        let k = 0
        while k < 4:
            total = total + w.player[0].power[k] + w.player[1].power[k]
            k = k+1
        w.player[p].power[0] = w.player[p].power[0] + low(remaining,50-total)
    else:
        while remaining > 0:
            if w.player[p].power[0] > 0:
                w.player[p].power[0] = w.player[p].power[0] - 1
                w.player[p].power[1] = w.player[p].power[1] + 1
            else if w.player[p].brain == 0:
                w.player[p].brain = 1
            else if w.player[p].power[1] > 0:
                w.player[p].power[1] = w.player[p].power[1] - 1
                w.player[p].power[2] = w.player[p].power[2] + 1
            else if w.player[p].brain == 1:
                w.player[p].brain = 2
            remaining = remaining - 1

# ASSUMPTION: Gaia-Project-Rules-CG.0609sm2_1.pdf pp.9,20, step3: when a brainstone and ordinary tokens
# share a bowl, charge ordinary tokens first for every charging effect.
fun power_value(World w, Int p, Int i) -> Int:
    let b = w.cell[i].building[p]
    let v = 0
    if b == 1 or w.cell[i].lost == p or w.cell[i].station == p:
        v = 1
    if b == 2 or b == 3:
        v = 2
    if b >= 4:
        v = 3
        if w.player[p].standard[2] == 1:
            v = 4
    if b > 0 and w.player[p].faction == 11 and has_pi(w,p) and w.cell[i].kind == 2:
        v = v + 1
    return v

fun base_range(Player p) -> Int:
    let level = p.research[1]
    if level < 2:
        return 1
    if level < 4:
        return 2
    return level - 1

fun reachable(World w, Int p, Int target, Int extra) -> Bool:
    let i = 0
    while i < 133:
        if colonized(w,p,i) or w.cell[i].station == p:
            if distance(w.cell[i],w.cell[target]) <= base_range(w.player[p]) + extra:
                return true
        i = i + 1
    return false

fun terraform_steps(Int home_type, Int target_type) -> Int:
    let d = magnitude(home_type - target_type)
    return low(d, 7 - d)

fun ore_per_step(Player p) -> Int:
    if p.research[0] < 2:
        return 3
    if p.research[0] == 2:
        return 2
    return 1

fun spendable(World w, Int p, Int amount, Bool brain) -> Bool:
    let each = 1
    if w.player[p].faction == 12 and has_pi(w,p):
        each = 2
    if brain:
        if w.player[p].brain != 2:
            return false
        return amount > 0 and w.player[p].power[2] * each + 3 >= amount
    return w.player[p].power[2] * each >= amount

fun spend(World w, Int p, Int amount, Bool brain):
    if brain:
        w.player[p].brain = 0
        amount = high(0,amount - 3)
    let each = 1
    if w.player[p].faction == 12 and has_pi(w,p):
        each = 2
    let n = (amount + each - 1) / each
    w.player[p].power[2] = w.player[p].power[2] - n
    w.player[p].power[0] = w.player[p].power[0] + n

fun payment_valid(Player p, Payment pay, Int total) -> Bool:
    let n = 0
    let i = 0
    while i < 3:
        if pay.bowl[i] < 0 or pay.bowl[i] > p.power[i]:
            return false
        n = n + pay.bowl[i]
        i = i + 1
    if pay.brain:
        if p.brain < 0 or p.brain > 2:
            return false
        n = n + 1
    return n == total

fun discard_payment(World w, Int p, Payment pay, Bool gaia):
    let i = 0
    while i < 3:
        w.player[p].power[i] = w.player[p].power[i] - pay.bowl[i]
        if gaia:
            w.player[p].power[3] = w.player[p].power[3] + pay.bowl[i]
        i = i + 1
    if pay.brain:
        w.player[p].brain = -1
        if gaia:
            w.player[p].brain = 3

fun round_event(World w, Int p, Int event, Int n):
    if w.round > 0 and w.round <= 6:
        let tile = w.rounds[w.round - 1]
        # Tiles in p.24 description order; duplicate trading/Gaia/big tiles.
        if tile == 0 and event == 0:
            gain(w,p,5,2*n)
        if (tile == 1 or tile == 2) and event == 1:
            gain(w,p,5,(tile+2)*n)
        if (tile == 3 or tile == 4) and event == 2:
            gain(w,p,5,5*n)
        if (tile == 5 or tile == 6) and event == 3:
            gain(w,p,5,(tile-2)*n)
        if tile == 7 and event == 4:
            gain(w,p,5,2*n)
        if tile == 8 and event == 5:
            gain(w,p,5,5*n)
        if tile == 9 and event == 6:
            gain(w,p,5,2*n)

fun passive_offer(World w, Int builder, Int target):
    let p = 1 - builder
    let v = 0
    let i = 0
    while i < 133:
        if colonized(w,p,i) and distance(w.cell[i],w.cell[target]) <= 2:
            v = high(v,power_value(w,p,i))
        i = i + 1
    if v > 0:
        if w.phase == 6:
            w.passive_queue[w.passive_count] = v
            w.passive_count = w.passive_count + 1
        else:
            w.passive = v
            w.return_phase = w.phase
            w.phase = 6

fun token_reward(World w, Int p, Int tile):
    if tile == 0:
        gain(w,p,5,12)
    if tile == 1:
        gain(w,p,5,8)
        gain(w,p,3,1)
    if tile == 2:
        gain(w,p,5,8)
        gain(w,p,6,2)
    if tile == 3:
        gain(w,p,5,7)
        gain(w,p,0,2)
    if tile == 4:
        gain(w,p,5,6)
        gain(w,p,2,2)
    if tile == 5:
        gain(w,p,5,7)
        gain(w,p,1,6)
    if tile == 6:
        gain(w,p,0,1)
        gain(w,p,2,1)
        gain(w,p,1,2)

fun take_token(World w, Int p, Int tile):
    w.player[p].token[tile] = w.player[p].token[tile] + 1
    if tile != 0:
        w.player[p].green[tile] = w.player[p].green[tile] + 1
    token_reward(w,p,tile)
    round_event(w,p,5,1)

fun valid_flip(Player p, Int tile) -> Bool:
    if tile < 0 or tile > 6:
        return false
    return p.green[tile] > 0

fun can_advance(World w, Int p, Int track, Int flip, Int lost, Int qic) -> Bool:
    if track < 0 or track > 5:
        return false
    let level = w.player[p].research[track]
    if level >= 5:
        return false
    if track == 1 and w.player[p].faction == 9 and !has_pi(w,p):
        return false
    if level == 4:
        if !valid_flip(w.player[p],flip) or w.player[1-p].research[track] == 5:
            return false
        if track == 1:
            if w.player[p].satellites >= 23:
                return false
            if lost < 0 or lost >= 133 or qic < 0 or qic > w.player[p].resource[3]:
                return false
            if w.cell[lost].kind != -1 or w.cell[lost].satellite[0] or w.cell[lost].satellite[1] or w.cell[lost].station != -1:
                return false
            # New navigation level already gives range four.
            let copy = w
            copy.player[p].research[1] = 5
            if !reachable(copy,p,lost,2*qic):
                return false
    return true

fun mine_events(World w, Int p, Int i, Int steps):
    round_event(w,p,0,1)
    round_event(w,p,6,steps)
    if w.cell[i].kind == 7 and (w.player[p].faction != 1 or (w.cell[i].building[1-p] == 0 and w.cell[i].lost != 1-p)):
        round_event(w,p,3,1)
        if w.player[p].standard[6] == 1:
            gain(w,p,5,3)
        if w.player[p].faction == 3:
            gain(w,p,5,2)
    if w.player[p].advanced[13]:
        gain(w,p,5,3)
    if w.player[p].faction == 8 and has_pi(w,p):
        if !w.player[p].seen_type[w.cell[i].kind]:
            gain(w,p,2,3)
    w.player[p].seen_type[w.cell[i].kind] = true
    passive_offer(w,p,i)

fun advance(World w, Int p, Int track, Int flip, Int lost, Int qic):
    w.player[p].research[track] = w.player[p].research[track] + 1
    let level = w.player[p].research[track]
    if level == 5:
        w.player[p].green[flip] = w.player[p].green[flip] - 1
    if level == 3:
        gain(w,p,4,3)
    if track == 0:
        if level == 1 or level == 4:
            gain(w,p,0,2)
        if level == 5:
            take_token(w,p,w.top_token)
            w.top_token = -1
    if track == 1:
        if level == 1 or level == 3:
            gain(w,p,3,1)
        if level == 5:
            w.player[p].resource[3] = w.player[p].resource[3] - qic
            w.cell[lost].kind = 9
            w.cell[lost].lost = p
            w.player[p].satellites = w.player[p].satellites + 1
            enlarge_federation(w,p,lost)
            mine_events(w,p,lost,0)
    if track == 2:
        let n = 1
        if level > 2:
            n = 2
        if level == 5:
            n = 4
        gain(w,p,3,n)
    if track == 3:
        if level == 1 or level == 3 or level == 4:
            w.player[p].formers = w.player[p].formers + 1
        if level == 2:
            gain(w,p,6,3)
        if level == 5:
            gain(w,p,5,4+gaia_count(w,p))
    if track == 4 and level == 5:
        gain(w,p,0,3)
        gain(w,p,1,6)
        gain(w,p,4,6)
    if track == 5 and level == 5:
        gain(w,p,2,9)
    round_event(w,p,4,1)
    if w.player[p].advanced[1]:
        gain(w,p,5,2)

fun tech_legal(World w, Int p, TechChoice choice) -> Bool:
    if choice.tile < 0 or choice.tile > 23 or choice.track < -1 or choice.track > 5:
        return false
    if choice.tile < 9:
        if w.player[p].standard[choice.tile] != 0 or w.standard_stock[choice.tile] == 0:
            return false
        let position = 0
        let i = 0
        while i < 9:
            if w.standard_layout[i] == choice.tile:
                position = i
            i = i+1
        if position < 6 and choice.track != -1 and choice.track != position:
            return false
    else:
        let tile = choice.tile - 9
        let slot = -1
        let i = 0
        while i < 6:
            if w.advanced_slot[i] == tile:
                slot = i
            i = i + 1
        if slot == -1:
            return false
        if w.player[p].research[slot] < 4 or !valid_flip(w.player[p],choice.flip):
            return false
        if choice.cover < 0 or choice.cover > 8:
            return false
        if w.player[p].standard[choice.cover] != 1:
            return false
    if choice.track >= 0:
        let copy = w
        if choice.tile == 0:
            gain(copy,p,0,1)
            gain(copy,p,3,1)
        if choice.tile >= 9:
            copy.player[p].green[choice.flip] = copy.player[p].green[choice.flip] - 1
        if !can_advance(copy,p,choice.track,choice.flip,choice.lost,choice.qic):
            # A standard tile under an exhausted track can still be acquired.
            let restricted = false
            if choice.tile < 9:
                let i = 0
                while i < 6:
                    if w.standard_layout[i] == choice.tile:
                        restricted = true
                    i = i+1
            if !restricted:
                return false
    return true

fun gain_tech(World w, Int p, TechChoice choice):
    let tile = choice.tile
    if tile < 9:
        w.player[p].standard[tile] = 1
        w.standard_stock[tile] = w.standard_stock[tile] - 1
        if tile == 0:
            gain(w,p,0,1)
            gain(w,p,3,1)
        if tile == 1:
            gain(w,p,2,types(w,p))
        if tile == 3:
            gain(w,p,5,7)
    else:
        tile = tile - 9
        w.player[p].advanced[tile] = true
        w.player[p].standard[choice.cover] = 2
        w.player[p].green[choice.flip] = w.player[p].green[choice.flip] - 1
        let i = 0
        while i < 6:
            if w.advanced_slot[i] == tile:
                w.advanced_slot[i] = -1
            i = i + 1
        if tile == 3:
            gain(w,p,5,2*mines_including_lost(w,p))
        if tile == 5:
            gain(w,p,0,sectors(w,p))
        if tile == 7:
            gain(w,p,5,2*gaia_count(w,p))
        if tile == 8:
            gain(w,p,5,4*count_buildings(w,p,2))
        if tile == 9:
            gain(w,p,5,2*sectors(w,p))
        if tile == 11:
            gain(w,p,5,5*token_count(w.player[p]))
    if choice.track >= 0:
        if can_advance(w,p,choice.track,choice.flip,choice.lost,choice.qic):
            advance(w,p,choice.track,choice.flip,choice.lost,choice.qic)

fun init_faction(World w, Int p, Int f):
    w.player[p].faction = f
    let i = 0
    while i < 4:
        w.player[p].resource[i] = initial_resource(f,i)
        i = i + 1
    i = 0
    while i < 3:
        w.player[p].power[i] = initial_power(f,i)
        i = i + 1
    if f == 3:
        let cubes = w.player[p].resource[3]
        w.player[p].resource[3] = 0
        gain(w,p,0,cubes)
    if f == 4:
        w.player[p].brain = 0
    i = 0
    while i < 6:
        let level = initial_track(f,i)
        if level == 1:
            # The level-one bonuses are the same as during play, without VP.
            w.player[p].research[i] = 1
            if i == 0:
                gain(w,p,0,2)
            if i == 1 or i == 2:
                gain(w,p,3,1)
            if i == 3:
                w.player[p].formers = 1
        i = i + 1

fun placement_plan(World w):
    let i = 0
    # Clockwise first mine, reverse second mine, Xenos third, Ivits last (p.19).
    while i < 4:
        let p = i
        if i >= 2:
            p = 3-i
        if w.player[p].faction != 7:
            w.placement_order[w.placements] = p
            w.placements = w.placements + 1
        i = i + 1
    i = 0
    while i < 2:
        if w.player[i].faction == 2:
            w.placement_order[w.placements] = i
            w.placements = w.placements + 1
        i = i + 1
    i = 0
    while i < 2:
        if w.player[i].faction == 7:
            w.placement_order[w.placements] = i
            w.placements = w.placements + 1
        i = i + 1
    w.turn = w.placement_order[0]

cls Income:
    Int kind
    Int amount

fun income_item(World w, Int p, Int id) -> Income:
    let item : Income
    let f = w.player[p].faction
    if id < 19:
        let active = id < 3
        if id >= 3 and id < 11:
            active = id - 3 < count_buildings(w,p,1)
        if id >= 11 and id < 15:
            let b = 2
            if f == 11:
                b = 3
            active = id - 11 < count_buildings(w,p,b)
        if id >= 15 and id < 18:
            let b = 3
            if f == 11:
                b = 2
            active = id - 15 < count_buildings(w,p,b)
        if id == 18:
            active = has_pi(w,p)
        if active:
            item.kind = board_income_kind(f,id)
            item.amount = board_income_amount(f,id)
            if id == 18 and f == 2:
                item.kind = 3
                item.amount = 1
    if id == 19 and count_buildings(w,p,5) > 0:
        item.kind = 2
        item.amount = 2
    let b = w.player[p].booster
    if id == 30:
        if b == 0 or b == 2 or b == 5 or b == 7:
            item.kind = 0
            item.amount = 1
        if b == 1 or b == 3:
            item.kind = 1
            item.amount = 2
        if b == 4 or b == 8:
            item.kind = 4
            item.amount = 2
            if b == 8:
                item.amount = 4
        if b == 6:
            item.kind = 2
            item.amount = 1
        if b == 9:
            item.kind = 1
            item.amount = 4
    if id == 31:
        if b == 0:
            item.kind = 2
            item.amount = 1
        if b == 1:
            item.kind = 3
            item.amount = 1
        if b == 2:
            item.kind = 6
            item.amount = 2
    if id == 40 and w.player[p].standard[4] == 1:
        item.kind = 0
        item.amount = 1
    if id == 41 and w.player[p].standard[4] == 1:
        item.kind = 4
        item.amount = 1
    if id == 42 and w.player[p].standard[5] == 1:
        item.kind = 2
        item.amount = 1
    if id == 43 and w.player[p].standard[5] == 1:
        item.kind = 1
        item.amount = 1
    if id == 44 and w.player[p].standard[7] == 1:
        item.kind = 1
        item.amount = 4
    let e = w.player[p].research[4]
    if e > 0 and e < 5:
        if id == 70:
            item.kind = 1
            item.amount = high(2,e)
        if id == 71 and e >= 2:
            item.kind = 0
            item.amount = 1
            if e == 4:
                item.amount = 2
        if id == 72:
            item.kind = 4
            item.amount = e
    if id == 73:
        let s = w.player[p].research[5]
        if s < 5:
            item.kind = 2
            item.amount = s
    return item

fun income_done(World w, Int p) -> Bool:
    let i = 0
    while i < 74:
        if !w.player[p].collected[i] and income_item(w,p,i).amount > 0:
            return false
        i = i + 1
    return true

fun begin_round(World w):
    w.round = w.round + 1
    w.turn = 0
    w.phase = 3
    let p = 0
    while p < 2:
        w.player[p].passed = false
        let i = 0
        while i < 74:
            w.player[p].collected[i] = false
            i = i + 1
        i = 0
        while i < 26:
            w.player[p].used[i] = false
            i = i + 1
        p = p + 1
    let i = 0
    while i < 10:
        w.shared_used[i] = false
        i = i + 1
    w.acted = false

fun start_gaia(World w, Int p):
    w.player[p].gaia_budget = 0
    if w.player[p].faction == 0 and has_pi(w,p):
        w.player[p].gaia_budget = w.player[p].power[3]
    w.player[p].formers = w.player[p].formers + w.player[p].resting_formers
    w.player[p].resting_formers = 0
    let i = 0
    while i < 133:
        if w.cell[i].former == p and w.cell[i].kind == 8:
            w.cell[i].kind = 7
        i = i + 1

fun mine_legal(World w, Int p, Int i, Int qic, Int steps_free, Int range_extra) -> Bool:
    if i < 0 or i >= 133 or qic < 0 or qic > w.player[p].resource[3]:
        return false
    if count_buildings(w,p,1) >= 8 or w.cell[i].building[p] != 0 or w.cell[i].lost == p:
        return false
    let shared = w.cell[i].building[1-p] > 0 or w.cell[i].lost == 1-p
    if shared and w.player[p].faction != 1:
        return false
    if w.cell[i].kind < 0 or w.cell[i].kind == 8:
        return false
    if w.cell[i].former != -1 and w.cell[i].former != p:
        return false
    if w.cell[i].former != p and !reachable(w,p,i,2*qic+range_extra):
        return false
    let ore = 1
    let cube = qic
    if !shared:
        if w.cell[i].kind == 7 and w.cell[i].former != p:
            if w.player[p].faction == 3:
                ore = ore + 1
            else:
                cube = cube + 1
        if w.cell[i].kind < 7:
            ore = ore + high(0,terraform_steps(home(w.player[p].faction),w.cell[i].kind)-steps_free)*ore_per_step(w.player[p])
    return w.player[p].resource[0] >= ore and w.player[p].resource[1] >= 2 and w.player[p].resource[3] >= cube

fun enlarge_federation(World w, Int p, Int i):
    let j = 0
    while j < 133:
        if distance(w.cell[i],w.cell[j]) == 1 and w.cell[j].federation[p] > 0:
            w.cell[i].federation[p] = w.cell[j].federation[p]
        j = j + 1

fun build_mine(World w, Int p, Int i, Int qic, Int steps_free):
    let steps = 0
    let ore = 1
    let cube = qic
    let shared = w.cell[i].building[1-p] > 0 or w.cell[i].lost == 1-p
    if !shared:
        if w.cell[i].kind == 7 and w.cell[i].former != p:
            if w.player[p].faction == 3:
                ore = ore + 1
            else:
                cube = cube + 1
        if w.cell[i].kind < 7:
            steps = terraform_steps(home(w.player[p].faction),w.cell[i].kind)
            ore = ore + high(0,steps-steps_free)*ore_per_step(w.player[p])
    w.player[p].resource[0] = w.player[p].resource[0] - ore
    w.player[p].resource[1] = w.player[p].resource[1] - 2
    w.player[p].resource[3] = w.player[p].resource[3] - cube
    w.cell[i].building[p] = 1
    if w.cell[i].former == p:
        w.cell[i].former = -1
        w.player[p].formers = w.player[p].formers + 1
    enlarge_federation(w,p,i)
    if shared and has_pi(w,p):
        gain(w,p,2,2)
    mine_events(w,p,i,steps)

fun gaia_cost(Player p) -> Int:
    if p.research[3] < 3:
        return 6
    if p.research[3] == 3:
        return 4
    return 3

fun gaia_legal(World w, Int p, Int i, Int qic, Payment pay, Int extra) -> Bool:
    if i < 0 or i >= 133 or qic < 0 or qic > w.player[p].resource[3]:
        return false
    if w.cell[i].kind != 8 or w.cell[i].former != -1 or w.player[p].formers == 0:
        return false
    if w.player[p].research[3] == 0 or !reachable(w,p,i,2*qic+extra):
        return false
    return payment_valid(w.player[p],pay,gaia_cost(w.player[p]))

fun start_project(World w, Int p, Int i, Int qic, Payment pay):
    discard_payment(w,p,pay,true)
    w.player[p].resource[3] = w.player[p].resource[3] - qic
    w.player[p].formers = w.player[p].formers - 1
    w.cell[i].former = p

fun upgrade_ore(Int building) -> Int:
    if building == 2:
        return 2
    if building == 3:
        return 3
    if building == 4:
        return 4
    return 6

fun upgrade_credit(World w, Int p, Int i, Int b) -> Int:
    if b == 3:
        return 5
    if b == 2:
        let j = 0
        while j < 133:
            if colonized(w,1-p,j) and distance(w.cell[i],w.cell[j]) <= 2:
                return 3
            j = j + 1
    return 6

fun upgrade_legal(World w, Int p, Int i, Int b, TechChoice tech) -> Bool:
    if i < 0 or i >= 133 or b < 2 or b > 6:
        return false
    if w.cell[i].building[p] == 0 or w.cell[i].lost == p:
        return false
    if w.player[p].faction == 1 and (w.cell[i].building[1-p] > 0 or w.cell[i].lost == 1-p):
        return false
    let old = w.cell[i].building[p]
    let f = w.player[p].faction
    let branch = old == 1 and b == 2
    if old == 2:
        if f == 11:
            branch = b == 3 or b == 5 or b == 6
        else:
            branch = b == 3 or b == 4
    if old == 3:
        if f == 11:
            branch = b == 4
        else:
            branch = b == 5 or b == 6
    if !branch:
        return false
    let limit = 1
    if b == 2:
        limit = 4
    if b == 3:
        limit = 3
    if count_buildings(w,p,b) >= limit:
        return false
    if w.player[p].resource[0] < upgrade_ore(b) or w.player[p].resource[1] < upgrade_credit(w,p,i,b):
        return false
    if b == 3 or b == 5 or b == 6:
        let copy = w
        copy.cell[i].building[p] = b
        copy.player[p].resource[0] = copy.player[p].resource[0] - upgrade_ore(b)
        copy.player[p].resource[1] = copy.player[p].resource[1] - upgrade_credit(w,p,i,b)
        return tech_legal(copy,p,tech)
    return true

fun do_upgrade(World w, Int p, Int i, Int b, TechChoice tech):
    w.player[p].resource[0] = w.player[p].resource[0] - upgrade_ore(b)
    w.player[p].resource[1] = w.player[p].resource[1] - upgrade_credit(w,p,i,b)
    w.cell[i].building[p] = b
    if b == 2:
        round_event(w,p,1,1)
        if w.player[p].advanced[14]:
            gain(w,p,5,3)
    if b >= 4:
        round_event(w,p,2,1)
    if b == 4 and w.player[p].faction == 3:
        take_token(w,p,6)
    if b == 3 or b == 5 or b == 6:
        gain_tech(w,p,tech)
    passive_offer(w,p,i)

# Federation validation uses a node-weighted Steiner dynamic program over the
# selected structures. Empty cells cost one satellite; colonized planets cost
# zero. It minimizes over subsets meeting the required power value, precisely
# allowing a redundant planet when it does not add a satellite (pp.14-15).
fun federation_minimum(World w, Int p, Bool[133] chosen, Bool extension) -> Int:
    let terminal : Vector<Int>
    let weights : Vector<Int>
    let group : Int[133]
    let allowed : Bool[133]
    let node_cost : Int[133]
    let i = 0
    while i < 133:
        group[i] = -1
        let own = colonized(w,p,i) or w.cell[i].station == p
        allowed[i] = w.cell[i].kind == -1 or (own and chosen[i])
        node_cost[i] = 1
        if own:
            node_cost[i] = 0
        if w.cell[i].federation[p] > 0:
            allowed[i] = extension
            node_cost[i] = 0
        if !extension:
            let j = 0
            while j < 133:
                if w.cell[j].federation[p] > 0 and distance(w.cell[i],w.cell[j]) <= 1:
                    allowed[i] = false
                j = j + 1
        i = i + 1
    i = 0
    while i < 133:
        if chosen[i] and (colonized(w,p,i) or w.cell[i].station == p) and w.cell[i].federation[p] == 0 and group[i] == -1:
            let label = terminal.size()
            terminal.append(i)
            group[i] = label
            let changed = true
            while changed:
                changed = false
                let j = 0
                while j < 133:
                    if chosen[j] and (colonized(w,p,j) or w.cell[j].station == p) and w.cell[j].federation[p] == 0 and group[j] == -1:
                        let k = 0
                        while k < 133:
                            if group[k] == label and distance(w.cell[j],w.cell[k]) == 1:
                                group[j] = label
                                changed = true
                            k = k+1
                    j = j+1
            let value = 0
            let j = 0
            while j < 133:
                if group[j] == label:
                    value = value+power_value(w,p,j)
                j = j+1
            weights.append(value)
        i = i+1
    # An Ivits extension treats its entire existing connected federation as
    # one required terminal, and includes its current power in the threshold.
    let old_value = 0
    let anchor = -1
    if extension:
        i = 0
        while i < 133:
            if w.cell[i].federation[p] > 0:
                old_value = old_value + power_value(w,p,i)
                anchor = i
            i = i + 1
        if anchor >= 0:
            terminal.append(anchor)
            weights.append(old_value)
    let t = terminal.size()
    if t == 0:
        return 1000
    let size = 1
    i = 0
    while i < t:
        size = size * 2
        i = i + 1
    let dp : Vector<Int>
    dp.resize(size*133)
    i = 0
    while i < size*133:
        dp.set(i,1000)
        i = i + 1
    i = 0
    let bit = 1
    while i < t:
        let j = 0
        while j < 133:
            if group[j] == i or terminal.get(i) == j:
                dp.set(bit*133+j,0)
            j = j+1
        bit = bit*2
        i = i + 1
    let threshold = 7
    if w.player[p].faction == 2 and has_pi(w,p):
        threshold = 6
    if w.player[p].faction == 7:
        threshold = 7*(w.player[p].federations+1)
    let best = 1000
    let mask = 1
    while mask < size:
        let sub = (mask-1) & mask
        while sub > 0:
            let other = mask ^ sub
            i = 0
            while i < 133:
                if allowed[i]:
                    let v = dp.get(sub*133+i)+dp.get(other*133+i)-node_cost[i]
                    if v < dp.get(mask*133+i):
                        dp.set(mask*133+i,v)
                i = i + 1
            sub = (sub-1) & mask
        # Dijkstra on 133 nodes; all weights are zero or one.
        let visited : Bool[133]
        let iteration = 0
        while iteration < 133:
            let next = -1
            let cost = 1000
            i = 0
            while i < 133:
                if allowed[i] and !visited[i] and dp.get(mask*133+i) < cost:
                    cost = dp.get(mask*133+i)
                    next = i
                i = i + 1
            if next >= 0:
                visited[next] = true
                i = 0
                while i < 133:
                    if allowed[i] and distance(w.cell[next],w.cell[i]) == 1:
                        if cost + node_cost[i] < dp.get(mask*133+i):
                            dp.set(mask*133+i,cost+node_cost[i])
                    i = i + 1
            iteration = iteration + 1
        let value = 0
        i = 0
        bit = 1
        while i < t:
            if (mask & bit) != 0:
                value = value + weights.get(i)
            bit = bit*2
            i = i + 1
        let required_anchor = true
        if extension:
            required_anchor = (mask & (size/2)) != 0
        if value >= threshold and required_anchor:
            i = 0
            while i < 133:
                best = low(best,dp.get(mask*133+i))
                i = i + 1
        mask = mask + 1
    return best

fun federation_legal(World w, Int p, Bool[133] chosen, Int token, Payment pay) -> Bool:
    if token < 0 or token > 5:
        return false
    if w.token_stock[token] == 0:
        return false
    let extension = w.player[p].faction == 7 and w.player[p].federations > 0
    let count = 0
    let new_planets = 0
    let satellites = 0
    let value = 0
    let root = -1
    let i = 0
    while i < 133:
        if chosen[i]:
            if w.cell[i].federation[p] > 0 and !extension:
                return false
            if colonized(w,p,i) or w.cell[i].station == p:
                value = value + power_value(w,p,i)
                if w.cell[i].federation[p] == 0:
                    new_planets = new_planets+1
            else:
                if w.cell[i].kind != -1 or w.cell[i].satellite[p]:
                    return false
                satellites = satellites + 1
            if !extension:
                let j = 0
                while j < 133:
                    if w.cell[j].federation[p] > 0 and distance(w.cell[i],w.cell[j]) <= 1:
                        return false
                    j = j + 1
            count = count + 1
            root = i
        i = i + 1
    if extension and new_planets == 0:
        return false
    if root < 0 or w.player[p].satellites + satellites > 23:
        return false
    if w.player[p].faction == 7:
        if w.player[p].resource[3] < satellites:
            return false
    else if !payment_valid(w.player[p],pay,satellites):
        return false
    let network = chosen
    if extension:
        i = 0
        while i < 133:
            if w.cell[i].federation[p] > 0:
                network[i] = true
                if !chosen[i]:
                    value = value + power_value(w,p,i)
            i = i + 1
    # Every directly adjacent own structure is necessarily connected.
    i = 0
    while i < 133:
        if (colonized(w,p,i) or w.cell[i].station == p) and !network[i]:
            let j = 0
            while j < 133:
                if network[j] and distance(w.cell[i],w.cell[j]) == 1:
                    return false
                j = j + 1
        i = i + 1
    let seen : Bool[133]
    seen[root] = true
    let changed = true
    while changed:
        changed = false
        i = 0
        while i < 133:
            if network[i] and !seen[i]:
                let j = 0
                while j < 133:
                    if seen[j] and distance(w.cell[i],w.cell[j]) == 1:
                        seen[i] = true
                        changed = true
                    j = j + 1
            i = i + 1
    i = 0
    while i < 133:
        if network[i] and !seen[i]:
            return false
        i = i + 1
    let threshold = 7
    if w.player[p].faction == 2 and has_pi(w,p):
        threshold = 6
    if w.player[p].faction == 7:
        threshold = 7*(w.player[p].federations+1)
    if value < threshold:
        return false
    return federation_minimum(w,p,chosen,extension) == satellites

fun form_federation(World w, Int p, Bool[133] chosen, Int token, Payment pay):
    let satellites = 0
    w.player[p].federations = w.player[p].federations + 1
    let label = w.player[p].federations
    if w.player[p].faction == 7:
        label = 1
    let i = 0
    while i < 133:
        if chosen[i]:
            w.cell[i].federation[p] = label
            if !colonized(w,p,i) and w.cell[i].station != p:
                w.cell[i].satellite[p] = true
                satellites = satellites + 1
        i = i + 1
    w.player[p].satellites = w.player[p].satellites + satellites
    if w.player[p].faction == 7:
        w.player[p].resource[3] = w.player[p].resource[3] - satellites
    else:
        discard_payment(w,p,pay,false)
    w.token_stock[token] = w.token_stock[token] - 1
    take_token(w,p,token)

fun final_metric(World w, Int p, Int tile) -> Int:
    if tile == 2:
        return types(w,p)
    if tile == 3:
        return gaia_count(w,p)
    if tile == 4:
        return sectors(w,p)
    if tile == 5:
        let lost_marker = 0
        let i = 0
        while i < 133:
            if w.cell[i].lost == p:
                lost_marker = 1
            i = i + 1
        return w.player[p].satellites - lost_marker + w.player[p].stations
    let n = 0
    let i = 0
    while i < 133:
        if colonized(w,p,i):
            if tile == 1 or w.cell[i].federation[p] > 0:
                n = n + 1
        i = i + 1
    return n

fun final_points(Int own, Int opponent, Int neutral) -> Int:
    let rank = 0
    let tied = 1
    if opponent > own:
        rank = rank + 1
    if neutral > own:
        rank = rank + 1
    if opponent == own:
        tied = tied + 1
    if neutral == own:
        tied = tied + 1
    let total = 0
    let i = 0
    while i < tied:
        total = total + 18 - 6*(rank+i)
        i = i + 1
    return total/tied

fun finish_game(World w):
    let p = 0
    while p < 2:
        let i = 0
        while i < 6:
            gain(w,p,5,4*high(0,w.player[p].research[i]-2))
            i = i + 1
        gain(w,p,5,(w.player[p].resource[0]+w.player[p].resource[1]+w.player[p].resource[2])/3)
        i = 0
        while i < 2:
            let t = w.finals[i]
            gain(w,p,5,final_points(final_metric(w,p,t),final_metric(w,1-p,t),neutral_target(t)))
            i = i + 1
        p = p + 1
    w.winner = 2
    if w.player[0].vp > w.player[1].vp:
        w.winner = 0
    if w.player[1].vp > w.player[0].vp:
        w.winner = 1
    w.phase = 7

fun pass_score(World w, Int p):
    let b = w.player[p].booster
    if b == 5:
        let lost = 0
        let i = 0
        while i < 133:
            if w.cell[i].lost == p:
                lost = 1
            i = i + 1
        gain(w,p,5,count_buildings(w,p,1)+lost)
    if b == 6:
        gain(w,p,5,3*count_buildings(w,p,3))
    if b == 7:
        gain(w,p,5,2*count_buildings(w,p,2))
    if b == 8:
        gain(w,p,5,4*(count_buildings(w,p,4)+count_buildings(w,p,5)+count_buildings(w,p,6)))
    if b == 9:
        gain(w,p,5,gaia_count(w,p))
    if w.player[p].advanced[0]:
        gain(w,p,5,3*token_count(w.player[p]))
    if w.player[p].advanced[4]:
        gain(w,p,5,3*count_buildings(w,p,3))
    if w.player[p].advanced[6]:
        gain(w,p,5,types(w,p))

fun next_turn(World w):
    w.acted = false
    if !w.player[1-w.turn].passed:
        w.turn = 1-w.turn

fun pass_turn(World w, Int booster):
    let p = w.turn
    pass_score(w,p)
    if !w.player[1-p].passed:
        w.first = p
    w.booster_owner[w.player[p].booster] = -1
    w.player[p].booster = booster
    if booster >= 0:
        w.booster_owner[booster] = p
    w.player[p].passed = true
    if w.player[0].passed and w.player[1].passed:
        if w.round == 6:
            finish_game(w)
        else:
            begin_round(w)
    else:
        next_turn(w)

fun main_ready(World w) -> Bool:
    return w.phase == 5 and !w.acted and !w.player[w.turn].passed

# ASSUMPTION: Gaia-Project-Rules-CG.0609sm2_1.pdf pp.3,9, step2: if the
# 50 normal-power or 30 QIC supply is exhausted, gain only the available tokens,
# reusing the charging procedure's stop-at-capacity rule. Track markers and
# action/record markers represent state and never impose an extra action limit.
# ASSUMPTION: Gaia-Project-Rules-CG.0609sm2_1.pdf p.13, step3: 'may advance' permits declining the research
# advancement of a tech tile; use track=-1. Mandatory tile acquisition is kept.
# ASSUMPTION: Gaia-Project-Rules-CG.0609sm2_1.pdf pp.14-15, step2: automatic adjacency enlargements apply
# also to the Lost Planet and to a connected chain of new federation structures.
# ASSUMPTION: Gaia-Project-Rules-CG.0609sm2_1.pdf pp.20-21, step3: Bescods swap upgrade branches and their
# corresponding structure incomes, while the printed structure costs in p.13
# stay attached to the named building.
# ASSUMPTION: Gaia-Project-Rules-CG.0609sm2_1.pdf pp.20-21, step3: the Geodens' seen-type record includes
# all planets colonized before their institute, as the parenthesis requires.
# ASSUMPTION: Gaia-Project-Rules-CG.0609sm2_1.pdf p.20, step3: an Ivits extension must stay connected to
# its original federation, keeps its label, and uses its current power value.
# ASSUMPTION: Gaia-Project-Rules-CG.0609sm2_1.pdf p.22, step2: the Lost Planet requires an available
# satellite marker from the same personal supply as federation satellites.

@classes
act play() -> Game:
    frm w : World
    while w.phase != 7:
        actions:
            act arrange(Int group, Int slot, Int tile) {w.phase == 0 and arrangement_legal(w,group,slot,tile)}
                arrange_tiles(w,group,slot,tile)

            act choose_factions(Int faction0, Int faction1) {w.phase == 0 and faction0 >= 0 and faction0 < 14 and faction1 >= 0 and faction1 < 14 and faction0/2 != faction1/2}
                init_faction(w,0,faction0)
                init_faction(w,1,faction1)
                placement_plan(w)
                w.phase = 1

            act place_initial(Int cell) {w.phase == 1 and cell >= 0 and cell < 133 and w.cell[cell].kind == home(w.player[w.turn].faction) and w.cell[cell].building[0] == 0 and w.cell[cell].building[1] == 0}
                let p = w.turn
                let b = 1
                if w.player[p].faction == 7:
                    b = 4
                w.cell[cell].building[p] = b
                w.player[p].seen_type[w.cell[cell].kind] = true
                w.placement = w.placement + 1
                if w.placement == w.placements:
                    w.phase = 2
                    w.turn = 1
                else:
                    w.turn = w.placement_order[w.placement]

            act initial_booster(Int tile) {w.phase == 2 and tile >= 0 and tile < 10 and w.booster_owner[tile] == -1}
                w.player[w.turn].booster = tile
                w.booster_owner[tile] = w.turn
                if w.turn == 1:
                    w.turn = 0
                else:
                    begin_round(w)

            act income(Int source) {w.phase == 3 and source >= 0 and source < 74 and !w.player[w.turn].collected[source] and income_item(w,w.turn,source).amount > 0}
                let item = income_item(w,w.turn,source)
                gain(w,w.turn,item.kind,item.amount)
                w.player[w.turn].collected[source] = true

            act finish_income() {w.phase == 3 and income_done(w,w.turn)}
                if w.turn == 0:
                    w.turn = 1
                else:
                    w.turn = 0
                    w.phase = 4
                    start_gaia(w,0)

            act terran_gaia_exchange(Int kind) {w.phase == 4 and w.player[w.turn].faction == 0 and has_pi(w,w.turn) and kind >= 0 and kind < 4 and w.player[w.turn].gaia_budget >= exchange_cost(kind)}
                w.player[w.turn].gaia_budget = w.player[w.turn].gaia_budget - exchange_cost(kind)
                gain(w,w.turn,kind,1)

            act itar_gaia_tech(TechChoice choice) {w.phase == 4 and w.player[w.turn].faction == 13 and has_pi(w,w.turn) and w.player[w.turn].power[3] >= 4 and tech_legal(w,w.turn,choice)}
                w.player[w.turn].power[3] = w.player[w.turn].power[3] - 4
                gain_tech(w,w.turn,choice)

            act finish_gaia() {w.phase == 4}
                let p = w.turn
                let bowl = 0
                if w.player[p].faction == 0:
                    bowl = 1
                w.player[p].power[bowl] = w.player[p].power[bowl] + w.player[p].power[3]
                w.player[p].power[3] = 0
                if w.player[p].brain == 3:
                    w.player[p].brain = bowl
                w.player[p].gaia_budget = 0
                if p == 0:
                    w.turn = 1
                    start_gaia(w,1)
                else:
                    w.turn = w.first
                    w.phase = 5

            act mine(Int cell, Int qic) {main_ready(w) and mine_legal(w,w.turn,cell,qic,0,0)}
                w.acted = true
                build_mine(w,w.turn,cell,qic,0)

            act gaia_project(Int cell, Int qic, Payment payment) {main_ready(w) and gaia_legal(w,w.turn,cell,qic,payment,0)}
                start_project(w,w.turn,cell,qic,payment)
                w.acted = true

            act upgrade(Int cell, Int building, TechChoice choice) {main_ready(w) and upgrade_legal(w,w.turn,cell,building,choice)}
                w.acted = true
                do_upgrade(w,w.turn,cell,building,choice)

            act research(Int track, Int flip, Int lost, Int qic) {main_ready(w) and w.player[w.turn].resource[2] >= 4 and can_advance(w,w.turn,track,flip,lost,qic)}
                w.player[w.turn].resource[2] = w.player[w.turn].resource[2] - 4
                w.acted = true
                advance(w,w.turn,track,flip,lost,qic)

            act federation(Bool[133] selected, Int token, Payment payment) {main_ready(w) and federation_legal(w,w.turn,selected,token,payment)}
                form_federation(w,w.turn,selected,token,payment)
                w.acted = true

            act power_action(Int space, Bool brain, Int cell, Int qic) {main_ready(w) and power_action_legal(w,w.turn,space,brain,cell,qic)}
                spend(w,w.turn,power_cost(space),brain)
                w.shared_used[space] = true
                w.acted = true
                if space == 0:
                    gain(w,w.turn,2,3)
                if space == 1:
                    build_mine(w,w.turn,cell,qic,2)
                if space == 2:
                    gain(w,w.turn,0,2)
                if space == 3:
                    gain(w,w.turn,1,7)
                if space == 4:
                    gain(w,w.turn,2,2)
                if space == 5:
                    build_mine(w,w.turn,cell,qic,1)
                if space == 6:
                    gain(w,w.turn,6,2)

            act qic_tech(TechChoice choice) {main_ready(w) and !w.shared_used[7] and w.player[w.turn].resource[3] >= 4 and qic_tech_legal(w,w.turn,choice)}
                w.player[w.turn].resource[3] = w.player[w.turn].resource[3] - 4
                w.shared_used[7] = true
                w.acted = true
                gain_tech(w,w.turn,choice)

            act qic_rescore(Int token) {main_ready(w) and token >= 0 and token < 7 and !w.shared_used[8] and w.player[w.turn].resource[3] >= 3 and w.player[w.turn].token[token] > 0}
                w.player[w.turn].resource[3] = w.player[w.turn].resource[3] - 3
                w.shared_used[8] = true
                token_reward(w,w.turn,token)
                w.acted = true

            act qic_types() {main_ready(w) and !w.shared_used[9] and w.player[w.turn].resource[3] >= 2}
                w.player[w.turn].resource[3] = w.player[w.turn].resource[3] - 2
                w.shared_used[9] = true
                gain(w,w.turn,5,3+types(w,w.turn))
                w.acted = true

            act special_resource(Int source) {main_ready(w) and special_resource_legal(w,w.turn,source)}
                w.player[w.turn].used[source] = true
                special_resource(w,w.turn,source)
                w.acted = true

            act booster_mine(Int cell, Int qic) {main_ready(w) and !w.player[w.turn].used[24] and booster_mine_legal(w,w.turn,cell,qic)}
                w.player[w.turn].used[24] = true
                w.acted = true
                let free = 0
                if w.player[w.turn].booster == 3:
                    free = 1
                build_mine(w,w.turn,cell,qic,free)

            act booster_gaia(Int cell, Int qic, Payment payment) {main_ready(w) and w.player[w.turn].booster == 4 and !w.player[w.turn].used[24] and gaia_legal(w,w.turn,cell,qic,payment,3)}
                w.player[w.turn].used[24] = true
                w.acted = true
                start_project(w,w.turn,cell,qic,payment)

            act ambas_swap(Int mine_cell, Int institute_cell) {main_ready(w) and w.player[w.turn].faction == 5 and !w.player[w.turn].used[25] and mine_cell >= 0 and mine_cell < 133 and institute_cell >= 0 and institute_cell < 133 and w.cell[mine_cell].building[w.turn] == 1 and w.cell[institute_cell].building[w.turn] == 4}
                w.cell[mine_cell].building[w.turn] = 4
                w.cell[institute_cell].building[w.turn] = 1
                w.player[w.turn].used[25] = true
                w.acted = true

            act firaks_downgrade(Int cell, Int track, Int flip, Int lost, Int qic) {main_ready(w) and w.player[w.turn].faction == 10 and has_pi(w,w.turn) and count_buildings(w,w.turn,2) < 4 and cell >= 0 and cell < 133 and w.cell[cell].building[w.turn] == 3 and can_advance(w,w.turn,track,flip,lost,qic)}
                w.cell[cell].building[w.turn] = 2
                w.acted = true
                round_event(w,w.turn,1,1)
                if w.player[w.turn].advanced[14]:
                    gain(w,w.turn,5,3)
                advance(w,w.turn,track,flip,lost,qic)
                passive_offer(w,w.turn,cell)

            act bescods_research(Int track, Int flip, Int lost, Int qic) {main_ready(w) and bescods_legal(w,w.turn,track,flip,lost,qic)}
                w.player[w.turn].used[25] = true
                w.acted = true
                advance(w,w.turn,track,flip,lost,qic)

            act ivits_station(Int cell, Int qic) {main_ready(w) and w.player[w.turn].faction == 7 and has_pi(w,w.turn) and !w.player[w.turn].used[25] and w.player[w.turn].stations < 6 and cell >= 0 and cell < 133 and w.cell[cell].kind == -1 and w.cell[cell].station == -1 and qic >= 0 and qic <= w.player[w.turn].resource[3] and reachable(w,w.turn,cell,2*qic)}
                w.cell[cell].station = w.turn
                w.player[w.turn].resource[3] = w.player[w.turn].resource[3] - qic
                w.player[w.turn].stations = w.player[w.turn].stations + 1
                w.player[w.turn].used[25] = true
                enlarge_federation(w,w.turn,cell)
                w.acted = true

            act convert(Int conversion, Bool brain, Bool credits) {w.phase == 5 and conversion_legal(w,w.turn,conversion,brain,credits)}
                convert(w,w.turn,conversion,brain,credits)

            act burn(Bool move_brain, Bool discard_brain) {w.phase == 5 and burn_legal(w.player[w.turn],move_brain,discard_brain)}
                burn(w,w.turn,move_brain,discard_brain)

            act passive_charge(Bool accept, Bool gain_first) {w.phase == 6}
                resolve_passive(w,accept,gain_first)

            act end_turn() {w.phase == 5 and w.acted}
                next_turn(w)

            act pass_round(Int booster) {main_ready(w) and pass_legal(w,booster)}
                pass_turn(w,booster)

fun exchange_cost(Int kind) -> Int:
    if kind == 0:
        return 3
    if kind == 1:
        return 1
    return 4

fun power_cost(Int space) -> Int:
    if space == 0:
        return 7
    if space == 1:
        return 5
    if space < 5:
        return 4
    return 3

fun power_action_legal(World w, Int p, Int space, Bool brain, Int cell, Int qic) -> Bool:
    if space < 0 or space > 6:
        return false
    if w.shared_used[space] or !spendable(w,p,power_cost(space),brain):
        return false
    if space == 1 or space == 5:
        let free = 1
        if space == 1:
            free = 2
        return mine_legal(w,p,cell,qic,free,0)
    return true

fun special_resource_legal(World w, Int p, Int source) -> Bool:
    if source < 0 or source > 23:
        return false
    if w.player[p].used[source]:
        return false
    if source == 0:
        return count_buildings(w,p,6) > 0
    if source == 1:
        return w.player[p].standard[8] == 1
    if source == 11:
        return w.player[p].advanced[2]
    if source == 19:
        return w.player[p].advanced[10]
    if source == 21:
        return w.player[p].advanced[12]
    return false

fun special_resource(World w, Int p, Int source):
    if source == 0:
        gain(w,p,3,1)
    if source == 1:
        gain(w,p,4,4)
    if source == 11:
        gain(w,p,3,1)
        gain(w,p,1,5)
    if source == 19:
        gain(w,p,0,3)
    if source == 21:
        gain(w,p,2,3)

fun booster_mine_legal(World w, Int p, Int cell, Int qic) -> Bool:
    if w.player[p].booster == 3:
        return mine_legal(w,p,cell,qic,1,0)
    if w.player[p].booster == 4:
        return mine_legal(w,p,cell,qic,0,3)
    return false

fun bescods_legal(World w, Int p, Int track, Int flip, Int lost, Int qic) -> Bool:
    if w.player[p].faction != 11 or w.player[p].used[25]:
        return false
    if !can_advance(w,p,track,flip,lost,qic):
        return false
    let i = 0
    while i < 6:
        if w.player[p].research[i] < w.player[p].research[track]:
            return false
        i = i + 1
    return true

fun conversion_legal(World w, Int p, Int conversion, Bool brain, Bool credits) -> Bool:
    if conversion < 0 or conversion > 9:
        return false
    if conversion < 4:
        let amount = exchange_cost(conversion)
        if credits:
            return w.player[p].faction == 6 and has_pi(w,p) and w.player[p].resource[1] >= amount
        return spendable(w,p,amount,brain)
    if credits or brain:
        return false
    if conversion == 4:
        return w.player[p].resource[3] >= 1
    if conversion == 5:
        return w.player[p].resource[2] >= 1
    if conversion == 6 or conversion == 7:
        return w.player[p].resource[0] >= 1
    if conversion == 8:
        return w.player[p].faction == 9 and w.player[p].formers >= 1
    return w.player[p].faction == 12 and w.player[p].power[2] >= 1

fun convert(World w, Int p, Int conversion, Bool brain, Bool credits):
    if conversion < 4:
        let amount = exchange_cost(conversion)
        if credits:
            w.player[p].resource[1] = w.player[p].resource[1] - amount
        else:
            spend(w,p,amount,brain)
        gain(w,p,conversion,1)
    if conversion == 4:
        w.player[p].resource[3] = w.player[p].resource[3] - 1
        gain(w,p,0,1)
    if conversion == 5:
        w.player[p].resource[2] = w.player[p].resource[2] - 1
        gain(w,p,1,1)
    if conversion == 6 or conversion == 7:
        w.player[p].resource[0] = w.player[p].resource[0] - 1
        let kind = 1
        if conversion == 7:
            kind = 6
        gain(w,p,kind,1)
    if conversion == 8:
        w.player[p].formers = w.player[p].formers - 1
        w.player[p].resting_formers = w.player[p].resting_formers + 1
        gain(w,p,3,1)
    if conversion == 9:
        w.player[p].power[2] = w.player[p].power[2] - 1
        w.player[p].power[3] = w.player[p].power[3] + 1
        gain(w,p,2,1)

fun burn_legal(Player p, Bool move_brain, Bool discard_brain) -> Bool:
    if move_brain and discard_brain:
        return false
    if move_brain or discard_brain:
        return p.brain == 1 and p.power[1] >= 1
    return p.power[1] >= 2

fun burn(World w, Int p, Bool move_brain, Bool discard_brain):
    let discarded = 0
    if move_brain:
        w.player[p].brain = 2
        w.player[p].power[1] = w.player[p].power[1] - 1
        discarded = 1
    else if discard_brain:
        w.player[p].brain = -1
        w.player[p].power[1] = w.player[p].power[1] - 1
        w.player[p].power[2] = w.player[p].power[2] + 1
    else:
        w.player[p].power[1] = w.player[p].power[1] - 2
        w.player[p].power[2] = w.player[p].power[2] + 1
        discarded = 1
    if w.player[p].faction == 13:
        w.player[p].power[3] = w.player[p].power[3] + discarded

fun charge_capacity(Player p) -> Int:
    let n = 2*p.power[0]+p.power[1]
    if p.brain == 0:
        n = n + 2
    if p.brain == 1:
        n = n + 1
    return n

fun resolve_passive(World w, Bool accept, Bool gain_first):
    let p = 1-w.turn
    if accept:
        let taklon = w.player[p].faction == 4 and has_pi(w,p)
        if taklon and gain_first:
            gain(w,p,6,1)
        let amount = low(low(w.passive,charge_capacity(w.player[p])),w.player[p].vp+1)
        gain(w,p,4,amount)
        w.player[p].vp = w.player[p].vp-high(0,amount-1)
        if taklon and !gain_first:
            gain(w,p,6,1)
    if w.passive_count == 0:
        w.phase = w.return_phase
        w.passive = -1
    else:
        w.passive = w.passive_queue[0]
        let i = 1
        while i < w.passive_count:
            w.passive_queue[i-1] = w.passive_queue[i]
            i = i+1
        w.passive_count = w.passive_count-1
        w.passive_queue[w.passive_count] = 0

fun pass_legal(World w, Int booster) -> Bool:
    if w.round == 6:
        return booster == -1
    if booster < 0 or booster >= 10:
        return false
    return w.booster_owner[booster] == -1

fun arrangement_legal(World w, Int group, Int slot, Int tile) -> Bool:
    if group == 0:
        return slot >= 0 and slot < 6 and tile >= 0 and tile < 10
    if group == 1:
        return slot >= 0 and slot < 6 and tile >= 0 and tile < 15
    if group == 2:
        return slot >= 0 and slot < 2 and tile >= 0 and tile < 6
    if group == 3:
        if slot < 0 or slot >= 10 or tile < 0 or tile >= 10:
            return false
        return w.booster_owner[slot] == -1 and w.booster_owner[tile] == -2
    if group == 4:
        return slot == 0 and tile >= 0 and tile < 6
    if group == 5:
        return slot >= 0 and slot < 9 and tile >= 0 and tile < 9
    return false

fun arrange_tiles(World w, Int group, Int slot, Int tile):
    if group == 0:
        let old = w.rounds[slot]
        let i = 0
        while i < 6:
            if w.rounds[i] == tile:
                w.rounds[i] = old
            i = i + 1
        w.rounds[slot] = tile
    if group == 1:
        let old = w.advanced_slot[slot]
        let i = 0
        while i < 6:
            if w.advanced_slot[i] == tile:
                w.advanced_slot[i] = old
            i = i + 1
        w.advanced_slot[slot] = tile
    if group == 2:
        let old = w.finals[slot]
        if w.finals[1-slot] == tile:
            w.finals[1-slot] = old
        w.finals[slot] = tile
    if group == 3:
        w.booster_owner[slot] = -2
        w.booster_owner[tile] = -1
    if group == 4:
        w.token_stock[w.top_token] = w.token_stock[w.top_token] + 1
        w.top_token = tile
        w.token_stock[tile] = w.token_stock[tile] - 1

    if group == 5:
        let old = w.standard_layout[slot]
        let i = 0
        while i < 9:
            if w.standard_layout[i] == tile:
                w.standard_layout[i] = old
            i = i+1
        w.standard_layout[slot] = tile

fun qic_tech_legal(World w, Int p, TechChoice choice) -> Bool:
    let copy = w
    copy.player[p].resource[3] = copy.player[p].resource[3] - 4
    return tech_legal(copy,p,choice)

fun mines_including_lost(World w, Int p) -> Int:
    let n = count_buildings(w,p,1)
    let i = 0
    while i < 133:
        if w.cell[i].lost == p:
            n = n+1
        i = i+1
    return n

# ASSUMPTION: Gaia-Project-Rules-CG.0609sm2_1.pdf pp.13,17, step3: multiple
# passive-charge triggers in one compound action resolve in effect order, each
# in a separate response window; the remaining main action stays suspended.
# ASSUMPTION: Gaia-Project-Rules-CG.0609sm2_1.pdf p.20, step3: Taklons gain
# their institute's extra token only if they accept the passive-charge offer.
# ASSUMPTION: Gaia-Project-Rules-CG.0609sm2_1.pdf pp.6,10, step2: use the
# illustrated faction-board pattern for base ore/credit/knowledge income and
# one income icon per uncovered structure slot; missing icon values/types use
# the centralized placeholder cycles. The academy's two stated effects remain.
