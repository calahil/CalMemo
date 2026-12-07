------------------------------------------------------------------------------------------
--UnitFrame Setup-------------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB
local LSM = LibStub("LibSharedMedia-3.0")
local MODNAME = "unitframe"
local UF = SN:NewModule(MODNAME, "AceEvent-3.0", "AceHook-3.0")

UF.dropdown = {
	player = "PlayerFrame", target = "TargetFrame", pet = "PetFrame", focus = "FocusFrame", targettarget = "TargetFrame",
	party1 = "PartyMemberFrame1", party2 = "PartyMemberFrame2", party3 = "PartyMemberFrame3", party4 = "PartyMemberFrame4",
}

UF.frames = {}
UF.groups = {}

SN.Options.args.unitframe = {
	type = "group",
	name = L["Unit Frame"],
	get = function(info) return SN.db["unitframe"][info[#info]] end,
	set = function(info, value) 
		SN.db["unitframe"][info[#info]] = value
		for k, v in pairs(UF.frames) do 
			UF:UpdateUF(v) 
		end
		for k, v in pairs(UF.groups) do
			UF:GroupUnitUpdate(k) 
		end 
	end,
	childGroups = "tree",
	args = { 
		enable = {
			order = 0,
			type = "toggle",
			name = L["Enable Unit Frames"],
			get = function(info)
				return SN.db["unitframe"][info[#info]]
			end,
			set = function(info, value)
				SN.db["unitframe"][info[#info]] = value
				SN:PopUpReload()
			end,
		},
		h11 = {
			order = 6,
			type = "header",
			name = "Font",
		},
		font = {
			type = "select",
			dialogControl = "LSM30_Font",
			name = L["Unit Frame Font"],
			order = 8,
			values = AceGUIWidgetLSMlists.font,
		},
		fontsize = {
			type = "range",
			name = L["Unit Frame Font Size"],
			order = 9,
			min = 10, max = 24, step = 1,
		},
		h12 = {
			order = 10,
			type = "header",
			name = "Texture",
		},
		texture = {
			type = "select",
			dialogControl = "LSM30_Statusbar",
			name = L["Unit Frame Texture"],
			order = 12,
			values = AceGUIWidgetLSMlists.statusbar,
		},
	},
}

local hiddenParent = CreateFrame("Frame")

local function HandleFrame(baseName)
	local frame
	if type(baseName) == "string" then
		frame = _G[baseName]
	else
		frame = baseName
	end

	if frame then
		frame:UnregisterAllEvents()
		frame:Hide()

		-- Keep frame hidden without causing taint
		frame:SetParent(hiddenParent)

		local health = frame.healthbar
		if health then
			health:UnregisterAllEvents()
		end

		local power = frame.manabar
		if power then
			power:UnregisterAllEvents()
		end

		local spell = frame.spellbar
		if spell then
			spell:UnregisterAllEvents()
		end

		local altpowerbar = frame.powerBarAlt
		if altpowerbar then
			altpowerbar:UnregisterAllEvents()
		end
	end
end

local function HideFocus()
	local which = UIDROPDOWNMENU_INIT_MENU.which
	if (which) then
		for index, value in ipairs(UnitPopupMenus[which]) do
			if (UnitPopupShown[1][index] == 1) then
				if value == "SET_FOCUS" then
					UnitPopupShown[1][index] = 0
				elseif value == "CLEAR_FOCUS" then
					UnitPopupShown[1][index] = 0
				elseif value == "MOVE_PLAYER_FRAME" then
					UnitPopupShown[1][index] = 0
				elseif value == "MOVE_FOCUS_FRAME" then
					UnitPopupShown[1][index] = 0
				elseif value == "MOVE_TARGET_FRAME" then
					UnitPopupShown[1][index] = 0
				elseif value == "LARGE_FOCUS" then
					UnitPopupShown[1][index] = 0
				end
			end
		end
	end
end

local function Disable(f)
	if not f then return end
	f:UnregisterAllEvents()
	f:SetScript("OnUpdate", nil)
	f:Hide()
	f:SetAlpha(0)
end

function UF:DisableBlizz(f)
	if not f then return end
	f:SetAlpha(0)
	f:EnableMouse(false)
	f:ClearAllPoints()
	f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", -400, -400)
	local name = f:GetName() or "blah"
	Disable(f)
	Disable(_G[name.."HealthBar"])
	Disable(_G[name.."ManaBar"])
	Disable(_G[name.."SpellBar"])

	hooksecurefunc("UnitPopup_HideButtons", HideFocus)
end

local function MainPostClick(self, a1)
	if a1 == "RightButton" and UIDROPDOWNMENU_OPEN_MENU == _G[UF.dropdown[self.unit].."DropDown"] and DropDownList1:IsShown() then
		DropDownList1:ClearAllPoints()
		if (self:GetBottom() * 1) < (GetScreenHeight() * 0.45) then
			DropDownList1:SetPoint("BOTTOMLEFT", self, "TOPLEFT", 60, 0 )
		else
			DropDownList1:SetPoint("TOPLEFT", self, "BOTTOMLEFT", 60, 0 )
		end
	end
end

function UF:RegisterDropDown(frame, unit)
	frame:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	frame:SetAttribute("_menu", _G[UF.dropdown[unit]].menu)
	frame:SetScript("PostClick", MainPostClick)
end

function UF:Lock()
	for k, v in pairs(UF.frames) do
		if v.unit == "player" or v.unit == "target" then
			v.portrait:Show()
			v.buffs:Show()
			--v.debuffs:Show()
		end
		v.overlayParent:Show()
		v.healthbar:Show()
		v.manabar:Show()
		SN:LockFrame(v)
	end

	for k, v in pairs(UF.groups) do
		--for i = 1, UF.groups[k]:GetNumChildren() do
		--	local frame = select(i, UF.groups[k]:GetChildren())
		--	if frame then
		--		frame:Show()
		--	end
		--end
		SN:LockFrame(v)
		if v:GetAttribute("state-"..k) == "show" then
			v:Show()
		else
			v:Hide()
		end
		--v:Hide()
		--v:Show()
	end

	for k, v in pairs(UF.castbars) do
		SN:LockFrame(v)
	end
end

function UF:Unlock()
	for k, v in pairs(UF.frames) do
		if v.unit == "player" or v.unit == "target" then
			v.portrait:Hide()
			v.buffs:Hide()
			--v.debuffs:Hide()
		end
		v.overlayParent:Hide()
		v.healthbar:Hide()
		v.manabar:Hide()
		SN:UnlockFrame(v)
	end

	for k, v in pairs(UF.groups) do
		for i = 1, UF.groups[k]:GetNumChildren() do
			local frame = select(i, UF.groups[k]:GetChildren())
			if frame then
				frame:Hide()
			end
		end
		SN:UnlockFrame(v)
	end

	for k, v in pairs(UF.castbars) do
		SN:UnlockFrame(v)
	end
end

function UF:Reset()
	for k, v in pairs(UF.frames) do
		v:ClearAllPoints()
		v:SetPoint(unpack(SN.DF["profile"].frames[v.db]))
		SN.db["frames"][v.db] = nil
		SN:UpdateMover(v)
	end

	for k, v in pairs(UF.groups) do
		v:ClearAllPoints()
		v:SetPoint(unpack(SN.DF["profile"].frames[v.db]))
		SN.db["frames"][v.db] = nil

		if k == "raid" then
			local width = v:GetAttribute("initial-width")
			local height = v:GetAttribute("initial-height")

			width = (width * v:GetAttribute("unitsPerColumn")) + (v:GetAttribute("unitsPerColumn") * v:GetAttribute("columnSpacing"))
			height = (height * v:GetAttribute("maxColumns")) + (v:GetAttribute("unitsPerColumn") * v:GetAttribute("yOffset"))

			v.mover:SetSize(width, height)
			v.mover:SetPoint("TOPLEFT", v, "TOPLEFT")
		elseif k == "party" then
			local width = v:GetAttribute("initial-width")
			local height = v:GetAttribute("initial-height")

			height = (height * v:GetAttribute("unitsPerColumn")) + (v:GetAttribute("unitsPerColumn") * v:GetAttribute("yOffset"))

			v.mover:SetSize(width, height)
			v.mover:SetPoint("TOPLEFT", v, "TOPLEFT")
		end
	end
end

function UF:ResetUnit(unit)
	SN:CopyTable(SN.db["unitframe"][unit], P["unitframe"][unit])
	UF:UpdateUF(UF.frames[unit])
end

function UF:UpdateUF(frame)
	frame:SetSize(SN.db["unitframe"][frame.unit].width, SN.db["unitframe"][frame.unit].height)
	if frame.unit == "player" or frame.unit == "target" then
		UF:UpdatePortrait(frame)
	end

	-- The Unit Frame Health Bar
	UF:UpdateHealthBar(frame)
	
	--The Unit Frame Mana Bar
	UF:UpdateManaBar(frame)

	if frame.unit == "player" then
		--The Unit Frame Class Power
		UF:UpdateClassPower(frame)
	end
	
	--The Unit Frame Buff and Debuff Frame and Castbar Mover
	if frame.unit == "player" or frame.unit == "target" then
		UF:UpdateCastbar(frame)
		SN:UpdateMover(UF.castbars[frame.unit])
		UF:UpdateBuffFrame(frame)
		UF:UpdateDebuffFrame(frame)
	end
	
	--The Unit Frame's Unit Name
	UF:CreateAndUpdateNameAndLevel(frame)

	if frame.mover then
		--Update the Unit Frame Mover
		SN:UpdateMover(frame)
	end
end

function UF:UpdateUnitAuras(self)
	UF:UpdateUnitBuffs(self)
	UF:UpdateUnitDebuffs(self)
end

function UF:CreateUnit(unit)

	local frame

	frame = CreateFrame("Button", "SNowUF_"..unit, UIParent, "ClickCastUnitTemplate")
	frame.type = unit
	frame:SetSize(SN.db["unitframe"][frame.type].width, SN.db["unitframe"][frame.type].height)
	frame:SetPoint(unpack(SN.db["frames"][frame.type]))
	frame:SetAlpha(0.8)
	frame:SetAttribute("unit", unit)
	frame.unit = unit
	SN:SetTemplate(frame)
	frame:SetClampedToScreen(true)
	UF:RegisterDropDown(frame, unit)

	--The name to display when the frame is being moved
	frame.displayName = frame:GetName()
	frame.db = frame.type
	frame.isUnit = true
	
	frame.overlayParent = CreateFrame("Frame", nil, frame)
	frame.overlayParent:SetFrameStrata("MEDIUM")
	frame.overlayParent:SetFrameLevel(frame:GetFrameLevel() + 10)	

	--The Unit Frame Portrait
	if unit == "player" or unit == "target" then
		frame.portrait = UF:CreatePortrait(frame)
	end

	-- The Unit Frame Health Bar
	frame.healthbar = UF:CreateHealthBar(frame)
	
	--The Unit Frame Mana Bar
	frame.manabar = UF:CreateManaBar(frame)
	
	--The Unit Frame Castbar
	if SN.db["unitframe"][frame.type].castbar.enable then
		UF:CreateCastbar(frame)
	end
	
	if unit == "player" then
		--The Unit Frame Class Power
		UF:EnableCP(frame)

		--The Unit Frame's Combat Indicator
		frame.combaticon = UF:CreateCombatIcon(frame)
		
		--The Unit Frame's Rest Indicator
		frame.resticon = UF:CreateRestIcon(frame)
	end
	
	--The Unit Frame Buff and Debuff Frame
	if unit == "player" or unit == "target" then
		frame.buffs = UF:CreateBuffFrame(frame)
		frame.debuffs = UF:CreateDebuffFrame(frame)
		
		--The Unit Frame's Debuff Highlight
		--frame.rdebuffs = UF:CreateRaidDebuffs(frame)
	end
	
	--Create the Unit Frame Mover
	frame.mover = SN:CreateMover(frame)
	
	--The Unit Frame's Unit Name
	UF:CreateAndUpdateNameAndLevel(frame)
	
	if _G.ClickCastFrames then
		_G.ClickCastFrames[frame] = true
	end

	UF.frames[unit] = frame

	collectgarbage("collect")
end

function UF:LoadUnits()
	UF:DisableBlizz(PlayerFrame)
	UF:DisableBlizz(TargetFrame)
	UF:DisableBlizz(TargetofTargetFrame)
	UF:DisableBlizz(ComboFrame)
	UF:DisableBlizz(PetFrame)
	UF:DisableBlizz(FocusFrame)
	UF:DisableBlizz(TargetofFocusFrame)

	if CompactRaidFrameManager then
		local function hideRaid()
			CompactRaidFrameManager:UnregisterAllEvents()
			CompactRaidFrameContainer:UnregisterAllEvents()
			if InCombatLockdown() then return end

			CompactRaidFrameManager:Hide()
			local shown = CompactRaidFrameManager_GetSetting("IsShown")
			if shown and shown ~= "0" then
				CompactRaidFrameManager_SetSetting("IsShown", "0")
			end
		end

		hooksecurefunc("CompactRaidFrameManager_UpdateShown", function()
			hideRaid()
		end)

		hideRaid()
		CompactRaidFrameContainer:HookScript("OnShow", hideRaid)
		CompactRaidFrameManager:HookScript("OnShow", hideRaid)
	end

	for i = 1, 4 do
		UF:DisableBlizz(_G["PartyMemberFrame"..i])
		UF:DisableBlizz(_G["PartyMemberFrame"..i.."PetFrame"])
	end
	
	if Boss1TargetFrame then
		for i = 1, MAX_BOSS_FRAMES do
			UF:DisableBlizz(_G["Boss"..i.."TargetFrame"])
		end
	end

	UF:playerCreate()
	UF:targetCreate()
	UF:targettargetCreate()
	UF:petCreate()
	UF:focusCreate()
	UF:headerGroupCreate("party")
	UF:headerGroupCreate("raid")
	UF:headerGroupCreate("boss")
	UF:headerGroupCreate("arena")
	UF:SetupStateMonitor()
end

function UF:Initialize()
	UF.db = SN.db["unitframe"]
	
	if not UF.db.enable then return end

	SN.UnitFrames = UF

	UF:LoadUnits()
end

SN:RegisterInitialModule(UF:GetName())