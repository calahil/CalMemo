local _, cm = ...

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
            CalMemo:AddMemo(struct)
            CalMemo:Yell("Task Added!")
        end)

        parent.CalMemoButton = btn
    end)
end
