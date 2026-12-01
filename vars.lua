local _, cm = ...

cm.strings = {
    ["Spellbook"] = "Go to the " .. UnitClass("player") .. " trainer",
    ["Profession1"] = "Go to your " .. cm.char.prof1 .. " trainer",
    ["Profession2"] = "Go to your " .. cm.char.prof2 .. " trainer",
    ["Profession3"] = "Go to your Cooking trainer",
    ["Profession4"] = "Go to your Fishing trainer",
    ["Profession5"] = "Go to your First Aid trainer",

}

cm.blizzUI = {
    ["spells"] = {
        {
            ["addon"] = "Blizzard_PlayerSpells",
            ["frame"] = "PlayerSpellsFrame.SpellBookFrame",
            ["memo"] = "Spellbook",
            ["offset"] = { -32, -100 },
        },
    },
    ["professions"] = {
        {
            ["addon"] = "Blizzard_Professions",
            ["frame"] = "ProfessionsFrame.BookPage.ProfessionsContentFrame.PrimaryProfession1",
            ["memo"] = "Profession1",
            ["offset"] = { 0, 0 },
       },
        {
            ["addon"] = "Blizzard_Professions",
            ["frame"] = "ProfessionsFrame.BookPage.ProfessionsContentFrame.PrimaryProfession2",
            ["memo"] = "Profession2",
            ["offset"] = { 0, 0 },
        },
        {
            ["addon"] = "Blizzard_Professions",
            ["frame"] = "ProfessionsFrame.BookPage.ProfessionsContentFrame.SecondaryProfession1",
            ["memo"] = "Profession3",
            ["offset"] = { 0, 0 },
        },
        {
            ["addon"] = "Blizzard_Professions",
            ["frame"] = "ProfessionsFrame.BookPage.ProfessionsContentFrame.SecondaryProfession2",
            ["memo"] = "Profession4",
            ["offset"] = { 0, 0 },
        },
        {
            ["addon"] = "Blizzard_Professions",
            ["frame"] = "ProfessionsFrame.BookPage.ProfessionsContentFrame.SecondaryProfession3",
            ["memo"] = "Profession5",
            ["offset"] = { 0, 0 },
        },
    },
}
