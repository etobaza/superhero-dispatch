--!nonstrict
--[[
	PlayerDataService.luau
	Manages player data persistence using ProfileStore.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Janitor = require(Packages.Janitor)
local Signal = require(Packages.Signal)
local ProfileStore = require(ServerScriptService.Vendor.ProfileStore)

local Types = require(Shared.Modules.Types)
local Config = require(Shared.Modules.Config)
local Network = require(Shared.Modules.Network)

--------------------------------------------------------------------------------
-- TYPES
--------------------------------------------------------------------------------

type Profile = any
type PlayerJanitor = typeof(Janitor.new())

export type PlayerDataService = {
	OnPlayerReady: typeof(Signal.new()),
	OnPlayerRemoving: typeof(Signal.new()),
	GetProfile: (self: PlayerDataService, player: Player) -> Profile?,
	GetData: (self: PlayerDataService, player: Player) -> Types.PlayerData?,
	UpdateData: (self: PlayerDataService, player: Player, callback: (data: Types.PlayerData) -> ()) -> boolean,
	IsReady: (self: PlayerDataService, player: Player) -> boolean,
	Init: (self: PlayerDataService) -> (),
	Start: (self: PlayerDataService) -> (),
}

--------------------------------------------------------------------------------
-- SERVICE
--------------------------------------------------------------------------------

local PlayerDataService = {} :: PlayerDataService

local profileStore: any
local profiles: { [Player]: Profile } = {}
local janitors: { [Player]: PlayerJanitor } = {}
local isInitialized = false

PlayerDataService.OnPlayerReady = Signal.new()
PlayerDataService.OnPlayerRemoving = Signal.new()

--------------------------------------------------------------------------------
-- PRIVATE: Deep copy utility
--------------------------------------------------------------------------------

local function deepCopy(original: any): any
	if type(original) ~= "table" then
		return original
	end

	local copy = {}
	for key, value in pairs(original) do
		copy[key] = deepCopy(value)
	end

	return copy
end

--------------------------------------------------------------------------------
-- PRIVATE: Load player profile
--------------------------------------------------------------------------------

local function loadPlayer(player: Player)
	local playerJanitor = Janitor.new()
	janitors[player] = playerJanitor

	local profile = profileStore:StartSessionAsync(`Player_{player.UserId}`, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})

	if not profile then
		playerJanitor:Destroy()
		janitors[player] = nil
		return
	end

	if player.Parent ~= Players then
		profile:EndSession()
		playerJanitor:Destroy()
		janitors[player] = nil
		return
	end

	local data = profile.Data :: Types.PlayerData
	local template = Config.DefaultPlayerData

	for key, defaultValue in template :: any do
		if data[key] == nil then
			data[key] = deepCopy(defaultValue)
		end
	end

	if type(data.Cards) ~= "table" then
		data.Cards = deepCopy(template.Cards)
	end
	if type(data.ActiveDispatches) ~= "table" then
		data.ActiveDispatches = {}
	end

	if type(data.UnlockedDistricts) ~= "table" then
		data.UnlockedDistricts = { downtown = true }
	end
	profiles[player] = profile

	playerJanitor:Add(
		profile.OnSessionEnd:Connect(function()
			if player.Parent == Players then
				player:Kick("Your data session ended. Please rejoin.")
			end
		end),
		"Disconnect"
	)

	print(`[PlayerDataService] Loaded profile for {player.Name}`)

	PlayerDataService.OnPlayerReady:Fire(player, data)

	Network.FireClient(player, "DataUpdated", data)
end

--------------------------------------------------------------------------------
-- PRIVATE: Unload player profile
--------------------------------------------------------------------------------

local function unloadPlayer(player: Player)
	PlayerDataService.OnPlayerRemoving:Fire(player)

	local profile = profiles[player]
	if profile then
		profile:EndSession()
		profiles[player] = nil
	end

	local playerJanitor = janitors[player]
	if playerJanitor then
		playerJanitor:Destroy()
		janitors[player] = nil
	end

	print(`[PlayerDataService] Unloaded profile for {player.Name}`)
end

--------------------------------------------------------------------------------
-- PUBLIC: Get player's profile
--------------------------------------------------------------------------------

function PlayerDataService:GetProfile(player: Player): Profile?
	return profiles[player]
end

--------------------------------------------------------------------------------
-- PUBLIC: Get player's data
--------------------------------------------------------------------------------

function PlayerDataService:GetData(player: Player): Types.PlayerData?
	local profile = profiles[player]
	if not profile then
		return nil
	end

	return profile.Data :: Types.PlayerData
end

--------------------------------------------------------------------------------
-- PUBLIC: Update player data with callback
--------------------------------------------------------------------------------

function PlayerDataService:UpdateData(player: Player, callback: (data: Types.PlayerData) -> ()): boolean
	local profile = profiles[player]
	if not profile or not profile:IsActive() then
		return false
	end

	local data = profile.Data :: Types.PlayerData
	callback(data)

	Network.FireClient(player, "DataUpdated", data)

	return true
end

--------------------------------------------------------------------------------
-- PUBLIC: Check if player data is ready
--------------------------------------------------------------------------------

function PlayerDataService:IsReady(player: Player): boolean
	return profiles[player] ~= nil
end

--------------------------------------------------------------------------------
-- PUBLIC: Initialize service
--------------------------------------------------------------------------------

function PlayerDataService:Init()
	if isInitialized then
		return
	end
	isInitialized = true

	profileStore = ProfileStore.New("PlayerData_v1", deepCopy(Config.DefaultPlayerData))

	print("[PlayerDataService] Initialized")
end

--------------------------------------------------------------------------------
-- PUBLIC: Start service
--------------------------------------------------------------------------------

function PlayerDataService:Start()
	for _, player in Players:GetPlayers() do
		task.spawn(loadPlayer, player)
	end

	Players.PlayerAdded:Connect(function(player)
		task.spawn(loadPlayer, player)
	end)
	Players.PlayerAdded:Connect(function(player)
		task.spawn(loadPlayer, player)
	end)

	Players.PlayerRemoving:Connect(unloadPlayer)

	Network.Functions.GetPlayerData.OnServerInvoke = function(player: Player)
		return PlayerDataService:GetData(player)
	end

	game:BindToClose(function()
		print("[PlayerDataService] Server closing, saving all profiles...")

		for player in profiles do
			unloadPlayer(player)
		end
	end)

	print("[PlayerDataService] Started")
end

return PlayerDataService
