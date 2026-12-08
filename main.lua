local addonName, Engine = ...

---@class CM : AceAddon-3.0, AceConsole-3.0, AceEvent-3.0, AceTimer-3.0
---@field CopyTable fun(self: CM, currentTable: table|nil, defaultTable: table|nil): table
---@field Window fun(self: CM, name: string, type: string, callback: function): table
---@field GetModule fun(self: CM, name: string, silent: boolean|nil): table
local CM = LibStub("AceAddon-3.0"):NewAddon(addonName, "AceConsole-3.0",
                                            "AceEvent-3.0", "AceTimer-3.0")
CM.Frames = {}

CM.Frames.optionsFrame = LibStub("AceConfigDialog-3.0"):AddToBlizOptions(
                            addonName .. "_options", addonName)

CM.Frames.optionsFrame.profiles = LibStub("AceConfigDialog-3.0"):AddToBlizOptions(addonName .. "_Profiles",
                                                    "Profiles", "CalMemo")

local L = LibStub("AceLocale-3.0"):GetLocale(addonName, false)

local ScriptErrorsFrame_OnError = ScriptErrorsFrame_OnError

CM.DF = {}
CM.DF["profile"] = {}
CM.DF["global"] = {}
CM.privateVars = {}
CM.privateVars["profile"] = {} -- Defaults

CM.Options = {
    name = addonName,
    handler = CM,
    type = "group",
    args = {
        msg = {
            type = "input",
            name = L["Message"],
            desc = L["The message to be displayed when you get home."],
            usage = L["<Your Message>"],
            get = "GetMessage",
            set = "SetMessage"
        },
        showOnScreen = {
            type = "toggle",
            name = L["Show on Screen"],
            desc = L["Whether to show the message on screen or in chat when you get home."],
            get = "IsShowOnScreen",
            set = "ToggleShowOnScreen"
        }
    }
}

function table.copy(t, deep, seen)
    seen = seen or {}
    if t == nil then return nil end
    if seen[t] then return seen[t] end

    local nt = {}
    for k, v in pairs(t) do
        if deep and type(v) == "table" then
            nt[k] = table.copy(v, deep, seen)
        else
            nt[k] = v
        end
    end
    setmetatable(nt, table.copy(getmetatable(t), deep, seen))
    seen[t] = nt
    return nt
end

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

local defaults = {
    profile = {
        message = "Welcome Home!",
        showOnScreen = true,
        minimap = {hide = false},
        player = {name = "", class = "", race = "", prof1 = "", prof2 = ""},
        memos = {},
        tasks = {}
    }
}

StaticPopupDialogs["CALMEMO_INFO_DIALOG"] = {
    text = "%s",
    button1 = OKAY,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3
}

local print = print
local format = format
local tcopy = table.copy
local twipe = table.wipe

CM.ver = GetAddOnMetadata("CalMemo", "Version")
CM.addonName = addonName

CM.playerClass = select(2, UnitClass("player"))
CM.playerName = UnitName("player")
CM.playerRealm = GetRealmName()
CM.playerGUID = UnitGUID("player")

CM["RegisteredModules"] = {}
CM["RegisteredInitialModules"] = {}

Engine[1] = CM
Engine[2] = L
Engine[3] = CM.privateVars["profile"]
Engine[4] = CM.DF["profile"]
Engine[5] = CM.DF["global"]

_G[addonName] = Engine

function CM:GetMessage(info) return CM.db.message end

function CM:SetMessage(info, value) CM.db.message = value end

function CM:IsShowOnScreen(info) return CM.db.showOnScreen end

function CM:ToggleShowOnScreen(info, value) CM.db.showOnScreen = value end

function CM:OnInitialize()
    if not CMCharacterDB then
        CMCharacterDB = {}
    end

    self.db = tcopy(self.DF.profile, true)
    self.global = tcopy(self.DF.global, true)

    if CMDB then
        if CMDB.global then
            CM:CopyTable(self.global, CMDB.global)
        end

        local profileKey
        if CMDB.profileKeys then
            profileKey = CMDB.profileKeys[CM.playerName .. " - " .. CM.playerRealm]
        end

        if profileKey and CMDB.profiles and CMDB.profiles[profileKey] then
            CM:CopyTable(self.db, CMDB.profiles[profileKey])
        end
        
        self.private = tcopy(self.privateVars.profile, true)
        if CMPrivateDB then
            local profileKey
            if CMPrivateDB.profileKeys then
                profileKey = CMPrivateDB.profileKeys[CM.playerName .. " - " .. CM.playerRealm]
            end

            if profileKey and CMPrivateDB.profiles and CMPrivateDB.profiles[profileKey] then
                CM:CopyTable(self.private, CMPrivateDB.profiles[profileKey])
            end
        end
    end
    
	self:RegisterEvent("PLAYER_LOGIN", "Initialize")

    self:RegisterChatCommand("calmemo", "SlashCommand")
    self:RegisterChatCommand("cm", "SlashCommand")

    CM.taskFrame = CM:Window(addonName .. " Crafting List", "task",
                             function(data) return end)
