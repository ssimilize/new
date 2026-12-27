--[[
	Places: where things stand on the glass. One table: whoever wants a control on the screen has its place here.
	Nearly nothing is there: the thumb has the ladder, the upper left corner the team, the rest is world.

	  at      the corner or edge of the screen (0 to 1)       off   points from there, inward
	  hides   which way it slides when it steps aside         stays for these reasons it does not step aside
	  friend  only for somebody who has a friend to ride
	  thumb   it changes sides for left-handed players
	  asks    somebody waits for an answer: with a pad its first button (`first`: this one) is chosen by itself (Answer.luau)
	  back    B and Backspace press the first of these that is there; twice: the first B only pulls it half out
	  keys    the letters on its buttons for who plays with a keyboard: [name of the button, "" = the place itself]
	  middle  in the middle of what the team and the map leave free
	  fight   where it stands in a fight instead
	  A place that is not built in this table: Hud:Put says so and does nothing.
]]

local Places = {
	ladder = {
		at = Vector2.new(1, 1),
		off = Vector2.zero,
		hides = Vector2.new(240, 60),
		friend = true,
		thumb = true,
		stays = { fight = true, dream = true, task = true, game = true },
		keys = {
			Size0 = Enum.KeyCode.One,
			Size1 = Enum.KeyCode.Two,
			Size2 = Enum.KeyCode.Three,
			Size3 = Enum.KeyCode.Four,
		},
	},
	power = {
		at = Vector2.new(1, 1),
		off = Vector2.new(14, 0),
		over = true,
		hides = Vector2.new(120, 0),
		friend = true,
		thumb = true,
		stays = { fight = true, task = true, game = true },
		keys = { [""] = Enum.KeyCode.Q },
		pad = "X",
	},
	lights = {
		at = Vector2.new(1, 1),
		off = Vector2.new(96, 0),
		over = true,
		hides = Vector2.new(120, 0),
		friend = true,
		thumb = true,
		stays = { dream = true },
	},
	team = { at = Vector2.new(0, 0), off = Vector2.zero, bar = true, hides = Vector2.new(0, -120) },
	map = { at = Vector2.new(1, 0), off = Vector2.new(12, 10), hides = Vector2.new(0, -120) },
	-- in a dream (systems/dreams): the three sleepers where the team stands, and waking up where the map is; the way out of a fight too
	dream = {
		at = Vector2.new(0, 0),
		off = Vector2.zero,
		bar = true,
		hides = Vector2.new(0, -120),
		stays = { dream = true },
	},
	wake = {
		at = Vector2.new(1, 0),
		off = Vector2.new(12, 10),
		hides = Vector2.new(0, -120),
		stays = {
			dream = true,
			fight = true,
			task = true,
			game = true,
			held = true,
			hold = true,
			over = true,
		},
		twice = true,
	},
	-- the ring of feelings around her (systems/hero): it closes itself with B
	feel = { at = Vector2.new(0.5, 0.5), off = Vector2.zero, hides = Vector2.zero, asks = true, own = true },
	-- the way past a film, for those who know it: a ribbon one pulls (Kit.Ribbon{ Icon = "skip", Pull, Down, Up })
	skip = {
		at = Vector2.new(1, 0),
		off = Vector2.new(12, 10),
		hides = Vector2.new(0, -120),
		stays = { film = true, dream = true },
	},
	ring = {
		at = Vector2.new(0.5, 1),
		off = Vector2.new(0, 10),
		hides = Vector2.new(0, 160),
		stays = { fight = true, film = true, dream = true, hold = true, held = true, over = true }, -- over: a fight is, who has won
		asks = true,
		first = { "Back", "Keep" },
		back = { "Back", "Keep" }, -- its lights go back to it: the answer nobody regrets
	},
	-- what is there only at one place or for one job: ONE button beside the map (build at home, the studio of the hero) ...
	tool = { at = Vector2.new(1, 0), off = Vector2.new(80, 12), hides = Vector2.new(0, -120) },
	-- ... and one tray in the lower middle (the pieces to build with, a swap). At most 190 wide on a phone: thumbs left and right.
	-- While one builds (Hud:Quiet("build")) nobody rides and the ladder is away: then it may have the whole width
	tray = {
		at = Vector2.new(0.5, 1),
		off = Vector2.new(0, 10),
		hides = Vector2.new(0, 200),
		stays = { build = true, held = true },
		asks = true,
		back = { "SwapLeave", "HomeAway", "HomeDone", "WorkGoodNight" },
	},
	-- What comes now, in words, as long as the beginning lasts (Hud:Path): between the team and the map when there is room, else below them
	path = { at = Vector2.new(0.5, 0), off = Vector2.new(0, 14), hides = Vector2.new(0, -140), middle = true },
	toast = {
		at = Vector2.new(0.5, 0),
		off = Vector2.new(0, 12),
		hides = Vector2.new(0, -140),
		stays = {
			fight = true,
			dream = true,
			hold = true,
			build = true,
			task = true,
			game = true,
			held = true,
			over = true,
		},
	},
}

return Places
