-- Palvolve configuration: evolution map and settings.
-- Categories: "evolution" (small -> big form), "funchain" (across family lines),
-- "adaptation" (element variant), "prestige" (authored override of a derived
-- chain-end reset). stone: "evolution" | "adaptation" - item costs only apply
-- while requireStone is true.
--
-- Optional per-pair field `conditions = { "night", "knowsMove:Dragon", ... }`:
-- every listed condition must hold at evolve time (AND). An either/or split is
-- two pairs with the same from/to and different conditions - the gates try all
-- same-target candidates. Vocabulary and colon syntax ("knowsMove:<Element>",
-- "inParty:<CharacterID>") live in conditions.lua; unknown ids are dropped at
-- load with a log line, and the affected pair stays blocked because silently
-- weakening a newer author's rule would evolve the wrong Pal.
--
-- Map basis: DT_PalMonsterParameter row names (buildid 24088745). findPair
-- returns the FIRST enabled match: evolutions are therefore listed BEFORE
-- adaptations of the same base (e.g. Penguin). BOSS_/GYM_/RAID_/_Oilrig/
-- _Tower ids must NEVER be targets (boss/spawn logic is attached to them).
local Conditions = require("conditions")
-- only for Role.isDedicated(), which picks where the user config is looked up;
-- role.lua requires nothing itself, so pulling it in this early cannot loop
-- back into config
local Role = require("role")
-- i18n only requires its generated catalog, so it cannot loop back here either.
-- The load notice needs it: a hardcoded English string reaches every player in
-- every language.
local I18n = require("i18n")

