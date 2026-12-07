------------------------------------------------------------------------------------------
--Setup the Class Power-------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB

local LSM = LibStub("LibSharedMedia-3.0")
local UF = SN:GetModule("unitframe")

local UnitHasVehicleUI = UnitHasVehicleUI
local unpack = unpack

function UF:EnableCP(frame)
	if SN.playerClass == "HUNTER" or SN.playerClass == "SHAMAN" or SN.playerClass == "WARRIOR" or SN.playerClass == "MAGE" then return end
	
	UF.classPower = {}

	UF.classPower = CreateFrame("Frame", nil, frame)
	UF.classPower:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 0, 0)
	UF.classPower:SetSize(frame:GetWidth(), 15)
	
	for name, module in UF:IterateModules() do
		module:Init()
	end

	UF.classPower:SetScript("OnEvent", function(self, event, ...)
		if event == "PLAYER_ENTERING_WORLD" then
			self:Show()
			self:RegisterEvent("UNIT_DISPLAYPOWER")
			self:RegisterUnitEvent("UNIT_ENTERED_VEHICLE", "player")
			self:RegisterUnitEvent("UNIT_EXITED_VEHICLE", "player")

			for name, module in UF:IterateModules() do
				module:Enable()
			end

			self:UnregisterEvent("PLAYER_ENTERING_WORLD")
		end
		if UnitHasVehicleUI("player") then
			self:Hide()
		else
			self:Show()
		end
	end)
		
	UF.classPower:RegisterEvent("PLAYER_ENTERING_WORLD")
	
end

function UF:PowerBubbles(maxbub)

	local frame = CreateFrame("Frame", nil, UF.classPower)

	frame:SetSize(UF.classPower:GetWidth(), UF.classPower:GetHeight())
	frame:SetPoint("CENTER", UF.classPower)
	frame.maxbub = maxbub
	SN:SetTemplate(frame, "Default")

	for i = 1, maxbub do
		frame[i] = CreateFrame("StatusBar", nil, frame)
		
		frame[i]:SetSize((frame:GetWidth() - (maxbub + 1)) / maxbub, frame:GetHeight() - 2)
		if i == 1 then
			frame[i]:SetPoint("TOPLEFT", frame, 1, -1)
		else
			frame[i]:SetPoint("TOPLEFT", frame[(i - 1)], "TOPRIGHT", 1, 0)
		end
		
		frame[i]:SetStatusBarTexture(LSM:Fetch("statusbar", SN.db["classResources"].texture))
		frame[i]:GetStatusBarTexture():SetHorizTile(false)
		frame[i]:SetMinMaxValues(0, 1)
		frame[i]:SetValue(1)
	end
	return frame
end

function UF:UpdateClassPower(frame)
	if UF.classPower then
		UF.classPower:SetSize(frame:GetWidth(), 15)
	
		for name, module in UF:IterateModules() do
			module:ApplySettings()
		end
	end
end