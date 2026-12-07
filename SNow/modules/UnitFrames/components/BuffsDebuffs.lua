------------------------------------------------------------------------------------------
--Buff and Debuff Frame Setup-------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, F, T, M, _ = unpack(select(2,...))
local LSM = LibStub("LibSharedMedia-3.0")
local UF = SN:GetModule("unitframe")

local maxRows = 2

UF.TimeColors = {
	[0] = "|cffeeeeee",
	[1] = "|cffeeeeee",
	[2] = "|cffeeeeee",
	[3] = "|cffeeeeee",
	[4] = "|cfffe0000",
}

-- short and long aura time formats
UF.TimeFormats = {
	[0] = { "%dd", "%dd" },
	[1] = { "%d", "%dh" },
	[2] = { "%dm", "%dm" },
	[3] = { "%ds", "%d" },
	[4] = { "%.1fs", "%.1f" },
}

local function UpdateDuration(self, elapsed)
	self.expiration = self.expiration - elapsed
	if self.nextupdate > 0 then
		self.nextupdate = self.nextupdate - elapsed
		return
	end
	
	if(self.expiration <= 0) then
		self:SetScript("OnUpdate", nil)
		self.duration:SetText("")
		return
	end

	local timervalue, formatid
	timervalue, formatid, self.nextupdate = SN:GetTimeInfo(self.expiration, 4)

	self.duration:SetFormattedText(("%s%s|r"):format(UF.TimeColors[formatid], UF.TimeFormats[formatid][2]), timervalue)
end

local function updateBuffAchors(self)
	local buff
	local previousBuff

	for i = 1, self.actualBuffs do
		buff = _G[self:GetName().."Buff"..i]
		buff:ClearAllPoints()
		if i < (SN.db["unitframe"][self:GetParent().type].buffdebuff.maxInRow + 1) then
			if i == 1 then
				buff:SetPoint("BOTTOMLEFT", self, 0, 0)
			else
				buff:SetPoint("BOTTOMLEFT", previousBuff, "BOTTOMRIGHT", self.space, 0)
			end
		elseif i >= (SN.db["unitframe"][self:GetParent().type].buffdebuff.maxInRow + 1) then
			if i == (SN.db["unitframe"][self:GetParent().type].buffdebuff.maxInRow + 1) then
				buff:SetPoint("BOTTOMLEFT", self, 0, self.buffSize)
			else
				buff:SetPoint("BOTTOMLEFT", previousBuff, "BOTTOMRIGHT", self.space, 0)
			end
		end
		previousBuff = buff
	end
end

local function updateDebuffAnchors(self)
	local debuff
	local previousDebuff
	
	for i = 1, self.actualDebuffs do
		debuff = _G[self:GetName().."Debuff"..i]
		debuff:ClearAllPoints()
		if i < (SN.db["unitframe"][self:GetParent().type].buffdebuff.maxInRow + 1) then
			if i == 1 then
				debuff:SetPoint("BOTTOMLEFT", self, 0, 0)
			else
				debuff:SetPoint("BOTTOMLEFT", previousDebuff, "BOTTOMRIGHT", self.space, 0)
			end
		elseif i >= (SN.db["unitframe"][self:GetParent().type].buffdebuff.maxInRow + 1) then
			if i == (SN.db["unitframe"][self:GetParent().type].buffdebuff.maxInRow + 1) then
				debuff:SetPoint("BOTTOMLEFT", self, 0, self.buffSize)
			else
				debuff:SetPoint("BOTTOMLEFT", previousDebuff, "BOTTOMRIGHT", self.space, 0)
			end
		end
		previousDebuff = debuff
	end
end

local UnitIsUnit = UnitIsUnit
local UnitCanAssist = UnitCanAssist
local UnitBuff = UnitBuff

