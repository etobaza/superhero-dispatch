--!strict
--[[
	ClickService.luau
	Processes click events with rate limiting and validation.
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

local ClickService = {}

local isInitialized = false

local clickHistory: { [Player]: { timestamps: { number }, lastWarning: number } } = {}

local RATE_LIMIT_WINDOW = Config.RateLimits.RateLimitWindow
local MAX_CLICKS_PER_WINDOW = Config.RateLimits.MaxClicksPerSecond
local WARNING_COOLDOWN = Config.RateLimits.WarningCooldown

--------------------------------------------------------------------------------
-- PRIVATE: Clean up old timestamps from click history
--------------------------------------------------------------------------------

local function cleanupTimestamps(timestamps: { number }, now: number): { number }
	local cleaned = {}
	local cutoff = now - RATE_LIMIT_WINDOW

	for _, ts in timestamps do
		if ts > cutoff then
			table.insert(cleaned, ts)
		end
	end

	return cleaned
end

--------------------------------------------------------------------------------
-- PRIVATE: Check if player is rate limited
--------------------------------------------------------------------------------

local function isRateLimited(player: Player): boolean
	local now = os.clock()
	local history = clickHistory[player]

	if not history then
		history = { timestamps = {}, lastWarning = 0 }
		clickHistory[player] = history
	end

	history.timestamps = cleanupTimestamps(history.timestamps, now)

	if #history.timestamps >= MAX_CLICKS_PER_WINDOW then
		if now - history.lastWarning > WARNING_COOLDOWN then
			warn(`[ClickService] Rate limiting {player.Name}: {#history.timestamps} clicks/sec`)
			history.lastWarning = now
		end
		return true
	end

	table.insert(history.timestamps, now)
	return false
end

--------------------------------------------------------------------------------
-- PRIVATE: Process a valid click
--------------------------------------------------------------------------------

local function processClick(player: Player)
	local data = PlayerDataService:GetData(player)
	if not data then
		return
	end

	if not data.EquippedCardId then
		return
	end
	local card = data.Cards[data.EquippedCardId]
	if not card then
		return
	end

	local credits = Config.CalculateClickValue(data.EquippedCardId, card.Level)
	credits = math.floor(credits)
	if credits < 1 then
		credits = 1
	end

	PlayerDataService:UpdateData(player, function(playerData: Types.PlayerData)
		playerData.Credits += credits
		playerData.TotalCreditsEarned += credits
		playerData.TotalClicks += 1
	end)
end

--------------------------------------------------------------------------------
-- PRIVATE: Cleanup when player leaves
--------------------------------------------------------------------------------

local function onPlayerRemoving(player: Player)
	clickHistory[player] = nil
end

--------------------------------------------------------------------------------
-- PUBLIC: Initialize service
--------------------------------------------------------------------------------

function ClickService.Init(deps: { PlayerDataService: any, CurrencyService: any, CardService: any })
	if isInitialized then
		return
	end
	isInitialized = true

	PlayerDataService = deps.PlayerDataService
	CurrencyService = deps.CurrencyService
	CardService = deps.CardService

	print("[ClickService] Initialized")
end

--------------------------------------------------------------------------------
-- PUBLIC: Start service (connect remotes)
--------------------------------------------------------------------------------

function ClickService.Start()
	Network.ClientEvents.Click.OnServerEvent:Connect(function(player: Player)
		if isRateLimited(player) then
			return
		end
		if not PlayerDataService:IsReady(player) then
			return
		end

		processClick(player)
	end)

	PlayerDataService.OnPlayerRemoving:Connect(onPlayerRemoving)

	print("[ClickService] Started")
end

return ClickService
