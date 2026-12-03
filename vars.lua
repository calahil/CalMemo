local _, cm = ...

local GetProfessions = GetProfessions
local GetProfessionInfo = GetProfessionInfo
local UnitName = UnitName
local UnitClass = UnitClass
local UnitRace = UnitRace

cm.icons = {
    --[[ Professions ]]
    ["ALCHEMY"] = 136240, --[[ Trade_Alchemy ]]
    ["BLACKSMITHING"] = 136241, --[[ Trade_BlackSmithing ]]
    ["ENCHANTING"] = 136244, --[[ Trade_Engraving ]]
    ["ENGINEERING"] = 136243, --[[ Trade_Engineering ]]
    ["HERBALISM"] = 136246, --[[ Trade_Herbalism ]]
    ["LEATHERWORKING"] = 136247, --[[ Trade_LeatherWorking ]]
    ["MINING"] = 136248, --[[ Trade_Mining ]]
    ["SKINNING"] = 134366, --[[ INV_Misc_Pelt_Wolf_01 ]]
    ["TAILORING"] = 136249, --[[ Trade_Tailoring ]]
    ["COOKING"] = 133971, --[[ INV_Misc_Food_15 ]]
    ["FIRSTAID"] = 135966, --[[ Spell_Holy_SealOfSacrifice ]]
    ["FISHING"] = 136245, --[[ Trade_Fishing ]]
    ["LOCKPICKING"] = 136058, --[[ Spell_Nature_MoonKey ]]
    ["CAMPING"] = 135805, --[[ Spell_Fire_Fire (Forever Campfires) ]]

    --[[ Classes ]]
    ["CLASS"] = 132333, --[[ Ability_Warrior_BattleShout (Generic Class Trainer) ]]
    ["DRUID"] = 625999, --[[ ClassIcon_Druid ]]
    ["HUNTER"] = 626000, --[[ ClassIcon_Hunter ]]
    ["MAGE"] = 626001, --[[ ClassIcon_Mage ]]
    ["PALADIN"] = 626003, --[[ ClassIcon_Paladin ]]
    ["PRIEST"] = 626004, --[[ ClassIcon_Priest ]]
    ["ROGUE"] = 626005, --[[ ClassIcon_Rogue ]]
    ["SHAMAN"] = 626006, --[[ ClassIcon_Shaman ]]
    ["WARLOCK"] = 626007, --[[ ClassIcon_Warlock ]]
    ["WARRIOR"] = 626008, --[[ ClassIcon_Warrior ]]

    --[[ Fallback ]]
    ["DEFAULT"] = 134400 --[[ INV_Misc_QuestionMark ]]
}

function CalMemo:LoadVars()
    local prof1, prof2 = GetProfessions()

    local profName1 = prof1 and string.upper(GetProfessionInfo(prof1)) or
                          "DEFAULT"
    local profName2 = prof2 and string.upper(GetProfessionInfo(prof2)) or
                          "DEFAULT"
    local _, classFile = UnitClass("player")
    local p = self.db.profile.player
    p.name = UnitName("player")
    p.class = classFile or "CLASS"
    p.race = UnitRace("player")
    p.prof1 = profName1
    p.prof2 = profName2

    cm.strings = {
        ["Spellbook"] = "Go to the " .. UnitClass("player") .. " trainer",
        ["Profession1"] = "Go to your " .. GetProfessionInfo(prof1) .. " trainer",
        ["Profession2"] = "Go to your " .. GetProfessionInfo(prof2) .. " trainer",
        ["Profession3"] = "Go to your Cooking trainer",
        ["Profession4"] = "Go to your Fishing trainer",
        ["Profession5"] = "Go to your First Aid trainer"

    }

    cm.blizzUI = {
        ["spells"] = {
            {
                ["addon"] = "Blizzard_PlayerSpells",
                ["frame"] = "PlayerSpellsFrame.SpellBookFrame",
                ["memo"] = cm.strings["Spellbook"],
                ["category"] = p.class,
                ["offset"] = {-18, -64}
            }
        },
        ["professions"] = {
            {
                ["addon"] = "Blizzard_Professions",
                ["frame"] = "ProfessionsFrame.BookPage.ProfessionsContentFrame.PrimaryProfession1",
                ["memo"] = cm.strings["Profession1"],
                ["category"] = p.prof1,
                ["offset"] = {-7, -6}
            }, {
                ["addon"] = "Blizzard_Professions",
                ["frame"] = "ProfessionsFrame.BookPage.ProfessionsContentFrame.PrimaryProfession2",
                ["memo"] = cm.strings["Profession2"],
                ["category"] = p.prof2,
                ["offset"] = {-7, -6}
            }, {
                ["addon"] = "Blizzard_Professions",
                ["frame"] = "ProfessionsFrame.BookPage.ProfessionsContentFrame.SecondaryProfession1",
                ["memo"] = cm.strings["Profession3"],
                ["category"] = "COOKING",
                ["offset"] = {-7, -6}
            }, {
                ["addon"] = "Blizzard_Professions",
                ["frame"] = "ProfessionsFrame.BookPage.ProfessionsContentFrame.SecondaryProfession2",
                ["memo"] = cm.strings["Profession4"],
                ["category"] = "FISHING",
                ["offset"] = {-7, -6}
            }, {
                ["addon"] = "Blizzard_Professions",
                ["frame"] = "ProfessionsFrame.BookPage.ProfessionsContentFrame.SecondaryProfession3",
                ["memo"] = cm.strings["Profession5"],
                ["category"] = "FIRSTAID",
                ["offset"] = {-7, -6}
            }
        },
        ["crafting"] = {
            {
                ["addon"] = "Blizzard_Professions",
                ["frame"] = "ProfessionsFrame.CraftingPage.SchematicForm",
                ["memo"] = cm.strings["Crafting"],
                ["category"] = "DEFAULT",
                ["offset"] = {-7, -6}
            },
        }
    }

end
