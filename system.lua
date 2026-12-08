local CM, L = unpack(select(2, ...))

local activeCraftTask
local activeCraftCount = 0
local activeCraftQty = 0

local craftEvents = CreateFrame("Frame")
craftEvents:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
craftEvents:SetScript("OnEvent", function(_, _, unit, _, spellID)
    local task = activeCraftTask
    if unit ~= "player" or not task or spellID ~= task.recipeID then return end

    activeCraftCount = activeCraftCount + 1

    if activeCraftCount >= activeCraftQty then
        activeCraftTask = nil
        activeCraftCount = 0
        activeCraftQty = 0
        CM:RemoveTask(task) -- already announces completion
    else
        local link = C_Spell.GetSpellLink(task.recipeID) or task.category
        print(("Crafted %s (%d/%d)"):format(link, activeCraftCount,
                                            activeCraftQty))
    end
end)

local RECIPE_SELECTED_EVENT =
    "ProfessionsRecipeListMixin.Event.OnRecipeSelected"

local function TryCraftPendingRecipe(pending)
    if pending.done then return end

    local page = ProfessionsFrame and ProfessionsFrame.CraftingPage
    if not page or not ProfessionsFrame:IsShown() then return end

    local selectedRecipe = page.SchematicForm:GetRecipeInfo()
    if not selectedRecipe or selectedRecipe.recipeID ~= pending.recipeID then
        return
    end

    pending.done = true
    EventRegistry:UnregisterCallback(RECIPE_SELECTED_EVENT, pending)

    local quantityInput = page.CreateMultipleInputBox

    if not quantityInput:IsShown() or not quantityInput:IsEnabled() then
        print("CalMemo: Quantity input is unavailable for this recipe.")
        return
    end

    local requestedQty = math.floor(pending.craftQty)
    local maxQty = page:GetCraftableCount()
    local appliedQty = math.min(requestedQty, maxQty)

    if appliedQty < 1 then
        print("CalMemo: No crafts are currently available.")
        return
    end

    quantityInput:SetValue(appliedQty)

    if appliedQty < requestedQty then
        print(
            ("CalMemo: Set quantity to %d; only that many crafts are currently available."):format(
                appliedQty))
    end

    pending.data.craftReady = true

    CM.taskFrame.scrollView:ForEachFrame(function(row)
        if row:GetData() == pending.data then
            row.CraftBtn:Show()
            return true
        end
    end)
end

