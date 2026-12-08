local CM, L, V, P, G = unpack(select(2, ...))
local MODNAME = "trainers"
local TM = CM:NewModule(MODNAME, "AceEvent-3.0", "AceHook-3.0")

local TomTom = _G["TomTom"]
local HBDPins = _G["HBDPins"]
local trainers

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
            get = function(info)
                return CM.db.profile.trainers[info[#info]]
            end,
            set = function(info, value)
                CM.db.profile.trainers[info[#info]] = value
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

local GetBestMapForUnit = C_Map.GetBestMapForUnit
local GetPlayerMapPosition = C_Map.GetPlayerMapPosition
local UnitFactionGroup = UnitFactionGroup
local UnitGUID = UnitGUID
local GetZoneText = GetZoneText
local GetSubZoneText = GetSubZoneText
local GetBindLocation = GetBindLocation

local function FindClosestTrainer(category)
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
    local mapID = GetBestMapForUnit("player")
    local matchedCategory = nil

    for _, tbl in ipairs({CM.classTrainerDB[mapID], CM.profTrainerDB[mapID]}) do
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
        for i = #CM.db.profile.memos, 1, -1 do
            if CM.db.profile.memos[i].category == matchedCategory then
                CM:Yell("Task: '" .. CM.db.profile.memos[i].memo .. "' is complete")
                table.remove(CM.db.profile.memos, i)
            end
        end
        CM.trainerFrame.db:Flush()
        CM.trainerFrame.db:InsertTable(CM.db.profile.memos)

        if HBDPins then
            HBDPins:RemoveAllWorldMapIcons("CalMemo")
            HBDPins:RemoveAllMinimapIcons("CalMemo")
        end
    end
end)

local function OnZoneChanged()
    local zone = GetZoneText()
    local subzone = GetSubZoneText()
    local bindLocation = GetBindLocation()

    local mapID = GetBestMapForUnit("player")

    if mapID and CM.profTrainerDB[mapID] then
        if CM.Frames.trainerFrame.db and CM.Frames.trainerFrame.db:GetSize() > 0 then CM.Frames.trainerFrame:Show() end
    end

    --[[ Compare against both subzone and main zone (e.g. "Trade District" or "Stormwind City") ]]
    if bindLocation == subzone or (subzone == "" and bindLocation == zone) then
        CM:Yell(CM.db.message)
    else
        CM:Print(L["You have changed zones!"], zone, subzone)
    end
end

local function BlizzUI_Button(struct)
    EventUtil.ContinueOnAddOnLoaded(struct.addon, function()
        -- Resolve nested frame paths (e.g., "PlayerSpellsFrame.SpellBookFrame")
        local parent = _G
        for key in string.gmatch(struct.frame, "[^%.]+") do
            parent = parent and parent[key]
        end

        if not parent then
            print("Debug:", struct.frame, "not found in", struct.addon)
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

        if CM.db.profile.trainers.enable then
            parent.CalMemoButton:Show()
        else
            parent.CalMemoButton:Hide()
        end
    end)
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

        row.tooltipTitle = CM.name
        row.tooltipText = {data.memo}
        row:SetScript("OnEnter", OnButtonEnter)
        row:SetScript("OnLeave", OnButtonLeave)
        row:SetScript("OnClick", function() SetTrainerWaypoint() end)
    end)
    ScrollUtil.InitScrollBoxListWithScrollBar(frame.scrollBox, frame.scrollBar,
                                              frame.scrollView)

    frame.db = CreateDataProvider()

    if #CM.db.profile.memos > 0 then frame.db:InsertTable(CM.db.profile.memos) end
    frame.scrollView:SetDataProvider(frame.db)
    frame:Hide()
end

function TM:Initialize()

    if not CM.profTrainerDB or not CM.classTrainerDB then
        CM.profTrainerDB = CleanTrainerTable(CM.profTrainers)
        CM.classTrainerDB = CleanTrainerTable(CM.classTrainers)
    end

end

function TM:OnEnable()
    if not CM.varsLoaded then
        CM:LoadTrainerVars()
        CM.varsLoaded = true
    end

    CM.Frames.trainerFrame = CM:Window(CM.name .. " Trainer List")

    SetupWindow(CM.Frames.trainerFrame)

    if not CM.trainerButtons then
        for _, struct in pairs(CM.blizzUI) do BlizzUI_Button(struct) end
    end

    CM.Frames.trainerFrame:RegisterEvent("ZONE_CHANGED", OnZoneChanged)
    CM.Frames.trainerFrame:RegisterEvent("ZONE_CHANGED_INDOORS", OnZoneChanged)
    CM.Frames.trainerFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA", OnZoneChanged)
    CM.Frames.trainerFrame:RegisterEvent("PLAYER_ENTERING_WORLD", OnZoneChanged)
end

function TM:OnDisable()
    CM.Frames.trainerFrame:UnregisterAllEvents()

    if HBDPins then
        HBDPins:RemoveAllWorldMapIcons("CalMemo")
        HBDPins:RemoveAllMinimapIcons("CalMemo")
    end
end

function CM:AddMemo(struct)
    for i = #CM.db.profile.memos, 1, -1 do
        if CM.db.profile.memos[i].category == struct.category then
            StaticPopup_Show("CALMEMO_INFO_DIALOG",
                             L["You already added this Memo."])
            return
        end
    end

    CM.db.profile.memos[#CM.db.profile.memos + 1] = struct
    CM.Frames.trainerFrame.db:Insert(struct)
    CM:Yell(L["Memo Added!"])
end

CM:RegisterModule(TM:GetName())
