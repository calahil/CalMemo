------------------------------------------------------------------------------------------
--Death Knight Runes----------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB

if SN.playerClass ~= "DEATHKNIGHT" then return end

local LSM = LibStub("LibSharedMedia-3.0")
local UF = SN:GetModule("unitframe")

local MODNAME = "runes"

local RUNE = UF:NewModule(MODNAME, "AceEvent-3.0")

local runemap = { 1, 2, 5, 6, 3, 4 }
local GetRuneCooldown = GetRuneCooldown
local GetSpecialization = GetSpecialization
local GetRuneType = GetRuneType
local GetTime = GetTime

local collectgarbage = collectgarbage
local unpack = unpack

function RUNE:Init()
	local frame = classpower
	local color = SN.media.classResources.DEATHKNIGHT
	local maxRune = SN["classMaxResourceBar"]["DEATHKNIGHT"]

	local frame = UF:PowerBubbles(maxRune)
	frame.maxRune = maxRune

	frame:SetScript("OnEvent", function(self, event, ...)
		if event == "RUNE_POWER_UPDATE" then
			local rid = ...
			RUNE:UpdateRune(self, event, rid, true)
		elseif event == "RUNE_TYPE_UPDATE" then
			local rid = ...
			RUNE:UpdateType(self, event, rid, true)
		end
	end)
	for i = 1, maxRune do
		frame[i]:SetOrientation(SN.db["classResources"].orientation)
	end
	frame:Hide()

	UF.classPower["runes"] = frame
end

function RUNE:Enable()

	UF.classPower["runes"]:SetScript("OnUpdate", function(self, elapsed)
		if GetSpecialization() == nil and elapsed then return end
		local runes = self:GetParent()
		if runes then
			for i = 1, self.maxRune do
				RUNE:UpdateType(self, nil, i)
			end
		end
		self:SetScript("OnUpdate", nil)
	end)

	for i = 1, UF.classPower["runes"].maxRune do
		UF.classPower["runes"][i]:SetOrientation(SN.db["classResources"].orientation)
	end
		
	UF.classPower["runes"]:Show()
	UF.classPower["runes"]:RegisterEvent("RUNE_TYPE_UPDATE")
	UF.classPower["runes"]:RegisterEvent("RUNE_POWER_UPDATE")
	RuneFrame:Hide()
	RuneFrame:UnregisterAllEvents()
	collectgarbage("collect")
end

function RUNE:Disable()

	UF.classPower["runes"]:UnregisterAllEvents()
	UF.classPower["runes"]:SetScript("OnUpdate", nil)
	UF.classPower["runes"]:Hide()
	RuneFrame:Show()
	RuneFrame:GetScript("OnLoad")(RuneFrame)
	for i = 1, SN["classMaxResourceBar"]["DEATHKNIGHT"] do
		local runeButton = _G["RuneButtonIndividual"..i]
		if runeButton then
			RuneButton_Update(runeButton, i, true)
		end
	end
	collectgarbage("collect")
end

function RUNE:Lock()
	UF.classPower["runes"]:Show()
end

function RUNE:Unlock()
	UF.classPower["runes"]:Hide()
end

function RUNE:Reset()
end

function RUNE:ApplySettings()
	local maxRune = classpower.runes.maxRune
	UF.classPower["runes"]:SetSize(UF.classPower:GetWidth(), UF.classPower:GetHeight())
	for i = 1, maxRune do
		UF.classPower["runes"][i]:SetSize((UF.classPower["runes"]:GetWidth() - (maxRune + 1)) / 6, UF.classPower["runes"]:GetHeight() - 2)
		UF.classPower["runes"][i]:SetOrientation(SN.db["classResources"].orientation)
		UF.classPower["runes"][i]:SetStatusBarTexture(LSM:Fetch("statusbar", SN.db["classResources"].texture))
	end
end

function RUNE:UpdateType(self, event, rid)
	local runeColors = SN.media.classResources.DEATHKNIGHT
	local rune = self[runemap[rid]]
	if not GetRuneType(rid) and not alt then return end
	local colors = runeColors[GetRuneType(rid) or alt]

	rune:SetStatusBarColor(unpack(colors))
end

function Update(self, event)
	for i = 1, self.maxRune do
		RUNE:UpdateRune(self, event, i)
	end
end

function UpdateAllRuneTypes(self, elapsed)
	if GetSpecialization() == nil and elapsed then return end
	local runes = self:GetParent()
	if runes then
		for i = 1, self.maxRune do
			RUNE:UpdateType(runes, nil, i)
		end
	end
	self:SetScript("OnUpdate", nil)
end

function RUNE:UpdateRune(self, event, rid)
	local rune = self[runemap[rid]]
	if rune then
		local start, duration, runeReady = GetRuneCooldown(rid)
		if runeReady then
			rune:SetMinMaxValues(0, 1)
			rune:SetValue(1)
			rune:SetAlpha(1)
			rune:SetScript("OnUpdate", nil)
		else
			rune.duration = GetTime() - start
			rune.max = duration
			rune:SetMinMaxValues(1, duration)
			rune:SetAlpha(0.45)
			rune:SetScript("OnUpdate", function(self, elapsed)
				local duration = self.duration + elapsed
				if duration >= self.max then
					return self:SetScript("OnUpdate", nil)
				else
					self.duration = duration
					return self:SetValue(duration)
				end
			end)
		end
	end
end