local CM, L, V, P, G = unpack(select(2, ...))
local MODNAME = "trainers"
local TM = CM:NewModule(MODNAME, "AceEvent-3.0", "AceHook-3.0")

local TomTom = _G["TomTom"]
local HBDPins = _G["HBDPins"]

StaticPopupDialogs["CALMEMO_TRAINER"] = {
    text = "You just leveled up and have spells to learn! Do you want to set a reminder to see a trainer?",
    button1 = YES,
    button2 = NO,
    OnAccept = function(self, data, data2)
        CM:AddMemo(CM.blizzUI.spells[1])
        print("User clicked Yes!")
    end,
    OnCancel = function(self, data, reason)
        if reason == "clicked" then print("User clicked No!") end
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3 -- Helps prevent UI taint with Blizzard popups
}

CM.trainerButtons = {}

CM.options.args.trainers = {
    type = "group",
    name = L["Trainer Module"],
    args = {
        enable = {
            order = 0,
            type = "toggle",
            name = L["Enable Trainer Module"],
            get = function(info)
                return CM.db.profile.trainers[info[#info]]
            end,
            set = function(info, value)
                CM.db.profile.trainers[info[#info]] = value
                if value then
                    CM:EnableModule(MODNAME)
                else
                    CM:DisableModule(MODNAME)
                end
            end
        },
        msg = {
            type = "input",
            name = L["Message"],
            desc = L["The message to be displayed when you get home."],
            usage = L["<Your Message>"],
            get = function() return CM.db.profile.trainers.message end,
            set = function(info, value)
                CM.db.profile.trainers.message = value
            end
        },
        showOnScreen = {
            type = "toggle",
            name = L["Show on Screen"],
            desc = L["Whether to show the message on screen or in chat when you get home."],
            get = function(info)
                return CM.db.profile.trainers[info[#info]]
            end,
            set = function(info, value)
                CM.db.profile.trainers[info[#info]] = value
            end
        }
    }
}

local function DecodeCoord(coord)
    local x = math.floor(coord / 10000) / 10000
    local y = (coord % 10000) / 10000
    return x, y
end

local function CleanTrainerTable(raw)
    local cleaned = {}
    if type(raw) ~= "table" then return cleaned end

    for mapID, nodes in pairs(raw) do
        cleaned[mapID] = {}
        for coord, info in pairs(nodes) do
            local x, y = DecodeCoord(coord)
            table.insert(cleaned[mapID], {
                npc = info.npc,
                name = info.name,
                class = info.class,
                prof = info.prof,
                tier = info.tier,
                title = info.title,
                side = info.side,
                kind = info.kind,
                x = x,
                y = y
            })
        end
    end
    return cleaned
end

local GetBestMapForUnit = C_Map.GetBestMapForUnit
local GetPlayerMapPosition = C_Map.GetPlayerMapPosition
local UnitFactionGroup = UnitFactionGroup
local UnitGUID = UnitGUID
local GetZoneText = GetZoneText
local GetSubZoneText = GetSubZoneText
local GetBindLocation = GetBindLocation

local function FindClosestTrainer(category)
    if not CM.profTrainerDB or not CM.classTrainerDB then return nil end

    local mapID = GetBestMapForUnit("player")
    if not mapID or not category then return nil end

    local pos = GetPlayerMapPosition(mapID, "player")
    local px, py = 0.5, 0.5
    if pos then px, py = pos:GetXY() end

    local sideCode = (UnitFactionGroup("player") == "Alliance") and "A" or "H"
    local candidates = {}

    -- 1. Check class trainers (data.category == p.class, e.g. "WARRIOR")
    local classList = CM.classTrainerDB[mapID]
    if classList then
        for _, entry in ipairs(classList) do
            if entry.side == sideCode and not entry.kind and entry.class ==
                category then table.insert(candidates, entry) end
        end
    end

    -- 2. Check profession trainers (data.category == "ALCHEMY", "COOKING", etc.)
    if #candidates == 0 then
        local profList = CM.profTrainerDB[mapID]
        if profList then
            local maxTier = 0
            for _, entry in ipairs(profList) do
                if entry.side == sideCode and entry.prof == category then
                    local t = entry.tier or 1
                    if t > maxTier then maxTier = t end
                end
            end

            for _, entry in ipairs(profList) do
                if entry.side == sideCode and entry.prof == category and
                    (entry.tier or 1) == maxTier then
                    table.insert(candidates, entry)
                end
            end
        end
    end

    -- 3. Pick the closest candidate by squared distance
    local closest, bestDistSq = nil, math.huge
    for _, entry in ipairs(candidates) do
        local dx = entry.x - px
        local dy = entry.y - py
        local distSq = (dx * dx) + (dy * dy)
        if distSq < bestDistSq then
            bestDistSq = distSq
            closest = entry
        end
    end

    return closest, mapID
end

local function SetTrainerWaypoint(data)
    local trainer, mapID = FindClosestTrainer(data.category)
    if not trainer then
        CM:Yell(L["CalMemo: No matching trainer for "] .. tostring(data.memo) ..
                    L[" in this city."])
        return
    end

    -- 1. Route to TomTom if installed
    if _G["TomTom"] then
        _G["TomTom"]:AddWaypoint(mapID, trainer.x, trainer.y, {
            title = trainer.name ..
                (trainer.title and (" (" .. trainer.title .. ")") or ""),
            persistent = false,
            minimap = true,
            world = true
        })
        return
    end

    -- 2. Fallback to HereBeDragons-Pins-2.0 (Classic Era)
    local HBDPins = LibStub and LibStub("HereBeDragons-Pins-2.0", true)
    if HBDPins then
        if not CM.worldPin then
            CM.worldPin = CreateFrame("Frame", nil, UIParent)
            CM.worldPin:SetSize(20, 20)
            CM.worldPin.tex = CM.worldPin:CreateTexture(nil, "OVERLAY")
            CM.worldPin.tex:SetAllPoints()

            CM.minimapPin = CreateFrame("Frame", nil, UIParent)
            CM.minimapPin:SetSize(16, 16)
            CM.minimapPin.tex = CM.minimapPin:CreateTexture(nil, "OVERLAY")
            CM.minimapPin.tex:SetAllPoints()
        end

        local icon = CM:GetTaskIcon(data)
        CM.worldPin.tex:SetTexture(icon)
        CM.minimapPin.tex:SetTexture(icon)
        CM.worldPin:Show()
        CM.minimapPin:Show()

        HBDPins:RemoveAllWorldMapIcons("CalMemo")
        HBDPins:RemoveAllMinimapIcons("CalMemo")
        HBDPins:AddWorldMapIconMap("CalMemo", CM.worldPin, mapID, trainer.x,
                                   trainer.y)
        HBDPins:AddMinimapIconMap("CalMemo", CM.minimapPin, mapID, trainer.x,
                                  trainer.y, true, true)

    end
    CM:Yell(string.format("CalMemo: %s is at %.1f, %.1f", trainer.name,
                          trainer.x * 100, trainer.y * 100))
end

local function UpdateTrainerFrameVisibility()
    local frame = CM.Frames.trainerFrame
    if not frame or not frame.db then return end

    local mapID = GetBestMapForUnit("player")
    local hasTrainers = mapID and
                            ((CM.profTrainerDB and CM.profTrainerDB[mapID]) or
                                (CM.classTrainerDB and CM.classTrainerDB[mapID]))
    if hasTrainers and frame.db:GetSize() > 0 then
        frame:Show()
    else
        frame:Hide()
    end
end

local function GetTargetNpcID()
    local guid = UnitGUID("npc")
    if not guid then return nil end
    local unitType, _, _, _, _, npcID = strsplit("-", guid)
    if unitType == "Creature" then return tonumber(npcID) end
    return nil
end

local trainerWatcher = CreateFrame("Frame")
trainerWatcher:SetScript("OnEvent", function()
    if not TM:IsEnabled() or not CM.classTrainerDB or not CM.profTrainerDB then
        return
    end

    -- WIP
    for i = GetNumTrainerServices(), 1, -1 do
        local name, rank, category, expanded = GetTrainerServiceInfo(i)
        CM:Print(name, rank, category, expanded)
        --if category == "available" then BuyTrainerService(i) end
    end
    --
    local npcID = GetTargetNpcID()
    if not npcID then return end

    local mapID = GetBestMapForUnit("player")
    if not mapID then return end

    local matchedCategory = nil

    local trainerLists = {}
    local classList = CM.classTrainerDB[mapID]
    local professionList = CM.profTrainerDB[mapID]
    if classList then trainerLists[#trainerLists + 1] = classList end
    if professionList then trainerLists[#trainerLists + 1] = professionList end

    for _, list in ipairs(trainerLists) do
        for _, entry in ipairs(list) do
            if entry.npc == npcID then
                matchedCategory = entry.class or entry.prof
                break
            end
        end
        if matchedCategory then break end
    end

    -- Remove matching memo and clear active pins
    if matchedCategory then
        for i = #CM.db.profile.memos, 1, -1 do
            if CM.db.profile.memos[i].category == matchedCategory then
                CM:Yell("Task: '" .. CM.db.profile.memos[i].memo ..
                            "' is complete")
                table.remove(CM.db.profile.memos, i)
            end
        end
        local frame = CM.Frames.trainerFrame
        if frame and frame.db then
            frame.db:Flush()
            frame.db:InsertTable(CM.db.profile.memos)
        end

        if HBDPins then
            HBDPins:RemoveAllWorldMapIcons("CalMemo")
            HBDPins:RemoveAllMinimapIcons("CalMemo")
        end
        UpdateTrainerFrameVisibility()
    end
end)

local function BlizzUI_Button(struct)
    local function CreateButton()
        if not TM:IsEnabled() then return end

        local parent = _G
        for key in string.gmatch(struct.frame, "[^%.]+") do
            parent = parent and parent[key]
        end

        if not parent then
            local rootName = struct.frame:match("^[^%.]+")
            local root = rootName and _G[rootName]
            if root and not struct.calMemoShowHooked then
                struct.calMemoShowHooked = true
                root:HookScript("OnShow", function()
                    if TM:IsEnabled() then CreateButton() end
                end)
            end
            return
        end

        if parent.CalMemoButton then return end

        local btnName = struct.frame:gsub("%.", "_") .. "_CalMemoButton"
        local btn = CreateFrame("Button", btnName, parent)
        btn:SetSize(32, 32)

        local icon = btn:CreateTexture(nil, "BACKGROUND")
        icon:SetAllPoints()

        -- INV_Scroll_07 (or "Interface\\Icons\\INV_Scroll_07")
        icon:SetTexture(134943)
        -- ButtonHilight-Square
        btn:SetHighlightTexture(130718, "ADD")
        -- UI-Quickslot-Depress
        btn:SetPushedTexture(130724)

        btn:SetPoint("TOPRIGHT", parent, "TOPRIGHT", struct.offset[1],
                     struct.offset[2])
        btn:SetFrameStrata("HIGH")

        btn:SetScript("OnClick", function()
            if not TM:IsEnabled() then return end

            local memo = {
                ["memo"] = struct.memo,
                ["category"] = struct.category,
                ["itemID"] = struct.itemID,
                ["subcategory"] = "ERRAND",
                ["ready"] = false,
                ["data"] = struct.data
            }

            CM:AddMemo(memo)
        end)

        parent.CalMemoButton = btn

        CM.trainerButtons[#CM.trainerButtons + 1] = parent.CalMemoButton

        parent.CalMemoButton:SetShown(TM:IsEnabled() and
                                          CM.db.profile.trainers.enable)
    end

    EventUtil.ContinueOnAddOnLoaded(struct.addon, CreateButton)
end

local function SetTrainerButtonsShown(shown)
    for _, button in ipairs(CM.trainerButtons) do button:SetShown(shown) end
end

local function OnButtonEnter(self)
    if not self.tooltipTitle then return end

    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText(self.tooltipTitle, 1, 0.82, 0)

    if #self.tooltipText > 0 then
        for i, k in ipairs(self.tooltipText) do
            GameTooltip:AddLine(self.tooltipText[i], 1, 1, 1, true)
        end

    end

    GameTooltip:Show()
end

local function OnButtonLeave(self) GameTooltip:Hide() end

local function SetupWindow(frame)
    frame.scrollView = CreateScrollBoxListLinearView()
    frame.scrollView:SetElementExtent(28)
    frame.scrollView:SetElementInitializer("Button", function(row, data)
        row:SetHeight(28)

        --[[ Create row widgets once when recycled ]]
        if not row.Initialized then
            row.Icon = row:CreateTexture(nil, "ARTWORK")
            row.Icon:SetSize(22, 22)
            row.Icon:SetPoint("LEFT", 10, 0)

            row.Text = row:CreateFontString(nil, "OVERLAY",
                                            "GameFontBlackMedium")
            row.Text:SetWordWrap(true)
            row.Text:SetPoint("LEFT", row.Icon, "RIGHT", 8, 0)
            row.Text:SetPoint("RIGHT", -34, 0)
            row.Text:SetJustifyH("LEFT")

            row.Highlight = row:CreateTexture(nil, "HIGHLIGHT")
            row.Highlight:SetPoint("TOPLEFT", row.Text, "TOPLEFT", 0, 0)
            row.Highlight:SetPoint("BOTTOMRIGHT", row.Text, "BOTTOMRIGHT", 0, 0)
            row.Highlight:SetTexture(
                "Interface\\QuestFrame\\UI-QuestTitleHighlight")
            row.Highlight:SetBlendMode("ADD")

            row.Initialized = true
        end

        --[[ Bind task data and local icon ]]
        local iconID = CM:GetTaskIcon(data)
        row.Icon:SetTexture(iconID)
        row.Text:SetText(data.memo)
        row.Text:SetTextColor(WHITE_FONT_COLOR:GetRGBA())

        row.tooltipTitle = CM.name
        row.tooltipText = {data.memo}
        row:SetScript("OnEnter", OnButtonEnter)
        row:SetScript("OnLeave", OnButtonLeave)
        row:SetScript("OnClick", function() SetTrainerWaypoint(data) end)
    end)
    ScrollUtil.InitScrollBoxListWithScrollBar(frame.scrollBox, frame.scrollBar,
                                              frame.scrollView)

    frame.db = CreateDataProvider()

    if #CM.db.profile.memos > 0 then
        frame.db:InsertTable(CM.db.profile.memos)
    end
    frame.scrollView:SetDataProvider(frame.db)
    frame:Hide()
end

local function Initialize()
    if TM.initialized then return end
    if not CM.profTrainerDB or not CM.classTrainerDB then
        CM:LoadTrainerVars()
        CM.profTrainerDB = CleanTrainerTable(CM.profTrainers)
        CM.classTrainerDB = CleanTrainerTable(CM.classTrainers)
    end

    if not CM.Frames.trainerFrame then
        CM.Frames.trainerFrame = CM:Window(L["CalMemo Trainer Window"])
        SetupWindow(CM.Frames.trainerFrame)
    end

    for _, group in pairs(CM.blizzUI) do
        for _, struct in ipairs(group) do BlizzUI_Button(struct) end
    end

    TM.initialized = true
end

local function OnZoneChanged(self, event, ...)
    local zone = GetZoneText()
    local subzone = GetSubZoneText()
    local bindLocation = GetBindLocation()
    UpdateTrainerFrameVisibility()

    --[[ Compare against both subzone and main zone (e.g. "Trade District" or "Stormwind City") ]]
    if bindLocation == subzone or (subzone == "" and bindLocation == zone) then
        CM:Yell(CM.db.profile.trainers.message)
    else
        CM:Print(L["You have changed zones!"], zone, subzone)
    end
end

local function OnLevelChanged(self, event, ...)
    local _, _, newLevel = ...

    local level = tonumber(newLevel) or UnitLevel("player")
    if CM:IsEven(level) then StaticPopup_Show("CALMEMO_TRAINER") end
end

function TM:OnEnable()
    Initialize()
    SetTrainerButtonsShown(CM.db.profile.trainers.enable)

    local frame = CM.Frames.trainerFrame
    frame:RegisterEvent("ZONE_CHANGED")
    frame:RegisterEvent("ZONE_CHANGED_INDOORS")
    frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    frame:RegisterEvent("PLAYER_LEVEL_UP")
    frame:SetScript("OnEvent", function(self, event, ...)
        if event == "PLAYER_LEVEL_UP" then
            OnLevelChanged(self, event, ...)
        else
            OnZoneChanged(self, event, ...)
        end
    end)
    trainerWatcher:RegisterEvent("TRAINER_SHOW")
    trainerWatcher:RegisterEvent("GOSSIP_SHOW")
    UpdateTrainerFrameVisibility()
end

function TM:OnDisable()
    SetTrainerButtonsShown(false)

    local frame = CM.Frames.trainerFrame
    if frame then
        frame:UnregisterAllEvents()
        frame:Hide()
    end
    trainerWatcher:UnregisterAllEvents()

    if HBDPins then
        HBDPins:RemoveAllWorldMapIcons("CalMemo")
        HBDPins:RemoveAllMinimapIcons("CalMemo")
    end
end

function TM:RefreshProfile()
    local frame = CM.Frames.trainerFrame
    if not frame or not frame.db then return end

    frame.db:Flush()
    frame.db:InsertTable(CM.db.profile.memos)
    UpdateTrainerFrameVisibility()
end

function CM:AddMemo(struct)
    if not TM:IsEnabled() then return end

    for i = #CM.db.profile.memos, 1, -1 do
        if CM.db.profile.memos[i].category == struct.category then
            StaticPopup_Show("CALMEMO_INFO_DIALOG",
                             L["You already added this Memo."])
            return
        end
    end

    CM.db.profile.memos[#CM.db.profile.memos + 1] = struct
    CM.Frames.trainerFrame.db:Insert(struct)
    UpdateTrainerFrameVisibility()
    CM:Yell(L["Memo Added!"])
end
