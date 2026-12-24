--!strict
--[[
	Front: how a weather comes into a land. It begins in one place (where somebody has wrung out a cloud; the sky's own beyond the edge) and
	runs outward as a ring, over the whole land in SECONDS. What it has passed has the weather, what it has not passed has not.
	A front is { x, z, at, own? }: where and when (unix) it began, own: nobody has made it; the same on every side, nothing is sent in between.

		Front.far(land, x, z) -> studs             from there to the furthest corner of the land
		Front.radius(land, front, now) -> studs    how far it has come
		Front.over(land, front, x, z, now) -> boolean      has it passed this place?
		Front.reaches(land, front, x, z) -> unix   when it does
		Front.runs(front, now) -> boolean          is it still on its way?
		Front.own(land, now) -> front              the sky's own weather: from beyond the edge, every spell from another side
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)

export type Front = { x: number, z: number, at: number, own: boolean? }

local Front = { SECONDS = 8 }

local BEYOND = Lands.SIDE * 0.8 -- from the middle of the land

function Front.far(land: string, x: number, z: number): number
	local row = Lands.ById[land]
	local half = Lands.SIDE / 2
	local dx, dz = math.abs(x - row.x) + half, math.abs(z - row.z) + half
	return math.sqrt(dx * dx + dz * dz)
end

function Front.radius(land: string, front: Front, now: number): number
	return Front.far(land, front.x, front.z) * math.clamp((now - front.at) / Front.SECONDS, 0, 1)
end

function Front.over(land: string, front: Front, x: number, z: number, now: number): boolean
	return now >= Front.reaches(land, front, x, z)
end

function Front.reaches(land: string, front: Front, x: number, z: number): number
	local dx, dz = x - front.x, z - front.z
	local share = math.sqrt(dx * dx + dz * dz) / Front.far(land, front.x, front.z)
	return front.at + math.min(1, share) * Front.SECONDS
end

function Front.runs(front: Front?, now: number): boolean
	return front ~= nil and now >= front.at and now < front.at + Front.SECONDS
end

function Front.own(land: string, now: number): Front
	local row = Lands.ById[land]
	local turn = math.floor(now / 240) * 2.4 + row.x + row.z
	return { x = row.x + math.sin(turn) * BEYOND, z = row.z + math.cos(turn) * BEYOND, at = now, own = true }
end

return Front
