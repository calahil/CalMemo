local addonName, Engine = ...

---@class CalMemo : AceAddon-3.0, AceConsole-3.0, AceEvent-3.0, AceTimer-3.0
local CM = LibStub("AceAddon-3.0"):NewAddon(addonName, "AceConsole-3.0",
                                            "AceEvent-3.0", "AceTimer-3.0")

local Locale = LibStub("AceLocale-3.0"):GetLocale(addonName, false)

CM.strings = {}
CM.craftCount = 1

local GetSubZoneText = GetSubZoneText
local GetBindLocation = GetBindLocation
local GetZoneText = GetZoneText
local TomTom = _G["TomTom"]
local HBDPins = _G["HBDPins"]

CM.Options = {
    name = addonName,
    handler = CM,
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
        tasks = {}
    }
}

CM.StaticPopupDialogs["CALMEMO_INFO_DIALOG"] = {
    text = "%s",
    button1 = OKAY,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3
}

Engine[1] = CM
Engine[2] = Locale

function CM:Yell(msg)
    if CM.db.showOnScreen then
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

local function FindClosestTrainer(category)
    local mapID = C_Map.GetBestMapForUnit("player")
    if not mapID or not category then return nil end

    local pos = C_Map.GetPlayerMapPosition(mapID, "player")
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
        CM:Yell("CalMemo: No matching trainer for " .. tostring(data.memo) ..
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
    local mapID = C_Map.GetBestMapForUnit("player")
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
        for i = #CM.db.memos, 1, -1 do
            if CM.db.memos[i].category == matchedCategory then
                CM:Yell("Task: '" .. CM.db.memos[i].memo .. "' is complete")
                table.remove(CM.db.memos, i)
            end
        end
        CM.mainFrame.db:Flush()
        CM.mainFrame.db:InsertTable(CM.db.memos)

        if HBDPins then
            HBDPins:RemoveAllWorldMapIcons("CalMemo")
            HBDPins:RemoveAllMinimapIcons("CalMemo")
        end
    end
end)

function CalMemo:GetMessage(info) return CM.db.message end

function CalMemo:SetMessage(info, value) CM.db.message = value end

function CalMemo:IsShowOnScreen(info) return CM.db.showOnScreen end

function CalMemo:ToggleShowOnScreen(info, value) CM.db.showOnScreen = value end

function CalMemo:OnInitialize()

    self.db = LibStub("AceDB-3.0"):New("CalMemoDB", defaults, true)
    LibStub("AceConfig-3.0"):RegisterOptionsTable(addonName .. "_options",
                                                  CM.Options)
    self.optionsFrame = LibStub("AceConfigDialog-3.0"):AddToBlizOptions(
                            addonName .. "_options", addonName)

    local profiles = LibStub("AceDBOptions-3.0"):GetOptionsTable(self.db)

    LibStub("AceConfig-3.0"):RegisterOptionsTable(addonName .. "_Profiles",
                                                  profiles)

    LibStub("AceConfigDialog-3.0"):AddToBlizOptions(addonName .. "_Profiles",
                                                    "Profiles", "CalMemo")

    self:RegisterChatCommand("calmemo", "SlashCommand")
    self:RegisterChatCommand("cm", "SlashCommand")

    CM.db = self.db.profile

    CM.profTrainerDB = CleanTrainerTable(CM.profTrainers)
    CM.classTrainerDB = CleanTrainerTable(CM.classTrainers)

    CM.mainFrame = CM:Window(addonName .. " Trainer List", "main",
                             SetTrainerWaypoint)
    CM.taskFrame = CM:Window(addonName .. " Crafting List", "task",
                             function(data) return end)

    CM.taskFrame:Show()

    local LDB = LibStub("LibDataBroker-1.1")
    local LDBIcon = LibStub("LibDBIcon-1.0")

    local calMemoLDB = LDB:NewDataObject("CalMemo", {
        type = "launcher",
        text = "CalMemo",
        icon = "Interface\\AddOns\\CalMemo\\Media\\icon",
        OnClick = function(_, button)
            if button == "LeftButton" then
                if CM.mainFrame:IsShown() then
                    CM.mainFrame:Hide()
                else
                    CM.mainFrame:Show()
                end
            elseif button == "RightButton" then
                Settings.OpenToCategory(CM.optionsFrame.name)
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

    LDBIcon:Register("CalMemo", calMemoLDB, CM.db.minimap)

    CM:Print(CM.name, "Loaded!")
end

function CM:OnEnable()

    CM:LoadVars()

    for k, v in pairs(CM.blizzUI) do
        for index, value in ipairs(v) do CM:BlizzUI_Button(value) end
    end
    CM:RegisterEvent("ZONE_CHANGED", "OnZoneChanged")
    CM:RegisterEvent("ZONE_CHANGED_INDOORS", "OnZoneChanged")
    CM:RegisterEvent("ZONE_CHANGED_NEW_AREA", "OnZoneChanged")
    CM:RegisterEvent("PLAYER_ENTERING_WORLD", "OnZoneChanged")
    --[[ CM:RegisterEvent("BAG_UPDATE_DELAYED", "RefreshVisibleTreeNodes")
    CM:RegisterEvent("BANKFRAME_OPENED", "RefreshVisibleTreeNodes")
    CM:RegisterEvent("PLAYER_EQUIPMENT_CHANGED", "RefreshVisibleTreeNodes") ]]
end

function CM:OnDisable() end

function CM:SlashCommand(msg)
    if not msg or msg:trim() == "" then
        Settings.OpenToCategory(CM.optionsFrame.name)
    elseif msg == "show" then
        CM.mainFrame:Show()
    elseif msg == "clearMemos" then
        CM:Print("Clearing the Memos DB")
        -- ReloadUI()
    else
        CM:Print("no soup")
    end
end

function CM:OnZoneChanged()
    local zone = GetZoneText()
    local subzone = GetSubZoneText()
    local bindLocation = GetBindLocation()

    local mapID = C_Map.GetBestMapForUnit("player")

    if mapID and CM.profTrainerDB[mapID] then
        if CM.memos and CM.memos:GetSize() > 0 then CM.mainFrame:Show() end
    end

    --[[ Compare against both subzone and main zone (e.g. "Trade District" or "Stormwind City") ]]
    if bindLocation == subzone or (subzone == "" and bindLocation == zone) then
        CM:Yell(CM.db.message)
    else
        CM:Print("You have changed zones!", zone, subzone)
    end
end

