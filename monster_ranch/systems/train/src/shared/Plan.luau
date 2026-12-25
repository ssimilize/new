--!strict
--[[
	Plan: which three of the six wagons he has today, and what goes on in them. Pure; the server steps it, the clients draw from the same rows.

		Plan.kinds(seed) -> { id, id, id }
		Plan.new(seed, name) -> inside = { room = 1..4 (the first that is still shut), kinds, rooms = { r1, r2, r3 }, engine, users = {} }
		Plan.step(inside, bodies, now, world) -> { fact }      facts carry room = n; bodies = { id, x, z, size, pal? } of the whole train
		Plan.cast(inside, body, now) -> fact | nil
		Plan.gate(inside) -> ahead                             nobody comes further than here yet
		Plan.hint(inside, body, world) -> { x, z, size?, key?, to?, cast? } | nil        what to do next, for hands and specs; x, z of the train
]]

local Config = require(script.Parent.Config)
local Engine = require(script.Parent.Engine)
local Room = require(script.Parent.Room)
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)
local Wagons = script.Parent.Wagons

local KINDS: { [string]: any } = {
	sleep = require(Wagons.Sleep) :: any,
	jars = require(Wagons.Jars) :: any,
	loot = require(Wagons.Loot) :: any,
	upside = require(Wagons.Upside) :: any,
	kitchen = require(Wagons.Kitchen) :: any,
	stoker = require(Wagons.Stoker) :: any,
}

local Plan = { KINDS = KINDS }

function Plan.kinds(seed: number): { string }
	local rng, list = Rng.new(seed), {}
	for _, row in Config.Kinds do
		if row.built then
			table.insert(list, row.id)
		end
	end
	for i = #list, 2, -1 do
		local k = rng:Int(1, i)
		list[i], list[k] = list[k], list[i]
	end
	return { list[1], list[2], list[3] }
end

function Plan.new(seed: number, name: string, kinds: { string }?): any
	local rng = Rng.new(Rng.seed("train", seed))
	local list = kinds or Plan.kinds(seed)
	local rooms = {}
	for n, kind in list do
		rooms["r" .. n] = KINDS[kind].new(rng, name)
	end
	return { room = 1, kinds = list, rooms = rooms, engine = Engine.new(rng), users = {} }
end

local function here(bodies: { any }, n: number): { any }
	local list, from = {}, Room.start(n)
	for _, body in bodies do
		if body.z >= from - 1 and body.z < from + Room.LONG + 1 then
			local own = table.clone(body)
			own.z -= from
			table.insert(list, own)
		end
	end
	return list
end

function Plan.step(inside: any, bodies: { any }, now: number, world: any): { any }
	local n = inside.room
	if n >= Room.N then
		return {}
	end
	local state = inside.rooms["r" .. n]
	local facts = KINDS[inside.kinds[n]].step(state, here(bodies, n), now, world)
	for _, fact in facts do
		fact.room = n
	end
	if state.open then
		inside.room = n + 1
	end
	return facts
end

function Plan.cast(inside: any, body: any, now: number): any
	if inside.room < Room.N or Room.at(body.z) < Room.N then
		return nil
	end
	local own = table.clone(body)
	own.z -= Room.start(Room.N)
	local fact = Engine.cast(inside.engine, own, now)
	if fact then
		fact.room = Room.N
	end
	return fact
end

function Plan.gate(inside: any): number
	return if inside.room < Room.N then Room.start(inside.room + 1) else math.huge
end

function Plan.hint(inside: any, body: any, world: any): any
	local n = inside.room
	local from = Room.start(n)
	if body.z < from + 1 then
		return { x = 0, z = from + 3, size = nil }
	end
	local own = table.clone(body)
	own.z -= from
	local hint = if n < Room.N
		then KINDS[inside.kinds[n]].hint(inside.rooms["r" .. n], own, world)
		else Engine.hint(inside.engine, own)
	if hint and hint.z then
		hint.z += from
	end
	return hint
end

return Plan
