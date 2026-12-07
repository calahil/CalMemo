------------------------------------------------------------------------------------------
--Target of Target Frame Setup------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, F, T, M, _ = unpack(select(2,...))
local LSM = LibStub("LibSharedMedia-3.0")
local UF = SN:GetModule("unitframe")

SN.Options.args.unitframe.args.totframe = {
	type = "group",
	name = L["Target of Target Frame"],
	hidden = function() return not SN.db["unitframe"].enable end,
	get = function(info) return SN.db["unitframe"]["targettarget"][info[#info]] end,
	set = function(info, value)
		SN.db["unitframe"]["targettarget"][info[#info]] = value
		UF:UpdateUF(UF.frames["targettarget"])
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
					UF:ResetUnit("targettarget")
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
			name = L["Width of Target of Target Frame"],
			order = 4,
			min = 190, max = 500, step = 1,
		},
		height = {
			type = "range",
			name = L["Height of Target of Target Frame"],
			order = 5,
			min = 12, max = 100, step = 1,
		},
	},
}

function UF:targettargetCreate()
	
	UF:CreateUnit("targettarget")

	UF.frames["targettarget"]:RegisterEvent("PLAYER_TARGET_CHANGED")
	UF.frames["targettarget"]:RegisterEvent("UNIT_TARGET")
	UF.frames["targettarget"]:SetScript("OnEvent", function(self, event, ...)
		if UnitExists(self.unit) then
			UF:UpdateUnit(self)
		end
	end)
	UF.frames["targettarget"].type = "targettarget"

	SecureUnitButton_OnLoad(UF.frames["targettarget"], "targettarget", nil)
	RegisterUnitWatch(UF.frames["targettarget"])
end