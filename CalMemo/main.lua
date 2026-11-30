local addonName, cm = ...

cm.name = addonName

CalMemo = LibStub("AceAddon-3.0"):NewAddon(cm.name, "AceConsole-3.0", "AceEvent-3.0")

cm.addon = CalMemo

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
local GetZoneText = GetZoneText
local GetBindLoaction = GetBindLoaction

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
        memos = {
            "Item 1",
            "Item 2",
            "Item 3",
            "Item 4",
            "Item 5",
            "Note that t[0] is never reached because it starts counting at [1], t['four'] is never reached because it is not an array index, and t[5] is never reached because the iterator ceases when it checks t[4] and finds a nil value.",
            "Item 7",
            "Item 8",
            "Item 9",
            "Item 10",
            "Item 11",
        },
	},
}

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

function CalMemo:OnInitialize()

    self.db = LibStub("AceDB-3.0"):New("CalMemoDB", defaults)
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

    --[[ cm.itemFrame = CalMemo:Frame({
        type = "Frame",
        template = "",
        name = "itemFrame",
        parent = cm.mainFrame,
        size = { 264, 252 },
        point = "TOPLEFT",
        offset = { 4, -26 },
    })

    cm.scrollFrame = CalMemo:Frame({
        type = "ScrollFrame",
        name = "scrollFrame",
        parent = cm.itemFrame,
        template = "ScrollFrameTemplate",
        size = { cm.itemFrame:GetWidth(), cm.itemFrame:GetHeight() },
        point = "TOPLEFT",
        offset = { 4, -10 },
    })

    cm.itemsScroller = CalMemo:Frame({
        type = "Frame",
        name = "itemsScroller",
        parent = cm.scrollFrame,
        template = "",
        size = { cm.itemFrame:GetWidth(), cm.itemFrame:GetHeight() },
        point = "TOPLEFT",
        offset = { 4, -4 },
    }) ]]

    cm.scrollFrame:SetScrollChild(cm.itemsScroller)

    cm.itemsScroller.items = {}

    for index, value in ipairs(self.db.profile.memos) do
        cm.itemsScroller.items[index] = CalMemo:CreateItem(cm.itemsScroller, value)
    end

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
    else
        self:Print("no soup")
    end
end

function CalMemo:ZONE_CHANGED()
    if GetBindLoaction() == GetSubZoneText() then
        UIErrorsFrame:AddMessage(self.db.profile.message, 1, 1, 1)
    else
        self:Print(self.db.profile.message)
    end
end
