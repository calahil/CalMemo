----------------------------------------------------------------------------------------
--Misc Module----------------------------------------------------------------------
----------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB

local MODNAME = "misc"

local MISC = SN:NewModule(MODNAME, "AceEvent-3.0", "AceHook-3.0")
local LAB = LibStub("LibActionButton-1.0")
local AB = SN:GetModule("actionbar")

function MISC:Initialize()
	MISC:SetupExtraButton()
	MISC:SetupAltPowerBar()
end

function MISC:SetupExtraButton()
	local holder = CreateFrame("Frame", "ExtraActionButtonHolder", UIParent)
	holder:SetPoint(unpack(SN.db.frames.extrabutton))
	holder:SetSize(ExtraActionBarFrame:GetSize())
	
	ExtraActionBarFrame:SetParent(holder)
	ExtraActionBarFrame:ClearAllPoints()
	ExtraActionBarFrame:SetPoint("CENTER", holder, "CENTER")
		
	ExtraActionBarFrame.ignoreFramePositionManager  = true
	
	for i = 1, ExtraActionBarFrame:GetNumChildren() do
		local button = _G["ExtraActionButton"..i]
		if button then
			button.noResize = true
			button.pushed = true
			button.checked = true
			
			AB:StyleButton(button)
			SN:SetTemplate(button, "Default")
			_G["ExtraActionButton"..i.."Icon"]:SetDrawLayer("ARTWORK")
			local tex = button:CreateTexture(nil, "OVERLAY")
			tex:SetTexture(0.9, 0.8, 0.1, 0.3)
			tex:SetPoint("TOPLEFT", button, "TOPLEFT", 1, -1)
			tex:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -1, 1)
			button:SetCheckedTexture(tex)

			--if button.cooldown then
			--	E:RegisterCooldown(button.cooldown)
			--	button.cooldown:HookScript("OnShow", FixExtraActionCD)
			--end
		end
	end

	if HasExtraActionBar() then
		ExtraActionBarFrame:Show()
	end

	holder.db = "extrabutton"
	holder.displayName = "Extra Button"
	holder.mover = SN:CreateMover(holder)
	
	AB.Bars[#AB.Bars + 1] = holder
end

function MISC:SetupAltPowerBar()
	local holder = CreateFrame("Frame", "AltPowerBarHolder", UIParent)
	holder:SetPoint(unpack(SN.db.frames.altpowerbar))
	holder:SetSize(128, 50)

	PlayerPowerBarAlt:ClearAllPoints()
	PlayerPowerBarAlt:SetPoint("CENTER", holder, "CENTER")
	PlayerPowerBarAlt:SetParent(holder)
	PlayerPowerBarAlt.ignoreFramePositionManager = true
	
	holder.db = "altpowerbar"
	holder.displayName = "Alt Power Bar"
	holder.mover = SN:CreateMover(holder)
	
	AB.Bars[#AB.Bars + 1] = holder
end

function MISC:Unlock()

end

function MISC:Lock()

end

function MISC:Reset()

end

function MISC:ApplySettings()

end

SN:RegisterModule(MISC:GetName())