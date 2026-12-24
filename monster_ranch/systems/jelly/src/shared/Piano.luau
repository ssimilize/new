--!strict
--[[
	Piano: the seven keys inside the frog, played by a kitten with her whole body. Whatever she plays, he hums all day.

	  Piano.key(x) -> 1..7 | nil           which key lies there, x studs along the keyboard (its middle is 0); nil: a gap
	  Piano.x(key) -> studs                the middle of this key
	  Piano.new() -> run
	  Piano.press(run, key, beat)
	  Piano.done(run, beat) -> tune | nil  she has played eight, or four and then nothing for a bar: that is a tune
	  Piano.valid(tune) -> boolean         for the server
	  Piano.due(tune, was, beat) -> { key }        what he hums between these two beats; he begins again every ROUND beats

	A tune is a list of { key, half beats since the first one }.
]]

local Beat = require(script.Parent.Beat)

export type Tune = { { number } }
export type Run = { notes: Tune, first: number, last: number }

local Piano = {
	KEYS = 7,
	APART = 7,
	HALF = 2, -- half a key, and a little: a paw is broad
	LEAST = 4,
	MOST = 8,
	REST = 4, -- beats of nothing: she is through
	ROUND = 32,
	LONG = 48, -- half beats
	-- The song of the lagoon, until somebody plays another one.
	FIRST = { { 1, 0 }, { 3, 2 }, { 5, 4 }, { 4, 6 }, { 6, 8 }, { 5, 11 }, { 3, 12 }, { 1, 14 } } :: Tune,
}

function Piano.x(key: number): number
	return (key - 4) * Piano.APART - 1.75
end

function Piano.key(x: number): number?
	local key = math.floor((x + 1.75) / Piano.APART + 0.5) + 4
	return if key >= 1 and key <= Piano.KEYS and math.abs(x - Piano.x(key)) <= Piano.HALF then key else nil
end

function Piano.new(): Run
	return { notes = {}, first = 0, last = 0 }
end

function Piano.press(run: Run, key: number, beat: number)
	if #run.notes == 0 then
		run.first = beat
	end
	local at = math.floor((beat - run.first) * 2 + 0.5)
	local before = run.notes[#run.notes]
	if before and at <= before[2] then
		at = before[2] + 1
	end
	run.last = beat
	if at <= Piano.LONG then
		table.insert(run.notes, { key, at })
	end
end

function Piano.done(run: Run, beat: number): Tune?
	local notes = run.notes
	if #notes == 0 or #notes < Piano.MOST and beat - run.last < Piano.REST then
		return nil
	end
	run.notes = {}
	return if #notes >= Piano.LEAST then notes else nil
end

function Piano.valid(tune: any): boolean
	if type(tune) ~= "table" or #tune < Piano.LEAST or #tune > Piano.MOST then
		return false
	end
	local before = -1
	for index, note in tune do
		local key, at = note[1], note[2]
		if
			#note ~= 2
			or key % 1 ~= 0
			or at % 1 ~= 0
			or key < 1
			or key > Piano.KEYS
			or at <= before
			or at > Piano.LONG
			or index == 1 and at ~= 0
		then
			return false
		end
		before = at
	end
	return true
end

function Piano.due(tune: Tune, was: number, beat: number): { number }
	local keys = {}
	for _, note in tune do
		if Beat.passed(was, beat, Piano.ROUND, note[2] / 2) then
			table.insert(keys, note[1])
		end
	end
	return keys
end

return Piano
