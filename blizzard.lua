local _, cm = ...

local function GetSelectedRecipeDetails()
    if not (ProfessionsFrame and ProfessionsFrame:IsShown()) then return nil end

    local craftingPage = ProfessionsFrame.CraftingPage
    local schematicForm = craftingPage and craftingPage.SchematicForm
    local info = schematicForm and schematicForm:GetRecipeInfo()

    if not info then
        local recipeList = craftingPage and craftingPage.RecipeList
        local recipeID = recipeList and recipeList.previousRecipeID
        if recipeID then info = C_TradeSkillUI.GetRecipeInfo(recipeID) end
    end

    if not info or not info.recipeID then return nil end

    -- Pull the schematic containing all reagent slots and quantities
    local schematic = C_TradeSkillUI.GetRecipeSchematic(info.recipeID, false)
    if not schematic then return nil end

    local result = {
        recipeID = info.recipeID,
        recipeName = schematic.name or info.name,
        itemID = schematic.outputItemID,
        reagents = {}
    }

    for _, slot in ipairs(schematic.reagentSlotSchematics or {}) do
        -- Only include required basic reagents (skip optional/finishing slots)
        if slot.required and slot.reagents and #slot.reagents > 0 then
            -- For quality-tiered reagents, slot.reagents[1] is the base item
            local primaryReagent = slot.reagents[1]
            local itemID = primaryReagent.itemID
            local itemName = itemID and
                                 (C_Item.GetItemNameByID(itemID) or
                                     GetItemInfo(itemID)) or "Unknown Reagent"

            table.insert(result.reagents, {
                itemID = itemID,
                name = itemName,
                count = slot.quantityRequired or 1
            })
        end
    end

    return result
end

local function SetupProfessionQueueControls()
    local parent = ProfessionsFrame and ProfessionsFrame.CraftingPage
    if not parent or parent.CalMemoQueueBar then return end

    local bar = CreateFrame("Frame", nil, parent)
    bar:SetSize(220, 26)
    -- Anchor above or beside the Craft / Create All buttons at the bottom-right 
    bar:SetPoint("BOTTOMLEFT", parent.CreateAllButton, "TOPLEFT", 10, 14)
    parent.CalMemoQueueBar = bar

    -- 1. Decrement (-) Button
    local decBtn = CreateFrame("Button", nil, bar, "UIPanelButtonTemplate")
    decBtn:SetSize(24, 22)
    decBtn:SetPoint("LEFT", bar, "LEFT", 0, 0)
    decBtn:SetText("-")

    -- 2. Manual Quantity Input Box
    local qtyBox = CreateFrame("EditBox", nil, bar, "InputBoxTemplate")
    qtyBox:SetSize(42, 22)
    qtyBox:SetPoint("LEFT", decBtn, "RIGHT", 6, 0)
    qtyBox:SetAutoFocus(false)
    qtyBox:SetNumeric(true)
    qtyBox:SetMaxLetters(4)
    qtyBox:SetJustifyH("CENTER")
    qtyBox:SetNumber(1)

    -- 3. Increment (+) Button
    local incBtn = CreateFrame("Button", nil, bar, "UIPanelButtonTemplate")
    incBtn:SetSize(24, 22)
    incBtn:SetPoint("LEFT", qtyBox, "RIGHT", 6, 0)
    incBtn:SetText("+")

    -- 4. Add to Queue Button
    local queueBtn = CreateFrame("Button", nil, bar, "UIPanelButtonTemplate")
    queueBtn:SetSize(110, 22)
    queueBtn:SetPoint("LEFT", incBtn, "RIGHT", 6, 0)
    queueBtn:SetText("Queue")

    -- Helper to safely read and clamp quantity
    local function GetQuantity()
        local val = tonumber(qtyBox:GetText()) or 1
        return math.max(1, math.min(9999, math.floor(val)))
    end

    local function SetQuantity(val)
        val = math.max(1, math.min(9999, math.floor(val)))
        qtyBox:SetNumber(val)
        qtyBox:ClearFocus()
    end

    -- Step Decrement (Shift-click steps by 5, normal click by 1)
    decBtn:SetScript("OnClick", function()
        local step = IsShiftKeyDown() and 5 or 1
        SetQuantity(GetQuantity() - step)
    end)

    -- Step Increment (Shift-click steps by 5, normal click by 1)
    incBtn:SetScript("OnClick", function()
        local step = IsShiftKeyDown() and 5 or 1
        SetQuantity(GetQuantity() + step)
    end)

    -- Manual Input Validation
    qtyBox:SetScript("OnEnterPressed",
                     function(self) SetQuantity(GetQuantity()) end)
    qtyBox:SetScript("OnEscapePressed",
                     function(self) SetQuantity(GetQuantity()) end)
    qtyBox:SetScript("OnEditFocusLost",
                     function(self) SetQuantity(GetQuantity()) end)

    -- Reset quantity to 1 whenever the player selects a different recipe
    EventRegistry:RegisterCallback(
        "ProfessionsRecipeListMixin.Event.OnRecipeSelected",
        function() SetQuantity(1) end, bar)

    -- Queue Button Click -> Pull recipe + multiply reagents by quantity
    queueBtn:SetScript("OnClick", function()
        local qty = GetQuantity()
        local details = GetSelectedRecipeDetails() -- From previous step
        if not details then return end
        local mats = {}

        print(string.format("Queued %dx %s", qty, details.recipeName))
        for i, r in ipairs(details.reagents) do
            local totalNeeded = r.count * qty
            print(string.format("  - %dx %s (ID: %d)", totalNeeded, r.name,
                                r.itemID or 0))
            mats[i] = {
                ["name"] = r.name,
                ["itemID"] = r.itemID or 0,
                ["total"] = totalNeeded,
                ["unitsPerRecipe"] = r.count,
                ["collected"] = C_Item.GetItemCount(r.itemID, true, false, true)
            }
        end
        local task = {
            ["memo"] = "" .. qty .. "x " .. details.recipeName,
            ["category"] = details.recipeName,
            ["itemID"] = details.itemID,
            ["recipeID"] = details.recipeID,
            ["craftQty"] = qty,
            ["subcategory"] = "CRAFT",
            ["isParent"] = true,
            ["ready"] = false,
            ["data"] = mats
        }
        CalMemo:AddTask(task)
    end)
