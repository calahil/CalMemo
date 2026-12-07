------------------------------------------------------------------------------------------
--Player Frame Setup----------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB
local LSM = LibStub("LibSharedMedia-3.0")
local UF = SN:GetModule("unitframe")

local castbar

local test = false

SN.Options.args.unitframe.args.playerframe = {
	type = "group",
	name = L["Player Frame"],
	hidden = function() return not SN.db["unitframe"].enable end,
	get = function(info) return SN.db["unitframe"]["player"][info[#info]] end,
	set = function(info, value)
		SN.db["unitframe"]["player"][info[#info]] = value
		UF:UpdateUF(UF.frames["player"])
	end,
	childGroups = "select",
	args = {
		reset = {
			order = 0,
			type = "execute",
			name = L["Reset"],
			func = function()
				if InCombatLockdown() then 
					SN:Print(L["Can not do that while in combat"])
				else
					UF:ResetUnit("player")
				end
			end,
		},
		h1 = {
			order = 2,
			type = "header",
			name = "Dimensions",
		},
		width = {
			type = "range",
			name = L["Width of Player Frame"],
			order = 4,
			min = 190, max = 500, step = 1,
		},
		height = {
			type = "range",
			name = L["Height of Player Frame"],
			order = 5,
			min = 12, max = 100, step = 1,
		},
		h2 = {
			order = 6,
			type = "header",
			name = "Buff/Debuff",
		},
		maxInRow = {
			type = "range",
			name = L["Max Number of Buffs/Debuffs per Row"],
			order = 7,
			min = 4, max = 10, step = 1,
			get = function(info) return SN.db["unitframe"]["player"]["buffdebuff"][info[#info]] end,
			set = function(info, value)
				SN.db["unitframe"]["player"]["buffdebuff"][info[#info]] = value
				UF:UpdateUF(UF.frames["player"])
			end,
		},
		runTest = {
			order = 8,
			type = "toggle",
			name = "Test Bars",
			get = function(info) return test end,
			set = function(info, value)
				test = value
				if value then
					UF.frames["player"].buffs:RunTest(14)
					UF.frames["player"].debuffs:RunTest(14)
				else
					UF.frames["player"].buffs:StopTest()
					UF.frames["player"].debuffs:StopTest()
				end				
			end,
		},
		castbar = {
			type = "group",
			name = L["Castbar"],
			get = function(info) return SN.db["unitframe"]["player"]["castbar"][info[#info]] end,
			set = function(info, value)
				SN.db["unitframe"]["player"]["castbar"][info[#info]] = value
				UF:UpdateUF(UF.frames["player"])
			end,
			args = {
				width = {
					type = "range",
					name = L["Width of Castbar Frame"],
					order = 0,
					min = 190, max = 500, step = 1,
				},
				height = {
					type = "range",
					name = L["Height of Castbar Frame"],
					order = 1,
					min = 12, max = 100, step = 1,
				},
				lag = {
					name = L["Enable the Castbar Lag Bar"],
					type = "toggle",
					order = 3,
				},
			},
		},
	},
}

local function UpdateStatus(self)
	if IsResting() then
		self.resticon:Show()
	else
		self.resticon:Hide()
	end

	if self.inCombat then
		self.combaticon:Show()
	else
		self.combaticon:Hide()
	end
end

function UF:playerCreate(self)
	UF:CreateUnit("player")

	UF.frames["player"]:SetScript("OnEvent", function(self, event, ...)
		if event == "PLAYER_ENTERING_WORLD" then
			UF:UpdateUnit(self)
			UpdateStatus(self)
			self:UnregisterEvent("PLAYER_ENTERING_WORLD")
		elseif event == "UNIT_LEVEL" then
			UF:UpdateUnit(self)
		elseif event == "PLAYER_REGEN_DISABLED" then
			self.inCombat = true
			UpdateStatus(self)
		elseif event == "PLAYER_REGEN_ENABLED" then
			self.inCombat = false
			UpdateStatus(self)
		elseif event == "PLAYER_UPDATE_RESTING" then
			UpdateStatus(self)
		end
	end)
	
	UF.frames["player"].type = "player"
	UF.frames["player"]:RegisterEvent("PLAYER_ENTERING_WORLD")
	UF.frames["player"]:RegisterEvent("UNIT_LEVEL")
	UF.frames["player"]:RegisterEvent("PLAYER_REGEN_DISABLED")
	UF.frames["player"]:RegisterEvent("PLAYER_REGEN_ENABLED")
	UF.frames["player"]:RegisterEvent("PLAYER_UPDATE_RESTING")

	SecureUnitButton_OnLoad(UF.frames["player"], "player")

end