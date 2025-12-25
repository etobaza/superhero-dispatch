--!nonstrict
--[[
	CardService.luau
	Manages card operations 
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

local CardService = {}

local isInitialized = false

--------------------------------------------------------------------------------
-- PUBLIC: Get card definition
--------------------------------------------------------------------------------

function CardService.GetDefinition(cardId: string): Types.CardDefinition?
	return Config.Cards[cardId]
end

--------------------------------------------------------------------------------
-- PUBLIC: Check if player owns a card
--------------------------------------------------------------------------------

function CardService.OwnsCard(player: Player, cardId: string): boolean
	local data = PlayerDataService:GetData(player)
	return data ~= nil and data.Cards[cardId] ~= nil
end

--------------------------------------------------------------------------------
-- PUBLIC: Get player's owned card data
--------------------------------------------------------------------------------

function CardService.GetOwnedCard(player: Player, cardId: string): Types.OwnedCard?
	local data = PlayerDataService:GetData(player)
	if not data then
		return nil
	end

	return data.Cards[cardId]
end

--------------------------------------------------------------------------------
-- PUBLIC: Calculate multiplier for a card at given level
--------------------------------------------------------------------------------

function CardService.GetMultiplier(cardId: string, level: number): number
	return Config.CalculateMultiplier(cardId, level)
end

--------------------------------------------------------------------------------
-- PUBLIC: Get equipped card's multiplier for a player
--------------------------------------------------------------------------------

function CardService.GetEquippedMultiplier(player: Player): number
	local data = PlayerDataService:GetData(player)
	if not data or not data.EquippedCardId then
		return 1.0
	end

	local card = data.Cards[data.EquippedCardId]
	if not card then
		return 1.0
	end

	return CardService.GetMultiplier(data.EquippedCardId, card.Level)
end

--------------------------------------------------------------------------------
-- PUBLIC: Award a card to player
--------------------------------------------------------------------------------

function CardService.AwardCard(player: Player, cardId: string): (boolean, number?)
	local cardDef = Config.Cards[cardId]
	if not cardDef then
		warn(`[CardService] Unknown card: {cardId}`)
		return false, nil
	end

	local data = PlayerDataService:GetData(player)
	if not data then
		return false, nil
	end

	local existingCard = data.Cards[cardId]

	if existingCard then
		-- convert to shards
		local shardValue = Config.Rarities[cardDef.Rarity].ShardValue
		CurrencyService.AddShards(player, cardId, shardValue)
		return false, shardValue
	else
		PlayerDataService:UpdateData(player, function(playerData: Types.PlayerData)
			playerData.Cards[cardId] = {
				CardId = cardId,
				Level = 1,
				Shards = 0,
			}
		end)

		if cardDef.Rarity ~= "Common" then
			Network.FireAllClients("DropFeed", player.Name, cardId, cardDef.Rarity)
		end

		return true, nil
	end
end

--------------------------------------------------------------------------------
-- PUBLIC: Upgrade a card
--------------------------------------------------------------------------------

function CardService.UpgradeCard(player: Player, cardId: string): (boolean, string?)
	local data = PlayerDataService:GetData(player)
	if not data then
		return false, "Data not loaded"
	end

	local card = data.Cards[cardId]
	if not card then
		return false, "Card not owned"
	end

	if card.Level >= Config.Upgrades.MaxLevel then
		return false, "Already max level"
	end

	local nextLevel = card.Level + 1
	local cost = Config.GetUpgradeCost(nextLevel)
	if not cost then
		return false, "Invalid level"
	end

	if card.Shards < cost then
		return false, "Insufficient shards"
	end

	local success = CurrencyService.SpendShards(player, cardId, cost)
	if not success then
		return false, "Failed to spend shards"
	end

	PlayerDataService:UpdateData(player, function(playerData: Types.PlayerData)
		local ownedCard = playerData.Cards[cardId]
		if ownedCard then
			ownedCard.Level = nextLevel
		end
	end)

	print(`[CardService] {player.Name} upgraded {cardId} to level {nextLevel}`)
	return true, nil
end

--------------------------------------------------------------------------------
-- PUBLIC: Equip a card
--------------------------------------------------------------------------------

function CardService.EquipCard(player: Player, cardId: string): (boolean, string?)
	local data = PlayerDataService:GetData(player)
	if not data then
		return false, "Data not loaded"
	end

	if not data.Cards[cardId] then
		return false, "Card not owned"
	end
	if not Config.Cards[cardId] then
		return false, "Invalid card"
	end

	PlayerDataService:UpdateData(player, function(playerData: Types.PlayerData)
		playerData.EquippedCardId = cardId
	end)

	return true, nil
end

--------------------------------------------------------------------------------
-- PUBLIC: Initialize service
--------------------------------------------------------------------------------

function CardService.Init(deps: { PlayerDataService: any, CurrencyService: any })
	if isInitialized then
		return
	end
	isInitialized = true

	PlayerDataService = deps.PlayerDataService
	CurrencyService = deps.CurrencyService

	print("[CardService] Initialized")
end

--------------------------------------------------------------------------------
-- PUBLIC: Start service
--------------------------------------------------------------------------------

function CardService.Start()
	Network.ClientEvents.UpgradeCard.OnServerEvent:Connect(function(player: Player, cardId: unknown)
		if type(cardId) ~= "string" then
			return
		end

		CardService.UpgradeCard(player, cardId)
	end)

	Network.ClientEvents.EquipCard.OnServerEvent:Connect(function(player: Player, cardId: unknown)
		if type(cardId) ~= "string" then
			return
		end

		CardService.EquipCard(player, cardId)
	end)

	print("[CardService] Started")
end

return CardService
