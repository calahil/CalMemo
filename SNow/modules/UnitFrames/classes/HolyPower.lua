------------------------------------------------------------------------------------------
--Holy Power------------------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB

if SN.playerClass ~= "PALADIN" then return end

local LSM = LibStub("LibSharedMedia-3.0")
local UF = SN:GetModule("unitframe")

local MODNAME = "holyPower"
local HOLY = UF:NewModule(MODNAME, "AceEvent-3.0")

local SPELL_POWER_HOLY_POWER = SPELL_POWER_HOLY_POWER
local MAX_HOLY_POWER = 5
local UnitPower = UnitPower

local collectgarbage = collectgarbage
local unpack = unpack

function HOLY:Init()
	local color = SN.media.classResources.PALADIN

	local frame = UF:PowerBubbles(MAX_HOLY_POWER)
	for i = 1, MAX_HOLY_POWER do
		frame[i]:SetStatusBarColor(unpack(color))
	end

	frame:SetScript("OnEvent", function(self, event, ...)

		if event == "UNIT_POWER" then
			local unitID, type = ...
			if unitID == "player" and type == "HOLY_POWER" then
				HOLY:HolyPoints(self)
			end
		end
	end)
	frame:Hide()

	UF.classPower["holyPower"] = frame
end

function HOLY:Enable()
	UF.classPower["holyPower"]:Show()
	UF.classPower["holyPower"]:RegisterEvent("UNIT_POWER")
	PaladinPowerBar:Hide()
	PaladinPowerBar:UnregisterAllEvents()
	HOLY:HolyPoints(UF.classPower["holyPower"])
	collectgarbage("collect")
end

function HOLY:Disable()
	UF.classPower["holyPower"]:UnregisterEvent("UNIT_POWER")
	UF.classPower["holyPower"]:Hide()
	PaladinPowerBar:Show()
	PaladinPowerBar:GetScript("OnLoad")(PaladinPowerBar)
	collectgarbage("collect")
end

function HOLY:Lock()
	UF.classPower["holyPower"]:Show()
end

function HOLY:Unlock()
	UF.classPower["holyPower"]:Hide()
end

function HOLY:Reset()
end

function HOLY:ApplySettings()
	UF.classPower["holyPower"]:SetSize(UF.classPower:GetWidth(), UF.classPower:GetHeight())
	for i = 1, MAX_HOLY_POWER do
		UF.classPower["holyPower"][i]:SetSize((UF.classPower["holyPower"]:GetWidth() - (MAX_HOLY_POWER + 1)) / MAX_HOLY_POWER, UF.classPower["holyPower"]:GetHeight() - 2)
		UF.classPower["holyPower"][i]:SetStatusBarTexture(LSM:Fetch("statusbar", SN.db["classResources"].texture))
	end
end

function HOLY:HolyPoints(self)
	local hpower = UnitPower("player", SPELL_POWER_HOLY_POWER)
	if hpower > 0 then
		for i = 1, MAX_HOLY_POWER do
			self[i]:SetAlpha(0.1)
		end
		for i = 1, hpower do
			self[i]:SetAlpha(1)
		end
	else
		for i = 1, MAX_HOLY_POWER do
			self[i]:SetAlpha(0.1)
		end
	end
end