--[[
	Need: which giant of a land needs what today. A care day goes from sunrise to sunrise (content/Firsts.sun). Pure.

		Need.kind(land, sun) -> "breakfast" | "bath" | "thorn"      never the same twice running, and three lands have three needs
		Need.pick(land, sun, not_) -> key | nil                       not_ = { [key] = true }: awake, or the next gong wakes it
		Need.seed(land, sun) -> number
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Hills = require(ReplicatedStorage.Systems.Hills.Config)
local Config = require(script.Parent.Config)

local Need = {}

function Need.seed(land: string, sun: number): number
	return Rng.hash("care_" .. land .. "_" .. sun)
end

function Need.kind(land: string, sun: number): string
	local place = 0
	for n, id in Lands.FIRST do
		place = if id == land then n else place
	end
	if place == 0 then
		place = Rng.hash(land)
	end
	return Config.KINDS[(sun + place) % #Config.KINDS + 1]
end

function Need.pick(land: string, sun: number, not_: { [string]: boolean }): string?
	local free = {}
	for _, row in Hills.Rows do
		if row.land == land and Config.PLACE[row.key] and not not_[row.key] then
			table.insert(free, row.key)
		end
	end
	return if #free > 0 then free[Need.seed(land, sun) % #free + 1] else nil
end

return Need
