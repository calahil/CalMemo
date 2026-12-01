local addonName, cm = ...

cm.name = addonName

CalMemo = LibStub("AceAddon-3.0"):NewAddon(cm.name, "AceConsole-3.0", "AceEvent-3.0")

cm.addon = CalMemo
cm.strings = {}

local ft = {
    button = {
        n = "Button",
        t = "UIPanelButtonTemplate",
        x = 244,
        y = 25,
        p = "TOPLEFT",
        ox = 3,
        oy = -25,
    },
    titleFrame = {
        n = "Frame",
        t = "BasicFrameTemplateWithInset",
        x = 250,
        y = 150,
        p = "TOPLEFT",
        ox = 0,
        oy = 0,
    },
}

local GetSubZoneText = GetSubZoneText
local GetBindLocation = GetBindLocation
local GetZoneText = GetZoneText

local NORMAL_FONT_COLOR = NORMAL_FONT_COLOR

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
            set = "SetMessage",
        },
        showOnScreen = {
            type = "toggle",
            name = "Show on Screen",
            desc = "IsShowOnScreen",
            get = "IsShowOnScreen",
            set = "ToggleShowOnScreen"
        },
    }
}

local defaults = {
        profile = {
            message = "Welcome Home!",
            showOnScreen = true,
            memos = {},
        },
    }


    --[[ local function AddSpellbookButton()
    local spellBook = PlayerSpellsFrame and PlayerSpellsFrame.SpellBookFrame
    if not spellBook or spellBook.MyCustomButton then return end

    local btn = CreateFrame("Button", "MyAddonSpellbookButton", spellBook, "UIPanelButtonTemplate")
    btn:SetSize(110, 24)
    btn:SetText("My Button")

    btn:SetPoint("TOPRIGHT", PlayerSpellsFrame, "TOPRIGHT", -32, -2)

    btn:SetScript("OnClick", function(self, mouseButton)
        print("Spellbook button clicked!")
    end)

    spellBook.MyCustomButton = btn
end

kEventUtil.ContinueOnAddOnLoaded("Blizzard_PlayerSpells", AddSpellbookButton)
]]


function CalMemo:GetMessage(info)
    return self.db.profile.message
end

function CalMemo:SetMessage(info, value)
    self.db.profile.message = value
end

function CalMemo:IsShowOnScreen(info)
    return self.db.profile.showOnScreen
end

function CalMemo:ToggleShowOnScreen(info, value)
    self.db.profile.showOnScreen = value
end

function CalMemo:AddMemo(memo)
    self.db.profile.memos[#self.db.profile.memos+1] = memo

    cm.itemsScroller.items[#cm.itemsScroller.items+1] = CalMemo:CreateItem(cm.itemsScroller, memo)
end

function CalMemo:OnInitialize()
    self.db = LibStub("AceDB-3.0"):New("CalMemoDB", defaults, true)
    LibStub("AceConfig-3.0"):RegisterOptionsTable(cm.name .. "_options", options)
    self.optionsFrame = LibStub("AceConfigDialog-3.0"):AddToBlizOptions(cm.name .. "_options", cm.name)

    local profiles = LibStub("AceDBOptions-3.0"):GetOptionsTable(self.db)

    LibStub("AceConfig-3.0"):RegisterOptionsTable(cm.name .. "_Profiles", profiles)

    LibStub("AceConfigDialog-3.0"):AddToBlizOptions(cm.name .. "_Profiles", "Profiles", "CalMemo")

    self:RegisterChatCommand("calmemo", "SlashCommand")
    self:RegisterChatCommand("cm", "SlashCommand")

    self.message = "Welcome Home!"
    self.showOnScreen = true

    cm.mainFrame = CalMemo:Frame({
        type = "Frame",
        name = cm.name,
        template = "BasicFrameTemplateWithInset",
        size = { 300, 300 },
        point = "TOPLEFT",
        offset = { 0, 0 },
    })

    cm.mainFrame:SetMovable(true)
    cm.mainFrame:EnableMouse(true)
    cm.mainFrame:RegisterForDrag("LeftButton")
    cm.mainFrame:SetScript("OnDragStart", function(self, button)
        self:StartMoving()
    end)
    cm.mainFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
    end)

    cm.scrollFrame = CalMemo:Frame({
        type = "ScrollFrame",
        name = "scrollFrame",
        parent = cm.mainFrame,
        template = "ScrollFrameTemplate",
        size = { cm.mainFrame:GetWidth() - 36, cm.mainFrame:GetHeight() - 60 },
        point = "TOPLEFT",
        offset = { 4, -40 },
    })

    cm.itemsScroller = CalMemo:Frame({
        type = "Frame",
        name = "itemsScroller",
        parent = cm.scrollFrame,
        template = "",
        size = { cm.scrollFrame:GetWidth(), cm.scrollFrame:GetHeight() },
        point = "TOPLEFT",
        offset = { 0, 0 },
    })

    cm.scrollFrame:SetScrollChild(cm.itemsScroller)

    cm.itemsScroller.items = {}

    if #self.db.profile.memos == 0 then
        for i = 1, 10 do
            self.db.profile.memos[i] = "item" .. i
        end
    end

    for index, value in ipairs(self.db.profile.memos) do
        cm.itemsScroller.items[index] = CalMemo:CreateItem(cm.itemsScroller, value)
    end

    CalMemo:BlizzUI_Button(Blizzard_PlayerSpells, PlayerSpellsFrame.SpellBookFrame)
    CalMemo:BlizzUI_Button(Blizzard_PlayerSpells)
    --[[ local f = CreateFrame("Frame")
    f:RegisterEvent("ADDON_LOADED")
    f:SetScript("OnEvent", function(self, event, addonName)
        if addonName == "Blizzard_PlayerSpells" or PlayerSpellsFrame then
            self:UnregisterEvent("ADDON_LOADED")

            if not PlayerSpellsFrame then
                print("Debug: PlayerSpellsFrame is nil")
                return
            end

            local parent = PlayerSpellsFrame.SpellBookFrame or PlayerSpellsFrame
            if parent.MyCustomButton then return end

            local btn = CreateFrame("Button", "MyAddonSpellbookButton", parent, "UIPanelButtonTemplate")
            btn:SetSize(110, 24)
            btn:SetText("Add to List")
            btn:SetPoint("TOPRIGHT", PlayerSpellsFrame, "TOPRIGHT", -32, -100)
            btn:SetFrameStrata("HIGH")

            btn:SetScript("OnClick", function()
                print("Spellbook button clicked!")
                CalMemo:AddMemo(cm.strings["Spellbook"])
            end)

            parent.MyCustomButton = btn
        end
    end) ]]

    self:Print(cm.name, "Loaded!")
end

function CalMemo:OnEnable()
    self:RegisterEvent("ZONE_CHANGED")
end

function CalMemo:OnDisable()
end

function CalMemo:SlashCommand(msg)
    if not msg or msg:trim() == "" then
        Settings.OpenToCategory(self.optionsFrame.name)
    elseif msg == "show" then
        cm.mainFrame:Show()
    else
        self:Print("no soup")
    end
end

function CalMemo:ZONE_CHANGED()
    local subzone = GetSubZoneText()

    if GetBindLocation() == subzone then
        UIErrorsFrame:AddMessage(self.db.profile.message, 1, 1, 1)
    else
        self:Print("You have changed zones!", GetZoneText(), subzone)
    end
end
