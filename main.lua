local addonName, cm = ...

cm.name = addonName

---@class CalMemo : AceAddon-3.0, AceConsole-3.0, AceEvent-3.0
_G.CalMemo = LibStub("AceAddon-3.0"):NewAddon(cm.name, "AceConsole-3.0",
                                              "AceEvent-3.0")

cm.strings = {}

local GetSubZoneText = GetSubZoneText
local GetBindLocation = GetBindLocation
local GetZoneText = GetZoneText
local TomTom = _G["TomTom"]
local HBDPins = _G["HBDPins"]

local options = {
    name = addonName,
    handler = CalMemo,
    type = "group",
    args = {
        msg = {
            type = "input",
            name = "Message",
            desc = "The message to be displayed when you get home.",
            usage = "<Your Message>",
            get = "GetMessage",
            set = "SetMessage"
        },
        showOnScreen = {
            type = "toggle",
            name = "Show on Screen",
            desc = "IsShowOnScreen",
            get = "IsShowOnScreen",
            set = "ToggleShowOnScreen"
        }
    }
}

local defaults = {
    profile = {
        message = "Welcome Home!",
        showOnScreen = true,
        minimap = {hide = false},
        player = {name = "", class = "", race = "", prof1 = "", prof2 = ""},
        memos = {},
    }
}

StaticPopupDialogs["CALMEMO_INFO_DIALOG"] = {
    text = "%s",
    button1 = OKAY,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3
}

function CalMemo:Yell(msg)
    if cm.db.showOnScreen then
        UIErrorsFrame:AddMessage(msg, 1, 1, 1)
    else
        self:Print(msg)
    end
end

local function DecodeCoord(coord)
    local x = math.floor(coord / 10000) / 10000
    local y = (coord % 10000) / 10000
    return x, y
end

local function CleanTrainerTable(raw)
    local cleaned = {}
    for mapID, nodes in pairs(raw) do
        cleaned[mapID] = {}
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
    end
    return cleaned
end

function CalMemo:GetTaskIcon(struct)
    if struct.category == "CLASS" then
        if cm.char.class then
            return cm.icons[cm.char.class] or cm.icons["CLASS"]
        end
    end

    if struct.subcategory == "CRAFT" then
        return C_Item.GetItemIconByID(struct.itemID)
    end
    return cm.icons[struct.category] or cm.icons["DEFAULT"]
end

