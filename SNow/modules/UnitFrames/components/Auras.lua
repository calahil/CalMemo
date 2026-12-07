------------------------------------------------------------------------------------------
--Aura Overlay Setup----------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, F, T, M, _ = unpack(select(2,...))
local LSM = LibStub("LibSharedMedia-3.0")
local UF = SN:GetModule("unitframe")

--local ISPCT = LibStub("LibGroupInSpecT-1.0")

local DispellColor = {
	["Magic"]	= {.2, .6, 1},
	["Curse"]	= {.6, 0, 1},
	["Disease"]	= {.6, .4, 0},
	["Poison"]	= {0, .6, 0},
	["none"] = { .23, .23, .23},
}

local DispelClasses = {
	["PRIEST"] = {
		["Magic"] = "ALL",
		["Disease"] = "ALL"
	},
	["SHAMAN"] = {
		["Magic"] = "HEALER",
		["Curse"] = "ALL"
	},
	["PALADIN"] = {
		["Poison"] = "ALL",
		["Magic"] = "HEALER",
		["Disease"] = "ALL"
	},
	["MAGE"] = {
		["Curse"] = "ALL"
	},
	["DRUID"] = {
		["Magic"] = "HEALER",
		["Curse"] = "ALL",
		["Poison"] = "ALL",
	},
	["MONK"] = {
		["Magic"] = "HEALER",
		["Disease"] = "ALL",
		["Poison"] = "ALL"
	}
}

local AuraTypes = {
    ["SPELL_AURA_APPLIED"]      = 1,
    ["SPELL_AURA_APPLIED_DOSE"] = 1,
    ["SPELL_AURA_REMOVED"]      = 0,
    ["SPELL_AURA_APPLIED_DOSE"] = 1,
    ["SPELL_AURA_REMOVED_DOSE"] = 0,
    ["UNIT_DIED"] = 0,
}

local SpellTypes = {
    ["SPELL_MISSED"]        = true,
    ["SPELL_CAST_START"]    = true,
    ["SPELL_CAST_FAILED"]   = true,
    ["SPELL_CAST_SUCCESS"]  = true,
    ["SPELL_DISPEL_FAILED"] = true,
}

--UF.RaidMemberData = {}

--function UF:RosterUpdate(event, guid, unit, info)
--	UF.RaidMemberData[guid] = info
--end

--function UF:RosterRemove(event, guid)
--	UF.RaidMemberData[guid] = nil
--end

local name, rank, icon, count, debuffType, duration, expirationTime, unitCaster, isStealable, _, spellId
local StoredDebuffIndex
local DebuffUnitCache = {}

local function GetUnitDebuff(unit, i)
    name, rank, icon, count, debuffType, duration, expirationTime, _, _, _, spellId = UnitDebuff (unit, i)
	
    if name then
        return true
    else
        return false
    end
end
	
local function GetDebuffsOnUnit(unit)

    -- create a Debuff table for this unit if there is not already one
    if not DebuffUnitCache[unit] then
        DebuffUnitCache[unit] = {}
    end

    -- This is just a shortcut for easier readability
    local ThisUnitDebuffs = DebuffUnitCache[unit]

    i = 1                  -- => to index all debuffs
    StoredDebuffIndex = 1  -- => this index only debuffs with a type

    -- iterate all available debuffs
    while true do
        GetUnitDebuff(unit, i)

        -- If we found a type, register the Debuff
        if debuffType then
            -- Create a Debuff index entry if necessary
            if (not ThisUnitDebuffs[StoredDebuffIndex]) then
                ThisUnitDebuffs[StoredDebuffIndex] = {}
            end

            ThisUnitDebuffs[StoredDebuffIndex].duration       = Duration
            ThisUnitDebuffs[StoredDebuffIndex].expirationTime = ExpirationTime
            ThisUnitDebuffs[StoredDebuffIndex].count		  = count
            ThisUnitDebuffs[StoredDebuffIndex].debuffType     = debuffType
            ThisUnitDebuffs[StoredDebuffIndex].name           = name
            ThisUnitDebuffs[StoredDebuffIndex].index          = i

            -- we can't use i, else we wouldn't have contiguous indexes in the table
            StoredDebuffIndex = StoredDebuffIndex + 1
        end

        i = i + 1
	end
    return ThisUnitDebuffs
end

local function DebuffColorFrame(self, dbType, bool)
	if bool then
		local color = DispellColor[dbType] or DispellColor.none
		self.rdebuffs:SetVertexColor(color.r, color.g, color.b, self.rdebuffs.DebuffHighlightAlpha or .5)
		self.rdebuffs:Show()
	else
		self.rdebuffs:Hide()
	end
end

local function UpdateDebuff(self)
	local tempDebuffTable = GetDebuffsOnUnit(self.unit)
	
	for i = 1, #tempDebuffTable do
		if DispelClasses[SN.playerClass][tempDebuffTable[i].debuffType] then
			
			if GetSpecializationRole(GetSpecialization()) == "HEALER" then
				DebuffColorFrame(self, tempDebuffTable[i].debuffType, true)
			elseif DispelClasses[SN.playerClass][tempDebuffTable[i].debuffType] == "ALL" then
				DebuffColorFrame(self, tempDebuffTable[i].debuffType, true)
			else
				DebuffColorFrame(self, nil, false)
			end
		end
		return
	end
end

function UF:TurnOnRaidDebuffs(frame)
	frame.subEvent:RegisterUnitEvent("UNIT_AURA", frame.unit)
end

function UF:TurnOffRaidDebuffs(frame)
	frame.subEvent:UnregisterAllEvents()
end

function UF:CreateRaidDebuffs(frame)
	local debEvents = CreateFrame("Frame", nil, frame)
	local debuffs = frame:CreateTexture(nil, "OVERLAY")
	debuffs:SetPoint("TOPLEFT", frame.healthbar, "TOPLEFT", 1, -1)
	debuffs:SetPoint("BOTTOMRIGHT", frame.healthbar, "BOTTOMRIGHT", -1, 1)
	debuffs:SetTexture(SN.media.media.blankTex)
	debuffs:SetVertexColor(0, 0, 0, 0)
	debuffs:SetBlendMode("ADD")
	debuffs.DebuffHighlightFilter = true
	debuffs.DebuffHighlightAlpha = 0.45
	
	debuffs:SetParent(frame.healthbar)
	
	frame.subEvent = debEvents
	
	frame.subEvent:SetScript("OnEvent", function(self, ...)
		local parent = self:GetParent()

		if not parent.unit then return end
		if not DispelClasses[SN.playerClass] then return end
		
		UpdateDebuff(parent)
	end)
	--ISPCT.RegisterCallback(SN, "GroupInSpecT_Update", "RosterUpdate")
	--ISPCT.RegisterCallback(SN, "GroupInSpecT_Remove", "RosterRemove")

	return debuffs
end