local function buffUpdate(self, event, ...)
	if event == "PLAYER_ENTERING_WORLD" then
		self:UnregisterEvent("PLAYER_ENTERING_WORLD")
	end
	--Update Buffs
	local frame, frameName
	local frameIcon, frameCount, frameCooldown
	local name, rank, icon, count, debuffType, duration, expiration, caster, canStealOrPurge, spellId, _
	local frameStealable
	local numBuffs = 0
	local playerIsTarget = UnitIsUnit("player", self.unit)
	local selfName = self:GetName()
	local canAssist = UnitCanAssist("player", self.unit)
	
	self.actualBuffs = 0

	local filter
	if SHOW_CASTABLE_BUFFS == "1" and canAssist then
		filter = "RAID"
	end
	
	for i = 1, self.maxBuffs do
		name, rank, icon, count, debuffType, duration, expiration, caster, canStealOrPurge, _ , spellId = UnitBuff(self.unit, i, filter)
		
		frameName = selfName.."Buff"..(i)
		frame = _G[frameName]
		if not frame then
			if not icon then
				break
			else
				frame = CreateFrame("Button", frameName, self, "TargetBuffFrameTemplate")
				frame:SetSize(self.buffSize, self.buffSize)
				frame.unit = self.unit
			end
		end
		if icon and (not self.maxBuffs or i <= self.maxBuffs) then
			frame:SetID(i)

			-- set the icon
			frameIcon = _G[frameName.."Icon"]
			frameIcon:SetTexture(icon)

			-- set the count
			frameCount = _G[frameName.."Count"]
			if count > 1 then
				frameCount:SetFont(LSM:Fetch("font", SN.db["unitframe"].font), SN.db["unitframe"].fontsize, "OUTLINE")
				frameCount:SetText(count)
				frameCount:Show()
			else
				frameCount:Hide()
			end
			
			-- Handle cooldowns
			frameCooldown = _G[frameName.."Cooldown"]
			frameCooldown:Hide()

			if not frame.duration then
				frame.duration = frame:CreateFontString(frameName.."Duration", "OVERLAY")
				frame.duration:SetPoint("CENTER", frame)
				frame.duration:SetFont(LSM:Fetch("font", SN.db["unitframe"].font), SN.db["unitframe"].fontsize, "OUTLINE")
				frame.duration:SetJustifyH("CENTER")
			end

			if expiration and duration ~= 0 then
				frame.expirationTime = expiration
				frame.expiration = expiration - GetTime()
				frame.nextupdate = -1
				frame:SetScript("OnUpdate", UpdateDuration)
				
				if frame.expirationTime ~= expiration  then
					frame.expirationTime = expiration
					frame.expiration = expiration - GetTime()
					frame.nextupdate = -1
				end
			end	
			if duration == 0 or expiration == 0 then
				frame:SetScript("OnUpdate", nil)
				if frame.duration:GetFont() then
					frame.duration:SetText("")
				end
			end

			-- Show stealable frame if the target is not the current player and the buff is stealable.
			frameStealable = _G[frameName.."Stealable"]
			if not playerIsTarget and canStealOrPurge then
				frameStealable:Show()
			else
				frameStealable:Hide()
			end


			numBuffs = numBuffs + 1
			self.actualBuffs = self.actualBuffs + 1

			frame:ClearAllPoints()
			frame:SetSize(self.buffSize, self.buffSize)
			frame:Show()
		else
			frame:Hide()
			frame.timeLeft = nil
		end
	end
	updateBuffAchors(self)
end

local UnitCanAttack = UnitCanAttack
local UnitDebuff = UnitDebuff

local function debuffUpdate(self, event, ...)
	if event == "PLAYER_ENTERING_WORLD" then
		self:UnregisterEvent("PLAYER_ENTERING_WORLD")
	end

	--Update Debuffs
	local frame, frameName
	local frameIcon, frameCount, frameCooldown
	local name, rank, icon, count, debuffType, duration, expirationTime, caster, canStealOrPurge, spellId, _
	local frameStealable
	local numBuffs = 0
	local playerIsTarget = UnitIsUnit("player", self.unit)
	local selfName = self:GetName()
	local canAssist = UnitCanAssist("player", self.unit)

	local color
	local frameBorder
	local numDebuffs = 0
	local isEnemy = UnitCanAttack("player", self.unit)
	
	if SHOW_DISPELLABLE_DEBUFFS == "1" and canAssist then
		filter = "RAID"
	else
		filter = nil
	end
	self.actualDebuffs = 0

	local frameNum = 1
	local index = 1
	
	while frameNum <= (self.maxDebuffs or maxDebuffs) do
		local debuffName = UnitDebuff(self.unit, index, filter)
		if debuffName then
			name, rank, icon, count, debuffType, duration, expiration, caster = UnitDebuff(self.unit, index, filter)
			frameName = selfName.."Debuff"..frameNum
			frame = _G[frameName]

			if icon then
				if not frame then
					frame = CreateFrame("Button", frameName, self, "TargetDebuffFrameTemplate")
					frame:SetSize(self.buffSize, self.buffSize)
					frame.unit = self.unit
				end
				frame:SetID(index)

				-- set the icon
				frameIcon = _G[frameName.."Icon"]
				frameIcon:SetTexture(icon)

				-- set the count
				frameCount = _G[frameName.."Count"]
				if count > 1 then
					frameCount:SetFont(LSM:Fetch("font", SN.db["unitframe"].font), SN.db["unitframe"].fontsize, "OUTLINE")
					frameCount:SetText(count)
					frameCount:Show()
				else
					frameCount:Hide()
				end

				-- Handle cooldowns
				frameCooldown = _G[frameName.."Cooldown"]
				frameCooldown:Hide()
				
				if not frame.duration then
					frame.duration = frame:CreateFontString(frameName.."Duration", "OVERLAY")
					frame.duration:SetPoint("CENTER", frame)
					frame.duration:SetFont(LSM:Fetch("font", SN.db["unitframe"].font), SN.db["unitframe"].fontsize, "OUTLINE")
					frame.duration:SetJustifyH("CENTER")
				end

				if expiration and duration ~= 0 then
					frame.expirationTime = expiration
					frame.expiration = expiration - GetTime()
					frame.nextupdate = -1
					frame:SetScript("OnUpdate", UpdateDuration)

					if frame.expirationTime ~= expiration  then
						frame.expirationTime = expiration
						frame.expiration = expiration - GetTime()
						frame.nextupdate = -1
					end
				end	
				if duration == 0 or expiration == 0 then
					frame:SetScript("OnUpdate", nil)
					if frame.duration:GetFont() then
						frame.duration:SetText("")
					end
				end

				-- set debuff type color
				if debuffType then
					color = DebuffTypeColor[debuffType]
				else
					color = DebuffTypeColor["none"]
				end
				frameBorder = _G[frameName.."Border"]
				frameBorder:SetTexture("Interface\\AddOns\\SNow\\media\\textures\\border_medium")
				frameBorder:SetTexCoord(0, 1, 0, 1)
				frameBorder:SetSize(self.buffSize - 2, self.buffSize - 2)
				frameBorder:ClearAllPoints()
				frameBorder:SetPoint("CENTER", frame)
				frameBorder:SetVertexColor(color.r, color.g, color.b)

				numDebuffs = numDebuffs + 1

				frame:ClearAllPoints()
				frame:SetSize(self.buffSize, self.buffSize)
				frame:Show()
					
				frameNum = frameNum + 1
				
			end
			index = index + 1
			self.actualDebuffs = self.actualDebuffs + 1
		else
			break
		end
	end
	
	for i = frameNum, MAX_TARGET_DEBUFFS do
		local frame = _G[selfName.."Debuff"..i]
		if frame then
			frame:Hide()
			frame.timeLeft = nil
		else
			break
		end
	end
	updateDebuffAnchors(self)
