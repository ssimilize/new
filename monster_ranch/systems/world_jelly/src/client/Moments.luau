--[[
	Moments of Jelly Lagoon. Everything follows the course clock (`since` = seconds until the flyer is there, negative
	before). 22 studs around the way stay free; the whale is hollow and travels with the flyer.
	Each of the three acts has two plays (the others: More.luau); the flight decides which one.
]]

local More = require(script.Parent.More)

type Any = any

local TAU = 2 * math.pi

local function soft(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- True once, when `since` has come to `when`. Going back in time (a new way) arms it again.
local function once(at: Any, name: string, since: number, when: number): boolean
	local was = at.data[name]
	at.data[name] = since
	return was ~= nil and was < when and since >= when and since < when + 0.5
end

local function note(place: Any, step: number, volume: number)
	place.Stage.Sound:Note(step, { volume = volume, grid = 0.25 })
end

-- Eight gummy bears, 45 studs tall, hold hands around the way and do the wave.
local BEARS, RING, SIZE = 8, 48, 0.72
local bears = {
	name = "bears",
	at = 0.13,
	build = function(place: Any, _: Any, at: Any)
		at.data.ring = {}
		for index = 1, BEARS do
			at.data.ring[index] = place:Put("jelly/bear", at.cframe, {
				scale = SIZE,
				colour = Color3.fromHSV((index * 3 % BEARS) / BEARS, 0.66, 1),
				shadow = false,
			})
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		if once(at, "cheer", since, -0.35) then
			for index, bear in at.data.ring do
				at.data.ring[index] = place:Swap(bear, "jelly/bear_glad")
			end
			place.Stage.Sound:Play("wobble", { at = at.cframe.Position })
		end
		if once(at, "small", since, 0.3) then
			for index, bear in at.data.ring do
				at.data.ring[index] = place:Swap(bear, "jelly/gummy_glad")
			end
		end
		-- When the flyer is through they throw their arms up and tumble away, still smiling.
		local free = math.max(0, since - 0.15)
		for index, bear in at.data.ring do
			local a = index / BEARS * TAU + beat * 0.08
			local wave = 7 * math.max(0, math.sin((beat / 2 - index / BEARS) * TAU))
			local out = RING + 2 * math.sin(beat * math.pi) + 60 * free
			bear:PivotTo(
				at.cframe
					* CFrame.Angles(0, 0, a)
					* CFrame.new(0, out, wave - 18 * free * math.sin(index * 2.4))
					-- Heads inwards, and a little forward: they want to see who comes.
					* CFrame.Angles(0.35, 0, math.pi)
					* CFrame.Angles(free * (1.5 + index % 3), 0, free * math.sin(index * 5))
			)
		end
	end,
}

-- The whale. She waits with her mouth open, the flyer flies in, she swims along with him, sneezes, and he is out again.
local LONG = 100 -- studs from her middle to her mouth, and to her back door
local RIBS = { { 62, 1.12 }, { 36, 1.14 }, { 10, 1.13 }, { -16, 1.1 }, { -42, 1.02 }, { -66, 0.88 } }
local TUNE = { 0, 2, 4, 7, 9, 12 }
local whale = {
	name = "whale",
	at = 0.5,
	build = function(place: Any, way: Any, at: Any)
		-- From a quarter of the world to four fifths of it, but never longer than three seconds.
		local function second(share: number): number
			local low, high = 0, way.Climb
			for _ = 1, 18 do
				local middle = (low + high) / 2
				if way:UpZ(middle) < place.Place - 1 + share then
					low = middle
				else
					high = middle
				end
			end
			return high
		end
		local first = math.max(second(0.25), 0.1)
		local last = math.min(second(0.67), first + 3)
		at.data.way, at.data.first, at.data.last = way, first, last
		local function lead(t: number): number
			return LONG / math.max(1, (way:Up(t + 0.1).Position - way:Up(t - 0.1).Position).Magnitude * 5)
		end
		at.data.lead, at.data.tail = lead(first), lead(last)
		-- She needs room on her whole way.
		for t = first, last + at.data.tail, 0.12 do
			place:Clear(way:Up(t).Position, 92)
		end
		local start = way:Up(first + at.data.lead)
		at.data.body = place:Put("jelly/whale", start, { shadow = false })
		at.data.lid = place:Put("jelly/whale_lid", start, { shadow = false })
		at.data.heart = place:Put("jelly/whale_heart", start, { shadow = false })
		at.data.guest = place:Put("jelly/octo", start, { shadow = false, scale = 0.2 })
		at.data.fins = {}
		for side = 1, 2 do
			at.data.fins[side] = place:Put("jelly/whale_fin", start, { shadow = false })
		end
		at.data.ribs = {}
		for index, rib in RIBS do
			at.data.ribs[index] = place:Put("jelly/rib", start, { scale = rib[2], shadow = false })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		local d = at.data
		local t = at.t + since -- second of the climb
		if t < d.first - 8 or t > d.last + 4 then
			return
		end
		-- Where on the way her middle is, as a second of the climb: ahead of the flyer, with them, behind.
		local share = (t - d.first) / (d.last - d.first)
		local inside = math.clamp(share, 0, 1)
		local here
		if share <= 0 then
			here = d.first + d.lead
		elseif share < 1 then
			-- Quickly down the throat, long in the light, quickly out.
			local s = inside + 0.12 * math.sin(inside * TAU)
			here = t + d.lead + (-d.tail - d.lead) * s
		else
			here = d.last - d.tail + 0.25 * (1 - math.exp(-(t - d.last) * 3))
		end
		local gulp = if share > 0 and share < 1 then math.sin(inside * math.pi) else 0
		local at0 = d.way:Up(math.clamp(here, 0, d.way.Climb))
		local cframe = at0
			* CFrame.new(0, 1.5 * math.sin(beat * math.pi / 2), 0)
			* CFrame.Angles(0, 0, 0.05 * math.sin(beat * math.pi / 2) * (1 - gulp))
		d.body:PivotTo(cframe)
		for index, fin in d.fins do
			local side = if index == 1 then 1 else -1
			local flap = math.sin(beat * math.pi + 0.4) * 0.4
			fin:PivotTo(
				cframe
					* CFrame.new(side * 62, -22, 18)
					* CFrame.Angles(0, if side < 0 then math.pi else 0, 0)
					* CFrame.Angles(0, 0, -0.35 + flap)
			)
		end
		-- Hatchoo: the back door flies open, and falls to again when the flyer is well away.
		-- Studs from her middle to the flyer: 100 at the mouth, -100 at the door.
		local rel = cframe:PointToObjectSpace(d.way:Up(math.clamp(t, 0, d.way.Climb)).Position).Z
		local open = 1.95 * soft((-rel - 48) / 34) * (1 - 0.8 * soft((-rel - 200) / 70))
		d.lid:PivotTo(
			cframe * CFrame.new(0, 36, -96) * CFrame.Angles(open + 0.03 * math.sin(beat * math.pi), 0, 0)
		)
		local thump = (1 - beat % 1) ^ 3
		d.heart:PivotTo(cframe * CFrame.new(0, 42 - 4 * thump, -28) * CFrame.Angles(0.25 * thump, 0, 0))
		d.guest:PivotTo(
			cframe
				* CFrame.new(-6, -44 + 2 * math.abs(math.sin(beat * math.pi)), -34)
				* CFrame.Angles(0, 0.4 * math.sin(beat * math.pi / 2), 0)
		)
		-- Every rib sounds and glows when the flyer passes it: she is a harp.
		for index, rib in RIBS do
			local z = rib[1]
			local far = rel - z -- 0 when the flyer is at this rib
			local lit = share > 0 and share < 1 and far < 34 and far > -30
			local thing = d.ribs[index]
			if lit ~= (d[index] == true) then
				d[index] = lit
				thing = place:Swap(thing, if lit then "jelly/rib_lit" else "jelly/rib")
				d.ribs[index] = thing
				if lit then
					note(place, TUNE[index], 0.9)
				end
			end
			local ring = if lit then 0.05 * math.sin(beat * 8 * TAU) else 0
			thing:PivotTo(
				cframe * CFrame.new(0, 0, z) * CFrame.Angles(ring, 0, 0.12 * math.sin(beat * 0.8 + index))
			)
		end
		if once(at, "gulp", t, d.first - 0.05) then
			place.Stage.Sound:Play("wobble", { volume = 0.9 })
			place.Stage.Fx:Flash(Color3.fromRGB(255, 214, 120), 0.18)
		end
		if once(at, "sneeze", t, d.last - 0.2) then
			place.Stage.Fx:Burst(
				"splash",
				d.way:Up(d.last).Position,
				{ colour = place.Colours.base, size = 5 }
			)
			place.Stage.Fx:Burst("bubbles", d.way:Up(d.last).Position, { size = 5 })
			place.Stage.Sound:Play("splash")
			place.Stage.Camera:Shake(0.35)
		end
	end,
}

-- A pudding 100 studs across, and a spoon from above that has found it. Then it sees who comes by, and is ashamed.
local spoon = {
	name = "pudding",
	at = 0.9,
	build = function(place: Any, _: Any, at: Any)
		local look = at.cframe.LookVector
		local flat = Vector3.new(look.X, 0, look.Z).Unit
		local side = look:Cross(Vector3.yAxis).Unit
		if side:Dot(at.cframe.Position) > 0 then
			side = -side
		end
		local middle = at.cframe.Position + side * 80 - at.cframe.UpVector * 34
		place:Clear(middle, 84)
		at.data.side = side
		at.data.home = CFrame.lookAt(middle, middle + look:Lerp(flat, 0.1)) * CFrame.Angles(0, 0.45, 0)
		place:Put("jelly/plate", at.data.home * CFrame.new(0, -32, 0), { scale = 0.86, shadow = false })
		at.data.pudding = place:Put("jelly/pudding", at.data.home, { shadow = false })
		at.data.spoon = place:Put("jelly/spoon", at.data.home, { shadow = false })
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		local d = at.data
		if once(at, "saved", since, -0.75) then
			d.pudding = place:Swap(d.pudding, "jelly/pudding_glad")
			place.Stage.Sound:Play("wobble", { at = d.home.Position })
			place.Stage.Fx:Burst("hearts", (d.home * CFrame.new(0, 50, 20)).Position, { size = 4 })
		end
		local glad = since > -0.75
		-- It trembles, twice a beat; later it hops.
		local shake = if glad then 0 else math.sin(beat * 8 * math.pi) * 0.035
		local hop = if glad then 7 * math.abs(math.sin(beat * math.pi)) else 0
		d.pudding:PivotTo(
			d.home
				* CFrame.new(0, hop, 0)
				* CFrame.Angles(0, if glad then 0.2 * math.sin(beat * math.pi / 2) else 0, shake)
		)
		-- Down it comes, stops a hand's breadth above the cherry, and leaves again as if nothing had been.
		local down = soft((since + 5) / 3.6)
		local away = soft((since + 0.75) / 1.1)
		local above = 150 - 74 * down + 130 * away
		d.spoon:PivotTo(
			d.home
				* CFrame.new(0, above + 1.6 * math.sin(beat * math.pi), 8)
				* CFrame.Angles(0.1, 0.5 * away, 0.12 * math.sin(beat * math.pi / 2) - 0.5 * away)
		)
	end,
}

-- ─── Which one ──────────────────────────────────────────────────────────────────────

-- Force = 1 or 2: always that one (specs and pictures).
local Moments = { Force = nil :: number? }

-- Every flight goes to another height; whoever watches from below sees the same as the flyer.
function Moments.Pick(way: Any, act: number, count: number): number
	local n = math.floor((way.Top or 0) * 997 + 0.5) + act * 5
	return (n * 31 // 7 + n) % count + 1
end

local function act(number: number, list: { Any }): Any
	local function choice(way: Any): Any
		return list[Moments.Force or Moments.Pick(way, number, #list)]
	end
	return {
		name = "act " .. number,
		at = function(way: Any): number
			return choice(way).at
		end,
		build = function(place: Any, way: Any, at: Any)
			at.data.play = choice(way)
			at.data.play.build(place, way, at)
		end,
		step = function(place: Any, at: Any, since: number, beat: number)
			at.data.play.step(place, at, since, beat)
		end,
	}
end

Moments.List = {
	act(1, { bears, More.cow }),
	act(2, { whale, More.juggler }),
	act(3, { spoon, More.swimmers }),
} :: { Any }

return Moments
