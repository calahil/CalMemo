----------------------------------------------------------------------------------------
--Bag Module----------------------------------------------------------------------------
----------------------------------------------------------------------------------------
local SN, L, V, P, G = unpack(select(2, ...)) --Import: Engine, Locales, PrivateDB, ProfileDB, GlobalDB

local MODNAME = "bags"

local Bags = SN:NewModule(MODNAME, "AceEvent-3.0", "AceHook-3.0")

local NUM_BAG_SLOTS = NUM_BAG_SLOTS
local BANK_CONTAINER = BANK_CONTAINER

local MAX_SLOTS_PER_ROW = 12

local BagSlots = {}
local Bag

local function createBagSlots(id, parent)
	local slot = CreateFrame("CheckButton", "SNowBagSlot"..id, parent, "ContainerFrameItemButtonTemplate")
	slot:SetSize(32, 32)

	return slot
end

function Bags:CreateBagFrame()
	local bag = CreateFrame("Frame", "SNowBags", UIParent)
	
	return bag
end

function Bags:UpdateBagFrame()

	for i = 0, NUM_BAG_SLOTS do
		for k = 1, GetContainerNumSlots(i) do

			if not BagSlots[k] then
				BagSlots[k] = createBagSlots(k, Bag)
			end

			if k == 1 then
				BagSlots[k]:SetPoint("TOPLEFT", Bag, "TOPLEFT", 2, -2)
			elseif (k == MAX_SLOTS_PER_ROW) or (k == MAX_SLOTS_PER_ROW * 2) or (k == MAX_SLOTS_PER_ROW * 3) or (k == MAX_SLOTS_PER_ROW * 4) then
				BagSlots[k]:SetPoint("TOPLEFT", BagSlots[k - 11], "TOPLEFT", 0, -2)
			else
				BagSlots[k]:SetPoint("LEFT", BagSlots[k - 1], "RIGHT", 2, 0)
			end

		end
	end
end

function Bags:Initialize()
	Bag = Bags:CreateBagFrame()
	Bags:UpdateBagFrame()
	Bag:Show()
end