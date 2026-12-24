--[[
	Moments of Fluff Peaks. A flight meets three, one in each act; each act has two, and the height of the flight picks.
	Everything follows the course clock (`since` = seconds until the flyer is there, negative before). 22 studs around the
	way stay free. In the frame of the way: x away from the tower, y up in the picture, -z ahead.

		act 1 (0.22)  fight: two yetis throw pillows over the flyer        count: 1, 2, 3 llamas jump over the way, the flyer is 4
		act 2 (0.5)   sneeze: a mammoth, an itch in the trunk, CHOO         tail: a cat's tail curls around the flyer
		act 3 (0.78)  comb: as big as a bridge; the flyer goes between two teeth     mobile: everybody turns, a music box
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

type Any = any

local TAU = 2 * math.pi

local Moments = {}
Moments.Say = function(english: string): string -- init.luau puts the player's language here
	return english
end

local CREAM = Color3.fromRGB(255, 246, 230)
local PLUM = Color3.fromRGB(142, 123, 221)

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

local function shout(place: Any, at: Any, words: string, up: number, options: Any?)
	local o = options or {}
	place.Stage.Fx:Pop(
		if o.raw then words else Moments.Say(words),
		at.cframe * CFrame.new(o.x or 0, up, o.z or 0),
		{
			colour = o.colour or CREAM,
			size = o.size or 1.15,
			life = o.life or 1,
		}
	)
end

local function idle(since: number): boolean
	return since > 3 or since < -8
end

-- ─── Act 1 ──────────────────────────────────────────────────────────────────────────

local CUSHIONS = 6
local THROW = 0.75 -- seconds a pillow flies
local fight = {
	name = "fight",
	build = function(place: Any, _: Any, at: Any)
		place:Clear(at.cframe.Position, 130)
		at.data.sides = {}
		for side = -1, 1, 2 do
			-- Turned to each other, and a little to the flyer.
			local home = at.cframe * CFrame.new(side * 86, -6, -8) * CFrame.Angles(0, side * -0.75, 0)
			table.insert(at.data.sides, {
				side = side,
				home = home,
				body = place:Put("fluff/yeti", home, { scale = 1.25, shadow = false }),
				arm = place:Put("fluff/yeti_arm", home, { scale = 1.25, shadow = false }),
			})
		end
		at.data.cushions = {}
		for index = 1, CUSHIONS do
			at.data.cushions[index] = place:Put("fluff/cushion", at.cframe, { scale = 1.15, shadow = false })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if idle(since) then
			return
		end
		if once(at, "title", since, -0.85) then
			shout(place, at, "PILLOW FIGHT!", -40)
		end
		for _, row in at.data.sides do
			-- They jump at each throw, one after the other.
			local own = since * 2 / THROW + (if row.side > 0 then 0.5 else 0)
			local wind = own % 1
			local hop = 5 * math.abs(math.sin(own * math.pi))
			row.body:PivotTo(
				row.home * CFrame.new(0, hop, 0) * CFrame.Angles(0, 0, math.sin(own * math.pi) * 0.09)
			)
			local reach = if wind < 0.65
				then -0.9 * soft(wind / 0.65)
				else -0.9 + 1.9 * soft((wind - 0.65) / 0.35)
			row.arm:PivotTo(
				row.home * CFrame.new(row.side * 24, 4 + hop, 6) * CFrame.Angles(reach, 0, row.side * -0.5)
			)
		end
		for index, cushion in at.data.cushions do
			local side = if index % 2 == 0 then 1 else -1
			-- Each is thrown again and again; it arcs high above the flyer or deep below.
			local u = (since / THROW + index / CUSHIONS) % 1
			local turn = math.floor(since / THROW + index / CUSHIONS)
			local high = if (index + turn) % 3 == 0 then -1 else 1
			local x = side * (70 - 140 * u)
			local y = high * (14 + 34 * math.sin(u * math.pi))
			cushion:PivotTo(
				at.cframe
					* CFrame.new(x, y, -10 - index * 3)
					* CFrame.Angles(math.pi / 2 + beat * 2.1 + index, index, u * 6 * side)
			)
			if at.data["turn" .. index] ~= turn then
				if at.data["turn" .. index] and since > -1.6 and since < 1 then
					place.Stage.Fx:Burst(
						"feathers",
						at.cframe * CFrame.new(side * -66, high * 14, -14),
						{ size = 4 }
					)
					if since - (at.data.thud or -9) > 0.35 then -- eight pillows land in a second: every third is heard
						at.data.thud = since
						place.Stage.Sound:Play("thud", { at = at.cframe.Position, volume = 0.5, pitch = 1.3 })
					end
				end
				at.data["turn" .. index] = turn
			end
		end
	end,
}

local count = {
	name = "count",
	build = function(place: Any, _: Any, at: Any)
		place:Clear(at.cframe.Position, 105)
		place:Put("fluff/fence", at.cframe * CFrame.new(0, -62, 0), { scale = 6, shadow = false })
		at.data.herd = {}
		for index = 1, 3 do
			at.data.herd[index] = place:Put("fluff/cria", at.cframe, { scale = 2.7, shadow = false })
		end
	end,
	step = function(place: Any, at: Any, since: number)
		if idle(since) then
			return
		end
		for index, llama in at.data.herd do
			local apex = -1.25 + index * 0.3
			if once(at, "n" .. index, since, apex) then
				shout(
					place,
					at,
					tostring(index),
					46,
					{ raw = true, x = 0, size = 1.7, life = 0.7, colour = PLUM }
				)
				place.Stage.Sound:Note(index * 2 - 2, { volume = 0.9, grid = 0.25 })
				place.Stage.Sound:Play("bounce", { at = at.cframe.Position, volume = 0.5 })
			end
			-- From the right, over the way, down on the left; before and after they stand in the queue.
			local u = math.clamp((since - apex) / 0.9 + 0.5, 0, 1)
			local a = u * math.pi
			local wait = if u <= 0 then math.min(3, apex - since) * 6 else 0
			llama:PivotTo(
				at.cframe
					* CFrame.new(math.cos(a) * 74 + wait, -30 + math.sin(a) * 60, -4)
					* CFrame.Angles(0, -math.pi / 2 + 0.45, 0)
					* CFrame.Angles(-math.cos(a) * 0.7, 0, 0)
			)
		end
		if once(at, "four", since, -0.05) then
			shout(place, at, "...4?", 18, { size = 1.5 })
			place.Stage.Sound:Note(7, { volume = 1, grid = 0.25 })
		end
	end,
}

-- ─── Act 2 ──────────────────────────────────────────────────────────────────────────

-- Seconds from the nose: just before the flyer passes, or nobody would see it. The flight may lift the flyer then (design/lanes/requests/worlds-d.md).
Moments.SNEEZE = -0.08
Moments.Lift = nil :: ((studs: number) -> ())?

local sneeze = {
	name = "sneeze",
	build = function(place: Any, _: Any, at: Any)
		place:Clear(at.cframe.Position, 140)
		-- On the side of the tower, the face half to the way and half to whoever comes.
		at.data.home = at.cframe * CFrame.new(-114, 0, -17) * CFrame.Angles(0, 0.85, 0)
		at.data.head = place:Put("fluff/beast", at.data.home, { shadow = false })
		at.data.trunk = place:Put("fluff/beast_trunk", at.data.home, { shadow = false })
		at.data.lids = place:Put("fluff/beast_lids", CFrame.new(0, -4000, 0), { shadow = false })
		at.data.ears = {}
		for side = -1, 1, 2 do
			table.insert(
				at.data.ears,
				{ side = side, thing = place:Put("fluff/beast_ear", at.data.home, { shadow = false }) }
			)
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if idle(since) then
			return
		end
		local when = Moments.SNEEZE
		if once(at, "ah", since, -0.75) then
			shout(place, at, "Ah... ah...", 14, { x = -50, size = 1 })
			place.Stage.Sound:Play("breath", { at = at.data.home.Position, volume = 1, pitch = 0.6 })
		end

		if once(at, "choo", since, when) then
			local stage = place.Stage
			shout(place, at, "CHOO!", 20, { x = -8, z = -130, size = 2.4, life = 0.4 })
			stage.Sound:Play("sneeze", { at = at.data.home.Position, volume = 1.3, pitch = 0.55 })
			stage.Fx:Burst("feathers", at.cframe * CFrame.new(0, 0, -60), { size = 9 })
			stage.Fx:Burst("poof", at.data.home * CFrame.new(0, -18, 48), { size = 7 })
			stage.Fx:Wave(at.cframe * CFrame.new(0, 0, -40), { size = 7, normal = at.cframe.LookVector })
			stage.Camera:Kick({ fov = 9 })
			stage.Buzz("heavy")
			if Moments.Lift then
				Moments.Lift(100)
			end
		end
		-- Breathes, draws back, further back ... and forward.
		local breath = math.sin(beat / 8 * TAU) * 0.02
		local back = soft((since + 0.75) / 0.8) * 0.3
		local blow = soft((since - when + 0.06) / 0.08) * (1 - soft((since - when - 0.25) / 0.7))
		local head = at.data.home
			* CFrame.new(0, 0, blow * 12 - back * 10)
			* CFrame.Angles(breath - back + blow * 0.5, 0, 0)
		at.data.head:PivotTo(head)
		-- Eyes shut from the last breath to the end of it.
		local shut = since > -0.34 and since < when + 0.9
		at.data.lids:PivotTo(if shut then head else CFrame.new(0, -4000, 0))
		-- The trunk hangs and itches, rolls up, and then it is a cannon.
		local itch = 0.1 * math.sin(since * 9) * soft((since + 2) / 0.8) * (1 - blow)
		at.data.trunk:PivotTo(
			head
				* CFrame.new(0, -12, 31)
				* CFrame.Angles(0.12 + itch + back * 1.6 - blow * 1.55, 0, itch * 0.6)
		)
		-- The ear on the side of the flyer hears them long before.
		local twitch = math.max(0, 1 - math.abs(since + 1.1) / 0.45) * math.sin(since * 42) * 0.35
		for _, ear in at.data.ears do
			ear.thing:PivotTo(
				head
					* CFrame.new(ear.side * 38, 20, -8)
					* CFrame.Angles(
						0,
						ear.side * (0.35 + blow * 0.9),
						ear.side * (0.42 + blow * 0.8) + (if ear.side > 0 then twitch else twitch * 0.3)
					)
			)
		end
	end,
}

local RINGS = 15
local tail = {
	name = "tail",
	build = function(place: Any, _: Any, at: Any)
		place:Clear(at.cframe.Position, 90)
		at.data.rings = {}
		for index = 1, RINGS do
			at.data.rings[index] = place:Put(
				if index == RINGS then "fluff/tail_tip" else "fluff/tail",
				at.cframe,
				{ shadow = false }
			)
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if idle(since) then
			return
		end
		if once(at, "title", since, -0.6) then
			shout(place, at, "TICKLE!", 16)
			place.Stage.Sound:Play("purr", { at = at.cframe.Position, volume = 1 })
		end
		if once(at, "tickle", since, 0) then
			place.Stage.Fx:Burst("feathers", at.cframe.Position, { size = 3 })
			place.Stage.Sound:Play("squeak", { at = at.cframe.Position, volume = 0.7 })
		end
		-- A curl around the way, open before, drawn close when somebody is inside.
		local close = 1 - soft(math.abs(since) / 1.4)
		local radius = 58 - 14 * close
		local function point(index: number): Vector3
			local share = index / RINGS
			local a = 3.6 - share * 7.4 + 0.22 * math.sin(beat / 2 * TAU / 2 - share * 5)
			local out = radius + (1 - share) ^ 3 * 60 + 3 * math.sin(beat / 2 * TAU / 2 - share * 9)
			return Vector3.new(math.cos(a) * out, math.sin(a) * out, 46 - share * 92)
		end
		for index, ring in at.data.rings do
			local from, to = point(index - 0.5), point(index + 0.5)
			local middle, up = (from + to) / 2, (to - from).Unit
			local side = up:Cross(Vector3.zAxis).Unit
			ring:PivotTo(at.cframe * CFrame.fromMatrix(middle, side, up, side:Cross(up)))
		end
	end,
}

-- ─── Act 3 ──────────────────────────────────────────────────────────────────────────

local comb = {
	name = "comb",
	build = function(place: Any, _: Any, at: Any)
		place:Clear(at.cframe.Position, 125)
		at.data.comb = place:Put("fluff/comb", at.cframe, { shadow = false })
		at.data.waves = {}
		for index, x in { -72, -48, 48, 72 } do
			at.data.waves[index] = {
				x = x,
				index = index,
				thing = place:Put("fluff/wave", at.cframe, { scale = 1.25, shadow = false }),
			}
		end
	end,
	step = function(place: Any, at: Any, since: number)
		if idle(since) then
			return
		end
		if once(at, "title", since, -0.8) then
			shout(place, at, "HAIRCUT!", 34)
			place.Stage.Sound:Play("rustle", { at = at.cframe.Position, volume = 1 })
		end
		if once(at, "stroke", since, -0.1) then
			for step = 0, 6, 2 do
				place.Stage.Sound:Note(step, { volume = 0.5, grid = 0.25 })
			end
		end
		-- One long stroke through the picture, slow in the middle where the flyer is.
		local x = math.clamp(since / 1.6, -1, 1)
		local y = 20 - (x * 26 + x ^ 3 * 90)
		at.data.comb:PivotTo(
			at.cframe * CFrame.new(0, math.min(y, 28), 0) * CFrame.Angles(0, 0, 0.03 * math.sin(since * 3))
		)
		for _, wave in at.data.waves do
			-- What the comb has touched swings.
			local swing = math.exp(-math.max(since, 0) * 1.5) * soft((since + 1) / 0.5)
			wave.thing:PivotTo(
				at.cframe
					* CFrame.new(wave.x, 6, 14)
					* CFrame.Angles(0, 0, math.sin(since * 7 + wave.index * 1.3) * 0.16 * swing)
			)
		end
	end,
}

local HANGING = { "nap_star", "cria", "nap_star", "cria", "nap_star", "cria" }
local SIZE = { nap_star = 1.25, cria = 1.5 }
local mobile = {
	name = "mobile",
	build = function(place: Any, _: Any, at: Any)
		place:Clear(at.cframe.Position, 95)
		at.data.hoop = place:Put("fluff/mobile", at.cframe, { shadow = false })
		at.data.hanging = {}
		for index, name in HANGING do
			at.data.hanging[index] =
				place:Put("fluff/" .. name, at.cframe, { scale = SIZE[name], shadow = false })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if idle(since) then
			return
		end
		if once(at, "title", since, -0.7) then
			shout(place, at, "SLEEP TIGHT!", 18)
		end
		-- A music box: down the scale, one tone for each that comes by.
		for index = 1, 8 do
			if once(at, "tone" .. index, since, -1.6 + index * 0.25) then
				place.Stage.Sound:Note(({ 7, 4, 2, 4, 5, 2, 1, 0 })[index], { volume = 0.7, grid = 0.25 })
			end
		end
		local turn = since * 0.8
		at.data.hoop:PivotTo(at.cframe * CFrame.Angles(0, 0, turn))
		for index, thing in at.data.hanging do
			local a = turn + index / #HANGING * TAU
			thing:PivotTo(
				at.cframe
					* CFrame.new(math.cos(a) * 52, math.sin(a) * 52 - 6, 5)
					* CFrame.Angles(0, 0, 0.22 * math.sin(beat / 2 * TAU / 2 + index))
			)
		end
	end,
}

-- ─── Which one ──────────────────────────────────────────────────────────────────────

-- By the seed of the flight; a way without one is told apart by its height. All who watch it see the same.
function Moments.Pick(way: Any, act: number, count: number): number
	local n = way.Seed or math.floor((way.Top or 0) * 997 + 0.5)
	return Rng.new(Rng.seed(n, "fluff", act)):Int(1, count)
end

local function act(number: number, z: number, list: { Any }): Any
	return {
		name = "act " .. number,
		at = z,
		build = function(place: Any, way: Any, at: Any)
			local choice = list[Moments.Force or Moments.Pick(way, number, #list)]
			at.data.play = choice
			choice.build(place, way, at)
		end,
		step = function(place: Any, at: Any, since: number, beat: number, dt: number)
			at.data.play.step(place, at, since, beat, dt)
		end,
	}
end

Moments.List = {
	act(1, 0.22, { fight, count }),
	act(2, 0.5, { sneeze, tail }),
	act(3, 0.78, { comb, mobile }),
}

return Moments
