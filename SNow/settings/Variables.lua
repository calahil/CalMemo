------------------------------------------------------------------------------------------
--Engine Variables------------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB

P["debug"] = {
	["enable"] = false,
}

P["classResources"] = {
	["enable"] = true,
	["classpowerclass"] = true,
	["width"] = 250,
	["height"] = 16,
	["orientation"] = "HORIZONTAL",
	["texture"] = "SNNorm",
}

P["classSelect"] = {
	["default"] = "DEATHKNIGHT",
}

P["frames"] = {
	["lock"] = true,
	["player"] = { "BOTTOM", UIParent, "BOTTOM", -250, 250 },
	["playercastbar"] = { "TOPLEFT", nil, "BOTTOMLEFT", 0, -4 },
	["target"] = { "BOTTOM", UIParent, "BOTTOM", 250, 250 },
	["targetcastbar"] = { "TOPLEFT", nil, "BOTTOMLEFT", 0, -2 },
	["focus"] = { "TOPLEFT", UIParent, "TOPLEFT", 364, -336 },
	["focuscastbar"] = { "TOPLEFT", nil, "BOTTOMLEFT", 0, -2 },
	["party"] = { "TOPLEFT", UIParent, "TOPLEFT", 2, -395 },
	["partycastbar"] = { "TOPLEFT", nil, "BOTTOMLEFT", 0, -2 },
	["raid"] = { "TOPLEFT", UIParent, "TOPLEFT", 2, -2 },
	["targettarget"] = { "BOTTOM", UIParent, "BOTTOM", 0, 275 },
	["pet"] = { "BOTTOM", UIParent, "BOTTOM", 0, 221 },
	["boss"] = { "TOPRIGHT", UIParent, "TOPRIGHT", -25, -180 },
	["bosscastbar"] = { "TOPLEFT", nil, "BOTTOMLEFT", 0, -2 },
	["arena"] = { "TOPRIGHT", UIParent, "TOPRIGHT", -25, -180 },
	["arenacastbar"] = { "TOPLEFT", nil, "BOTTOMLEFT", 0, -2 },
	["watchframe"] = { "TOPRIGHT", UIParent, "TOPRIGHT", -135, -300 },
	["minimap"] = { "TOPRIGHT", UIParent, "TOPRIGHT", -3, -3 },
	["actionbar1"] = { "BOTTOM", UIParent, "BOTTOM", 0, 0 },
	["actionbar2"] = { "BOTTOM", UIParent, "BOTTOM", 0, 35 },
	["actionbar3"] = { "BOTTOM", UIParent, "BOTTOM", 0, 70 },
	["petbar"] = { "BOTTOM", UIParent, "BOTTOM", 0, 105 },
	["extrabutton"] = { "CENTER", UIParent, "CENTER", 0, 0 },
	["altpowerbar"] = { "CENTER", UIParent, "CENTER", 0, 0 },
}

P["minimap"] = {
	["enable"] = true,
	["hide"] = false,
	["toggle"] = true,
	["size"] = 206,
}

P["watchframe"] = {
	["enable"] = true,
}

