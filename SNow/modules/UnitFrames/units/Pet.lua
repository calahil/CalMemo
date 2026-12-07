------------------------------------------------------------------------------------------
--Pet Frame Setup-------------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, F, T, M, _ = unpack(select(2,...))
local LSM = LibStub("LibSharedMedia-3.0")
local UF = SN:GetModule("unitframe")

SN.Options.args.unitframe.args.petframe = {
	type = "group",
	name = L["Pet Frame"],
	hidden = function() return not SN.db["unitframe"].enable end,
	get = function(info) return SN.db["unitframe"]["pet"][info[#info]] end,
	set = function(info, value)
		SN.db["unitframe"]["pet"][info[#info]] = value
		UF:UpdateUF(UF.frames["pet"])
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
					UF:ResetUnit("pet")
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
			name = L["Width of Pet Frame"],
			order = 4,
			min = 190, max = 500, step = 1,
		},
		height = {
			type = "range",
			name = L["Height of Pet Frame"],
			order = 5,
			min = 12, max = 100, step = 1,
		},
		castbar = {
			type = "group",
			name = L["Castbar"],
			get = function(info) return SN.db["unitframe"]["pet"]["castbar"][info[#info]] end,
			set = function(info, value)
				SN.db["unitframe"]["pet"]["castbar"][info[#info]] = value
				UF:UpdateUF(UF.frames["pet"])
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

function UF:petCreate()
	
	UF:CreateUnit("pet")

	UF.frames["pet"]:RegisterEvent("UNIT_PET")
	UF.frames["pet"]:RegisterEvent("PET_ATTACK_START")
	UF.frames["pet"]:RegisterEvent("PET_ATTACK_STOP")
	UF.frames["pet"]:RegisterEvent("PLAYER_ENTERING_WORLD")
	
	UF.frames["pet"]:SetScript("OnEvent", function(self, event, ...)
		if UnitExists(self.unit) then
			UF:UpdateUnit(self)
		end
	end)
	
	UF.frames["pet"].type = "pet"

	SecureUnitButton_OnLoad(UF.frames["pet"], "pet", nil)
	RegisterUnitWatch(UF.frames["pet"])
end
