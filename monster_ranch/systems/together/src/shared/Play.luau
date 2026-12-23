--!strict
--[[
	Play: the rules of the two games for those who wait on the plaza.

	The tower of pets: everybody puts a pet on top of the last one. x = where she lands, in hundredths of half the width of
	the one below. It stands as long as the middle of all that is above a pet is over her.
	Bubble tag: whoever has the bubble gives it on by a touch; who has it when it pops gets the rain of hearts.
]]

local Config = require(script.Parent.Config)

export type Row = { user: number, name: string, line: string, kg: number, x: number }

local Play = {}

-- How tall a pet stands in the tower: a giant makes herself small for it.
function Play.size(kg: number): number
	return math.clamp(2.1 + 1.1 * math.log10(math.max(kg, 1)), 2.6, 6.4)
end

-- What she stands on is a little lower than her ears.
function Play.step(kg: number): number
	return 0.84 * Play.size(kg)
end

-- Where each one stands: { x, y } in studs from the middle of the pad.
function Play.places(rows: { Row }): { { x: number, y: number } }
	local out, x, y, half = {}, 0, 0, Config.TOWER_PAD / 2
	for index, row in rows do
		x += row.x / 100 * half
		out[index] = { x = x, y = y }
		y += Play.step(row.kg)
		half = Play.size(row.kg) / 2
	end
	return out
end

-- The one that is pushed off first, counted from below; nil = it stands.
function Play.falls(rows: { Row }): number?
	local at = Play.places(rows)
	local weight, moment, found = 0, 0, nil
	for index = #rows, 1, -1 do
		local mass = Play.size(rows[index].kg) ^ 2
		weight += mass
		moment += mass * at[index].x
		local below = if index > 1 then at[index - 1].x else 0
		local half = (if index > 1 then Play.size(rows[index - 1].kg) else Config.TOWER_PAD) / 2
		if math.abs(moment / weight - below) > half * Config.TOWER_HOLD then
			found = index
		end
	end
	return found
end

-- The nearest place to x where the tower stands; x itself when there is none.
function Play.kind(rows: { Row }, row: Row): number
	local try = table.clone(rows)
	for off = 0, 200, 5 do
		for _, side in { -1, 1 } do
			local x = row.x + side * off
			if math.abs(x) <= 100 then
				local new = table.clone(row)
				new.x = x
				try[#rows + 1] = new
				if not Play.falls(try) then
					return x
				end
			end
		end
	end
	return row.x
end

-- May `from` give the bubble to `to` now? tag = the state, now = the server's clock.
function Play.passes(tag: any, from: number, to: number, now: number): boolean
	return tag
		and tag.ends > now
		and tag.it == from
		and from ~= to
		and tag.players["u" .. to] ~= nil
		and now - tag.since >= (if tag.last == to then Config.TAG_BACK else Config.TAG_REST)
end

return Play
