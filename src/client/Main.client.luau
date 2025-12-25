--!strict
--[[
	Main.client.luau
	Initializes network and provides utilities for UI.
	
	The client only sends intents to the server; all game logic is server-authoritative.
	React UI components will use the Network module to communicate with the server.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Packages = ReplicatedStorage:WaitForChild("Packages")

--------------------------------------------------------------------------------
-- REQUIRE MODULES
--------------------------------------------------------------------------------

local Network = require(Shared.Modules.Network)
local Config = require(Shared.Modules.Config)
local Types = require(Shared.Modules.Types)
local Signal = require(Packages.Signal)

--------------------------------------------------------------------------------
-- CLIENT STATE
--------------------------------------------------------------------------------

local Client = {}

Client.PlayerData = nil :: Types.PlayerData?

-- Signals for UI to subscribe to
Client.OnDataUpdated = Signal.new()
Client.OnDispatchCompleted = Signal.new()
Client.OnCaseResult = Signal.new()
Client.OnDropFeed = Signal.new()
Client.OnAnnouncement = Signal.new()

-- Config reference for UI
Client.Config = Config

--------------------------------------------------------------------------------
-- NETWORK HANDLERS
--------------------------------------------------------------------------------

local function setupNetworkHandlers()
	-- Data updates
	Network.ServerEvents.DataUpdated.OnClientEvent:Connect(function(data: Types.PlayerData)
		Client.PlayerData = data
		Client.OnDataUpdated:Fire(data)
	end)

	-- Dispatch completion
	Network.ServerEvents.DispatchCompleted.OnClientEvent:Connect(function(dispatchId: string, rewards: any)
		Client.OnDispatchCompleted:Fire(dispatchId, rewards)
	end)

	-- Case result
	Network.ServerEvents.CaseResult.OnClientEvent:Connect(function(result: any)
		Client.OnCaseResult:Fire(result)
	end)

	-- Drop feed
	Network.ServerEvents.DropFeed.OnClientEvent:Connect(function(playerName: string, cardId: string, rarity: string)
		Client.OnDropFeed:Fire(playerName, cardId, rarity)
	end)

	-- Announcements
	Network.ServerEvents.Announcement.OnClientEvent:Connect(function(message: string)
		Client.OnAnnouncement:Fire(message)
	end)
end

--------------------------------------------------------------------------------
-- CLIENT ACTIONS
--------------------------------------------------------------------------------

function Client.Click()
	Network.ClientEvents.Click:FireServer()
end

function Client.StartDispatch(jobId: string, cardId: string)
	Network.ClientEvents.StartDispatch:FireServer(jobId, cardId)
end

function Client.CollectDispatch(dispatchId: string)
	Network.ClientEvents.CollectDispatch:FireServer(dispatchId)
end

function Client.OpenCase(caseId: string)
	Network.ClientEvents.OpenCase:FireServer(caseId)
end

function Client.UpgradeCard(cardId: string)
	Network.ClientEvents.UpgradeCard:FireServer(cardId)
end

function Client.EquipCard(cardId: string)
	Network.ClientEvents.EquipCard:FireServer(cardId)
end

function Client.UnlockSlot()
	Network.ClientEvents.UnlockSlot:FireServer()
end

function Client.UnlockDistrict(districtId: string)
	Network.ClientEvents.UnlockDistrict:FireServer(districtId)
end

--------------------------------------------------------------------------------
-- UTILITY FUNCTIONS
--------------------------------------------------------------------------------

function Client.GetData(): Types.PlayerData?
	return Client.PlayerData
end

function Client.GetCredits(): number
	return Client.PlayerData and Client.PlayerData.Credits or 0
end

function Client.GetEquippedCard(): Types.OwnedCard?
	if not Client.PlayerData or not Client.PlayerData.EquippedCardId then
		return nil
	end
	return Client.PlayerData.Cards[Client.PlayerData.EquippedCardId]
end

function Client.GetCardMultiplier(cardId: string, level: number): number
	return Config.CalculateMultiplier(cardId, level)
end

function Client.GetClickValue(): number
	local equippedCard = Client.GetEquippedCard()
	if not equippedCard or not Client.PlayerData then
		return Config.Economy.BaseClickValue
	end
	return Config.CalculateClickValue(Client.PlayerData.EquippedCardId :: string, equippedCard.Level)
end

--------------------------------------------------------------------------------
-- INITIALIZATION
--------------------------------------------------------------------------------

local function init()
	print("=== Case Game Client Starting ===")

	Network.Init()
	print("[Client] Network initialized")

	setupNetworkHandlers()
	print("[Client] Network handlers connected")

	local data = Network.Functions.GetPlayerData:InvokeServer()
	if data then
		Client.PlayerData = data
		Client.OnDataUpdated:Fire(data)
		print("[Client] Initial data received")
	end

	print("=== Case Game Client Ready ===")
end

init()

return Client
