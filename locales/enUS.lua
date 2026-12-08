-- US English Localization
local AceLocale = LibStub:GetLibrary("AceLocale-3.0")
local L = AceLocale:NewLocale("CalMemo", "enUS", true)

L["Welcome to |cff0070deCalMemo|r "] = true

--Config Text
L["A tool to make leveling and crafting easier by keeping track of your tasks and memos."] = true
L["Debug Mode"] = true

--Trainer Module
L["Trainer Module"] = true
L["Enable Trainer Module"] = true
L["Message"] = true
L["The message to be displayed when you get home."] = true
L["<Your Message>"] = true
L["Show on Screen"] = true
L["Whether to show the message on screen or in chat when you get home."] = true
L["CalMemo: %s is at %.1f, %.1f"] = true
L["Task: '"] = true
L["' is complete"] = true
L["CalMemo: No matching trainer for "] = true
L[" in this city."] = true

--Minimap Config
L["Minimap"] = true
L["CalMemo"] = true
L["|cffeda55fLeft-Click|r to toggle memo window."] = true
L["|cffeda55fRight-Click|r to open addon settings."] = true
L["You have changed zones!"] = true

--Crafting
L["Crafting Module"] = true
L["Enable Crafting Module"] = true
L["Crafted %s (%d/%d)"] = true
L["CalMemo: Quantity input is unavailable for this recipe."] = true
L["CalMemo: No crafts are currently available."] = true
L["CalMemo: This task is missing a valid recipe ID or quantity."] = true
L["CalMemo: Could not open that recipe. Check that you have learned it."] = true

--Tasks
L["You already added this Task."] = true
L["Task Added!"] = true
L["Task Completed!"] = true

--Memos
L["You already added this Memo."] = true
L["Memo Added!"] = true

--Slash command setup
L["|cff0070deSNow|r "] = true
L["/sn |cff0070deconfig|r - open the config frame."] = true
L["/sn |cff0070delock|r - unlock/lock the frames."] = true
L["/sn |cff0070dereset|r - reset the frames."] = true
L["options"] = true
L["config"] = true
L["lock"] = true
L["unlock"] = true
L["Frames Unlocked"] = true
L["Frames Locked"] = true
L["reset"] = true
L["defaults"] = true
L["Command Unknown."] = true
L["Can not do that while in combat"] = true