local function CraftItem(data)
    if type(data.recipeID) ~= "number" or type(data.craftQty) ~= "number" or
        data.craftQty < 1 then
        print("CalMemo: This task is missing a valid recipe ID or quantity.")
        return
    end

    local pending = {
        data = data,
        recipeID = data.recipeID,
        craftQty = math.floor(data.craftQty)
    }

    EventRegistry:RegisterCallback(RECIPE_SELECTED_EVENT, function(owner)
        TryCraftPendingRecipe(owner)
    end, pending)

    local page = ProfessionsFrame and ProfessionsFrame.CraftingPage
    local currentRecipe = page and page.SchematicForm:GetRecipeInfo()

    if ProfessionsFrame and ProfessionsFrame:IsShown() and currentRecipe and
        currentRecipe.recipeID == pending.recipeID then
        TryCraftPendingRecipe(pending)
    elseif ProfessionsFrame and ProfessionsFrame:IsShown() then
        local recipeInfo = C_TradeSkillUI.GetRecipeInfo(pending.recipeID)
        if recipeInfo then
            page:SelectRecipe(recipeInfo)
        else
            C_TradeSkillUI.OpenRecipe(pending.recipeID)
        end
    else
        C_TradeSkillUI.OpenRecipe(pending.recipeID)
    end

    C_Timer.After(10, function()
        if pending.done then return end

        pending.done = true
        EventRegistry:UnregisterCallback(RECIPE_SELECTED_EVENT, pending)
        print(
            "CalMemo: Could not open that recipe. Check that you have learned it.")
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

local function InsertTask(provider, task)
    local parentData = {
        isParent = task.isParent,
        category = task.category,
        itemID = task.itemID,
        recipeID = task.recipeID,
        craftQty = task.craftQty,
        subcategory = task.subcategory,
        memo = task.memo,
        ready = task.ready
    }
    local parentNode = provider:Insert(parentData)

    for _, reagent in ipairs(task.data or {}) do
        parentNode:Insert(reagent, parentNode)
    end
end

local function PurgeTask(provider, task)
    local node = provider:FindElementDataByPredicate(
                     function(candidate)
            local data = candidate:GetData()
            return data.isParent and data.category == task.category
        end, false)

    if node then provider:Remove(node) end
end

function CM:AddTask(struct)
    for i = #CM.db.tasks, 1, -1 do
        if CM.db.tasks[i].category == struct.category then
            StaticPopup_Show("CALMEMO_INFO_DIALOG",
                             "You already added this Task.")
            return
        end
    end

    CM.db.tasks[#CM.db.tasks + 1] = struct
    InsertTask(CM                                                                                                                                                                                       .taskFrame.db, struct)
    CM:Yell("Task Added!")
end

function CM:RemoveTask(struct)
    for i = #CM.db.tasks, 1, -1 do
        if CM.db.tasks[i].category == struct.category then
            table.remove(CM.db.tasks, i)
        end
    end

    PurgeTask(CM.taskFrame.db, struct)
    CM:Yell("Task Completed!")
end

function CM:AddMemo(struct)
    for i = #CM.db.memos, 1, -1 do
        if CM.db.memos[i].category == struct.category then
            StaticPopup_Show("CALMEMO_INFO_DIALOG",
                             "You already added this Memo.")
            return
        end
    end

    CM.db.memos[#CM.db.memos + 1] = struct
    CM.mainFrame.db:Insert(struct)
    CM:Yell("Memo Added!")
end

function CM:Window(name, type, callback)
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
            local iconID = CM:GetTaskIcon(data)
            row.Icon:SetTexture(iconID)
            row.Text:SetText(data.memo)

            row.tooltipTitle = CM.name
            row.tooltipText = {data.memo}
            row:SetScript("OnEnter", OnButtonEnter)
            row:SetScript("OnLeave", OnButtonLeave)
            row:SetScript("OnClick", function() callback(data) end)
        end)
        ScrollUtil.InitScrollBoxListWithScrollBar(f.scrollBox, f.scrollBar,
                                                  f.scrollView)

        f.db = CreateDataProvider()

        if #CM.db.memos > 0 then f.db:InsertTable(CM.db.memos) end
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

                row.CraftBtn = CreateFrame("Button", nil, row,
                                           "UIPanelButtonTemplate")
                row.CraftBtn:SetSize(44, 22)
                row.CraftBtn:SetPoint("RIGHT", row, "RIGHT", -42, 0)
                row.CraftBtn:SetText("Craft")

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
            local iconID = CM:GetTaskIcon(data)
            row.Icon:SetTexture(iconID)
            if data.isParent then
                row.Btn:ClearAllPoints()
                row.Btn:SetPoint("LEFT", 10, 0)
                row.Btn:SetSize(22, 22)
                row.Btn:SetText(node:IsCollapsed() and "+" or "-")

                row.Btn:SetScript("OnClick", function()
                    node:ToggleCollapsed()
                    row.Btn:SetText(node:IsCollapsed() and "+" or "-")
                end)
                row.Btn:Show()

                row.Icon:ClearAllPoints()
                row.Icon:SetPoint("LEFT", row.Btn, "RIGHT", 8, 0)

                row.Text:SetTextColor(BLACK_FONT_COLOR:GetRGBA())
                row.Text:SetShadowColor(0, 0, 0, 0)
                row.Text:SetShadowOffset(0, 0)
                row.Text:SetText(data.category)

                row.CraftBtn:SetScript("OnClick", function(self, mouseButton)
                    local page = ProfessionsFrame and
                                     ProfessionsFrame.CraftingPage
                    if not page or not ProfessionsFrame:IsShown() then
                        return
                    end

                    local selectedRecipe = page.SchematicForm:GetRecipeInfo()
                    if not selectedRecipe or selectedRecipe.recipeID ~=
                        data.recipeID then return end

                    activeCraftTask = data
                    activeCraftCount = 0
                    activeCraftQty = math.floor(data.craftQty)

                    page:CreateInternal(data.recipeID, data.craftQty,
                                        page.SchematicForm:GetCurrentRecipeLevel())

                end)
                local page = ProfessionsFrame and ProfessionsFrame.CraftingPage
                local selectedRecipe = page and
                                           page.SchematicForm:GetRecipeInfo()

                local pageIsOpenForTask =
                    ProfessionsFrame ~= nil and ProfessionsFrame:IsShown() and
                        selectedRecipe ~= nil and selectedRecipe.recipeID ==
                        data.recipeID

                row.CraftBtn:SetShown(data.isParent == true and
                                          (data.craftReady == true or
                                              pageIsOpenForTask))

                row:SetScript("OnClick", function(self, mouseButton)
                    CraftItem(data)
                end)
                
            else
                row.Btn:Hide()
                local indent = node:GetDepth() * 16
                row.Icon:ClearAllPoints()
                row.Icon:SetPoint("LEFT", 4 + indent, 0)

                row.CraftBtn:Hide()

                row.Text:SetShadowColor(0, 0, 0, 1)
                row.Text:SetShadowOffset(1, -2)
                row.Text:SetText(string.format("%d/%dx %s", data.collected,
                                               data.total, data.name))

                if data.collected > data.total then
                    row.Text:SetTextColor(GREEN_FONT_COLOR:GetRGBA())
                else
                    row.Text:SetTextColor(RED_FONT_COLOR:GetRGBA())
                end
            end

            row.CraftBtn:SetShown(data.isParent and data.craftReady == true)

            row.tooltipTitle = CM.name
            row.tooltipText = {
                data.memo, " ", "|cffeda55fLeft-Click|r to craft item(s)."
            }
            row:SetScript("OnEnter", OnButtonEnter)
            row:SetScript("OnLeave", OnButtonLeave)
        end)

        ScrollUtil.InitScrollBoxListWithScrollBar(f.scrollBox, f.scrollBar,
                                                  f.scrollView)

        f.db = CreateTreeDataProvider()
        for _, task in ipairs(CM.db.tasks) do InsertTask(f.db, task) end
        f.scrollView:SetDataProvider(f.db)
    end

    return f
end
