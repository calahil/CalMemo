------------------------------------------------------------------------------------------
--Target Frame Setup----------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, F, T, M, _ = unpack(select(2,...))
local LSM = LibStub("LibSharedMedia-3.0")
local UF = SN:GetModule("unitframe")

SN.Options.args.unitframe.args.targetframe = {
	type = "group",
	name = L["Target Frame"],
	hidden = function() return not SN.db["unitframe"].enable end,
	get = function(info) return SN.db["unitframe"]["target"][info[#info]] end,
	set = function(info, value)
		SN.db["unitframe"]["target"][info[#info]] = value
		UF:UpdateUF(UF.frames["target"])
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
					UF:ResetUnit("target")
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
			name = L["Width of Target Frame"],
			order = 4,
			min = 190, max = 500, step = 1,
		},
		height = {
			type = "range",
			name = L["Height of Target Frame"],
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
			get = function(info) return SN.db["unitframe"]["target"]["buffdebuff"][info[#info]] end,
			set = function(info, value)
				SN.db["unitframe"]["target"]["buffdebuff"][info[#info]] = value
				UF:UpdateUF(UF.frames["target"])
			end,
		},
		castbar = {
			type = "group",
			name = L["Castbar"],
			get = function(info) return SN.db["unitframe"]["target"]["castbar"][info[#info]] end,
			set = function(info, value)
				SN.db["unitframe"]["target"]["castbar"][info[#info]] = value
				UF:UpdateUF(UF.frames["target"])
			end,
			args = {
				attach = {
					name = L["Attach Castbar to the Target Frame"],
					type = "toggle",
					order = 0,
				},
				width = {
					type = "range",
					name = L["Width of Castbar Frame"],
					order = 3,
					min = 190, max = 500, step = 1,
				},
				height = {
					type = "range",
					name = L["Height of Castbar Frame"],
					order = 4,
					min = 12, max = 100, step = 1,
				},
			},
		},
	},
}

function UF:targetCreate()
	
	UF:CreateUnit("target")

	UF.frames["target"].healthbar:SetStatusBarColor(0.0, 1.0, 0.0)
	
	UF.frames["target"].type = "target"

	UF.frames["target"]:RegisterEvent("PLAYER_TARGET_CHANGED")
	UF.frames["target"]:RegisterEvent("PLAYER_ENTERING_WORLD")
	UF.frames["target"]:RegisterEvent("UNIT_HEALTH")
	UF.frames["target"]:SetScript("OnEvent", function(self, event, ...)
		if event == "PLAYER_ENTERING_WORLD" then
			UF:UpdateUnit(self)
			self:UnregisterEvent("PLAYER_ENTERING_WORLD")
		end
		if UnitExists(self.unit) then
			UF:UpdateUnit(self)
			UF:UpdateUnitAuras(self)
		else
			UF:UpdateUnitAuras(self)
		end
	end)

	SecureUnitButton_OnLoad(UF.frames["target"], "target")
	RegisterUnitWatch(UF.frames["target"])
	
end