end

-- Load safely when Blizzard_Professions opens
EventUtil.ContinueOnAddOnLoaded("Blizzard_Professions",
                                SetupProfessionQueueControls)

function CalMemo:BlizzUI_Button(struct)
    EventUtil.ContinueOnAddOnLoaded(struct.addon, function()
        -- Resolve nested frame paths (e.g., "PlayerSpellsFrame.SpellBookFrame")
        local parent = _G
        for key in string.gmatch(struct.frame, "[^%.]+") do
            parent = parent and parent[key]
        end

        if not parent then
            print("Debug:", struct.frame, "not found in", struct.addon)
            return
        end

        if parent.CalMemoButton then return end

        local btnName = struct.frame:gsub("%.", "_") .. "_CalMemoButton"
        local btn = CreateFrame("Button", btnName, parent)
        btn:SetSize(32, 32)

        local icon = btn:CreateTexture(nil, "BACKGROUND")
        icon:SetAllPoints()

        -- INV_Scroll_07 (or "Interface\\Icons\\INV_Scroll_07")
        icon:SetTexture(134943)
        -- ButtonHilight-Square
        btn:SetHighlightTexture(130718, "ADD")
        -- UI-Quickslot-Depress
        btn:SetPushedTexture(130724)

        btn:SetPoint("TOPRIGHT", parent, "TOPRIGHT", struct.offset[1],
                     struct.offset[2])
        btn:SetFrameStrata("HIGH")

        btn:SetScript("OnClick", function()

            local memo = {
                ["memo"] = struct.memo,
                ["category"] = struct.category,
                ["itemID"] = struct.itemID or 0,
                ["subcategory"] = "ERRAND",
                ["ready"] = false,
                ["data"] = struct.data
            }

            CalMemo:AddMemo(memo)
        end)

        parent.CalMemoButton = btn
    end)
end

function CalMemo:GetTaskIcon(struct)
    if struct.category == "CLASS" then
        if cm.char.class then
            return cm.icons[cm.char.class] or cm.icons["CLASS"]
        end
    end

    if struct.subcategory == "CRAFT" or struct.itemID then
        return C_Item.GetItemIconByID(struct.itemID)
    end
    return cm.icons[struct.category] or cm.icons["DEFAULT"]
end
