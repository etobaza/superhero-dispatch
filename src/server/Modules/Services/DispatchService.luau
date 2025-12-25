--!nonstrict
--[[
	DispatchService.luau
	Manages dispatch jobs (timed missions that award credits/shards/cards).
]]

local HttpService = game:GetService("HttpService")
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

local DispatchService = {}

local isInitialized = false

local activeTimers: { [string]: thread } = {}
local lastDispatchTime: { [Player]: number } = {}

--------------------------------------------------------------------------------
-- PRIVATE: Generate unique dispatch ID
--------------------------------------------------------------------------------

local function generateDispatchId(): string
	return HttpService:GenerateGUID(false)
end

--------------------------------------------------------------------------------
-- PRIVATE: Count active dispatches for a player
--------------------------------------------------------------------------------

local function countActiveDispatches(player: Player): number
	local data = PlayerDataService:GetData(player)
	if not data then
		return 0
	end

	local count = 0
	for _ in data.ActiveDispatches do
		count += 1
	end

	return count
end

--------------------------------------------------------------------------------
-- PRIVATE: Calculate rewards for a completed dispatch
--------------------------------------------------------------------------------

local function calculateRewards(
	job: Types.DispatchJobDefinition,
	cardId: string,
	cardLevel: number
): {
	credits: number,
	shards: number?,
	cardId: string?,
}
	local rewards = {
		credits = 0,
		shards = nil :: number?,
		cardId = nil :: string?,
	}

	local multiplier = Config.CalculateMultiplier(cardId, cardLevel)
	rewards.credits = math.floor(job.BaseCredits * multiplier)
	if math.random() < job.ShardChance then
		rewards.shards = math.random(job.ShardAmount.Min, job.ShardAmount.Max)
	end

	if math.random() < job.CardDropChance then
		local rarity = Config.RollRarity({
			Common = 60,
			Rare = 30,
			Epic = 9,
			Legendary = 1,
		})
		rewards.cardId = Config.RollCardFromRarity(rarity)
	end

	return rewards
end

--------------------------------------------------------------------------------
-- PRIVATE: Complete a dispatch and award rewards
--------------------------------------------------------------------------------

local function completeDispatch(player: Player, dispatchId: string)
	local data = PlayerDataService:GetData(player)
	if not data then
		return
	end

	local dispatch = data.ActiveDispatches[dispatchId]
	if not dispatch then
		return
	end

	local job = Config.DispatchJobs[dispatch.JobId]
	if not job then
		return
	end

	local card = data.Cards[dispatch.CardId]
	local cardLevel = card and card.Level or 1

	local rewards = calculateRewards(job, dispatch.CardId, cardLevel)

	CurrencyService.AddCredits(player, rewards.credits)

	if rewards.shards then
		CurrencyService.AddShards(player, dispatch.CardId, rewards.shards)
	end

	local isNewCard = false
	local cardDropRarity: string? = nil
	if rewards.cardId then
		local cardDef = Config.Cards[rewards.cardId]
		if cardDef then
			cardDropRarity = cardDef.Rarity
			isNewCard = CardService.AwardCard(player, rewards.cardId)
		end
	end

	PlayerDataService:UpdateData(player, function(playerData: Types.PlayerData)
		playerData.ActiveDispatches[dispatchId] = nil
	end)
	activeTimers[dispatchId] = nil
	Network.FireClient(player, "DispatchCompleted", dispatchId, {
		credits = rewards.credits,
		shards = rewards.shards,
		cardId = rewards.cardId,
		isNewCard = isNewCard,
		cardRarity = cardDropRarity,
	})

	print(`[DispatchService] {player.Name} completed dispatch {dispatch.JobId}: +{rewards.credits} credits`)
end

--------------------------------------------------------------------------------
-- PRIVATE: Schedule dispatch completion timer
--------------------------------------------------------------------------------

local function scheduleCompletion(player: Player, dispatchId: string, endTime: number)
	local now = os.time()
	local delay = math.max(0, endTime - now)

	local timerThread = task.delay(delay, function()
		-- Player is still in game?
		if player.Parent then
			completeDispatch(player, dispatchId)
		end
	end)

	activeTimers[dispatchId] = timerThread
end

--------------------------------------------------------------------------------
-- PRIVATE: Recover active dispatches on player join
--------------------------------------------------------------------------------

