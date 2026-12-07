------------------------------------------------------------------------------------------
--Warlock Resources-----------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB

if SN.playerClass ~= "WARLOCK" then return end

local LSM = LibStub("LibSharedMedia-3.0")
local UF = SN:GetModule("unitframe")

local MODNAME = "shards"

local SHARD = UF:NewModule(MODNAME, "AceEvent-3.0")

local MAX_POWER_PER_EMBER = 10
local SPELL_POWER_DEMONIC_FURY = SPELL_POWER_DEMONIC_FURY
local SPELL_POWER_BURNING_EMBERS = SPELL_POWER_BURNING_EMBERS
local SPELL_POWER_SOUL_SHARDS = SPELL_POWER_SOUL_SHARDS
local SPEC_WARLOCK_DESTRUCTION = SPEC_WARLOCK_DESTRUCTION
local SPEC_WARLOCK_AFFLICTION = SPEC_WARLOCK_AFFLICTION
local SPEC_WARLOCK_DEMONOLOGY = SPEC_WARLOCK_DEMONOLOGY
local maxShards = SN["classMaxResourceBar"]["WARLOCK"]

function SHARD:Init()
	
	local frame = UF:PowerBubbles(maxShards)

	frame:SetScript("OnEvent", function(self, event, ...)
		SHARD:ShardEvents(self)
	end)
	frame:Hide()

	UF.classPower["shards"] = frame
end

function SHARD:Enable()
	UF.classPower["shards"]:Show()
	UF.classPower["shards"]:RegisterEvent("UNIT_POWER")
	UF.classPower["shards"]:RegisterEvent("PLAYER_TALENT_UPDATE")
	UF.classPower["shards"]:RegisterEvent("PLAYER_ENTERING_WORLD")
	UF.classPower["shards"]:RegisterEvent("UNIT_DISPLAYPOWER")
	SHARD:ShardEvents(UF.classPower["shards"])
	WarlockPowerFrame:Hide()
	WarlockPowerFrame:UnregisterAllEvents()
	collectgarbage("collect")
end

function SHARD:Disable()
	UF.classPower["shards"]:UnregisterAllEvents()
	UF.classPower["shards"]:Hide()
	WarlockPowerFrame:Show()
	WarlockPowerFrame:GetScript("OnLoad")(WarlockPowerFrame)
	collectgarbage("collect")
end

local GetSpecialization = GetSpecialization
local UnitPowerMax = UnitPowerMax
local UnitPower = UnitPower

function SHARD:ShardEvents(self)
	local color = SN.media.classResources.WARLOCK
	local spec = GetSpecialization()
	local parent = self:GetParent()
	
	SN:Debug("ACTIVATED EVENT")
	SN:Debug("Spec is: "..tostring(spec))

	if spec then
		if not self:IsShown() then 
			self:Show()
		end

		for i = 1, maxShards do
			self[i]:Show()
			self[i]:SetStatusBarColor(color[spec][1], color[spec][2], color[spec][3], 1)
			self[i]:SetBackdropColor(color[spec][1], color[spec][2], color[spec][3], 0.2)
		end
		
		if spec == SPEC_WARLOCK_DESTRUCTION then	
			local maxPower = UnitPowerMax("player", SPELL_POWER_BURNING_EMBERS, true)
			local power = UnitPower("player", SPELL_POWER_BURNING_EMBERS, true)
			local numEmbers = power / MAX_POWER_PER_EMBER
			local numBars = floor(maxPower / MAX_POWER_PER_EMBER)
			self.number = numBars
			
			if numBars == 3 then
				self[4]:Hide()
			else
				self[4]:Show()
			end

			for i = 1, numBars do
				self[i]:SetSize((parent:GetWidth() - (numBars + 1)) / numBars, self[i]:GetHeight())
				if i == 1 then
					self[i]:SetPoint("LEFT", self, 1, 0)
				else
					self[i]:SetPoint("LEFT", self[(i - 1)], "RIGHT", 1, 0)
				end

				self[i]:SetMinMaxValues((MAX_POWER_PER_EMBER * i) - MAX_POWER_PER_EMBER, MAX_POWER_PER_EMBER * i)
				self[i]:SetValue(power)
			end
		elseif spec == SPEC_WARLOCK_AFFLICTION then
			local numShards = UnitPower("player", SPELL_POWER_SOUL_SHARDS)
			local numBars = UnitPowerMax("player", SPELL_POWER_SOUL_SHARDS)
			self.number = numBars
			
			for i = 1, numBars do
				
				self[i]:SetSize((parent:GetWidth() - (numBars + 1)) / numBars, self[i]:GetHeight())
				self[i]:SetMinMaxValues(0, 1)
				self[i]:SetValue(1)
				if i == 1 then
					self[i]:SetPoint("LEFT", self, 1, 0)
				else
					self[i]:SetPoint("LEFT", self[(i - 1)], "RIGHT", 1, 0)
				end
				if i <= numShards then
					self[i]:SetAlpha(1)
				else
					self[i]:SetAlpha(0.1)
				end
			end
		elseif spec == SPEC_WARLOCK_DEMONOLOGY then
			local power = UnitPower("player", SPELL_POWER_DEMONIC_FURY)
			local maxPower = UnitPowerMax("player", SPELL_POWER_DEMONIC_FURY)
			
			self.number = 1
			self[2]:Hide()
			self[3]:Hide()
			self[4]:Hide()

			self[1]:SetSize((parent:GetWidth() - 2), self[i]:GetHeight())
			self[1]:SetMinMaxValues(0, maxPower)
			self[1]:SetValue(power)
		end
	else
		if self:IsShown() then 
			self:Hide()
		end
	end
end

function SHARD:Lock()
	UF.classPower["shards"]:Show()
end

function SHARD:Unlock()
	UF.classPower["shards"]:Hide()
end

function SHARD:Reset()
end

function SHARD:ApplySettings()
	local spec = GetSpecialization()
	local number = UF.classPower["shards"].number

	UF.classPower["shards"]:SetSize(UF.classPower:GetWidth(), UF.classPower:GetHeight())

	if spec == 1 or 3 then
		for i = 1, number do
			UF.classPower["shards"][i]:SetSize((UF.classPower["shards"]:GetWidth() - (number + 1)) / number, UF.classPower["shards"]:GetHeight() - 2)
			UF.classPower["shards"][i]:SetStatusBarTexture(LSM:Fetch("statusbar", SN.db["classResources"].texture))
		end
	elseif spec == 2 then
		UF.classPower["shards"][1]:SetSize((UF.classPower["shards"]:GetWidth() - 2), UF.classPower["shards"]:GetHeight() - 2)
		UF.classPower["shards"][1]:SetStatusBarTexture(LSM:Fetch("statusbar", SN.db["classResources"].texture))
	end
end