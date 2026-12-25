--!strict
--[[
	Ring: the music of a fight, made of the song of the land it happens in. One bar is one beat of the ring: 2.4 s while the foe
	can still be a hill, 2.2 a house, 2 a horse, 1.8 a kitten. Every bar line is a clash. Pure, like Music.luau; Band.luau plays it
	as a guest and turns the clock (Beat:Steer), so that whatever dances on Stage.OnBeat fights in time as well.

	What a bar does:
	  the clash        a low blow and the crash; then the band steps back for a quarter of the bar: there the foe changes and growls
	  the middle       theme and hook of the land in turn, a drum for the size of the foe: a hill beats two toms, a horse gallops
	  the last half    a roll, a chord that climbs to the fifth of the next one, a rising wind; the tune holds its breath;
	  second           a sixteenth of silence, and the next clash falls into it. The wind and the brass only when it is hot, and in
	                   every fourth bar: a lift that is always there lifts nothing

	Each fight is another take: it begins with a phrase and not in the middle of one; the ninth is the first again: TAKES.

		local player = Ring.new(reader, "toon")     reader: Music.new(songs), for itself alone
		player:Set({ beat = 2.4, size = 3, heat = 0..1 })   heat: stars on both sides, more parts and a second voice
		player:Begin(step, fight)              the first bar is the next one; fight 0, 1, 2, ...: which take
		player:Power()                         the next bar shines: an arpeggio through three octaves
		player:Over("won" | "lost", step)      from this sixteenth on two bars that come home, then `Done`
		player:Hold(step)                      it sits in your hands: the quiet page of the land on a music box
		player:Step(step) -> notes             as Music.Step
]]

local Music = require(script.Parent.Music)

local STEPS = Music.STEPS
local LIFT = 0.5 -- seconds before the clash
local QUIET = 5 -- sixteenths after it in which the small parts wait

-- A drum of its own for each size: { instrument, pattern, pitch?, gain }
local FEET: { { any } } = {
	{ "block", "..x.x.xx..x.x.x.", 0.5 }, -- tiptoe
	{ "clop", "x..xx..xx..xx...", 0.62 }, -- a gallop
	{ "tom", "x.....x...x.....", 0.8 }, -- a stamp
	{ "tom", "X.......X.......", 1 }, -- two for a mountain
}

-- How a fight begins: { take (Music.luau: an even one from 2 on is played by another instrument), first bar }. Theme from 0 and from its
-- middle at 4, hook from 8 and 12; take 3 has them the other way round, with a second voice.
local TAKES = { { 0, 0 }, { 0, 8 }, { 2, 0 }, { 0, 4 }, { 2, 8 }, { 3, 4 }, { 2, 4 }, { 0, 12 } }

local Ring = {}
Ring.__index = Ring

function Ring.new(reader: any, id: string): any
	reader:World(id)
	reader:Section("climb", 0)
	return setmetatable({
		_reader = reader,
		_beat = 2.4,
		_size = 3,
		_heat = 0,
		_power = false,
		_mode = "fight",
		_first = 0,
		Id = id,
		Done = false,
	}, Ring)
end

function Ring.Set(self: any, what: { beat: number?, size: number?, heat: number? })
	self._beat = what.beat or self._beat
	self._size = math.clamp(what.size or self._size, 0, 3)
	self._heat = math.clamp(what.heat or self._heat, 0, 1)
end

