------------------------------------------------------------------------------------------
--Config UI-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB
local LSM = LibStub("LibSharedMedia-3.0")

local AC = LibStub("AceConfig-3.0")
local ACD = LibStub("AceConfigDialog-3.0")
local ACR = LibStub("AceConfigRegistry-3.0")

AC:RegisterOptionsTable("SNow", SN.Options)

local AceGUIWidgetLSMlists = AceGUIWidgetLSMlists
local GetSpellInfo = GetSpellInfo
local pairs = pairs
local ReloadUI = ReloadUI
local strconcat = strconcat
local strlower = strlower
local strsub = strsub
local unpack = unpack
local selectedSpell

local moduleOptions = {}

SN.TexCoords = {.08, .92, .08, .92}

SN.Options.args = {
	descrip = {
		order = 0,
		type = "description",
		name = L["A tool to have as much of the needed information from each class\nwithin eye sight so that you can say Serenity Now!"],
	},
	h1 = {
		order = 4,
		type = "header",
		name = "",
	},
				
	lock = {
		order = 7,
		name = L["Lock Frames"],
		type = "toggle",
		get = function(info)
			return SN.db.frames[info[#info]] 
		end,
		set = function(info, value)
			if InCombatLockdown() then 
				SN:Print(L["Can not do that while in combat"])
			else
				SN:FrameMoverPopUp(value)
			end
		end,
	},
	reset = {
		type = "execute",
		name = L["Reset Frames"],
		func = function()
			if InCombatLockdown() then 
				SN:Print(L["Can not do that while in combat"])
			else
				SN:ResetAnchors()
			end
		end,
	},
	debug = {
		order = 8,
		name = L["Debug Mode"],
		type = "toggle",
		get = function()
			return SN.db.debug.enable 
		end,
		set = function(info, value)
			SN.db.debug.enable = value
		end,
	},
	minimap = {
		order = 9,
		name = L["Minimap"],
		type = "toggle",
		get = function()
			return not SN.db["minimap"].hide
		end,
		set = function(info, value)
			SN.db["minimap"].hide = not value
			if value then 
				SN.minimap:Show("SerenityNow") 
			else 
				SN.minimap:Hide("SerenityNow") 
			end
		end,
	},
}

local PopUpText = {
	["Reload"] = {
		L["This setting requires a reload of the UI"],
		L["Reload"],
	},
	["Mover"] = {
		L["Frame Mover"],
		L["Lock"],
	},
}

function SN:MMB()	
	local icon = LibStub("LibDBIcon-1.0")
	local ldb = LibStub("LibDataBroker-1.1"):NewDataObject("SerenityNow", {
  		type = "launcher",
		text = "SNow",
		icon = "Interface\\Icons\\Spell_Holy_Serendipity",
		OnClick = function(self, button)
			if InCombatLockdown() then 
				SN:Print(L["Can not do that while in combat"])
			else
				if button == "LeftButton" then
					local mode = "Close"
					if not ACD.OpenFrames["SNow"] then
						mode = "Open"
					end
					ACD[mode](ACD, "SNow")
				end
			end
		end,
		OnTooltipShow = function(tt)
			tt:AddLine(L["Welcome to |cff0070deSNow|r "]..SN.ver)
			tt:AddLine("\n")
			tt:AddLine(L["Left click to open config"])
		end		
	}) 

	icon:Register("SerenityNow", ldb, SN.db["minimap"])
	SN.minimap = icon
end

local function CreatePopUp(name)
	local frame = CreateFrame("Frame", name, UIParent)
	frame:SetSize(250, 75)
	frame:SetPoint("CENTER", nil, "CENTER", 0, 300)
	frame:SetFrameStrata("DIALOG")
	frame:SetToplevel(true)
	frame:EnableMouse(true)
	frame:SetMovable(true)
	frame:SetFrameLevel(99)
	frame:SetClampedToScreen(true)

	frame:SetBackdrop( { 
		bgFile   = SN.media.borderTex,
		edgeFile = SN.media.borderTex,
		tile     = false,
		tileSize = 0,
		edgeSize = 2,
		insets = { left = 0, right = 0, top = 0, bottom = 0 }
	} )
	frame:SetBackdropColor(.1, .1, .1, .8)
	frame:SetBackdropBorderColor(1.0, 0.1, 0.1, 1)
	
	frame.text = frame:CreateFontString(nil, "ARTWORK")
	frame.text:SetFontObject(SN.media.font)
	frame.text:SetText(PopUpText[name][1])
	frame.text:SetAllPoints(frame)
	frame.text:SetJustifyH("CENTER")
	frame.text:SetJustifyV("TOP")

	frame.button = CreateFrame("Button", frame:GetName().."CloseButton", frame, "OptionsButtonTemplate")
	frame.button:SetText(PopUpText[name][2])
	frame.button:SetPoint("BOTTOM", frame, "BOTTOM", 0, 5)
	frame.button:SetWidth(50)

	frame.button:SetScript("OnClick", function(self)
		self:Hide()
		self = nil
		SN:MoveFrames(true)
	end)

	return frame
end

local FramePopUp

function SN:PopUpReload()
	if not FramePopUp then
		FramePopUp = CreatePopUp("Reload")
	end

	FramePopUp.button:SetScript("OnClick", function(self)
		FramePopUp:Hide()
		FramePopUp = nil
		ReloadUI()
	end)
end

function SN:FrameMoverPopUp(value)
	SN:MoveFrames(value)
	if not FramePopUp then
		FramePopUp = CreatePopUp("Mover")
	end

	
end
