--!strict
--[[
	Home, the rules: where a ranch lies, what fits where, what a step costs. The phone asks before it shows something, the server
	asks again before it writes it down.

		Rules.frame(site) -> CFrame        the ranch in the world at y 0: +z looks to the gate and to the middle of the land
		Rules.key(user, slot) -> "h_7_3"   Rules.of(key) -> user, "p3"
		Rules.fits(pieces, step, id, x, z, size, except?) -> boolean, slot in the way?
		Rules.near(pieces, step, id, X, Z, size, except?) -> x, z of the free cell nearest to a point
		Rules.cost(step, stuffs) -> { stars, stuffs = { [stuff] = n } } | nil     to come to this step; nil: not enough yet
		Rules.price(id) -> stars, stuff id, n                                     to make a toy; nil: it is found, not made
]]

local replicated = game:GetService("ReplicatedStorage")
local Decor = require(replicated.Content.Decor)
local Lands = require(replicated.Content.Lands)
local Config = require(script.Parent.Config)
local Things = require(script.Parent.Things)

export type Piece = { recipe: string, x: number, z: number, turn: number, size: number, by: number? }
export type Pieces = { [string]: Piece }

local Rules = {}

function Rules.frame(site: { x: number, z: number }): CFrame
	local toGate = if math.abs(site.x) > math.abs(site.z)
		then Vector3.new(-math.sign(site.x), 0, 0)
		else Vector3.new(0, 0, -math.sign(site.z))
	local at = Vector3.new(site.x, 0, site.z)
	return CFrame.lookAt(at, at - toGate)
end

function Rules.key(user: number, slot: string): string
	return "h_" .. user .. "_" .. string.sub(slot, 2)
end

function Rules.of(key: string): (number?, string?)
	local user, n = string.match(key, "^h_(%d+)_(%d+)$")
	return tonumber(user), n and "p" .. n
end

-- ─── Places ──────────────────────────────────────────────────────────────────────────

function Rules.fits(
	pieces: Pieces,
	step: number,
	id: string,
	x: number,
	z: number,
	size: number,
	except: string?
): (boolean, string?)
	local thing = Things.get(id)
	if not thing then
		return false, nil
	end
	local wide = Things.wide(thing, size)
	local edge = Config.STEPS[step].edge
	if x * x + z * z > edge * edge then
		return false, nil
	end
	local gate = Config.GATE
	if (x - gate.x) ^ 2 + (z - gate.z) ^ 2 < (gate.r + wide) ^ 2 then
		return false, nil
	end
	for slot, other in pieces do
		local thing2 = slot ~= except and Things.get(other.recipe)
		if thing2 then
			local room = wide + Things.wide(thing2, other.size)
			if (x - other.x) ^ 2 + (z - other.z) ^ 2 < room * room then
				return false, slot
			end
		end
	end
	return true, nil
end

function Rules.near(
	pieces: Pieces,
	step: number,
	id: string,
	X: number,
	Z: number,
	size: number,
	except: string?
): (number?, number?)
	local cell = Config.CELL
	local edge = Config.STEPS[step].edge
	local far = math.sqrt(X * X + Z * Z)
	if far > edge then -- a finger beyond the fence means the fence
		X, Z = X / far * edge, Z / far * edge
	end
	local bestX, bestZ, best = nil, nil, math.huge
	local fromX, fromZ = math.round(X / cell), math.round(Z / cell)
	for ring = 0, Config.REACH do
		if best < ((ring - 1) * cell) ^ 2 then
			break -- nothing nearer can come
		end
		for i = fromX - ring, fromX + ring do
			local whole = math.abs(i - fromX) == ring
			for j = fromZ - ring, fromZ + ring, if whole then 1 else 2 * ring do
				local x, z = i * cell, j * cell
				local off = (x - X) ^ 2 + (z - Z) ^ 2
				if off < best and (Rules.fits(pieces, step, id, x, z, size, except)) then
					bestX, bestZ, best = x, z, off
				end
			end
		end
	end
	return bestX, bestZ
end

function Rules.count(pieces: Pieces): number
	local count = 0
	for _ in pieces do
		count += 1
	end
	return count
end

-- ─── Prices ──────────────────────────────────────────────────────────────────────────

-- The stuffs she has most of are taken, so nobody has to choose, and what is rare stays.
function Rules.cost(
	step: number,
	stuffs: { [string]: number }
): { stars: number, stuffs: { [string]: number } }?
	local row = Config.STEPS[step]
	if not row then
		return nil
	end
	local order = {}
	for id, n in stuffs do
		if n >= row.n then
			table.insert(order, id)
		end
	end
	if #order < row.kinds then
		return nil
	end
	table.sort(order, function(a, b)
		return if stuffs[a] ~= stuffs[b] then stuffs[a] > stuffs[b] else a < b
	end)
	local take = {}
	for index = 1, row.kinds do
		take[order[index]] = row.n
	end
	return { stars = row.stars, stuffs = take }
end

function Rules.price(id: string): (number?, string?, number?)
	local row = Decor.ById[id]
	if not row or row.hearts == 0 or not Lands.ById[row.world] then
		return nil, nil, nil
	end
	return row.hearts * Config.TOY.stars, Lands.ById[row.world].stuff, row.hearts * Config.TOY.stuff
end

return Rules
