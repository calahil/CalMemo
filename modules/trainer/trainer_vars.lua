local CC, L, V, P, G = unpack(select(2, ...))

function CC:LoadTrainerVars()
    local GetProfessions = GetProfessions
    local GetProfessionInfo = GetProfessionInfo
    local prof1, prof2 = GetProfessions()

    local profession1 = prof1 and GetProfessionInfo(prof1)
    local profession2 = prof2 and GetProfessionInfo(prof2)
    local profName1 = profession1 and string.upper(profession1) or "DEFAULT"
    local profName2 = profession2 and string.upper(profession2) or "DEFAULT"

    CC.trainerButtons = {}

    CC.strings = {
        ["Spellbook"] = "Go to the " .. CC.playerClass .. " trainer",
        ["Profession1"] = profession1 and
            ("Go to your " .. profession1 .. " trainer") or
                "Choose a primary profession first",
        ["Profession2"] = profession2 and
            ("Go to your " .. profession2 .. " trainer") or
                "Choose a secondary profession first",
        ["Profession3"] = "Go to your Cooking trainer",
        ["Profession4"] = "Go to your Fishing trainer",
        ["Profession5"] = "Go to your First Aid trainer"

    }

    local professionButtons = {}
    if profession1 then
        professionButtons[#professionButtons + 1] = {
            addon = "Blizzard_Professions",
            frame = "ProfessionsFrame.BookPage.ProfessionsContentFrame.PrimaryProfession1",
            memo = CC.strings["Profession1"],
            category = profName1,
            offset = {-7, -6}
        }
    end
    if profession2 then
        professionButtons[#professionButtons + 1] = {
            addon = "Blizzard_Professions",
            frame = "ProfessionsFrame.BookPage.ProfessionsContentFrame.PrimaryProfession2",
            memo = CC.strings["Profession2"],
            category = profName2,
            offset = {-7, -6}
        }
    end
    professionButtons[#professionButtons + 1] = {
        addon = "Blizzard_Professions",
        frame = "ProfessionsFrame.BookPage.ProfessionsContentFrame.SecondaryProfession1",
        memo = CC.strings["Profession3"],
        category = "COOKING",
        offset = {-7, -6}
    }
    professionButtons[#professionButtons + 1] = {
        addon = "Blizzard_Professions",
        frame = "ProfessionsFrame.BookPage.ProfessionsContentFrame.SecondaryProfession2",
        memo = CC.strings["Profession4"],
        category = "FISHING",
        offset = {-7, -6}
    }
    professionButtons[#professionButtons + 1] = {
        addon = "Blizzard_Professions",
        frame = "ProfessionsFrame.BookPage.ProfessionsContentFrame.SecondaryProfession3",
        memo = CC.strings["Profession5"],
        category = "FIRSTAID",
        offset = {-7, -6}
    }

    CC.blizzUI = {
        spells = {
            {
                addon = "Blizzard_PlayerSpells",
                frame = "PlayerSpellsFrame.SpellBookFrame",
                memo = CC.strings["Spellbook"],
                category = CC.playerClass,
                offset = {-18, -64}
            }
        },
        professions = professionButtons
    }

    CC:LoadClassTrainers()
    CC:LoadProfTrainers()
    
    --[[ CC.classTrainers = {
        [1457] = { -- Darnassus
            [58713490] = {
                npc = 4087,
                class = "WARRIOR",
                side = "A",
                name = "Arias'ta Bladesinger"
            },
            [58943535] = {
                npc = 7315,
                class = "WARRIOR",
                side = "A",
                name = "Darnath Bladesinger"
            },
            [61784222] = {
                npc = 4089,
                class = "WARRIOR",
                side = "A",
                name = "Sildanair"
            },
            [42210727] = {
                npc = 4205,
                class = "HUNTER",
                side = "A",
                name = "Dorion"
            },
            [39720539] = {
                npc = 4138,
                class = "HUNTER",
                side = "A",
                name = "Jeen'ra Nightrunner"
            },
            [40380855] = {
                npc = 4146,
                class = "HUNTER",
                side = "A",
                name = "Jocaste"
            },
            [42470917] = {
                npc = 10089,
                class = "HUNTER",
                side = "A",
                name = "Silvaria",
                kind = "pet"
            },
            [37922092] = {
                npc = 4215,
                class = "ROGUE",
                side = "A",
                name = "Anishar"
            },
            [34522593] = {
                npc = 4214,
                class = "ROGUE",
                side = "A",
                name = "Erion Shadewhisper"
            },
            [36992191] = {
                npc = 4163,
                class = "ROGUE",
                side = "A",
                name = "Syurna"
            },
            [38338095] = {
                npc = 4090,
                class = "PRIEST",
                side = "A",
                name = "Astarii Starseeker"
            },
            [37898274] = {
                npc = 4091,
                class = "PRIEST",
                side = "A",
                name = "Jandria"
            },
            [40358868] = {
                npc = 4092,
                class = "PRIEST",
                side = "A",
                name = "Lariia"
            },
            [39528120] = {
                npc = 11401,
                class = "PRIEST",
                side = "A",
                name = "Priestess Alathea"
            },
            [40608213] = {
                npc = 4165,
                class = "MAGE",
                side = "A",
                name = "Elissa Dumas",
                kind = "portal"
            },
            [34770737] = {
                npc = 4218,
                class = "DRUID",
                side = "A",
                name = "Denatharion"
            },
            [33510835] = {
                npc = 4219,
                class = "DRUID",
                side = "A",
                name = "Fylerian Nightwing"
            },
            [35370840] = {
                npc = 4217,
                class = "DRUID",
                side = "A",
                name = "Mathrengyl Bearwalker"
            }
        },
        [1455] = { -- Ironforge
            [65908841] = {
                npc = 5114,
                class = "WARRIOR",
                side = "A",
                name = "Bilban Tosslespanner"
            },
            [66979015] = {
                npc = 1901,
                class = "WARRIOR",
                side = "A",
                name = "Kelstrum Stonebreaker"
            },
            [70349065] = {
                npc = 5113,
                class = "WARRIOR",
                side = "A",
                name = "Kelv Sternhammer"
            },
            [24550447] = {
                npc = 5148,
                class = "PALADIN",
                side = "A",
                name = "Beldruk Doombrow"
            },
            [23130614] = {
                npc = 5149,
                class = "PALADIN",
                side = "A",
                name = "Brandur Ironhammer"
            },
            [23700510] = {
                npc = 5147,
                class = "PALADIN",
                side = "A",
                name = "Valgar Highforge"
            },
            [70978980] = {
                npc = 5115,
                class = "HUNTER",
                side = "A",
                name = "Daera Brightspear"
            },
            [70898361] = {
                npc = 5116,
                class = "HUNTER",
                side = "A",
                name = "Olmin Burningbeard"
            },
            [69878290] = {
                npc = 5117,
                class = "HUNTER",
                side = "A",
                name = "Regnus Thundergranite"
            },
            [70868583] = {
                npc = 10090,
                class = "HUNTER",
                side = "A",
                name = "Belia Thundergranite",
                kind = "pet"
            },
            [51501533] = {
                npc = 5167,
                class = "ROGUE",
                side = "A",
                name = "Fenthwick"
            },
            [51961484] = {
                npc = 5165,
                class = "ROGUE",
                side = "A",
                name = "Hulfdan Blackbeard"
            },
            [52891501] = {
                npc = 5166,
                class = "ROGUE",
                side = "A",
                name = "Ormyr Flinteye"
            },
            [24420917] = {
                npc = 5142,
                class = "PRIEST",
                side = "A",
                name = "Braenna Flintcrag"
            },
            [24730816] = {
                npc = 11406,
                class = "PRIEST",
                side = "A",
                name = "High Priest Rohan"
            },
            [24800970] = {
                npc = 258785,
                class = "PRIEST",
                side = "A",
                name = "High Priestess Mims"
            },
            [24080841] = {
                npc = 5141,
                class = "PRIEST",
                side = "A",
                name = "Theodrus Frostbeard"
            },
            [25211076] = {
                npc = 5143,
                class = "PRIEST",
                side = "A",
                name = "Toldren Deepiron"
            },
            [47401340] = {
                npc = 258098,
                class = "SHAMAN",
                side = "A",
                name = "Eldrun Stormbreaker"
            },
            [27280820] = {npc = 5144, class = "MAGE", side = "A", name = "Bink"},
            [27130867] = {npc = 7312, class = "MAGE", side = "A", name = "Dink"},
            [26300677] = {
                npc = 5145,
                class = "MAGE",
                side = "A",
                name = "Juli Stormkettle"
            },
            [25930617] = {
                npc = 5146,
                class = "MAGE",
                side = "A",
                name = "Nittlebur Sparkfizzle"
            },
            [25500707] = {
                npc = 2489,
                class = "MAGE",
                side = "A",
                name = "Milstaff Stormeye",
                kind = "portal"
            },
            [50080745] = {
                npc = 5173,
                class = "WARLOCK",
                side = "A",
                name = "Alexander Calder"
            },
            [50350566] = {
                npc = 5172,
                class = "WARLOCK",
                side = "A",
                name = "Briarthorn"
            },
            [51090661] = {
                npc = 5171,
                class = "WARLOCK",
                side = "A",
                name = "Thistleheart"
            },
            [52700608] = {
                npc = 6382,
                class = "WARLOCK",
                side = "A",
                name = "Jubahl Corpseseeker",
                kind = "demon"
            }
        },
        [1454] = { -- Orgrimmar
            [79793142] = {
                npc = 3353,
                class = "WARRIOR",
                side = "H",
                name = "Grezz Ragefist"
            },
            [80393238] = {
                npc = 3354,
                class = "WARRIOR",
                side = "H",
                name = "Sorek"
            },
            [80382950] = {
                npc = 3408,
                class = "WARRIOR",
                side = "H",
                name = "Zel'mak"
            },
            [66051853] = {
                npc = 3352,
                class = "HUNTER",
                side = "H",
                name = "Ormak Grimshot"
            },
            [67961780] = {
                npc = 3407,
                class = "HUNTER",
                side = "H",
                name = "Sian'dur"
            },
            [67242020] = {
                npc = 3406,
                class = "HUNTER",
                side = "H",
                name = "Xor'juul"
            },
            [66321481] = {
                npc = 10088,
                class = "HUNTER",
                side = "H",
                name = "Xao'tsu",
                kind = "pet"
            },
            [42695148] = {
                npc = 3327,
                class = "ROGUE",
                side = "H",
                name = "Gest"
            },
            [43905463] = {
                npc = 3328,
                class = "ROGUE",
                side = "H",
                name = "Ormok"
            },
            [43055374] = {
                npc = 3401,
                class = "ROGUE",
                side = "H",
                name = "Shenthul"
            },
            [35568783] = {
                npc = 6018,
                class = "PRIEST",
                side = "H",
                name = "Ur'kyo"
            },
            [36048772] = {
                npc = 6014,
                class = "PRIEST",
                side = "H",
                name = "X'yera"
            },
            [35728690] = {
                npc = 5994,
                class = "PRIEST",
                side = "H",
                name = "Zayus",
                title = "High Priest"
            },
            [38803638] = {
                npc = 3344,
                class = "SHAMAN",
                side = "H",
                name = "Kardris Dreamseeker"
            },
            [38663591] = {
                npc = 13417,
                class = "SHAMAN",
                side = "H",
                name = "Sagorne Creststrider"
            },
            [37843645] = {
                npc = 3403,
                class = "SHAMAN",
                side = "H",
                name = "Sian'tsu"
            },
            [38458613] = {
                npc = 5885,
                class = "MAGE",
                side = "H",
                name = "Deino"
            },
            [38858577] = {npc = 5883, class = "MAGE", side = "H", name = "Enyo"},
            [38288559] = {
                npc = 5882,
                class = "MAGE",
                side = "H",
                name = "Pephredo"
            },
            [39168627] = {
                npc = 7311,
                class = "MAGE",
                side = "H",
                name = "Uthel'nay"
            },
            [38688529] = {
                npc = 5958,
                class = "MAGE",
                side = "H",
                name = "Thuul",
                kind = "portal"
            },
            [47984593] = {
                npc = 3324,
                class = "WARLOCK",
                side = "H",
                name = "Grol'dar"
            },
            [48624695] = {
                npc = 3325,
                class = "WARLOCK",
                side = "H",
                name = "Mirket"
            },
            [48474543] = {
                npc = 3326,
                class = "WARLOCK",
                side = "H",
                name = "Zevrost"
            },
            [47524672] = {
                npc = 5815,
                class = "WARLOCK",
                side = "H",
                name = "Kurgul",
                kind = "demon"
            }
        },
        [1453] = { -- Stormwind City
            [80196126] = {
                npc = 914,
                class = "WARRIOR",
                side = "A",
                name = "Ander Germaine"
            },
            [80265972] = {
                npc = 5480,
                class = "WARRIOR",
                side = "A",
                name = "Ilsa Corbin"
            },
            [80705995] = {
                npc = 5479,
                class = "WARRIOR",
                side = "A",
                name = "Wu Shen"
            },
            [49614984] = {
                npc = 5491,
                class = "PALADIN",
                side = "A",
                name = "Arthur the Faithful"
            },
            [48435022] = {
                npc = 928,
                class = "PALADIN",
                side = "A",
                name = "Lord Grayson Shadowbreaker"
            },
            [67353625] = {
                npc = 5515,
                class = "HUNTER",
                side = "A",
                name = "Einris Brightspear"
            },
            [68023600] = {
                npc = 5517,
                class = "HUNTER",
                side = "A",
                name = "Thorfin Stoneshield"
            },
            [67573577] = {
                npc = 5516,
                class = "HUNTER",
                side = "A",
                name = "Ulfir Ironbeard"
            },
            [67323681] = {
                npc = 2879,
                class = "HUNTER",
                side = "A",
                name = "Karrina Mekenda",
                kind = "pet"
            },
            [80286858] = {
                npc = 13283,
                class = "ROGUE",
                side = "A",
                name = "Lord Tony Romano"
            },
            [77436531] = {
                npc = 918,
                class = "ROGUE",
                side = "A",
                name = "Osborne the Night Man"
            },
            [52284765] = {
                npc = 5484,
                class = "PRIEST",
                side = "A",
                name = "Brother Benjamin"
            },
            [49504521] = {
                npc = 5489,
                class = "PRIEST",
                side = "A",
                name = "Brother Joshua"
            },
            [49534460] = {
                npc = 376,
                class = "PRIEST",
                side = "A",
                name = "High Priestess Laurena"
            },
            [35686318] = {
                npc = 11397,
                class = "PRIEST",
                side = "A",
                name = "Nara Meideros"
            },
            [48218722] = {
                npc = 5498,
                class = "MAGE",
                side = "A",
                name = "Elsharin"
            },
            [49568580] = {
                npc = 5497,
                class = "MAGE",
                side = "A",
                name = "Jennea Cannon"
            },
            [49258777] = {
                npc = 331,
                class = "MAGE",
                side = "A",
                name = "Maginor Dumas",
                title = "Master Mage"
            },
            [50398599] = {
                npc = 2485,
                class = "MAGE",
                side = "A",
                name = "Larimaine Purdue",
                kind = "portal"
            },
            [39248496] = {
                npc = 461,
                class = "WARLOCK",
                side = "A",
                name = "Demisette Cloyce"
            },
            [39668574] = {
                npc = 5496,
                class = "WARLOCK",
                side = "A",
                name = "Sandahl"
            },
            [39898419] = {
                npc = 5495,
                class = "WARLOCK",
                side = "A",
                name = "Ursula Deline"
            },
            [39538453] = {
                npc = 5520,
                class = "WARLOCK",
                side = "A",
                name = "Spackle Thornberry",
                kind = "demon"
            },
            [34446518] = {
                npc = 5506,
                class = "DRUID",
                side = "A",
                name = "Maldryn"
            },
            [35846738] = {
                npc = 5504,
                class = "DRUID",
                side = "A",
                name = "Sheldras Moontree"
            },
            [36116439] = {
                npc = 5505,
                class = "DRUID",
                side = "A",
                name = "Theridran"
            }
        },
        [1456] = { -- Thunder Bluff
            [57588550] = {
                npc = 3043,
                class = "WARRIOR",
                side = "H",
                name = "Ker Ragetotem"
            },
            [56968948] = {
                npc = 3042,
                class = "WARRIOR",
                side = "H",
                name = "Sark Ragetotem"
            },
            [57248737] = {
                npc = 3041,
                class = "WARRIOR",
                side = "H",
                name = "Torm Ragetotem"
            },
            [25401460] = {
                npc = 246344,
                class = "PALADIN",
                side = "H",
                name = "Alodan the Hopeful"
            },
            [57338982] = {
                npc = 3039,
                class = "HUNTER",
                side = "H",
                name = "Holt Thunderhorn"
            },
            [58498833] = {
                npc = 3038,
                class = "HUNTER",
                side = "H",
                name = "Kary Thunderhorn"
            },
            [59138687] = {
                npc = 3040,
                class = "HUNTER",
                side = "H",
                name = "Urek Thunderhorn"
            },
            [54098399] = {
                npc = 10086,
                class = "HUNTER",
                side = "H",
                name = "Hesuwa Thunderhorn",
                kind = "pet"
            },
            [25642070] = {
                npc = 3046,
                class = "PRIEST",
                side = "H",
                name = "Father Cobb"
            },
            [24562257] = {
                npc = 3045,
                class = "PRIEST",
                side = "H",
                name = "Malakai Cross"
            },
            [25321527] = {
                npc = 3044,
                class = "PRIEST",
                side = "H",
                name = "Miles Welsh"
            },
            [21991880] = {
                npc = 3032,
                class = "SHAMAN",
                side = "H",
                name = "Beram Skychaser"
            },
            [22822111] = {
                npc = 3030,
                class = "SHAMAN",
                side = "H",
                name = "Siln Skychaser"
            },
            [23641879] = {
                npc = 3031,
                class = "SHAMAN",
                side = "H",
                name = "Tigor Skychaser"
            },
            [22761453] = {
                npc = 3047,
                class = "MAGE",
                side = "H",
                name = "Archmage Shymm"
            },
            [25182096] = {
                npc = 3049,
                class = "MAGE",
                side = "H",
                name = "Thurston Xane"
            },
            [25701419] = {
                npc = 3048,
                class = "MAGE",
                side = "H",
                name = "Ursyn Ghull"
            },
            [22501691] = {
                npc = 5957,
                class = "MAGE",
                side = "H",
                name = "Birgitte Cranston",
                kind = "portal"
            },
            [77152982] = {
                npc = 3036,
                class = "DRUID",
                side = "H",
                name = "Kym Wildmane"
            },
            [77142702] = {
                npc = 3034,
                class = "DRUID",
                side = "H",
                name = "Sheal Runetotem"
            },
            [76482722] = {
                npc = 3033,
                class = "DRUID",
                side = "H",
                name = "Turak Runetotem"
            }
        },
        [1458] = { -- Undercity
            [48321596] = {
                npc = 4594,
                class = "WARRIOR",
                side = "H",
                name = "Angela Curthas"
            },
            [47401729] = {
                npc = 4595,
                class = "WARRIOR",
                side = "H",
                name = "Baltus Fowler"
            },
            [46931523] = {
                npc = 4593,
                class = "WARRIOR",
                side = "H",
                name = "Christoph Walker"
            },
            [47501490] = {
                npc = 260093,
                class = "PALADIN",
                side = "H",
                name = "Garen Largo"
            },
            [83867207] = {
                npc = 4582,
                class = "ROGUE",
                side = "H",
                name = "Carolyn Ward"
            },
            [84887353] = {
                npc = 4584,
                class = "ROGUE",
                side = "H",
                name = "Gregory Charles"
            },
            [85217157] = {
                npc = 4583,
                class = "ROGUE",
                side = "H",
                name = "Miles Dexter"
            },
            [49261712] = {
                npc = 4606,
                class = "PRIEST",
                side = "H",
                name = "Aelthalyste"
            },
            [49141461] = {
                npc = 4607,
                class = "PRIEST",
                side = "H",
                name = "Father Lankester"
            },
            [47571890] = {
                npc = 4608,
                class = "PRIEST",
                side = "H",
                name = "Father Lazarus"
            },
            [85141003] = {
                npc = 4568,
                class = "MAGE",
                side = "H",
                name = "Anastasia Hartwell"
            },
            [85021402] = {
                npc = 4566,
                class = "MAGE",
                side = "H",
                name = "Kaelystia Hatebringer"
            },
            [85451351] = {
                npc = 4567,
                class = "MAGE",
                side = "H",
                name = "Pierce Shackleton"
            },
            [84191558] = {
                npc = 2492,
                class = "MAGE",
                side = "H",
                name = "Lexington Mortaim",
                kind = "portal"
            },
            [86211593] = {
                npc = 4563,
                class = "WARLOCK",
                side = "H",
                name = "Kaal Soulreaper"
            },
            [86431525] = {
                npc = 4564,
                class = "WARLOCK",
                side = "H",
                name = "Luther Pickman"
            },
            [88911586] = {
                npc = 4565,
                class = "WARLOCK",
                side = "H",
                name = "Richard Kerwin"
            },
            [85701608] = {
                npc = 5753,
                class = "WARLOCK",
                side = "H",
                name = "Martha Strain",
                kind = "demon"
            }
        },
        [2521] = { -- Zephras Isle
            [43302420] = {
                npc = 251964,
                class = "WARRIOR",
                side = "N",
                name = "Blademaster Ren"
            },
            [44804520] = {
                npc = 254088,
                class = "WARRIOR",
                side = "N",
                name = "Corsan Earthrazer"
            },
            [59917308] = {
                npc = 252377,
                class = "WARRIOR",
                side = "N",
                name = "Seena Skybreaker"
            },
            [45454419] = {
                npc = 254084,
                class = "HUNTER",
                side = "N",
                name = "Elayaa Easewind"
            },
            [59337263] = {
                npc = 252389,
                class = "HUNTER",
                side = "N",
                name = "Quel'ana Quickgale"
            },
            [42362361] = {
                npc = 251376,
                class = "HUNTER",
                side = "N",
                name = "Tai'ree Farsight"
            },
            [59697211] = {
                npc = 254411,
                class = "HUNTER",
                side = "N",
                name = "Quel'dora Quickgale",
                kind = "pet"
            },
            [43802420] = {
                npc = 251389,
                class = "ROGUE",
                side = "N",
                name = "Akeri Duskblade"
            },
            [59877258] = {
                npc = 252379,
                class = "ROGUE",
                side = "N",
                name = "Eltheen Nightbreeze"
            },
            [43204320] = {
                npc = 254087,
                class = "ROGUE",
                side = "N",
                name = "Miriaan Mistblade"
            },
            [43504480] = {
                npc = 254082,
                class = "SHAMAN",
                side = "H",
                name = "Aarnor Galestrike"
            },
            [58207850] = {
                npc = 252382,
                class = "SHAMAN",
                side = "H",
                name = "Sessaria Skystride"
            },
            [42842349] = {
                npc = 251374,
                class = "SHAMAN",
                side = "H",
                name = "Windshaper Boro"
            },
            [65808050] = {
                npc = 252373,
                class = "MAGE",
                side = "N",
                name = "Anathamaas Aetherwind"
            },
            [41372363] = {
                npc = 251379,
                class = "MAGE",
                side = "A",
                name = "Dorii Brightwhisper"
            },
            [45004580] = {
                npc = 254086,
                class = "MAGE",
                side = "N",
                name = "Shenaan Spellwind"
            },
            [64007500] = {
                npc = 252359,
                class = "DRUID",
                side = "N",
                name = "Lotheluum Starbreeze"
            },
            [44954421] = {
                npc = 254081,
                class = "DRUID",
                side = "N",
                name = "Naeluna Swiftmend"
            },
            [41732327] = {
                npc = 251373,
                class = "DRUID",
                side = "N",
                name = "Xyton Silverwind"
            }
        }
    }

    CC.profTrainers = {
        [1457] = { -- Darnassus
            [54882402] = {
                npc = 4160,
                name = "Ainethil",
                side = "A",
                title = "Artisan Alchemist",
                prof = "ALCHEMY",
                tier = 3
            },
            [49032124] = {
                npc = 4210,
                name = "Alegorn",
                side = "A",
                title = "Cooking Trainer",
                prof = "COOKING",
                tier = 2
            },
            [47895665] = {
                npc = 4156,
                name = "Astaia",
                side = "A",
                title = "Fishing Trainer",
                prof = "FISHING",
                tier = 2
            },
            [51711222] = {
                npc = 4211,
                name = "Dannelor",
                side = "A",
                title = "First Aid Trainer",
                prof = "FIRSTAID",
                tier = 2
            },
            [64442087] = {
                npc = 11083,
                name = "Darianna",
                side = "A",
                title = "Journeyman Leatherworker",
                prof = "LEATHERWORKING",
                tier = 1
            },
            [64142226] = {
                npc = 6292,
                name = "Eladriel",
                side = "A",
                title = "Skinning Trainer",
                prof = "SKINNING",
                tier = 4
            },
            [64772182] = {
                npc = 11081,
                name = "Faldron",
                side = "A",
                title = "Expert Leatherworker",
                prof = "LEATHERWORKING",
                tier = 2
            },
            [47956803] = {
                npc = 4204,
                name = "Firodren Mooncaller",
                side = "A",
                title = "Herbalism Trainer",
                prof = "HERBALISM",
                tier = 4
            },
            [58791274] = {
                npc = 11070,
                name = "Lalina Summermoon",
                side = "A",
                title = "Journeyman Enchanter",
                prof = "ENCHANTING",
                tier = 1
            },
            [63412238] = {
                npc = 4159,
                name = "Me'lynn",
                side = "A",
                title = "Expert Tailor",
                prof = "TAILORING",
                tier = 2
            },
            [55392272] = {
                npc = 11041,
                name = "Milla Fairancora",
                side = "A",
                title = "Journeyman Alchemist",
                prof = "ALCHEMY",
                tier = 1
            },
            [56382423] = {
                npc = 11042,
                name = "Sylvanna Forestmoon",
                side = "A",
                title = "Expert Alchemist",
                prof = "ALCHEMY",
                tier = 2
            },
            [58401312] = {
                npc = 4213,
                name = "Taladan",
                side = "A",
                title = "Expert Enchanter",
                prof = "ENCHANTING",
                tier = 2
            },
            [64432154] = {
                npc = 4212,
                name = "Telonis",
                side = "A",
                title = "Artisan Leatherworker",
                prof = "LEATHERWORKING",
                tier = 3
            },
            [63552121] = {
                npc = 11050,
                name = "Trianna",
                side = "A",
                title = "Journeyman Tailor",
                prof = "TAILORING",
                tier = 1
            }
        },
        [1455] = { -- Ironforge
            [39863250] = {
                npc = 6291,
                name = "Balthus Stoneflayer",
                side = "A",
                title = "Skinning Trainer",
                prof = "SKINNING",
                tier = 4
            },
            [52554146] = {
                npc = 4258,
                name = "Bengus Deepforge",
                side = "A",
                title = "Artisan Blacksmith",
                prof = "BLACKSMITHING",
                tier = 3
            },
            [60083643] = {
                npc = 5159,
                name = "Daryl Riknussun",
                side = "A",
                title = "Cooking Trainer",
                prof = "COOKING",
                tier = 2
            },
            [40243368] = {
                npc = 5127,
                name = "Fimble Finespindle",
                side = "A",
                title = "Expert Leatherworker",
                prof = "LEATHERWORKING",
                tier = 2
            },
            [50002629] = {
                npc = 4254,
                name = "Geofram Bouldertoe",
                side = "A",
                title = "Mining Trainer",
                prof = "MINING",
                tier = 4
            },
            [59774545] = {
                npc = 5157,
                name = "Gimble Thistlefuzz",
                side = "A",
                title = "Expert Enchanter",
                prof = "ENCHANTING",
                tier = 2
            },
            [38813288] = {
                npc = 1466,
                name = "Gretta Finespindle",
                side = "A",
                title = "Journeyman Leatherworker",
                prof = "LEATHERWORKING",
                tier = 1
            },
            [48070691] = {
                npc = 5161,
                name = "Grimnur Stonebrand",
                side = "A",
                title = "Fishing Trainer",
                prof = "FISHING",
                tier = 2
            },
            [52264194] = {
                npc = 10277,
                name = "Groum Stonebeard",
                side = "A",
                title = "Journeyman Blacksmith",
                prof = "BLACKSMITHING",
                tier = 1
            },
            [49964281] = {
                npc = 5164,
                name = "Grumnus Steelshaper",
                side = "A",
                title = "Armor Crafter",
                prof = "BLACKSMITHING",
                spec = "ARMORSMITH"
            },
            [50334356] = {
                npc = 11146,
                name = "Ironus Coldsteel",
                side = "A",
                title = "Special Weapon Crafter",
                prof = "BLACKSMITHING",
                spec = "WEAPONSMITH"
            },
            [67664421] = {
                npc = 11028,
                name = "Jemma Quikswitch",
                side = "A",
                title = "Journeyman Engineer",
                prof = "ENGINEERING",
                tier = 1
            },
            [43152936] = {
                npc = 5153,
                name = "Jormund Stonebrow",
                side = "A",
                title = "Expert Tailor",
                prof = "TAILORING",
                tier = 2
            },
            [55095826] = {
                npc = 5150,
                name = "Nissa Firestone",
                side = "A",
                title = "First Aid Trainer",
                prof = "FIRSTAID",
                tier = 2
            },
            [55905913] = {
                npc = 5137,
                name = "Reyna Stonebranch",
                side = "A",
                title = "Herbalism Trainer",
                prof = "HERBALISM",
                tier = 4
            },
            [52364255] = {
                npc = 10276,
                name = "Rotgath Stonebeard",
                side = "A",
                title = "Expert Blacksmith",
                prof = "BLACKSMITHING",
                tier = 2
            },
            [68464354] = {
                npc = 5174,
                name = "Springspindle Fizzlegear",
                side = "A",
                title = "Artisan Engineer",
                prof = "ENGINEERING",
                tier = 3
            },
            [66625569] = {
                npc = 5177,
                name = "Tally Berryfizz",
                side = "A",
                title = "Expert Alchemist",
                prof = "ALCHEMY",
                tier = 2
            },
            [60274537] = {
                npc = 11065,
                name = "Thonys Pillarstone",
                side = "A",
                title = "Journeyman Enchanter",
                prof = "ENCHANTING",
                tier = 1
            },
            [69555033] = {
                npc = 7944,
                name = "Tinkmaster Overspark",
                side = "A",
                title = "Master Gnome Engineer",
                prof = "ENGINEERING",
                spec = "GNOMISH"
            },
            [67484291] = {
                npc = 11029,
                name = "Trixie Quikswitch",
                side = "A",
                title = "Expert Engineer",
                prof = "ENGINEERING",
                tier = 2
            },
            [43822786] = {
                npc = 1703,
                name = "Uthrar Threx",
                side = "A",
                title = "Journeyman Tailor",
                prof = "TAILORING",
                tier = 1
            },
            [66335569] = {
                npc = 1246,
                name = "Vosur Brakthel",
                side = "A",
                title = "Journeyman Alchemist",
                prof = "ALCHEMY",
                tier = 1
            }
        },
        [1454] = { -- Orgrimmar
            [34188458] = {
                npc = 3373,
                name = "Arnok",
                side = "H",
                title = "First Aid Trainer",
                prof = "FIRSTAID",
                tier = 2
            },
            [79412374] = {
                npc = 11178,
                name = "Borgosh Corebender",
                side = "H",
                title = "Weaponsmith",
                prof = "BLACKSMITHING",
                spec = "WEAPONSMITH"
            },
            [53903867] = {
                npc = 3345,
                name = "Godan",
                side = "H",
                title = "Expert Enchanter",
                prof = "ENCHANTING",
                tier = 2
            },
            [55623946] = {
                npc = 3404,
                name = "Jandi",
                side = "H",
                title = "Herbalism Trainer",
                prof = "HERBALISM",
                tier = 4
            },
            [53473855] = {
                npc = 11066,
                name = "Jhag",
                side = "H",
                title = "Journeyman Enchanter",
                prof = "ENCHANTING",
                tier = 1
            },
            [63284475] = {
                npc = 5811,
                name = "Kamari",
                side = "H",
                title = "Journeyman Leatherworker",
                prof = "LEATHERWORKING",
                tier = 1
            },
            [62814415] = {
                npc = 3365,
                name = "Karolek",
                side = "H",
                title = "Expert Leatherworker",
                prof = "LEATHERWORKING",
                tier = 2
            },
            [81951802] = {
                npc = 7231,
                name = "Kelgruk Bloodaxe",
                side = "H",
                title = "Weapon Crafter",
                prof = "BLACKSMITHING",
                spec = "WEAPONSMITH"
            },
            [69802921] = {
                npc = 3332,
                name = "Lumak",
                side = "H",
                title = "Fishing Trainer",
                prof = "FISHING",
                tier = 2
            },
            [63654993] = {
                npc = 3363,
                name = "Magar",
                side = "H",
                title = "Expert Tailor",
                prof = "TAILORING",
                tier = 2
            },
            [73122608] = {
                npc = 3357,
                name = "Makaru",
                side = "H",
                title = "Mining Trainer",
                prof = "MINING",
                tier = 4
            },
            [75992541] = {
                npc = 3412,
                name = "Nogg",
                side = "H",
                title = "Expert Engineer",
                prof = "ENGINEERING",
                tier = 2
            },
            [79802406] = {
                npc = 11177,
                name = "Okothos Ironrager",
                side = "H",
                title = "Armorsmith",
                prof = "BLACKSMITHING",
                spec = "ARMORSMITH"
            },
            [76172517] = {
                npc = 11017,
                name = "Roxxik",
                side = "H",
                title = "Artisan Engineer",
                prof = "ENGINEERING",
                tier = 3
            },
            [82352297] = {
                npc = 3355,
                name = "Saru Steelfury",
                side = "H",
                title = "Artisan Blacksmith",
                prof = "BLACKSMITHING",
                tier = 3
            },
            [80242344] = {
                npc = 7230,
                name = "Shayis Steelfury",
                side = "H",
                title = "Armor Crafter",
                prof = "BLACKSMITHING",
                spec = "ARMORSMITH"
            },
            [62934924] = {
                npc = 2855,
                name = "Snang",
                side = "H",
                title = "Journeyman Tailor",
                prof = "TAILORING",
                tier = 1
            },
            [79602331] = {
                npc = 1383,
                name = "Snarl",
                side = "H",
                title = "Expert Blacksmith",
                prof = "BLACKSMITHING",
                tier = 2
            },
            [75962415] = {
                npc = 2857,
                name = "Thund",
                side = "H",
                title = "Journeyman Engineer",
                prof = "ENGINEERING",
                tier = 1
            },
            [63364542] = {
                npc = 7088,
                name = "Thuwd",
                side = "H",
                title = "Skinning Trainer",
                prof = "SKINNING",
                tier = 4
            },
            [80772370] = {
                npc = 10266,
                name = "Ug'thok",
                side = "H",
                title = "Journeyman Blacksmith",
                prof = "BLACKSMITHING",
                tier = 1
            },
            [55793290] = {
                npc = 11046,
                name = "Whuut",
                side = "H",
                title = "Journeyman Alchemist",
                prof = "ALCHEMY",
                tier = 1
            },
            [56843303] = {
                npc = 3347,
                name = "Yelmak",
                side = "H",
                title = "Expert Alchemist",
                prof = "ALCHEMY",
                tier = 2
            },
            [57405396] = {
                npc = 3399,
                name = "Zamja",
                side = "H",
                title = "Cooking Trainer",
                prof = "COOKING",
                tier = 2
            }
        },
        [1453] = { -- Stormwind City
            [54996965] = {
                npc = 5493,
                name = "Arnold Leland",
                side = "A",
                title = "Fishing Trainer",
                prof = "FISHING",
                tier = 2
            },
            [53037373] = {
                npc = 11068,
                name = "Betty Quin",
                side = "A",
                title = "Journeyman Enchanter",
                prof = "ENCHANTING",
                tier = 1
            },
            [59403426] = {
                npc = 7232,
                name = "Borgus Steelhand",
                side = "A",
                title = "Weapon Crafter",
                prof = "BLACKSMITHING",
                spec = "WEAPONSMITH"
            },
            [64123702] = {
                npc = 957,
                name = "Dane Lindgren",
                side = "A",
                title = "Journeyman Blacksmith",
                prof = "BLACKSMITHING",
                tier = 1
            },
            [59253783] = {
                npc = 5513,
                name = "Gelman Stonehand",
                side = "A",
                title = "Mining Trainer",
                prof = "MINING",
                tier = 4
            },
            [53088135] = {
                npc = 1346,
                name = "Georgio Bolero",
                side = "A",
                title = "Artisan Tailor",
                prof = "TAILORING",
                tier = 3
            },
            [40358462] = {
                npc = 9584,
                name = "Jalane Ayrole",
                side = "A",
                title = "Master Shadoweave Tailor",
                prof = "TAILORING"
            }, -- TODO: teaches recipes, rank unknown
            [53488147] = {
                npc = 1300,
                name = "Lawrence Schneider",
                side = "A",
                title = "Journeyman Tailor",
                prof = "TAILORING",
                tier = 1
            },
            [62093031] = {
                npc = 5518,
                name = "Lilliam Sparkspindle",
                side = "A",
                title = "Expert Engineer",
                prof = "ENGINEERING",
                tier = 2
            },
            [55668609] = {
                npc = 5499,
                name = "Lilyssia Nightbreeze",
                side = "A",
                title = "Expert Alchemist",
                prof = "ALCHEMY",
                tier = 2
            },
            [52907446] = {
                npc = 1317,
                name = "Lucan Cordell",
                side = "A",
                title = "Expert Enchanter",
                prof = "ENCHANTING",
                tier = 2
            },
            [72146221] = {
                npc = 1292,
                name = "Maris Granger",
                side = "A",
                title = "Skinning Trainer",
                prof = "SKINNING",
                tier = 4
            },
            [72146285] = {
                npc = 11096,
                name = "Randal Worth",
                side = "A",
                title = "Journeyman Leatherworker",
                prof = "LEATHERWORKING",
                tier = 1
            },
            [52178314] = {
                npc = 5567,
                name = "Sellandus",
                side = "A",
                title = "Expert Tailor",
                prof = "TAILORING",
                tier = 2
            },
            [53004468] = {
                npc = 2327,
                name = "Shaina Fuller",
                side = "A",
                title = "First Aid Trainer",
                prof = "FIRSTAID",
                tier = 2
            },
            [31506261] = {
                npc = 5502,
                name = "Shylamiir",
                side = "A",
                title = "Herbalism Trainer",
                prof = "HERBALISM",
                tier = 4
            },
            [71696300] = {
                npc = 5564,
                name = "Simon Tanner",
                side = "A",
                title = "Expert Leatherworker",
                prof = "LEATHERWORKING",
                tier = 2
            },
            [61883056] = {
                npc = 11026,
                name = "Sprite Jumpsprocket",
                side = "A",
                title = "Journeyman Engineer",
                prof = "ENGINEERING",
                tier = 1
            },
            [78175310] = {
                npc = 5482,
                name = "Stephen Ryback",
                side = "A",
                title = "Cooking Trainer",
                prof = "COOKING",
                tier = 2
            },
            [54298410] = {
                npc = 5566,
                name = "Tannysa",
                side = "A",
                title = "Herbalism Trainer",
                prof = "HERBALISM",
                tier = 4
            },
            [55468565] = {
                npc = 5500,
                name = "Tel'Athir",
                side = "A",
                title = "Journeyman Alchemist",
                prof = "ALCHEMY",
                tier = 1
            },
            [63663701] = {
                npc = 5511,
                name = "Therum Deepforge",
                side = "A",
                title = "Expert Blacksmith",
                prof = "BLACKSMITHING",
                tier = 2
            }
        },
        [1456] = { -- Thunder Bluff
            [50725311] = {
                npc = 3026,
                name = "Aska Mistrunner",
                side = "H",
                title = "Cooking Trainer",
                prof = "COOKING",
                tier = 2
            },
            [46623317] = {
                npc = 3009,
                name = "Bena Winterhoof",
                side = "H",
                title = "Expert Alchemist",
                prof = "ALCHEMY",
                tier = 1
            },
            [34375790] = {
                npc = 3001,
                name = "Brek Stonehoof",
                side = "H",
                title = "Mining Trainer",
                prof = "MINING",
                tier = 4
            },
            [56134638] = {
                npc = 3028,
                name = "Kah Mistrunner",
                side = "H",
                title = "Fishing Trainer",
                prof = "FISHING",
                tier = 2
            },
            [39385509] = {
                npc = 2998,
                name = "Karn Stonehoof",
                side = "H",
                title = "Expert Blacksmith",
                prof = "BLACKSMITHING",
                tier = 2
            },
            [49954041] = {
                npc = 3013,
                name = "Komin Winterhoof",
                side = "H",
                title = "Herbalism Trainer",
                prof = "HERBALISM",
                tier = 4
            },
            [46683443] = {
                npc = 11047,
                name = "Kray",
                side = "H",
                title = "Journeyman Alchemist",
                prof = "ALCHEMY",
                tier = 1
            },
            [42064345] = {
                npc = 3008,
                name = "Mak",
                side = "H",
                title = "Journeyman Leatherworker",
                prof = "LEATHERWORKING",
                tier = 1
            },
            [44444315] = {
                npc = 7089,
                name = "Mooranta",
                side = "H",
                title = "Skinning Trainer",
                prof = "SKINNING",
                tier = 4
            },
            [44613850] = {
                npc = 11071,
                name = "Mot Dawnstrider",
                side = "H",
                title = "Journeyman Enchanter",
                prof = "ENCHANTING",
                tier = 1
            },
            [29692118] = {
                npc = 2798,
                name = "Pand Stonebinder",
                side = "H",
                title = "First Aid Trainer",
                prof = "FIRSTAID",
                tier = 2
            },
            [42324261] = {
                npc = 11084,
                name = "Tarn",
                side = "H",
                title = "Expert Leatherworker",
                prof = "LEATHERWORKING",
                tier = 2
            },
            [44913749] = {
                npc = 3011,
                name = "Teg Dawnstrider",
                side = "H",
                title = "Expert Enchanter",
                prof = "ENCHANTING",
                tier = 2
            },
            [44524535] = {
                npc = 3004,
                name = "Tepa",
                side = "H",
                title = "Expert Tailor",
                prof = "TAILORING",
                tier = 2
            },
            [39435666] = {
                npc = 10278,
                name = "Thrag Stonehoof",
                side = "H",
                title = "Journeyman Blacksmith",
                prof = "BLACKSMITHING",
                tier = 1
            },
            [41504257] = {
                npc = 3007,
                name = "Una",
                side = "H",
                title = "Artisan Leatherworker",
                prof = "LEATHERWORKING",
                tier = 3
            },
            [44264434] = {
                npc = 11051,
                name = "Vhan",
                side = "H",
                title = "Journeyman Tailor",
                prof = "TAILORING",
                tier = 1
            }
        },
        [1458] = { -- Undercity
            [80703126] = {
                npc = 4573,
                name = "Armand Cromwell",
                side = "H",
                title = "Fishing Trainer",
                prof = "FISHING",
                tier = 2
            },
            [70185742] = {
                npc = 4588,
                name = "Arthur Moore",
                side = "H",
                title = "Expert Leatherworker",
                prof = "LEATHERWORKING",
                tier = 2
            },
            [60172909] = {
                npc = 4605,
                name = "Basil Frye",
                side = "H",
                title = "Journeyman Blacksmith",
                prof = "BLACKSMITHING",
                tier = 1
            },
            [56033745] = {
                npc = 4598,
                name = "Brom Killian",
                side = "H",
                title = "Mining Trainer",
                prof = "MINING",
                tier = 4
            },
            [70935841] = {
                npc = 223,
                name = "Dan Golthas",
                side = "H",
                title = "Journeyman Leatherworker",
                prof = "LEATHERWORKING",
                tier = 1
            },
            [47777334] = {
                npc = 4611,
                name = "Doctor Herbert Halsey",
                side = "H",
                title = "Artisan Alchemist",
                prof = "ALCHEMY",
                tier = 3
            },
            [50937456] = {
                npc = 4609,
                name = "Doctor Marsh",
                side = "H",
                title = "Expert Alchemist",
                prof = "ALCHEMY",
                tier = 2
            },
            [46617409] = {
                npc = 11044,
                name = "Doctor Martin Felben",
                side = "H",
                title = "Journeyman Alchemist Trainer",
                prof = "ALCHEMY",
                tier = 1
            },
            [62144491] = {
                npc = 4552,
                name = "Eunice Burch",
                side = "H",
                title = "Cooking Trainer",
                prof = "COOKING",
                tier = 2
            },
            [76127403] = {
                npc = 11031,
                name = "Franklin Lloyd",
                side = "H",
                title = "Expert Engineer",
                prof = "ENGINEERING",
                tier = 2
            },
            [75347313] = {
                npc = 4586,
                name = "Graham Van Talen",
                side = "H",
                title = "Journeyman Engineer",
                prof = "ENGINEERING",
                tier = 1
            },
            [61263063] = {
                npc = 4596,
                name = "James Van Brunt",
                side = "H",
                title = "Expert Blacksmith",
                prof = "BLACKSMITHING",
                tier = 2
            },
            [70763069] = {
                npc = 4576,
                name = "Josef Gregorian",
                side = "H",
                title = "Artisan Tailor",
                prof = "TAILORING",
                tier = 3
            },
            [86652208] = {
                npc = 4578,
                name = "Josephine Lister",
                side = "H",
                title = "Master Shadoweave Tailor",
                prof = "TAILORING"
            }, -- TODO: teaches recipes, rank unknown
            [70165918] = {
                npc = 7087,
                name = "Killian Hagey",
                side = "H",
                title = "Skinning Trainer",
                prof = "SKINNING",
                tier = 4
            },
            [62476180] = {
                npc = 4616,
                name = "Lavinia Crowe",
                side = "H",
                title = "Expert Enchanter",
                prof = "ENCHANTING",
                tier = 2
            },
            [62546035] = {
                npc = 11067,
                name = "Malcomb Wynn",
                side = "H",
                title = "Journeyman Enchanter",
                prof = "ENCHANTING",
                tier = 1
            },
            [54004955] = {
                npc = 4614,
                name = "Martha Alliestar",
                side = "H",
                title = "Herbalism Trainer",
                prof = "HERBALISM",
                tier = 4
            },
            [73165515] = {
                npc = 4591,
                name = "Mary Edras",
                side = "H",
                title = "First Aid Trainer",
                prof = "FIRSTAID",
                tier = 2
            },
            [70043056] = {
                npc = 11049,
                name = "Rhiannon Davis",
                side = "H",
                title = "Expert Tailor",
                prof = "TAILORING",
                tier = 2
            },
            [70082983] = {
                npc = 11048,
                name = "Victor Ward",
                side = "H",
                title = "Journeyman Tailor",
                prof = "TAILORING",
                tier = 1
            }
        },
        [2521] = { -- Zephras Isle
            [44884437] = {
                npc = 251913,
                name = "Aedi Thriceforged",
                side = "N",
                title = "Blacksmith",
                prof = "BLACKSMITHING"
            }, -- TODO: rank unknown (new in Forever?)
            [63277572] = {
                npc = 257008,
                name = "Baelann Swiftcurrent",
                side = "N",
                title = "Fisher",
                prof = "FISHING"
            }, -- TODO: rank unknown (new in Forever?)
            [65478028] = {
                npc = 252479,
                name = "Daeann Steelwind",
                side = "N",
                title = "Blacksmith",
                prof = "BLACKSMITHING"
            }, -- TODO: rank unknown (new in Forever?)
            [59197640] = {
                npc = 257004,
                name = "Eaysaa Brightgust",
                side = "N",
                title = "Enchanter",
                prof = "ENCHANTING"
            }, -- TODO: rank unknown (new in Forever?)
            [63738068] = {
                npc = 252376,
                name = "Emerii Tallgust",
                side = "N",
                title = "Leatherworker",
                prof = "LEATHERWORKING"
            }, -- TODO: rank unknown (new in Forever?)
            [45024844] = {
                npc = 251992,
                name = "Fenn Fairweather",
                side = "N",
                title = "Fisherman",
                prof = "FISHING"
            }, -- TODO: rank unknown (new in Forever?)
            [42964354] = {
                npc = 257021,
                name = "Halassa Fernbreeze",
                side = "N",
                title = "Herbalist",
                prof = "HERBALISM"
            }, -- TODO: rank unknown (new in Forever?)
            [65448047] = {
                npc = 252388,
                name = "Halavuul Cragwind",
                side = "N",
                title = "Mining Trainer",
                prof = "MINING"
            }, -- TODO: rank unknown (new in Forever?)
            [66347950] = {
                npc = 253004,
                name = "Iaadaria Bitterwind",
                side = "A",
                title = "Alchemist",
                prof = "ALCHEMY"
            }, -- TODO: rank unknown (new in Forever?)
            [44684452] = {
                npc = 251993,
                name = "Indari Sunseam",
                side = "N",
                title = "Leatherworker",
                prof = "LEATHERWORKING"
            }, -- TODO: rank unknown (new in Forever?)
            [59637606] = {
                npc = 257003,
                name = "Ishlee Breezewhisper",
                side = "N",
                title = "Skinner",
                prof = "SKINNING"
            }, -- TODO: rank unknown (new in Forever?)
            [63177256] = {
                npc = 257007,
                name = "Melasa Fairmend",
                side = "N",
                title = "Medic",
                prof = "FIRSTAID"
            }, -- TODO: rank unknown (new in Forever?)
            [43294337] = {
                npc = 257024,
                name = "Mendalass Tattermend",
                side = "N",
                title = "Skinner",
                prof = "SKINNING"
            }, -- TODO: rank unknown (new in Forever?)
            [44774456] = {
                npc = 257022,
                name = "Messana Crestwind",
                side = "N",
                title = "Miner",
                prof = "MINING"
            }, -- TODO: rank unknown (new in Forever?)
            [43084631] = {
                npc = 257018,
                name = "Naleeia Tattermend",
                side = "N",
                title = "Medic",
                prof = "FIRSTAID"
            }, -- TODO: rank unknown (new in Forever?)
            [43244315] = {
                npc = 257020,
                name = "Nasalanna Windsinger",
                side = "N",
                title = "Enchanter",
                prof = "ENCHANTING"
            }, -- TODO: rank unknown (new in Forever?)
            [60647266] = {
                npc = 257006,
                name = "Nyalah Brightfire",
                side = "N",
                title = "Cook",
                prof = "COOKING"
            }, -- TODO: rank unknown (new in Forever?)
            [43694342] = {
                npc = 257019,
                name = "Nyassa Swiftdraught",
                side = "N",
                title = "Alchemist",
                prof = "ALCHEMY"
            }, -- TODO: rank unknown (new in Forever?)
            [64418117] = {
                npc = 252380,
                name = "Othesia Evengale",
                side = "N",
                title = "Tailor",
                prof = "TAILORING"
            }, -- TODO: rank unknown (new in Forever?)
            [57917547] = {
                npc = 254345,
                name = "Syriel Nightrain",
                side = "N",
                title = "Herbalist",
                prof = "HERBALISM"
            }, -- TODO: rank unknown (new in Forever?)
            [44884418] = {
                npc = 251991,
                name = "Taleen Shimmerthread",
                side = "N",
                title = "Tailor",
                prof = "TAILORING"
            }, -- TODO: rank unknown (new in Forever?)
            [59257632] = {
                npc = 257005,
                name = "Valiena Swiftgale",
                side = "N",
                title = "Alchemist",
                prof = "ALCHEMY"
            }, -- TODO: rank unknown (new in Forever?)
            [43854384] = {
                npc = 251905,
                name = "Zerril Softbreeze",
                side = "N",
                title = "Cook",
                prof = "COOKING"
            } -- TODO: rank unknown (new in Forever?)
        }
    } ]]

    CC.varsLoaded = true
end
