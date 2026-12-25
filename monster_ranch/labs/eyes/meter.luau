--[[
	Meter: what grows while somebody plays (game.luau), after a full round of the collector.

		Meter.step(roots) -> { heap, raw, tree, heard, held }     at every picture: MB that live, MB before the collector went round,
		                                                          instances in the tree, connections on them, MB of meshes and pictures
		Meter.owners(roots) -> { [who] = { mb, tables, instances, gone } }     everything that can be reached, by who was asked first

	What only a function holds (upvalues) cannot be reached from outside: heap minus the sum of the owners is that, and Lune's own.
]]

local RobloxMock = require("../../scripts/runtime/RobloxMock")
local records = RobloxMock.records

local Meter = {}

local function collected(): number -- as scripts/heap.luau: Lune cannot collect, so garbage is made until a probe is gone
	local least = math.huge
	for _ = 1, 2 do
		local probe = setmetatable({}, { __mode = "k" })
		probe[{}] = true
		while next(probe) ~= nil do
			local _garbage = table.create(1000, 0)
			least = math.min(least, gcinfo())
		end
	end
	return least / 1024
end

local function each(rec: any, fn: (any) -> ())
	fn(rec)
	for _, child in rec.children do
		each(records[child], fn)
	end
end

function Meter.step(world: any): { [string]: number }
	local raw = gcinfo() / 1024
	local tree, heard, held, seen = 0, 0, 0, {}
	local function add(value: any)
		if type(value) == "buffer" and not seen[value] then
			seen[value] = true
			held += buffer.len(value) / 1048576
		elseif type(value) == "table" and not seen[value] and not records[value] then
			seen[value] = true
			for _, inner in next, value do
				if type(inner) == "buffer" then
					add(inner)
				elseif type(inner) == "table" and not records[inner] then -- a record of an instance: only what it carries
					add(if rawget(inner, "class") then rawget(inner, "extra") else inner)
				end
			end
		end
	end
	each(records[world.game], function(rec)
		tree += 1
		for _, signals in { rec.signals, rec.propSignals } do
			for _, signal in signals do
				heard += #signal._conns
			end
		end
		add(rec.extra)
	end)
	return {
		heap = collected(),
		raw = raw,
		tree = tree,
		heard = heard,
		held = held,
		timers = #world.sched.timers,
	}
end

function Meter.owners(roots: { { any } }): { [string]: { [string]: number } }
	local seen: { [any]: boolean } = {}
	local out: { [string]: { [string]: number } } = {}
	for _, root in roots do -- all of them first: nobody counts what has an owner of its own
		if type(root[2]) == "table" then
			seen[root[2]] = true
		end
	end
	for _, root in roots do
		local row = out[root[1]] or { mb = 0, tables = 0, instances = 0, gone = 0 }
		out[root[1]] = row
		local stack: { any }, bytes = if type(root[2]) == "table" then { root[2] } else {}, 0
		while #stack > 0 do
			local value = table.remove(stack) :: any
			local rec = records[value]
			if rec then
				row.instances += 1
				row.gone += if rec.destroyed then 1 else 0
				value = rec
			end
			row.tables += 1
			local count = 0
			for key, inner in next, value do
				count += 1
				for _, one in { key, inner } :: { any } do
					local kind = type(one)
					if kind == "table" and not seen[one] then
						seen[one] = true
						table.insert(stack, one)
					elseif kind == "buffer" and not seen[one] then
						seen[one] = true
						bytes += buffer.len(one)
					elseif kind == "string" and #one > 200 and not seen[one] then
						seen[one] = true
						bytes += #one
					elseif kind == "userdata" then
						bytes += 48
					end
				end
			end
			bytes += 56 + (if #value == count then 16 else 40) * count
		end
		row.mb += bytes / 1048576
	end
	return out
end

return Meter
