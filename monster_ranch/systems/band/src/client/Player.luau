--[[
	Player: the guest of Stage.Band (Band:Guest). It reads the same songs, but only the parts whose place is taken are
	heard, each as its pet sounds.

		local player = Player.new(Stage.Band:Another(), { song, seats = { [part] = { line } }, way? })
		player.E = 0 to 10          how wild; a recording (`way`) sets it by itself
		player:Seats(seats)  player:Song(id)
		player:Due(place) -> { { part, gain, hit } }     what sounds until this sixteenth, for the eye
		player.Gone                 a big moment sent it away
]]

local shared = game:GetService("ReplicatedStorage").Systems.Band
local Config = require(shared.Config)
local Rules = require(shared.Rules)

local BAR = 16
local FULL, WILD = 0.88, 1 -- energy of the song: every part plays, and the tune in three voices

local Player = {}
Player.__index = Player

function Player.new(music: any, source: any)
	local self = setmetatable({
		E = Config.CALM,
		Gone = false,
		_music = music,
		_seats = source.seats,
		_way = if source.way then Rules.unpack(source.way) else nil,
		_start = nil :: number?,
		_seen = {},
	}, Player)
	music:World(source.song)
	return self
end

function Player:Seats(seats: any)
	self._seats = seats
end

function Player:Song(id: string)
	self._music:World(id)
end

function Player:Near(): number
	return self._music:Near()
end

function Player:Catch(): string
	return self._music:Catch()
end

function Player:Chord(step: number): { number }?
	return self._music:Chord(step)
end

-- Where a recording is, in beats.
function Player:_led(step: number, out: { any })
	local way = self._way
	if not way or step % 4 ~= 0 then
		return
	end
	local row = way[(step - self._start) // 4 % #way + 1]
	self.E = row.e
	if row.hit then
		table.insert(out, { part = "crash", instrument = "crash", length = 0.4, gain = 0.5 })
		table.insert(self._seen, { step = step, part = "all", gain = 1, hit = true })
	end
end

function Player:Step(step: number): { any }
	local music, out = self._music, {}
	if not self._start or step < self._start then
		if step % BAR ~= 0 then
			return out -- it begins with a bar
		end
		self._start = step
		music:Energy(FULL)
		music:Begin(step)
	end
	self:_led(step, out)
	music:Energy(if self.E >= 9 then WILD else FULL)
	local loud = 0.42 + 0.068 * self.E
	for _, note in music:Step(step) do
		local part = Config.OF[note.part]
		local seat = part and self._seats[part]
		local voice = seat and Config.LINES[seat.line]
		if voice then
			local mine = table.clone(note)
			if note.part == "snare" or note.part == "hat" then
				mine.instrument = voice.hit
			elseif part ~= "drum" and part ~= "shake" then
				mine.instrument = voice.play
			end
			mine.gain = note.gain * loud
			table.insert(out, mine)
			if note.part ~= "third" and note.part ~= "octave" and #self._seen < 80 then
				table.insert(self._seen, { step = step, part = part, gain = note.gain, hit = false })
			end
		end
	end
	return out
end

function Player:Due(place: number): { any }
	local seen, out = self._seen, {}
	while seen[1] and (seen[1].step <= place or seen[1].step > place + BAR) do
		local row = table.remove(seen, 1)
		if row.step > place - 4 and row.step <= place then
			table.insert(out, row)
		end
	end
	return out
end

return Player
