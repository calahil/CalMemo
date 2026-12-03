local _, cm = ...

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

local function BuildCraftTree(characterData)
    local dataProvider = CreateTreeDataProvider()

    if not characterData then return dataProvider end

    for _, entry in ipairs(characterData) do
        -- Filter: only include "CRAFT" entries
        if entry.subcategory == "CRAFT" then
            -- Tag it so the row initializer knows this is a top-level item
            entry.isParent = true

            -- Insert the base-level node
            local parentNode = dataProvider:Insert(entry)

            -- If this memo has required materials in entry.data, add them as children
            if entry.data then
                for _, mat in ipairs(entry.data) do
                    parentNode:Insert(mat)
                end
            end
        end
    end

    return dataProvider
end

function CalMemo:Window(name, type, callback)
    --[[ Main Frame ]]
    local f =
        CreateFrame("Frame", name, UIParent, "BasicFrameTemplateWithInset")
    f:SetSize(340, 440)
    f:SetPoint("TOPLEFT")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self, button) self:StartMoving() end)
    f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)

    f.TitleText:SetText(name)

    local inset = f

    local parchment = inset:CreateTexture(nil, "BACKGROUND", nil, 2)
    parchment:SetPoint("TOPLEFT", inset, "TOPLEFT", 3, -26)
    parchment:SetPoint("BOTTOMRIGHT", inset, "BOTTOMRIGHT", -30, 3)
    parchment:SetAtlas("QuestBG-Parchment")

    --[[ Scroll Box ]]
    f.scrollBox = CreateFrame("Frame", nil, inset, "WowScrollBoxList")
    f.scrollBox:SetPoint("TOPLEFT", inset, "TOPLEFT", 0, -52)
    f.scrollBox:SetPoint("BOTTOMRIGHT", inset, "BOTTOMRIGHT", 0, 8)

    --[[ Scroll Bar ]]
    f.scrollBar = CreateFrame("EventFrame", nil, inset, "MinimalScrollBar")
    f.scrollBar:SetPoint("TOPLEFT", f.scrollBox, "TOPRIGHT", -22, 26)
    f.scrollBar:SetPoint("BOTTOMLEFT", f.scrollBox, "BOTTOMRIGHT", -22, 0)

    -- [[ Scroll View ]]
    if type == "main" then
        f.scrollView = CreateScrollBoxListLinearView()
        f.scrollView:SetElementExtent(28)
        f.scrollView:SetElementInitializer("Button", function(row, data)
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
                row.Highlight:SetPoint("BOTTOMRIGHT", row.Text, "BOTTOMRIGHT",
                                       0, 0)
                row.Highlight:SetTexture(
                    "Interface\\QuestFrame\\UI-QuestTitleHighlight")
                row.Highlight:SetBlendMode("ADD")

                row.Initialized = true
            end

            --[[ Bind task data and local icon ]]
            local iconID = CalMemo:GetTaskIcon(data)
            row.Icon:SetTexture(iconID)
            row.Text:SetText(data.memo)

            row.tooltipTitle = cm.name
            row.tooltipText = {data.memo}
            row:SetScript("OnEnter", OnButtonEnter)
            row:SetScript("OnLeave", OnButtonLeave)
            row:SetScript("OnClick", callback(data))
        end)
        ScrollUtil.InitScrollBoxListWithScrollBar(f.scrollBox, f.scrollBar,
                                                  f.scrollView)

        f.db = CreateDataProvider()

        if #cm.db.memos > 0 then f.db:InsertTable(cm.db.memos) end
        f.scrollView:SetDataProvider(f.db)
        f:Hide()

    elseif type == "task" then
        f.scrollView = CreateScrollBoxListTreeListView(20)
        f.scrollView:SetElementExtent(28)
        f.scrollView:SetElementInitializer("Button", function(row, node)
            local data = node:GetData()
            row:SetHeight(28)

            --[[ Create row widgets once when recycled ]]
            if not row.Initialized then
                row.Btn = CreateFrame("Button", nil, row,
                                      "UIPanelButtonTemplate")
                row.Btn:SetSize(22, 22)
                row.Btn:SetPoint("LEFT", 10, 0)
                row.Btn:SetText("-")

                row.Icon = row:CreateTexture(nil, "ARTWORK")
                row.Icon:SetSize(22, 22)
                row.Icon:SetPoint("LEFT", row.Btn, "RIGHT", 8, 0)

                row.Text = row:CreateFontString(nil, "OVERLAY",
                                                "GameFontBlackMedium")
                row.Text:SetWordWrap(true)
                row.Text:SetPoint("LEFT", row.Icon, "RIGHT", 8, 0)
                row.Text:SetPoint("RIGHT", -34, 0)
                row.Text:SetJustifyH("LEFT")

                row.Highlight = row:CreateTexture(nil, "HIGHLIGHT")
                row.Highlight:SetPoint("TOPLEFT", row.Text, "TOPLEFT", 0, 0)
                row.Highlight:SetPoint("BOTTOMRIGHT", row.Text, "BOTTOMRIGHT",
                                       0, 0)
                row.Highlight:SetTexture(
                    "Interface\\QuestFrame\\UI-QuestTitleHighlight")
                row.Highlight:SetBlendMode("ADD")

                row.Initialized = true
            end

            --[[ Bind task data and local icon ]]
            local iconID = CalMemo:GetTaskIcon(data)
            row.Icon:SetTexture(iconID)
            if data.isParent then
                row.Text:SetText(data.category)
                row.Btn:SetScript("OnClick", function()
                    node:ToggleCollapsed()

                    if node:IsCollapsed() then
                        row.Btn:SetText("+")
                    else
                        row.Btn:SetText("-")
                    end
                end)
            else
                local indent = node:GetDepth() * 16
                row.Icon:ClearAllPoints()
                row.Btn:SetWidth(0)
                row.Icon:SetPoint("LEFT", 0 + indent, 0)
                row.Text:SetText(string.format("%dx %s", data.total, data.name))
            end

            row.tooltipTitle = cm.name
            row.tooltipText = {
                data.memo, " ", "|cffeda55fLeft-Click|r to craft item(s)."
            }
            row:SetScript("OnEnter", OnButtonEnter)
            row:SetScript("OnLeave", OnButtonLeave)
            row:SetScript("OnClick",
                          function()
                if callback then callback(data) end
            end)
        end)
        ScrollUtil.InitScrollBoxListWithScrollBar(f.scrollBox, f.scrollBar,
                                                  f.scrollView)
        local treeProvider = BuildCraftTree(cm.db.memos)
        
        f.scrollView:SetDataProvider(treeProvider)
    end

    return f
end
