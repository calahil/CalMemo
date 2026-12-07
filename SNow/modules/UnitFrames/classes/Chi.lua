------------------------------------------------------------------------------------------
--Monk Chi--------------------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB
local LSM = LibStub("LibSharedMedia-3.0")

if SN.playerClass ~= "MONK" then return end

local UF = SN:GetModule("unitframe")

local MODNAME = "chi"

local CHI = UF:NewModule(MODNAME, "AceEvent-3.0")

local unpack = unpack
local collectgarbage = collectgarbage

local SPELL_POWER_CHI = SPELL_POWER_CHI
local UnitPower = UnitPower
local UnitPowerMax = UnitPowerMax
local maxChi = SN["classMaxResourceBar"]["MONK"]

function CHI:Init()
	local color = SN.media.classResources.MONK
	
	local frame = UF:PowerBubbles(maxChi)
	for i = 1, maxChi do
		frame[i]:SetStatusBarColor(unpack(color[i]))
	end

	frame:SetScript("OnEvent", function(self, event, ...)

		if event == "UNIT_POWER" or event == "UNIT_DISPLAYPOWER" then
			CHI:ChiPoints(self)
		end
	end)
	frame:Hide()

	UF.classPower["chi"] = frame
end

function CHI:Enable()
	UF.classPower["chi"]:Show()
	UF.classPower["chi"]:RegisterEvent("UNIT_POWER")
	UF.classPower["chi"]:RegisterEvent("UNIT_DISPLAYPOWER")
	UF.classPower["chi"]:RegisterEvent("PLAYER_LEVEL_UP")	
	MonkHarmonyBar:Hide()
	MonkHarmonyBar:UnregisterAllEvents()
	CHI:ChiPoints(UF.classPower["chi"])
	collectgarbage("collect")
end

function CHI:Disable()
	UF.classPower["chi"]:UnregisterAllEvents()
	UF.classPower["chi"]:Hide()
	MonkHarmonyBar:Show()
	MonkHarmonyBar:GetScript("OnLoad")(MonkHarmonyBar)
	collectgarbage("collect")
end

function CHI:Lock()
	
	UF.classPower["chi"]:Show()
end

function CHI:Unlock()
	
	UF.classPower["chi"]:Hide()
end

function CHI:Reset()
	
end

function CHI:ApplySettings()
	
	UF.classPower["chi"]:SetSize(UF.classPower:GetWidth(), UF.classPower:GetHeight())
	CHI:ChiPoints(UF.classPower["chi"])
	for i = 1, maxChi do
		UF.classPower["chi"][i]:SetStatusBarTexture(LSM:Fetch("statusbar", SN.db["classResources"].texture))
	end
end

function CHI:ChiPoints(self)
	local light = UnitPower("player", SPELL_POWER_CHI)
	local numPoints = UnitPowerMax("player", SPELL_POWER_CHI)

	for i = 1, numPoints do
		if i <= light then
			self[i]:SetAlpha(1)
		else
			self[i]:SetAlpha(0.1)
		end
		self[i]:SetSize((self:GetWidth() - (numPoints + 1)) / numPoints, self[i]:GetHeight())
		if i == 1 then
			self[i]:SetPoint("LEFT", self, 1, 0)
		else
			self[i]:SetPoint("LEFT", self[(i - 1)], "RIGHT", 1, 0)
		end
		self[i]:Show()
		if numPoints < self.maxbub then
			self[self.maxbub]:Hide()
		end
	end
end