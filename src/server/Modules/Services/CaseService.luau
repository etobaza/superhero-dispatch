--!nonstrict
--[[
	CaseService.luau
	Handles case opening with weighted drops and duplicate handling.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")

local Types = require(Shared.Modules.Types)
local Config = require(Shared.Modules.Config)
local Network = require(Shared.Modules.Network)

local PlayerDataService: any
local CurrencyService: any
local CardService: any

--------------------------------------------------------------------------------
-- SERVICE
--------------------------------------------------------------------------------

local CaseService = {}

local isInitialized = false

local lastOpenTime: { [Player]: number } = {}

--------------------------------------------------------------------------------
-- PRIVATE: Roll a card from a case
--------------------------------------------------------------------------------

local function rollCard(caseDef: Types.CaseDefinition): string?
	local rarity = Config.RollRarity(caseDef.DropTable)
	return Config.RollCardFromRarity(rarity)
end

--------------------------------------------------------------------------------
-- PRIVATE: Cleanup when player leaves
--------------------------------------------------------------------------------

local function onPlayerRemoving(player: Player)
	lastOpenTime[player] = nil
end

--------------------------------------------------------------------------------
-- PUBLIC: Open a case
--------------------------------------------------------------------------------

function CaseService.OpenCase(player: Player, caseId: string): (boolean, any)
	-- Rate limit
	local now = os.clock()
	local lastTime = lastOpenTime[player] or 0
	if now - lastTime < Config.RateLimits.CaseOpenCooldown then
		return false, "Too fast"
	end
	lastOpenTime[player] = now

	local data = PlayerDataService:GetData(player)
	if not data then
		return false, "Data not loaded"
	end

	local caseDef = Config.Cases[caseId]
	if not caseDef then
		return false, "Invalid case"
	end

	if caseDef.RequiredDistrict and not data.UnlockedDistricts[caseDef.RequiredDistrict] then
		return false, "District not unlocked"
	end

	if caseDef.Cost > 0 then
		if not CurrencyService.CanAfford(player, caseDef.Cost) then
			return false, "Insufficient credits"
		end

		local spent = CurrencyService.SpendCredits(player, caseDef.Cost)
		if not spent then
			return false, "Failed to spend credits"
		end
	end

	local cardId = rollCard(caseDef)
	if not cardId then
		if caseDef.Cost > 0 then
			CurrencyService.AddCredits(player, caseDef.Cost)
		end
		return false, "Roll failed"
	end

	local isNew, shards = CardService.AwardCard(player, cardId)

	local cardDef = Config.Cards[cardId]
	local rarity = cardDef and cardDef.Rarity or "Common"
	local result = {
		cardId = cardId,
		rarity = rarity,
		isNew = isNew,
		shards = shards, -- nil if new, number if duplicate
	}

	Network.FireClient(player, "CaseResult", result)

	print(
		`[CaseService] {player.Name} opened {caseId}: got {cardId} ({rarity}) - {isNew and "NEW!" or `+{shards} shards`}`
	)

	return true, result
end

--------------------------------------------------------------------------------
-- PUBLIC: Initialize service
--------------------------------------------------------------------------------

function CaseService.Init(deps: { PlayerDataService: any, CurrencyService: any, CardService: any })
	if isInitialized then
		return
	end
	isInitialized = true

	PlayerDataService = deps.PlayerDataService
	CurrencyService = deps.CurrencyService
	CardService = deps.CardService

	print("[CaseService] Initialized")
end

--------------------------------------------------------------------------------
-- PUBLIC: Start service
--------------------------------------------------------------------------------

function CaseService.Start()
	Network.ClientEvents.OpenCase.OnServerEvent:Connect(function(player: Player, caseId: unknown)
		if type(caseId) ~= "string" then
			return
		end

		CaseService.OpenCase(player, caseId)
	end)

	PlayerDataService.OnPlayerRemoving:Connect(onPlayerRemoving)

	print("[CaseService] Started")
end

return CaseService
