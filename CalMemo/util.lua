local addonName, cm = ...

function CalMemo:Frame(config)
    local frameType = config.type or "Frame"
    local name = config.name -- nil creates an anonymous frame (usually preferred)
    local parent = config.parent or UIParent
    local template = config.template or ""

    local f = CreateFrame(frameType, config.name, parent, template)

    -- Apply size (supports {width, height} or single number for a square)
    if type(config.size) == "table" then
        f:SetSize(config.size[1], config.size[2])
    elseif type(config.size) == "number" then
        f:SetSize(config.size, config.size)
    end

    -- Apply position (defaults to CENTER if omitted)
    local point = config.point or "CENTER"
    local relativeTo = config.relativeTo or parent
    local relativePoint = config.relativePoint or point
    local offsetX = config.offset and config.offset[1] or 0
    local offsetY = config.offset and config.offset[2] or 0

    f:SetPoint(point, relativeTo, relativePoint, offsetX, offsetY)

    if template == "BasicFrameTemplateWithInset" then
        f.TitleText:SetText(name)
    end

    if template == "BackdropTemplate" then
        f:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 }
    })
    end

    f.name = name
    return f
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
        size = { parent:GetWidth() - 10, 25 },
        point = "TOPLEFT",
        relativeTo = frame,
        relativePoint = anchorPoint,
        offset = { xoffset, -4 },
    })

    f.btn = CalMemo:Frame({
        type = "CheckButton",
        parent = f,
        template = "UICheckButtonTemplate",
        size = { 23, 23 },
        point = "TOPLEFT",
        offset = { 2, -2 },
    })

    f.btn.Text:SetText(memo)
    f.btn.Text:SetWidth(f:GetWidth() - 40)
    f.btn.Text:SetJustifyH("LEFT")
    f.btn.Text:ClearAllPoints()
    f.btn.Text:SetWordWrap(true)
    f.btn.Text:SetPoint("TOPLEFT", f.btn, "TOPRIGHT", 4, -4)
    f:SetSize(f:GetWidth(), f.btn.Text:GetHeight() + 25)

    return f
end