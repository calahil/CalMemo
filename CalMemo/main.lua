local addonName, cm = ...

CalMemo = LibStub("AceAddon-3.0"):NewAddon(addonName, "AceConsole-3.0", "AceEvent-3.0")

cm.name = addonName
cm.addon = CalMemo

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

function CalMemo:Frame(type, name, parent, template)
    CalMemo:Print(type, name, parent, template)
    local color = NORMAL_FONT_COLOR
    CalMemo:Print("Made it here before crashing")
    local f = CreateFrame(type, name, parent, template)
    f:SetPoint("TOPLEFT")
    f:SetSize(250, 150)

    CalMemo:Print("Frame created")

    CalMemo:Print("Backdrop set")
    f.TitleText:SetText(addonName)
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
    cm.mainFrame = CalMemo:Frame("Frame", cm.name, UIParent, "BasicFrameTemplateWithInset")
    self:Print(addonName, "Loaded!")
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
    self:Print(addonName, ": New Zone=", GetZoneText(), subzone)
    if GetBindLoaction() == subzone then
        self:Print("Welcome Home!")
    end
end
