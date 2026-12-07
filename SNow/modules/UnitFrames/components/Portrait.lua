------------------------------------------------------------------------------------------
--Portrait--------------------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB
local LSM = LibStub("LibSharedMedia-3.0")
local UF = SN:GetModule("unitframe")

local UnitIsVisible = UnitIsVisible
local SetPortraitTexture = SetPortraitTexture

function UF:CreatePortrait(frame)
	local portrait
	local unit = frame:GetAttribute("unit")

	portrait = CreateFrame("Frame", frame:GetName().." Portrait", frame)
	portrait:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -1)
	local xOffset = SN.db["unitframe"][frame.type].width - SN.db["unitframe"][frame.type].height - 3
	portrait:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT",  -xOffset, 1)

	portrait.image = portrait:CreateTexture(nil, "ARTWORK")
	portrait.image:SetTexCoord(0.1, 0.8, 0.1, 0.8)

	portrait.image:SetPoint("TOPLEFT", portrait, "TOPLEFT", 1, -1)
	portrait.image:SetPoint("BOTTOMRIGHT", portrait, "BOTTOMRIGHT", -1, 2)
	SetPortraitTexture(portrait.image, unit)

	portrait.model = CreateFrame("PlayerModel", frame:GetName().."_Model", portrait)
	portrait.model:SetPoint("TOPLEFT", portrait, "TOPLEFT", 1, -1)
	portrait.model:SetPoint("BOTTOMRIGHT", portrait, "BOTTOMRIGHT", -1, 1)
	portrait.model:SetUnit(unit)
	portrait.model:SetPortraitZoom(1)

	portrait.unit = unit
	
	portrait:RegisterEvent("UNIT_PORTRAIT_UPDATE")
	portrait:RegisterEvent("UNIT_MODEL_CHANGED")
	portrait:RegisterEvent("PLAYER_TARGET_CHANGED")

	portrait:SetScript("OnEvent", function(self, event, ...)
		local unitID = ...

		if unitID ~= self.unit then return end

		if UnitIsVisible(unitID) then
			self.image:Hide()
			self.model:Show()
			self.model:ClearModel()
			self.model:SetUnit(self.unit)
			self.model:SetPortraitZoom(1)
		else
			self.image:Show()
			self.model:Hide()
			SetPortraitTexture(self.image, self.unit)
		end

		SetPortraitTexture(self.image, self.unit)
	end)

	return portrait
end

function UF:UpdatePortrait(frame)
	frame.portrait:ClearAllPoints()
	frame.portrait.image:ClearAllPoints()
	frame.portrait.model:ClearAllPoints()

	frame.portrait:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -1)
	local xOffset = SN.db["unitframe"][frame.type].width - SN.db["unitframe"][frame.type].height - 3
	frame.portrait:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT",  -xOffset, 1)

	frame.portrait.image:SetPoint("TOPLEFT", frame.portrait, "TOPLEFT", 1, -1)
	frame.portrait.image:SetPoint("BOTTOMRIGHT", frame.portrait, "BOTTOMRIGHT", -1, 2)

	frame.portrait.model:SetPoint("TOPLEFT", frame.portrait, "TOPLEFT", 1, -1)
	frame.portrait.model:SetPoint("BOTTOMRIGHT", frame.portrait, "BOTTOMRIGHT", -1, 1)
end
