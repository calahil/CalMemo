------------------------------------------------------------------------------------------
-- Minimap Functions----------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, F, T, M, _ = unpack(select(2,...))
local LSM = LibStub("LibSharedMedia-3.0")
local MM = SN:NewModule("minimap", "AceHook-3.0", "AceEvent-3.0", "AceTimer-3.0")

local moveButtons = {}

SN.Options.args.minimap = {
	type = "group",
	name = L["Minimap"],
	get = function(info) return SN.db["minimap"][info[#info]] end,
	set = function(info, value) 
		SN.db["minimap"][info[#info]] = value
	end,
	args = { 
		toggle = {
			order = 0,
			type = "toggle",
			name = L["Enable Minimap"],
			get = function(info)
				return SN.db["minimap"][info[#info]]
			end,
			set = function(info, value)
				SN.db["minimap"][info[#info]] = value
				SN:PopUpReload()
			end,
		},
		size = {
			type = "range",
			name = L["Size of Minimap"],
			order = 4,
			min = 100, max = 275, step = 1,
			set = function(info, value) 
				SN.db["minimap"][info[#info]] = value
				Minimap:SetSize(value, value)
				MM.container:SetSize(value + 4, value + 4)
				MM:UpdateBuffFrame()
				SN:UpdateMover(MM.container)
			end,
		},
	},
}

local ignoreButtons = {
	"GameTimeframe",
	"HelpOpenTicketButton",
	"MMBox",
	"QueueStatusMinimapButton",
	"TimeManagerClockButton",
}

function GetMinimapShape() 
	return "SQUARE"
end

function MM:UpdateBuffFrame()
	BuffFrame:ClearAllPoints()
	BuffFrame:SetPoint("TOPRIGHT", MM.container, "TOPLEFT", -10, 0)
	BuffFrame_Update()
end

function MM:Initialize()
	if not SN.db["minimap"]["toggle"] then return end

	MM.container = CreateFrame("Frame", "MMBox", Minimap)
	MM.container:SetPoint(unpack(SN.db["frames"]["minimap"]))
	MM.container.db = "minimap"
	MM.container.displayName = "SNow_Minimap"
	SN:SetTemplate(MM.container)
	
	--Minimap:SetParent(MM.container)
	Minimap:SetMaskTexture("Interface\\ChatFrame\\ChatFrameBackground")
	Minimap:SetQuestBlobRingAlpha(0) 
	Minimap:SetArchBlobRingAlpha(0)
	
	--Fix spellbook taint
	ShowUIPanel(SpellBookFrame)
	HideUIPanel(SpellBookFrame)
	
	MinimapBorder:Hide()
	MinimapBorderTop:Hide()

	MinimapZoomIn:Hide()
	MinimapZoomOut:Hide()

	MiniMapVoiceChatFrame:Hide()

	MinimapNorthTag:SetTexture(nil)

	GameTimeFrame:Hide()

	MinimapZoneTextButton:Hide()

	MiniMapTracking:Hide()

	MiniMapMailFrame:ClearAllPoints()
	MiniMapMailFrame:SetPoint("TOPRIGHT", Minimap, 3, 4)
	MiniMapMailBorder:Hide()

	QueueStatusMinimapButton:ClearAllPoints()
	QueueStatusMinimapButton:SetPoint("BOTTOMRIGHT", Minimap, 3, 0)
	QueueStatusMinimapButtonBorder:Hide()
	QueueStatusFrame:SetClampedToScreen(true)

	MiniMapWorldMapButton:Hide()

	MiniMapInstanceDifficulty:ClearAllPoints()
	MiniMapInstanceDifficulty:SetParent(Minimap)
	MiniMapInstanceDifficulty:SetPoint("TOPLEFT", Minimap, "TOPLEFT", 0, 0)

	GuildInstanceDifficulty:ClearAllPoints()
	GuildInstanceDifficulty:SetParent(Minimap)
	GuildInstanceDifficulty:SetPoint("TOPLEFT", Minimap, "TOPLEFT", 0, 0)
	
	MiniMapChallengeMode:ClearAllPoints()
	MiniMapChallengeMode:SetParent(Minimap)
	MiniMapChallengeMode:SetPoint("TOPLEFT", Minimap, "TOPLEFT", 8, -8)
	
	if FeedbackUIButton then
		FeedbackUIButton:UnregisterAllEvents()
		FeedbackUIButton:Hide()
	end
	
	--PET JOURNAL TAINT FIX AS OF 5.1
	local info = UIPanelWindows['PetJournalParent']
	for name, value in pairs(info) do
		PetJournalParent:SetAttribute("UIPanelLayout-"..name, value)
	end	

	PetJournalParent:SetAttribute("UIPanelLayout-defined", true)

	Minimap:SetSize(SN.db["minimap"].size, SN.db["minimap"].size)
	MM.container:SetSize(Minimap:GetWidth(), Minimap:GetHeight())
	
	Minimap:ClearAllPoints()	
	Minimap:SetPoint("TOPLEFT", MM.container, "TOPLEFT", 1, -1)
	Minimap:SetPoint("BOTTOMRIGHT", MM.container, "BOTTOMRIGHT", -1, 1)
	
	if Minimap:GetFrameLevel() - 1 >= 0 then
		MM.container:SetFrameLevel(Minimap:GetFrameLevel() - 1)
	else
		MM.container:SetFrameLevel(0)
	end

	if TimeManagerClockButton then
		--TimeManagerClockButton:UnregisterAllEvents()
		--TimeManagerClockButton:Hide()
		TimeManagerClockButton:ClearAllPoints()
		TimeManagerClockButton:SetPoint("BOTTOM", Minimap, "BOTTOM", 0, -5)
	end
	
	MM:UpdateBuffFrame()
	
	MM.container.mover = SN:CreateMover(MM.container)

	MM:SetupMMButtonBar()
	
	MM:RegisterEvent("PLAYER_ENTERING_WORLD", "SetupMMButtonBar")
end

function MM:SetupMMButtonBar()
	MM:UnregisterEvent("PLAYER_ENTERING_WORLD")

	MM.ButtonBar = CreateFrame("Frame", "MinimapButtonBar", MM.container)
	MM.ButtonBar:SetFrameStrata("BACKGROUND")
	MM.ButtonBar:SetSize(MM.container:GetWidth(), 30)
	MM.ButtonBar:SetPoint("TOPRIGHT", MM.container, "BOTTOMRIGHT", 0, -2)
	MM:DelaySkinning()
end

function MM:Unlock()
	if not SN.db["minimap"]["toggle"] then return end
	Minimap:Hide()
	SN:UnlockFrame(MM.container)
end

function MM:Lock()
	if not SN.db["minimap"]["toggle"] then return end
	Minimap:Show()
	SN:LockFrame(MM.container)
	SN:UpdateMover(MM.container)
	MM.container:SetBackdrop({
		bgFile = SN.media.media.blankTex,
	})
	MM.container:SetBackdropColor(0, 0, 0, 0.7)
	MM:UpdateBuffFrame()
end

function MM:Reset()
	if not SN.db["minimap"]["toggle"] then 
		SN.db["frames"].minimap = nil
		SN.db["minimap"].size = nil
		return 
	end

	MM.container:ClearAllPoints()
	MM.container:SetPoint(unpack(SN.DF["profile"]["frames"].minimap))
	SN.db["frames"].minimap = nil
	
	Minimap:SetSize(SN.DF["profile"]["minimap"].size, SN.DF["profile"]["minimap"].size)
	MM.container:SetSize(Minimap:GetWidth() + 4, Minimap:GetHeight() + 4)
	SN.db["minimap"].size = nil
	
	SN:UpdateMover(MM.container)
	MM:UpdateBuffFrame()
end

function MM:ApplySettings()
	
end

function MM:UpdateLayout()
	local lastFrame, anchor1, anchor2, offsetX, offsetY
	for i = 1, #moveButtons do
		local frame =	_G[moveButtons[i]]
		frame:SetMovable(true)
		
		frame:SetParent(MM.ButtonBar)
		frame:SetMovable(false)
		frame:SetScript("OnDragStart", nil)
		frame:SetScript("OnDragStop", nil)
		
		frame:ClearAllPoints()
		frame:SetFrameStrata("LOW")
		frame:SetSize(28, 28)
		anchor1 = "RIGHT"
		anchor2 = "LEFT"
		offsetX = -2
		offsetY = 0
		
		if i == 1 then
			frame:SetPoint(anchor1, MM.ButtonBar, anchor1, 0, offsetY)
		elseif not lastFrame then
			frame:SetPoint(anchor1, MM.ButtonBar, anchor1, offsetX, offsetY)
		else
			frame:SetPoint(anchor1, lastFrame, anchor2, offsetX, offsetY)
		end
		lastFrame = frame

	end
end

function MM:SkinButton(button)
	if button == nil or button:GetName() == nil or (button:GetObjectType() ~= "Button") or not button:IsVisible() then return end
	
	local name = button:GetName()
	
	for i = 1, #ignoreButtons do
		if name == ignoreButtons[i] then return end
	end
				
	button:SetPushedTexture(nil)
	button:SetHighlightTexture(nil)
	button:SetDisabledTexture(nil)
	
	if name == "DBMMinimapButton" then button:SetNormalTexture("Interface\\Icons\\INV_Helmet_87") end
	if name == "SmartBuff_MiniMapButton" then button:SetNormalTexture(select(3, GetSpellInfo(12051))) end

	if not button.isSkinned then
		button:HookScript('OnClick', MM.UpdateLayout)

		for i = 1, button:GetNumRegions() do
			local region = select(i, button:GetRegions())
			button.original = {}
			button.original.Width, button.original.Height = button:GetSize()
			button.original.Point, button.original.relativeTo, button.original.relativePoint, button.original.xOfs, button.original.yOfs = button:GetPoint()
			button.original.Parent = button:GetParent()
			button.original.FrameStrata = button:GetFrameStrata()
			button:SetSize(30, 30)

			if button:HasScript("OnDragStart") then
				button.original.DragStart = button:GetScript("OnDragStart")
			end
			if button:HasScript("OnDragEnd") then
				button.original.DragEnd = button:GetScript("OnDragEnd")
			end
			
			if (region:GetObjectType() == "Texture") then
				local texture = region:GetTexture()
			
				if (texture and (texture:find("Border") or texture:find("Background") or texture:find("AlphaMask"))) then
					region:SetTexture(nil)
				else
					region:ClearAllPoints()
					region:SetSize(26, 26)
					region:SetPoint("CENTER", button)
					region:SetTexCoord( 0.1, 0.9, 0.1, 0.9 )
					region:SetDrawLayer( "ARTWORK" )
					if (name == "PS_MinimapButton") then
						region.SetPoint = function() end
					end
				end
			end
		end
		
		SN:SetTemplate(button)

		tinsert(moveButtons, name)
		button.isSkinned = true
	end
end

function MM:SkinMinimapButtons()
	MM:RegisterEvent("ADDON_LOADED", "DelaySkinning")

	for i = 1, Minimap:GetNumChildren() do
		MM:SkinButton(select(i, Minimap:GetChildren()))
	end
	MM:UpdateLayout()
end

function MM:DelaySkinning()
	MM:UnregisterEvent("ADDON_LOADED")

	SN:Delay(20, MM:SkinMinimapButtons())	
end

SN:RegisterModule(MM:GetName())