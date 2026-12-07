------------------------------------------------------------------------------------------
--Druid Eclipse Bar-----------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB

if SN.playerClass ~= "DRUID" then return end

local LSM = LibStub("LibSharedMedia-3.0")
local UF = SN:GetModule("unitframe")

local MODNAME = "eclipse"

local ECLIPSE = UF:NewModule(MODNAME, "AceEvent-3.0")

local ECLIPSE_BAR_SOLAR_BUFF_ID = ECLIPSE_BAR_SOLAR_BUFF_ID
local ECLIPSE_BAR_LUNAR_BUFF_ID = ECLIPSE_BAR_LUNAR_BUFF_ID
local SPELL_POWER_ECLIPSE = SPELL_POWER_ECLIPSE
local MOONKIN_FORM = MOONKIN_FORM

local UnitPower = UnitPower
local UnitPowerMax = UnitPowerMax
local UnitAura = UnitAura
local GetShapeshiftFormID = GetShapeshiftFormID
local GetSpecialization = GetSpecialization
local GetEclipseDirection = GetEclipseDirection

local collectgarbage = collectgarbage
local unpack = unpack

function ECLIPSE:Init()
	local color = SN.media.classResources.DRUID

	local power = UnitPower("player", SPELL_POWER_ECLIPSE)
	local maxPower = UnitPowerMax("player", SPELL_POWER_ECLIPSE)
	
	local frame = CreateFrame("Frame", nil, UF.classPower)
	
	frame:SetSize(UF.classPower:GetWidth(), UF.classPower:GetHeight())
	frame:SetPoint("CENTER", UF.classPower, "CENTER", 0, 0)
	frame:SetScript("OnEvent", function(self, event, ...)
		ECLIPSE:EclipseUpdate(self, event, ...)
	end)
		
	frame[1] = CreateFrame("StatusBar", nil, frame)
	frame[2] = CreateFrame("StatusBar", nil, frame)
	
	frame[2]:SetSize(frame:GetWidth() - 2, frame:GetHeight() - 2)
	frame[2]:SetPoint("LEFT", frame, 1, 0)
	frame[2]:SetStatusBarTexture(LSM:Fetch("statusbar", SN.db["classResources"].texture))
	frame[2]:GetStatusBarTexture():SetHorizTile(false)
	frame[2]:SetAlpha(1)
	frame[2]:SetMinMaxValues(-maxPower, maxPower)
	frame[2]:SetValue(power)
	frame[2]:SetStatusBarColor(unpack(color[1]))

	frame[1]:SetSize(frame:GetWidth() - 2, frame:GetHeight() - 2)
	frame[1]:SetPoint("LEFT", frame[2]:GetStatusBarTexture(), "RIGHT")
	frame[1]:SetStatusBarTexture(LSM:Fetch("statusbar", SN.db["classResources"].texture))
	frame[1]:GetStatusBarTexture():SetHorizTile(false)
	frame[1]:SetAlpha(1)
	frame[1]:SetMinMaxValues(-maxPower, maxPower)
	frame[1]:SetValue(power * -1)
	frame[1]:SetStatusBarColor(unpack(color[2]))
	
	frame.value = frame[2]:CreateFontString(nil, 'OVERLAY')
	frame.value:SetFont(SN.media.media.font, 18, "OUTLINE")
	frame.value:SetPoint("CENTER", frame[2]:GetStatusBarTexture(), "RIGHT")
	
	local direction = GetEclipseDirection()
	if direction == "sun" then
		frame.value:SetText("   >")
		frame.value:SetTextColor(.2,.2,1,1)
	elseif direction == "moon" then
		frame.value:SetText("<   ")
		frame.value:SetTextColor(1,1,.3, 1)
	else
		frame.value:SetText("")
	end
	frame:SetBackdrop({
		bgFile = SN.media.media.blankTex, 
		edgeFile = SN.media.media.blankTex, 
		tile = false, tileSize = 0, edgeSize = 2, 
		insets = { left = 2, right = 2, top = 2, bottom = 2 }
		})
	frame:SetBackdropColor(0.1, 0.1, 0.1, 0.3)
	frame:SetBackdropBorderColor(0.1, 0.1, 0.1, 1)

	frame:Hide()

	UF.classPower["eclipse"] = frame
end

function ECLIPSE:Enable()
	UF.classPower["eclipse"]:RegisterEvent("ECLIPSE_DIRECTION_CHANGE")
	UF.classPower["eclipse"]:RegisterEvent("PLAYER_TALENT_UPDATE")
	UF.classPower["eclipse"]:RegisterEvent("UNIT_AURA")
	UF.classPower["eclipse"]:RegisterEvent("UNIT_POWER")
	UF.classPower["eclipse"]:RegisterEvent("UPDATE_SHAPESHIFT_FORM")
	ECLIPSE:ShowEclipse()
	EclipseBarFrame:Hide()
	EclipseBarFrame:UnregisterAllEvents()
	collectgarbage("collect")
