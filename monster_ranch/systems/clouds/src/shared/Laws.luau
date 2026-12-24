--!strict
--[[
	Laws: the pure half of two weathers that work here (design/wild/NUMBERS.md 21.2).

	Rainbow: every water is a bath in another stuff.
		Laws.bath(x, z, spell, own) -> stuff id         which one: a place has its own, another rainbow (spell) another; never her own
	Prism: the body she has just left stays where it was for ten seconds, made of glass, and counts.
		Laws.back(size) -> studs      over its feet one stands on its back          Laws.half(size) -> studs   half as wide as that back
		Laws.up(size) -> studs a second      thrown so she comes down on it: out of the water she has just become too small for
		Laws.on(glass, x, y, z) -> boolean   does somebody stand on that one?
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Stuffs = require(ReplicatedStorage.Content.Stuffs)

export type Glass = { x: number, y: number, z: number, r: number, size: number, till: number, user: number }

local Laws = {
	GLASS = 10, -- seconds
	WET = 0.8, -- studs of water: a bath
}

local PLACE = 160 -- studs: a pond is one bath, a long brook several
local GRAVITY = 140 -- mount's
local OVER = 7 -- studs over the back, so that she lands on it

function Laws.bath(x: number, z: number, spell: number, own: string): string
	local n = #Stuffs.List
	local at = math.floor(x / PLACE) * 31 + math.floor(z / PLACE) * 17 + math.floor(spell) * 7
	local stuff = Stuffs.List[at % n + 1].id
	return if stuff == own then Stuffs.List[(at + 1) % n + 1].id else stuff
end

function Laws.back(size: number): number
	return Big.SIZES[size + 1].studs * 0.6
end

function Laws.half(size: number): number
	return Big.SIZES[size + 1].studs * 0.36
end

function Laws.up(size: number): number
	return math.sqrt(2 * GRAVITY * (Laws.back(size) + OVER))
end

function Laws.on(glass: Glass, x: number, y: number, z: number): boolean
	local half, back = Laws.half(glass.size), Laws.back(glass.size)
	-- a kitten's back is hardly higher than the ground beside it
	return (x - glass.x) ^ 2 + (z - glass.z) ^ 2 < half * half * 2
		and math.abs(y - glass.y - back) < math.min(1.5, back * 0.4)
end

return Laws
