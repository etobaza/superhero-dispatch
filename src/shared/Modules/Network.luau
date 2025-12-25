--!nonstrict
--[[
	Network.luau
	Defines all RemoteEvents and RemoteFunctions used for client-server communication.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Network = {}

--------------------------------------------------------------------------------
-- REMOTE DEFINITIONS
--------------------------------------------------------------------------------

local REMOTES_FOLDER_NAME = "Remotes"

local CLIENT_EVENTS = {
	"Click", -- Player clicked to earn credits
	"StartDispatch", -- Start a dispatch job: (jobId: string, cardId: string)
	"CollectDispatch", -- Collect completed dispatch: (dispatchId: string)
	"OpenCase", -- Open a case: (caseId: string)
	"UpgradeCard", -- Upgrade a card: (cardId: string)
	"EquipCard", -- Equip a card: (cardId: string)
	"UnlockSlot", -- Unlock dispatch slot
	"UnlockDistrict", -- Unlock a district: (districtId: string)
}

local SERVER_EVENTS = {
	"DataUpdated", -- Player data changed: (data: PlayerData)
	"DispatchCompleted", -- A dispatch finished: (dispatchId: string, rewards: table)
	"DropFeed", -- Global drop feed: (playerName: string, cardId: string, rarity: string)
	"Announcement", -- Server announcement: (message: string)
	"CaseResult", -- Case open result: (cardId: string, isNew: boolean, shards: number?)
}

local REMOTE_FUNCTIONS = {
	"GetPlayerData",
}

--------------------------------------------------------------------------------
-- INTERNAL: Get or create remotes folder
--------------------------------------------------------------------------------

local function getRemotesFolder()
	local folder = ReplicatedStorage:FindFirstChild(REMOTES_FOLDER_NAME)

	if not folder then
		if RunService:IsServer() then
			folder = Instance.new("Folder")
			folder.Name = REMOTES_FOLDER_NAME
			folder.Parent = ReplicatedStorage
		else
			folder = ReplicatedStorage:WaitForChild(REMOTES_FOLDER_NAME, 10)
			assert(folder, "[Network] Failed to find Remotes folder")
		end
	end

	return folder
end

--------------------------------------------------------------------------------
-- INTERNAL: Get or create a remote
--------------------------------------------------------------------------------

local function getOrCreateRemote(name, className)
	local folder = getRemotesFolder()
	local remote = folder:FindFirstChild(name)

	if not remote then
		if RunService:IsServer() then
			remote = Instance.new(className)
			remote.Name = name
			remote.Parent = folder
		else
			remote = folder:WaitForChild(name, 10)
			assert(remote, `[Network] Failed to find remote: {name}`)
		end
	end

	return remote
end

--------------------------------------------------------------------------------
-- PUBLIC API: Client -> Server Events
--------------------------------------------------------------------------------

Network.ClientEvents = {} :: {
	Click: RemoteEvent,
	StartDispatch: RemoteEvent,
	CollectDispatch: RemoteEvent,
	OpenCase: RemoteEvent,
	UpgradeCard: RemoteEvent,
	EquipCard: RemoteEvent,
	UnlockSlot: RemoteEvent,
	UnlockDistrict: RemoteEvent,
}

--------------------------------------------------------------------------------
-- PUBLIC API: Server -> Client Events
--------------------------------------------------------------------------------

Network.ServerEvents = {} :: {
	DataUpdated: RemoteEvent,
	DispatchCompleted: RemoteEvent,
	DropFeed: RemoteEvent,
	Announcement: RemoteEvent,
	CaseResult: RemoteEvent,
}

--------------------------------------------------------------------------------
-- PUBLIC API: Remote Functions
--------------------------------------------------------------------------------

Network.Functions = {} :: {
	GetPlayerData: RemoteFunction,
}

--------------------------------------------------------------------------------
-- INITIALIZATION
--------------------------------------------------------------------------------

function Network.Init()
	for _, name in CLIENT_EVENTS do
		(Network.ClientEvents :: any)[name] = getOrCreateRemote(name, "RemoteEvent")
	end

	for _, name in SERVER_EVENTS do
		(Network.ServerEvents :: any)[name] = getOrCreateRemote(name, "RemoteEvent")
	end

	for _, name in REMOTE_FUNCTIONS do
		(Network.Functions :: any)[name] = getOrCreateRemote(name, "RemoteFunction")
	end
end

--------------------------------------------------------------------------------
-- UTILITY: Fire to all clients
--------------------------------------------------------------------------------

function Network.FireAllClients(eventName: string, ...: any)
	local event = (Network.ServerEvents :: any)[eventName] :: RemoteEvent?
	if event then
		event:FireAllClients(...)
	else
		warn(`[Network] Unknown server event: {eventName}`)
	end
end

--------------------------------------------------------------------------------
-- UTILITY: Fire to specific client
--------------------------------------------------------------------------------

function Network.FireClient(player: Player, eventName: string, ...: any)
	local event = (Network.ServerEvents :: any)[eventName] :: RemoteEvent?
	if event then
		event:FireClient(player, ...)
	else
		warn(`[Network] Unknown server event: {eventName}`)
	end
end

return Network
