--!strict
--[[
	Decor, the rules: what fits where, what it costs, who likes which food. The phone asks before it shows a
	piece, the server asks again before it writes one down.
]]

local replicated = game:GetService("ReplicatedStorage")
local Decor = require(replicated.Content.Decor)
local Foods = require(replicated.Content.Foods)
local Lines = require(replicated.Content.Lines)
local Worlds = require(replicated.Content.Worlds)
local Config = require(script.Parent.Config)

local Rules = {}

export type Spot = { id: string, x: number, z: number, turn: number }
export type Placed = { [string]: Spot }

local PLACE: { [string]: number } = {}
for index, world in Worlds.List do
	PLACE[world.id] = index
end

-- ─── Places ──────────────────────────────────────────────────────────────────────────

-- The frame of a piece in the frame of the plot.
function Rules.cframe(spot: Spot): CFrame
	return CFrame.new(spot.x * Config.CELL, 0, spot.z * Config.CELL)
		* CFrame.Angles(0, math.rad(45 * spot.turn), 0)
end

-- Something of the ranch stands there already, or the fence is in the way.
function Rules.blocked(id: string, x: number, z: number): boolean
	local size = Decor.ById[id].size
	local X, Z = x * Config.CELL, z * Config.CELL
	local edge = Config.EDGE - size * Config.SNUG
	if math.abs(X) > edge or math.abs(Z) > edge then
		return true
	end
	for _, circle in Config.ROUND do
		local room = circle[3] + size * Config.SNUG
		if (X - circle[1]) ^ 2 + (Z - circle[2]) ^ 2 < room * room then
			return true
		end
	end
	for _, box in Config.BOXES do
		local dx = math.max(box[1] - X, 0, X - box[2])
		local dz = math.max(box[3] - Z, 0, Z - box[4])
		if dx * dx + dz * dz < (size * Config.SNUG) ^ 2 then
			return true
		end
	end
	return false
end

-- The piece that is in the way, if any. `except`: a slot that is being moved.
function Rules.clash(placed: Placed, id: string, x: number, z: number, except: string?): string?
	local size = Decor.ById[id].size
	for slot, other in placed do
		local row = Decor.ById[other.id]
		if slot ~= except and row then
			local room = (size + row.size) * Config.SNUG
			if ((x - other.x) * Config.CELL) ^ 2 + ((z - other.z) * Config.CELL) ^ 2 < room * room then
				return slot
			end
		end
	end
	return nil
end

function Rules.fits(placed: Placed, id: string, x: number, z: number, except: string?): boolean
	return not Rules.blocked(id, x, z) and Rules.clash(placed, id, x, z, except) == nil
end

-- The nearest free cell to a point of the plot in studs; nil when there is none within reach.
function Rules.near(placed: Placed, id: string, X: number, Z: number, except: string?): (number?, number?)
	local bestX, bestZ, best = nil, nil, math.huge
	local fromX, fromZ = math.round(X / Config.CELL), math.round(Z / Config.CELL)
	for ring = 0, Config.REACH do
		if best < ((ring - 1) * Config.CELL) ^ 2 then
			break -- nothing nearer can come
		end
		for x = fromX - ring, fromX + ring do
			local whole = math.abs(x - fromX) == ring
			for z = fromZ - ring, fromZ + ring, if whole then 1 else 2 * ring do
				local far = (x * Config.CELL - X) ^ 2 + (z * Config.CELL - Z) ^ 2
				if far < best and Rules.fits(placed, id, x, z, except) then
					bestX, bestZ, best = x, z, far
				end
			end
		end
	end
	return bestX, bestZ
end

function Rules.count(placed: Placed, id: string?): number
	local count = 0
	for _, spot in placed do
		if id == nil or spot.id == id then
			count += 1
		end
	end
	return count
end

-- A name for the next piece that stands.
function Rules.slot(placed: Placed): string?
	for index = 1, Config.MOST do
		if not placed["s" .. index] then
			return "s" .. index
		end
	end
	return nil
end

-- What of an old save still can stand. Whatever cannot lies in the chest again: `owned` never changes here.
function Rules.tidy(placed: Placed, owned: { [string]: number }): Placed
	local out: Placed, used = {}, {} :: { [string]: number }
	for index = 1, Config.MOST do
		local slot = "s" .. index
		local spot = placed[slot]
		if spot and Decor.ById[spot.id] then
			local count = (used[spot.id] or 0) + 1
			if count <= (owned[spot.id] or 0) and Rules.fits(out, spot.id, spot.x, spot.z) then
				used[spot.id] = count
				out[slot] = spot
			end
		end
	end
	return out
end

-- ─── Hearts ──────────────────────────────────────────────────────────────────────────

-- What is left to spend: every heart a pet ever got counts, and she keeps it.
function Rules.hearts(pets: { [string]: any }, spent: number): number
	local sum = 0
	for _, pet in pets do
		sum += pet.hearts or 0
	end
	return math.max(0, sum - spent)
end

-- A piece can be had once its world is open.
function Rules.open(id: string, highest: number): boolean
	return (PLACE[Decor.ById[id].world] or math.huge) <= highest -- things of a season have no place in the sky
end

-- ─── Food ────────────────────────────────────────────────────────────────────────────

local ORDER: { [string]: number } = {}
for index, line in Lines.List do
	ORDER[line.id] = index
end

-- Every line loves one food for ever, the same for all players, so friends can tell each other. It grows two worlds
-- above her own at most.
function Rules.favourite(line: string): string
	local known = math.min(#Foods.List, 3 * (PLACE[Lines.ById[line].world] + 2))
	return Foods.List[(ORDER[line] * 11 + 5) % known + 1].id
end

function Rules.grows(food: string, highest: number): boolean
	return PLACE[Foods.ById[food].world] <= highest
end

export type Taste = "love" | "like" | "no"

function Rules.taste(line: string, food: string): Taste
	if Rules.favourite(line) == food then
		return "love"
	end
	local row = Foods.ById[food]
	-- What grows at home always tastes; of the rest everybody refuses about one in four.
	if row.world == Lines.ById[line].world then
		return "like"
	end
	return if (ORDER[line] * 5 + row.index * 7) % 4 == 0 then "no" else "like"
end

return Rules