local function recoverDispatches(player: Player, data: Types.PlayerData)
	local now = os.time()
	local completedIds: { string } = {}

	for dispatchId, dispatch in data.ActiveDispatches do
		if dispatch.EndTime <= now then
			-- Dispatch already completed while offline
			table.insert(completedIds, dispatchId)
		else
			-- Schedule remaining time
			scheduleCompletion(player, dispatchId, dispatch.EndTime)
		end
	end

	-- Complete that finished while offline
	for _, dispatchId in completedIds do
		completeDispatch(player, dispatchId)
	end
end

--------------------------------------------------------------------------------
-- PRIVATE: Cleanup when player leaves
--------------------------------------------------------------------------------

local function onPlayerRemoving(player: Player)
	lastDispatchTime[player] = nil

	local data = PlayerDataService:GetData(player)
	if data then
		for dispatchId in data.ActiveDispatches do
			local timer = activeTimers[dispatchId]
			if timer then
				task.cancel(timer)
				activeTimers[dispatchId] = nil
			end
		end
	end
end

--------------------------------------------------------------------------------
-- PUBLIC: Start a dispatch job
--------------------------------------------------------------------------------

function DispatchService.StartDispatch(player: Player, jobId: string, cardId: string): (boolean, string?)
	local now = os.clock()
	local lastTime = lastDispatchTime[player] or 0
	if now - lastTime < Config.RateLimits.DispatchCooldown then
		return false, "Too fast"
	end
	lastDispatchTime[player] = now

	local data = PlayerDataService:GetData(player)
	if not data then
		return false, "Data not loaded"
	end

	local job = Config.DispatchJobs[jobId]
	if not job then
		return false, "Invalid job"
	end

	if job.RequiredDistrict and not data.UnlockedDistricts[job.RequiredDistrict] then
		return false, "District not unlocked"
	end

	local activeCount = countActiveDispatches(player)
	if activeCount >= data.DispatchSlots then
		return false, "No slots available"
	end

	if not data.Cards[cardId] then
		return false, "Card not owned"
	end

	for _, dispatch in data.ActiveDispatches do
		if dispatch.CardId == cardId then
			return false, "Card already dispatched"
		end
	end

	local dispatchId = generateDispatchId()
	local startTime = os.time()
	local endTime = startTime + job.Duration

	local dispatch: Types.ActiveDispatch = {
		DispatchId = dispatchId,
		JobId = jobId,
		CardId = cardId,
		StartTime = startTime,
		EndTime = endTime,
	}

	PlayerDataService:UpdateData(player, function(playerData: Types.PlayerData)
		playerData.ActiveDispatches[dispatchId] = dispatch
	end)

	scheduleCompletion(player, dispatchId, endTime)

	print(`[DispatchService] {player.Name} started dispatch {jobId} with card {cardId}`)
	return true, nil
end

--------------------------------------------------------------------------------
-- PUBLIC: Manually collect a completed dispatch
--------------------------------------------------------------------------------

function DispatchService.CollectDispatch(player: Player, dispatchId: string): (boolean, string?)
	local data = PlayerDataService:GetData(player)
	if not data then
		return false, "Data not loaded"
	end

	local dispatch = data.ActiveDispatches[dispatchId]
	if not dispatch then
		return false, "Dispatch not found"
	end

	if os.time() < dispatch.EndTime then
		return false, "Not completed yet"
	end

	completeDispatch(player, dispatchId)
	return true, nil
end

--------------------------------------------------------------------------------
-- PUBLIC: Initialize service
--------------------------------------------------------------------------------

function DispatchService.Init(deps: { PlayerDataService: any, CurrencyService: any, CardService: any })
	if isInitialized then
		return
	end
	isInitialized = true

	PlayerDataService = deps.PlayerDataService
	CurrencyService = deps.CurrencyService
	CardService = deps.CardService

	print("[DispatchService] Initialized")
end

--------------------------------------------------------------------------------
-- PUBLIC: Start service
--------------------------------------------------------------------------------

function DispatchService.Start()
	Network.ClientEvents.StartDispatch.OnServerEvent:Connect(function(player: Player, jobId: unknown, cardId: unknown)
		if type(jobId) ~= "string" or type(cardId) ~= "string" then
			return
		end

		DispatchService.StartDispatch(player, jobId, cardId)
	end)

	Network.ClientEvents.CollectDispatch.OnServerEvent:Connect(function(player: Player, dispatchId: unknown)
		if type(dispatchId) ~= "string" then
			return
		end

		DispatchService.CollectDispatch(player, dispatchId)
	end)

	PlayerDataService.OnPlayerReady:Connect(function(player: Player, data: Types.PlayerData)
		recoverDispatches(player, data)
	end)
	PlayerDataService.OnPlayerRemoving:Connect(onPlayerRemoving)

	print("[DispatchService] Started")
end

return DispatchService
