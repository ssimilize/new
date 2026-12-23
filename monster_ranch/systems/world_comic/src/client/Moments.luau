--[[
	Moments of Comic City. Everything follows the course clock (`since` = seconds until the flyer is there, negative before)
	and the beat. 22 studs around the way stay free.

		act 1 (0.2)   pages      three pages lie across the way; a small hero flies ahead and punches a star into each
		act 2 (0.44)  bubbles    people on open books talk about the one who comes: fast, in a row, or into something
		act 3 (0.7)  artist     somebody has spilled ink on the way; a giant hand rubs it out just in time, thumb up
		lid (0.86)    lid        a star is punched out of the page over the city, up and on the way home
		home (0.5)    escort     the comet and its friends fly home beside the flyer
]]

local Comet = require(script.Parent.Comet)
local Pages = require(script.Parent.Pages)

type Any = any

local Moments = {}
Moments.Say = function(english: string): string -- init.luau puts the player's language here
	return english
end
-- How this flight goes; init.luau keeps it.
Moments.Flight = { chain = 0, hit = false, broke = false } :: Any

local BLUE = Color3.fromRGB(27, 95, 224)
local PINK = Color3.fromRGB(255, 79, 163)
local RED = Color3.fromRGB(255, 59, 63)
local GOLD = Color3.fromRGB(255, 210, 31)
local AWAY = CFrame.new(0, -4000, 0)