local function FindClosestTrainer(category)
    local mapID = C_Map.GetBestMapForUnit("player")
    if not mapID or not category then return nil end

    local pos = C_Map.GetPlayerMapPosition(mapID, "player")
    local px, py = 0.5, 0.5
    if pos then px, py = pos:GetXY() end

    local sideCode = (UnitFactionGroup("player") == "Alliance") and "A" or "H"
    local candidates = {}

    -- 1. Check class trainers (data.category == p.class, e.g. "WARRIOR")
    local classList = cm.classTrainerDB[mapID]
    if classList then
        for _, entry in ipairs(classList) do
            if entry.side == sideCode and not entry.kind and entry.class ==
                category then table.insert(candidates, entry) end
        end
    end

    -- 2. Check profession trainers (data.category == "ALCHEMY", "COOKING", etc.)
    if #candidates == 0 then
        local profList = cm.profTrainerDB[mapID]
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
        CalMemo:Yell(
            "CalMemo: No matching trainer for " .. tostring(data.memo) ..
                " in this city.")
        return
    end

    -- 1. Route to TomTom if installed
    if TomTom then
        TomTom:AddWaypoint(mapID, trainer.x, trainer.y, {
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
        if not cm.worldPin then
            cm.worldPin = CreateFrame("Frame", nil, UIParent)
            cm.worldPin:SetSize(20, 20)
            cm.worldPin.tex = cm.worldPin:CreateTexture(nil, "OVERLAY")
            cm.worldPin.tex:SetAllPoints()

            cm.minimapPin = CreateFrame("Frame", nil, UIParent)
            cm.minimapPin:SetSize(16, 16)
            cm.minimapPin.tex = cm.minimapPin:CreateTexture(nil, "OVERLAY")
            cm.minimapPin.tex:SetAllPoints()
        end

        local icon = CalMemo:GetTaskIcon(data)
        cm.worldPin.tex:SetTexture(icon)
        cm.minimapPin.tex:SetTexture(icon)
        cm.worldPin:Show()
        cm.minimapPin:Show()

        HBDPins:RemoveAllWorldMapIcons("CalMemo")
        HBDPins:RemoveAllMinimapIcons("CalMemo")
        HBDPins:AddWorldMapIconMap("CalMemo", cm.worldPin, mapID, trainer.x,
                                   trainer.y)
        HBDPins:AddMinimapIconMap("CalMemo", cm.minimapPin, mapID, trainer.x,
                                  trainer.y, true, true)

    end
    CalMemo:Yell(string.format("CalMemo: %s is at %.1f, %.1f", trainer.name,
                               trainer.x * 100, trainer.y * 100))
end

local function GetTargetNpcID()
    local guid = UnitGUID("npc")
    if not guid then return nil end
    local unitType, _, _, _, _, npcID = strsplit("-", guid)
    if unitType == "Creature" then return tonumber(npcID) end
    return nil
end

local trainerWatcher = CreateFrame("Frame")
trainerWatcher:RegisterEvent("TRAINER_SHOW")
trainerWatcher:RegisterEvent("GOSSIP_SHOW")
trainerWatcher:SetScript("OnEvent", function()
    local npcID = GetTargetNpcID()
    if not npcID then return end

    -- Look up the NPC's class or prof in your cleaned tables for the current map
    local mapID = C_Map.GetBestMapForUnit("player")
    local matchedCategory = nil

    for _, tbl in ipairs({cm.classTrainerDB[mapID], cm.profTrainerDB[mapID]}) do
        if tbl then
            for _, entry in ipairs(tbl) do
                if entry.npc == npcID then
                    matchedCategory = entry.class or entry.prof
                    break
                end
            end
        end
        if matchedCategory then break end
    end

    -- Remove matching memo and clear active pins
    if matchedCategory then
        for i = #cm.db.memos, 1, -1 do
            if cm.db.memos[i].category == matchedCategory then
                CalMemo:Yell("Task: '" .. cm.db.memos[i].memo .. "' is complete")
                table.remove(cm.db.memos, i)
            end
        end
        cm.mainFrame.db:Flush()
        cm.mainFrame.db:InsertTable(cm.db.memos)

        if HBDPins then
            HBDPins:RemoveAllWorldMapIcons("CalMemo")
            HBDPins:RemoveAllMinimapIcons("CalMemo")
        end
    end
end)

function CalMemo:GetMessage(info) return cm.db.message end

function CalMemo:SetMessage(info, value) cm.db.message = value end

function CalMemo:IsShowOnScreen(info) return cm.db.showOnScreen end

function CalMemo:ToggleShowOnScreen(info, value) cm.db.showOnScreen = value end

function CalMemo:AddMemo(struct)
    for i = #cm.db.memos, 1, -1 do
        if cm.db.memos[i].category == struct.category then
            StaticPopup_Show("CALMEMO_INFO_DIALOG",
                             "You already added this Memo.")
            return
        end
    end
    local new_struct = {
            ["memo"] = struct.memo,
            ["category"] = struct.category,
            ["itemID"] = struct.itemID,
            ["subcategory"] = struct.subcategory,
            ["data"] = struct.data}

    cm.db.memos[#cm.db.memos + 1] = new_struct
    cm.mainFrame.db:Insert(new_struct)
    CalMemo:Yell("Memo Added!")
end

function CalMemo:OnInitialize()

    self.db = LibStub("AceDB-3.0"):New("CalMemoDB", defaults, true)
    LibStub("AceConfig-3.0"):RegisterOptionsTable(cm.name .. "_options", options)
    self.optionsFrame = LibStub("AceConfigDialog-3.0"):AddToBlizOptions(
                            cm.name .. "_options", cm.name)

    local profiles = LibStub("AceDBOptions-3.0"):GetOptionsTable(self.db)

    LibStub("AceConfig-3.0"):RegisterOptionsTable(cm.name .. "_Profiles",
                                                  profiles)

    LibStub("AceConfigDialog-3.0"):AddToBlizOptions(cm.name .. "_Profiles",
                                                    "Profiles", "CalMemo")

    self:RegisterChatCommand("calmemo", "SlashCommand")
    self:RegisterChatCommand("cm", "SlashCommand")

    cm.db = self.db.profile

    cm.profTrainerDB = CleanTrainerTable(cm.profTrainers)
    cm.classTrainerDB = CleanTrainerTable(cm.classTrainers)

    cm.mainFrame = CalMemo:Window(cm.name .. " City List", "main", SetTrainerWaypoint)
    cm.taskFrame = CalMemo:Window(cm.name .. " World List", "task", function(data) return end)

    cm.taskFrame:Show()

    local LDB = LibStub("LibDataBroker-1.1")
    local LDBIcon = LibStub("LibDBIcon-1.0")

    local calMemoLDB = LDB:NewDataObject("CalMemo", {
        type = "launcher",
        text = "CalMemo",
        icon = "Interface\\AddOns\\CalMemo\\Media\\icon",
        OnClick = function(_, button)
            if button == "LeftButton" then
                if cm.mainFrame:IsShown() then
                    cm.mainFrame:Hide()
                else
                    cm.mainFrame:Show()
                end
            elseif button == "RightButton" then
                Settings.OpenToCategory(self.optionsFrame.name)
            end
        end,
        OnTooltipShow = function(tooltip)
            tooltip:AddLine("CalMemo")
            tooltip:AddLine(" ")
            tooltip:AddLine("|cffeda55fLeft-Click|r to toggle memo window.", 1,
                            1, 1)
            tooltip:AddLine("|cffeda55fRight-Click|r to open addon settings.",
                            1, 1, 1)
        end
    })

    LDBIcon:Register("CalMemo", calMemoLDB, cm.db.minimap)

    --[[ Main Frame ]]
    
    --[[ cm.mainFrame = CreateFrame("Frame", cm.name, UIParent,
                               "BasicFrameTemplateWithInset")
    cm.mainFrame:SetSize(340, 440)
    cm.mainFrame:SetPoint("TOPLEFT")
    cm.mainFrame:SetMovable(true)
    cm.mainFrame:EnableMouse(true)
    cm.mainFrame:RegisterForDrag("LeftButton")
    cm.mainFrame:SetScript("OnDragStart",
                           function(self, button) self:StartMoving() end)
    cm.mainFrame:SetScript("OnDragStop",
                           function(self) self:StopMovingOrSizing() end)

    cm.mainFrame.TitleText:SetText(addonName)

    local inset = cm.mainFrame

    local parchment = inset:CreateTexture(nil, "BACKGROUND", nil, 2)
    parchment:SetPoint("TOPLEFT", inset, "TOPLEFT", 3, -26)
    parchment:SetPoint("BOTTOMRIGHT", inset, "BOTTOMRIGHT", -30, 3)
    parchment:SetAtlas("QuestBG-Parchment")

    -- Scroll Box
    cm.scrollBox = CreateFrame("Frame", nil, inset, "WowScrollBoxList")
    cm.scrollBox:SetPoint("TOPLEFT", inset, "TOPLEFT", 6, -52)
    cm.scrollBox:SetPoint("BOTTOMRIGHT", inset, "BOTTOMRIGHT", 0, 8)

    -- Scroll Bar
    cm.scrollBar = CreateFrame("EventFrame", nil, inset, "MinimalScrollBar")
    cm.scrollBar:SetPoint("TOPLEFT", cm.scrollBox, "TOPRIGHT", -22, 26)
    cm.scrollBar:SetPoint("BOTTOMLEFT", cm.scrollBox, "BOTTOMRIGHT", -22, 0)

    -- Scroll View
    cm.scrollView = CreateScrollBoxListLinearView()
    cm.scrollView:SetElementExtent(28)
    cm.scrollView:SetElementInitializer("Button", function(row, data)
        row:SetHeight(28)

        -- Create row widgets once when recycled
        if not row.Initialized then
            row.Icon = row:CreateTexture(nil, "ARTWORK")
            row.Icon:SetSize(22, 22)
            row.Icon:SetPoint("LEFT", 10, 0)

            row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontBlackMedium")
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

        -- Bind task data and local icon
        local iconID = CalMemo:GetTaskIcon(data)
        row.Icon:SetTexture(iconID)
        row.Text:SetText(data.memo)

        row.tooltipTitle = cm.name
        row.tooltipText = data.memo
        row:SetScript("OnEnter", OnButtonEnter)
        row:SetScript("OnLeave", OnButtonLeave)
        row:SetScript("OnClick", function() SetTrainerWaypoint(data) end)
    end)
    
    ScrollUtil.InitScrollBoxListWithScrollBar(cm.scrollBox, cm.scrollBar,
                                              cm.scrollView)

    cm.memos = CreateDataProvider()

    if #cm.db.memos > 0 then cm.memos:InsertTable(cm.db.memos) end

    cm.scrollView:SetDataProvider(cm.memos) ]]
    self:Print(cm.name, "Loaded!")
    --cm.mainFrame:Hide()
end

function CalMemo:OnEnable()

    CalMemo:LoadVars()

    for k, v in pairs(cm.blizzUI) do
        for index, value in ipairs(v) do CalMemo:BlizzUI_Button(value) end
    end
    self:RegisterEvent("ZONE_CHANGED", "OnZoneChanged")
    self:RegisterEvent("ZONE_CHANGED_INDOORS", "OnZoneChanged")
    self:RegisterEvent("ZONE_CHANGED_NEW_AREA", "OnZoneChanged")
    self:RegisterEvent("PLAYER_ENTERING_WORLD", "OnZoneChanged")
end

function CalMemo:OnDisable() end

function CalMemo:SlashCommand(msg)
    if not msg or msg:trim() == "" then
        Settings.OpenToCategory(self.optionsFrame.name)
    elseif msg == "show" then
        cm.mainFrame:Show()
    elseif msg == "clearMemos" then
        CalMemo:Print("Clearing the Memos DB")
        cm.db.memos = table.wipe(cm.db.memos)
        cm.memos:Flush()
        -- ReloadUI()
    else
        self:Print("no soup")
    end
end

function CalMemo:OnZoneChanged()
    local zone = GetZoneText()
    local subzone = GetSubZoneText()
    local bindLocation = GetBindLocation()

    local mapID = C_Map.GetBestMapForUnit("player")

    if mapID and cm.profTrainerDB[mapID] then
        if cm.memos and cm.memos:GetSize() > 0 then cm.mainFrame:Show() end
    end

    --[[ Compare against both subzone and main zone (e.g. "Trade District" or "Stormwind City") ]]
    if bindLocation == subzone or (subzone == "" and bindLocation == zone) then
        CalMemo:Yell(cm.db.message)
    else
        self:Print("You have changed zones!", zone, subzone)
    end
end

