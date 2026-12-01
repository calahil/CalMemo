local _, cm = ...
--[[ 
Blizzard_PlayerSpells
PlayerSpellsFrame.SpellBookFrame ]]

function CalMemo:BlizzUI_Button(addon, frame)
    local baseFrame, childFrame = strsplit(".", frame, 2)

    local f = CreateFrame("Frame")
    f:RegisterEvent("ADDON_LOADED")
    f:SetScript("OnEvent", function(self, event, addonName)
        if addonName == addon or baseFrame then
            self:UnregisterEvent("ADDON_LOADED")

            if not baseFrame then
                print("Debug:", baseFrame, "is nil")
                return
            end

            local parent = frame or baseFrame
            if parent.CalMemoButton then return end

            local btn = CreateFrame("Button", string .. "Button", parent, "UIPanelButtonTemplate")
            btn:SetSize(110, 24)
            btn:SetText("Add to List")
            btn:SetPoint("TOPRIGHT", baseFrame, "TOPRIGHT", -32, -100)
            btn:SetFrameStrata("HIGH")

            btn:SetScript("OnClick", function()
                print("button clicked!")
                CalMemo:AddMemo(cm.strings["Spellbook"])
            end)

            parent.CalMemoButton = btn
        end
    end)
end