end

function ECLIPSE:Disable()
	UF.classPower["eclipse"]:UnregisterEvent("ECLIPSE_DIRECTION_CHANGE")
	UF.classPower["eclipse"]:UnregisterEvent("UNIT_AURA")
	UF.classPower["eclipse"]:UnregisterEvent("UNIT_POWER")
	UF.classPower["eclipse"]:Hide()
	EclipseBarFrame:Show()
	EclipseBarFrame:GetScript("OnLoad")(EclipseBarFrame)
	collectgarbage("collect")
end

function ECLIPSE:EclipseUpdate(self, event, ...)
	
	if event == "ECLIPSE_DIRECTION_CHANGE" then
		local direction = GetEclipseDirection()
		if direction == "sun" then
			self.value:SetText("   >")
			self.value:SetTextColor(.2,.2,1,1)
		elseif direction == "moon" then
			self.value:SetText("<   ")
			self.value:SetTextColor(1,1,.3, 1)
		else
			self.value:SetText("")
		end
	end

	if event == "UNIT_POWER" then
	
		local power = UnitPower('player', SPELL_POWER_ECLIPSE)
		local maxPower = UnitPowerMax('player', SPELL_POWER_ECLIPSE)
		
		self[2]:SetMinMaxValues(-maxPower, maxPower)
		self[2]:SetValue(power)

		self[1]:SetMinMaxValues(-maxPower, maxPower)
		self[1]:SetValue(power * -1)
	end

	if event == "UNIT_AURA" then
		local i = 1
		local hasSolarEclipse, hasLunarEclipse
		repeat
			local _, _, _, _, _, _, _, _, _, _, spellID = UnitAura("player", i, 'HELPFUL')

			if(spellID == ECLIPSE_BAR_SOLAR_BUFF_ID) then
				hasSolarEclipse = true
			elseif(spellID == ECLIPSE_BAR_LUNAR_BUFF_ID) then
				hasLunarEclipse = true
			end

			i = i + 1
		until not spellID
	end

	if event == "UPDATE_SHAPESHIFT_FORM" or "PLAYER_TALENT_UPDATE" then
		ECLIPSE:ShowEclipse()
	end
	
end

function ECLIPSE:ShowEclipse()
	local showBar
	local form = GetShapeshiftFormID()
	if form == MOONKIN_FORM or not form then
		if GetSpecialization() == 1 then
			showBar = true
		else
			showBar = false
		end
	else
		showBar = false
	end

	if showBar then
		UF.classPower["eclipse"]:Show()
		local power = UnitPower('player', SPELL_POWER_ECLIPSE)
		local maxPower = UnitPowerMax('player', SPELL_POWER_ECLIPSE)
		
		UF.classPower["eclipse"][2]:SetMinMaxValues(-maxPower, maxPower)
		UF.classPower["eclipse"][2]:SetValue(power)

		UF.classPower["eclipse"][1]:SetMinMaxValues(-maxPower, maxPower)
		UF.classPower["eclipse"][1]:SetValue(power * -1)
		local direction = GetEclipseDirection()
		if direction == "sun" then
			UF.classPower["eclipse"].value:SetText("   >")
			UF.classPower["eclipse"].value:SetTextColor(.2,.2,1,1)
		elseif direction == "moon" then
			UF.classPower["eclipse"].value:SetText("<   ")
			UF.classPower["eclipse"].value:SetTextColor(1,1,.3, 1)
		else
			UF.classPower["eclipse"].value:SetText("")
		end
	else
		UF.classPower["eclipse"]:Hide()
	end
end

function ECLIPSE:Lock()
	UF.classPower["eclipse"]:Show()
end

function ECLIPSE:Unlock()
	UF.classPower["eclipse"]:Hide()
end

function ECLIPSE:Reset()

end

function ECLIPSE:ApplySettings()
	UF.classPower["eclipse"]:SetSize(UF.classPower:GetWidth(), UF.classPower:GetHeight())
	UF.classPower["eclipse"][1]:SetStatusBarTexture(LSM:Fetch("statusbar", SN.db["classResources"].texture))
	UF.classPower["eclipse"][1]:SetSize(UF.classPower["eclipse"]:GetWidth() - 2, UF.classPower["eclipse"]:GetHeight() - 2)
	UF.classPower["eclipse"][2]:SetStatusBarTexture(LSM:Fetch("statusbar", SN.db["classResources"].texture))
	UF.classPower["eclipse"][2]:SetSize(UF.classPower["eclipse"]:GetWidth() - 2, UF.classPower["eclipse"]:GetHeight() - 2)
end