------------------------------------------------------------------------------------------
--Debuff Frame Setup-------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, F, T, M, _ = unpack(select(2,...))
local LSM = LibStub("LibSharedMedia-3.0")
local UF = SN:GetModule("unitframe")

local timers = LibStub("LibFancyBar-1.0")

local UnitDebuff = UnitDebuff

local function debuffUpdate(self, event, ...)
	if event == "PLAYER_ENTERING_WORLD" then
		self:UnregisterEvent("PLAYER_ENTERING_WORLD")
	end
	
	if not UnitExists(self.unit) then 
		for k, v in pairs(self.bars) do
			k:Stop()	
		end
		return
	end

	--Update Buffs
	local debuff
	local name, rank, icon, count, debuffType, duration, expiration, caster, canStealOrPurge, spellId, _

	local filter
	if SHOW_CASTABLE_BUFFS == "1" and canAssist then
		filter = "RAID"
	end
	
	local i = 1
	while true do
		name, rank, icon, count, debuffType, duration, expiration, caster = UnitDebuff(self.unit, i, filter)
		
		if not name then break end

		debuff = self:Find("spell", name)

		if not debuff then
			debuff = timers:NewBar(self, self.buffSize, self.buffSize, LSM:Fetch("statusbar", SN.db["unitframe"].texture))
			debuff:SetData("unit", self.unit)
			debuff:SetData("spell", name)
			debuff:SetLabel(spell)
			debuff:SetFlash(6)
			
			debuff.FB_Background:SetTexture(SN.media.media.blankTex)
			debuff:SetBackdrop({
				bgFile = SN.media.media.blankTex,
			})
			debuff:SetBackdropColor(0, 0, 0, 1)
			debuff.skinned = true
			
			-- set the icon
			debuff:SetIcon(icon)
			debuff.FB_Icon:SetSize(self.buffSize - 2, self.buffSize - 2)
			debuff.FB_Icon:SetPoint("CENTER", debuff)

			if duration == 0 and expiration == 0 then
				duration = 9999
				debuff.FB_Duration:Hide()
			end
			
			debuff:SetDuration(duration)
	
			debuff:SetDurationFont(LSM:Fetch("font", SN.db["unitframe"].font), SN.db["unitframe"].fontsize, "OUTLINE")
			debuff:SetLabelFont(LSM:Fetch("font", SN.db["unitframe"].font), SN.db["unitframe"].fontsize, "OUTLINE")
			
			debuff:Start()
		end
		i = i + 1
	end
end

function UF:UpdateUnitDebuffs(self)
	debuffUpdate(self.buffs)
end

function UF:CreateDebuffFrame(frame)
	local debuffs = timers:NewGroup(frame:GetWidth(), "Debuff Frame", debuffs)

	debuffs.maxBuffs = SN.db["unitframe"][frame.type].auras.maxInRow * 2
	debuffs:SetSpacing(2, 2)
	debuffs:SetStartPoint("topleft")
	debuffs:SetParent(frame)

	debuffs:SetVisibleBars(debuffs.maxBuffs)
	debuffs.buffSize = (SN.db["unitframe"][frame.type].width / SN.db["unitframe"][frame.type].auras.maxInRow) - 1
	
	local yOffset = debuffs.buffSize * 2
	
	debuffs:SetPoint("TOPLEFT", frame.buffs, "TOPLEFT", 0, yOffset + 1)

	if SN.db["unitframe"][frame.type].auras.iconmode then
		debuffs:SetIconMode(debuffs.buffSize, "CENTER")
		debuffs:SetSpacing(1, 1)
	end

	debuffs.unit = frame.type

	debuffs:RegisterUnitEvent("UNIT_AURA", debuffs.unit)
	debuffs:RegisterEvent("PLAYER_ENTERING_WORLD")
	debuffs:RegisterEvent("UPDATE_SHAPESHIFT_FORMS")
	debuffs:RegisterEvent("UNIT_DISPLAYPOWER")
	debuffs:RegisterEvent("UNIT_POWER_FREQUENT")
	debuffs:RegisterEvent("PLAYER_LEVEL_UP")
	debuffs:RegisterEvent("PLAYER_TALENT_UPDATE")

	debuffs:SetScript("OnEvent", function(self, event, ...)
		debuffUpdate(self, event, ...)
	end)

	return debuffs
end

function UF:UpdateDebuffFrame(frame)
	frame.debuffs.buffSize = (SN.db["unitframe"][frame.type].width / SN.db["unitframe"][frame.type].auras.maxInRow) - 1
	frame.debuffs:SetSize(frame:GetWidth(), frame.debuffs.buffSize * 2)
	
	frame.debuffs:ClearAllPoints()
	
	local yOffset = frame.debuffs.buffSize * 2
	
	frame.debuffs:SetPoint("TOPLEFT", frame.buffs, "TOPLEFT", 0, yOffset + 1)

	debuffUpdate(frame.debuffs, nil, nil)
end