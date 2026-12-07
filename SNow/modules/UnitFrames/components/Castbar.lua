------------------------------------------------------------------------------------------
--Cast Bar--------------------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB
local LSM = LibStub("LibSharedMedia-3.0")
local UF = SN:GetModule("unitframe")

UF.castbars = {}

local channelTicks = {
	-- warlock
}
	--[GetSpellInfo(1120)] = 6, -- drain soul
	--[GetSpellInfo(689)] = 6, -- drain life
	--[GetSpellInfo(103103)] = 4, -- malefic grasp
	--[GetSpellInfo(108371)] = 6, -- harvest life
	---- druid
	--[GetSpellInfo(740)] = 4, -- Tranquility
	--[GetSpellInfo(16914)] = 10, -- Hurricane
	--[GetSpellInfo(106996)] = 10, -- Astral Storm
	---- priest
	--[GetSpellInfo(15407)] = 3, -- mind flay
	--[GetSpellInfo(48045)] = 5, -- mind sear
	--[GetSpellInfo(47540)] = 2, -- penance
	---- mage
	--[GetSpellInfo(5143)] = 5, -- arcane missiles
	--[GetSpellInfo(10)] = 8, -- blizzard
	--[GetSpellInfo(12051)] = 3, -- evocation

local function getChannelingTicks(spell)
	return channelTicks[spell] or 0
end

local sparkfactory = {
	__index = function(t,k)
		local spark = UF.castbars["player"]:CreateTexture(nil, 'OVERLAY')
		t[k] = spark
		spark:SetTexture("Interface\\CastingBar\\UI-CastingBar-Spark")
		spark:SetVertexColor(1, 1, 1, 0.5)
		spark:SetBlendMode("ADD")
		spark:SetWidth(16)
		spark:SetHeight(UF.castbars["player"]:GetHeight())
		return spark
	end
}

local barticks = setmetatable({}, sparkfactory)

function UF:setBarTicks(ticknum)
	if( ticknum and ticknum > 0) then
		local delta = ( UF.castbars["player"].status:GetWidth() / ticknum )
		for k = 1, ticknum do
			local t = barticks[k]
			t:ClearAllPoints()
			t:SetPoint("CENTER", UF.castbars["player"].status, "LEFT", delta * (k - 1), 0 )
			t:Show()
		end
		for k = ticknum + 1, #barticks do
			barticks[k]:Hide()
		end
	else
		barticks[1].Hide = nil
		for i = 1, #barticks do
			barticks[i]:Hide()
		end
	end
end

local UnitClass = UnitClass

