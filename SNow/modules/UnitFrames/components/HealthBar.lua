------------------------------------------------------------------------------------------
--Health Bar------------------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB
local LSM = LibStub("LibSharedMedia-3.0")
local UF = SN:GetModule("unitframe")

local UnitIsDeadOrGhost = UnitIsDeadOrGhost
local UnitIsConnected = UnitIsConnected
local UnitIsPlayer = UnitIsPlayer
local UnitIsEnemy = UnitIsEnemy
local UnitHealth = UnitHealth
local UnitHealthMax = UnitHealthMax

local function healthbarUpdate(self, event, ...)
	local unit = ...

	if unit == self.unit then
		local color = RAID_CLASS_COLORS[select(2, UnitClass(unit))]
		local enemy = RED_FONT_COLOR
		local friend = GREEN_FONT_COLOR
		if color then
			if UnitIsPlayer(self.unit) then
				self:SetStatusBarColor(color.r, color.g, color.b)
				self:SetBackdropColor(color.r, color.g, color.b, 0.2)
			else			
				if UnitIsEnemy(self.unit, "player") then
					self:SetStatusBarColor(enemy.r, enemy.g, enemy.b)
					self:SetBackdropColor(enemy.r, enemy.g, enemy.b, 0.2)
				else
					self:SetStatusBarColor(friend.r, friend.g, friend.b)
					self:SetBackdropColor(friend.r, friend.g, friend.b, 0.2)
				end
			end
		end
		local maxValue = UnitHealthMax(self.unit)
		local incHeal = UnitGetIncomingHeals(self.unit) or 0

		self:SetMinMaxValues(0, maxValue)
		self.inc:SetMinMaxValues(0, maxValue)

		self.disconnected = not UnitIsConnected(unit)
		if self.disconnected then
			self:SetValue(maxValue)
			self.currValue = maxValue
		else
			local currValue = UnitHealth(unit)
			self:SetValue(currValue)
			self.curVal = currValue
			
			if incHeal > 0 then
				local maxValue = select(2, self:GetMinMaxValues())
				
				local xoffset = self:GetValue() * (self:GetWidth() / maxValue)

				if incHeal + self:GetValue() > maxValue then
					incHeal = maxValue - self:GetValue()
				end

				self.inc:SetValue(incHeal)

				self.inc:ClearAllPoints()
				self.inc:SetPoint("LEFT", self, "LEFT", xoffset, 0)
				self.inc:Show()
			else
				self.inc:Hide()
			end

			if UnitIsDeadOrGhost(self.unit) then
				self.value:SetText("Dead")
			else
				if self:GetParent().type == "raid" then
					self.value:SetText("")
				else
					self.value:SetText(string.format("%s / %s",  UF:ShortValue(currValue), UF:ShortValue(maxValue)))
				end
			end
		end
	end
end

function UF:UpdateHealth(self)
	healthbarUpdate(self.healthbar, nil, self.unit)
end

function UF:CreateHealthBar(frame)
	local health
	local unit = frame:GetAttribute("unit")

	--Unit Frame Health Bar
	health = CreateFrame("StatusBar", frame:GetName().."healthbar", frame)
	
	local height
	local width 
	
	if frame.type == "raid" then
		height = SN.db["unitframe"][frame.type].height - 2
	else
		height = (SN.db["unitframe"][frame.type].height - SN.db["unitframe"][frame.type].powerbar.height) - 3
	end

	if frame.portrait then
		width = SN.db["unitframe"][frame.type].width - (SN.db["unitframe"][frame.type].height + 5)
	else
		width = SN.db["unitframe"][frame.type].width - 2
	end
	
	health:SetSize(width , height)

	health:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -1, -1)
	health:SetStatusBarTexture(LSM:Fetch("statusbar", SN.db["unitframe"].texture))
	health.unit = unit
	health.curVal = 0
	
	--Incoming Heal Bar
	health.inc = CreateFrame("StatusBar", health:GetName().."_inc Heal", health)
	health.inc:SetSize(health:GetSize())
	health.inc:SetStatusBarTexture(LSM:Fetch("statusbar", SN.db["unitframe"].texture))
	health.inc:SetStatusBarColor(0.93, 0.75, 0.09)
	health.inc:SetAlpha(0.6)
	health.inc:Hide()

	if SN.db["unitframe"].frequent then
		health:RegisterEvent("UNIT_HEALTH_FREQUENT")
	else
		health:RegisterEvent("UNIT_HEALTH")
	end
	health:RegisterEvent("UNIT_MAXHEALTH")
	health:RegisterEvent("UNIT_HEAL_PREDICTION")


	health.value = frame.overlayParent:CreateFontString(nil, "OVERLAY")
	health.value:SetPoint("TOPRIGHT", health, -5, -2)
	health.value:SetFont(LSM:Fetch("font", SN.db["unitframe"].font), SN.db["unitframe"].fontsize, "OUTLINE")
	health.value:SetJustifyH("CENTER")
	health:SetScript("OnEvent", function(self, event, ...)
		local unit = ...
		if unit ~= self.unit then return end
		if event == "UNIT_HEALTH_FREQUENT" then
			if UnitHealth(self.unit) ~= self.curVal then
				healthbarUpdate(self, event, ...)
			end
		else
			healthbarUpdate(self, event, ...)
		end
	end)
	return health
end

function UF:UpdateHealthBar(frame)
	local height = (SN.db["unitframe"][frame.type].height - SN.db["unitframe"][frame.type].powerbar.height) - 3
	local width 
	
	if frame.portrait then
		width = SN.db["unitframe"][frame.type].width - (SN.db["unitframe"][frame.type].height + 5)
	else
		width = SN.db["unitframe"][frame.type].width - 2
	end

	frame.healthbar:SetSize(width , height)
	frame.healthbar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -1, -1)
	frame.healthbar:SetStatusBarTexture(LSM:Fetch("statusbar", SN.db["unitframe"].texture))
	frame.healthbar.value:SetFont(LSM:Fetch("font", SN.db["unitframe"].font), SN.db["unitframe"].fontsize, "OUTLINE")
	frame.healthbar.value:SetPoint("TOPRIGHT", frame.healthbar, -5, -2)
end