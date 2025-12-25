--!strict
--[[
	Types.luau
	Shared type definitions for the game.
]]

export type Rarity = "Common" | "Rare" | "Epic" | "Legendary"

export type DropTable = {
	Common: number?,
	Rare: number?,
	Epic: number?,
	Legendary: number?,
}

export type CardDefinition = {
	Id: string,
	Name: string,
	Rarity: Rarity,
	BaseMultiplier: number,
}

export type OwnedCard = {
	CardId: string,
	Level: number,
	Shards: number,
}

export type DispatchJobDefinition = {
	Id: string,
	Name: string,
	Duration: number,
	BaseCredits: number,
	ShardChance: number,
	ShardAmount: { Min: number, Max: number },
	CardDropChance: number,
	RequiredDistrict: string?,
}

export type ActiveDispatch = {
	DispatchId: string,
	JobId: string,
	CardId: string,
	StartTime: number,
	EndTime: number,
}

export type CaseDefinition = {
	Id: string,
	Name: string,
	Cost: number,
	DropTable: DropTable,
	RequiredDistrict: string?,
}

export type DistrictDefinition = {
	Id: string,
	Name: string,
	UnlockCost: number?,
	RebirthsRequired: number,
	CreditMultiplier: number,
}

export type PlayerData = {
	Credits: number,
	Cards: { [string]: OwnedCard },
	EquippedCardId: string?,
	DispatchSlots: number,
	ActiveDispatches: { [string]: ActiveDispatch },
	UnlockedDistricts: { [string]: boolean },
	TotalClicks: number,
	TotalCreditsEarned: number,
	Rebirths: number,
}

export type PlayerDataTemplate = PlayerData

return nil
