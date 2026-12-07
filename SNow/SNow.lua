----------------------------------------------
--		Serenity Now (SNow 2.0)				--
--	By Shampøw(Calahil) on Magtheridon-US	--
----------------------------------------------

local addonName, Engine = ...
local SN = LibStub("AceAddon-3.0"):NewAddon(addonName, "AceEvent-3.0", "AceTimer-3.0",  "AceConsole-3.0")
local AceConfigDialog = LibStub("AceConfigDialog-3.0")

SN.DF = {} 
SN.DF["profile"] = {}
SN.DF["global"] = {}
SN.privateVars = {}
SN.privateVars["profile"] = {} -- Defaults

SN.Options = {
	type = "group",
	name = addonName,
	args = {},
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

local Locale = LibStub("AceLocale-3.0"):GetLocale(addonName, false)
local LSM = LibStub("LibSharedMedia-3.0")

local collectgarbage = collectgarbage
local print = print
local format = format
local tcopy = table.copy
local twipe = table.wipe

SN.ver = GetAddOnMetadata("SNow", "Version")
SN.addonName = addonName

SN.playerClass = select(2, UnitClass("player"))
SN.playerName = UnitName("player")
SN.playerRace = select(2, UnitRace("player")) 
SN.playerRealm = GetRealmName()

SN.resolution = GetCVar("gxWindowedResolution")
SN.screenheight = tonumber(string.match(SN.resolution, "%d+x(%d+)"))
SN.screenwidth = tonumber(string.match(SN.resolution, "(%d+)x+%d"))

SN["RegisteredModules"] = {}
SN["RegisteredInitialModules"] = {}

SN.media = {
	["media"] = {
		["normTex"] = LSM:Fetch("statusbar","SNNorm"),
		["minTex"] = LSM:Fetch("statusbar", "SNMin"),
		["glossTex"] = LSM:Fetch("statusbar", "SNGloss"),
		["blankTex"] = LSM:Fetch("background","SNBlank"),
		["draghandle"] = LSM:Fetch("border", "SNDrag"),
		["borderTex"] = LSM:Fetch("border", "SNBorder"),
		["font"] = LSM:Fetch("font","SNFont")
	},
	["classResources"] = {
		["DEATHKNIGHT"] = {
			{ 1, 0, 0 },
			{ 0, .5, 0 },
			{ 0, 1, 1 },
			{ .9, 1, 1 },				
		},
		["DRUID"] = {
			{ .30, .52, .90 },
			{ .80, .82, .60 },
		},
		["MAGE"] = { 0, .61, 1 },
		["MONK"] = {
			{ .57, .63, .35 },
			{ .47, .63, .35 },
			{ .37, .63, .35 },
			{ .27, .63, .33 },
			{ .17, .63, .33 },			
		},
		["PALADIN"] = { 1, 1, 0 },
		["PRIEST"] = { 1, 1, 1 },
		["ROGUE"] = {
			{ .69, .31, .31 },
			{ .69, .31, .31 },
			{ .65, .63, .35 },
			{ .65, .63, .35 },
			{ .33, .59, .33 },
		},
		["WARLOCK"] = {
			{ .58, .50, .78 },
			{ .58, .50, .78 },
			{ .90, .37, .37 },			
		},
	},
}

SN["classMaxResourceBar"] = {
	["DEATHKNIGHT"] = 6,
	["PALADIN"] = 5,
	["WARLOCK"] = 4,
	["PRIEST"] = 3,
	["MONK"] = 5,
	["MAGE"] = 6,
}

--Serenity Now's Engine Variables
Engine[1] = SN
Engine[2] = Locale
Engine[3] = SN.privateVars["profile"]
Engine[4] = SN.DF["profile"]
Engine[5] = SN.DF["global"]

_G[addonName] = Engine

function SN:OnInitialize()

	if not SNCharacterDB then
		SNCharacterDB = {}
	end
	
	self.db = tcopy(self.DF.profile, true)
	self.global = tcopy(self.DF.global, true)
	if SNowDB then
		if SNowDB.global then
			self:CopyTable(self.global, SNowDB.global)
		end
		
		local profileKey
		if SNowDB.profileKeys then
			profileKey = SNowDB.profileKeys[self.playerName.." - "..self.playerRealm]
		end
		
		if profileKey and SNowDB.profiles and SNowDB.profiles[profileKey] then
			self:CopyTable(self.db, SNowDB.profiles[profileKey])
		end
	end

	self.private = tcopy(self.privateVars.profile, true)
	if SNPrivateDB then
		local profileKey
		if SNPrivateDB.profileKeys then
			profileKey = SNPrivateDB.profileKeys[self.playerName.." - "..self.playerRealm]
		end

		if profileKey and SNPrivateDB.profiles and SNPrivateDB.profiles[profileKey] then		
			self:CopyTable(self.private, SNPrivateDB.profiles[profileKey])
		end
	end	

	self:RegisterEvent("PLAYER_LOGIN", "Initialize")

	self:InitializeInitialModules()
	--Setup the clc
	SN:RegisterChatCommand("sn", "Cmds")
	
	SN.DF["profile"].frames.lock = true
	
	--SN:ScheduleRepeatingTimer("PollAddOnMemUsage", 30)
	--collect garbage from startup
	collectgarbage("collect")
end

function SN:Ver()
	print(format(Locale["Welcome to |cff0070deSNow|r "]..SN.ver))
end

function SN:Cmds(input)
	local v1, v2 = input:match("^(%S*)%s*(.-)$")
	v1 = v1:lower()

	if (v1 == "") then	
		print(Locale["|cff0070deSNow|r "]..SN.ver)
		SN:Print(Locale["/sn |cff0070deconfig|r - open the config frame."])
		SN:Print(Locale["/sn |cff0070delock|r - unlock/lock the frames."])
		SN:Print(Locale["/sn |cff0070dereset|r - reset the frames."])

	elseif (v1 == Locale["options"]) or (v1 == Locale["config"]) then
		
		if InCombatLockdown() then 
			SN:Print(Locale["Can not do that while in combat"])
		else
			AceConfigDialog:Open("SNow")
		end
	elseif (v1 == Locale["lock"]) or (v1 == Locale["unlock"]) then
		if SN.DF["profile"].frames.lock then
			if InCombatLockdown() then 
				SN:Print(Locale["Can not do that while in combat"])
			else
				SN:FrameMoverPopUp(false)
				SN.DF["profile"].frames.lock = false
				SN:Print(Locale["Frames Unlocked"])
			end
		elseif not SN.DF["profile"].frames.lock then
			if InCombatLockdown() then 
				SN:Print(Locale["Can not do that while in combat"])
			else
				SN:FrameMoverPopUp(true)
				SN.DF["profile"].frames.lock = true
				SN:Print(Locale["Frames Locked"])
			end
		end
	elseif (v1 == Locale["reset"]) or (v1 == Locale["defaults"]) then
		if InCombatLockdown() then 
			SN:Print(Locale["Can not do that while in combat"])
		else
			SN:ResetAnchors()
		end
	elseif (v1 == "reload") and SN.db.debug.enable then
		ReloadUI()
	else
		SN:Print(Locale["Command Unknown."])
	end
end

function SN:Debug(...)
	if SN.db.debug.enable then
		SN:Print(...)
	end
end

function SN:Initialize()
	twipe(self.db)
	twipe(self.global)
	twipe(self.private)
	
	self.data = LibStub("AceDB-3.0"):New("SNowDB", self.DF)
	self.data.RegisterCallback(self, "OnProfileChanged", "UpdateAll")
	self.data.RegisterCallback(self, "OnProfileCopied", "UpdateAll")
	self.data.RegisterCallback(self, "OnProfileReset", "ProfileReset")

	LibStub("LibDualSpec-1.0"):EnhanceDatabase(self.data, "SNowDB")

	self.charSettings = LibStub("AceDB-3.0"):New("SNPrivateDB", self.privateVars)
	self.private = self.charSettings.profile
	self.db = self.data.profile
	self.global = self.data.global

	self:InitializeModules() --Load Modules	
	self.initialized = true
	
	SN:MMB()
	
	collectgarbage("collect")
end

function SN:ProfileReset()
	local profileKey
	if SNPrivateDB.profileKeys then
		profileKey = SNPrivateDB.profileKeys[self.playerName.." - "..self.playerRealm]
	end
	
	if profileKey and SNPrivateDB.profiles and SNPrivateDB.profiles[profileKey] then
		SNPrivateDB.profiles[profileKey] = nil
	end	

	SNCharacterDB = nil
	ReloadUI()
end

function SN:UpdateAll()
	self.data = LibStub("AceDB-3.0"):New("SNowDB", self.DF)
	self.data.RegisterCallback(self, "OnProfileChanged", "UpdateAll")
	self.data.RegisterCallback(self, "OnProfileCopied", "UpdateAll")
	self.data.RegisterCallback(self, "OnProfileReset", "ProfileReset")
	LibStub('LibDualSpec-1.0'):EnhanceDatabase(self.data, "SNowDB")
	self.db = self.data.profile
	self.global = self.data.global
	collectgarbage("collect")
end

--SN.UIParent = CreateFrame("Frame", "SNUIParent", UIParent)
--SN.UIParent:SetFrameLevel(UIParent:GetFrameLevel())
--SN.UIParent:SetPoint("CENTER", UIParent, "CENTER")
--SN.UIParent:SetSize(UIParent:GetSize())