------------------------------------------------------------------------------------------
--Buff Frame Setup-------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, F, T, M, _ = unpack(select(2,...))
local LSM = LibStub("LibSharedMedia-3.0")
local UF = SN:GetModule("unitframe")

local timers = LibStub("LibFancyBar-1.0")

local UnitBuff = UnitBuff

local function KillBar(self, event, ...)
	local name, rank, icon, count, debuffType, duration, expiration, caster, canStealOrPurge, _ , spellId = UnitBuff(self:GetData("unit"), self:GetData("spell"))
	if not name then self:Stop() return end
end

local function buffUpdate(self, event, ...)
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
	local buff
	local name, rank, icon, count, debuffType, duration, expiration, caster, canStealOrPurge, spellId, _

	local filter
	if SHOW_CASTABLE_BUFFS == "1" and canAssist then
		filter = "RAID"
	end
	local t = tostring
	
	local i = 1
	while true do
		name, rank, icon, count, debuffType, duration, expiration, caster, canStealOrPurge, _ , spellId = UnitBuff(self.unit, i, filter)
		
		if not name then break end

		buff = self:Find("spell", name)

		if not buff then
			buff = timers:NewBar(self, self.buffSize, self.buffSize, LSM:Fetch("statusbar", SN.db["unitframe"].texture))
			buff:SetData("unit", self.unit)
			buff:SetData("spell", name)
			buff:SetLabel(spell)
			buff:SetFlash(6)
			
			buff.FB_Background:SetTexture(SN.media.media.blankTex)
			buff:SetBackdrop({
				bgFile = SN.media.media.blankTex,
			})
			buff:SetBackdropColor(0, 0, 0, 1)
			buff.skinned = true
			
			-- set the icon
			buff:SetIcon(icon)
			buff.FB_Icon:SetPoint("TOPLEFT", buff, "TOPLEFT", 1, -1)
			buff.FB_Icon:SetPoint("TOPRIGHT", buff, "TOPRIGHT", -1, 1)

			if duration == 0 and expiration == 0 then
				duration = 9999
				buff.FB_Duration:Hide()
				buff.updateCheck = 0
				
				buff:RegisterUnitEvent("UNIT_AURA", buff:GetData("unit"))
				buff:SetScript("OnEvent", KillBar)
			end

			buff:SetDuration(duration)
	
			buff:SetDurationFont(LSM:Fetch("font", SN.db["unitframe"].font), SN.db["unitframe"].fontsize, "OUTLINE")
			buff:SetLabelFont(LSM:Fetch("font", SN.db["unitframe"].font), SN.db["unitframe"].fontsize, "OUTLINE")
			
			buff:Start()
		end
		i = i + 1
	end
end

function UF:UpdateUnitBuffs(self)
	buffUpdate(self.buffs)
end

function UF:CreateBuffFrame(frame)
	local buffs = timers:NewGroup(frame:GetWidth(), "Buff Frame", buffs)

	buffs.maxBuffs = SN.db["unitframe"][frame.type].auras.maxInRow * 2
	buffs:SetSpacing(2, 2)
	buffs:SetStartPoint("topleft")
	buffs:SetParent(frame)

	--if UF.classPower and UF.classPower:IsVisible() then
	--	buffs:SetPoint("TOPLEFT", UF.classPower, "TOPLEFT", 0, 1)
	--else
		buffs:SetPoint("TOPLEFT", UF.classPower or frame, "TOPLEFT", 0, 1)
	--end

	buffs:SetVisibleBars(buffs.maxBuffs)
	buffs.buffSize = (SN.db["unitframe"][frame.type].width / SN.db["unitframe"][frame.type].auras.maxInRow) - 1

	if SN.db["unitframe"][frame.type].auras.iconmode then
		buffs:SetIconMode(buffs.buffSize, "CENTER")
		buffs:SetSpacing(1, 1)
	end

	buffs.unit = frame.type

	buffs:RegisterUnitEvent("UNIT_AURA", buffs.unit)
	buffs:RegisterEvent("PLAYER_ENTERING_WORLD")
	buffs:RegisterEvent("UPDATE_SHAPESHIFT_FORMS")
	buffs:RegisterEvent("UNIT_DISPLAYPOWER")
	buffs:RegisterEvent("UNIT_POWER_FREQUENT")
	buffs:RegisterEvent("PLAYER_LEVEL_UP")
	buffs:RegisterEvent("PLAYER_TALENT_UPDATE")

	buffs:SetScript("OnEvent", function(self, event, ...)
		buffUpdate(self, event, ...)
	end)

	return buffs
end

function UF:UpdateBuffFrame(frame)
	frame.buffs.buffSize = (SN.db["unitframe"][frame.type].width / SN.db["unitframe"][frame.type].auras.maxInRow)
	frame.buffs:SetSize(frame:GetWidth(), frame.buffs.buffSize * 2)
	
	frame.buffs:ClearAllPoints()

	if UF.classPower and UF.classPower:IsVisible() and frame.type == "player" then
		frame.buffs:SetPoint("TOPLEFT", UF.classPower, "TOPLEFT", 0, 1)
	else
		frame.buffs:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 1)
	end

	buffUpdate(frame.buffs, nil, nil)
end