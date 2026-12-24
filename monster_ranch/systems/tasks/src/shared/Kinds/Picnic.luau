--!strict
--[[
	The picnic: a cloth with five good things on it, and from the grass come the ants, first from one side, then from two, then from three. An
	ant takes one thing, turns round and carries it home. Whoever grows with a thump sends all of them flying that are near; what they
	carried rolls back. But a thump beside the cloth lets the cake hop as well, and one thing lies on its face. So: out there to
	meet them, and small again for the next.

		Picnic.make(seed) -> { ants = { { a, at, cake } }, ends }     a = where from, at = seconds after the start
		Picnic.ant(ant, age, turned) -> x, z, home        turned = seconds after the start when it took something, nil: on its way there;
		                                                  home = it is out of sight with it
		Picnic.reaches(ant) -> seconds after the start when it is at the cloth
		Picnic.thump(size) -> studs                       so far they fly
		Picnic.shakes(size, far) -> boolean               a thump so far from the middle lets the cake hop
	now = { seed, since = false | when, off = { [n] = when }, took = { [n] = { at, cake } }, cakes = { "there" | "gone" | "flat" }, who }
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Picnic = {}

Picnic.CLOTH = 11 -- half the cloth
Picnic.FROM = 46 -- so far out they come out of the grass
Picnic.CAKES = 5
Picnic.WAIT = 3 -- seconds from the first look to the first ant
local COMES, GOES = 6.5, 5
local THUMP = { 13, 22, 36 }
local SHAKE = { 3, 9, 20 }

function Picnic.make(seed: number): any
	local rng = Rng.new(seed)
	local ants, time = {}, 0
	local turn = rng:Next() * math.pi * 2
	for wave = 1, 3 do
		for side = 1, wave do
			local a = turn + (side - 1) * 2 * math.pi / wave + (rng:Next() - 0.5) * 0.8
			local start = time + (side - 1) * (2 + rng:Next() * 1.6)
			for n = 1, 3 do
				table.insert(ants, {
					a = a + (n - 2) * 0.09,
					at = start + n * 0.55,
					cake = 1 + math.floor(rng:Next() * Picnic.CAKES),
				})
			end
		end
		turn += 1.9 + rng:Next()
		time += 9 + wave
	end
	return { ants = ants, ends = time + 3 }
end

function Picnic.reaches(ant: any): number
	return ant.at + (Picnic.FROM - Picnic.CLOTH + 3) / COMES
end

function Picnic.ant(ant: any, age: number, turned: number?): (number, number, boolean)
	local r
	if turned then
		r = Picnic.CLOTH - 3 + math.max(0, age - turned) * GOES
	else
		r = math.max(Picnic.CLOTH - 3, Picnic.FROM - math.max(0, age - ant.at) * COMES)
	end
	return math.sin(ant.a) * r, math.cos(ant.a) * r, turned ~= nil and r >= Picnic.FROM
end

function Picnic.thump(size: number): number
	return if size == 0 then 0 else THUMP[size]
end

function Picnic.shakes(size: number, far: number): boolean
	return size > 0 and far < Picnic.CLOTH + SHAKE[size]
end

return Picnic
