--!strict
--[[
	Herd: how wild monsters travel, ten times a second, eight bytes each (little endian):
	    id u16, x i16, z i16 (sixteenths of a stud), heading u8 (256 = a full turn), size (2 bits, high) + act (6 bits) u8

		Herd.write(data, at, id, x, z, r, size, act)        Herd.read(data, at) -> id, x, z, r, size, act
		Herd.ACTS[code] = { name, moves?, own?, act?, mood?, again?, up? }        Herd.CODE[name] = code
		Herd.studs(id, size) -> how tall this one is: nobody is exactly as tall as the next

	An act says what a body does; the client knows how (client/Bodies). own = a move of the pet library or of its line,
	act = a word of Critters:Do; again = seconds after which it does it once more while the act goes on.
	The order of this list is the wire: new ones go to the end, 63 at most.
]]

local Big = require(game:GetService("ReplicatedStorage").Content.Big)

export type Act = {
	name: string,
	moves: boolean?,
	own: string?,
	act: string?,
	trick: number?,
	mood: string?,
	again: number?,
	up: boolean?, -- not on the ground
	look: string?, -- "player": at the nearest one, "other": at the nearest monster, "sky"
}

local ACTS: { Act } = {
	{ name = "stand" },
	{ name = "walk", moves = true },
	{ name = "run", moves = true, mood = "happy" },
	{ name = "creep", moves = true, mood = "proud" },
	{ name = "flee", moves = true, mood = "scared" },
	{ name = "graze", own = "nibble", again = 0 },
	{ name = "drink", own = "drink", again = 0.4 },
	{ name = "sleep", act = "sleep", mood = "sleepy" },
	{ name = "doze", act = "doze", mood = "sleepy" },
	{ name = "lie", act = "lie" },
	{ name = "sit", act = "sit" },
	{ name = "look", look = "player" },
	{ name = "tilt", own = "headTilt", again = 1.2, look = "player" },
	{ name = "scratch", own = "scratch", again = 0.5 },
	{ name = "shake", own = "shake", again = 1.5 },
	{ name = "stretch", own = "stretch", again = 2 },
	{ name = "yawn", own = "bigyawn", again = 3, mood = "sleepy" },
	{ name = "sneeze", act = "sneeze", again = 2 },
	{ name = "roll", act = "roll", again = 0.3, mood = "happy" },
	{ name = "hop", act = "hop", again = 0, mood = "happy" },
	{ name = "boing", own = "boing", again = 0, mood = "excited" },
	{ name = "dance", act = "dance", mood = "happy" },
	{ name = "cheer", act = "cheer", again = 0.4, mood = "happy" },
	{ name = "happy", own = "happy", again = 0, mood = "happy" },
	{ name = "bow", own = "play", again = 0.5, mood = "excited", look = "player" },
	{ name = "boop", own = "boop", again = 1.5, mood = "happy", look = "other" },
	{ name = "call", own = "call", again = 1.6, mood = "proud" },
	{ name = "shiver", act = "shiver", again = 0.5 },
	{ name = "shy", own = "hideface", again = 1, look = "player" },
	{ name = "peek", act = "peek", again = 0.8, look = "player" },
	{ name = "proud", own = "strut", again = 0.8, mood = "proud" },
	{ name = "wave", act = "wave", again = 1, look = "player" },
	{ name = "scared", own = "scared", again = 4, mood = "scared", look = "player" },
	{ name = "tumble", act = "tumble", again = 2 },
	{ name = "tailspin", own = "tailspin", again = 0.4, mood = "happy" },
	{ name = "bump", act = "bump", again = 1.2 },
	{ name = "shove", act = "shove", again = 0.2, mood = "excited" },
	{ name = "awe", own = "awe", again = 1, look = "sky" },
	{ name = "wow", own = "wow", again = 2, look = "player" },
	{ name = "beg", own = "beg", again = 0.8, mood = "hungry", look = "player" },
	{ name = "curl", act = "curl" },
	{ name = "trick1", trick = 1, again = 1.5 },
	{ name = "trick2", trick = 2, again = 1.5 },
	{ name = "trick3", trick = 3, again = 1.5 },
	{ name = "spin", act = "trick", again = 0.5, mood = "happy" },
	{ name = "held" }, -- in a fight or in somebody's hands: that system moves it
	{ name = "giggle", own = "petted", again = 0.4, mood = "happy" },
	{ name = "eat", own = "eat", again = 0.4 },
	{ name = "surprised", own = "surprised", again = 5, look = "player" },
	{ name = "arrive", own = "shake", again = 9 }, -- out of a burrow: it grows into the picture
	-- Not on the ground (shared/Perches, client/Perch): how high is no matter of the wire.
	{ name = "hang", own = "shake", again = 7, mood = "sleepy", up = true }, -- head down from an eave, a big one over the roof
	{ name = "lamp", act = "sleep", mood = "sleepy", up = true }, -- in a lamp of the beanstalk
	{ name = "comet", moves = true, mood = "excited", up = true }, -- a falling star, down to the meadow or home again
	{ name = "float", act = "wave", again = 4, mood = "happy", up = true }, -- a balloon on a string
	{ name = "pocket", own = "wow", again = 5, up = true }, -- only its head looks out
	{ name = "tuck", act = "sleep", mood = "sleepy", up = true }, -- the same, asleep
	{ name = "scarf", moves = true, mood = "happy" }, -- in a row, each holding on to one long scarf
	{ name = "skim", moves = true, mood = "excited", up = true }, -- over the water in leaps
}

local CODE: { [string]: number } = {}
for code, act in ACTS do
	assert(CODE[act.name] == nil and code <= 63, "Herd: acts")
	CODE[act.name] = code
end

local Herd = { ACTS = ACTS, CODE = CODE, ROW = 8 }

local TURN = 2 * math.pi

function Herd.write(
	data: buffer,
	at: number,
	id: number,
	x: number,
	z: number,
	r: number,
	size: number,
	act: number
)
	buffer.writeu16(data, at, id)
	buffer.writei16(data, at + 2, math.clamp(math.floor(x * 16 + 0.5), -32768, 32767))
	buffer.writei16(data, at + 4, math.clamp(math.floor(z * 16 + 0.5), -32768, 32767))
	buffer.writeu8(data, at + 6, math.floor(r / TURN * 256 + 0.5) % 256)
	buffer.writeu8(data, at + 7, size * 64 + act)
end

function Herd.read(data: buffer, at: number): (number, number, number, number, number, number)
	local last = buffer.readu8(data, at + 7)
	return buffer.readu16(data, at),
		buffer.readi16(data, at + 2) / 16,
		buffer.readi16(data, at + 4) / 16,
		buffer.readu8(data, at + 6) / 256 * TURN,
		last // 64,
		last % 64
end

function Herd.studs(id: number, size: number): number
	return Big.SIZES[size + 1].studs * (0.88 + 0.24 * (id * 0.618034 % 1))
end

return Herd
