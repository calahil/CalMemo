local addonName, cm = ...

function CalMemo:Frame(config)
    local frameType = config.type or "Frame"
    local name = config.name
    local parent = config.parent or UIParent
    local template = (config.template and config.template ~= "") and
                         config.template or nil

    local f = CreateFrame(frameType, name, parent, template)

    if type(config.size) == "table" then
        f:SetSize(config.size[1], config.size[2])
    elseif type(config.size) == "number" then
        f:SetSize(config.size, config.size)
    end

    local point = config.point or "CENTER"
    local relativeTo = config.relativeTo or parent
    local relativePoint = config.relativePoint or point
    local offsetX = config.offset and config.offset[1] or 0
    local offsetY = config.offset and config.offset[2] or 0

    f:SetPoint(point, relativeTo, relativePoint, offsetX, offsetY)

    if template == "BasicFrameTemplateWithInset" then
        local titleText = f.TitleContainer and f.TitleContainer.TitleText or
                              f.TitleText
        if titleText then titleText:SetText(config.title or name or "") end

        local parchment = f:CreateTexture(nil, "BACKGROUND", nil, 1)
        parchment:SetAllPoints(f.InsetBg or f.Inset or f)
        parchment:SetTexture("Interface\\Stationery\\StationeryTest1")
        parchment:SetTexCoord(0, 0.75, 0, 0.85)
        f.ParchmentBg = parchment
    end

    if template == "BackdropTemplate" then
        f:SetBackdrop({
            bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true,
            tileSize = 16,
            edgeSize = 16,
            insets = {left = 4, right = 4, top = 4, bottom = 4}
        })
    end

    f.name = name
    return f
end

local function GetTaskIcon(category)
    if category == "class" then
        if cm.char.class then
            return cm.icons[string.lower(cm.char.class)] or cm.icons["class"]
        end
    end
    return cm.icons[category] or cm.icons["default"]
end

function CalMemo:CreateItem(parent, memo)

    local anchorPoint
    local xoffset = 0
    local frame = cm.itemsScroller.items[#cm.itemsScroller.items]

    if frame == nil then
        anchorPoint = "TOPLEFT"
        xoffset = 8
    else
        anchorPoint = "BOTTOMLEFT"
    end

    local f = CalMemo:Frame({
        type = "Frame",
        template = "BackdropTemplate",
        parent = parent,
        size = {parent:GetWidth() - 10, 25},
        point = "TOPLEFT",
        relativeTo = frame,
        relativePoint = anchorPoint,
        offset = {xoffset, -4}
    })

    f.btn = CalMemo:Frame({
        type = "CheckButton",
        parent = f,
        template = "UICheckButtonTemplate",
        size = {23, 23},
        point = "TOPLEFT",
        offset = {6, -6}
    })

    f.btn.Text:SetText(memo)
    f.btn.Text:SetWidth(f:GetWidth() - 40)
    f.btn.Text:SetJustifyH("LEFT")
    f.btn.Text:ClearAllPoints()
    f.btn.Text:SetWordWrap(true)
    f.btn.Text:SetPoint("TOPLEFT", f.btn, "TOPRIGHT", 4, -4)
    f:SetSize(f:GetWidth(), f.btn.Text:GetHeight() + 25)

    f.btn.Text:SetJustifyV("MIDDLE")

    return f
end
