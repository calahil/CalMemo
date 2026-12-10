local CM, L, V, P, G = unpack(select(2, ...))
---------------------
-- Table Functions --
---------------------
function CM:CopyTable(currentTable, defaultTable)
    if type(currentTable) ~= "table" then currentTable = {} end

    if type(defaultTable) == "table" then
        for option, value in pairs(defaultTable) do
            if type(value) == "table" then
                value = self:CopyTable(currentTable[option], value)
            end

            currentTable[option] = value
        end
    end

    return currentTable
end

function CM:tcount(table)
    local n = 0
    for _ in pairs(table) do n = n + 1 end
    return n
end

-- tremovebyval: remove a table row given its value
function CM:tremovebyval(tab, val)
    local counter = 1
    for k, v in pairs(tab) do
        if k == val then
            table.remove(tab, counter)
            return true
        end
        counter = counter + 1
    end
    return false
end

function CM:CheckTable(t, val)
    for i, v in ipairs(t) do if v == val then return true end end
    return false
end

-----------
-- Icons --
-----------
local GetItemIconByID = C_Item.GetItemIconByID

function CM:GetTaskIcon(struct)
    if struct.category == "CLASS" then
        if CM.playerClass then
            return CM.icons[CM.playerClass] or CM.icons["CLASS"]
        end
    end

    if type(struct.itemID) == "number" and struct.itemID > 0 then
        return GetItemIconByID(struct.itemID) or CM.icons["DEFAULT"]
    end
    return CM.icons[struct.category] or CM.icons["DEFAULT"]
end

----------
-- Math --
----------
function CM:IsEven(n) return n % 2 == 0 end

----------
-- Yell --
----------

function CM:Yell(msg)
    if CM.db.profile.trainers.showOnScreen then
        UIErrorsFrame:AddMessage(msg, 1, 1, 1)
    else
        self:Print(msg)
    end
end

local MinimizedSize = 40
local function IsMaximized(frame) return frame:GetHeight() > MinimizedSize end
---------------------
-- Frame Functions --
---------------------
function CM:Window(name)
    --[[ Main Frame ]]
    local f =
        CreateFrame("Frame", name, UIParent, "BasicFrameTemplateWithInset")
    f.DefaultSize = { width = 340, height = 440 }
    f:SetSize(f.DefaultSize.width, MinimizedSize)
    f:SetPoint("TOPLEFT")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:SetFrameStrata("DIALOG")
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self, button) self:StartMoving() end)
    f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    f.CloseButton:SetSize(20, 20)
    f.CloseButton:SetPoint("TOPRIGHT", -3, -1)
    f.TitleText:SetText(name)
    
    if f.Bg then f.Bg:SetAlpha(0.5) end
    if f.InsetBg then
        f.InsetBg:SetColorTexture(0, 0, 0, 0.5)
        f.InsetBg:SetAlpha(0.5)
    end

    local inset = f

    --[[local parchment = inset:CreateTexture(nil, "BACKGROUND", nil, 2)
    parchment:SetPoint("TOPLEFT", inset, "TOPLEFT", 3, -26)
    parchment:SetPoint("BOTTOMRIGHT", inset, "BOTTOMRIGHT", -30, 3)
    parchment:SetAtlas("QuestBG-Parchment")]]

    --[[ Scroll Box ]]
    f.scrollBox = CreateFrame("Frame", nil, inset, "WowScrollBoxList")
    f.scrollBox:SetPoint("TOPLEFT", inset, "TOPLEFT", 0, -52)
    f.scrollBox:SetPoint("BOTTOMRIGHT", inset, "BOTTOMRIGHT", 0, 8)

    --[[ Scroll Bar ]]
    f.scrollBar = CreateFrame("EventFrame", nil, inset, "MinimalScrollBar")
    f.scrollBar:SetPoint("TOPLEFT", f.scrollBox, "TOPRIGHT", -22, 26)
    f.scrollBar:SetPoint("BOTTOMLEFT", f.scrollBox, "BOTTOMRIGHT", -22, 0)

    local bodyRegions = {
        "Bg", "InsetBg", "LeftBorder", "RightBorder", "BottomBorder",
        "BotLeftCorner", "BotRightCorner", "InsetBorderTop",
        "InsetBorderBottom", "InsetBorderLeft", "InsetBorderRight",
        "InsetBorderTopLeft", "InsetBorderTopRight", "InsetBorderBottomLeft",
        "InsetBorderBottomRight", "TopTileStreaks", "TopBorder",
        "TopRightCorner", "TopLeftCorner"
    }

    local function SetBodyShown(shown)
        for _, key in ipairs(bodyRegions) do
            local region = f[key]
            if region then
                if shown then
                    region:Show()
                else
                    region:Hide()
                end
            end
        end
    end

    local btn = CreateFrame("Frame", nil, f,
        "MaximizeMinimizeButtonFrameTemplate")

    btn:SetSize(20, 20)
    btn:SetPoint("RIGHT", f.CloseButton, "LEFT", -3, 0)
    btn:SetOnMaximizedCallback(function(self)
        local f = self:GetParent()
        if not f then
            print("Error: parent frame not found")
            return
        end

        --parchment:Show()
        f.scrollBox:Show()
        f.scrollBar:Show()
        SetBodyShown(true)
        f:SetSize(f.DefaultSize.width, f.DefaultSize.height)
    end)
    btn:SetOnMinimizedCallback(function(self)
        local f = self:GetParent()
        if not f then
            print("Error: parent frame not found")
            return
        end

        --parchment:Hide()
        f.scrollBox:Hide()
        f.scrollBar:Hide()
        SetBodyShown(false)
        f:SetSize(f.DefaultSize.width, MinimizedSize)
    end)

    if IsMaximized(f) then
        btn:Maximize()
    else
        btn:Minimize()
    end

    return f
end
