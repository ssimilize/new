--!strict
--[[
	Band, the rules, pure. Seats are { [part] = { user, name, line, kg } }.

		Rules.place(seats, user, line, wish?) -> part, leaves?      where she sits; `leaves` = the part whose pet makes room
		Rules.isWay(text)   Rules.pack({ { e, hit } }) -> text   Rules.unpack(text) -> { { e, hit } }
		Rules.judge(beat) -> 3 | 2 | 1        how close to the beat a tap was: on it, near, anywhere
		Rules.sound(line, part) -> name       what she plays there, for the interface
]]

local Config = require(script.Parent.Config)

export type Seat = { user: number, name: string, line: string, kg: number }
export type Seats = { [string]: Seat }
export type Step = { e: number, hit: boolean }

local Rules = {}

-- Everybody on the server has room: when the stage is full, whoever has the most pets on it gives one place.
-- Nobody loses their only one, and nobody can take a place from somebody by wishing for it.
function Rules.place(seats: Seats, user: number, line: string, wish: string?): (string?, string?)
	for part, seat in seats do
		if seat.user == user and seat.line == line then
			-- Already here: she moves, or changes places with another pet of mine.
			if not wish or wish == part or (seats[wish] and seats[wish].user ~= user) then
				return part, nil
			end
			return wish, nil
		end
	end
	if wish and (not seats[wish] or seats[wish].user == user) then
		return wish, nil
	end
	local best = Config.LINES[line].part
	if not seats[best] then
		return best, nil
	end
	local count: { [number]: number } = {}
	for _, part in Config.PARTS do
		local seat = seats[part]
		if not seat then
			return part, nil
		end
		count[seat.user] = (count[seat.user] or 0) + 1
	end
	local have = count[user] or 0
	local most, leaves = if have > 0 then have + 1 else 1, nil -- who gives keeps at least as many as I then have
	for index = #Config.PARTS, 1, -1 do
		local part = Config.PARTS[index]
		local seat = seats[part]
		if seat.user ~= user and count[seat.user] > most then
			most, leaves = count[seat.user], part
		end
	end
	return leaves, leaves
end

function Rules.isWay(way: any): boolean
	return type(way) == "string"
		and #way == Config.BEATS * 2
		and string.match(way, "^[0-9a][01]") ~= nil
		and string.gsub(way, "[0-9a][01]", "") == ""
end

function Rules.pack(steps: { Step }): string
	local out = {}
	for index = 1, Config.BEATS do
		local step = steps[index] or { e = Config.CALM, hit = false }
		out[index] = string.format("%x%d", math.clamp(step.e // 1, 0, Config.WILD), if step.hit then 1 else 0)
	end
	return table.concat(out)
end

function Rules.unpack(way: string): { Step }
	local out = {}
	for index = 1, #way, 2 do
		table.insert(out, {
			e = tonumber(string.sub(way, index, index), 16) or Config.CALM,
			hit = string.sub(way, index + 1, index + 1) == "1",
		})
	end
	return out
end

function Rules.judge(beat: number): number
	local off = math.abs(beat - math.round(beat))
	return if off <= Config.PERFECT then 3 elseif off <= Config.GOOD then 2 else 1
end

function Rules.sound(line: string, part: string): string
	local row = Config.LINES[line]
	local drums = part == "drum" or part == "shake"
	return Config.NAMES[if drums then row.hit else row.play]
end

return Rules
