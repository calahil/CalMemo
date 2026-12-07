------------------------------------------------------------------------------------------
--Watch Frame Setup----------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB
local WF = SN:NewModule("watchframe")

SN.Options.args.watchframe = {
	type = "group",
	name = L["WatchFrame"],
	get = function(info) return SN.db["watchframe"][info[#info]] end,
	set = function(info, value) 
		SN.db["watchframe"][info[#info]] = value
	end,
	args = { 
		enable = {
			order = 0,
			type = "toggle",
			name = L["Enable WatchFrame"],
			get = function(info)
				return SN.db["watchframe"][info[#info]]
			end,
			set = function(info, value)
				SN.db["watchframe"][info[#info]] = value
				SN:PopUpReload()
			end,
		},
	},
}

function WF:Initialize()
	if not SN.db["watchframe"].enable then return end

	WatchFrameHolder = CreateFrame("Frame", "WatchFrameHolder", UIParent)
	WatchFrameHolder:SetWidth(130)
	WatchFrameHolder:SetHeight(22)
	WatchFrameHolder:SetPoint(unpack(SN.db["frames"].watchframe))
		
	WatchFrameHolder.mover = SN:CreateMover(WatchFrameHolder)
	WatchFrameHolder.db = "watchframe"
	WatchFrameHolder.displayName = "SNow_WatchFrame"

	WatchFrame:ClearAllPoints()
	WatchFrame:SetPoint("TOP", WatchFrameHolder, "TOP")
	WatchFrame:SetHeight(SN.screenheight / 2)
	WatchFrame:SetClampedToScreen(false)
	hooksecurefunc(WatchFrame, "SetPoint", function(_, _,parent)
		if parent ~= WatchFrameHolder then
			WatchFrame:ClearAllPoints()
			WatchFrame:SetPoint("TOP", WatchFrameHolder, "TOP")
		end
	end)	
end

function WF:Lock()
	if not SN.db["watchframe"].enable then return end

	SN:LockFrame(WatchFrameHolder)
end

function WF:Unlock()
	if not SN.db["watchframe"].enable then return end

	SN:UnlockFrame(WatchFrameHolder)
end

function WF:Reset()
	if not SN.db["watchframe"].enable then return end
end

function WF:ApplySettings()

end

SN:RegisterModule(WF:GetName())