P["unitframe"] = {
	["enable"] = true,
	["frequent"] = true,
	["fontsize"] = 12,
	["font"] = "SNFont",
	["texture"] = "SNNorm",
	["player"] = {
		["width"] = 250,
		["height"] = 50,
		["auras"] = {
			["iconmode"] = true,
			["maxInRow"] = 7,
		},
		["buffdebuff"] = {
			["maxInRow"] = 7,
		},
		["castbar"] = { 
			["enable"] = true,
			["lag"] = true,
			["width"] = 250,
			["height"] = 20,
		},
		["powerbar"] = {
			["tickenable"] = false,
			["enable"] = true,
			["height"] = 15,
		},
	},
	["target"] = {
		["width"] = 250,
		["height"] = 50,
		["auras"] = {
			["iconmode"] = true,
			["maxInRow"] = 7,
		},
		["buffdebuff"] = {
			["maxInRow"] = 7,
		},
		["castbar"] = {
			["enable"] = true,
			["width"] = 250,
			["height"] = 20,
		},
		["powerbar"] = {
			["enable"] = true,
			["height"] = 15,
		},
	},
	["targettarget"] = {
		["width"] = 150,
		["height"] = 50,
		["castbar"] = { 
			["enable"] = false,
		},
		["powerbar"] = {
			["enable"] = true,
			["height"] = 15,
		},
	},
	["focus"] = {
		["width"] = 150,
		["height"] = 56,
		["castbar"] = { 
			["enable"] = true,
			["attach"] = true,
			["width"] = 150,
			["height"] = 18,
		},
		["powerbar"] = {
			["enable"] = true,
			["height"] = 15,
		},
	},
	["party"] = {
		["width"] = 200,
		["height"] = 50,
		["xOffset"] = 0,
		["yOffset"] = -4,
		["maxColumns"] = 1,
		["unitsPerColumn"] = 5,
		["columnSpacing"] = 0,
		["columnAchorPoint"] = "LEFT",
		["castbar"] = { 
			["enable"] = true,
			["lag"] = true,
			["width"] = 200,
			["height"] = 18,
		},
		["powerbar"] = {
			["enable"] = true,
			["height"] = 15,
		},
	},
	["pet"] = {
		["width"] = 150,
		["height"] = 50,
		["castbar"] = { 
			["enable"] = false,
		},
		["powerbar"] = {
			["enable"] = true,
			["height"] = 15,
		},
	},
	["raid"] = {
		["width"] = 80,
		["height"] = 40,
		["xOffset"] = 4,
		["yOffset"] = -4,
		["maxColumns"] = 8,
		["unitsPerColumn"] = 5,
		["columnSpacing"] = 2,
		["columnAchorPoint"] = "LEFT",
		["castbar"] = { 
			["enable"] = false,
		},
	},
	["boss"] = {
		["width"] = 200,
		["height"] = 50,
		["xOffset"] = 0,
		["yOffset"] = -4,
		["maxColumns"] = 1,
		["unitsPerColumn"] = 5,
		["columnSpacing"] = 0,
		["columnAchorPoint"] = "LEFT",
		["castbar"] = { 
			["enable"] = true,
			["lag"] = true,
			["width"] = 200,
			["height"] = 18,
		},
		["powerbar"] = {
			["enable"] = true,
			["height"] = 15,
		},
	},
	["arena"] = {
		["width"] = 200,
		["height"] = 50,
		["xOffset"] = 0,
		["yOffset"] = -4,
		["maxColumns"] = 1,
		["unitsPerColumn"] = 5,
		["columnSpacing"] = 0,
		["columnAchorPoint"] = "LEFT",
		["castbar"] = { 
			["enable"] = true,
			["lag"] = true,
			["width"] = 200,
			["height"] = 18,
		},
		["powerbar"] = {
			["enable"] = true,
			["height"] = 15,
		},
	},
}

P["actionbar"] = {
	["enable"] = true,
	["buttonsize"] = 32,
	["fontsize"] = 12,
	["padding"] = 2,
	["font"] = "SNFont",
	["bar1"] = {
		["paging"] = {
			["DRUID"] = "[bonusbar:1,nostealth] 7; [bonusbar:1,stealth] 8; [bonusbar:2] 8; [bonusbar:3] 9; [bonusbar:4] 10;",
			["PRIEST"] = "[bonusbar:1] 7;",
			["ROGUE"] = "[stance:1] 7;  [stance:2] 7; [stance:3] 7;", -- set to "[stance:1] 7; [stance:3] 10;" if you want a shadow dance bar
			["MONK"] = "[bonusbar:1] 7; [bonusbar:2] 8; [bonusbar:3] 9;"
		},
	},
	["bar2"] = {
		["paging"] = {},
	},
	["bar3"] = {
		["paging"] = {},
	},
	["bar4"] = {
		["paging"] = {},
	},
}