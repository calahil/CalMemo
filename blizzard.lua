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
        local btn = CreateFrame("Button", btnName, parent, "UIPanelButtonTemplate")
        btn:SetSize(110, 24)
        btn:SetText("Add to List")
        btn:SetPoint("TOPRIGHT", parent, "TOPRIGHT", struct.offset[1], struct.offset[2])
        btn:SetFrameStrata("HIGH")

        btn:SetScript("OnClick", function()
            print("button clicked!")
            CalMemo:AddMemo(cm.strings[struct.memo])
        end)

        parent.CalMemoButton = btn
    end)
end