function Ring.Begin(self: any, step: number, fight: number)
	local reader = self._reader
	reader:Begin(math.ceil(step / STEPS) * STEPS)
	local take = TAKES[fight % #TAKES + 1]
	reader:Take(take[1])
	reader:Skip(take[2])
end

function Ring.Power(self: any)
	self._power = true
end

function Ring.Over(self: any, how: string, step: number)
	self._mode, self._first = how, step // STEPS
	self._reader:Section("land", step)
	self._reader:Skip(2) -- its last two bars: "F G | C"
end

function Ring.Hold(self: any, step: number)
	self._mode, self._first = "hold", step // STEPS
	self._reader:Section("home", step)
end

function Ring.Near(self: any): number
	return self._reader:Near()
end
function Ring.Catch(self: any): string
	return self._reader:Catch()
end
function Ring.Chord(self: any, step: number): { number }?
	return self._reader:Chord(step)
end

function Ring.Step(self: any, step: number): { any }
	local reader, mode = self._reader, self._mode
	local place, bar = step % STEPS, step // STEPS - self._first
	if mode == "won" or mode == "lost" then
		reader:Energy(if mode == "won" then 0.75 else 0.25)
		local notes = reader:Step(step)
		if bar >= 2 then
			self.Done = true
			table.clear(notes)
		elseif mode == "won" and place == 0 and bar == 0 then
			table.insert(notes, { part = "crash", instrument = "crash", length = 1.2, gain = 0.6 })
		elseif mode == "lost" then
			for _, note in notes do
				note.gain *= 0.8
			end
		end
		return notes
	elseif mode == "hold" then
		reader:Energy(0.2)
		local notes = reader:Step(step)
		for index = #notes, 1, -1 do
			local note = notes[index]
			if note.part == "tune" then
				note.instrument = "musicbox"
			elseif note.part == "chop" or note.part == "under" then
				table.remove(notes, index)
			end
			note.gain *= 0.8
		end
		return notes
	end

	local heat, size = self._heat, self._size
	reader:Energy(0.6 + 0.34 * heat)
	local chord = reader:Chord(step)
	local notes = reader:Step(step)
	if not chord then
		return notes
	end
	local long = self._beat / STEPS -- seconds of a sixteenth
	local lift = place - (STEPS - math.min(LIFT / long, 8)) -- from 0 on in the last half second
	local calm = place > 0 and place < QUIET
	local out = 0
	for index = 1, #notes do
		local note = notes[index]
		local part = note.part
		local keep = part ~= "fill" and part ~= "crash" and part ~= "extra"
		if lift >= 0 then
			keep = part == "pad" or part == "kick" and place % 4 == 0
		elseif calm then
			keep = part == "tune" or part == "bass" or part == "pad" or part == "kick" or part == "third"
			note.gain *= if part == "tune" then 0.6 else 0.8
		end
		if keep then
			out += 1
			notes[out] = note
			-- Nothing of the tune hangs over into the breath before the clash.
			note.length = math.min(note.length, (STEPS - place - 1) * Music.STEP)
			if part == "pad" then -- one layer: at the clash the old chord and the new one sound at once, and the blow needs room
				note.thin = true
				note.gain *= 1.2
			end
		end
	end
	for index = #notes, out + 1, -1 do
		notes[index] = nil
	end
	local function add(
		part: string,
		instrument: string,
		midi: number?,
		length: number,
		gain: number,
		late: number?
	)
		table.insert(notes, {
			part = part,
			instrument = instrument,
			midi = midi,
			length = length,
			gain = gain,
			late = late,
		})
	end

	if place == 0 and bar + self._first > 0 then
		add("crash", "crash", nil, 1, 0.26 + 0.2 * heat)
		add("kick", "deep", Music.degree(chord, "1", 28), Music.STEP * 5, 0.5 + 0.1 * size)
		for _ = 1, 2 do -- the blow comes first when voices are short
			table.insert(notes, 1, table.remove(notes) :: any)
		end
	end
	local feet = FEET[size + 1]
	local hit = string.sub(feet[2], place + 1, place + 1)
	if hit ~= "." and lift < 0 then
		add("foot", feet[1], nil, Music.STEP * 2, 0.5 * feet[3] * (if hit == "X" then 1.2 else 1))
	end

	if lift >= 0 and place < STEPS - 1 then
		local share = math.min(1, lift * long / LIFT + 0.25)
		local grand = heat >= 0.6 or bar % 4 == 3
		add("roll", "roll", nil, Music.STEP, 0.4 + 0.5 * share)
		add("roll", "roll", nil, Music.STEP, 0.3 + 0.45 * share, long / 2)
		-- The fifth of the bar that comes, and over it a ladder: the clash falls home.
		local coming = reader:Chord((step // STEPS + 1) * STEPS) or chord
		local fifth = (coming[1] + 7) % 12
		local rung = ({ 0, 4, 7, 10, 12, 14, 17, 19 })[math.clamp(math.floor(lift) + 1, 1, 8)]
		local top = 60 + (fifth - 60) % 12 + rung
		if grand then
			add("lift", "brass", top, Music.STEP * 1.2, 0.2 + 0.2 * share)
		end
		if grand or place >= STEPS - 4 then
			add("lift", "xylo", top + 12, Music.STEP, 0.16 + 0.2 * share)
		end
		if place % 2 == 1 then
			add("bass", reader:Band("bass"), 40 + (fifth - 40) % 12, Music.STEP * 1.5, 0.5 + 0.2 * share)
		end
		if lift < 1 and grand then
			add("lift", "rise", nil, Music.STEP * 5, 0.5)
		end
	end
	if self._power then
		if place == STEPS - 1 then
			self._power = self._shines ~= true -- it begins with a whole bar
			self._shines = self._power
		elseif self._shines and lift < 0 and place % 2 == 0 then
			add(
				"arp",
				"glock",
				Music.degree(chord, ({ "1", "3", "5", "8" })[place // 2 % 4 + 1], 72) + (place // 8) * 12,
				0.3,
				0.3
			)
		end
	end
	return notes
end

return Ring