function UF:CreateCastbar(frame)
	local unit = frame:GetAttribute("unit")

	--The castbar statusbar holder
	local castbar = CreateFrame("Frame", frame:GetName().."_CastBar", frame)
	
	local point1, parent, point2, x, y = unpack(SN.db["frames"][frame.type.."castbar"])
	
	if not parent then
		parent = frame:GetName()
	end
	castbar:SetPoint(point1, parent, point2, x, y)

	castbar:SetSize(SN.db["unitframe"][frame.type].castbar.width, SN.db["unitframe"][frame.type].castbar.height)
	castbar.unit = unit
	SN:SetTemplate(castbar)
	
	castbar.isUnit = true
	castbar.db = frame.type.."castbar"
	castbar.displayName = castbar:GetName()

	local class, classFileName, classID = UnitClass(unit)
	local colortmp = RAID_CLASS_COLORS[classFileName]
	if not colortmp then
		colortmp = { r = 1, g = 1, b = 1}
	end
	local color = { colortmp.r, colortmp.g, colortmp.b }

	--The castbar statusbar
	castbar.status = CreateFrame("StatusBar", castbar:GetName().."Status", castbar)
	castbar.status:SetPoint("CENTER", castbar)

	castbar.status:SetSize(castbar:GetWidth() - 2, castbar:GetHeight() - 2)
	castbar.status:SetStatusBarTexture(LSM:Fetch("statusbar", SN.db["unitframe"].texture))
	castbar.status:SetStatusBarColor(unpack(color))


	castbar.status:SetScript("OnEvent", function(self, event, ...)
		UF:CastbarEvents(self, event, ...)
	end)
	
	--The castbar icon
	castbar.icon = castbar:CreateTexture(nil, "OVERLAY")
	castbar.icon:SetPoint("TOPLEFT")
	castbar.icon:SetPoint("BOTTOMLEFT")
	castbar.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

	--The castbar statusbar time text
	castbar.status.timeText = castbar.status:CreateFontString(nil, "OVERLAY")
	castbar.status.timeText:SetPoint("RIGHT", castbar.status)
	castbar.status.timeText:SetFont(LSM:Fetch("font", SN.db["unitframe"].font), SN.db["unitframe"].fontsize, "OUTLINE")
	castbar.status.timeText:SetJustifyH("RIGHT")
	
	--The castbar statusbar spell text
	castbar.status.castText = castbar.status:CreateFontString(nil, "OVERLAY")
	castbar.status.castText:SetPoint("LEFT", castbar.status)
	castbar.status.castText:SetFont(LSM:Fetch("font", SN.db["unitframe"].font), SN.db["unitframe"].fontsize, "OUTLINE")
	castbar.status.castText:SetJustifyH("LEFT")
	
	--The latency frame
	castbar.status.lag = castbar.status:CreateTexture(nil, "OVERLAY")
	castbar.status.lag:SetTexture(SN.media.media.blankTex)
	
	castbar.status:SetMinMaxValues(0, 1)
	castbar.status:SetValue(0)
	castbar.status.lag:Hide()
	
	castbar:Hide()
	CastingBarFrame:UnregisterAllEvents()
	CastingBarFrame:Hide()

	castbar.status:SetScript("OnUpdate", function(self, elapsed)
		local castbar = self:GetParent()
		if self.isCasting or self.isChanneling then
			if self.isChanneling then
				self.value = self.value - elapsed
				if self.value <= 0 then
					self:SetValue(self.maxValue)
					self.isCasting = nil
					self.isChanneling = nil
					self.timeText:SetText("")
					self.castText:SetText("")
					castbar.icon:SetTexture("")
					self:SetValue(0)
					castbar:Hide()
					if SN.db["unitframe"][frame.type].castbar.lag then
						self.lag:Hide()
					end
					return
				end
				self:SetValue(self.value)
			else
				self.value = self.value + elapsed
				if self.value >= self.maxValue then
					self:SetValue(self.maxValue)
					self.isCasting = nil
					self.isChanneling = nil
					self.timeText:SetText("")
					self.castText:SetText("")
					castbar.icon:SetTexture("")
					self:SetValue(0)
					castbar:Hide()
					if SN.db["unitframe"][frame.type].castbar.lag then
						self.lag:Hide()
					end
					return
				end
				self:SetValue(self.value)
			end
			--self.timeText:SetFormattedText("%.1f", self.value)
			self.timeText:SetText(("%.1f / %.1f"):format(self.value, self.maxValue))
		end
	end)
	castbar.status:RegisterEvent("UNIT_SPELLCAST_START")
	castbar.status:RegisterEvent("UNIT_SPELLCAST_STOP")
	castbar.status:RegisterEvent("UNIT_SPELLCAST_FAILED")
	castbar.status:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")
	castbar.status:RegisterEvent("UNIT_SPELLCAST_DELAYED")
	castbar.status:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START")
	castbar.status:RegisterEvent("UNIT_SPELLCAST_CHANNEL_STOP")
	castbar.status:RegisterEvent("UNIT_SPELLCAST_CHANNEL_UPDATE")
	
	castbar.mover = SN:CreateMover(castbar)
	
	UF.castbars[unit] =  castbar
end

local UnitCastingInfo = UnitCastingInfo
local GetNetStats = GetNetStats
local UnitChannelInfo = UnitChannelInfo

