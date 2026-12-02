local _, cm = ...

function CalMemo:LoadVars()
    local prof1, prof2 = GetProfessions()

    local profName1 = prof1 and string.lower(GetProfessionInfo(prof1)) or
                          "default"
    local profName2 = prof2 and string.lower(GetProfessionInfo(prof2)) or
                          "default"
    local _, classFile = UnitClass("player")
    local p = self.db.profile.player
    p.name = UnitName("player")
    p.class = classFile and string.lower(classFile) or "class"
    p.race = UnitRace("player")
    p.prof1 = profName1
    p.prof2 = profName2

    cm.strings = {
        ["Spellbook"] = "Go to the " .. UnitClass("player") .. " trainer",
        ["Profession1"] = "Go to your " .. p.prof1 .. " trainer",
        ["Profession2"] = "Go to your " .. p.prof2 .. " trainer",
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
                ["category"] = cm.db.player.prof1,
                ["offset"] = {-7, -6}
            }, {
                ["addon"] = "Blizzard_Professions",
                ["frame"] = "ProfessionsFrame.BookPage.ProfessionsContentFrame.PrimaryProfession2",
                ["memo"] = cm.strings["Profession2"],
                ["category"] = cm.db.player.prof2,
                ["offset"] = {-7, -6}
            }, {
                ["addon"] = "Blizzard_Professions",
                ["frame"] = "ProfessionsFrame.BookPage.ProfessionsContentFrame.SecondaryProfession1",
                ["memo"] = cm.strings["Profession3"],
                ["category"] = "cooking",
                ["offset"] = {-7, -6}
            }, {
                ["addon"] = "Blizzard_Professions",
                ["frame"] = "ProfessionsFrame.BookPage.ProfessionsContentFrame.SecondaryProfession2",
                ["memo"] = cm.strings["Profession4"],
                ["category"] = "fishing",
                ["offset"] = {-7, -6}
            }, {
                ["addon"] = "Blizzard_Professions",
                ["frame"] = "ProfessionsFrame.BookPage.ProfessionsContentFrame.SecondaryProfession3",
                ["memo"] = cm.strings["Profession5"],
                ["category"] = "firstaid",
                ["offset"] = {-7, -6}
            }
        }
    }
    cm.icons = {
        --[[ Professions ]]
        ["alchemy"] = 136240, --[[ Trade_Alchemy ]]
        ["blacksmithing"] = 136241, --[[ Trade_BlackSmithing ]]
        ["enchanting"] = 136244, --[[ Trade_Engraving ]]
        ["engineering"] = 136243, --[[ Trade_Engineering ]]
        ["herbalism"] = 136246, --[[ Trade_Herbalism ]]
        ["leatherworking"] = 136247, --[[ Trade_LeatherWorking ]]
        ["mining"] = 136248, --[[ Trade_Mining ]]
        ["skinning"] = 134366, --[[ INV_Misc_Pelt_Wolf_01 ]]
        ["tailoring"] = 136249, --[[ Trade_Tailoring ]]
        ["cooking"] = 133971, --[[ INV_Misc_Food_15 ]]
        ["firstaid"] = 135966, --[[ Spell_Holy_SealOfSacrifice ]]
        ["fishing"] = 136245, --[[ Trade_Fishing ]]
        ["lockpicking"] = 136058, --[[ Spell_Nature_MoonKey ]]
        ["camping"] = 135805, --[[ Spell_Fire_Fire (Forever Campfires) ]]

        --[[ Classes ]]
        ["class"] = 132333, --[[ Ability_Warrior_BattleShout (Generic Class Trainer) ]]
        ["druid"] = 625999, --[[ ClassIcon_Druid ]]
        ["hunter"] = 626000, --[[ ClassIcon_Hunter ]]
        ["mage"] = 626001, --[[ ClassIcon_Mage ]]
        ["paladin"] = 626003, --[[ ClassIcon_Paladin ]]
        ["priest"] = 626004, --[[ ClassIcon_Priest ]]
        ["rogue"] = 626005, --[[ ClassIcon_Rogue ]]
        ["shaman"] = 626006, --[[ ClassIcon_Shaman ]]
        ["warlock"] = 626007, --[[ ClassIcon_Warlock ]]
        ["warrior"] = 626008, --[[ ClassIcon_Warrior ]]

        --[[ Fallback ]]
        ["default"] = 134400 --[[ INV_Misc_QuestionMark ]]
    }
end