local function soft(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- Once per flight, when the clock passes `when`.
local function once(at: Any, key: string, since: number, when: number): boolean
	if since >= when and since < when + 0.5 and not at.data[key] then
		at.data[key] = true
		return true
	end
	return false
end

-- On a climb the way at this time; at.t is when the flyer is at the moment.
local function along(way: Any, t: number): CFrame
	return way:Up(math.clamp(t, 0, way.Climb))
end

-- ─── Act 1 ──────────────────────────────────────────────────────────────────────────

local PLUGS = { "pow", "bam", "wow" }
local GAP = 0.24 -- seconds between two pages
local LEAD = 0.75 -- seconds the small hero is ahead
local pages = {
	name = "pages",
	at = 0.2,
	build = function(place: Any, way: Any, at: Any)
		at.data.way = way
		at.data.pages = {}
		for index = 1, 3 do
			local when = (index - 2) * GAP
			local cframe = along(way, at.t + when)
			place:Clear(cframe.Position, 105)
			at.data.pages[index] = {
				when = when,
				cframe = cframe * CFrame.Angles(0, 0, (index - 2) * 0.16),
				leaf = place:Put(
					"comic/leaf",
					cframe * CFrame.Angles(0, 0, (index - 2) * 0.16),
					{ shadow = false }
				),
				plug = place:Put(
					"comic/plug_" .. PLUGS[index],
					cframe * CFrame.Angles(0, 0, (index - 2) * 0.16),
					{ shadow = false }
				),
			}
		end
		at.data.cat = place:Put("comic/fly_cat", AWAY, { scale = 2.4, shadow = false })
	end,
	step = function(place: Any, at: Any, since: number)
		if since > 3 or since < -8 then
			return
		end
		for index, page in at.data.pages do
			local left = since - page.when + LEAD
			if once(at, "hole" .. index, left, 0) then
				place.Stage.Fx:Burst(
					"shatter",
					page.cframe.Position,
					{ colour = Color3.fromRGB(255, 251, 238), size = 4 }
				)
				place.Stage.Sound:Play("page", { at = page.cframe.Position, volume = 0.9 })
			end
			-- The star flies off, over and over.
			if left > 0 then
				local side = if index == 2 then -1 else 1
				page.plug:PivotTo(
					if left > 0.7
						then AWAY
						else page.cframe
							* CFrame.new(side * 190 * left, 60 * left, -340 * left)
							* CFrame.Angles(left * 5, left * 7, 0)
				)
			end
			if once(at, "through" .. index, since - page.when, 0) then
				place.Stage.Fx:Wave(page.cframe.Position, { size = 5, normal = page.cframe.LookVector })
			end
		end
		-- Ahead on the same way, then off to the side.
		local off = soft((since - 0.05) / 0.9)
		local here = along(at.data.way, at.t + math.min(since, 0.1) + LEAD)
		at.data.cat:PivotTo(
			if since > 1.2
				then AWAY
				else here
					* CFrame.new(off * 150, 0, -off * 130)
					* CFrame.Angles(-math.pi / 2, 0, 0)
					* CFrame.Angles(0, since * 3, 0)
					* CFrame.new(0, -14, 0)
		)
	end,
}

-- ─── Act 2 ──────────────────────────────────────────────────────────────────────────

-- What they say, in this order: the first that is true of this flight, then what one always says.
local ALWAYS = { "SO FAST!", "LOOK UP THERE!", "MY HERO!" }
local function lines(): { string }
	local flight, out = Moments.Flight, {}
	if flight.hit then
		table.insert(out, "THAT HURT!")
	end
	if flight.broke then
		table.insert(out, "SO CLOSE!")
	end
	if flight.chain >= 3 then
		table.insert(out, "WHAT A ROW!")
	end
	for _, line in ALWAYS do
		table.insert(out, line)
	end
	return out
end

-- { side, up, ahead, who, scale }
local SEATS = {
	{ -1, -4, -60, "hero_cat", 3 },
	{ 1, 8, 10, "hero_bunny", 3 },
	{ -1, 14, 80, "hero_bunny", 3.2 },
}
local bubbles = {
	name = "bubbles",
	at = 0.44,
	build = function(place: Any, way: Any, at: Any)
		at.data.seats = {}
		for index, row in SEATS do
			local cframe = along(way, at.t + row[3] / 330)
				* CFrame.new(row[1] * 84, row[2] - 26, 0)
				* CFrame.Angles(0, -row[1] * 0.35, 0)
			place:Clear(cframe.Position, 78)
			place:Put("comic/book", cframe, { scale = 1.5, shadow = false })
			at.data.seats[index] = {
				when = row[3] / 330 - 0.95,
				home = cframe,
				who = place:Put("comic/" .. row[4], cframe, { scale = row[5], shadow = false }),
				bubble = place:Put("comic/bubble", AWAY, { scale = 1.5, shadow = false }),
				over = cframe * CFrame.new(row[1] * 6, 56, 6),
				phase = index * 0.23,
			}
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -8 then
			return
		end
		for index, seat in at.data.seats do
			local hop = math.abs(math.sin((beat + seat.phase) * math.pi)) * 5
			seat.who:PivotTo(
				seat.home * CFrame.new(0, 0.6 + hop, 0) * CFrame.Angles(0, 0, math.sin(beat * math.pi) * 0.06)
			)
			local since_ = since - seat.when
			if once(at, "talk" .. index, since_, 0) then
				at.data.lines = at.data.lines or lines()
				place.Stage.Fx:Pop(
					Moments.Say(at.data.lines[index]),
					seat.over * CFrame.new(0, 0, 4),
					{ colour = ({ RED, BLUE, PINK })[index], size = 1.15, life = 1.3 }
				)
				place.Stage.Sound:Note(index * 2, { volume = 0.5, grid = 0.25 })
			end
			-- The bubble springs open and hangs there.
			local open = 1 - math.exp(-9 * math.max(0, since_)) * math.cos(14 * math.max(0, since_))
			seat.bubble:PivotTo(
				if since_ < 0 or since_ > 2.4
					then AWAY
					else seat.over * CFrame.new(0, -10 * (1 - open), 0) * CFrame.Angles(
						0,
						0,
						(1 - open) * 0.5
					)
			)
		end
	end,
}

-- ─── Act 3 ──────────────────────────────────────────────────────────────────────────

local CLEAN = -0.75 -- seconds: from then on the way is free
local BLOT, HAND, THUMB = 2, 2.3, 1.5 -- scales
local artist = {
	name = "artist",
	at = 0.7,
	build = function(place: Any, _: Any, at: Any)
		place:Clear(at.cframe.Position, 120)
		local right = at.cframe.RightVector
		local side = if right:Dot(at.cframe.Position * Vector3.new(1, 0, 1)) > 0 then 1 else -1
		at.data.side = side
		place:Clear((at.cframe * CFrame.new(side * 130, 30, 0)).Position, 130)
		at.data.blot = place:Put("comic/blot", at.cframe, { scale = BLOT, shadow = false })
		-- The hand comes from the right of the page; from the other side it is the same hand turned around the way.
		at.data.hand = place:Put("comic/hand", AWAY, { scale = HAND, shadow = false })
		at.data.thumb = place:Put("comic/hand_thumb", AWAY, { scale = THUMB, shadow = false })
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -8 then
			return
		end
		local data = at.data
		local flip = if data.side > 0 then CFrame.identity else CFrame.Angles(0, 0, math.pi)
		if once(at, "title", since, -1.45) then
			place.Stage.Fx:Pop(
				Moments.Say("OOPS!"),
				at.cframe * CFrame.new(0, 64, 0),
				{ colour = RED, size = 1.3, life = 0.9 }
			)
		end
		-- It is cross, and then it is afraid.
		local fear = soft((since + 1.6) / 0.3)
		data.blot:PivotTo(
			if since > CLEAN
				then AWAY
				else at.cframe * CFrame.new(math.sin(since * 60) * 1.6 * fear, 0, 0) * CFrame.Angles(
					0,
					0,
					math.sin(beat * math.pi) * 0.08
				)
		)
		if once(at, "clean", since, CLEAN) then
			place.Stage.Fx:Burst(
				"crumbs",
				at.cframe.Position,
				{ colour = Color3.fromRGB(255, 143, 184), size = 5 }
			)
			place.Stage.Fx:Burst("poof", at.cframe.Position, { colour = Color3.new(1, 1, 1), size = 5 })
			place.Stage.Sound:Play("page", { at = at.cframe.Position, volume = 1 })
		end
		-- In, rub, rub, rub, and out again.
		local come, go = soft((since + 1.75) / 0.35), soft((since - CLEAN) / 0.35)
		local rub = math.sin((since + 1.4) * 26) * 26 * soft((since + 1.45) / 0.15) * (1 - go)
		data.hand:PivotTo(
			if since < -1.8 or go >= 1
				then AWAY
				else at.cframe * flip * CFrame.new(
					rub + 330 * (1 - come) + 170 * go,
					rub * 0.35 + 120 * (1 - come) + 40 * go,
					16
				)
		)
		if once(at, "fixed", since, CLEAN + 0.3) then
			place.Stage.Fx:Pop(
				Moments.Say("ALL CLEAN!"),
				at.cframe * CFrame.new(0, 58, 0),
				{ colour = GOLD, size = 1.3, life = 1 }
			)
		end
		local up = soft((since - CLEAN - 0.25) / 0.25) * (1 - soft((since - 1) / 0.5))
		data.thumb:PivotTo(
			if up <= 0
				then AWAY
				else at.cframe * CFrame.new(data.side * (84 + 190 * (1 - up)), -34, -30) * (if data.side
						> 0
					then CFrame.identity
					else CFrame.Angles(0, math.pi, 0)) * CFrame.Angles(0, 0, math.sin(since * 9) * 0.06)
		)
	end,
}

-- ─── The way home ───────────────────────────────────────────────────────────────────

-- { side, up, ahead, who, scale }
local FRIENDS = {
	{ -1, 6, 60, "fly_cat", 2.6 },
	{ -1.5, -22, 34, "fly_bear", 2.4 },
	{ -1.25, 34, 26, "fly_bear", 2.2 },
	{ 0.9, 40, 78, "fly_cat", 2.2 },
}
local escort = {
	name = "escort",
	at = 0.5,
	down = true,
	build = function(place: Any, way: Any, at: Any)
		at.data.way = way
		place:Clear(at.cframe.Position, 130)
		local right = at.cframe.RightVector
		at.data.side = if right:Dot(at.cframe.Position * Vector3.new(1, 0, 1)) > 0 then 1 else -1
		place:Clear((at.cframe * CFrame.new(at.data.side * 120, 0, -80)).Position, 130)
		at.data.friends = {}
		for index, row in FRIENDS do
			at.data.friends[index] = place:Put("comic/" .. row[4], AWAY, { scale = row[5], shadow = false })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -8 then
			return
		end
		if once(at, "title", since, -0.9) then
			place.Stage.Fx:Pop(
				Moments.Say("MY HERO!"),
				at.cframe * CFrame.new(0, 34, 0),
				{ colour = GOLD, size = 1.4, life = 1.1 }
			)
			place.Stage.Sound:Play("cheer", { at = at.cframe.Position, volume = 0.7 })
		end
		-- They come in from outside, stay beside the flyer for a second, and turn away with a wave.
		local share = soft((since + 1.5) / 0.7) * (1 - soft((since - 0.5) / 0.9))
		local here = at.data.way:Down(at.t + math.clamp(since, -1.6, 1.4))
		for index, thing in at.data.friends do
			local row = FRIENDS[index]
			local x = row[1] * at.data.side * (58 + 260 * (1 - share))
			thing:PivotTo(
				if share <= 0
					then AWAY
					else here
						* CFrame.new(x, row[2] + math.sin(beat * math.pi + index) * 3, -row[3])
						* CFrame.Angles(-1.15, 0, 0)
						* CFrame.Angles(0, 0, -math.sign(x) * 0.25 * (1 - share))
			)
		end
		Comet.Lend(place, at.cframe * CFrame.new(at.data.side * 128, -50, -70), share)
	end,
}

-- ─── The lid ────────────────────────────────────────────────────────────────────────

local function lid(down: boolean): any
	return {
		name = "lid",
		at = 0.86,
		down = down,
		build = function(place: Any, way: Any, at: Any)
			local t, spot = Pages.Crossing(place, way, down)
			if t and spot then
				at.data.off, at.data.spot = t - at.t, spot
				Pages.LidGate(place, spot)
			end
		end,
		step = function(place: Any, at: Any, since: number)
			if at.data.off and once(at, "lid", since - at.data.off, -0.5) then
				Pages.LidBurst(place, at.data.spot, not down)
				place.Stage.Sound:Play("page", { at = at.data.spot, volume = 1 })
			end
		end,
	}
end

Moments.List = { pages, bubbles, artist, lid(false), lid(true), escort }

return Moments
