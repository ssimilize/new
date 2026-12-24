--!strict
--[[
	Rules: where the leaf is on her back. Pure and by the clock, so phone and server mean the same place.

	  row = { from = unix it began, slips = n, level = the size at which it sits on her }

		Rules.at(row, now) -> 0 (between the ears) .. 1 (the tail)
		Rules.dry(at) -> boolean                 on her head: there it stays dry when she sinks
		Rules.kind(row, now) -> boolean          was it dry a little while ago, or will it be in a moment? The thumb may be late
		Rules.water(floor) -> { x, z } | nil     the nearest water around a place; floor(x, z) -> studs
]]

local Config = require(script.Parent.Config)

export type Row = { from: number, slips: number, level: number }

local Rules = {}

function Rules.round(slips: number): number
	return Config.ROUND + Config.SLOWER * slips
end

function Rules.at(row: Row, now: number): number
	if row.slips >= Config.CERTAIN then
		return 0
	end
	-- It begins at the tail, rests a little at both ends and hurries in between.
	local share = (now - row.from) / Rules.round(row.slips) % 1
	return math.clamp(0.5 + 0.72 * math.cos(share * 2 * math.pi), 0, 1)
end

function Rules.dry(at: number): boolean
	return at <= Config.HEAD
end

function Rules.kind(row: Row, now: number): boolean
	return Rules.dry(Rules.at(row, now))
		or Rules.dry(Rules.at(row, now - Config.KIND))
		or Rules.dry(Rules.at(row, now + Config.KIND))
end

function Rules.water(x: number, z: number, floor: (number, number) -> number): (number?, number?)
	for far = 30, Config.LOOK, 30 do
		local best, bx, bz = Config.WET, nil, nil
		for step = 0, 15 do
			local a = step / 16 * 2 * math.pi
			local px, pz = x + far * math.sin(a), z + far * math.cos(a)
			local low = floor(px, pz)
			if low < best then
				best, bx, bz = low, px, pz
			end
		end
		if bx then
			return bx, bz
		end
	end
	return nil, nil
end

return Rules
