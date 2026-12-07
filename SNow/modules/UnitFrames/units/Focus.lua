------------------------------------------------------------------------------------------
--Focus Frame Setup-----------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, F, T, M, _ = unpack(select(2,...))
local LSM = LibStub("LibSharedMedia-3.0")
local UF = SN:GetModule("unitframe")

SN.Options.args.unitframe.args.focusframe = {
	type = "group",
	name = L["Focus Frame"],
	hidden = function() return not SN.db["unitframe"].enable end,
	get = function(info) return SN.db["unitframe"]["focus"][info[#info]] end,
	set = function(info, value)
		SN.db["unitframe"]["focus"][info[#info]] = value
		UF:UpdateUF(UF.frames["focus"])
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
					UF:ResetUnit("focus")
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
			name = L["Width of Focus Frame"],
			order = 4,
			min = 190, max = 500, step = 1,
		},
		height = {
			type = "range",
			name = L["Height of Focus Frame"],
			order = 5,
			min = 12, max = 100, step = 1,
		},
		castbar = {
			type = "group",
			name = L["Castbar"],
			get = function(info) return SN.db["unitframe"]["focus"]["castbar"][info[#info]] end,
			set = function(info, value)
				SN.db["unitframe"]["focus"]["castbar"][info[#info]] = value
				UF:UpdateUF(UF.frames["focus"])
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
			},
		},
	},
}

function UF:focusCreate()
	
	UF:CreateUnit("focus")

	UF.frames["focus"]:RegisterEvent("PLAYER_FOCUS_CHANGED")
	UF.frames["focus"]:SetScript("OnEvent", function(self, event, ...)
		if UnitExists(self.unit) then
			UF:UpdateUnit(self, event, ...)
		end
	end)
	
	UF.frames["focus"].type = "focus"

	SecureUnitButton_OnLoad(UF.frames["focus"], "focus", nil)
	RegisterUnitWatch(UF.frames["focus"])
end
