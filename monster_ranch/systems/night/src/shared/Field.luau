--[[
	Field: a ranch as the field of a night: where the bell stands, where the gates are, what of all that stands there plays, and what the giant
	lends. Pure; x and z are studs in the frame of the ranch (home Rules.frame), +z is its gate.

	  Field.bell(pieces) -> x, z                  the free place nearest to the middle: build there and the bell steps aside
	  Field.gates(count) -> { { x, z } }          two of them never opposite each other, so that both are in the picture
	  Field.new({ pieces, plan, act = (recipe) -> act }, pause?) -> field
	      field = { bell, gates, yard, places = { [id] = { x, z } }, acts = { [id] = act }, things = { [id] = { natural, size, cap } },
	                lent = { [id] = { recipe, x, z } } }          id = the slot of a piece, or l1, l2 .. for what is lent
	  Field.table(field, play, user, saved)       sets the table: as last time ({ [slot] = size }), the rest where many come by
	  Field.keep(field, book) -> { [slot] = size }       what to remember of it

	One thing of each way stays asleep when the table is set: that is what a guest can do with her lantern (a stranger wakes only what sleeps),
	and where the owner puts the light she has left. With three to a way there was nothing for a guest until night 5 (labs/night/guest).

	The giant lends: on each way at least NEAR things have an act. Whoever has just moved in has a mill and a daisy, and a night all the same.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Home = ReplicatedStorage.Systems.Home
local HomeConfig = require(Home.Config)
local Things = require(Home.Things)
local Big = require(ReplicatedStorage.Content.Big)
local Yard = require(script.Parent.Yard)

local Field = {}

local AROUND = 58 -- studs from the middle to a gate
local TURNS = { 0, 90, -90, 180, 135, -45 } -- of the gates, in degrees from the front one
local BELL = 4 -- studs of free ground around it
local ASIDE, BESIDE = 12.5, 7 -- so near to a way a thing plays; so far beside it stands what is lent
local MOST, NEAR = 24, 4
local SPOTS = { 0.62, 0.42, 0.24, 0.52, 0.32, 0.74, 0.84 } -- of the way still to go
-- What the giant has under his belly. The first two are those of the first night.
local LENDS = {
	"toon_slide",
	"toon_bouncer",
	"toon_fountain",
	"toon_gong",
	"toon_cannon",
	"toon_piano",
	"toon_snail",
	"toon_tree",
	"toon_sign",
	"toon_bowl",
	"toon_box",
	"foil_mirror",
}

local function apart(x: number, z: number, a: number, b: number): number
	return math.sqrt((x - a) ^ 2 + (z - b) ^ 2)
end

-- What stands on the ground, with the room it takes.
local function ground(pieces: any): { any }
	local list = {}
	for slot, piece in pieces do
		local thing = not piece.on and Things.get(piece.recipe)
		if thing then
			table.insert(list, {
				slot = slot,
				piece = piece,
				thing = thing,
				x = piece.x,
				z = piece.z,
				size = piece.size,
				wide = Things.wide(thing, piece.size) * 2,
			})
		end
	end
	table.sort(list, function(a, b)
		return a.slot < b.slot
	end)
	local nest, town = HomeConfig.NEST, HomeConfig.TOWN
	table.insert(list, { x = nest.x, z = nest.z, size = 2, wide = nest.r * 2 })
	table.insert(list, { x = town.x, z = town.z, size = 1, wide = town.r * 2 })
	return list
end

local function free(list: { any }, x: number, z: number, room: number): boolean
	for _, one in list do
		if apart(x, z, one.x, one.z) < one.wide / 2 + room then
			return false
		end
	end
	return true
end

local function bell(list: { any }): (number, number)
	local bestX, bestZ, best = 0, 0, math.huge
	for x = -24, 24, 2 do
		for z = -24, 24, 2 do
			local far = x * x + z * z
			if far < best and free(list, x, z, BELL) then
				bestX, bestZ, best = x, z, far
			end
		end
	end
	return bestX, bestZ
end

function Field.bell(pieces: any): (number, number)
	return bell(ground(pieces))
end

function Field.gates(count: number): { any }
	local list = {}
	for index = 1, count do
		local turn = math.rad(TURNS[index])
		list[index] = { x = math.sin(turn) * AROUND, z = math.cos(turn) * AROUND }
	end
	return list
end

-- The way it stands nearest to, and how far off.
local function beside(yard: any, x: number, z: number): (number, number)
	local best, far = 1, math.huge
	for index, way in yard do
		local _, off = Yard.near(way.small, x, z)
		if off < far then
			best, far = index, off
		end
	end
	return best, far
end

function Field.new(options: any, pause: (() -> ())?): any
	local list = ground(options.pieces)
	local x, z = bell(list)
	local gates = Field.gates(options.plan.ways)
	local yard = Yard.new({ bell = { x = x, z = z }, gates = gates, things = list }, pause)
	local field: any = {
		bell = { x = x, z = z },
		gates = gates,
		yard = yard,
		places = {},
		acts = {},
		things = {},
		lent = {},
	}

	local able, count = {}, {}
	for _, one in list do
		local act = one.thing and one.thing.kind ~= "work" and options.act(one.piece.recipe)
		if act and act ~= "plain" then
			local way, off = beside(yard, one.x, one.z)
			if off < ASIDE then
				table.insert(able, { one = one, act = act, way = way, off = off })
			end
		end
	end
	-- Those nearest to a way; of the same act the second one is as good as further off: variety wins.
	local seen = {}
	table.sort(able, function(a, b)
		return if a.off ~= b.off then a.off < b.off else a.one.slot < b.one.slot
	end)
	for _, row in able do
		seen[row.act] = (seen[row.act] or -1) + 1
		row.rank = row.off + 6 * seen[row.act]
	end
	table.sort(able, function(a, b)
		return if a.rank ~= b.rank then a.rank < b.rank else a.one.slot < b.one.slot
	end)
	for index = 1, math.min(MOST, #able) do
		local row = able[index]
		local one = row.one
		field.places[one.slot] = { x = one.x, z = one.z }
		field.acts[one.slot] = row.act
		field.things[one.slot] = { natural = one.thing.natural, size = one.size, cap = one.thing.cap }
		count[row.way] = (count[row.way] or 0) + 1
	end

	local has, n = {}, 0
	for _, act in field.acts do
		has[act] = true
	end
	local lends = {}
	for _, fresh in { true, false } do -- first what the ranch has not
		for _, recipe in LENDS do
			if (has[options.act(recipe)] == nil) == fresh then
				table.insert(lends, recipe)
			end
		end
	end
	for index, way in yard do
		for _, share in SPOTS do
			if (count[index] or 0) >= NEAR then
				break
			end
			local wx, wz, dx, dz = Yard.at(way.small, way.small.long * share)
			for _, side in { BESIDE, -BESIDE, BESIDE + 5, -BESIDE - 5 } do
				local lx, lz = math.round(wx + dz * side), math.round(wz - dx * side)
				if free(list, lx, lz, 4) and apart(lx, lz, x, z) > BELL + 5 then
					n += 1
					local id, recipe = "l" .. n, lends[(n - 1) % #lends + 1]
					local thing = assert(Things.get(recipe), recipe)
					field.lent[id] = { recipe = recipe, x = lx, z = lz }
					field.places[id] = { x = lx, z = lz }
					field.acts[id] = options.act(recipe)
					field.things[id] = { natural = thing.natural, size = thing.natural, cap = thing.cap }
					table.insert(list, { x = lx, z = lz, size = 1, wide = 8 })
					count[index] = (count[index] or 0) + 1
					break
				end
			end
		end
	end
	return field
end

function Field.table(field: any, play: any, user: any, saved: { [string]: number })
	local book = play.book
	local slots = {}
	for slot in saved do
		table.insert(slots, slot)
	end
	table.sort(slots)
	for _, slot in slots do
		if book.things[slot] then
			play:Draw(user, "me", slot, saved[slot])
		end
	end
	-- The rest: over all ways in turn, in the middle of each first, a house and two horses and so on.
	local rows, taken = {}, {}
	for id, place in field.places do
		local way = beside(field.yard, place.x, place.z)
		local one = field.yard[way].small
		local d = Yard.near(one, place.x, place.z)
		rows[way] = rows[way] or {}
		table.insert(rows[way], { id = id, off = math.abs(d / one.long - 0.5) })
	end
	for _, row in rows do
		table.sort(row, function(a, b)
			return if a.off ~= b.off then a.off < b.off else a.id < b.id
		end)
	end
	local wants, turn = { 2, 1, 1, 2, 1, 1, 1, 1, 1 }, 0
	for step = 1, 40 do
		local want = wants[turn % #wants + 1]
		if book.hands[user] < 1 then
			return
		end
		local row = rows[(step - 1) % #field.yard + 1] or {}
		local asleep = 0
		for _, one in row do
			local thing = book.things[one.id]
			asleep += if thing.lights + thing.coming == 0 then 1 else 0
		end
		for _, one in if asleep > 1 then row else {} do
			local thing = book.things[one.id]
			if not taken[one.id] and thing.lights == 0 and thing.coming == 0 then
				taken[one.id] = true
				if book.hands[user] < Big.cost(want) then
					want = 1
				end
				play:Draw(user, "me", one.id, math.max(1, math.min(want, thing.cap)))
				turn += 1
				break
			end
		end
	end
end

function Field.keep(field: any, book: any): { [string]: number }
	local list = {}
	for id, thing in book.things do
		if not field.lent[id] and thing.lights + thing.coming > 0 then
			list[id] = Big.sizeOf(thing.lights + thing.coming)
		end
	end
	return list
end

return Field