end

function UF:UpdateUnitAuras(self)
	buffUpdate(self.buffs)
	debuffUpdate(self.debuffs)
end

function UF:CreateBuffFrame(frame)

	local buffFrame = CreateFrame("Frame", frame:GetName().."BuffsFrame", frame)
	
	if UF.classPower and UF.classPower:IsVisible() and frame.type == "player" then
		buffFrame:SetPoint("BOTTOMLEFT", UF.classPower, "TOPLEFT", 0, 1)
	else
		buffFrame:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 0, 1)
	end
	
	buffFrame.space = 0

	buffFrame.buffSize = (SN.db["unitframe"][frame.type].width / SN.db["unitframe"][frame.type].buffdebuff.maxInRow)
	buffFrame:SetSize(frame:GetWidth(), buffFrame.buffSize * 2)
	buffFrame.unit = frame.type
	buffFrame.maxBuffs = SN.db["unitframe"][frame.type].buffdebuff.maxInRow * 2
	buffFrame.actualBuffs = 0

	buffFrame:RegisterUnitEvent("UNIT_AURA", frame.type)
	buffFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
	buffFrame:RegisterEvent("UPDATE_SHAPESHIFT_FORMS")
	buffFrame:RegisterEvent("UNIT_DISPLAYPOWER")
	buffFrame:RegisterEvent("UNIT_POWER_FREQUENT")
	buffFrame:RegisterEvent("PLAYER_LEVEL_UP")
	buffFrame:RegisterEvent("PLAYER_TALENT_UPDATE")

	buffFrame:SetScript("OnEvent", function(self, event, ...)
		buffUpdate(self, event, ...)
	end)
	
	return buffFrame
end

function UF:CreateDebuffFrame(frame)

	local debuffFrame = CreateFrame("Frame", frame:GetName().."DebuffsFrame", frame)
	debuffFrame:SetPoint("BOTTOMLEFT", frame.buffs, "TOPLEFT", 0, 0)

	debuffFrame.space = 0

	debuffFrame.buffSize = (SN.db["unitframe"][frame.type].width / SN.db["unitframe"][frame.type].buffdebuff.maxInRow)
	debuffFrame:SetSize(frame:GetWidth(), debuffFrame.buffSize * 2)
	debuffFrame.unit = frame.type
	debuffFrame.maxDebuffs = SN.db["unitframe"][frame.type].buffdebuff.maxInRow * 2

	debuffFrame:RegisterUnitEvent("UNIT_AURA", unit)
	debuffFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
	debuffFrame:SetScript("OnEvent", function(self, event, ...)
		debuffUpdate(self, event, ...)
	end)

	return debuffFrame
end

function UF:UpdateDebuffFrame(frame)
	frame.debuffs.buffSize = (SN.db["unitframe"][frame.type].width / SN.db["unitframe"][frame.type].auras.maxInRow)
	frame.debuffs:SetSize(frame:GetWidth(), frame.debuffs.buffSize * 2)
	
	frame.debuffs:ClearAllPoints()

	if frame.classpower then
		frame.debuffs:SetPoint("BOTTOMLEFT", frame.classpower, "TOPLEFT", 0, 1)
	else
		frame.debuffs:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 0, 1)
	end

	buffUpdate(frame.buffs, nil, nil)
end

function UF:UpdateDebuffFrame(frame)
	frame.debuffs.buffSize = (SN.db["unitframe"][frame.type].width / SN.db["unitframe"][frame.type].buffdebuff.maxInRow)
	frame.debuffs:SetSize(frame:GetWidth(), frame.debuffs.buffSize * 2)

	debuffUpdate(frame.debuffs, nil, nil)
end
