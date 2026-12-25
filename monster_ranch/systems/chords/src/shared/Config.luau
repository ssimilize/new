--!strict
--[[
	Chords: when each way opens. friends = so many friends of her own; pool = or so many lights; late = so many hours of play, then it comes anyway (WAYS.md 5: two
	hours after the table). A cap of content/Firsts that hangs over it opens it at once.
]]
return {
	OPEN = {
		yawn = { friends = 52, late = 19 },
		braggart = { friends = 16, late = 7 },
		earedCloud = { friends = 70, late = 30, pool = 8 },
		twinEgg = { friends = 16, late = 7 },
		missingNote = { friends = 19, late = 8 },
		exchange = { friends = 61, late = 22 },
	} :: { [string]: { friends: number, late: number, pool: number? } },
	NEAR = 450, -- studs: whoever is so near to its place lets it begin
	HIDDEN = 60, -- nobody stands so near when it does
	GONE = 600, -- nobody is so near any more ..
	WAITS = 90, -- .. for so many seconds: it is put away
	LIFE = 1500,
	RESTS = 5, -- so often it is asked whether a rest is over
}
