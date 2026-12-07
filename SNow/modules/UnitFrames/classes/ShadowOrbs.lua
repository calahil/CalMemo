------------------------------------------------------------------------------------------
--Shadow Orbs-----------------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB

if SN.playerClass ~= "PRIEST" then return end

local LSM = LibStub("LibSharedMedia-3.0")
local UF = SN:GetModule("unitframe")

local MODNAME = "shadowOrbs"

local ORBS = UF:NewModule(MODNAME, "AceEvent-3.0")

local SPELL_POWER_SHADOW_ORBS = SPELL_POWER_SHADOW_ORBS
local SHADOW_ORBS_SHOW_LEVEL = SHADOW_ORBS_SHOW_LEVEL
local PRIEST_BAR_NUM_ORBS = PRIEST_BAR_NUM_ORBS
local UnitPower = UnitPower
local UnitLevel = UnitLevel

local collectgarbage = collectgarbage
local unpack = unpack

function ORBS:Init()
	local color = SN.media.classResources.PRIEST
	
	local frame = UF:PowerBubbles(PRIEST_BAR_NUM_ORBS)
	for i = 1, PRIEST_BAR_NUM_ORBS do
		frame[i]:SetStatusBarColor(unpack(color))
		frame[i]:SetAlpha(0.1)
	end
	frame:SetScript("OnEvent", function(self, event, ...)
		local unitID, type = ...
		local spec = GetSpecialization()
		local level = UnitLevel("player")

		if spec == SPEC_PRIEST_SHADOW and level > SHADOW_ORBS_SHOW_LEVEL then
			self:Show()
			if unitID == "player" then
				ORBS:OrbPoints(self)
			end
		else
			self:Hide()
		end	
	end)

	UF.classPower["shadowOrbs"] = frame
end

function ORBS:Enable()
	local spec = GetSpecialization()
	local level = UnitLevel("player")

	if spec == SPEC_PRIEST_SHADOW and level > SHADOW_ORBS_SHOW_LEVEL then
		UF.classPower["shadowOrbs"]:Show()
		UF.classPower.shown = true
	else
		UF.classPower["shadowOrbs"]:Hide()
		UF.classPower.shown = false
	end	
	UF.classPower["shadowOrbs"]:RegisterEvent("UPDATE_SHAPESHIFT_FORMS")
	UF.classPower["shadowOrbs"]:RegisterEvent("UNIT_DISPLAYPOWER")
	UF.classPower["shadowOrbs"]:RegisterEvent("UNIT_POWER_FREQUENT")
	UF.classPower["shadowOrbs"]:RegisterEvent("PLAYER_LEVEL_UP")
	UF.classPower["shadowOrbs"]:RegisterEvent("PLAYER_TALENT_UPDATE")
	PriestBarFrame:Hide()
	PriestBarFrame:UnregisterAllEvents()
	ORBS:OrbPoints(UF.classPower["shadowOrbs"])
	collectgarbage("collect")
end

function ORBS:Disable()
	UF.classPower["shadowOrbs"]:UnregisterAllEvents()
	UF.classPower["shadowOrbs"]:Hide()
	PriestBarFrame:Show()
	PriestBarFrame:GetScript("OnLoad")(PriestBarFrame)
	PriestBarFrame.spec = 0
	PriestBarFrame_CheckAndShow()
	collectgarbage("collect")
end

function ORBS:OrbPoints(self)
	local sOrbs = UnitPower("player", SPELL_POWER_SHADOW_ORBS)
	if sOrbs > 0 then
		for i = 1, PRIEST_BAR_NUM_ORBS do
			self[i]:SetAlpha(0.1)
		end
		for i = 1, sOrbs do
			self[i]:SetAlpha(1)
		end
	else
		for i = 1, PRIEST_BAR_NUM_ORBS do
			self[i]:SetAlpha(0.1)
		end
	end
end

function ORBS:Lock()
	UF.classPower["shadowOrbs"]:Show()
end

function ORBS:Unlock()
	UF.classPower["shadowOrbs"]:Hide()
end

function ORBS:Reset()
end

function ORBS:ApplySettings()
	UF.classPower["shadowOrbs"]:SetSize(UF.classPower:GetWidth(), UF.classPower:GetHeight())
	local curOrbs = PRIEST_BAR_NUM_ORBS

	for i = 1, curOrbs do
		UF.classPower["shadowOrbs"][i]:SetSize((UF.classPower["shadowOrbs"]:GetWidth() - (curOrbs + 1)) / curOrbs, UF.classPower["shadowOrbs"]:GetHeight() - 2)
		UF.classPower["shadowOrbs"][i]:SetStatusBarTexture(LSM:Fetch("statusbar", SN.db["classResources"].texture))
	end
	ORBS:OrbPoints(UF.classPower["shadowOrbs"])
end