function UF:CastbarEvents(self, event, ...)
	local unitID = ...
	local frame = self:GetParent()
	if unitID ~= frame.unit then return end
	
	local class, classFileName, classID = UnitClass(unitID)
	local colortmp = RAID_CLASS_COLORS[classFileName]
	if not colortmp then
		colortmp = { r = 1, g = 1, b = 1}
	end
	local color = { colortmp.r, colortmp.g, colortmp.b }
	
	self:SetStatusBarColor(unpack(color))

	if event == "UNIT_SPELLCAST_START" then
		frame:Show()
		local spell, rank, displayName, icon, startTime, endTime, isTradeSkill = UnitCastingInfo(unitID)

		if spell then
			self.isCasting = true
			self.value = (GetTime() - (startTime / 1000))
			self.maxValue = (endTime - startTime) / 1000
			self:SetMinMaxValues(0, self.maxValue)
			self:SetValue(self.value)
			self.timeText:SetText(("%.1f / %.1f"):format(self.value, self.maxValue))
			frame.icon:SetTexture(icon)

			local size = self:GetHeight()
			frame.icon:ClearAllPoints()
			frame.icon:SetWidth(size - 2)
			frame.icon:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -1)
			frame.icon:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 1)

			self:SetWidth(frame:GetWidth() - (size + 2))
			self:SetPoint("TOPLEFT", frame, "TOPLEFT", size + 1, - 1)
			self:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", size + 1, 1)
			
			if frame.unit == "player" then
				UF:setBarTicks(0)
			end

			self.castText:SetText(displayName)
		end
		
		if SN.db["unitframe"][unitID].castbar.lag and unitID == "player" then
			local _, _, _, ms = GetNetStats()
			if ms ~= 0 then
				local perc = (self:GetWidth() / self.maxValue) * (ms / 1e5)
				if perc > 1 then perc = 1 end
							
				self.lag:ClearAllPoints()
				local side
				if self.isCasting then
					side = "RIGHT"
					self.lag:SetTexCoord(1-perc,1,0,1)
				else -- channeling
					side = "LEFT"
					self.lag:SetTexCoord(perc,1,0,1)
				end
				self.lag:SetDrawLayer("OVERLAY")
				self.lag:SetVertexColor(0.69, 0.31, 0.31, 0.75)
				self.lag:SetPoint(side, self, side)
				self.lag:SetWidth(self:GetWidth() * perc)
				self.lag:SetHeight(self:GetHeight())
				self.lag:Show()
			else
				self.lag:Hide()
			end
		end
	end

	if event == "UNIT_SPELLCAST_CHANNEL_START" then
		frame:Show()
		local spell, rank, displayName, icon, startTime, endTime, isTradeSkill = UnitChannelInfo(unitID)	
		
		if spell then
			self.isChanneling = true
			self.value = ((endTime / 1000) - GetTime())
			self.maxValue = (endTime - startTime) / 1000
			self:SetMinMaxValues(0, self.maxValue)
			self:SetValue(self.value)
			self.timeText:SetText(self.maxValue)
			frame.icon:SetTexture(icon)

			local size = frame:GetHeight()
			frame.icon:ClearAllPoints()
			frame.icon:SetWidth(size - 2)
			frame.icon:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -1)
			frame.icon:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 1)

			self:SetWidth(frame:GetWidth() - (size + 2))
			self:SetPoint("TOPLEFT", frame, "TOPLEFT", size + 1, - 1)
			self:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", size + 1, 1)

			self.castText:SetText(spell)
			
			if frame.unit == "player" then
				UF:setBarTicks(getChannelingTicks(spell))
			end

			if SN.db["unitframe"][unitID].castbar.lag and self.sendTime ~= nil and unitID == "player" then
				local _, _, _, ms = GetNetStats()
				if ms ~= 0 then
					local perc = (self:GetWidth() / self.maxValue) * (ms / 1e5)
					if perc > 1 then perc = 1 end
							
					self.lag:ClearAllPoints()
					local side
					if self.isCasting then
						side = "RIGHT"
						self.lag:SetTexCoord(1-perc,1,0,1)
					else -- channeling
						side = "LEFT"
						self.lag:SetTexCoord(perc,1,0,1)
					end
					self.lag:SetDrawLayer("OVERLAY")
					self.lag:SetVertexColor(0.69, 0.31, 0.31, 0.75)
					self.lag:SetPoint(side, self, side)
					self.lag:SetWidth(self:GetWidth() * perc)
					self.lag:SetHeight(self:GetHeight())
					self.lag:Show()
				else
					self.lag:Hide()
				end
			end
		end
	end

	if event == "UNIT_SPELLCAST_DELAYED" then
		local spell, rank, displayName, icon, startTime, endTime, isTradeSkill
		if event == "UNIT_SPELLCAST_DELAYED" then
			spell, rank, displayName, icon, startTime, endTime, isTradeSkill = UnitCastingInfo(unitID)
		else
			spell, rank, displayName, icon, startTime, endTime, isTradeSkill = UnitChannelInfo(unitID)
		end
   
		if startTime == nil then return end
   
		self.value = (GetTime() - (startTime / 1000))
		self.maxValue = (endTime - startTime) / 1000
		self:SetMinMaxValues(0, self.maxValue)
	end
	
	local function stopCasting(self, parent, unit)
		self.isCasting = nil
		self.isChanneling = nil
		self.timeText:SetText("")
		self.castText:SetText("")
		parent.icon:SetTexture("")
		self:SetValue(0)
		parent:Hide()
		if SN.db["unitframe"][unit].castbar.lag and unit == "player" then
			self.lag:Hide()
		end
	end

	if event == "UNIT_SPELLCAST_STOP" then
		stopCasting(self, frame, unitID)
	end

	if event == "UNIT_SPELLCAST_INTERRUPTED" then
		stopCasting(self, frame, unitID)
	end

	if event == "UNIT_SPELLCAST_FAILED" then
		stopCasting(self, frame, unitID)
	end
	
	if event == "UNIT_SPELLCAST_CHANNEL_STOP" then
		stopCasting(self, frame, unitID)
	end
end

function UF:UpdateCastbar(frame)
	SN.db["frames"][frame.type.."castbar"] = { SN:GetPoint(UF.castbars[frame.unit]) }
	UF.castbars[frame.unit]:SetPoint(unpack(SN.db["frames"][frame.type.."castbar"]))

	UF.castbars[frame.unit]:SetSize(SN.db["unitframe"][frame.type].castbar.width, SN.db["unitframe"][frame.type].castbar.height)
	UF.castbars[frame.unit].status:SetSize(SN.db["unitframe"][frame.type].castbar.width - 2, SN.db["unitframe"][frame.type].castbar.height - 2)
	UF.castbars[frame.unit].status:SetStatusBarTexture(LSM:Fetch("statusbar", SN.db["unitframe"].texture))
	UF.castbars[frame.unit].status.castText:SetFont(LSM:Fetch("font", SN.db["unitframe"].font), SN.db["unitframe"].fontsize, "OUTLINE")
	UF.castbars[frame.unit].status.timeText:SetFont(LSM:Fetch("font", SN.db["unitframe"].font), SN.db["unitframe"].fontsize, "OUTLINE")
end