local _, cm = ...

Blizzard_PlayerSpells
PlayerSpellsFrame.SpellBookFrame

function CalMemo:BlizzUI_Button(addon, frame)
    local f = CreateFrame("Frame")
    f:RegisterEvent("ADDON_LOADED")
    f:SetScript("OnEvent", function(self, event, addonName)
        if addonName == "Blizzard_PlayerSpells" or PlayerSpellsFrame then
            self:UnregisterEvent("ADDON_LOADED")

            if not PlayerSpellsFrame then
                print("Debug: PlayerSpellsFrame is nil")
                return
            end

            local parent = PlayerSpellsFrame.SpellBookFrame or PlayerSpellsFrame
            if parent.MyCustomButton then return end

            local btn = CreateFrame("Button", "MyAddonSpellbookButton", parent, "UIPanelButtonTemplate")
            btn:SetSize(110, 24)
            btn:SetText("Add to List")
            btn:SetPoint("TOPRIGHT", PlayerSpellsFrame, "TOPRIGHT", -32, -100)
            btn:SetFrameStrata("HIGH")

            btn:SetScript("OnClick", function()
                print("Spellbook button clicked!")
                CalMemo:AddMemo(cm.strings["Spellbook"])
            end)

            parent.MyCustomButton = btn
        end
    end)
end
