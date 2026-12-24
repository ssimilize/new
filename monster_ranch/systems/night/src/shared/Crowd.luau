--[[
	Crowd: where everybody is, in twelve bytes each, for Net:Stream.

	  Crowd.write(user, play) -> buffer | nil                        nil: nobody there
	  Crowd.read(data) -> { { user, who, x, z, size, held, slow, out, sheet, sucks, sack } }        x, z in the frame of the ranch
]]

local Crowd = { ROW = 12 }

local HELD, SLOW, OUT, SHEET, SUCKS = 4, 8, 16, 32, 64

function Crowd.write(user: number, play: any): buffer?
	local list = {}
	for who in play.crowd do
		table.insert(list, who)
	end
	if #list == 0 then
		return nil
	end
	table.sort(list)
	local data = buffer.create(#list * Crowd.ROW)
	for index, who in list do
		local at, one = (index - 1) * Crowd.ROW, play.crowd[who]
		-- A user id needs more than 32 bits; the lower ones are enough to tell eight ranches apart.
		buffer.writeu32(data, at, user % 4294967296)
		buffer.writeu16(data, at + 4, who % 65536)
		buffer.writei16(data, at + 6, math.clamp(math.round(one.x * 64), -32768, 32767))
		buffer.writei16(data, at + 8, math.clamp(math.round(one.z * 64), -32768, 32767))
		local state = one.size
		state += if one.hold > play.t then HELD else 0
		state += if one.slow > play.t then SLOW else 0
		state += if one.out then OUT else 0
		state += if one.sheet then SHEET else 0
		state += if one.thing then SUCKS else 0
		buffer.writeu8(data, at + 10, state)
		buffer.writeu8(data, at + 11, math.min(play.book.sacks[who] or 0, 255))
	end
	return data
end

function Crowd.read(data: buffer, from: number?): { any }
	local list = {}
	for at = from or 0, buffer.len(data) - Crowd.ROW, Crowd.ROW do
		local state = buffer.readu8(data, at + 10)
		table.insert(list, {
			user = buffer.readu32(data, at),
			who = buffer.readu16(data, at + 4),
			x = buffer.readi16(data, at + 6) / 64,
			z = buffer.readi16(data, at + 8) / 64,
			size = state % 4,
			held = bit32.band(state, HELD) > 0,
			slow = bit32.band(state, SLOW) > 0,
			out = bit32.band(state, OUT) > 0,
			sheet = bit32.band(state, SHEET) > 0,
			sucks = bit32.band(state, SUCKS) > 0,
			sack = buffer.readu8(data, at + 11),
		})
	end
	return list
end

return Crowd
