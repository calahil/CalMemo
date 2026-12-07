------------------------------------------------------------------------------------------
--Group Functions ------------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB
local LSM = LibStub("LibSharedMedia-3.0")
local UF = SN:GetModule("unitframe")

UF.stateMonitor = CreateFrame("Frame", nil, nil, "SecureHandlerBaseTemplate")

local UnitExists = UnitExists
local GetNumGroupMembers = GetNumGroupMembers
local IsInRaid = IsInRaid
local IsInGroup = IsInGroup

--Get Group Type = 0|None, 1|Party, 2|Raid, 3|Instance
function UF:GroupType()
	if GetNumGroupMembers() > 0 then
		if IsInRaid() then
			if IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then
				return 3
			else
				return 2
			end
		elseif IsInGroup() then
			return 1
		end
	else
		return 0
	end
end

SN.Options.args.unitframe.args.partyframe = {
	type = "group",
	name = L["Party Frames"],
	hidden = function() return not SN.db["unitframe"].enable end,
	get = function(info) return SN.db["unitframe"]["party"][info[#info]] end,
	set = function(info, value)
		SN.db["unitframe"]["party"][info[#info]] = value
		UF:GroupUnitUpdate("party")
	end,
	childGroups = "select",
	args = {
		reset = {
			order = 0,
			type = "execute",
			name = L["Reset"],
			func = function()
				if InCombatLockdown() then 
					SN:Print(L["Can not do that while in combat"])
				else
					UF:ResetGroupUnits("party")
				end
			end,
		},
		h1 = {
			order = 2,
			type = "header",
			name = "Dimensions",
		},
		width = {
			type = "range",
			name = L["Width of Party Frames"],
			order = 4,
			min = 50, max = 500, step = 1,
		},
		height = {
			type = "range",
			name = L["Height of Party Frames"],
			order = 5,
			min = 20, max = 100, step = 1,
		},
		yOffset = {
			type = "range",
			name = L["Y Offset of Party Frames"],
			order = 6,
			min = -20, max = 20, step = 1,
		},
	},
}

SN.Options.args.unitframe.args.raidframe = {
	type = "group",
	name = L["Raid Frames"],
	hidden = function() return not SN.db["unitframe"].enable end,
	get = function(info) return SN.db["unitframe"]["raid"][info[#info]] end,
	set = function(info, value)
		SN.db["unitframe"]["raid"][info[#info]] = value
		UF:GroupUnitUpdate("raid")
	end,
	childGroups = "select",
	args = {
		reset = {
			order = 0,
			type = "execute",
			name = L["Reset"],
			func = function()
				if InCombatLockdown() then 
					SN:Print(L["Can not do that while in combat"])
				else
					UF:ResetGroupUnits("raid")
				end
			end,
		},
		h1 = {
			order = 2,
			type = "header",
			name = "Dimensions",
		},
		width = {
			type = "range",
			name = L["Width of Raid Frames"],
			order = 4,
			min = 50, max = 500, step = 1,
		},
		height = {
			type = "range",
			name = L["Height of Raid Frames"],
			order = 5,
			min = 15, max = 100, step = 1,
		},
		yOffset = {
			type = "range",
			name = L["Y Offset of Raid Frames"],
			order = 6,
			min = -20, max = 20, step = 1,
		},
	},
}

function UF:ResetGroupUnits(type)
	SN:CopyTable(SN.db["unitframe"][type], P["unitframe"][type])
	UF:GroupUnitUpdate(type)
end

function UF:GroupUnitUpdate(type)
	UF.groups[type]:SetAttribute("initial-width", SN.db["unitframe"][type].width)
	UF.groups[type]:SetAttribute("initial-height", SN.db["unitframe"][type].height)
	UF.groups[type]:SetAttribute("yOffset", SN.db["unitframe"][type].yOffset)
	
	for i = 1, UF.groups[type]:GetNumChildren() do
		local frame = select(i, UF.groups[type]:GetChildren())
		if frame then
			UF:UpdateGroupUF(frame)
		end
	end
	
	if type == "raid" then
		local width = UF.groups[type]:GetAttribute("initial-width")
		local height = UF.groups[type]:GetAttribute("initial-height")
		
		width = (width * UF.groups[type]:GetAttribute("unitsPerColumn")) + (UF.groups[type]:GetAttribute("unitsPerColumn") * UF.groups[type]:GetAttribute("columnSpacing"))
		height = (height * UF.groups[type]:GetAttribute("maxColumns")) + (UF.groups[type]:GetAttribute("unitsPerColumn") * UF.groups[type]:GetAttribute("yOffset"))

		UF.groups[type].mover:SetSize(width, height)
	else
		local width = UF.groups[type]:GetAttribute("initial-width")
		local height = UF.groups[type]:GetAttribute("initial-height")
		
		height = (height * UF.groups[type]:GetAttribute("unitsPerColumn")) + (UF.groups[type]:GetAttribute("unitsPerColumn") * UF.groups[type]:GetAttribute("yOffset"))

		UF.groups[type].mover:SetSize(width, height)
	end
end

function UF:UpdateGroupUF(frame)
	local parent = UF.groups[frame.type]

	frame:SetSize(parent:GetAttribute("initial-width"), parent:GetAttribute("initial-height"))

	-- The Unit Frame Health Bar
	UF:UpdateHealthBar(frame)
	
	--The Unit Frame Mana Bar
	UF:UpdateManaBar(frame)
	
	--The Unit Frame's Unit Name
	UF:CreateAndUpdateNameAndLevel(frame)
end

local function CreateGroupUnit(frame)
	
	local header = frame:GetParent()

	frame.unit = frame:GetAttribute("unit")
	
	SN:SetTemplate(frame)

	frame.type = header.type
	--The name to display when the frame is being moved
	frame.displayName = frame:GetName()
	frame.db = frame.type
	frame.isUnit = true
	
	frame.overlayParent = CreateFrame("Frame", nil, frame)
	frame.overlayParent:SetFrameStrata("MEDIUM")
	frame.overlayParent:SetFrameLevel(frame:GetFrameLevel() + 10)

	-- The Unit Frame Health Bar
	frame.healthbar = UF:CreateHealthBar(frame)
	
	--The Unit Frame Mana Bar
	frame.manabar = UF:CreateManaBar(frame)
		
	--The Unit Frame's Unit Name
	UF:CreateAndUpdateNameAndLevel(frame)
	
	if frame.type == "raid" or frame.type == "party" or frame.type == "arena" then
		frame:RegisterEvent("PLAYER_ROLES_ASSIGNED", "CreateAndUpdateRoleIcon")
		--frame.rdebuffs = UF:CreateRaidDebuffs(frame)
	end

	local function TTHide(self)
		UnitFrame_OnLeave(self)
	end

	local function TTShow(self)
		local unit = self.unit
		
		if unit and UnitExists(unit) then
			UnitFrame_OnEnter(self)
		else
			TTHide(self)
		end
	end

	frame:SetScript("OnEnter", TTShow)
	frame:SetScript("OnLeave", TTHide)
	
	local timer = 0
	local OnRangeUpdate = function(self, elapsed)
		if not UnitExists(self.unit) then return end
		timer = timer + elapsed
		
		if timer >= .20 then
			local inRange, checkedRange = UnitInRange(self.unit)

			if not inRange and checkedRange then
				self:SetAlpha(0.3)
			else
				self:SetAlpha(1)
			end
			timer = 0
		end
	end
	frame:SetScript("OnUpdate", OnRangeUpdate)
	
	if frame.type == "boss" then
		frame:RegisterEvent("UNIT_TARGETABLE_CHANGED")
		frame:RegisterEvent("INSTANCE_ENCOUNTER_ENGAGE_UNIT")
		frame:SetScript("OnEvent", function(self, event, ...)
			for i = 1, self:GetNumChildren() do
				local frame = select(i, self:GetChildren())
				if UnitExists(frame:GetAttribute("unit")) then
					frame:Show()
				else
					frame:Hide()
				end
			end
		end)
	end
	
	if frame.unit then
		UF.groups[frame.type][frame.unit] = frame
	end
	
	if _G.ClickCastFrames then
		_G.ClickCastFrames[frame] = true
	end

	collectgarbage("collect")
end

local SecureButton_GetModifiedUnit = SecureButton_GetModifiedUnit

local function UpdateAttribute(self, name, value)
	if name ~= "unit" then return end
	if value then
		local unitID = SecureButton_GetModifiedUnit(self)
		UF.groups[self.type][unitID] = self
		self.unit = unitID
		self.healthbar.unit = unitID
		if self.manabar then
			self.manabar.unit = unitID
		end
		UF:UpdateUnit(self)
	else
		for u, uf in pairs(UF.groups[self.type]) do
			if uf == self then
				UF.groups[self.type][u] = nil
			end
		end
	end
end

local function HeaderConfig(header, buttonName)
	local unitframe
	if type(buttonName) == "string" then
		unitframe = _G[buttonName]
	else
		return
	end
	
	unitframe:SetScript("OnAttributeChanged", UpdateAttribute)
	CreateGroupUnit(unitframe)
end

local config = [[
	local header = self:GetParent()
	self:SetWidth(header:GetAttribute("initial-width"))
	self:SetHeight(header:GetAttribute("initial-height"))
	self:SetAttribute("type1", "target")
	self:SetAttribute("toggleForVehicle", true)
	header:CallMethod("initialConfigFunction", self:GetName())
]]

function UF:headerGroupCreate(type)

	local frame = UF.groups[type]
	
	if not frame then
		frame = CreateFrame("Frame", "SNowGroupHeader_"..type, UIParent, "SecureGroupHeaderTemplate")
		frame.initialConfigFunction = HeaderConfig
		frame.type = type
		frame.db = type
		frame.displayName = frame:GetName()
		frame:SetAttribute("initialConfigFunction", config)
		frame:SetAttribute("template", "ClickCastUnitTemplate")
		frame:SetAttribute("templateType", "Button")
		frame:SetWidth(SN.db["unitframe"][type].width)
		frame:SetHeight(SN.db["unitframe"][type].height)
		
		UF.groups[type] = frame
	end
	frame:Hide()
	frame:SetAttribute("groupingOrder", "1,2,3,4,5,6,7,8")
	frame:SetAttribute("sortMethod", "INDEX")
	frame:SetAttribute("groupBy", "GROUP")
	frame:SetAttribute("sortDir", "ASC")
	frame:SetAttribute("startingIndex", 1)
	frame:SetAttribute("initial-width", SN.db["unitframe"][type].width)
	frame:SetAttribute("initial-height", SN.db["unitframe"][type].height)
	frame:SetAttribute("xOffset", SN.db["unitframe"][type].xOffset)
	frame:SetAttribute("yOffset", SN.db["unitframe"][type].yOffset)
	frame:SetAttribute("maxColumns", SN.db["unitframe"][type].maxColumns)
	frame:SetAttribute("unitsPerColumn", SN.db["unitframe"][type].unitsPerColumn)
	
	frame:SetPoint(unpack(SN.db["frames"][type]))

	frame.mover = SN:CreateMover(frame)
	
	if type == "raid" then
		frame:SetAttribute("point", "LEFT")
		frame:SetAttribute("columnAnchorPoint", "TOP")
		frame:SetAttribute("columnSpacing", SN.db["unitframe"][type].columnSpacing)
		frame:SetAttribute("showParty", false)
		frame:SetAttribute("showRaid", true)

		UF.stateMonitor:SetFrameRef("raidHeader", frame)
		RegisterStateDriver(UF.stateMonitor, "raid", "[@raid6, exists] show; hide")

		local width = frame:GetAttribute("initial-width")
		local height = frame:GetAttribute("initial-height")
		
		width = (width * frame:GetAttribute("unitsPerColumn")) + (frame:GetAttribute("unitsPerColumn") * frame:GetAttribute("columnSpacing"))
		height = (height * frame:GetAttribute("maxColumns")) + (frame:GetAttribute("unitsPerColumn") * frame:GetAttribute("yOffset"))

		frame.mover:SetSize(width, height)
	elseif type == "party" then
		frame:SetAttribute("showPlayer", true)
		frame:SetAttribute("point", "TOP")
		frame:SetAttribute("showParty", true)
		frame:SetAttribute("showRaid", false)

		UF.stateMonitor:SetFrameRef("partyHeader", frame)
		RegisterStateDriver(UF.stateMonitor, "party", "[@raid6, noexists] show; hide")

		local width = frame:GetAttribute("initial-width")
		local height = frame:GetAttribute("initial-height")
		
		height = (height * frame:GetAttribute("unitsPerColumn")) + (frame:GetAttribute("unitsPerColumn") * frame:GetAttribute("yOffset"))

		frame.mover:SetSize(width, height)
	elseif type == "boss" then
		UF.stateMonitor:SetFrameRef("bossHeader", frame)
		RegisterStateDriver(UF.stateMonitor, "boss", "[@boss1, exists] show; hide")

		local width = frame:GetAttribute("initial-width")
		local height = frame:GetAttribute("initial-height")
		
		height = (height * frame:GetAttribute("unitsPerColumn")) + (frame:GetAttribute("unitsPerColumn") * frame:GetAttribute("yOffset"))

		frame.mover:SetSize(width, height)
	elseif type == "arena" then
		UF.stateMonitor:SetFrameRef("arenaHeader", frame)
		RegisterStateDriver(UF.stateMonitor, "arena", "[@arena1, exists] show; hide")

		local width = frame:GetAttribute("initial-width")
		local height = frame:GetAttribute("initial-height")
		
		height = (height * frame:GetAttribute("unitsPerColumn")) + (frame:GetAttribute("unitsPerColumn") * frame:GetAttribute("yOffset"))

		frame.mover:SetSize(width, height)
	end

	frame:Show()
	UF:SetupStateMonitor()
end

function UF:SetupStateMonitor()
	UF.stateMonitor:WrapScript(UF.stateMonitor, "OnAttributeChanged", [[
		local partyHeader = self:GetFrameRef("partyHeader")
		local raidHeader = self:GetFrameRef("raidHeader")
		local bossHeader = self:GetFrameRef("bossHeader")
		local arenaHeader = self:GetFrameRef("arenaHeader")

		if partyHeader then
			if self:GetAttribute("state-party") == "show" then
				partyHeader:Show()
			else
				partyHeader:Hide()
			end
		end
		if raidHeader then
			if self:GetAttribute("state-raid") == "show" then
				raidHeader:Show()
			else
				raidHeader:Hide()
			end
		end
		if bossHeader then
			if self:GetAttribute("state-boss") == "show" then
				bossHeader:Show()
			else
				bossHeader:Hide()
			end
		end
		if arenaHeader then
			if self:GetAttribute("state-arena") == "show" then
				arenaHeader:Show()
			else
				arenaHeader:Hide()
			end
		end
	]])
end