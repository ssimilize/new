--!strict
--[[
	Plays, the rules of the lawn: pure, the same on the server and on every phone.

		Rules.lawns() -> { { land, x, z, y, turn, index } }     of the open lands; x, z in the world, y = its grass
		Rules.floor(lawn, x, z) -> height | nil                 of grass, rim and slope; nil: beside it
		Rules.call(index, now) -> when it calls next (it begins CALL seconds later), and its number
		Rules.game(index, n) -> id of the game that is next
		Rules.cushion(lawn, n) -> x, z                          n from 1
		Rules.size(studs) and Rules.half(size) -> half the width of a body of that size
		Rules.sunrise(now) -> when the sun rises next
		Rules.pay(seconds) -> stars
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Firsts = require(ReplicatedStorage.Content.Firsts)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Config = require(script.Parent.Config)

export type Lawn = { land: string, x: number, z: number, y: number, turn: number, index: number }

local Rules = {}

local HALF = { 0.6, 2.2, 7, 22 } -- studs, by size

function Rules.half(size: number): number
	return HALF[size + 1]
end

local known: { [string]: Lawn } = {}

function Rules.lawns(): { Lawn }
	local list = {}
	for index, id in Lands.FIRST do
		local at = Config.LAWNS[id]
		if not at or not Lands.open(id) then
			continue
		end
		local lawn = known[id]
		if not lawn then
			local home = Lands.ById[id]
			local x, z, y = home.x + at.x, home.z + at.z, 0
			for ring = 0, 4 do
				for n = 0, 11 do
					local a, r = n * math.pi / 6, ring * Config.EDGE / 4
					-- Floor, not Height: sleepers are laid over the ground at some time after the start, and a lawn has none (tests/lawns)
					y = math.max(y, Ground.Floor(x + math.sin(a) * r, z + math.cos(a) * r))
				end
			end
			lawn = { land = id, x = x, z = z, y = y + Config.LIFT, turn = at.turn, index = index }
			known[id] = lawn
		end
		table.insert(list, lawn)
	end
	return list
end

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- A rim one runs over without noticing it, and a slope wherever the land lies lower.
function Rules.floor(lawn: Lawn, x: number, z: number): number?
	local dx, dz = x - lawn.x, z - lawn.z
	local r = math.sqrt(dx * dx + dz * dz)
	if r > Config.EDGE + Config.SLOPE then
		return nil
	end
	local ridge = Config.RIDGE * (1 - smooth(math.abs(r - Config.RIM) / 4.5))
	if r <= Config.EDGE then
		return lawn.y + ridge
	end
	local down = smooth((r - Config.EDGE) / Config.SLOPE)
	local ground = Ground.Height(x, z)
	return ground + math.max(lawn.y - ground, 0) * (1 - down)
end

function Rules.call(index: number, now: number): (number, number)
	local shift = (index - 1) * Config.EVERY / 3
	local n = math.ceil((now - shift) / Config.EVERY)
	return n * Config.EVERY + shift, n
end

function Rules.game(index: number, n: number): string
	return Config.GAMES[(n + index) % #Config.GAMES + 1]
end

function Rules.cushion(lawn: Lawn, n: number): (number, number)
	local a = lawn.turn + (n - 0.5) * 2 * math.pi / Config.CUSHIONS
	return lawn.x + math.sin(a) * Config.CUSHION, lawn.z + math.cos(a) * Config.CUSHION
end

function Rules.sunrise(now: number): number
	return (Firsts.sun(now) + 1 + Firsts.SUNRISE / 24) * Lands.DAY
end

function Rules.pay(seconds: number): number
	return math.min(math.floor(Config.STARS * seconds / 60 / 5 + 0.5) * 5, Config.PAYS)
end

return Rules
