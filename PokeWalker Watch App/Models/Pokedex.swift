import Foundation

// MARK: - Pokedex
//
// Single source of truth for all species data.
// To add a new Pokémon: one entry below — nothing else.

enum Pokedex {

    static let all: [String: PokemonSpecies] = {
        let list: [PokemonSpecies] = [

            // ── #001-003  Bulbasaur line ───────────────────────────────────────
            .init("bulbasaur",  1,  starter: true,  levels: 2...15,  evo: ("ivysaur",    .level(16)),   roads: [.viridianForest: .rare]),
            .init("ivysaur",    2,                  levels: 15...30, evo: ("venusaur",   .level(32))),
            .init("venusaur",   3,                  levels: 30...50),

            // ── #004-006  Charmander line ──────────────────────────────────────
            .init("charmander", 4,  starter: true,  levels: 2...15,  evo: ("charmeleon", .level(16)),   roads: [.route1: .rare]),
            .init("charmeleon", 5,                  levels: 15...30, evo: ("charizard",  .level(36))),
            .init("charizard",  6,                  levels: 30...50),

            // ── #007-009  Squirtle line ────────────────────────────────────────
            .init("squirtle",   7,  starter: true,  levels: 2...15,  evo: ("wartortle",  .level(16)),   roads: [.ceruleanCape: .rare]),
            .init("wartortle",  8,                  levels: 15...30, evo: ("blastoise",  .level(36))),
            .init("blastoise",  9,                  levels: 30...50),

            // ── #010-012  Caterpie line ────────────────────────────────────────
            .init("caterpie",   10,                 levels: 2...8,   evo: ("metapod",    .level(7)),    roads: [.viridianForest: .veryCommon]),
            .init("metapod",    11,                 levels: 5...12,  evo: ("butterfree", .level(10))),
            .init("butterfree", 12,                 levels: 10...20),

            // ── #013-015  Weedle line ──────────────────────────────────────────
            .init("weedle",     13,                 levels: 2...8,   evo: ("kakuna",     .level(7)),    roads: [.viridianForest: .veryCommon]),
            .init("kakuna",     14,                 levels: 5...12,  evo: ("beedrill",   .level(10))),
            .init("beedrill",   15,                 levels: 10...20),

            // ── #016-018  Pidgey line ──────────────────────────────────────────
            .init("pidgey",     16,                 levels: 2...12,  evo: ("pidgeotto",  .level(18)),   roads: [.viridianForest: .veryCommon, .route1: .veryCommon]),
            .init("pidgeotto",  17,                 levels: 18...30, evo: ("pidgeot",    .level(36))),
            .init("pidgeot",    18,                 levels: 30...50),

            // ── #019-020  Rattata line ─────────────────────────────────────────
            .init("rattata",    19,                 levels: 2...12,  evo: ("raticate",   .level(20)),   roads: [.route1: .veryCommon]),
            .init("raticate",   20,                 levels: 15...30),

            // ── #021-022  Spearow line ─────────────────────────────────────────
            .init("spearow",    21,                 levels: 2...12,  evo: ("fearow",     .level(20)),   roads: [.route1: .veryCommon]),
            .init("fearow",     22,                 levels: 15...30),

            // ── #023-024  Ekans line ───────────────────────────────────────────
            .init("ekans",      23,                 levels: 3...18,  evo: ("arbok",      .level(22)),   roads: [.route1: .common]),
            .init("arbok",      24,                 levels: 20...35),

            // ── #025-026  Pikachu line ─────────────────────────────────────────
            .init("pikachu",    25,                 levels: 8...20,  evo: ("raichu",     .item(.thunderstone)), roads: [.viridianForest: .common]),
            .init("raichu",     26,                 levels: 20...35),

            // ── #027-028  Sandshrew line ───────────────────────────────────────
            .init("sandshrew",  27,                 levels: 3...18,  evo: ("sandslash",  .level(22)),   roads: [.route1: .rare]),
            .init("sandslash",  28,                 levels: 20...35),

            // ── #029-031  Nidoran♀ line ────────────────────────────────────────
            .init("nidoranf",   29, name: "Nidoran♀", levels: 4...16, evo: ("nidorina",  .level(16)), roads: [.lavenderTower: .common, .safariZone: .veryCommon]),
            .init("nidorina",   30,                 levels: 15...28, evo: ("nidoqueen",  .item(.moonstone))),
            .init("nidoqueen",  31,                 levels: 25...45),

            // ── #032-034  Nidoran♂ line ────────────────────────────────────────
            .init("nidoranm",   32, name: "Nidoran♂", levels: 4...16, evo: ("nidorino",  .level(16)), roads: [.safariZone: .veryCommon]),
            .init("nidorino",   33,                 levels: 15...28, evo: ("nidoking",   .item(.moonstone))),
            .init("nidoking",   34,                 levels: 25...45),

            // ── #035-036  Clefairy line ────────────────────────────────────────
            .init("clefairy",   35,                 levels: 5...18,  evo: ("clefable",   .item(.moonstone)), roads: [.mtMoon: .common]),
            .init("clefable",   36,                 levels: 20...35),

            // ── #037-038  Vulpix line ──────────────────────────────────────────
            .init("vulpix",     37,                 levels: 3...18,  evo: ("ninetales",  .item(.firestone)),  roads: [.route1: .common]),
            .init("ninetales",  38,                 levels: 20...40),

            // ── #039-040  Jigglypuff line ──────────────────────────────────────
            .init("jigglypuff", 39,                 levels: 3...18,  evo: ("wigglytuff", .item(.moonstone)),  roads: [.route1: .common, .mtMoon: .common]),
            .init("wigglytuff", 40,                 levels: 20...35),

            // ── #041-042  Zubat line ───────────────────────────────────────────
            .init("zubat",      41,                 levels: 5...18,  evo: ("golbat",     .level(22)),   roads: [.mtMoon: .veryCommon]),
            .init("golbat",     42,                 levels: 20...35,                                    roads: [.victoryRoad: .common]),

            // ── #043-045  Oddish line ──────────────────────────────────────────
            .init("oddish",     43,                 levels: 3...16,  evo: ("gloom",      .level(21)),   roads: [.viridianForest: .common]),
            .init("gloom",      44,                 levels: 15...28, evo: ("vileplume",  .item(.leafstone))),
            .init("vileplume",  45,                 levels: 25...45),

            // ── #046-047  Paras line ───────────────────────────────────────────
            .init("paras",      46,                 levels: 5...18,  evo: ("parasect",   .level(24)),   roads: [.viridianForest: .common, .mtMoon: .common]),
            .init("parasect",   47,                 levels: 20...35),

            // ── #048-049  Venonat line ─────────────────────────────────────────
            .init("venonat",    48,                 levels: 5...18,  evo: ("venomoth",   .level(31)),   roads: [.viridianForest: .rare]),
            .init("venomoth",   49,                 levels: 25...40),

            // ── #050-051  Diglett line ─────────────────────────────────────────
            .init("diglett",    50,                 levels: 15...25, evo: ("dugtrio",    .level(26)),   roads: [.mtMoon: .veryCommon]),
            .init("dugtrio",    51,                 levels: 25...40),

            // ── #052-053  Meowth line ──────────────────────────────────────────
            .init("meowth",     52,                 levels: 10...22, evo: ("persian",    .level(28)),   roads: [.vermilionDocks: .veryCommon]),
            .init("persian",    53,                 levels: 22...38),

            // ── #054-055  Psyduck line ─────────────────────────────────────────
            .init("psyduck",    54,                 levels: 8...22,  evo: ("golduck",    .level(33)),   roads: [.ceruleanCape: .rare]),
            .init("golduck",    55,                 levels: 25...40),

            // ── #056-057  Mankey line ──────────────────────────────────────────
            .init("mankey",     56,                 levels: 10...25, evo: ("primeape",   .level(28)),   roads: [.route1: .common, .victoryRoad: .common]),
            .init("primeape",   57,                 levels: 25...40),

            // ── #058-059  Growlithe line ───────────────────────────────────────
            .init("growlithe",  58,                 levels: 8...22,  evo: ("arcanine",   .item(.firestone)),   roads: [.route1: .common]),
            .init("arcanine",   59,                 levels: 25...45),

            // ── #060-062  Poliwag line ─────────────────────────────────────────
            .init("poliwag",    60,                 levels: 8...20,  evo: ("poliwhirl",  .level(25)),   roads: [.ceruleanCape: .veryCommon]),
            .init("poliwhirl",  61,                 levels: 20...35, evo: ("poliwrath",  .item(.waterstone))),
            .init("poliwrath",  62,                 levels: 30...50),

            // ── #063-065  Abra line ────────────────────────────────────────────
            .init("abra",       63,                 levels: 10...22, evo: ("kadabra",    .level(16)),   roads: [.lavenderTower: .veryCommon]),
            .init("kadabra",    64,                 levels: 18...32, evo: ("alakazam",   .item(.linkCable))),
            .init("alakazam",   65,                 levels: 30...50),

            // ── #066-068  Machop line ──────────────────────────────────────────
            .init("machop",     66,                 levels: 10...25, evo: ("machoke",    .level(28)),   roads: [.vermilionDocks: .common, .victoryRoad: .common]),
            .init("machoke",    67,                 levels: 25...40, evo: ("machamp",    .item(.linkCable))),
            .init("machamp",    68,                 levels: 35...55),

            // ── #069-071  Bellsprout line ──────────────────────────────────────
            .init("bellsprout", 69,                 levels: 3...16,  evo: ("weepinbell", .level(21)),   roads: [.viridianForest: .common]),
            .init("weepinbell", 70,                 levels: 18...30, evo: ("victreebel", .item(.leafstone))),
            .init("victreebel", 71,                 levels: 28...45),

            // ── #072-073  Tentacool line ───────────────────────────────────────
            .init("tentacool",  72,                 levels: 10...22, evo: ("tentacruel", .level(30)),   roads: [.ceruleanCape: .veryCommon]),
            .init("tentacruel", 73,                 levels: 25...40),

            // ── #074-076  Geodude line ─────────────────────────────────────────
            .init("geodude",    74,                 levels: 8...20,  evo: ("graveler",   .level(25)),   roads: [.mtMoon: .veryCommon]),
            .init("graveler",   75,                 levels: 22...38, evo: ("golem",      .item(.linkCable))),
            .init("golem",      76,                 levels: 35...55),

            // ── #077-078  Ponyta line ──────────────────────────────────────────
            .init("ponyta",     77,                 levels: 10...25, evo: ("rapidash",   .level(40)),   roads: [.safariZone: .common]),
            .init("rapidash",   78,                 levels: 35...50),

            // ── #079-080  Slowpoke line ────────────────────────────────────────
            .init("slowpoke",   79,                 levels: 10...22, evo: ("slowbro",    .level(37)),   roads: [.ceruleanCape: .veryCommon]),
            .init("slowbro",    80,                 levels: 30...45),

            // ── #081-082  Magnemite line ───────────────────────────────────────
            .init("magnemite",  81,                 levels: 10...22, evo: ("magneton",   .level(30)),   roads: [.mtMoon: .rare]),
            .init("magneton",   82,                 levels: 25...40),

            // ── #083  Farfetch'd ───────────────────────────────────────────────
            .init("farfetchd",  83, name: "Farfetch'd", levels: 10...22,                               roads: [.vermilionDocks: .common]),

            // ── #084-085  Doduo line ───────────────────────────────────────────
            .init("doduo",      84,                 levels: 10...22, evo: ("dodrio",     .level(31)),   roads: [.vermilionDocks: .common]),
            .init("dodrio",     85,                 levels: 28...45),

            // ── #086-087  Seel line ────────────────────────────────────────────
            .init("seel",       86,                 levels: 10...22, evo: ("dewgong",    .level(34)),   roads: [.ceruleanCape: .common]),
            .init("dewgong",    87,                 levels: 28...45),

            // ── #088-089  Grimer line ──────────────────────────────────────────
            .init("grimer",     88,                 levels: 10...22, evo: ("muk",        .level(38)),   roads: [.lavenderTower: .common]),
            .init("muk",        89,                 levels: 30...45),

            // ── #090-091  Shellder line ────────────────────────────────────────
            .init("shellder",   90,                 levels: 10...22, evo: ("cloyster",   .item(.waterstone)), roads: [.ceruleanCape: .common]),
            .init("cloyster",   91,                 levels: 25...40),

            // ── #092-094  Gastly line ──────────────────────────────────────────
            .init("gastly",     92,                 levels: 10...22, evo: ("haunter",    .level(25)),   roads: [.lavenderTower: .veryCommon]),
            .init("haunter",    93,                 levels: 22...38, evo: ("gengar",     .item(.linkCable))),
            .init("gengar",     94,                 levels: 32...50),

            // ── #095  Onix ────────────────────────────────────────────────────
            .init("onix",       95,                 levels: 10...25,                                    roads: [.mtMoon: .common, .victoryRoad: .veryCommon]),

            // ── #096-097  Drowzee line ─────────────────────────────────────────
            .init("drowzee",    96,                 levels: 10...22, evo: ("hypno",      .level(26)),   roads: [.lavenderTower: .veryCommon]),
            .init("hypno",      97,                 levels: 25...40),

            // ── #098-099  Krabby line ──────────────────────────────────────────
            .init("krabby",     98,                 levels: 10...22, evo: ("kingler",    .level(28)),   roads: [.lavenderTower: .common]),
            .init("kingler",    99,                 levels: 25...40),

            // ── #100-101  Voltorb line ─────────────────────────────────────────
            .init("voltorb",    100,                levels: 15...28, evo: ("electrode",  .level(30)),   roads: [.lavenderTower: .common]),
            .init("electrode",  101,                levels: 28...45),

            // ── #102-103  Exeggcute line ───────────────────────────────────────
            .init("exeggcute",  102,                levels: 10...22, evo: ("exeggutor",  .item(.leafstone)), roads: [.safariZone: .common]),
            .init("exeggutor",  103,                levels: 25...45),

            // ── #104-105  Cubone line ──────────────────────────────────────────
            .init("cubone",     104,                levels: 10...22, evo: ("marowak",    .level(28)),   roads: [.mtMoon: .common]),
            .init("marowak",    105,                levels: 25...40),

            // ── #106-107  Hitmons ──────────────────────────────────────────────
            .init("hitmonlee",  106,                levels: 20...35,                                    roads: [.victoryRoad: .veryCommon]),
            .init("hitmonchan", 107,                levels: 20...35,                                    roads: [.victoryRoad: .veryCommon]),

            // ── #108  Lickitung ───────────────────────────────────────────────
            .init("lickitung",  108,                levels: 20...35,                                    roads: [.victoryRoad: .common]),

            // ── #109-110  Koffing line ─────────────────────────────────────────
            .init("koffing",    109,                levels: 10...22, evo: ("weezing",    .level(35)),   roads: [.vermilionDocks: .veryCommon]),
            .init("weezing",    110,                levels: 30...45),

            // ── #111-112  Rhyhorn line ─────────────────────────────────────────
            .init("rhyhorn",    111,                levels: 20...35, evo: ("rhydon",     .level(42)),   roads: [.safariZone: .veryCommon]),
            .init("rhydon",     112,                levels: 38...55),

            // ── #113  Chansey ─────────────────────────────────────────────────
            .init("chansey",    113,                levels: 25...40,                                    roads: [.lavenderTower: .rare]),

            // ── #114  Tangela ─────────────────────────────────────────────────
            .init("tangela",    114,                levels: 20...35,                                    roads: [.vermilionDocks: .common]),

            // ── #115  Kangaskhan ──────────────────────────────────────────────
            .init("kangaskhan", 115,                levels: 25...40,                                    roads: [.safariZone: .common]),

            // ── #116-117  Horsea line ──────────────────────────────────────────
            .init("horsea",     116,                levels: 10...22, evo: ("seadra",     .level(32)),   roads: [.ceruleanCape: .common]),
            .init("seadra",     117,                levels: 28...45),

            // ── #118-119  Goldeen line ─────────────────────────────────────────
            .init("goldeen",    118,                levels: 10...22, evo: ("seaking",    .level(33)),   roads: [.ceruleanCape: .common]),
            .init("seaking",    119,                levels: 28...45),

            // ── #120-121  Staryu line ──────────────────────────────────────────
            .init("staryu",     120,                levels: 10...22, evo: ("starmie",    .item(.waterstone)), roads: [.ceruleanCape: .common]),
            .init("starmie",    121,                levels: 25...45),

            // ── #122  Mr. Mime ────────────────────────────────────────────────
            .init("mrmime",     122, name: "Mr. Mime", levels: 10...25,                                roads: [.safariZone: .common]),

            // ── #123  Scyther ─────────────────────────────────────────────────
            .init("scyther",    123,                levels: 25...40,                                    roads: [.viridianForest: .rare, .safariZone: .rare]),

            // ── #124  Jynx ────────────────────────────────────────────────────
            .init("jynx",       124,                levels: 20...35,                                    roads: [.lavenderTower: .rare]),

            // ── #125  Electabuzz ──────────────────────────────────────────────
            .init("electabuzz", 125,                levels: 25...40,                                    roads: [.safariZone: .rare]),

            // ── #126  Magmar ──────────────────────────────────────────────────
            .init("magmar",     126,                levels: 25...40,                                    roads: [.safariZone: .rare]),

            // ── #127  Pinsir ──────────────────────────────────────────────────
            .init("pinsir",     127,                levels: 25...40,                                    roads: [.vermilionDocks: .rare]),

            // ── #128  Tauros ──────────────────────────────────────────────────
            .init("tauros",     128,                levels: 20...38,                                    roads: [.route1: .rare]),

            // ── #129-130  Magikarp line ────────────────────────────────────────
            .init("magikarp",   129,                levels: 2...10,  evo: ("gyarados",   .level(20)),   roads: [.vermilionDocks: .veryCommon]),
            .init("gyarados",   130,                levels: 35...50),

            // ── #131  Lapras ──────────────────────────────────────────────────
            .init("lapras",     131,                levels: 25...40,                                    roads: [.ceruleanCape: .rare]),

            // ── #132  Ditto ───────────────────────────────────────────────────
            .init("ditto",      132,                levels: 10...25,                                    roads: [.lavenderTower: .rare]),

            // ── #133-136  Eevee line ───────────────────────────────────────────
            .init("eevee",      133,                levels: 8...20,
                  branchEvos: [("vaporeon", .waterstone), ("jolteon", .thunderstone), ("flareon", .firestone)],
                  roads: [.vermilionDocks: .rare]),
            .init("vaporeon",   134,                levels: 25...45),
            .init("jolteon",    135,                levels: 25...45),
            .init("flareon",    136,                levels: 25...45),

            // ── #137  Porygon ─────────────────────────────────────────────────
            .init("porygon",    137,                levels: 10...25,                                    roads: [.vermilionDocks: .rare]),

            // ── #138-139  Omanyte line ─────────────────────────────────────────
            .init("omanyte",    138,                levels: 10...25, evo: ("omastar",    .level(40)),   roads: [.mtMoon: .rare]),
            .init("omastar",    139,                levels: 35...55),

            // ── #140-141  Kabuto line ──────────────────────────────────────────
            .init("kabuto",     140,                levels: 10...25, evo: ("kabutops",   .level(40)),   roads: [.mtMoon: .rare]),
            .init("kabutops",   141,                levels: 35...55),

            // ── #142  Aerodactyl ──────────────────────────────────────────────
            .init("aerodactyl", 142,                levels: 30...45,                                    roads: [.victoryRoad: .rare]),

            // ── #143  Snorlax ─────────────────────────────────────────────────
            .init("snorlax",    143,                levels: 30...45,                                    roads: [.victoryRoad: .rare]),

            // ── #144-146  Legendary birds ──────────────────────────────────────
            .init("articuno",   144, legendary: true, levels: 50...60, roads: [.ceruleanCape:  .legendary]),
            .init("zapdos",     145, legendary: true, levels: 50...60, roads: [.lavenderTower: .legendary]),
            .init("moltres",    146, legendary: true, levels: 50...60, roads: [.vermilionDocks: .legendary]),

            // ── #147-149  Dratini line ─────────────────────────────────────────
            .init("dratini",    147,                levels: 20...35, evo: ("dragonair",  .level(30)),   roads: [.safariZone: .rare, .victoryRoad: .rare]),
            .init("dragonair",  148,                levels: 32...50, evo: ("dragonite",  .level(55))),
            .init("dragonite",  149,                levels: 45...65),

            // ── #150  Mewtwo ──────────────────────────────────────────────────
            .init("mewtwo",     150, legendary: true, levels: 60...70, roads: [.victoryRoad: .legendary]),

            // ── #151  Mew ─────────────────────────────────────────────────────
            .init("mew",        151, legendary: true, levels: 50...65, roads: [.mtMoon: .legendary]),
        ]
        return Dictionary(uniqueKeysWithValues: list.map { ($0.rawValue, $0) })
    }()
}
