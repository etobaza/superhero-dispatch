--!strict
--[[
	SlotService.luau
	Handles dispatch slot and district unlocking.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")

local Types = require(Shared.Modules.Types)
local Config = require(Shared.Modules.Config)
local Network = require(Shared.Modules.Network)

local PlayerDataService: any
local CurrencyService: any

--------------------------------------------------------------------------------
-- SERVICE
--------------------------------------------------------------------------------

local SlotService = {}

local isInitialized = false

--------------------------------------------------------------------------------
-- PUBLIC: Unlock a dispatch slot
--------------------------------------------------------------------------------

function SlotService.UnlockSlot(player: Player): (boolean, string?)
	local data = PlayerDataService:GetData(player)
	if not data then
		return false, "Data not loaded"
	end

	if data.DispatchSlots >= Config.DispatchSlots.MaxSlots then
		return false, "Already at max slots"
	end
	local nextSlot = data.DispatchSlots + 1
	local cost = Config.DispatchSlots.UnlockCosts[nextSlot]
	if not cost then
		return false, "Invalid slot"
	end

	if not CurrencyService.CanAfford(player, cost) then
		return false, "Insufficient credits"
	end
	if not CurrencyService.SpendCredits(player, cost) then
		return false, "Failed to spend credits"
	end

	PlayerDataService:UpdateData(player, function(playerData: Types.PlayerData)
		playerData.DispatchSlots = nextSlot
	end)

	print(`[SlotService] {player.Name} unlocked dispatch slot {nextSlot}`)
	return true, nil
end

--------------------------------------------------------------------------------
-- PUBLIC: Unlock a district
--------------------------------------------------------------------------------

function SlotService.UnlockDistrict(player: Player, districtId: string): (boolean, string?)
	local data = PlayerDataService:GetData(player)
	if not data then
		return false, "Data not loaded"
	end

	local district = Config.Districts[districtId]
	if not district then
		return false, "Invalid district"
	end

	if data.UnlockedDistricts[districtId] then
		return false, "Already unlocked"
	end
	if data.Rebirths < district.RebirthsRequired then
		return false, "Insufficient rebirths"
	end

	if district.UnlockCost then
		if not CurrencyService.CanAfford(player, district.UnlockCost) then
			return false, "Insufficient credits"
		end

		if not CurrencyService.SpendCredits(player, district.UnlockCost) then
			return false, "Failed to spend credits"
		end
	end

	PlayerDataService:UpdateData(player, function(playerData: Types.PlayerData)
		playerData.UnlockedDistricts[districtId] = true
	end)

	print(`[SlotService] {player.Name} unlocked district {districtId}`)
	return true, nil
end

--------------------------------------------------------------------------------
-- PUBLIC: Initialize service
--------------------------------------------------------------------------------

function SlotService.Init(deps: { PlayerDataService: any, CurrencyService: any })
	if isInitialized then
		return
	end
	isInitialized = true

	PlayerDataService = deps.PlayerDataService
	CurrencyService = deps.CurrencyService

	print("[SlotService] Initialized")
end

--------------------------------------------------------------------------------
-- PUBLIC: Start service
--------------------------------------------------------------------------------

function SlotService.Start()
	Network.ClientEvents.UnlockSlot.OnServerEvent:Connect(function(player: Player)
		SlotService.UnlockSlot(player)
	end)
	Network.ClientEvents.UnlockDistrict.OnServerEvent:Connect(function(player: Player, districtId: unknown)
		if type(districtId) ~= "string" then
			return
		end

		SlotService.UnlockDistrict(player, districtId)
	end)

	print("[SlotService] Started")
end

return SlotService
