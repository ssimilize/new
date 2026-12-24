--!strict
--[[
	Note: the missing note (way 8). A little stage with four cushions. Three of you sit down on three of them, everybody sings as high as he
	is small, and the fourth cushion hums, because it is empty. Three heights are a chord, and each chord is the name of a family, for
	everybody and for ever. Whoever is called answers from the land; it has to be fetched while the chord is kept.

		Note.CHORDS = { [line] = { size, size, size } }      by the cushions from the left
		Note.called({ size | false, .. }) -> line | nil
		Note.near(sizes, line) -> 0 .. 3                     how many of them are right already
		Note.pick(lights) -> { line }                        whom so many lights can call, the dearest last
		Note.pitch(size) -> times
		Note.cushion(row, n) -> x, z                         1 to 3 for you, 4 for the note that is missing

	A row of global.Chords.notes: [id] = { land, x, z, r, on = { hand | false, x3 }, phase = "waits" | "sings" | "answers" | "comes" | "sits",
		tries, line, key = the one that answers | false, tx, tz = where it was when it answered, at }
		hand = { key? = a friend who was set down, user? = somebody who rides, size }
]]
local Note = {
	WAY = "missingNote",
	LINES = { "batterfly", "prismite", "tinselkit" },
	CHORDS = {
		batterfly = { 1, 0, 1 },
		prismite = { 0, 2, 0 },
		tinselkit = { 1, 2, 0 },
	} :: { [string]: { number } },
	WIDE = 20, -- studs from the middle to a cushion
	SEAT = 9, -- so near to a cushion one sits on it
	ROOM = 26,
	STEADY = 1.2, -- seconds three have to sing the same until it counts as a try
	SHOWS = 6, -- tries: from then on the cushions show the heights
	FAR = { 70, 130 }, -- studs to whoever answers
	FETCH = 26, -- so near she has to come
	KEEPS = 5, -- seconds the chord may be broken until the voice falls silent
	SITS = 3,
	FOLLOWS = 40, -- seconds it walks behind her, then it asks again
}

local ANGLE = { -1.15, 0, 1.15, math.pi } -- from the front of the stage

function Note.called(sizes: { any }): string?
	for _, line in Note.LINES do
		local chord = Note.CHORDS[line]
		if sizes[1] == chord[1] and sizes[2] == chord[2] and sizes[3] == chord[3] then
			return line
		end
	end
	return nil
end

function Note.near(sizes: { any }, line: string): number
	local n = 0
	for i, size in Note.CHORDS[line] do
		n += if sizes[i] == size then 1 else 0
	end
	return n
end

local COST = { 0, 1, 3, 8 } -- lights, by size + 1
local PITCH = { 2, 1.5, 1, 0.667 }
function Note.pick(lights: number): { string }
	local list = {}
	for _, line in Note.LINES do
		local cost = 0
		for _, size in Note.CHORDS[line] do
			cost += COST[size + 1]
		end
		if cost <= lights then
			table.insert(list, line)
		end
	end
	return if #list > 0 then list else { Note.LINES[1] }
end

function Note.pitch(size: number): number
	return PITCH[size + 1]
end

function Note.cushion(row: { x: number, z: number, r: number }, n: number): (number, number)
	local a = row.r + ANGLE[n]
	return row.x - math.sin(a) * Note.WIDE, row.z - math.cos(a) * Note.WIDE
end

return Note
