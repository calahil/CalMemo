------------------------------------------------------------------------------------------
--Combo Point-----------------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB

local MODNAME = "combo"

local UF
local COMBO

if SN.playerClass == "ROGUE" or SN.playerClass == "DRUID" then
	UF = SN:GetModule("unitframe")
	COMBO = UF:NewModule(MODNAME, "AceEvent-3.0")
else
	return
end
local LSM = LibStub("LibSharedMedia-3.0")

local GetShapeshiftFormID = GetShapeshiftFormID
local GetComboPoints = GetComboPoints
local MAX_COMBO_POINTS = MAX_COMBO_POINTS
local CAT_FORM = CAT_FORM

local unpack = unpack
local collectgarbage = collectgarbage

function COMBO:ShowCombo()
	local showBar
	local form = GetShapeshiftFormID()
	if form == CAT_FORM  then
		UF.classPower["combo"]:Show()
	else
		UF.classPower["combo"]:Hide()
	end
end

function COMBO:ComboPoints(self)
	local cpoints = GetComboPoints("player", "target")
	if cpoints > 0 then
		for i = 1, cpoints do
			self[i]:SetAlpha(1)
		end
	else
		for i = 1, MAX_COMBO_POINTS do
			self[i]:SetAlpha(0.1)
		end
	end
end

function COMBO:Init()
	local color = SN.media.classResources.ROGUE

	local frame = UF:PowerBubbles(MAX_COMBO_POINTS)
	for i = 1, MAX_COMBO_POINTS do
		frame[i]:SetStatusBarColor(unpack(color[i]))
	end
	frame:SetScript("OnEvent", function(self, event, ...)
		if event == "UNIT_COMBO_POINTS" then
			COMBO:ComboPoints(self)
		elseif event == "PLAYER_TARGET_CHANGED" then
			COMBO:ComboPoints(self)
		end

		if event == "UPDATE_SHAPESHIFT_FORM" then
			if SN.playerClass == "DRUID" then
				COMBO:ShowCombo()
			end
		end
	end)
	frame:Hide()

	UF.classPower["combo"] = frame
end

function COMBO:Enable()
	local form = GetShapeshiftFormID()
	if SN.playerClass == "DRUID" then
		COMBO:ShowCombo()
	else
		UF.classPower["combo"]:Show()
	end
	UF.classPower["combo"]:RegisterEvent("UNIT_COMBO_POINTS")
	UF.classPower["combo"]:RegisterEvent("PLAYER_TARGET_CHANGED")
	UF.classPower["combo"]:RegisterEvent("UPDATE_SHAPESHIFT_FORM")
	COMBO:ComboPoints(UF.classPower["combo"])
	ComboFrame:Hide()
	ComboFrame:UnregisterAllEvents()
	collectgarbage("collect")
end

function COMBO:Disable()
	UF.classPower["combo"]:UnregisterEvent("UNIT_COMBO_POINTS")
	UF.classPower["combo"]:UnregisterEvent("PLAYER_TARGET_CHANGED")
	UF.classPower["combo"]:Hide()
	ComboFrame:Show()
	ComboFrame:GetScript("OnLoad")(ComboFrame)
	collectgarbage("collect")
end

function COMBO:Lock()
	UF.classPower["combo"]:Show()
end

function COMBO:Unlock()
	UF.classPower["combo"]:Hide()
end

function COMBO:Reset()
end

function COMBO:ApplySettings()
	UF.classPower["combo"]:SetSize(UF.classPower:GetWidth(), UF.classPower:GetHeight())
	for i = 1, MAX_COMBO_POINTS do
		UF.classPower["combo"][i]:SetSize((UF.classPower["combo"]:GetWidth() - (MAX_COMBO_POINTS + 1)) / MAX_COMBO_POINTS, UF.classPower["combo"]:GetHeight() - 2)
		UF.classPower["combo"][i]:SetStatusBarTexture(LSM:Fetch("statusbar", SN.db["classResources"].texture))
	end
end