end

function CM:ProfileReset()
	local profileKey
	if CMPrivateDB.profileKeys then
		profileKey = CMPrivateDB.profileKeys[self.playerName.." - "..self.playerRealm]
	end
	
	if profileKey and CMPrivateDB.profiles and CMPrivateDB.profiles[profileKey] then
		CMPrivateDB.profiles[profileKey] = nil
	end	

	CMCharacterDB = nil
	ReloadUI()
end

function CM:UpdateAll()
	self.db = LibStub("AceDB-3.0"):New("CMDB", self.DF)
	self.db.RegisterCallback(self, "OnProfileChanged", "UpdateAll")
	self.db.RegisterCallback(self, "OnProfileCopied", "UpdateAll")
	self.db.RegisterCallback(self, "OnProfileReset", "ProfileReset")
	self.db = self.db.profile
	self.global = self.db.global
end

function CM:Initialize()
    twipe(self.db)
    twipe(self.global)
    twipe(self.private)

    self.db = LibStub("AceDB-3.0"):New("CalMemoDB", self.DF)
    
	self.db.RegisterCallback(self, "OnProfileChanged", "UpdateAll")
	self.db.RegisterCallback(self, "OnProfileCopied", "UpdateAll")
	self.db.RegisterCallback(self, "OnProfileReset", "ProfileReset")

    self.charSettings = LibStub("AceDB-3.0"):New("SNPrivateDB", self.privateVars)
	self.private = self.charSettings.profile
	self.db = self.db.profile
	self.global = self.db.global

    LibStub("AceConfig-3.0"):RegisterOptionsTable(addonName .. "_options",
                                                  CM.Options)
    local profiles = LibStub("AceDBOptions-3.0"):GetOptionsTable(self.db)
    LibStub("AceConfig-3.0"):RegisterOptionsTable(addonName .. "_Profiles",
                                                  profiles)

    CM:InitializeModules()
    self.initialized = true

    local LDB = LibStub("LibDataBroker-1.1")
    local LDBIcon = LibStub("LibDBIcon-1.0")

    local calMemoLDB = LDB:NewDataObject("CalMemo", {
        type = "launcher",
        text = "CalMemo",
        icon = "Interface\\AddOns\\CalMemo\\Media\\icon",
        OnClick = function(_, button)
                Settings.OpenToCategory(CM.Frames.optionsFrame.name)        end,
        OnTooltipShow = function(tooltip)
            tooltip:AddLine(L["CalMemo"])
            tooltip:AddLine(" ")
            tooltip:AddLine(L["|cffeda55fLeft-Click|r to toggle memo window."], 1,
                            1, 1)
            tooltip:AddLine(L["|cffeda55fRight-Click|r to open addon settings."],
                            1, 1, 1)
        end
    })

    LDBIcon:Register("CalMemo", calMemoLDB, CM.db.minimap)

    CM:Print(L["Welcome to |cff0070deCalMemo|r "])
end

function CM:OnEnable()

    
    --[[ CM:RegisterEvent("BAG_UPDATE_DELAYED", "RefreshVisibleTreeNodes")
    CM:RegisterEvent("BANKFRAME_OPENED", "RefreshVisibleTreeNodes")
    CM:RegisterEvent("PLAYER_EQUIPMENT_CHANGED", "RefreshVisibleTreeNodes") ]]
end

function CM:OnDisable() end

function CM:SlashCommand(msg)
    if not msg or msg:trim() == "" then
        Settings.OpenToCategory(CM.Frames.optionsFrame.name)
    else
        CM:Print("no soup")
    end
end

function CM:RegisterModule(name)
	if self.initialized then
		self:GetModule(name):Initialize()
	else
		self["RegisteredModules"][#self["RegisteredModules"] + 1] = name
	end
end

function CM:RegisterInitialModule(name)
	self["RegisteredInitialModules"][#self["RegisteredInitialModules"] + 1] = name
end

function CM:InitializeInitialModules()
	for _, module in pairs(CM["RegisteredInitialModules"]) do
		local module = self:GetModule(module, true)
		if module and module.Initialize then
			local _, catch = pcall(module.Initialize, module)
			if catch and GetCVarBool("scriptErrors") == 1 then
				ScriptErrorsFrame_OnError(catch, false)
			end
		end
	end
end

function CM:InitializeModules()
	for _, module in pairs(CM["RegisteredModules"]) do
		local module = self:GetModule(module)
		if module.Initialize then
			local _, catch = pcall(module.Initialize, module)
			if catch and GetCVarBool("scriptErrors") == 1 then
				ScriptErrorsFrame_OnError(catch, false)
			end
		end
	end
end

