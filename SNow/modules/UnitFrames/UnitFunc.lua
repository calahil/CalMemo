------------------------------------------------------------------------------------------
--UnitFrame Functions---------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB
local LSM = LibStub("LibSharedMedia-3.0")
local UF = SN:GetModule("unitframe")

function UF:ShortValue(value)
	if value >= 1e6 then
		return ("%.1fm"):format(value / 1e6):gsub("%.?0+([km])$", "%1")
	elseif value >= 1e3 or value <= -1e3 then
		return ("%.1fk"):format(value / 1e3):gsub("%.?0+([km])$", "%1")
	else
		return value
	end
end

local function utf8sub(str, start, numChars)
	local currentIndex = start
	while numChars > 0 and currentIndex <= #str do
		local char = string.byte(str, currentIndex)
		if char >= 240 then
			currentIndex = currentIndex + 4
		elseif char >= 225 then
			currentIndex = currentIndex + 3
		elseif char >= 192 then
			currentIndex = currentIndex + 2
		else
			currentIndex = currentIndex + 1
		end
		numChars = numChars - 1
	end
	return str:sub(start, currentIndex - 1)
end

local function RefreshUnitNameAndLevel(self)
	local unitLevel = UnitLevel(self.unit)
	
	if unitLevel == -1 then
		unitLevel = "??"
	end

	if UnitIsPlayer(self.unit) then
		self.level:SetText(unitLevel)
	else
		if UnitIsEnemy(self.unit, "player") then
			local class = UnitClassification(self.unit)

			if class == "worldboss" then
				self.level:SetText(unitLevel.." Boss")
			elseif class == "rareelite" or class == "rare" then
				self.level:SetText(unitLevel.." Rare")
			elseif class == "elite" then
				self.level:SetText(unitLevel.." Elite")
			end
		else
			self.level:SetText(unitLevel)
		end
	end

	local name = UnitName(self.unit) or "Unknown"

	local substring
	local widthMod

	if self.type == "raid" or self.type == "party" then
		widthMod = self.roleicon:GetWidth()
	else
		widthMod = 24
	end

	for length = #name, 1, -1 do
		substring = utf8sub(name, 1, length)
		self.name:SetText(substring)
		if self.name:GetStringWidth() <= (SN.db["unitframe"][self.type].width - widthMod) then
			return
		end
	end
end

function UF:UpdateUnit(self)
	UF:UpdateMana(self)
	UF:UpdateHealth(self)
	if self.portrait then
		if UnitIsVisible(self.portrait.unit) then
			self.portrait.image:Hide()
			self.portrait.model:Show()
			self.portrait.model:ClearModel()
			self.portrait.model:SetUnit(self.unit)
			self.portrait.model:SetPortraitZoom(1)
		else
			self.portrait.image:Show()
			self.portrait.model:Hide()
			SetPortraitTexture(self.portrait.image, self.unit)
		end
	end
	if self.type == "raid" or self.type == "party" then
		UF:CreateAndUpdateRoleIcon(self)
	end
	if self.subEvent then
		if UnitExists(self.unit) then
			UF:TurnOnRaidDebuffs(self)
		else
			UF:TurnOffRaidDebuffs(self)
		end
	end
	RefreshUnitNameAndLevel(self)
end

function UF:CreateAndUpdateRoleIcon(self)
	if not self.roleicon then
		local roleicon = self.overlayParent:CreateTexture(self:GetName().."RoleIcon", "OVERLAY")
		roleicon:SetTexture[[Interface\LFGFrame\UI-LFG-ICON-PORTRAITROLES]]
		roleicon:SetSize(18, 18)
		roleicon:SetPoint("BOTTOMRIGHT", self.healthbar, 0, 0)
		self.roleicon = roleicon
	end

	local role = UnitGroupRolesAssigned(self.unit)

	if role == "TANK" or role == "HEALER" or role == "DAMAGER" then
		self.roleicon:SetTexCoord(GetTexCoordsForRoleSmallCircle(role))
		self.roleicon:Show()
	else
		self.roleicon:Hide()
	end
end

function UF:CreateAndUpdateNameAndLevel(self)
	if not self.name then
		local name = self.overlayParent:CreateFontString(self:GetName().."Name", "OVERLAY")
		self.name = name
	end
	self.name:SetPoint("BOTTOMLEFT", self.healthbar, 5, 2)
	self.name:SetFont(LSM:Fetch("font", SN.db["unitframe"].font), SN.db["unitframe"].fontsize, "OUTLINE")
	self.name:SetJustifyH("CENTER")
	
	if not self.level then
		local level = self.overlayParent:CreateFontString(self:GetName().."Level", "OVERLAY")
		self.level = level
	end
	self.level:SetPoint("TOPLEFT", self.healthbar, 5, -2)
	self.level:SetFont(LSM:Fetch("font", SN.db["unitframe"].font), SN.db["unitframe"].fontsize, "OUTLINE")
	self.level:SetJustifyH("CENTER")
end

function UF:CreateCombatIcon(self)
	local combat = self.overlayParent:CreateTexture(self:GetName().."CombatIcon", "OVERLAY")
	combat:SetTexture[[Interface\CharacterFrame\UI-StateIcon]]
	combat:SetTexCoord(.5, 1, 0, .49)
	combat:SetSize(24, 24)
	combat:SetPoint("CENTER", self.healthbar, 0, 0)
	combat:Hide()

	return combat
end

function UF:CreateRestIcon(self)
	local resting = self.overlayParent:CreateTexture(self:GetName().."RestIcon", "OVERLAY")
	resting:SetTexture[[Interface\CharacterFrame\UI-StateIcon]]
	resting:SetTexCoord(0, .5, 0, .421875)
	resting:SetSize(22, 22)
	resting:SetPoint("BOTTOMLEFT", self, "TOPLEFT", -22, -22)
	resting:Hide()

	return resting
end

function UF:CreateReadyCheckIcon(self)
	local readycheck = self.overlayParent:CreateTexture(self:GetName().."ReadyCheckIcon", "OVERLAY")
	readycheck:SetSize(24, 24)
	readycheck:Point("CENTER", self.healthbar, 0, 0)
	
	return readycheck
end