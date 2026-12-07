------------------------------------------------------------------------------------------
--Mana Bar--------------------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB
local LSM = LibStub("LibSharedMedia-3.0")
local UF = SN:GetModule("unitframe")

local UnitPowerType = UnitPowerType
local UnitPowerMax = UnitPowerMax
local UnitIsConnected = UnitIsConnected
local UnitPower = UnitPower

local function powerTypeUpdate(self)
	if not self then return	end

	local unitFrame = self:GetParent()
	local powerType, powerToken, altR, altG, altB = UnitPowerType(self.unit)
	local prefix = _G[powerToken]
	local info = PowerBarColor[powerToken]
	if info then
		self:SetStatusBarColor(info.r, info.g, info.b)
		self:SetBackdropColor(info.r, info.g, info.b, 0.2)
	else
		-- couldn't find a power token entry...default to indexing by power type or just mana if we don't have that either
		info = PowerBarColor["RAGE"]
		self:SetStatusBarColor(info.r, info.g, info.b)
		self:SetBackdropColor(info.r, info.g, info.b, 0.4)
	end
	self.powerType = powerType
end

local function powerbarUpdate(self, event, ...)
	local unit = ...

	if unit == self.unit then
		-- be sure to update the power type before grabbing the max power!
		powerTypeUpdate(self)

		local maxValue = UnitPowerMax(unit, self.powerType)

		self:SetMinMaxValues(0, maxValue)

		self.disconnected = not UnitIsConnected(unit)
		if ( self.disconnected ) then
			self:SetValue(maxValue)
			self.currValue = maxValue
			if ( not self.lockColor ) then
				self:SetStatusBarColor(0.5, 0.5, 0.5)
			end
		else
			local currValue = UnitPower(unit, self.powerType)
			self:SetValue(currValue)
			self.curVal = currValue

			if self:GetParent().type == "raid" then
				self.value:SetText("")
			else
				self.value:SetText(string.format("%s / %s",  UF:ShortValue(currValue), UF:ShortValue(maxValue)))
			end
		end
	end
end

function UF:UpdateMana(self)
	
	if self.type == "raid" then return end
	powerbarUpdate(self.manabar, nil, self.unit)
end

function UF:CreateManaBar(frame)
	local manabar
	if frame.type == "raid" then return end

	local unit = frame:GetAttribute("unit")
	--Unit Frame Power Bar

	manabar = CreateFrame("StatusBar", frame:GetName().." powerbar", frame)
	
	local width 
	
	if frame.portrait then
		width = SN.db["unitframe"][frame.type].width - (SN.db["unitframe"][frame.type].height + 5)
	else
		width = SN.db["unitframe"][frame.type].width - 2
	end

	manabar:SetSize(width , SN.db["unitframe"][frame.type].powerbar.height)

	manabar:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -1, 1)
	manabar:SetStatusBarTexture(LSM:Fetch("statusbar", SN.db["unitframe"].texture))

	manabar.unit = unit
	manabar.powerType = ""
	manabar.curVal = 0

	if SN.db["unitframe"].frequent then
		manabar:RegisterEvent("UNIT_POWER_FREQUENT")
	else
		manabar:RegisterEvent("UNIT_POWER")
	end
	manabar:RegisterEvent("UNIT_DISPLAYPOWER")
	manabar:RegisterEvent("UNIT_MAXPOWER")
	manabar:RegisterEvent("PLAYER_LEVEL_UP")

	manabar.value = frame.overlayParent:CreateFontString(nil, "OVERLAY")
	manabar.value:SetPoint("RIGHT", manabar)
	manabar.value:SetFont(LSM:Fetch("font", SN.db["unitframe"].font), SN.db["unitframe"].fontsize, "OUTLINE")
	manabar.value:SetJustifyH("CENTER")
	manabar:SetScript("OnEvent", function(self, event, ...)
		local unit = ...
		if unit ~= self.unit then return end

		if event == "UNIT_POWER_FREQUENT" then
			if UnitPower(self.unit, self.powerType) ~= self.curVal then
				powerbarUpdate(self, event, ...)
			end
		else
			powerbarUpdate(self, event, ...)
		end
	end)

	return manabar
end

function UF:UpdateManaBar(frame)
	local width 
	
	if frame.type == "raid" then return end

	if frame.portrait then
		width = SN.db["unitframe"][frame.type].width - (SN.db["unitframe"][frame.type].height + 5)
	else
		width = SN.db["unitframe"][frame.type].width - 2
	end

	frame.manabar:SetSize(width , SN.db["unitframe"][frame.type].powerbar.height)

	frame.manabar:SetStatusBarTexture(LSM:Fetch("statusbar", SN.db["unitframe"].texture))
	frame.manabar.value:SetFont(LSM:Fetch("font", SN.db["unitframe"].font), SN.db["unitframe"].fontsize, "OUTLINE")
end