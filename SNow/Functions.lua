------------------------------------------------------------------------------------------
--Engine Functions------------------------------------------------------------------------
------------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB
local LSM = LibStub("LibSharedMedia-3.0")

local collectgarbage = collectgarbage
local pairs = pairs
local ReloadUI = ReloadUI
local unpack = unpack
local wipe = wipe

------------------------------------------------------------------------------------------
--Misc Functions--------------------------------------------------------------------------
------------------------------------------------------------------------------------------
local kiloByteString = "%d kb"
local megaByteString = "%.2f mb"

local function FormatMemory(memory)
	local mult = 10 ^ 1
	if memory > 999 then
		local mem = ((memory / 1024) * mult) / mult
		return format(megaByteString, mem)
	else
		local mem = (memory * mult) / mult
		return format(kiloByteString, mem)
	end
end

function SN:PollAddOnMemUsage()
	UpdateAddOnMemoryUsage()

	SN:Print(FormatMemory(GetAddOnMemoryUsage(SN.addonName)))
end

function SN:RegisterModule(name)
	if self.initialized then
		self:GetModule(name):Initialize()
	else
		self["RegisteredModules"][#self["RegisteredModules"] + 1] = name
	end
end

function SN:RegisterInitialModule(name)
	self["RegisteredInitialModules"][#self["RegisteredInitialModules"] + 1] = name
end

function SN:InitializeInitialModules()
	for _, module in pairs(SN["RegisteredInitialModules"]) do
		local module = self:GetModule(module, true)
		if module and module.Initialize then
			local _, catch = pcall(module.Initialize, module)
			if catch and GetCVarBool("scriptErrors") == 1 then
				ScriptErrorsFrame_OnError(catch, false)
			end
		end
	end
end

function SN:InitializeModules()	
	for _, module in pairs(SN["RegisteredModules"]) do
		local module = self:GetModule(module)
		if module.Initialize then
			local _, catch = pcall(module.Initialize, module)
			if catch and GetCVarBool("scriptErrors") == 1 then
				ScriptErrorsFrame_OnError(catch, false)
			end
		end
	end
end

local waitTable = {}
local waitFrame
function SN:Delay(delay, func, ...)
	if type(delay) ~= "number" or type(func) ~= "function" then
		return false
	end
	if waitFrame == nil then
		waitFrame = CreateFrame("Frame", "WaitFrame", UIParent)
		waitFrame:SetScript("onUpdate", function (self, elapse)
			local count = #waitTable
			local i = 1
			while i <= count do
				local waitRecord = tremove(waitTable, i)
				local d = tremove(waitRecord, 1)
				local f = tremove(waitRecord, 1)
				local p = tremove(waitRecord, 1)
				if d > elapse then
					tinsert(waitTable, i, { d - elapse, f, p })
					i = i + 1
				else
					count = count - 1
					f(unpack(p))
				end
			end
		end)
	end
	tinsert(waitTable, { delay, func, {...} })
	return true
end

------------------------------------------------------------------------------------------
--Math Functions--------------------------------------------------------------------------
------------------------------------------------------------------------------------------

function SN:GetPoint(frame)
	local point, anchor, secondaryPoint, x, y = frame:GetPoint()
	
	if not anchor then anchor = UIParent end

	return point, anchor:GetName(), secondaryPoint, SN:Round(x), SN:Round(y)
end

function SN:Round(v, decimals)
	return (("%%.%df"):format(decimals or 0)):format(v)
end

local DAY, HOUR, MINUTE = 86400, 3600, 60 --used for calculating aura time text
local DAYISH, HOURISH, MINUTEISH = 3600 * 23.5, 60 * 59.5, 59.5 --used for caclculating aura time at transition points
local HALFDAYISH, HALFHOURISH, HALFMINUTEISH = DAY/2 + 0.5, HOUR/2 + 0.5, MINUTE/2 + 0.5 --used for calculating next update times

-- will return the the value to display, the formatter id to use and calculates the next update for the Aura
function SN:GetTimeInfo(s, threshhold)
	if s < MINUTE then
		if s >= threshhold then
			return floor(s), 3, 0.51
		else
			return s, 4, 0.051
		end
	elseif s < HOUR then
		local minutes = tonumber(SN:Round(s/MINUTE))
		return ceil(s / MINUTE), 2, minutes > 1 and (s - (minutes*MINUTE - HALFMINUTEISH)) or (s - MINUTEISH)
	elseif s < DAY then
		local hours = tonumber(SN:Round(s/HOUR))
		return ceil(s / HOUR), 1, hours > 1 and (s - (hours*HOUR - HALFHOURISH)) or (s - HOURISH)
	else
		local days = tonumber(SN:Round(s/DAY))
		return ceil(s / DAY), 0,  days > 1 and (s - (days*DAY - HALFDAYISH)) or (s - DAYISH)
	end
end

function ConvertTime(t)
	local timervalue, formatid
	timervalue, formatid, _ = SN:GetTimeInfo(t, 4)
	
	return formatid, timervalue
end

------------------------------------------------------------------------------------------
--Table Functions-------------------------------------------------------------------------
------------------------------------------------------------------------------------------

function SN:CopyTable(currentTable, defaultTable)
	if type(currentTable) ~= "table" then currentTable = {} end
	
	if type(defaultTable) == "table" then
		for option, value in pairs(defaultTable) do
			if type(value) == "table" then
				value = self:CopyTable(currentTable[option], value)
			end
			
			currentTable[option] = value			
		end
	end
	
	return currentTable
end

function SN:tcount(table)
	local n = 0
	for _ in pairs(table) do
		n = n + 1
	end
	return n
end

-- tremovebyval: remove a table row given its value
function SN:tremovebyval(tab, val)
	local counter = 1
	for k, v in pairs(tab) do
		if k == val then
			table.remove(tab, counter)
			return true
		end
		counter = counter +  1
	end
	return false
end
 
function SN:CheckTable(t, val)
	for i, v in ipairs(t) do
		if v == val then
			return true
		end
	end
	return false
end

------------------------------------------------------------------------------------------
--Frame Functions-------------------------------------------------------------------------
------------------------------------------------------------------------------------------

function SN:UnlockFrame(frame)
	frame:SetBackdrop(nil)
	if frame.isUnit then
		frame:EnableMouse(false)
	end
	frame.mover:SetBackdrop( { bgFile   = "Interface/Tooltips/UI-Tooltip-Background",
		edgeFile = LSM:Fetch("border", "SNBorder"),
		tile     = false,
		tileSize = 0,
		edgeSize = 2,
		insets = { left = 0, right = 0, top = 0, bottom = 0 }
	} )
	frame.mover:SetBackdropColor(.1, .1, .1, .8)
	frame.mover:SetBackdropBorderColor(1.0, 0.1, 0.1, 1)
	frame.mover:Show()

	frame.mover.value:SetText(frame.displayName)

	frame.mover:EnableMouse(true)
	frame.mover:SetMovable(true)
	frame.mover:RegisterForDrag("LeftButton")

	frame.mover:SetScript("OnDragStart", function(self)
		self:StartMoving()
	end)
	frame.mover:SetScript("OnDragStop", function(self)
		SN.db["frames"][self.parent.db] = { SN:GetPoint(self) }
		self:StopMovingOrSizing()
		self.parent:ClearAllPoints()
		self.parent:SetPoint(unpack(SN.db["frames"][self.parent.db]))
	end)
end

function SN:LockFrame(frame)
	frame.mover:SetBackdrop(nil)
	if frame.isUnit then
		frame:EnableMouse(true)
	end
	if frame.isBackground then
		SN:SetTemplate(frame, "Default")
	end
	frame.mover.value:SetText("")
	frame.mover:EnableMouse(false)
	frame.mover:SetMovable(false)
	frame.mover:SetScript("OnDragStart", nil)
	frame.mover:SetScript("OnDragStop", nil)
end

function SN:MoveFrames(settings)
	local AceConfig = LibStub("AceConfig-3.0")
	local AceConfigDialog = LibStub("AceConfigDialog-3.0")
	local AceDB = LibStub("AceDB-3.0")
	local AceDBOptions = LibStub("AceDBOptions-3.0")

	if settings then
		for name, module in SN:IterateModules() do
			if module:IsEnabled() then
				module:Lock()
			end
		end
		SN:Grid_Hide()
		P.frames.lock = true
		AceConfigDialog:Open("SNow")
	else
		AceConfigDialog:Close("SNow")
		InterfaceOptionsFrame:Hide()
		for name, module in SN:IterateModules() do
			if module:IsEnabled() then
				module:Unlock()
			end
		end
		SN:Grid_Show()
		P.frames.lock = false
	end
	collectgarbage("collect")
end

function SN:ResetAnchors()
	for name, module in SN:IterateModules() do
		if module:IsEnabled() then
			module:Reset()
		end
	end
end

function SN:CreateMover(frame)
	--The frame mover
	local mover = CreateFrame("Frame", frame:GetName().." Mover", UIParent)
	mover:SetSize(frame:GetWidth(), frame:GetHeight())
	mover:SetPoint("TOPLEFT", frame, "TOPLEFT")

	local color = NORMAL_FONT_COLOR
	--The mover frame text
	mover.value = mover:CreateFontString(nil, "OVERLAY")
	mover.value:SetPoint("CENTER", mover)
	mover.value:SetFontObject(GameFontNormal)
	mover.value:SetJustifyH("CENTER")
	mover.value:SetTextColor(color.r, color.g, color.b)

	mover.parent = frame

	return mover
end

function SN:UpdateMover(frame)
	frame.mover:SetSize(frame:GetWidth(), frame:GetHeight())
	frame.mover:SetPoint("TOPLEFT", frame, "TOPLEFT")
end

function SN:Grid_Show()
	if not SNgrid then
        SN:Grid()
    else
		SNgrid:Show()
	end
end

function SN:Grid_Hide()
	if SNgrid then
		SNgrid:Hide()
		SNgrid = nil
	end
end

function SN:Grid()
	SNgrid = CreateFrame("Frame", "Grid", UIParent) 
	SNgrid.boxSize = 96
	SNgrid:SetAllPoints(UIParent) 
	SNgrid:Show()

	local size = 1 
	local width = GetScreenWidth()
	local ratio = width / GetScreenHeight()
	local height = GetScreenHeight() * ratio

	local wStep = width / SNgrid.boxSize
	local hStep = height / SNgrid.boxSize

	for i = 0, SNgrid.boxSize do 
		local tx = SNgrid:CreateTexture(nil, 'BACKGROUND') 
		if i == SNgrid.boxSize / 2 then 
			tx:SetTexture(1, 0, 0) 
		else 
			tx:SetTexture(0, 0, 0) 
		end 
		tx:SetPoint("TOPLEFT", SNgrid, "TOPLEFT", i*wStep - (size/2), 0) 
		tx:SetPoint('BOTTOMRIGHT', SNgrid, 'BOTTOMLEFT', i*wStep + (size/2), 0) 
	end 
	height = GetScreenHeight()
	
	do
		local tx = SNgrid:CreateTexture(nil, 'BACKGROUND') 
		tx:SetTexture(1, 0, 0)
		tx:SetPoint("TOPLEFT", SNgrid, "TOPLEFT", 0, -(height/2) + (size/2))
		tx:SetPoint('BOTTOMRIGHT', SNgrid, 'TOPRIGHT', 0, -(height/2 + size/2))
	end
	
	for i = 1, floor((height/2)/hStep) do
		local tx = SNgrid:CreateTexture(nil, 'BACKGROUND') 
		tx:SetTexture(0, 0, 0)
		
		tx:SetPoint("TOPLEFT", SNgrid, "TOPLEFT", 0, -(height/2+i*hStep) + (size/2))
		tx:SetPoint('BOTTOMRIGHT', SNgrid, 'TOPRIGHT', 0, -(height/2+i*hStep + size/2))
		
		tx = SNgrid:CreateTexture(nil, 'BACKGROUND') 
		tx:SetTexture(0, 0, 0)
		
		tx:SetPoint("TOPLEFT", SNgrid, "TOPLEFT", 0, -(height/2-i*hStep) + (size/2))
		tx:SetPoint('BOTTOMRIGHT', SNgrid, 'TOPRIGHT', 0, -(height/2-i*hStep + size/2))
	end
end

------------------------------------------------------------------------------------------
--Style Functions-------------------------------------------------------------------------
------------------------------------------------------------------------------------------

function SN:Kill(frame)
	if frame.UnregisterAllEvents then
		frame:UnregisterAllEvents()
		--object:SetParent(E.HiddenFrame)
	else
		frame.Show = frame.Hide
	end
	
	frame:Hide()
end

function SN:SetOutside(frame)
	local anchor = frame:GetParent()
	
	if frame:GetPoint() then
		frame:ClearAllPoints()
	end
	
	frame:SetPoint("TOPLEFT", anchor, "TOPLEFT", -1, 1)
	frame:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", 1, -1)
end

function SN:SetInside(frame, anchor)
	anchor = anchor or frame:GetParent()
	
	if frame:GetPoint() then
		frame:ClearAllPoints()
	end
	
	frame:SetPoint("TOPLEFT", anchor, "TOPLEFT", 1, -1)
	frame:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", -1, 1)
end

function SN:SetTemplate(frame, template)
	frame.template = template
	frame:SetBackdrop({
		bgFile = SN.media.media.blankTex, 
		edgeFile = SN.media.media.blankTex, 
		tile = false, tileSize = 0, edgeSize = 1, 
		insets = { left = -1, right = -1, top = -1, bottom = -1 }
	})

	local backdropTexture = frame:CreateTexture(nil, "BORDER")
	backdropTexture:SetDrawLayer("BACKGROUND", 1)
	frame.backdropTexture = backdropTexture

	if frame.backdropTexture then 
		frame:SetBackdropColor(0, 0, 0, 0.5)
		frame.backdropTexture:SetVertexColor(backdropr, backdropg, backdropb)
		frame.backdropTexture:SetAlpha(0.7)
		backdropTexture:SetTexture(SN.media.media.blankTex)
		
		SN:SetInside(frame.backdropTexture)
	end
	
	frame:SetBackdropBorderColor(borderr, borderg, borderb)
	frame.isBackground = true
end

function SN:CreateBackdrop(frame, template)
	if not template then template = "Default" end
	
	local backdrop = CreateFrame("Frame", nil, frame)

	SN:SetOutside(backdrop)
	SN:SetTemplate(backdrop, template)

	if frame:GetFrameLevel() - 1 >= 0 then
		backdrop:SetFrameLevel(frame:GetFrameLevel() - 1)
	else
		backdrop:SetFrameLevel(0)
	end
	
	frame.backdrop = backdrop
end