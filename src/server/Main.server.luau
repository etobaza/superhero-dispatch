--!strict
--[[
	Main.server.luau
	Server entry point.
	
	Order:
	1. Network 
	2. PlayerDataService
	3. CurrencyService (depends on PlayerDataService)
	4. CardService (depends on PlayerDataService, CurrencyService)
	5. ClickService (depends on PlayerDataService, CurrencyService, CardService)
	6. DispatchService (depends on PlayerDataService, CurrencyService, CardService)
	7. CaseService (depends on PlayerDataService, CurrencyService, CardService)
	8. SlotService (depends on PlayerDataService, CurrencyService)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Modules = ServerScriptService:WaitForChild("Modules")
local Services = Modules:WaitForChild("Services")

--------------------------------------------------------------------------------
-- REQUIRE MODULES
--------------------------------------------------------------------------------

-- Shared
local Network = require(Shared.Modules.Network)

-- Services
local PlayerDataService = require(Services.PlayerDataService)
local CurrencyService = require(Services.CurrencyService)
local CardService = require(Services.CardService)
local ClickService = require(Services.ClickService)
local DispatchService = require(Services.DispatchService)
local CaseService = require(Services.CaseService)
local SlotService = require(Services.SlotService)

--------------------------------------------------------------------------------
-- INITIALIZATION
--------------------------------------------------------------------------------

print("=== Case Game Server Starting ===")

-- 1. Initialize network
Network.Init()
print("[Main] Network initialized")

-- 2. Initialize services
PlayerDataService:Init()

CurrencyService.Init({
	PlayerDataService = PlayerDataService,
})

CardService.Init({
	PlayerDataService = PlayerDataService,
	CurrencyService = CurrencyService,
})

ClickService.Init({
	PlayerDataService = PlayerDataService,
	CurrencyService = CurrencyService,
	CardService = CardService,
})

DispatchService.Init({
	PlayerDataService = PlayerDataService,
	CurrencyService = CurrencyService,
	CardService = CardService,
})

CaseService.Init({
	PlayerDataService = PlayerDataService,
	CurrencyService = CurrencyService,
	CardService = CardService,
})

SlotService.Init({
	PlayerDataService = PlayerDataService,
	CurrencyService = CurrencyService,
})

print("[Main] All services initialized")

--------------------------------------------------------------------------------
-- START SERVICES
--------------------------------------------------------------------------------

-- Start services
PlayerDataService:Start()
CurrencyService.Start()
CardService.Start()
ClickService.Start()
DispatchService.Start()
CaseService.Start()
SlotService.Start()

print("[Main] All services started")
print("=== Case Game Server Ready ===")