local Config = {
    -- Dev mode: enables the diagnostic key bindings (probes.lua) and the
    -- [diag] sequence telemetry in the log.
    devMode = false,

    -- Reveal telemetry, on top of devMode. Separate because it keeps a polling
    -- closure alive for 12s per evolution and two overlapping ones crash the game.
    diagReveal = false,

    -- Mod version, reported to connected clients by the host handshake. Keep in
    -- sync with Info.json (the release flow checks this).
    modVersion = "2.1.7",

    -- Unlock the catch-gated technologies (saddle, Pal gear) of the target species when a
    -- pal evolves, the same way capturing one would. Needs the native companion in
    -- dlls/main.dll; without it this is skipped and evolution works as before.
    unlockCatchTech = true,

    -- Count every evolution, adaptation and altar fusion as a real capture of the new
    -- species: the Palpedia capture count goes up by one, and the game hands out what a
    -- capture gives (capture bonus EXP, the species completion reward, capture quest
    -- progress). The game's own limits apply, so the bonus EXP stops after the first
    -- captures of a species, as it does for real captures. Off: only the first evolution
    -- into a species registers it (with unlockCatchTech). Prestige resets and battle
    -- fusions never count. Needs the native companion in dlls/main.dll.
    -- A capture unlocks the catch-gated technologies in the game itself, so with this on
    -- they unlock even when unlockCatchTech is false; turn both off for the vanilla rule.
    -- With this off, an altar fusion still registers its result species through
    -- unlockCatchTech, like the first evolution does.
    countAsCapture = true,

    -- A skin is authored for one species. Keeping its old species guid beside
    -- a new CharacterID leaves the save parameter internally inconsistent.
    clearIncompatibleSkins = true,

    -- The fourth move slot an evolved or prestiged Pal gains, filled with its
    -- strongest known move. Off unless a server owner turns it on, because it
    -- moves balance. Passive slots 5 and 6 are Palvolve's own two rewards; 7 and
    -- 8 stay the player's, so there is no passive mode here.
    evolutionBonusSlot = "off",
    prestigeBonusSlot = "off",

    -- Re-teach both saved move lists after a species swap. Unique-prefixed
    -- moves are species-bound and are deliberately left behind.
    moveInheritance = "known",

    -- Player level at which the Pal Alchemy Workbench becomes buildable in the
    -- technology tree. The stage lives in PalSchema data, not in Lua, so this is
    -- applied by rewriting that file (stonedata.lua) and takes effect on the
    -- next game start. Keeping it here means it survives a Workshop update,
    -- which overwrites the PalSchema file itself. 10 is the shipped default.
    techLevelCap = 10,

    -- Crafting recipes of the stones and the workbench's build cost. Written
    -- into PalSchema files at every start (stonedata.lua), so a change applies
    -- on the next game start. "ItemId:count" entries separated by commas, at
    -- most four. An Adaptation Stone always adds its element's essence, so its
    -- setting is the rest of the recipe and holds at most three.
    recipes = {
        evolutionStone = "Pal_crystal_S:20,MeteorDrop:3,PalFluid:5",
        prestigeStone = "Palvolve_EvolutionStone:1,NightStone:1",
        adaptationStone = "Palvolve_EvolutionStone:1",
        benchMaterials = "Wood:30,Stone:20,Pal_crystal_S:10",
    },

    -- Server check: a connected client asks the host whether Palvolve runs
    -- server-side and which version. Without a host-side answer, evolution and
    -- the bench recipe patch are disabled for the session and the client is told
    -- why (so a client-only install no longer half-works and confuses players).
    serverCheck = {
        enabled = true,
        -- Grace window for the host's join greet. The greet fires from the
        -- client's server-side character init, which on a busy dedicated server
        -- can lag the client's own world entry by many seconds, so keep this
        -- generous. Hitting the timeout only soft-gates silently (the player is
        -- told at the moment they reach for evolution, not with a banner).
        timeoutSeconds = 25,
    },

    -- Timings for the evolution staging
    -- (spin-up -> shrink -> peak hold -> grow -> finale hold)
    digimon = {
        spinUpMs = 3000,       -- phase A: accelerating spin, effects ramp up
        shrinkMs = 2500,       -- phase B: keeps spinning, scales down to nothing
        growMs = 3500,         -- reveal: grows back while the spin winds down
        peakDegPerSec = 1080,  -- top angular speed at the end of the shrink
        finaleHoldMs = 3500,   -- finale: keeps turning majestically while the
                               -- effects fade, steering into the face-player
                               -- yaw at the very end
        elementColors = true   -- tint bursts/glow with the pals' elements
                               -- (dissolve = old form, reveal = target form);
                               -- false also disables the layered finale's
                               -- element layer (its base layer still runs)
    },

    -- Layered grand finale at the reveal (finale_recipes.lua + finale.lua)
    finale = {
        style = "layered",     -- "layered" | "legacy" (legacy = the old
                               -- 5-point burst rosette)
        maxLiveSystems = 14,   -- cap on simultaneously tracked live systems
        debugLog = false,      -- per-event spawn + anchor logging
    },

    -- The evolution page in the Palpedia carries no close control of its own by
    -- default: that screen closes with ESC like every other menu, and switching
    -- tabs leaves the page as well, so a second way out is one the reader has to
    -- read past. Set this to true to put it back.
    treeCloseButton = false,

    -- How much the mod says in the chat. Every line is private to the player it
    -- concerns, but on a busy server that is still a lot of lines for one
    -- person, which is what a player asked to be rid of.
    --   "all"     everything: greeting, what an evolution is doing, refusals
    --   "replies" only answers to something the player did: refusals and the
    --             replies to !palvolve commands
    --   "off"     nothing at all; the log still has every line
    -- Answers to a chat command are never silenced: a command that produces
    -- silence reads as a broken mod.
    chatMessages = "all",

    -- Automatic evolution needs permission at both levels. This master switch
    -- only enables the watcher; every pair still opts in with autoEvolve=true.
    autoEvolve = false,

    -- Prestige is offered only at the end of a configured chain. The global
    -- depth and level gates apply to every derived or authored connection.
    prestigeMinEvolutions = 1,
    prestigeMinLevel = 80,
    -- Each further prestige stage asks this many levels more than
    -- prestigeMinLevel, up to 80. 0 keeps one level for every stage.
    prestigeLevelStep = 0,

    -- Off means no Pal is ever offered a prestige, whatever the tree says, and
    -- the Prestige Stone recipe goes with it. The recipe is PalSchema data,
    -- which PalSchema reads before any Lua runs, so the recipe follows on the
    -- next game start.
    prestigeEnabled = true,

    -- Off stops the automatic derivation, so only prestige connections the tree
    -- author wrote themselves count. This has to be a mod setting rather than an
    -- editor one: the mod derives the connections itself at load, so an editor
    -- that stopped deriving would export nothing and the mod would rebuild all
    -- of them anyway.
    prestigeAutoLink = true,

    -- Local marker checks, in milliseconds. Longer intervals also delay
    -- shimmer changes and muting after a summon or recall.
    prestigeMarkerIntervalMs = 500,

    -- Fusion: two Pals become one stronger species. In a fight it lasts
    -- durationSeconds and costs a Fusion Shard; at the Fusion Altar it is
    -- permanent, consumes both Pals and costs a Fusion Core. Rules come from
    -- `fusions` below; `fallback` lets any other pair fuse by the breeding
    -- formula in fusionrules.lua, weighted by fallbackPercent
    -- (20 = 0.2: how much the weaker Pal pulls the result up).
    fusion = {
        enabled = true,
        battleEnabled = true,
        altarEnabled = true,
        fallback = true,
        fallbackPercent = 20,
        durationSeconds = 60,
        cooldownSeconds = 300,
        shardCount = 1,
        coreCount = 1,
        -- Written into PalSchema files at every start (fusiondata.lua), so a
        -- change applies on the next game start. Materials are
        -- "ItemId:count" entries separated by commas, at most four.
        -- The technology menu has eight normal slots per level. A ninth entry
        -- slides under the Ancient Technology column, so the default is a level
        -- the base game leaves room on.
        altarTechLevel = 48,
        shardRecipe = "Palvolve_EvolutionStone:1,PalFluid:5,Pal_crystal_S:10",
        coreRecipe = "Palvolve_PrestigeStone:1,Palvolve_FusionShard:5,MeteorDrop:10,NightStone:3",
        altarMaterials = "PalCrystal_Ex:10,StealIngot:20,Pal_crystal_S:50",
    },

    -- Selected keeps the explicit target wheel. Conditioned resolves the
    -- strongest passing rule deterministically and puts only that target on it.
    evolutionMode = "selected",

    -- One server-authored disclosure level feeds every in-game surface. The
    -- condition engine owns the wording and guarantees that hint/hidden never
    -- fall back to an exact label.
    conditionDisclosure = "exact",

    -- Two-stage confirm: first press checks and announces, second press confirms.
    -- Off by default since 1.6.4, because a mod that claims a function key on
    -- every install collides with the rest of a player's setup for a path the
    -- wheel and the chat command already cover. Set it to true to get the key
    -- back; nothing else about evolving changes either way.
    confirmKeyEnabled = false,
    confirmKey = "F2",
    confirmWindowSeconds = 10,
    debounceSeconds = 0.5,

    -- Multiplayer request channel (host-side limits per requesting player)
    net = {
        rateLimitSeconds = 2, -- minimum spacing between evolve requests
    },

    -- IV bonus per evolution stage (applied to Talent_HP/Shot/Defense, capped)
    ivBonusPerStage = 5,
    ivCap = 100,

    -- Item costs (stones exist via PalSchema; false = free mode)
    requireStone = true,
    stoneCount = 1,
    -- Prestige has its own price. The stone it takes is crafted FROM an
    -- evolution stone, so charging both would be two evolution stones per
    -- prestige.
    prestigeStoneCount = 1,
    stoneItemIds = {
        evolution = "Palvolve_EvolutionStone",
        -- crafted from an Evolution Stone + Nightstar Sand (item id NightStone)
        prestige = "Palvolve_PrestigeStone",
        -- per-element adaptation stones (crafted from recipes.adaptationStone
        -- plus the matching element essence)
        adaptation = {
            Normal      = "Palvolve_AdaptationStone_Normal",
            Fire        = "Palvolve_AdaptationStone_Fire",
            Water       = "Palvolve_AdaptationStone_Water",
            Leaf        = "Palvolve_AdaptationStone_Leaf",
            Electricity = "Palvolve_AdaptationStone_Electricity",
            Ice         = "Palvolve_AdaptationStone_Ice",
            Earth       = "Palvolve_AdaptationStone_Earth",
            Dark        = "Palvolve_AdaptationStone_Dark",
            Dragon      = "Palvolve_AdaptationStone_Dragon",
        },
        -- legacy generic stone: kept for stones already in inventories,
        -- accepted whenever the target element cannot be resolved
        adaptationFallback = "Palvolve_AdaptionStone",
        -- fusion items: the Shard pays for a fusion in a fight, the Core
        -- (crafted from a Prestige Stone and five Shards) for one at the altar
        fusionShard = "Palvolve_FusionShard",
        fusionCore = "Palvolve_FusionCore",
    },
    stoneNames = {
        evolution = "Evolution Stone",
        adaptation = "Adaptation Stone",
        prestige = "Prestige Stone",
        fusionShard = "Fusion Shard",
        fusionCore = "Fusion Core",
    },

    -- Material costs on top of the stone. Materials derive from drop tables
    -- (evolutions price the BASE pal's drops, adaptations the TARGET form's);
    -- a per-pair `materials = { { id = "...", count = n }, ... }` overrides.
    -- Off by default: the stone + essence chain already carries the price,
    -- extra per-pal materials are opt-in for players who want more grind.
    costs = {
        enabled = false,
        slots = 2,        -- max distinct material types taken from a drop row
        minRate = 50.0,   -- ignore drop slots rarer than this (percent)
        countScale = 4.0, -- count = ceil(avg(min,max) * countScale), clamped
        maxCount = 30,
        fallbackMaterials = {
            -- species without a drop table row
        },
    },

    -- Egg filter, opt-in (off by default): when enabled, eggs only ever hatch
    -- base forms (evolved forms are normalized back to their base species while
    -- hatching); funchain results stay allowed.
    eggFilter = {
        enabled = false,
    },

    -- Map schema version; 6 = per-pair materials override and automatic-evolution
    -- opt-in, 5 = negatable conditions ("!" prefix), 4 = per-pair
    -- conditions
    schemaVersion = 6,

    -- How the author arranged their tree, when their config carries it. Purely
    -- presentational: nothing here decides whether an evolution happens, and a
    -- config without it behaves exactly as before. The in-game tree view draws
    -- from this so it shows the picture its author built rather than a second
    -- layout that disagrees with the website.
    --
    -- All coordinates are whole pixels in the website's canvas space, and the
    -- two anchors differ - reading a frame as a center shifts it by half its
    -- own size:
    --   positions[palId] = { x, y }               the pal's CENTER
    --   copies[i] = { gid, palId, x, y }          the copy's CENTER
    --   frames[i] = { x, y, w, h, color, label }  TOP-LEFT corner, w/h run
    --                                             right and down from it
    -- A copy is a second picture of one pal; palId names the pal it stands for
    -- and gid tells two copies of the same pal apart. color is whatever the
    -- author picked and label may be empty, so whatever draws a frame needs a
    -- fallback for a color it does not know.
    arrangement = { positions = {}, frames = {}, copies = {} },

    -- Fusion rules: { a, b, to, kind = "permanent"|"temporary"|"both",
    -- minLevel, conditions, enabled }. a and b are interchangeable, minLevel
    -- and conditions apply to both Pals. A rule beats the fallback formula.
    -- The shipped set: each rule lends a Pal its partner's element, so the
    -- result is the variant that visibly carries both parents.
    fusions = {
        { a = "FoxMage", b = "NightFox", to = "FoxMage_Dark", kind = "both", minLevel = 20 },
        { a = "FoxMage", b = "AmaterasuWolf", to = "FoxExorcist", kind = "permanent", minLevel = 40 },
        { a = "AmaterasuWolf", b = "NightFox", to = "AmaterasuWolf_Dark", kind = "both", minLevel = 30 },
        { a = "Penguin", b = "ThunderBird", to = "Penguin_Electric", kind = "temporary", minLevel = 10 },
        { a = "CaptainPenguin", b = "ThunderBird", to = "CaptainPenguin_Black", kind = "permanent", minLevel = 30 },
        { a = "WeaselDragon", b = "FlameBuffalo", to = "WeaselDragon_Fire", kind = "both", minLevel = 15 },
        { a = "FlyingManta", b = "RaijinDaughter", to = "FlyingManta_Thunder", kind = "temporary", minLevel = 15 },
        { a = "FlowerDinosaur", b = "ThunderDog", to = "FlowerDinosaur_Electric", kind = "both", minLevel = 20 },
        { a = "GrassPanda", b = "ThunderDog", to = "GrassPanda_Electric", kind = "both", minLevel = 25 },
        { a = "WhiteTiger", b = "DrillGame", to = "WhiteTiger_Ground", kind = "both", minLevel = 30 },
        { a = "BlueDragon", b = "WhiteMoth", to = "BlueDragon_Ice", kind = "both", minLevel = 30 },
        { a = "LazyDragon", b = "ThunderBird", to = "LazyDragon_Electric", kind = "both", minLevel = 35 },
        { a = "Umihebi", b = "KingBahamut", to = "Umihebi_Fire", kind = "permanent", minLevel = 45 },
        { a = "IceNarwhal", b = "RedArmorBird", to = "IceNarwhal_Fire", kind = "permanent", minLevel = 45 },
        { a = "Suzaku", b = "Umihebi", to = "Suzaku_Water", kind = "permanent", minLevel = 45 },
        { a = "WingGolem", b = "Suzaku", to = "WingGolem_Fire", kind = "permanent", minLevel = 50 },
        { a = "GhostDragon", b = "KingBahamut", to = "GhostDragon_Fire", kind = "permanent", minLevel = 50 },
    },
    -- Palworld revision: the last five digits of the title-screen version
    -- (v1.0.3.101283 -> 1283), the identifier the official mod loader uses.
    -- Five, not three: v1.0.1.100619 gave 619 either way, which hid the rule
    -- until a version arrived where the two readings disagree.
    gameBuild = 1283,

    map = {
    -- ==================== True evolutions (small -> big form) ====================
    {
        from = "Penguin",
        to = "CaptainPenguin",
        category = "evolution",
        minLevel = 21,
        stone = "evolution",
        enabled = true
    }, -- Pengullet -> Penking
    {
        from = "MopBaby",
        to = "MopKing",
        category = "evolution",
        minLevel = 25,
        stone = "evolution",
        conditions = { "inParty:MopKing" },
        enabled = true
    }, -- Swee -> Sweepa (inParty:MopKing)
    {
        from = "Alpaca",
        to = "KingAlpaca",
        category = "evolution",
        minLevel = 28,
        stone = "evolution",
        enabled = true
    }, -- Melpaca -> Kingpaca
    {
        from = "SoldierBee",
        to = "QueenBee",
        category = "evolution",
        minLevel = 35,
        stone = "evolution",
        enabled = true
    }, -- Beegarde -> Elizabee
    {
        from = "MoonChild",
        to = "MoonQueen",
        category = "evolution",
        minLevel = 50,
        stone = "evolution",
        enabled = true
    }, -- Wistella -> Selyne
    {
        from = "SmallYeti",
        to = "Yeti",
        category = "evolution",
        minLevel = 22,
        stone = "evolution",
        enabled = true
    }, -- Snugloo -> Wumpo
    {
        from = "Penguin_Electric",
        to = "CaptainPenguin_Black",
        category = "evolution",
        minLevel = 21,
        stone = "evolution",
        enabled = true
    }, -- Pengullet Lux -> Penking Lux
    {
        from = "Bastet",
        to = "Sekhmet",
        category = "evolution",
        minLevel = 21,
        stone = "evolution",
        conditions = { "day", "inDesert" },
        enabled = true
    }, -- Mau -> Sekhmet (day + inDesert)
    {
        from = "Kelpie",
        to = "Umihebi",
        category = "evolution",
        minLevel = 38,
        stone = "evolution",
        conditions = { "electrified" },
        enabled = true
    }, -- Kelpsea -> Jormuntide (electrified)
    {
        from = "Kelpie",
        to = "Umihebi",
        category = "evolution",
        minLevel = 38,
        stone = "evolution",
        conditions = { "knowsMove:Dragon" },
        enabled = true
    }, -- Kelpsea -> Jormuntide (knowsMove:Dragon)
    {
        from = "Kelpie_Fire",
        to = "Umihebi_Fire",
        category = "evolution",
        minLevel = 38,
        stone = "evolution",
        conditions = { "electrified" },
        enabled = true
    }, -- Kelpsea Ignis -> Jormuntide Ignis (electrified)
    {
        from = "Kelpie_Fire",
        to = "Umihebi_Fire",
        category = "evolution",
        minLevel = 38,
        stone = "evolution",
        conditions = { "knowsMove:Dragon" },
        enabled = true
    }, -- Kelpsea Ignis -> Jormuntide Ignis (knowsMove:Dragon)
    {
        from = "Carbunclo",
        to = "BerryGoat",
        category = "evolution",
        minLevel = 25,
        stone = "evolution",
        enabled = true
    }, -- Lifmunk -> Caprity
    {
        from = "BerryGoat",
        to = "SkyDragon_Grass",
        category = "evolution",
        minLevel = 42,
        stone = "evolution",
        enabled = true
    }, -- Caprity -> Quivern Botan
    {
        from = "PinkRabbit_Grass",
        to = "FlowerDoll",
        category = "evolution",
        minLevel = 30,
        stone = "evolution",
        enabled = true
    }, -- Ribbuny Botan -> Petallia
    {
        from = "PinkRabbit",
        to = "FlowerDoll_Fire",
        category = "evolution",
        minLevel = 30,
        stone = "evolution",
        enabled = true
    }, -- Ribbuny -> Petallia Ignis
    {
        from = "FlowerRabbit",
        to = "VenusFlytrap",
        category = "evolution",
        minLevel = 28,
        stone = "evolution",
        enabled = true
    }, -- Flopie -> Carnibora
    {
        from = "LeafPrincess",
        to = "LilyQueen",
        category = "evolution",
        minLevel = 40,
        stone = "evolution",
        enabled = true
    }, -- Lullu -> Lyleen
    {
        from = "LeafMomonga",
        to = "GrassPanda",
        category = "evolution",
        minLevel = 32,
        stone = "evolution",
        enabled = true
    }, -- Herbil -> Mossanda
    {
        from = "CloverFairy",
        to = "GrassMinotaur",
        category = "evolution",
        minLevel = 30,
        stone = "evolution",
        enabled = true
    }, -- Clovee -> Elgrove
    {
        from = "LittleBriarRose",
        to = "SakuraSaurus",
        category = "evolution",
        minLevel = 28,
        stone = "evolution",
        enabled = true
    }, -- Bristla -> Broncherry
    {
        from = "SakuraSaurus",
        to = "Plesiosaur",
        category = "evolution",
        minLevel = 48,
        stone = "evolution",
        enabled = true
    }, -- Broncherry -> Braloha
    {
        from = "NegativeKoala",
        to = "BadCatgirl",
        category = "evolution",
        minLevel = 36,
        stone = "evolution",
        enabled = true
    }, -- Depresso -> Nyafia
    {
        from = "OctopusGirl",
        to = "SnakeGirl",
        category = "evolution",
        minLevel = 40,
        stone = "evolution",
        enabled = true
    }, -- Gloopie -> Venusa
    {
        from = "WizardOwl",
        to = "BlackGriffon",
        category = "evolution",
        minLevel = 48,
        stone = "evolution",
        enabled = true
    }, -- Hoocrates -> Shadowbeak
    {
        from = "Bastet",
        to = "GhostBlackCat",
        category = "evolution",
        minLevel = 21,
        stone = "evolution",
        conditions = { "night" },
        enabled = true
    }, -- Mau -> Wispaw (night)
    {
        from = "Bastet",
        to = "GhostBlackCat",
        category = "evolution",
        minLevel = 21,
        stone = "evolution",
        conditions = { "inCave" },
        enabled = true
    }, -- Mau -> Wispaw (inCave)
    {
        from = "NightFox",
        to = "AmaterasuWolf_Dark",
        category = "evolution",
        minLevel = 36,
        stone = "evolution",
        enabled = true
    }, -- Nox -> Kitsun Noct
    {
        from = "CatBat",
        to = "CatVampire",
        category = "evolution",
        minLevel = 35,
        stone = "evolution",
        enabled = true
    }, -- Tombat -> Felbat
    {
        from = "ElecCat",
        to = "ElecPanda",
        category = "evolution",
        minLevel = 38,
        stone = "evolution",
        enabled = true
    }, -- Sparkit -> Grizzbolt
    {
        from = "ElecLizard",
        to = "KingSunfish_Thunder",
        category = "evolution",
        minLevel = 25,
        stone = "evolution",
        enabled = true
    }, -- Slowatt -> Solmora Lux
    {
        from = "ElecPomeranian",
        to = "ThunderDog",
        category = "evolution",
        minLevel = 25,
        stone = "evolution",
        enabled = true
    }, -- Puffolt -> Rayhound
    {
        from = "ThunderDog",
        to = "ThunderDragonMan",
        category = "evolution",
        minLevel = 42,
        stone = "evolution",
        enabled = true
    }, -- Rayhound -> Orserk
    {
        from = "Penguin_Electric",
        to = "ThunderFluffyBird",
        category = "evolution",
        minLevel = 31,
        stone = "evolution",
        conditions = { "electrified" },
        enabled = true
    }, -- Pengullet Lux -> Dynamoff (electrified)
    {
        from = "Penguin_Electric",
        to = "ThunderFluffyBird",
        category = "evolution",
        minLevel = 31,
        stone = "evolution",
        conditions = { "inSanctuary" },
        enabled = true
    }, -- Pengullet Lux -> Dynamoff (inSanctuary)
    {
        from = "Kitsunebi",
        to = "FlameBuffalo",
        category = "evolution",
        minLevel = 32,
        stone = "evolution",
        enabled = true
    }, -- Foxparks -> Arsox
    {
        from = "SharkKid_Fire",
        to = "StuffedShark_Fire",
        category = "evolution",
        minLevel = 36,
        stone = "evolution",
        enabled = true
    }, -- Gobfin Ignis -> Finsider Ignis
    {
        from = "Kelpie_Fire",
        to = "Suzaku",
        category = "evolution",
        minLevel = 38,
        stone = "evolution",
        conditions = { "inWater" },
        enabled = true
    }, -- Kelpsea Ignis -> Suzaku (inWater)
    {
        from = "Kelpie",
        to = "Suzaku_Water",
        category = "evolution",
        minLevel = 38,
        stone = "evolution",
        conditions = { "inWater" },
        enabled = true
    }, -- Kelpsea -> Suzaku Aqua (inWater)
    {
        from = "LavaGirl",
        to = "FoxMage",
        category = "evolution",
        minLevel = 32,
        stone = "evolution",
        enabled = true
    }, -- Flambelle -> Wixen
    {
        from = "FoxMage",
        to = "KabukiMan",
        category = "evolution",
        minLevel = 42,
        stone = "evolution",
        enabled = true
    }, -- Wixen -> Renjishi
    {
        from = "FireKirin",
        to = "Manticore",
        category = "evolution",
        minLevel = 35,
        stone = "evolution",
        enabled = true
    }, -- Pyrin -> Blazehowl
    {
        from = "FireKirin_Dark",
        to = "Manticore_Dark",
        category = "evolution",
        minLevel = 35,
        stone = "evolution",
        enabled = true
    }, -- Pyrin Noct -> Blazehowl Noct
    {
        from = "IceSeal_Ground",
        to = "SumoDog",
        category = "evolution",
        minLevel = 36,
        stone = "evolution",
        enabled = true
    }, -- Polapup Terra -> Bulldosu
    {
        from = "SamuraiDog",
        to = "BrownRabbit",
        category = "evolution",
        minLevel = 28,
        stone = "evolution",
        enabled = true
    }, -- Pupperai -> Lapiron
    {
        from = "TentacleTurtle_Ground",
        to = "DrillGame",
        category = "evolution",
        minLevel = 25,
        stone = "evolution",
        enabled = true
    }, -- Turtacle Terra -> Digtoise
    {
        from = "DrillGame",
        to = "CubeTurtle",
        category = "evolution",
        minLevel = 42,
        stone = "evolution",
        enabled = true
    }, -- Digtoise -> Tetroise 
    {
        from = "Kitsunebi_Ice",
        to = "IceFox",
        category = "evolution",
        minLevel = 32,
        stone = "evolution",
        enabled = true
    }, -- Foxparks Cryst -> Foxcicle
    {
        from = "BirdDragon_Ice",
        to = "ThunderBird_Ice",
        category = "evolution",
        minLevel = 38,
        stone = "evolution",
        enabled = true
    }, -- Vanwyrm Cryst -> Beakon Cryst
    {
        from = "Hedgehog_Ice",
        to = "WhiteTiger",
        category = "evolution",
        minLevel = 36,
        stone = "evolution",
        enabled = true
    }, -- Jolthog Cryst -> Cryolinx
    {
        from = "FluffyBird",
        to = "WhiteMoth",
        category = "evolution",
        minLevel = 28,
        stone = "evolution",
        enabled = true
    }, -- Muffly -> Sibelyx
    {
        from = "Bastet_Ice",
        to = "BlackPuppy_Ice",
        category = "evolution",
        minLevel = 21,
        stone = "evolution",
        enabled = true
    }, -- Mau Cryst -> Smokie Cryst
    {
        from = "PinkCat",
        to = "LongCat",
        category = "evolution",
        minLevel = 28,
        stone = "evolution",
        enabled = true
    }, -- Cattiva -> Valentail
    {
        from = "SweetsSheep",
        to = "PinkLizard",
        category = "evolution",
        minLevel = 21,
        stone = "evolution",
        enabled = true
    }, -- Woolipop -> Lovander
    {
        from = "CuteFox",
        to = "SifuDog",
        category = "evolution",
        minLevel = 30,
        stone = "evolution",
        enabled = true
    }, -- Vixy -> Dogen
    {
        from = "NightBlueHorse_Neutral",
        to = "LegendDeer",
        category = "evolution",
        minLevel = 50,
        stone = "evolution",
        enabled = true
    }, -- Starryon Primo -> Hartalis
    {
        from = "NegativeOctopus_Neutral",
        to = "OctopusGirl_Neutral",
        category = "evolution",
        minLevel = 25,
        stone = "evolution",
        enabled = true
    }, -- Killamari Primo -> Gloopie Primo
    -- ==================== Fun chains (deliberate jokes) ====================
    {
        from = "MopKing",
        to = "SmallYeti",
        category = "funchain",
        minLevel = 45,
        stone = "evolution",
        enabled = true
    }, -- Sweepa -> Snugloo
    {
        from = "PinkCat",
        to = "BadCatgirl",
        category = "funchain",
        minLevel = 35,
        stone = "evolution",
        enabled = false
    }, -- Cattiva -> Nyafia
    {
        from = "SmallArmadillo",
        to = "DrillGame",
        category = "funchain",
        minLevel = 16,
        stone = "evolution",
        enabled = true
    }, -- Kikit -> Digtoise
    {
        from = "Ganesha",
        to = "GrassMammoth_Ice",
        category = "funchain",
        minLevel = 40,
        stone = "evolution",
        enabled = true
    }, -- Teafant -> Mammorest Cryst
    -- ==================== Element adaptations (same species) ====================
    {
        from = "AmaterasuWolf",
        to = "AmaterasuWolf_Dark",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Kitsun -> Kitsun Noct
    {
        from = "Baphomet",
        to = "Baphomet_Dark",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Incineram -> Incineram Noct
    {
        from = "Bastet",
        to = "Bastet_Ice",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Mau -> Mau Cryst
    {
        from = "BerryGoat",
        to = "BerryGoat_Dark",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Caprity -> Caprity Noct
    {
        from = "BirdDragon",
        to = "BirdDragon_Ice",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Vanwyrm -> Vanwyrm Cryst
    {
        from = "BlackPuppy",
        to = "BlackPuppy_Ice",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Smokie -> Smokie Cryst
    {
        from = "BlueDragon",
        to = "BlueDragon_Ice",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Azurobe -> Azurobe Cryst
    {
        from = "BluePlatypus",
        to = "BluePlatypus_Fire",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Fuack -> Fuack Ignis
    {
        from = "CactusDoll",
        to = "CactusDoll_Dark",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Needoll -> Needoll Noct
    {
        from = "CaptainPenguin",
        to = "CaptainPenguin_Black",
        category = "adaptation",
        minLevel = 35,
        stone = "adaptation",
        enabled = true
    }, -- Penking -> Penking Lux
    {
        from = "CatMage",
        to = "CatMage_Fire",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Katress -> Katress Ignis
    {
        from = "CubeTurtle",
        to = "CubeTurtle_Neutral",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Tetroise  -> Tetroise Primo
    {
        from = "DarkScorpion",
        to = "DarkScorpion_Ground",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Menasting -> Menasting Terra
    {
        from = "Deer",
        to = "Deer_Ground",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Eikthyrdeer -> Eikthyrdeer Terra
    {
        from = "ElecSnail",
        to = "ElecSnail_Fire",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Snock -> Snock Ignis
    {
        from = "ElecSnail",
        to = "ElecSnail_Ground",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Snock -> Snock Lux
    {
        from = "FairyDragon",
        to = "FairyDragon_Water",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Elphidran -> Elphidran Aqua
    {
        from = "FengyunDeeper",
        to = "FengyunDeeper_Electric",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Fenglope -> Fenglope Lux
    {
        from = "FireKirin",
        to = "FireKirin_Dark",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Pyrin -> Pyrin Noct
    {
        from = "FlowerDinosaur",
        to = "FlowerDinosaur_Electric",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Dinossom -> Dinossom Lux
    {
        from = "FlowerDoll",
        to = "FlowerDoll_Fire",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Petallia -> Petallia Ignis
    {
        from = "FlyingManta",
        to = "FlyingManta_Thunder",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Celaray -> Celaray Lux
    {
        from = "FoxMage",
        to = "FoxMage_Dark",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Wixen -> Wixen Noct
    {
        from = "GhostAnglerfish",
        to = "GhostAnglerfish_Fire",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Ghangler -> Ghangler Ignis
    {
        from = "GhostDragon",
        to = "GhostDragon_Fire",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Eidrolon -> Eidrolon Ignis
    {
        from = "GhostRabbit",
        to = "GhostRabbit_Grass",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Nitemary -> Nitemary Botan
    {
        from = "Gorilla",
        to = "Gorilla_Ground",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Gorirat -> Gorirat Terra
    {
        from = "GrassGolem",
        to = "GrassGolem_Dark",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Dualith -> Dualith Noct
    {
        from = "GrassMammoth",
        to = "GrassMammoth_Ice",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Mammorest -> Mammorest Cryst
    {
        from = "GrassMinotaur",
        to = "GrassMinotaur_Ice",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Elgrove -> Elgrove Cryst
    {
        from = "GrassPanda",
        to = "GrassPanda_Electric",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Mossanda -> Mossanda Lux
    {
        from = "HadesBird",
        to = "HadesBird_Electric",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Helzephyr -> Helzephyr Lux
    {
        from = "Hedgehog",
        to = "Hedgehog_Ice",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Jolthog -> Jolthog Cryst
    {
        from = "HerculesBeetle",
        to = "HerculesBeetle_Ground",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Warsect -> Warsect Terra
    {
        from = "Horus",
        to = "Horus_Water",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Faleris -> Faleris Aqua
    {
        from = "IceHorse",
        to = "IceHorse_Dark",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Frostallion -> Frostallion Noct
    {
        from = "IceNarwhal",
        to = "IceNarwhal_Fire",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Whalaska -> Whalaska Ignis
    {
        from = "IceSeal",
        to = "IceSeal_Ground",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Polapup -> Polapup Terra
    {
        from = "Kelpie",
        to = "Kelpie_Fire",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Kelpsea -> Kelpsea Ignis
    {
        from = "KendoFrog",
        to = "KendoFrog_Dark",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Croajiro -> Croajiro Noct
    {
        from = "KingAlpaca",
        to = "KingAlpaca_Ice",
        category = "adaptation",
        minLevel = 35,
        stone = "adaptation",
        enabled = true
    }, -- Kingpaca -> Kingpaca Cryst
    {
        from = "KingBahamut",
        to = "KingBahamut_Dragon",
        category = "adaptation",
        minLevel = 40,
        stone = "adaptation",
        enabled = true
    }, -- Blazamut -> Blazamut Ryu
    {
        from = "KingSunfish",
        to = "KingSunfish_Thunder",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Solmora -> Solmora Lux
    {
        from = "Kirin",
        to = "Kirin_Ice",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Univolt -> Univolt Cryst
    {
        from = "Kitsunebi",
        to = "Kitsunebi_Ice",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Foxparks -> Foxparks Cryst
    {
        from = "LazyCatfish",
        to = "LazyCatfish_Gold",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Dumud -> Dumud Gild
    {
        from = "LazyDragon",
        to = "LazyDragon_Electric",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        conditions = { "electrified" },
        enabled = true
    }, -- Relaxaurus -> Relaxaurus Lux (electrified)
    {
        from = "LilyQueen",
        to = "LilyQueen_Dark",
        category = "adaptation",
        minLevel = 35,
        stone = "adaptation",
        enabled = true
    }, -- Lyleen -> Lyleen Noct
    {
        from = "LizardMan",
        to = "LizardMan_Fire",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Leezpunk -> Leezpunk Ignis
    {
        from = "Manticore",
        to = "Manticore_Dark",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Blazehowl -> Blazehowl Noct
    {
        from = "Monkey",
        to = "Monkey_Fire",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Tanzee -> Tanzee Ignis
    {
        from = "Monkey",
        to = "Monkey_Ice",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Tanzee -> Tanzee Cryst
    {
        from = "MushroomDragon",
        to = "MushroomDragon_Dark",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Shroomer -> Shroomer Noct
    {
        from = "NegativeOctopus",
        to = "NegativeOctopus_Neutral",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Killamari -> Killamari Primo
    {
        from = "NightBlueHorse",
        to = "NightBlueHorse_Neutral",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Starryon -> Starryon Primo
    {
        from = "NightLady",
        to = "NightLady_Dark",
        category = "adaptation",
        minLevel = 35,
        stone = "adaptation",
        enabled = true
    }, -- Bellanoir -> Bellanoir Libero
    {
        from = "OctopusGirl",
        to = "OctopusGirl_Neutral",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Gloopie -> Gloopie Primo
    {
        from = "Penguin",
        to = "Penguin_Electric",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Pengullet -> Pengullet Lux
    {
        from = "PinkRabbit",
        to = "PinkRabbit_Grass",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Ribbuny -> Ribbuny Botan
    {
        from = "PlantSlime",
        to = "PlantSlime_Flower",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Gumoss -> Gumoss (Special)
    {
        from = "RaijinDaughter",
        to = "RaijinDaughter_Water",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Dazzi -> Dazzi Noct
    {
        from = "RobinHood",
        to = "RobinHood_Ground",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Robinquill -> Robinquill Terra
    {
        from = "RockBeast",
        to = "RockBeast_Ice",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Pierdon -> Pierdon Cryst
    {
        from = "Ronin",
        to = "Ronin_Dark",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Bushi -> Bushi Noct
    {
        from = "SakuraSaurus",
        to = "SakuraSaurus_Water",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Broncherry -> Broncherry Aqua
    {
        from = "ScorpionMan",
        to = "ScorpionMan_Electric",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Prixter -> Prixter Lux
    {
        from = "Serpent",
        to = "Serpent_Ground",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Surfent -> Surfent Terra
    {
        from = "SharkKid",
        to = "SharkKid_Fire",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Gobfin -> Gobfin Ignis
    {
        from = "SkyDragon",
        to = "SkyDragon_Grass",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Quivern -> Quivern Botan
    {
        from = "StuffedShark",
        to = "StuffedShark_Fire",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Finsider -> Finsider Ignis
    {
        from = "Suzaku",
        to = "Suzaku_Water",
        category = "adaptation",
        minLevel = 40,
        stone = "adaptation",
        conditions = { "inWater" },
        enabled = true
    }, -- Suzaku -> Suzaku Aqua (inWater)
    {
        from = "SweetsSheep",
        to = "SweetsSheep_Ground",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Woolipop -> Woolipop Terra
    {
        from = "SwordCutlassfish",
        to = "SwordCutlassfish_Fire",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Skutlass -> Skutlass Ignis
    {
        from = "TentacleTurtle",
        to = "TentacleTurtle_Ground",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Turtacle -> Turtacle Terra
    {
        from = "ThunderBird",
        to = "ThunderBird_Ice",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Beakon -> Beakon Cryst
    {
        from = "ThunderDog",
        to = "ThunderDog_Ice",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Rayhound -> Rayhound Cryst
    {
        from = "Umihebi",
        to = "Umihebi_Fire",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Jormuntide -> Jormuntide Ignis
    {
        from = "VolcanicMonster",
        to = "VolcanicMonster_Ice",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Reptyro -> Reptyro Cryst
    {
        from = "VolcanoDragon",
        to = "VolcanoDragon_Ice",
        category = "adaptation",
        minLevel = 40,
        stone = "adaptation",
        enabled = true
    }, -- Moldron -> Moldron Cryst
    {
        from = "WeaselDragon",
        to = "WeaselDragon_Fire",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Chillet -> Chillet Ignis
    {
        from = "Werewolf",
        to = "Werewolf_Ice",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Loupmoon -> Loupmoon Cryst
    {
        from = "WhiteDeer",
        to = "WhiteDeer_Dark",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Celesdir -> Celesdir Noct
    {
        from = "WhiteMoth",
        to = "WhiteMoth_Neutral",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Sibelyx -> Sibelyx Primo
    {
        from = "WhiteTiger",
        to = "WhiteTiger_Ground",
        category = "adaptation",
        minLevel = 35,
        stone = "adaptation",
        enabled = true
    }, -- Cryolinx -> Cryolinx Terra
    {
        from = "WindChimes",
        to = "WindChimes_Ice",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Hangyu -> Hangyu Cryst
    {
        from = "WingGolem",
        to = "WingGolem_Fire",
        category = "adaptation",
        minLevel = 30,
        stone = "adaptation",
        enabled = true
    }, -- Knocklem -> Knocklem Ignis
    {
        from = "Yeti",
        to = "Yeti_Grass",
        category = "adaptation",
        minLevel = 45,
        stone = "adaptation",
        enabled = true
    }, -- Wumpo -> Wumpo Botan

    -- ==================== Community curation (1.9.0) ====================
    -- These links extend the published tree without replacing any shipped
    -- connection. Their gates deliberately cover every 1.9 condition family,
    -- so a server author can encounter each syntax in a working example.
    {
        from = "SheepBall",
        to = "WoolFox",
        category = "evolution",
        minLevel = 18,
        stone = "evolution",
        conditions = { "knowsWaza:AirCanon" },
        enabled = true
    }, -- Lamball -> Cremis
    {
        from = "WoolFox",
        to = "FluffyBird",
        category = "evolution",
        minLevel = 28,
        stone = "evolution",
        conditions = { "hasPassive:Rare" },
        enabled = true
    }, -- Cremis -> Muffly
    {
        from = "FluffyBird",
        to = "SnowPeafowl",
        category = "evolution",
        minLevel = 36,
        stone = "evolution",
        conditions = { "hasItem:Money:5000" },
        enabled = true
    }, -- Muffly -> Frostplume
    {
        from = "CuteFox",
        to = "NightFox",
        category = "evolution",
        minLevel = 30,
        stone = "evolution",
        conditions = {
            "condenserRank:4", "soulHP:10", "soulAttack:10",
            "soulDefense:10", "soulCraftSpeed:10"
        },
        enabled = true
    }, -- Vixy -> Nox
    {
        from = "NightFox",
        to = "FoxExorcist",
        category = "evolution",
        minLevel = 42,
        stone = "evolution",
        conditions = { "fedFood:Baked_Berries" },
        enabled = true
    }, -- Nox -> Flaracle
    {
        from = "GhostRabbit",
        to = "GhostBlackCat",
        category = "funchain",
        minLevel = 28,
        stone = "evolution",
        enabled = true
    }, -- Nitemary -> Wispaw
    {
        from = "TentacleTurtle",
        to = "CubeTurtle",
        category = "funchain",
        minLevel = 42,
        stone = "evolution",
        enabled = true
    }, -- Turtacle -> Tetroise
    {
        from = "ElecSnail_Fire",
        to = "Monkey_Ice",
        category = "funchain",
        minLevel = 10,
        stone = "evolution",
        enabled = true
    }, -- Snock Ignis -> Tanzee Cryst
    },
}

-- The prestige roster includes paldex-hidden species referenced by the shipped
-- tree. Keep that immutable source even when a user config or a server sync
-- replaces Config.map later in the session.
Config.builtinMap = Config.map

-- An FName compares without regard to case but remembers the spelling it was
-- first registered with, and that is what ToString hands back. Palworld's own
-- data contains 42 species under two spellings - "SheepBall" 260 times and
-- "Sheepball" once - so which one a session reports depends on load order.
-- Comparing those with == silently drops every pair of that species: the
-- Evolve option greys out and the log claims the species has no evolution.
local canonicalById = nil
local function buildCanonical()
    canonicalById = {}
    -- Later sources overwrite earlier ones, so the most authoritative spelling
    -- ends up in the index: elements_static carries DT_PalMonsterParameter's
    -- own row names, while the two before it reach species that table leaves
    -- out, such as raid-only forms.
    for _, source in ipairs({ "drops_static", "boss_static", "elements_static" }) do
        local okSource, data = pcall(require, source)
        if okSource and type(data) == "table" then
            for id in pairs(data) do
                if type(id) == "string" then canonicalById[id:lower()] = id end
            end
        end
    end
    -- And the map last: a config names the spelling its own pairs are matched
    -- against, so that one has the final say.
    for _, pair in ipairs(Config.map or {}) do
        if type(pair.from) == "string" then canonicalById[pair.from:lower()] = pair.from end
        if type(pair.to) == "string" then canonicalById[pair.to:lower()] = pair.to end
    end
end

-- The spelling the config and the data tables use, for an id the game handed
-- back in whatever case it happened to register. Unknown ids come back
-- unchanged, so a custom species still behaves exactly as before.
function Config.canonicalId(rawId)
    if type(rawId) ~= "string" then return rawId end
    if canonicalById == nil then buildCanonical() end
    local lower = rawId:lower()
    local known = canonicalById[lower]
    if known then return known end
    -- An Alpha carries a BOSS_ prefix, and the game spells those two ways as
    -- well ("BOSS_MopKing" next to "BOSS_Mopking"). The index holds bare
    -- species ids, so resolve the species behind the prefix and put one fixed
    -- prefix spelling back in front of it. Every comparison runs both of its
    -- sides through here, so which spelling that is does not matter.
    local base = lower:match("^boss_(.+)$")
    base = base and canonicalById[base]
    if base then return "BOSS_" .. base end
    return rawId
end

-- Called after the user config replaced or extended the map, so ids that only
-- exist in that file are in the index too.
function Config.resetCanonical()
    canonicalById = nil
end

--- Reads the arrangement a config carries, dropping anything malformed.
---
--- Every value is checked because this file is a stranger's data: a published
--- config travels the internet, and a table where a number belongs would reach
--- the widget that draws it and fail there instead of here. Missing sections
--- are normal - a config from the quick setup has no arrangement at all.
---
--- Whatever happens, Config.arrangement ends up a table with all three
--- sections, so a caller never has to test for nil.
function Config.loadArrangement(user)
    local out = { positions = {}, frames = {}, copies = {} }
    -- Same limit the website enforces before it lets a config be published;
    -- the two have to move together or a valid arrangement starts losing pals.
    local LIMIT = 100000

    if type(user) ~= "table" then user = {} end

    --- A coordinate, or nil for anything a canvas cannot place: not a number
    --- (n ~= n catches NaN), or past the edge of the world in either direction
    --- (which is where an infinity lands).
    local function coord(v)
        local n = tonumber(v)
        if not n or n ~= n or n < -LIMIT or n > LIMIT then return nil end
        return n
    end

    if type(user.positions) == "table" then
        for id, p in pairs(user.positions) do
            if type(id) == "string" and type(p) == "table" then
                local x, y = coord(p.x), coord(p.y)
                if x and y then out.positions[Config.canonicalId(id)] = { x = x, y = y } end
            end
        end
    end

    if type(user.frames) == "table" then
        for _, f in ipairs(user.frames) do
            if type(f) == "table" then
                local x, y, w, h = coord(f.x), coord(f.y), coord(f.w), coord(f.h)
                if x and y and w and h and w > 0 and h > 0 then
                    table.insert(out.frames, {
                        x = x, y = y, w = w, h = h,
                        color = type(f.color) == "string" and f.color or "Neutral",
                        label = type(f.label) == "string" and f.label or "",
                    })
                end
            end
        end
    end

    if type(user.copies) == "table" then
        for _, c in ipairs(user.copies) do
            if type(c) == "table" and type(c.gid) == "string" and type(c.palId) == "string" then
                local x, y = coord(c.x), coord(c.y)
                if x and y then
                    table.insert(out.copies, {
                        gid = c.gid, palId = Config.canonicalId(c.palId), x = x, y = y,
                    })
                end
            end
        end
    end

    Config.arrangement = out
    return out
end

--- True when the config brought a picture worth drawing.
---
--- Placed pals are what decides it. Frames and copies only make sense around
--- pals that already sit somewhere, so a file that carries those and no
--- positions has nothing to draw them against and counts as no picture.
function Config.hasArrangement()
    local a = Config.arrangement
    if type(a) ~= "table" then return false end
    return next(a.positions or {}) ~= nil
end

function Config.findPair(characterId)
    characterId = Config.canonicalId(characterId)
    for _, pair in ipairs(Config.map) do
        if pair.enabled and pair.from == characterId then
            return pair
        end
    end
    return nil
end

-- ALL enabled options for a species (evolution + adaptations) - the choice
-- menu presents these filtered by affordability.
-- Identity of a tree, as a short hex string. FNV-1a over the canonicalized pair
-- list: sorted, so two configs that hold the same pairs in a different order
-- hash the same, and only the fields that decide what an evolution DOES take
-- part. A host and a client comparing this can tell whether they are playing by
-- the same rules without moving the tree itself across the wire.
function Config.treeHash(map)
    map = map or Config.map
    if type(map) ~= "table" then return "0" end

    local lines = {}
    for _, p in ipairs(map) do
        if p.enabled then
            local conds = ""
            if type(p.conditions) == "table" and #p.conditions > 0 then
                local sorted = {}
                for _, c in ipairs(p.conditions) do table.insert(sorted, tostring(c)) end
                table.sort(sorted)
                conds = table.concat(sorted, ",")
            end
            local materials = "-"
            if type(p.materials) == "table" then
                materials = "0"
                if #p.materials > 0 then
                    local encoded = {}
                    for _, item in ipairs(p.materials) do
                        encoded[#encoded + 1] = string.format("%s:%d",
                            tostring(item.id or ""), tonumber(item.count) or 0)
                    end
                    table.sort(encoded)
                    materials = table.concat(encoded, ",")
                end
            end
            table.insert(lines, string.format("%s>%s|%s|%d|%s|%s|%s|%s",
                tostring(p.from), tostring(p.to), tostring(p.category or ""),
                tonumber(p.minLevel) or 0, tostring(p.stone or ""), conds,
                p.autoEvolve == true and "1" or "0", materials))
        end
    end
    table.sort(lines)

    -- FNV-1a, with the 32-bit multiply split into 16-bit halves. The plain
    -- form overflows into a float on the way, and a float has no integer
    -- representation for the next xor - which means the same tree would hash
    -- differently depending on where it ran.
    -- Hex literals, because a decimal constant past 2^31 can arrive as a float
    -- in a Lua that maps numbers onto doubles, and a float cannot be xored.
    local PRIME = 0x01000193
    local hash = 0x811C9DC5

    local function mix(byte)
        hash = hash ~ byte
        -- every intermediate stays under 2^33 on purpose
        local lo = ((hash & 0xFFFF) * PRIME) & 0xFFFFFFFF
        local hi = ((((hash >> 16) & 0xFFFF) * PRIME) & 0xFFFF) << 16
        hash = (lo + hi) & 0xFFFFFFFF
    end

    for _, line in ipairs(lines) do
        for i = 1, #line do mix(line:byte(i)) end
        mix(10)     -- record separator, so concatenation cannot forge a match
    end
    return string.format("%08x", hash), #lines
end

function Config.findPairs(characterId)
    characterId = Config.canonicalId(characterId)
    local result = {}
    for _, pair in ipairs(Config.map) do
        if pair.enabled and pair.category ~= "prestige" and pair.from == characterId then
            table.insert(result, pair)
        end
    end
    return result
end

--- Whether a Pal can still move forward: an enabled evolution or funchain leaves
--- it. An adaptation is the same Pal in another element, not a step forward, so
--- a Pal whose only connections are adaptations is at the end of its line and
--- may prestige. prestige.lua and the editor's lib/prestige.ts judge chain ends
--- by the same rule.
function Config.hasProgressPair(characterId)
    for _, pair in ipairs(Config.findPairs(characterId)) do
        if pair.category ~= "adaptation" then return true end
    end
    return false
end

local FUSION_KINDS = { permanent = true, temporary = true, both = true }

--- Fusion rules from a config file, checked field by field. A rule with an
--- unknown species name stays in (the canonical lookup may still know it), but
--- one without its three species, or with conditions this build cannot read,
--- is dropped with a log line, the same fail-closed way pairs are treated.
function Config.cleanFusions(list)
    local cleaned = {}
    for i, r in ipairs(list) do
        if type(r) ~= "table" or type(r.a) ~= "string" or type(r.b) ~= "string"
            or type(r.to) ~= "string" then
            print(string.format("[Palvolve] fusion rule %d: needs a, b and to, skipped\n", i))
        else
            local rule = {
                a = r.a, b = r.b, to = r.to,
                kind = FUSION_KINDS[r.kind] and r.kind or "both",
                minLevel = math.max(1, math.floor(tonumber(r.minLevel) or 1)),
                enabled = r.enabled ~= false,
            }
            if r.kind ~= nil and not FUSION_KINDS[r.kind] then
                print(string.format("[Palvolve] fusion %s + %s: unknown kind %s, reading it as both\n",
                    r.a, r.b, tostring(r.kind)))
            end
            local keep = true
            if r.conditions ~= nil then
                local clean, dropped = Conditions.sanitize(r.conditions)
                if #dropped > 0 then
                    keep = false
                    print(string.format("[Palvolve] fusion %s + %s: dropped, unknown conditions: %s\n",
                        r.a, r.b, table.concat(dropped, ", ")))
                end
                rule.conditions = (#clean > 0) and clean or nil
            end
            if keep then cleaned[#cleaned + 1] = rule end
        end
    end
    print(string.format("[Palvolve] fusion rules loaded: %d of %d\n", #cleaned, #list))
    return cleaned
end

-- The shipped rules go through the same cleaning as a user's, so a rule
-- without minLevel or kind reads the same either way.
Config.fusions = Config.cleanFusions(Config.fusions)

--- Enabled fusion rules for two species and a fusion kind ("permanent" or
--- "temporary"), in authored order. Species go through the canonical lookup so a
--- rule written with other capitalisation still matches.
function Config.findFusions(a, b, kind)
    local FusionRules = require("fusionrules")
    local rules = {}
    for _, r in ipairs(Config.fusions or {}) do
        rules[#rules + 1] = {
            a = Config.canonicalId(r.a), b = Config.canonicalId(r.b), to = Config.canonicalId(r.to),
            kind = r.kind, minLevel = r.minLevel, conditions = r.conditions, enabled = r.enabled,
        }
    end
    return FusionRules.findRules(rules, Config.canonicalId(a), Config.canonicalId(b), kind)
end

-- Reverse maps for the egg filter, split by category so eggs follow EVOLUTION
-- chains only. Funchain links are always excluded. Both maps point at parents:
-- the walk below only ever moves towards the base of a chain.
--   evoParents[to] = { evolution froms }
--   adaParents[to] = { adaptation froms }
local evoParentsCache, adaParentsCache = nil, nil

--- Everything the config derives from its pair map, built once and kept. When
--- a server hands this client its own tree the map underneath them changes, and
--- a stale spelling table or a stale parent map is the old tree still deciding.
function Config.invalidateDerived()
    canonicalById = nil
    evoParentsCache, adaParentsCache = nil, nil
end

local function eggParents()
    if evoParentsCache == nil then
        evoParentsCache, adaParentsCache = {}, {}
        local function add(map, k, v)
            local list = map[k]
            if not list then list = {}; map[k] = list end
            for _, x in ipairs(list) do if x == v then return end end
            table.insert(list, v)
        end
        for _, pair in ipairs(Config.map) do
            if pair.enabled then
                if pair.category == "evolution" then
                    add(evoParentsCache, pair.to, pair.from)
                elseif pair.category == "adaptation" then
                    add(adaParentsCache, pair.to, pair.from)
                end
            end
        end
    end
    return evoParentsCache, adaParentsCache
end

-- Raw base candidates for an egg of `characterId`, following EVOLUTION chains
-- only. First, peel the id's own adaptation layers to reach the evolution chain
-- beneath it. Then walk evolution parents STRICTLY below the seeds; every node
-- reached that is an adaptation form OR an evolution root is a "family point".
-- Finally, expand each family point to that point itself plus the plain base it
-- adapted from. So an interleaved chain contributes candidates at every
-- adaptation form it passes through, not only at the very bottom. A pure
-- adaptation with no evolution beneath yields nothing, so element variants
-- hatch unchanged. Config.baseFormsOf below resolves these to terminal forms.
local function rawBaseForms(characterId)
    local evoParents, adaParents = eggParents()

    -- plain base(s) of Y: peel Y's adaptation layers to forms with no adaptation
    -- parent (Y itself when it is not an adaptation form)
    local function plainBases(Y)
        if not adaParents[Y] then return { Y } end
        local out, seen, st = {}, {}, { Y }
        while #st > 0 do
            local cur = table.remove(st)
            local ps = adaParents[cur]
            if ps and #ps > 0 then
                for _, p in ipairs(ps) do
                    if not seen[p] then seen[p] = true; table.insert(st, p) end
                end
            else
                table.insert(out, cur)
            end
        end
        return out
    end

    -- A candidate is the reached form itself plus the forms that can be adapted INTO it,
    -- never its sibling variants. Adaptation runs one way (base -> variant), so handing out
    -- a sibling strands the player: from Kelpsea Ignis there is no way back to Kelpsea, while
    -- Kelpsea can still become Ignis and is therefore a fair stand-in for it.
    local family, famSet = {}, {}
    local function addFamily(pointId)
        local function add(id)
            if not famSet[id] then famSet[id] = true; table.insert(family, id) end
        end
        add(pointId)
        for _, b in ipairs(plainBases(pointId)) do add(b) end
    end

    -- seeds: characterId plus its adaptation ancestors
    local seeds, seedSet, astack = {}, { [characterId] = true }, { characterId }
    while #astack > 0 do
        local cur = table.remove(astack)
        table.insert(seeds, cur)
        local ps = adaParents[cur]
        if ps then
            for _, p in ipairs(ps) do
                if not seedSet[p] then seedSet[p] = true; table.insert(astack, p) end
            end
        end
    end

    -- evolution walk strictly below the seeds; expand every family point
    -- (adaptation form or evolution root) it reaches
    local visited, estack = {}, {}
    for _, s in ipairs(seeds) do
        local ps = evoParents[s]
        if ps then for _, p in ipairs(ps) do table.insert(estack, p) end end
    end
    while #estack > 0 do
        local cur = table.remove(estack)
        if not visited[cur] then
            visited[cur] = true
            if adaParents[cur] or not evoParents[cur] then addFamily(cur) end
            local ps = evoParents[cur]
            if ps then
                for _, p in ipairs(ps) do
                    if not visited[p] then table.insert(estack, p) end
                end
            end
        end
    end

    -- never resolve to the egg's own species
    if famSet[characterId] then
        local filtered = {}
        for _, id in ipairs(family) do
            if id ~= characterId then table.insert(filtered, id) end
        end
        return filtered
    end
    return family
end

-- All distinct base forms an egg of `characterId` may hatch. Resolves the raw
-- candidates to TERMINAL forms: a candidate that is itself an evolution target
-- (an intermediate on an interleaved chain, where an element-adapted form also
-- evolves from something) is replaced by its own base forms. This makes every
-- returned candidate a fixed point, so the egg filter's per-egg pick is stable
-- and repeated hook fires never re-normalize a chosen base to a deeper one.
function Config.baseFormsOf(characterId)
    local result, resultSet, seen = {}, {}, {}
    local worklist = {}
    for _, c in ipairs(rawBaseForms(characterId)) do table.insert(worklist, c) end
    while #worklist > 0 do
        local cur = table.remove(worklist)
        if not seen[cur] then
            seen[cur] = true
            local sub = rawBaseForms(cur)
            if #sub == 0 then
                if cur ~= characterId and not resultSet[cur] then
                    resultSet[cur] = true
                    table.insert(result, cur)
                end
            else
                for _, s in ipairs(sub) do
                    if not seen[s] then table.insert(worklist, s) end
                end
            end
        end
    end
    return result
end

-- Deterministic single base (first reachable) - kept for any caller that does
-- not want the random pick; the egg filter uses baseFormsOf directly.
function Config.baseFormOf(characterId)
    return (Config.baseFormsOf(characterId))[1]
end

-- Where the mod's scripts folder would find its own config_user.lua, or nil.
-- Both durable locations win over this one, and a mod update replaces the
-- whole folder, so a config kept here is lost on the next update.
local function scriptsConfigPath()
    local found = nil
    pcall(function() found = package.searchpath("config_user", package.path) end)
    return found
end

-- The install's own Saved folder, derived from this file's path:
--   <root>\Pal\Saved\Palvolve
-- On a rented dedicated server this is the only durable spot an admin can
-- reach over FTP: %LocalAppData% belongs to the host's Windows account, and
-- the mod folder is replaced whenever the mod is updated.
-- Cutting at "Binaries" instead of walking up from the Win64 folder keeps
-- every install layout in reach: the game-managed one nests the mod four
-- levels deeper (Win64\Mods\NativeMods\UE4SS\Mods\Palvolve).
local function installSavedDir()
    local src = ""
    pcall(function() src = debug.getinfo(1, "S").source or "" end)
    local palDir = src:match("^@?(.*)[/\\][Bb]inaries[/\\]")
    if not palDir then
        -- Some loaders hand out a chunk name rather than a path. The module
        -- search knows where this file really came from, and answers with an
        -- absolute path.
        local found = nil
        pcall(function() found = package.searchpath("config", package.path) end)
        if found then palDir = found:match("^(.*)[/\\][Bb]inaries[/\\]") end
    end
    if not palDir then return nil end
    return palDir .. "\\Saved\\Palvolve"
end

--- Where the mod keeps state that has to outlive a crash: the same folder a
--- config_user.lua goes into, %LocalAppData% on a player's machine and the
--- install's own Saved folder on a dedicated server.
function Config.stateDir()
    if Role.isDedicated() then return installSavedDir() end
    local base = os.getenv("LOCALAPPDATA")
    if base and base ~= "" then return base .. "\\Pal\\Saved\\Palvolve" end
    return installSavedDir()
end

-- Existence is probed separately from loadfile so a file that IS there but
-- does not compile reports its syntax error instead of silently falling
-- through as if nothing had been dropped in the folder.
local function readConfigAt(path)
    local present = io.open(path, "r")
    if not present then return nil end
    present:close()
    local chunk, loadErr = loadfile(path)
    if not chunk then
        print(string.format("[Palvolve] user config at %s does not compile: %s\n",
            path, tostring(loadErr)))
        return nil
    end
    local okChunk, result = pcall(chunk)
    if okChunk and type(result) == "table" then return result end
    print(string.format("[Palvolve] user config at %s did not return a table: %s\n",
        path, tostring(result)))
    return nil
end

-- Makes a drop folder exist so users only have to paste the path; probes
-- first to avoid a shell call on every start.
--- Makes the drop folder exist and says whether it does. It used to try once
--- and never look: a server where os.execute is not allowed to spawn a shell
--- kept reporting nothing at all, and the admin saw no folder and no reason.
local function ensureDir(dir)
    local function writable()
        local probe = io.open(dir .. "\\.palvolve", "w")
        if not probe then return false end
        probe:close()
        os.remove(dir .. "\\.palvolve")
        return true
    end
    if writable() then return true end
    pcall(os.execute, 'mkdir "' .. dir .. '" >nul 2>nul')
    if writable() then return true end
    print(string.format("[Palvolve] [ERROR] could not create %s - create the folder by hand "
        .. "and put config_user.lua in it\n", dir))
    return false
end

--- Copies a file byte for byte. Binary mode on both ends, because a config is
--- UTF-8 and text mode would rewrite its line endings on the way through.
local function copyFile(from, to)
    local src, openErr = io.open(from, "rb")
    if not src then return false, "cannot read " .. from .. ": " .. tostring(openErr) end
    local data, readErr = src:read("*a")
    local srcClosed, srcCloseErr = src:close()
    if not data and not srcClosed then
        return false, "read and close failed for " .. from .. ": "
            .. tostring(readErr) .. "; " .. tostring(srcCloseErr)
    end
    if not data then return false, "read failed for " .. from .. ": " .. tostring(readErr) end
    if not srcClosed then return false, "close failed for " .. from .. ": " .. tostring(srcCloseErr) end
    local dst, dstOpenErr = io.open(to, "wb")
    if not dst then return false, "cannot write " .. to .. ": " .. tostring(dstOpenErr) end
    local wrote, writeErr = dst:write(data)
    local dstClosed, dstCloseErr = dst:close()
    if not wrote and not dstClosed then
        return false, "write and close failed for " .. to .. ": "
            .. tostring(writeErr) .. "; " .. tostring(dstCloseErr)
    end
    if not wrote then return false, "write failed for " .. to .. ": " .. tostring(writeErr) end
    if not dstClosed then return false, "close failed for " .. to .. ": " .. tostring(dstCloseErr) end

    local check, checkOpenErr = io.open(to, "rb")
    if not check then return false, "cannot verify " .. to .. ": " .. tostring(checkOpenErr) end
    local verify, verifyReadErr = check:read("*a")
    local checkClosed, checkCloseErr = check:close()
    if not verify and not checkClosed then
        return false, "verification read and close failed for " .. to .. ": "
            .. tostring(verifyReadErr) .. "; " .. tostring(checkCloseErr)
    end
    if not verify then return false, "verification read failed for " .. to .. ": " .. tostring(verifyReadErr) end
    if not checkClosed then return false, "verification close failed for " .. to .. ": " .. tostring(checkCloseErr) end
    if verify ~= data then return false, "verification mismatch for " .. to end
    return true
end

local MOVED_NOTICE = "config_user-moved.txt"

--- How many replaced configs are kept. Five, because the drop that costs
--- someone their tree is rarely the first one: something looks wrong, they drop
--- another file to fix it, and a single backup slot has already forgotten the
--- config they actually wanted back.
local BACKUP_KEEP = 5

--- The files in `dir` whose name starts with `prefix`, or nil if the folder
--- cannot be listed.
---
--- Shelling out because Lua has no directory listing and UE4SS ships no lfs.
--- `dir /b` writes bare names, one per line. This runs only when a config is
--- actually migrated, which is rare, so the cost of a shell call does not sit
--- on the startup path.
local function listFiles(dir, prefix)
    local temp = os.tmpname()
    -- os.tmpname returns a bare name on Windows, which lands in the working
    -- directory - the game's, not ours. Anchor it next to the file instead.
    if not temp:find("[/\\]") then temp = dir .. "\\" .. temp end
    local function cleanupTemp()
        local removed, removeErr, removeCode = os.remove(temp)
        if removed then
            print(string.format("[Palvolve] [INFO] temporary backup list removed from %s\n", temp))
        elseif removeCode == 2 then
            print(string.format("[Palvolve] [INFO] temporary backup list cleanup skipped at %s: file absent\n",
                temp))
        else
            print(string.format("[Palvolve] [WARN] temporary backup list cleanup failed at %s: %s\n",
                temp, tostring(removeErr)))
        end
    end
    local called, result, resultKind, resultCode = pcall(os.execute,
        string.format('dir /b "%s\\%s*" > "%s" 2>nul', dir, prefix, temp))
    if not called then
        print(string.format("[Palvolve] [ERROR] backup listing command failed for %s: %s\n",
            dir, tostring(result)))
        cleanupTemp()
        return nil
    end
    if not (result == true or result == 0) then
        print(string.format("[Palvolve] [ERROR] backup listing command failed for %s: %s %s\n",
            dir, tostring(resultKind), tostring(resultCode)))
        cleanupTemp()
        return nil
    end
    local handle, openErr = io.open(temp, "r")
    if not handle then
        print(string.format("[Palvolve] [ERROR] temporary backup list could not be read at %s: %s\n",
            temp, tostring(openErr)))
        cleanupTemp()
        return nil
    end
    local names = {}
    for line in handle:lines() do
        local name = line:gsub("%s+$", "")
        if name ~= "" then table.insert(names, name) end
    end
    local closed, closeErr = handle:close()
    if not closed then
        print(string.format("[Palvolve] [ERROR] temporary backup list close failed at %s: %s\n",
            temp, tostring(closeErr)))
        cleanupTemp()
        return nil
    end
    cleanupTemp()
    return names
end

--- Copies whatever is at `target` aside under a timestamped name and drops the
--- oldest ones past BACKUP_KEEP.
---
--- The timestamp is fixed width and ordered biggest unit first, so sorting the
--- names sorts them by age and no file has to be stat-ed to find the oldest.
---
--- Returns the backup path, or nil plus a reason. A folder that cannot be
--- listed is NOT a failure: the backup is written and nothing is pruned, which
--- errs towards keeping too much rather than deleting someone's config.
local function backupExisting(target)
    local stamp = os.date("%Y-%m-%d_%H%M%S")
    local path = string.format("%s.%s.bak", target, stamp)
    local ok, err = copyFile(target, path)
    if not ok then
        local removed, removeErr, removeCode = os.remove(path)
        if removed then
            print(string.format("[Palvolve] [INFO] failed backup copy removed from %s\n", path))
        elseif removeCode == 2 then
            print(string.format("[Palvolve] [INFO] failed backup cleanup skipped at %s: file absent\n", path))
        else
            print(string.format("[Palvolve] [WARN] failed backup copy could not be removed from %s: %s\n",
                path, tostring(removeErr)))
        end
        return nil, err
    end

    local dir, file = target:match("^(.*)[/\\]([^/\\]+)$")
    if not dir then return path end
    local names = listFiles(dir, file .. ".")
    if not names then
        print(string.format("[Palvolve] [WARN] backup written to %s, but old backups could not be listed and were kept\n",
            path))
        return path
    end

    local backups = {}
    for _, name in ipairs(names) do
        if name:match("^" .. file:gsub("%p", "%%%0") .. "%.%d.*%.bak$") then
            table.insert(backups, name)
        end
    end
    if #backups <= BACKUP_KEEP then return path end
    table.sort(backups) -- oldest first
    for i = 1, #backups - BACKUP_KEEP do
        local oldPath = dir .. "\\" .. backups[i]
        local removed, removeErr = os.remove(oldPath)
        if not removed then
            print(string.format("[Palvolve] [WARN] old backup cleanup failed at %s: %s\n",
                oldPath, tostring(removeErr)))
        end
    end
    return path
end

--- Moves a config_user.lua dropped into the mod's own scripts folder to the
--- update-proof location, and leaves a note behind saying where it went.
---
--- The scripts folder is the one spot people find on their own, because it is
--- where the mod is. It is also the one spot a mod update replaces, so a config
--- left there disappears without warning at the worst possible moment. Warning
--- about it, which is what this used to do, puts the work back on the reader
--- and only when they happen to read the log.
---
--- The dropped file wins over whatever is already at the target: someone who
--- just put a file next to the mod means that one. The previous config is kept
--- as .bak - it is still overwritten, but a wrong drop does not cost someone
--- the tree they spent an evening on.
---
--- A file that does not compile is NOT moved. It would replace a working config
--- with one the mod refuses to load, and the loader would then fall back to the
--- built-in tree while the author's own config sat in .bak, which is a worse
--- place to be than the one they started in.
local function migrateScriptsConfig(targetDir)
    local source = scriptsConfigPath()
    if not source then
        print("[Palvolve] [INFO] no config migration needed: no config_user.lua is in the mod folder\n")
        return
    end
    if not targetDir then
        print(string.format("[Palvolve] [ERROR] config migration not attempted for %s: target folder is unavailable\n",
            source))
        return
    end
    local target = targetDir .. "\\config_user.lua"
    if source:lower() == target:lower() then
        print(string.format("[Palvolve] [INFO] config migration skipped: %s is already the durable location\n",
            target))
        return
    end

    if not readConfigAt(source) then
        print(string.format("[Palvolve] [WARN] %s is not a usable config, so it was left where it is\n",
            source))
        return
    end
    if not ensureDir(targetDir) then return end

    local backupPath = nil
    local existing, existingOpenErr, existingOpenCode = io.open(target, "rb")
    if existing then
        local existingClosed, existingCloseErr = existing:close()
        if not existingClosed then
            print(string.format("[Palvolve] [ERROR] could not close the config already at %s (%s) - leaving both files alone\n",
                target, tostring(existingCloseErr)))
            return
        end
        local bakErr
        backupPath, bakErr = backupExisting(target)
        if not backupPath then
            print(string.format("[Palvolve] [ERROR] could not back up the config already at %s (%s) "
                .. "- leaving both files alone\n", target, tostring(bakErr)))
            return
        end
        print(string.format("[Palvolve] [INFO] existing config backed up to %s\n", backupPath))
    elseif existingOpenCode == 2 then
        print(string.format("[Palvolve] [INFO] no existing config at %s needed a backup\n", target))
    else
        print(string.format("[Palvolve] [ERROR] could not inspect the config target at %s (%s) - leaving the source where it is\n",
            target, tostring(existingOpenErr)))
        return
    end

    local okCopy, copyErr = copyFile(source, target)
    if not okCopy then
        print(string.format("[Palvolve] [ERROR] could not move the config out of the mod folder (%s) "
            .. "- it still loads from %s, but the next mod update deletes it\n",
            tostring(copyErr), source))
        local removedTarget, removeTargetErr, removeTargetCode = os.remove(target)
        if removedTarget then
            print(string.format("[Palvolve] [INFO] failed migration copy removed from %s\n", target))
        elseif removeTargetCode == 2 then
            print(string.format("[Palvolve] [INFO] failed migration cleanup skipped at %s: file absent\n",
                target))
        else
            print(string.format("[Palvolve] [ERROR] failed migration copy could not be removed from %s: %s\n",
                target, tostring(removeTargetErr)))
            return
        end
        if backupPath then
            local restored, restoreErr = copyFile(backupPath, target)
            if restored then
                print(string.format("[Palvolve] [WARN] previous config restored to %s after migration failed\n",
                    target))
            else
                print(string.format("[Palvolve] [ERROR] previous config could not be restored to %s (%s); its backup remains at %s\n",
                    target, tostring(restoreErr), backupPath))
            end
        end
        return
    end

    -- Only now is the original expendable: the copy is on disk and readable.
    local removed, removeErr = os.remove(source)
    -- package.loaded would otherwise hand the moved-away file back to a later
    -- require, from a path that no longer exists.
    package.loaded["config_user"] = nil

    local noticePath = source:gsub("[^/\\]+$", "") .. MOVED_NOTICE
    local notice, noticeOpenErr = io.open(noticePath, "w")
    if notice then
        local noticeWrote, noticeWriteErr = notice:write(
            "Your config_user.lua was moved.\n\n"
            .. "It is now at:\n    " .. target .. "\n\n"
            .. "Palvolve reads it from there, and that folder survives a mod update.\n"
            .. "This folder does not: updating Palvolve replaces it, and anything you\n"
            .. "leave here goes with it.\n\n"
            .. (backupPath and ("The config that was already there was kept as:\n    "
                .. backupPath .. "\n\nThe five most recent ones are kept; older ones are removed.\n\n") or "")
            .. "Edit the file at the path above, or drop a new one here and it will be\n"
            .. "moved the same way on the next start.\n\n"
            .. "You can delete this note.\n"
        )
        local noticeClosed, noticeCloseErr = notice:close()
        if not noticeWrote then
            print(string.format("[Palvolve] [WARN] config moved, but the notice at %s could not be written: %s\n",
                noticePath, tostring(noticeWriteErr)))
        elseif not noticeClosed then
            print(string.format("[Palvolve] [WARN] config moved, but the notice at %s could not be closed: %s\n",
                noticePath, tostring(noticeCloseErr)))
        else
            print(string.format("[Palvolve] [INFO] config migration notice written to %s\n", noticePath))
        end
    else
        print(string.format("[Palvolve] [WARN] config moved, but the notice at %s could not be opened: %s\n",
            noticePath, tostring(noticeOpenErr)))
    end

    if removed then
        Role.announce(string.format("config moved out of the mod folder to %s "
            .. "(that one survives a mod update)", target))
    else
        Role.announce(string.format("config copied to %s, but the one at %s could not be deleted "
            .. "(%s) - remove it by hand or it comes back on the next start",
            target, source, tostring(removeErr)), "error")
    end
end

-- Optional user overlay: the configurator at palvolve.doodesch.de generates
-- a config_user.lua. It replaces the pair map wholesale and merges a
-- whitelist of globals. Players keep it where they always have:
--   %LocalAppData%\Pal\Saved\Palvolve\config_user.lua
-- A dedicated server cannot reach that account, so it looks in its own install
-- first:
--   <install>\Pal\Saved\Palvolve\config_user.lua
-- A file dropped in the mod's own scripts folder is moved to whichever of those
-- two applies, because a mod update wipes that folder.
local function loadUserConfig()
    local checked = {}
    local localAppData = os.getenv("LOCALAPPDATA")
    local appDataDir = localAppData and (localAppData .. "\\Pal\\Saved\\Palvolve") or nil
    -- The install folder is a server-only location. A game client has no
    -- Pal\Saved there at all - it keeps everything, saves included, under
    -- %LocalAppData%, which is where players have always put this file.
    local dirs = {}
    local installDir = installSavedDir()
    if Role.isDedicated() then
        if installDir then
            table.insert(dirs, installDir)
            -- Made to exist before anything is read, not after a failed search.
            -- An admin who already had a config somewhere else never saw this
            -- folder appear, because the lookup below returns on the first hit
            -- and the creation used to sit behind it. The folder is the whole
            -- point on a server: it is the one place FTP reaches that an update
            -- does not replace.
            ensureDir(installDir)
        else
            print("[Palvolve] could not work out where this server is installed, so "
                .. "the update-proof config folder was not created\n")
        end
    end
    if appDataDir then table.insert(dirs, appDataDir) end
    -- Both places are searched whatever the role says. This runs at mod load,
    -- before any world exists, which is the one moment the role cannot be asked
    -- of the engine - so it is a guess here, and a guess must not be able to
    -- hide a config that is sitting right there. Only the ORDER is role-based:
    -- the first entry is what a dropped file migrates into, and a client has no
    -- business writing into the install folder.
    if not Role.isDedicated() and installDir then table.insert(dirs, installDir) end

    -- Before the search, not after it: the dropped file is meant to be the one
    -- that loads, and the search below returns on its first hit. Migrating
    -- afterwards would move the file and then load the older one it replaced.
    migrateScriptsConfig(dirs[1])

    for _, dir in ipairs(dirs) do
        local path = dir .. "\\config_user.lua"
        table.insert(checked, path)
        local result = readConfigAt(path)
        if result then return result, path, checked end
    end
    -- only the folder that side can actually use gets created, so a client
    -- install never grows a stray folder inside the Steam directory
    -- A server already has its folder from above; this is the player's one.
    if not Role.isDedicated() and appDataDir then ensureDir(appDataDir) end

    local fallback = scriptsConfigPath()
    table.insert(checked, fallback or "scripts\\config_user.lua")
    local okReq, result = pcall(require, "config_user")
    if okReq and type(result) == "table" then
        -- Reaching here means migrateScriptsConfig could not move this file:
        -- no target folder, or one that refused to be written to. It still
        -- loads, and the line above already said why the move failed. This one
        -- says what it costs, because that is the part that bites later.
        local preferred = dirs[1]
        if preferred then
            print(string.format("[Palvolve] this config sits in the mod folder, where the next "
                .. "mod update replaces it. Update-proof location: %s\\config_user.lua\n", preferred))
        end
        return result, fallback or "scripts", checked
    end
    return nil, nil, checked
end

-- Every setting a config_user.lua may set, and nothing else.
--
-- A whitelist, not a merge: this file is a stranger's data on a dedicated
-- server, and `for k, v in pairs(user)` would let it replace the stone item
-- ids, the schema version or the map loader itself. Naming the keys means a
-- config can only ever move a value inside a range this file chose.
--
-- The website generates exactly these paths from
-- Palvolve-Web/web/src/data/settings.vocab.json, and its
-- scripts/selfcheck-settings.ts reads THIS table to prove the two lists match.
-- A setting the site writes and this table omits would download cleanly and do
-- nothing in game, which is the hardest kind of bug to report.
--
-- kind:
--   bool  anything but true is false
--   int   clamped, then floored (a fraction would reach something that counts)
--   num   clamped, fraction kept (durations and rates: 0.5 s is a real value,
--         and costs.countScale = 1.5 is documented as one)
--   enum  one of `values`, case-insensitively, or the shipped value stands
--   materials  "ItemId:count,..." (Config.parseMaterials), stored normalized
local USER_KEYS = {
    -- gameplay
    { path = "autoEvolve", kind = "bool" },
    { path = "prestigeMinEvolutions", kind = "int", min = 0, max = 5 },
    { path = "prestigeMinLevel", kind = "int", min = 1, max = 80 },
    { path = "prestigeLevelStep", kind = "int", min = 0, max = 20 },
    { path = "prestigeEnabled", kind = "bool" },
    { path = "prestigeAutoLink", kind = "bool" },
    { path = "prestigeMarkerIntervalMs", kind = "int", min = 500, max = 10000 },
    { path = "evolutionMode", kind = "enum", values = { "selected", "conditioned" } },
    { path = "conditionDisclosure", kind = "enum", values = { "exact", "partial", "hidden" } },
    { path = "eggFilter.enabled", kind = "bool" },
    { path = "requireStone", kind = "bool" },
    -- written into the PalSchema building file, where a junk level breaks the
    -- technology entry
    { path = "techLevelCap", kind = "int", min = 1, max = 100 },
    { path = "unlockCatchTech", kind = "bool" },
    { path = "countAsCapture", kind = "bool" },
    { path = "clearIncompatibleSkins", kind = "bool" },
    { path = "evolutionBonusSlot", kind = "enum", values = { "off", "active" } },
    { path = "prestigeBonusSlot", kind = "enum", values = { "off", "active" } },
    { path = "moveInheritance", kind = "enum", values = { "off", "equipped", "known" } },
    { path = "ivBonusPerStage", kind = "int", min = 0, max = 100 },
    { path = "ivCap", kind = "int", min = 0, max = 100 },
    { path = "fusion.enabled", kind = "bool" },
    { path = "fusion.battleEnabled", kind = "bool" },
    { path = "fusion.altarEnabled", kind = "bool" },
    { path = "fusion.fallback", kind = "bool" },
    { path = "fusion.fallbackPercent", kind = "int", min = 0, max = 100 },
    { path = "fusion.durationSeconds", kind = "int", min = 10, max = 600 },
    { path = "fusion.cooldownSeconds", kind = "int", min = 0, max = 3600 },
    { path = "fusion.shardCount", kind = "int", min = 1, max = 99 },
    { path = "fusion.coreCount", kind = "int", min = 1, max = 99 },
    -- the next four land in PalSchema files; a junk value breaks the entry
    { path = "fusion.altarTechLevel", kind = "int", min = 1, max = 100 },
    { path = "fusion.shardRecipe", kind = "materials" },
    { path = "fusion.coreRecipe", kind = "materials" },
    { path = "fusion.altarMaterials", kind = "materials" },
    -- crafting: PalSchema files as well
    { path = "recipes.evolutionStone", kind = "materials" },
    { path = "recipes.prestigeStone", kind = "materials" },
    { path = "recipes.adaptationStone", kind = "materials", maxEntries = 3 },
    { path = "recipes.benchMaterials", kind = "materials" },

    -- costs
    { path = "stoneCount", kind = "int", min = 1, max = 99 },
    { path = "prestigeStoneCount", kind = "int", min = 1, max = 99 },
    { path = "costs.enabled", kind = "bool" },
    { path = "costs.slots", kind = "int", min = 0, max = 10000 },
    { path = "costs.minRate", kind = "num", min = 0, max = 10000 },
    { path = "costs.countScale", kind = "num", min = 0, max = 10000 },
    { path = "costs.maxCount", kind = "int", min = 0, max = 10000 },

    -- multiplayer
    { path = "chatMessages", kind = "enum", values = { "all", "replies", "off" } },
    { path = "net.rateLimitSeconds", kind = "num", min = 0, max = 60 },
    { path = "serverCheck.enabled", kind = "bool" },
    { path = "serverCheck.timeoutSeconds", kind = "num", min = 5, max = 300 },

    -- evolution sequence
    { path = "finale.style", kind = "enum", values = { "layered", "legacy" } },
    { path = "finale.maxLiveSystems", kind = "int", min = 1, max = 64 },
    { path = "digimon.elementColors", kind = "bool" },
    { path = "digimon.spinUpMs", kind = "int", min = 0, max = 20000 },
    { path = "digimon.shrinkMs", kind = "int", min = 0, max = 20000 },
    { path = "digimon.growMs", kind = "int", min = 0, max = 20000 },
    { path = "digimon.finaleHoldMs", kind = "int", min = 0, max = 20000 },
    { path = "digimon.peakDegPerSec", kind = "num", min = 0, max = 10000 },

    -- interface and keys
    { path = "treeCloseButton", kind = "bool" },
    { path = "confirmKeyEnabled", kind = "bool" },
    -- An unknown name would reach RegisterKeyBind(Key[name]) as nil and take
    -- the binding down with it, so the list is the one the website offers.
    -- F11 belongs to the game's fullscreen toggle and F12 to Steam.
    { path = "confirmKey", kind = "enum", upper = true, values = {
        "F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10",
        "INS", "DEL", "HOME", "END", "PAGE_UP", "PAGE_DOWN",
    } },
    { path = "confirmWindowSeconds", kind = "num", min = 1, max = 120 },
    { path = "debounceSeconds", kind = "num", min = 0, max = 5 },

    -- diagnostics: the traces that name a CharacterID sit behind devMode, and
    -- the copy of this file next to the mod belongs to Steam on a Workshop
    -- install, where the next update reverts an edit to it
    { path = "devMode", kind = "bool" },
    { path = "diagReveal", kind = "bool" },
    { path = "finale.debugLog", kind = "bool" },
}

local MATERIALS_MAX = 4
local MATERIAL_COUNT_MAX = 9999

--- Parses "ItemId:count,ItemId:count" into { { id = ..., count = n }, ... }.
---
--- The ids end up inside a JSON file PalSchema reads, so only letters, digits
--- and underscores pass: a quote or a brace in an id would break the file for
--- every recipe in it. Returns nil and the reason for anything else.
--- maxEntries lowers the limit of four for a recipe that adds one of its own.
function Config.parseMaterials(raw, maxEntries)
    local max = tonumber(maxEntries) or MATERIALS_MAX
    if type(raw) ~= "string" then return nil, "expected a string like \"PalFluid:5,Wood:10\"" end
    local list, seen = {}, {}
    for entry in raw:gmatch("[^,]+") do
        local id, count = entry:match("^%s*([%w_]+)%s*:%s*(%d+)%s*$")
        if not id then
            return nil, string.format("'%s' is not ItemId:count", entry)
        end
        if seen[id] then return nil, string.format("%s is listed twice", id) end
        seen[id] = true
        count = tonumber(count)
        if count < 1 or count > MATERIAL_COUNT_MAX then
            return nil, string.format("%s: count %d is outside 1..%d", id, count, MATERIAL_COUNT_MAX)
        end
        list[#list + 1] = { id = id, count = count }
    end
    if #list == 0 then return nil, "no material listed" end
    if #list > max then
        return nil, string.format("%d materials, at most %d fit", #list, max)
    end
    return list
end

local function readPath(root, path)
    local cur = root
    for part in path:gmatch("[^.]+") do
        if type(cur) ~= "table" then return nil end
        cur = cur[part]
    end
    return cur
end

local function writePath(root, path, value)
    local parts = {}
    for part in path:gmatch("[^.]+") do parts[#parts + 1] = part end
    local cur = root
    for i = 1, #parts - 1 do
        if type(cur[parts[i]]) ~= "table" then cur[parts[i]] = {} end
        cur = cur[parts[i]]
    end
    cur[parts[#parts]] = value
end

--- Copies the whitelisted settings out of a user config into Config.
---
--- A value that cannot be used is REPORTED, never silently swallowed: the whole
--- point of a config file is that the author believes it took effect, and a typo
--- that produces no line in the log is a support thread that starts from
--- nothing.
--- Settings that were renamed, and how to read the old one.
---
--- A key that is no longer in USER_KEYS is simply not read, which is fine for a
--- typo and wrong for a rename: the author made a choice, the choice still
--- exists under another name, and nothing tells them it stopped applying.
--- `inheritNonUniqueMoves = false` meant "do not carry moves over"; dropping it
--- silently turns that into the new default, which carries them.
local RENAMED_KEYS = {
    {
        old = "inheritNonUniqueMoves",
        new = "moveInheritance",
        -- true was "carry the equipped ones", which `known` supersedes and
        -- `equipped` reproduces exactly. The narrower reading is the honest one:
        -- it is what the file actually asked for.
        translate = function(raw)
            if type(raw) ~= "boolean" then return nil end
            return raw and "equipped" or "off"
        end,
    },
}

--- Carries renamed settings over and says so. Returns how many were found.
local function applyRenamedKeys(user)
    local carried = 0
    for _, entry in ipairs(RENAMED_KEYS) do
        local raw = readPath(user, entry.old)
        if raw ~= nil then
            carried = carried + 1
            local value = entry.translate(raw)
            if value == nil then
                print(string.format(
                    "[Palvolve] %s was renamed to %s, and '%s' does not map to any of its values - set %s yourself\n",
                    entry.old, entry.new, tostring(raw), entry.new))
            elseif readPath(user, entry.new) ~= nil then
                -- Both in one file: the new one wins, because it is the one the
                -- author can see documented. Saying so beats picking silently.
                print(string.format(
                    "[Palvolve] %s and %s are both set; %s was renamed to %s, so the old one is ignored\n",
                    entry.old, entry.new, entry.old, entry.new))
            else
                writePath(Config, entry.new, value)
                print(string.format(
                    "[Palvolve] %s was renamed to %s; reading your %s as %s = \"%s\"\n",
                    entry.old, entry.new, tostring(raw), entry.new, value))
            end
        end
    end
    return carried
end

local function applyUserKeys(user)
    for _, entry in ipairs(USER_KEYS) do
        local raw = readPath(user, entry.path)
        if raw ~= nil then
            local value, why = nil, nil
            if entry.kind == "bool" then
                value = raw == true
                -- Anything that is not a boolean counts as false, so a quoted
                -- `requireStone = "true"` switches the setting OFF - the one
                -- outcome nobody would look for in their own file.
                if type(raw) ~= "boolean" then
                    why = string.format("expected true or false, read a %s", type(raw))
                end
            elseif entry.kind == "enum" then
                if type(raw) == "string" then
                    local want = entry.upper and raw:upper() or raw:lower()
                    for _, allowed in ipairs(entry.values) do
                        if allowed == want then value = allowed break end
                    end
                    if value == nil then
                        why = string.format("'%s' is not one of %s",
                            raw, table.concat(entry.values, ", "))
                    end
                else
                    why = "expected a string"
                end
            elseif entry.kind == "materials" then
                local list, err = Config.parseMaterials(raw, entry.maxEntries)
                if list then
                    local parts = {}
                    for i, m in ipairs(list) do parts[i] = m.id .. ":" .. m.count end
                    value = table.concat(parts, ",")
                else
                    why = err
                end
            else
                local n = tonumber(raw)
                if n == nil or n ~= n then
                    why = "expected a number"
                else
                    -- A clamp is a value the author did not ask for, so it is
                    -- reported for the same reason a rejected enum is: silence
                    -- here means someone sets a number, sees the old behaviour
                    -- and has nothing to go on. Only a clamp that actually
                    -- moved the value says anything.
                    local wanted = n
                    if entry.min and n < entry.min then n = entry.min end
                    if entry.max and n > entry.max then n = entry.max end
                    if n ~= wanted then
                        why = string.format("%s is outside %s..%s",
                            tostring(wanted), tostring(entry.min), tostring(entry.max))
                    end
                    value = (entry.kind == "int") and math.floor(n) or n
                end
            end

            if value ~= nil then
                writePath(Config, entry.path, value)
                if why then
                    print(string.format("[Palvolve] %s: %s - reading it as %s\n",
                        entry.path, why, tostring(value)))
                end
            else
                print(string.format("[Palvolve] %s: %s - keeping %s\n",
                    entry.path, why or "unusable value", tostring(readPath(Config, entry.path))))
            end
        end
    end
end

local user, userSource, userChecked = loadUserConfig()
if user then
    if type(user.map) == "table" then
        local cleaned = {}
        local unknownPairCount = 0
        for _, p in ipairs(user.map) do
            if type(p) == "table" and type(p.from) == "string" and type(p.to) == "string" then
                p.category = p.category or "evolution"
                p.minLevel = tonumber(p.minLevel) or 1
                p.stone = p.stone or (p.category == "adaptation" and "adaptation" or "evolution")
                if p.enabled == nil then p.enabled = true end
                if p.conditions ~= nil then
                    -- Keep the clean subset for ordinary evaluation, but retain
                    -- the sanitizer metadata on this runtime-only table. Unknown
                    -- ids block the whole pair, including negated ids, so an old
                    -- binary cannot silently weaken a newer author's rule.
                    local clean, dropped, metadata = Conditions.sanitize(p.conditions)
                    p.conditions = (#clean > 0) and clean or nil
                    p.conditionMetadata = metadata
                    if #dropped > 0 then
                        unknownPairCount = unknownPairCount + 1
                        print(string.format("[Palvolve] %s -> %s: dropped unknown conditions: %s\n",
                            p.from, p.to, table.concat(dropped, ", ")))
                    end
                end
                table.insert(cleaned, p)
            end
        end
        if #cleaned > 0 then
            -- Keep the shipped tree reachable. Two processes running the same
            -- mod version ship the same built-in map, so a client that knows
            -- the host runs the built-in tree already holds it byte for byte
            -- and needs nothing transferred. Dropping the reference here would
            -- make that impossible for anyone who loaded their own config.
            Config.builtinMap = Config.builtinMap or Config.map
            Config.map = cleaned
            evoParentsCache = nil
            -- a user map may name species the shipped list does not
            Config.resetCanonical()
        end
        if unknownPairCount > 0 then
            Role.announce(I18n.msg("unknownConditionsLoad", unknownPairCount), "warning")
        end
    end
    if type(user.fusions) == "table" then
        Config.fusions = Config.cleanFusions(user.fusions)
    end
    -- Renames first, so a file that sets both is decided by applyUserKeys and
    -- not by whichever ran last.
    applyRenamedKeys(user)
    applyUserKeys(user)
    Config.loadArrangement(user)
    -- Separators normalised for the line an admin reads: the install root comes
    -- back from the game with forward slashes and everything appended to it uses
    -- backslashes, so an untouched path reads as a mix of both.
    Role.announce(string.format("config loaded: %d pairs from %s",
        #Config.map, (tostring(userSource):gsub("/", "\\"))))
    -- Pushed rather than pulled: role.lua is what this file requires, so it
    -- cannot ask back without closing the circle.
    Role.chatMode = Config.chatMessages
    local shadowed = scriptsConfigPath()
    if shadowed and shadowed ~= userSource then
        Role.announce(string.format("a second config_user.lua sits at %s and is IGNORED "
            .. "while the one above loads", shadowed), "warning")
    end
else
    -- Without this line a config that never arrived is indistinguishable from one
    -- that loaded: the mod just runs its built-in tree, and the only symptom is a
    -- species the player configured showing no evolution at all.
    print(string.format("[Palvolve] no user config found, running the built-in tree (%d pairs). Checked: %s\n",
        #Config.map, table.concat(userChecked or {}, ", ")))
end

return Config
