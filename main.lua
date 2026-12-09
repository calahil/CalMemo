local addonName, Engine = ...

---@class CM : AceAddon-3.0, AceConsole-3.0, AceEvent-3.0, AceTimer-3.0
---@field CopyTable fun(self: CM, currentTable: table|nil, defaultTable: table|nil): table
---@field Window fun(self: CM, name: string): table
---@field GetModule fun(self: CM, name: string, silent?: boolean): AceAddon-3.0|nil
local CM = LibStub("AceAddon-3.0"):NewAddon(addonName, "AceConsole-3.0",
                                            "AceEvent-3.0", "AceTimer-3.0")
CM.Frames = {}

local L = LibStub("AceLocale-3.0"):GetLocale(addonName, false)

local GetAddOnMetadata = C_AddOns.GetAddOnMetadata
local GetRealmName = GetRealmName
local UnitClass = UnitClass
local UnitName = UnitName
local UnitGUID = UnitGUID

CM.icons = {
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

StaticPopupDialogs["CALMEMO_INFO_DIALOG"] = {
    text = "%s",
    button1 = OKAY,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3
}

CM.ver = GetAddOnMetadata(addonName, "Version")
CM.addonName = addonName

CM.playerClass = select(2, UnitClass("player"))
CM.playerName = UnitName("player")
CM.playerRealm = GetRealmName()
CM.playerGUID = UnitGUID("player")

CM.DF = {}
CM.DF["profile"] = {
    debug = {enable = false},
    trainers = {enable = true, message = "Welcome Home!", showOnScreen = true},
    crafting = {enable = true},
    farming = {enable = true},
    player = {prof1 = "", prof2 = ""},
    memos = {},
    tasks = {}
}
CM.DF["global"] = {
    minimap = {hide = false},
    farming = {
        schemaVersion = 1,
        nextSessionID = 1,
        sessions = {},
        activeSessionID = nil,
        ignoredItems = {},
        items = {},
        zones = {}
    }
}
CM.privateVars = {}
CM.privateVars["profile"] = {} -- Defaults

CM.options = {name = addonName .. " " .. CM.ver, type = "group", args = {}}

Engine[1] = CM
Engine[2] = L
Engine[3] = CM.privateVars["profile"]
Engine[4] = CM.DF["profile"]
Engine[5] = CM.DF["global"]

_G[addonName] = Engine

CM.options.args = {
    descrip = {
        order = 0,
        type = "description",
        name = L["A tool to make leveling and crafting easier by keeping track of your tasks and memos."]
    },
    h1 = {order = 4, type = "header", name = ""},
    debug = {
        order = 8,
        name = L["Debug Mode"],
        type = "toggle",
        get = function() return CM.db.profile.debug.enable end,
        set = function(info, value) CM.db.profile.debug.enable = value end
    }
}

function CM:OnInitialize()
    self.db = LibStub("AceDB-3.0"):New("CMDB", self.DF)
    self.charSettings = LibStub("AceDB-3.0"):New("CMPrivateDB",
                                                 self.privateVars)
    self.private = self.charSettings.profile
    self.global = self.db.global

    self.db.RegisterCallback(self, "OnProfileChanged", "UpdateAll")
    self.db.RegisterCallback(self, "OnProfileCopied", "UpdateAll")
    self.db.RegisterCallback(self, "OnProfileReset", "UpdateAll")

    LibStub("AceConfig-3.0"):RegisterOptionsTable(addonName .. "_options",
                                                  self.options)
    local profiles = LibStub("AceDBOptions-3.0"):GetOptionsTable(self.db)
    LibStub("AceConfig-3.0"):RegisterOptionsTable(addonName .. "_Profiles",
                                                  profiles)
    self.Frames.optionsFrame =
        LibStub("AceConfigDialog-3.0"):AddToBlizOptions(
            addonName .. "_options", addonName)
    self.Frames.optionsFrame.profiles =
        LibStub("AceConfigDialog-3.0"):AddToBlizOptions(
            addonName .. "_Profiles", "Profiles", addonName)

    local LDB = LibStub("LibDataBroker-1.1")
    local LDBIcon = LibStub("LibDBIcon-1.0")
    local calMemoLDB = LDB:NewDataObject("CalMemo", {
        type = "launcher",
        text = "CalMemo",
        icon = "Interface\\AddOns\\CalMemo\\Media\\icon",
        OnClick = function(self, button)
            if button == "LeftButton" then
                if not CM.Frames.trainerFrame then return end

                if CM.Frames.trainerFrame:IsShown() then
                    CM.Frames.trainerFrame:Hide()
                else
                    CM.Frames.trainerFrame:Show()
                end
            elseif button == "RightButton" then
                Settings.OpenToCategory(CM.Frames.optionsFrame.name)
            end
        end,
        OnTooltipShow = function(tooltip)
            tooltip:AddLine(L["CalMemo"])
            tooltip:AddLine(" ")
            tooltip:AddLine(L["|cffeda55fLeft-Click|r to toggle memo window."],
                            1, 1, 1)
            tooltip:AddLine(
                L["|cffeda55fRight-Click|r to open addon settings."], 1, 1, 1)
        end
    })
    LDBIcon:Register("CalMemo", calMemoLDB, self.db.global.minimap)

    for _, name in ipairs({"trainers", "crafting", "farming"}) do
        local module = self:GetModule(name, true)
        if module then
            module:SetEnabledState(self.db.profile[name].enable)
        end
    end

    self:RegisterChatCommand("calmemo", "SlashCommand")
    self:RegisterChatCommand("cm", "SlashCommand")
end

function CM:UpdateAll()
    self.global = self.db.global
    for _, name in ipairs({"trainers", "crafting", "farming"}) do
        local module = self:GetModule(name, true)
        local enabled = self.db.profile[name].enable
        if module and module:IsEnabled() ~= enabled then
            if enabled then
                self:EnableModule(name)
            else
                self:DisableModule(name)
            end
        end

        if module and enabled and module.RefreshProfile then
            module:RefreshProfile()
        end
    end
end

function CM:SlashCommand(msg)
    local command = msg and msg:trim():lower() or ""
    if command == "" then
        Settings.OpenToCategory(CM.Frames.optionsFrame.name)
    elseif command == "farm" or command == "farming" then
        local module = self:GetModule("farming", true)
        if module and module:IsEnabled() then
            module:OpenWindow()
        else
            self:Print(L["Enable the Farming module to open its window."])
        end
    else
        CM:Print(L["Use /cm farm to open the farming window."])
    end
end

