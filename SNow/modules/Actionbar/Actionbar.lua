----------------------------------------------------------------------------------------
--Actionbar Module----------------------------------------------------------------------
----------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB

local MODNAME = "actionbar"

local AB = SN:NewModule(MODNAME, "AceEvent-3.0", "AceHook-3.0")
local LAB = LibStub("LibActionButton-1.0")
local LSM = LibStub("LibSharedMedia-3.0")

local maxActionBars = 3
local NUM_STANCE_SLOTS = 10

local borderr, borderg, borderb = 0, 0, 0
local backdropr, backdropg, backdropb = 0.1, 0.1, 0.1

SN.Options.args.actionbar = {
	type = "group",
	name = L["Actionbars"],
	get = function(info) return SN.db["actionbar"][info[#info]] end,
	set = function(info, value) 
		SN.db["actionbar"][info[#info]] = value
	end,
	args = { 
		toggle = {
			order = 0,
			type = "toggle",
			name = L["Enable Actionbars"],
			get = function(info)
				return SN.db["actionbar"][info[#info]]
			end,
			set = function(info, value)
				SN.db["actionbar"][info[#info]] = value
				
			end,
		},
		buttonsize = {
			type = "range",
			name = L["Size of Buttons"],
			order = 4,
			min = 10, max = 48, step = 1,
			set = function(info, value)
				SN.db["actionbar"][info[#info]] = value
				AB:ApplySettings()
			end,
		},
	},
}

local buttonConf = {
	outOfRangeColoring = "button",
	tooltip = "enabled",
	showGrid = true,
	colors = {
		range = { 0.8, 0.1, 0.1 },
		mana = { 0.5, 0.5, 1.0 }
	},
	hideElements = {
		macro = true,
		hotkey = true,
		equipped = false,
	},
	clickOnDown = false,
	flyoutDirection = "UP",
}
AB.Bars ={}

AB["BarDefaults"] = { 
	["bar1"] = {
		["page"] = 1,
		["bindButtons"] = "ACTIONBUTTON",
		["conditions"] = format("[vehicleui] %d; [possessbar] %d; [overridebar] %d; [form,noform] 0; [bar:2] 2; [bar:3] 3; [bar:4] 4; [bar:5] 5; [bar:6] 6;", GetVehicleBarIndex(), GetVehicleBarIndex(), GetOverrideBarIndex()),
		["visibility"] = "[petbattle] hide; show",
	},
	["bar2"] = {
		["page"] = 6,
		["bindButtons"] = "MULTIACTIONBAR1BUTTON",
		["conditions"] = "",
		["visibility"] = "[vehicleui] hide; [overridebar] hide; [petbattle] hide; show",
	},
	["bar3"] = {
		["page"] = 4,
		["bindButtons"] = "MULTIACTIONBAR4BUTTON",
		["conditions"] = "",
		["visibility"] = "[vehicleui] hide; [overridebar] hide; [petbattle] hide; show",
	},
	["bar4"] = {
		["page"] = 5,
		["bindButtons"] = "MULTIACTIONBAR2BUTTON",
		["conditions"] = "",
		["visibility"] = "[vehicleui] hide; [overridebar] hide; [petbattle] hide; show",
	},
	["bar5"] = {
		["page"] = 3,
		["bindButtons"] = "MULTIACTIONBAR3BUTTON",
		["conditions"] = "",
		["visibility"] = "[vehicleui] hide; [overridebar] hide; [petbattle] hide; show",
	},
}

function AB:FixKeybindText(button)
	local hotkey = _G[button:GetName().."HotKey"]
	local text = hotkey:GetText()
	
	if text then
		text = gsub(text, "SHIFT%-", L["KEY_SHIFT"])
		text = gsub(text, "ALT%-", L["KEY_ALT"])
		text = gsub(text, "CTRL%-", L["KEY_CTRL"])
		text = gsub(text, "BUTTON", L["KEY_MOUSEBUTTON"])
		text = gsub(text, "MOUSEWHEELUP", L["KEY_MOUSEWHEELUP"])
		text = gsub(text, "MOUSEWHEELDOWN", L["KEY_MOUSEWHEELDOWN"])
		text = gsub(text, "NUMPAD", L["KEY_NUMPAD"])
		text = gsub(text, "PAGEUP", L["KEY_PAGEUP"])
		text = gsub(text, "PAGEDOWN", L["KEY_PAGEDOWN"])
		text = gsub(text, "SPACE", L["KEY_SPACE"])
		text = gsub(text, "INSERT", L["KEY_INSERT"])
		text = gsub(text, "HOME", L["KEY_HOME"])
		text = gsub(text, "DELETE", L["KEY_DELETE"])
		text = gsub(text, "NMULTIPLY", "*")
		text = gsub(text, "NMINUS", "N-")
		text = gsub(text, "NPLUS", "N+")
		
		hotkey:SetText(text)
	end
	
	hotkey:ClearAllPoints()
	hotkey:SetPoint("TOPRIGHT", 0, -3)
end

function AB:CreateActionBar(barNum)
	local actionbar = CreateFrame("Frame", "ActionBar"..barNum, UIParent, "SecureHandlerStateTemplate")
	
	actionbar:SetSize((SN.db["actionbar"].buttonsize * 12) + (13 * SN.db["actionbar"].padding), SN.db["actionbar"].buttonsize + (2 * SN.db["actionbar"].padding))
	
	if (barNum > 1) then
		actionbar:SetPoint("BOTTOM", AB.Bars[barNum - 1], "TOP", SN.db["actionbar"].padding, 0)
	else
		actionbar:SetPoint(unpack(SN.db["frames"]["actionbar"..barNum]))
	end
			
	actionbar.buttonName = AB["BarDefaults"]["bar"..barNum].bindButtons

	actionbar.button = {}

	for i = 1, 12 do
		actionbar.button[i] = LAB:CreateButton(i, actionbar:GetName().."Button"..i, actionbar, nil)
		if i == 1 then
			actionbar.button[i]:SetPoint("LEFT", actionbar, "LEFT", SN.db["actionbar"].padding, 0)
		else
			actionbar.button[i]:SetPoint("LEFT", actionbar.button[i - 1], "RIGHT", SN.db["actionbar"].padding, 0)
		end
		
		actionbar.button[i]:SetSize(SN.db["actionbar"].buttonsize, SN.db["actionbar"].buttonsize)
		actionbar.button[i]:SetState(0, "action", i)

		for k = 1, 14 do
			actionbar.button[i]:SetState(k, "action", (k - 1) * 12 + i)
		end
		actionbar.button[i]:SetAttribute("showgrid", 1)

		AB:StyleButton(actionbar.button[i])
	end
		
	if not actionbar.buttonConfig then actionbar.buttonConfig = buttonConf end
	
	for i = 1, 12 do
		actionbar.buttonConfig.keyBoundTarget = actionbar.buttonName..i
		actionbar.button[i].keyBoundTarget = actionbar.buttonConfig.keyBoundTarget
		actionbar.button[i].postKeybind = AB.FixKeybindText
		actionbar.button[i]:SetAttribute("buttonlock", true)
		actionbar.button[i]:SetAttribute("checkselfcast", true)
		actionbar.button[i]:SetAttribute("checkfocuscast", true)
		
		actionbar.button[i]:UpdateConfig(actionbar.buttonConfig)
	end
	
	local page = AB:GetPage("bar"..barNum, AB["BarDefaults"]["bar"..barNum].page, AB["BarDefaults"]["bar"..barNum].conditions)

	if AB["BarDefaults"]["bar"..barNum].conditions:find("[form]") then
		actionbar:SetAttribute("hasTempBar", true)
	else
		actionbar:SetAttribute("hasTempBar", false)
	end
	
	actionbar:SetAttribute("_onstate-page", [[
		if HasTempShapeshiftActionBar() and self:GetAttribute("hasTempBar") then
			newstate = GetTempShapeshiftBarIndex() or newstate
		end	

		if newstate ~= 0 then
			self:SetAttribute("state", newstate)
			control:ChildUpdate("state", newstate)
		else
			local newCondition = self:GetAttribute("newCondition")
			if newCondition then
				newstate = SecureCmdOptionParse(newCondition)
				self:SetAttribute("state", newstate)
				control:ChildUpdate("state", newstate)
			end
		end
	]])

	actionbar.db = "actionbar"..barNum
	actionbar.displayName = "Actionbar "..barNum
	
	actionbar.mover = SN:CreateMover(actionbar)
	
	if AB["BarDefaults"]["bar"..barNum].conditions:find("[form,noform]") then
		actionbar:SetAttribute("hasTempBar", true)
			
		local newCondition = page
		newCondition = gsub(AB["BarDefaults"]["bar"..barNum].conditions, " %[form,noform%] 0; ", "")
		actionbar:SetAttribute("newCondition", newCondition)
	else
		actionbar:SetAttribute("hasTempBar", false)
	end

	RegisterStateDriver(actionbar, "visibility", AB["BarDefaults"]["bar"..barNum].visibility) -- this is ghetto

	RegisterStateDriver(actionbar, "page", page)
	AB.Bars[barNum] = actionbar
end

function AB:StyleButton(button)
	local name = button:GetName()
	local icon = _G[name.."Icon"]
	local count = _G[name.."Count"]
	local flash	 = _G[name.."Flash"]
	local hotkey = _G[name.."HotKey"]
	local border  = _G[name.."Border"]
	local macroName = _G[name.."Name"]
	local normal  = _G[name.."NormalTexture"]
	local normal2 = button:GetNormalTexture()
	local shine = _G[name.."Shine"]
	local combat = InCombatLockdown()

	if flash then flash:SetTexture(nil) end
	if normal then normal:SetTexture(nil) normal:Hide() normal:SetAlpha(0) end	
	if normal2 then normal2:SetTexture(nil) normal2:Hide() normal2:SetAlpha(0) end	
	--if border then Kill(border) end
	
	if count then
		count:ClearAllPoints()
		count:SetPoint("BOTTOMRIGHT", 0, 2)
		count:SetFont(LSM:Fetch("font", SN.db["actionbar"].font), SN.db["actionbar"].fontsize, "OUTLINE")
	end
	
	if not button.noBackdrop and not button.backdrop then
		SN:CreateBackdrop(button, "Default")
		button.backdrop:SetAllPoints()
	end

	if icon then
		icon:SetTexCoord(.08, .92, .08, .92)
		SN:SetInside(icon)
	end
	
	if shine then
		shine:SetAllPoints()
	end

	hotkey:SetFont(LSM:Fetch("font", SN.db["actionbar"].font), SN.db["actionbar"].fontsize, "OUTLINE")
end

function AB:GetPage(bar, defaultPage, condition)
	local page = SN.db.actionbar[bar]["paging"][SN.playerClass]
	if not condition then condition = "" end
	if not page then page = "" end
	if page then
		condition = condition.." "..page
	end
	condition = condition.." "..defaultPage
	return condition
end

function AB:CreatePetBar()
	local petbar = CreateFrame("Frame", "PetBar", UIParent, "SecureHandlerStateTemplate")

	local button, lastButton, lastColumnButton, autoCast
		
	petbar:SetSize((SN.db["actionbar"].buttonsize * NUM_PET_ACTION_SLOTS) + ((NUM_PET_ACTION_SLOTS + 1) * 3), SN.db["actionbar"].buttonsize + 4)
	petbar:SetPoint(unpack(SN.db["frames"]["petbar"]))

	petbar:SetAttribute("_onstate-show", [[		
		if newstate == "hide" then
			self:Hide()
		else
			self:Show()
		end	
	]])
		
	for i = 1, NUM_PET_ACTION_SLOTS do
		button = _G["PetActionButton"..i]
		lastButton = _G["PetActionButton"..(i - 1)]
		autoCast = _G["PetActionButton"..i.."AutoCastable"]
		button:SetParent(petbar)
		button:ClearAllPoints()
		button:SetSize(SN.db["actionbar"].buttonsize, SN.db["actionbar"].buttonsize)
		
		button:SetAttribute("showgrid", 1)
		AB:StyleButton(button)
		if i == 1 then
			button:SetPoint("LEFT", petbar, "LEFT", 3, 0)
		else
			button:SetPoint("LEFT", lastButton, "RIGHT", 3, 0)
		end
	end

	RegisterStateDriver(petbar, "show", "[petbattle] hide;[pet,novehicleui,nooverridebar,nopossessbar] show;hide")

	petbar:RegisterEvent("PLAYER_CONTROL_LOST")
	petbar:RegisterEvent("PLAYER_CONTROL_GAINED")
	petbar:RegisterEvent("PLAYER_FARSIGHT_FOCUS_CHANGED")
	petbar:RegisterEvent("UNIT_PET")
	petbar:RegisterEvent("UNIT_FLAGS")
	petbar:RegisterEvent("PET_BAR_UPDATE")
	petbar:RegisterEvent("PET_BAR_UPDATE_COOLDOWN")
	petbar:RegisterEvent("PET_BAR_SHOWGRID")
	petbar:RegisterEvent("PET_BAR_HIDEGRID")
	petbar:RegisterEvent("PET_BAR_HIDE")
	petbar:RegisterEvent("PET_BAR_UPDATE_USABLE")
	petbar:RegisterEvent("PET_UI_UPDATE")
	petbar:RegisterEvent("PLAYER_TARGET_CHANGED")
	petbar:RegisterEvent("UPDATE_VEHICLE_ACTIONBAR")
	petbar:RegisterUnitEvent("UNIT_AURA", "pet")
	
	petbar:SetScript("OnEvent", function(self, event, ...)
		
		if event == "UNIT_AURA" and unit ~= "pet" then return end
		
		for i = 1, NUM_PET_ACTION_SLOTS, 1 do
			local buttonName = "PetActionButton"..i
			local button = _G[buttonName]
			local icon = _G[buttonName.."Icon"]
			local autoCast = _G[buttonName.."AutoCastable"]
			local shine = _G[buttonName.."Shine"]
			local checked = button:GetCheckedTexture()
			local name, subtext, texture, isToken, isActive, autoCastAllowed, autoCastEnabled = GetPetActionInfo(i)
						
			if not isToken then
				icon:SetTexture(texture)
				button.tooltipName = name
			else
				icon:SetTexture(_G[texture])
				button.tooltipName = _G[name]
			end		
		
			button.isToken = isToken
			button.tooltipSubtext = subtext
		
			if isActive and name ~= "PET_ACTION_FOLLOW" then
				button:SetChecked(1)
				if IsPetAttackAction(i) then
					PetActionButton_StartFlash(button)
				end
			else
				button:SetChecked(0)
				if IsPetAttackAction(i) then
					PetActionButton_StopFlash(button)
				end			
			end		
		
			if autoCastAllowed then
				autoCast:Show()
			else
				autoCast:Hide()
			end		
		
			if autoCastEnabled then
				AutoCastShine_AutoCastStart(shine)
			else
				AutoCastShine_AutoCastStop(shine)
			end		
		
			button:SetAlpha(1)
		
			if texture then
				if GetPetActionSlotUsable(i) then
					SetDesaturation(icon, nil)
				else
					SetDesaturation(icon, 1)
				end
				icon:Show()
			else
				icon:Hide()
			end		
		
			if not PetHasActionBar() and texture and name ~= "PET_ACTION_FOLLOW" then
				PetActionButton_StopFlash(button)
				SetDesaturation(icon, 1)
				button:SetChecked(0)
			end		
		
			checked:SetAlpha(0.3)

			lastButton = button
		end
	end)
	
	PetActionBarFrame.showgrid = 1
	PetActionBar_ShowGrid()
	
	petbar.db = "petbar"
	petbar.displayName = "Pet Actionbar"

	petbar.mover = SN:CreateMover(petbar)

	AB.Bars[#AB.Bars + 1] = petbar
end

function AB:UPDATE_SHAPESHIFT_COOLDOWN()
	local numForms = GetNumShapeshiftForms()
	local start, duration, enable, cooldown
	for i = 1, NUM_STANCE_SLOTS do
		if i <= numForms then
			cooldown = _G["SNow_StanceBarButton"..i.."Cooldown"]
			start, duration, enable = GetShapeshiftFormCooldown(i)
			CooldownFrame_SetTimer(cooldown, start, duration, enable)
		end
	end
end

function AB:CreateBarShapeShift()
	AB.stanceBar = CreateFrame("Frame", "SNow_StanceBar", UIParent, "SecureHandlerStateTemplate")

	AB.stanceBar:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 1, -1)
	AB.stanceBar.buttons = {}
	AB.stanceBar:SetAttribute("_onstate-show", [[		
		if newstate == "hide" then
			self:Hide()
		else
			self:Show()
		end	
	]])
	
	AB.stanceBar:RegisterEvent("UPDATE_SHAPESHIFT_FORMS")
	AB.stanceBar:RegisterEvent("UPDATE_SHAPESHIFT_COOLDOWN")
	AB.stanceBar:RegisterEvent("UPDATE_SHAPESHIFT_USABLE")
	AB.stanceBar:RegisterEvent("UPDATE_SHAPESHIFT_FORM")
	AB.stanceBar:RegisterEvent("ACTIONBAR_PAGE_CHANGED")

	AB.stanceBar:SetScript("OnEvent", function(self, event, ...)
		if event == "UPDATE_SHAPESHIFT_FORMS" then
			AB:AdjustMaxStanceButtons()
		end

		if event == "UPDATE_SHAPESHIFT_USABLE" or event == "UPDATE_SHAPESHIFT_FORM" or event == "ACTIONBAR_PAGE_CHANGED" then
			if InCombatLockdown() then return end

			AB:StyleShapeShift()
		end
	end)
	AB.stanceBar:SetAlpha(0)

	AB:AdjustMaxStanceButtons()
	AB:PositionAndSizeBarShapeShift()
	AB:StyleShapeShift()
end

function AB:StyleShapeShift()
	local numForms = GetNumShapeshiftForms()
	local texture, name, isActive, isCastable, _
	local buttonName, button, icon, cooldown
	local start, duration, enable
	local stance = GetShapeshiftForm()
	for i = 1, NUM_STANCE_SLOTS do
		buttonName = "SNow_StanceBarButton"..i
		button = _G[buttonName]
		icon = _G[buttonName.."Icon"]
		cooldown = _G[buttonName.."Cooldown"]
		
		if i <= numForms then
			texture, name, isActive, isCastable = GetShapeshiftFormInfo(i)

			if texture == "Interface\\Icons\\Spell_Nature_WispSplode" then
				_, _, texture = GetSpellInfo(name)
			end
			
			icon:SetTexture(texture)

			if texture then
				cooldown:SetAlpha(1)
			else
				cooldown:SetAlpha(0)
			end

			if isActive then
				StanceBarFrame.lastSelected = button:GetID()
				button:SetChecked(1)
			else
				button:SetChecked(0)
			end

			button:Show()
		else
			button:Hide()
		end
	end
end

function AB:PositionAndSizeBarShapeShift()	
	AB.stanceBar:SetSize(32 * (#AB.stanceBar.buttons + 1), 34)
	
	local button, lastButton
	for i = 1, NUM_STANCE_SLOTS do
		button = _G["SNow_StanceBarButton"..i]
		lastButton = _G["SNow_StanceBarButton"..(i - 1)]
		button:SetParent(bar)
		button:ClearAllPoints()
		button:SetSize(32, 32)
		AB:StyleButton(button)
		
		if i == 1 then
			button:SetPoint("TOPLEFT", AB.stanceBar, "TOPLEFT", 1, -1)
		else
			button:SetPoint("TOPLEFT", lastButton, "TOPRIGHT", 1, 0)
		end
		
	end
end

function AB:AdjustMaxStanceButtons(event)
	if InCombatLockdown() then return end
	
	for i = 1, #AB.stanceBar.buttons do
		AB.stanceBar.buttons[i]:Hide()
	end
	local initialCreate = false
	local numButtons = GetNumShapeshiftForms()
	for i = 1, NUM_STANCE_SLOTS do
		if not AB.stanceBar.buttons[i] then
			AB.stanceBar.buttons[i] = CreateFrame("CheckButton", "SNow_StanceBarButton"..i, AB.stanceBar, "StanceButtonTemplate")
			AB.stanceBar.buttons[i]:SetID(i)
			initialCreate = true
		end

		if i <= numButtons then
			AB.stanceBar.buttons[i]:Show()
			AB.stanceBar.LastButton = i
		else
			AB.stanceBar.buttons[i]:Hide()
		end
	end
		
	AB:PositionAndSizeBarShapeShift()
	AB:StyleShapeShift()
		
	if not initialCreate then
		if numButtons == 0 then
			UnregisterStateDriver(AB.stanceBar, "show")
			AB.stanceBar:Hide()
		else
			AB.stanceBar:Show()
			RegisterStateDriver(AB.stanceBar, "show", "[petbattle] hide;show")	
		end	
	end
end

function AB:Initialize()
	AB:HideBlizzard()
	
	for i = 1, maxActionBars do
		AB:CreateActionBar(i)
	end
	AB:CreatePetBar()
	AB:CreateBarShapeShift()
end

function AB:HideBlizzard()
	-- Hidden parent frame
	local UIHider = CreateFrame("Frame")
	UIHider:Hide()
	self.UIHider = UIHider

	MultiBarBottomLeft:SetParent(UIHider)
	MultiBarBottomRight:SetParent(UIHider)
	MultiBarLeft:SetParent(UIHider)
	MultiBarRight:SetParent(UIHider)

	-- Hide MultiBar Buttons, but keep the bars alive
	for i = 1, 12 do
		_G["ActionButton" .. i]:Hide()
		_G["ActionButton" .. i]:UnregisterAllEvents()
		_G["ActionButton" .. i]:SetAttribute("statehidden", true)

		_G["MultiBarBottomLeftButton" .. i]:Hide()
		_G["MultiBarBottomLeftButton" .. i]:UnregisterAllEvents()
		_G["MultiBarBottomLeftButton" .. i]:SetAttribute("statehidden", true)

		_G["MultiBarBottomRightButton" .. i]:Hide()
		_G["MultiBarBottomRightButton" .. i]:UnregisterAllEvents()
		_G["MultiBarBottomRightButton" .. i]:SetAttribute("statehidden", true)

		_G["MultiBarRightButton" .. i]:Hide()
		_G["MultiBarRightButton" .. i]:UnregisterAllEvents()
		_G["MultiBarRightButton" .. i]:SetAttribute("statehidden", true)

		_G["MultiBarLeftButton" .. i]:Hide()
		_G["MultiBarLeftButton" .. i]:UnregisterAllEvents()
		_G["MultiBarLeftButton" .. i]:SetAttribute("statehidden", true)
	end
	--UIPARENT_MANAGED_FRAME_POSITIONS["MultiBarRight"] = nil
	--UIPARENT_MANAGED_FRAME_POSITIONS["MultiBarLeft"] = nil
	--UIPARENT_MANAGED_FRAME_POSITIONS["MultiBarBottomLeft"] = nil
	--UIPARENT_MANAGED_FRAME_POSITIONS["MultiBarBottomRight"] = nil
	UIPARENT_MANAGED_FRAME_POSITIONS["MainMenuBar"] = nil
	UIPARENT_MANAGED_FRAME_POSITIONS["StanceBarFrame"] = nil
	UIPARENT_MANAGED_FRAME_POSITIONS["PossessBarFrame"] = nil
	UIPARENT_MANAGED_FRAME_POSITIONS["PETACTIONBAR_YPOS"] = nil

	--MainMenuBar:UnregisterAllEvents()
	--MainMenuBar:Hide()
	--MainMenuBar:SetParent(UIHider)
	MainMenuBar:EnableMouse(false)

	local animations = {MainMenuBar.slideOut:GetAnimations()}
	animations[1]:SetOffset(0,0)

	animations = {OverrideActionBar.slideOut:GetAnimations()}
	animations[1]:SetOffset(0,0)

	--MainMenuBarArtFrame:UnregisterEvent("PLAYER_ENTERING_WORLD")
	--MainMenuBarArtFrame:UnregisterEvent("BAG_UPDATE")
	--MainMenuBarArtFrame:UnregisterEvent("ACTIONBAR_PAGE_CHANGED")
	--MainMenuBarArtFrame:UnregisterEvent("KNOWN_CURRENCY_TYPES_UPDATE")
	--MainMenuBarArtFrame:UnregisterEvent("CURRENCY_DISPLAY_UPDATE")
	--MainMenuBarArtFrame:UnregisterEvent("ADDON_LOADED")
	--MainMenuBarArtFrame:UnregisterEvent("UNIT_ENTERING_VEHICLE")
	--MainMenuBarArtFrame:UnregisterEvent("UNIT_ENTERED_VEHICLE")
	--MainMenuBarArtFrame:UnregisterEvent("UNIT_EXITING_VEHICLE")
	--MainMenuBarArtFrame:UnregisterEvent("UNIT_EXITED_VEHICLE")
	MainMenuBarArtFrame:Hide()
	MainMenuBarArtFrame:SetParent(UIHider)

	--MainMenuExpBar:UnregisterAllEvents()
	--MainMenuExpBar:Hide()
	MainMenuExpBar:SetParent(UIHider)

	MainMenuBarMaxLevelBar:Hide()
	MainMenuBarMaxLevelBar:SetParent(UIHider)

	--ReputationWatchBar:UnregisterAllEvents()
	--ReputationWatchBar:Hide()
	ReputationWatchBar:SetParent(UIHider)
	ArtifactWatchBar:SetParent(UIHider)

	StanceBarFrame:UnregisterAllEvents()
	StanceBarFrame:Hide()
	StanceBarFrame:SetParent(UIHider)

	--BonusActionBarFrame:UnregisterAllEvents()
	--BonusActionBarFrame:Hide()
	--BonusActionBarFrame:SetParent(UIHider)

	--PossessBarFrame:UnregisterAllEvents()
	PossessBarFrame:Hide()
	PossessBarFrame:SetParent(UIHider)

	PetActionBarFrame:UnregisterAllEvents()
	PetActionBarFrame:Hide()
	PetActionBarFrame:SetParent(UIHider)

	if PlayerTalentFrame then
		PlayerTalentFrame:UnregisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
	else
		hooksecurefunc("TalentFrame_LoadUI", function() PlayerTalentFrame:UnregisterEvent("ACTIVE_TALENT_GROUP_CHANGED") end)
	end
end

function AB:Unlock()
	for i =1, #AB.Bars do
		AB.Bars[i]:Hide()
		SN:UnlockFrame(AB.Bars[i])
	end
end

function AB:Lock()
	for i =1, #AB.Bars do
		SN:LockFrame(AB.Bars[i])
		if AB.Bars[i].db == "petbar" then
			if PetHasActionBar() then
				AB.Bars[i]:Show()
			end
		else
			AB.Bars[i]:Show()
		end
	end
end

function AB:Reset()

end

function AB:ApplySettings()
	for i = 1, maxActionBars do
		if (i > 1) then
			AB.Bars[i]:SetPoint("BOTTOM", AB.Bars[i - 1], "TOP", SN.db["actionbar"].padding, 0)
		end
		AB.Bars[i]:SetSize((SN.db["actionbar"].buttonsize * 12) + (13 * SN.db["actionbar"].padding), SN.db["actionbar"].buttonsize + (2 * SN.db["actionbar"].padding))
		for k = 1, 12 do
			AB.Bars[i].button[k]:SetSize(SN.db["actionbar"].buttonsize, SN.db["actionbar"].buttonsize)
		end
	end
end

SN:RegisterModule(AB:GetName())