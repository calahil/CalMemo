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
        }
    }
}

function CalMemo:Frame(type, name, parent)
    local color = NORMAL_FONT_COLOR

    local f = CreateFrame(type.n, name, parent, type.t)
    f:SetPoint(type.p, parent, type.p, type.ox, type.oy)
    f:SetSize(type.x, type.y)

    if type.t == ft.titleFrame then
        f.TitleText:SetText(cm.name)
    end

    --The mover frame text
    f.value = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    f.value:SetPoint("CENTER")
    f.value:SetTextColor(color.r, color.g, color.b)
    f.value:SetText(name)
    --The name to display when the frame is being moved
    f.name = name

    return f
end

function CalMemo:GetMessage(info)
    return self.message
end

function CalMemo:SetMessage(info, value)
    self.message = value
end

function CalMemo:OnInitialize()
    LibStub("AceConfig-3.0"):RegisterOptionsTable(cm.name, options)
    self.optionsFrame = LibStub("AceConfigDialog-3.0"):AddToBlizOptions(cm.name, cm.name)
    self:RegisterChatCommand("calmemo", "SlashCommand")
    self:RegisterChatCommand("cm", "SlashCommand")
    self.message = "Welcome Home!"
    cm.mainFrame = CalMemo:Frame(ft.titleFrame, cm.name, UIParent)

    cm.mainFrame.btn = cm.addon:Frame(ft.button, "item", cm.mainFrame)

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
    local subzone = GetSubZoneText()
    self:Print(cm.name, ": New Zone=", GetZoneText(), subzone)
    if GetBindLoaction() == subzone then
        self:Print("Welcome Home!")
    end
end
