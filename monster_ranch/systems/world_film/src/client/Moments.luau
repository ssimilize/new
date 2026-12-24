--[[
	Moments of Film City. A flight meets three, one in each act; each act has two, and the height of the flight picks.
	Everything follows the course clock (`since` = seconds until the flyer is there, negative before), in the twelve drawings
	a second of the old film. 22 studs around the way stay free.

		act 1 (0.2)   piano: it falls on the flyer, mouth first     clapper: two boards, one bite, "TAKE 13!"
		act 2 (0.5)   railway: a train around the way, after its smoke     applause: ten gloves
		act 3 (0.8)   iris: closes on the flyer                      projector: its beam is the way
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

type Any = any

local TAU = 2 * math.pi

local Moments = {}
Moments.Say = function(english: string): string -- init.luau puts the player's language here
	return english
end

local PAPER = Color3.fromRGB(244, 239, 226)

-- The old film has twelve pictures a second.
local function drawn(since: number): number
	return math.floor(since * 12 + 0.5) / 12
end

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

-- A title card: the words stand over the thing they announce.
local function title(place: Any, at: Any, words: string, up: number?)
	place.Stage.Fx:Pop(
		Moments.Say(words),
		at.cframe * CFrame.new(0, up or 34, 0),
		{ colour = PAPER, size = 1.15, life = 1 }
	)
end

-- Nothing of the body stands where something big comes.
local function room(place: Any, middle: Vector3, radius: number)
	place:Clear(middle, radius)
end

-- ─── Act 1 ──────────────────────────────────────────────────────────────────────────

local KEYS = 8
local piano = {
	name = "piano",
	build = function(place: Any, _: Any, at: Any)
		room(place, at.cframe.Position, 105)
		-- Its front looks at the flyer.
		at.data.face = at.cframe * CFrame.Angles(0, math.pi, 0)
		at.data.body = place:Put("film/piano", at.data.face, { shadow = false })
		at.data.keys = {}
		for row = -1, 1, 2 do
			for index = 1, KEYS do
				local x = (index - (KEYS + 1) / 2) * 7
				table.insert(at.data.keys, {
					x = x,
					row = row,
					index = index,
					thing = place:Put("film/key", at.data.face, { shadow = false }),
				})
				if index % 4 ~= 0 and index % 4 ~= 3 then
					table.insert(at.data.keys, {
						x = x + 3.5,
						row = row,
						index = index + 0.5,
						thing = place:Put("film/key_black", at.data.face, { shadow = false }),
					})
				end
			end
		end
	end,
	step = function(place: Any, at: Any, since: number)
		if since > 3 or since < -8 then
			return
		end
		if once(at, "title", since, -0.75) then
			title(place, at, "MEANWHILE...", -44)
		end
		if once(at, "fall", since, -1.1) then
			place.Stage.Sound:Play("fall", { at = at.cframe.Position, volume = 0.7 })
		end
		if once(at, "bite", since, 0.42) then
			-- The whole keyboard at once.
			for step = 0, 4, 2 do
				place.Stage.Sound:Note(step, { volume = 0.9, grid = 0.25 })
			end
			place.Stage.Sound:Play("wood", { at = at.cframe.Position })
		end
		local t = drawn(since)
		-- It comes down the way towards the flyer, swinging, and goes on falling behind them.
		local ahead = if t < 0 then -t * 46 else -t * 30
		local swing = math.sin(t * 5) * 0.12 * math.min(1, math.abs(t) * 1.4)
		local cframe = at.data.face * CFrame.new(0, 0, -ahead) * CFrame.Angles(swing * 0.5, 0, swing)
		at.data.body:PivotTo(cframe)
		local shut = soft((t - 0.34) / 0.12)
		for _, key in at.data.keys do
			-- Open: laid back into the throat. A wave runs over them while it falls.
			local wave = math.sin(t * 16 + key.index * 0.8) * 0.16 * (1 - shut)
			local open = 1.75 + wave
			local angle = open * (1 - shut)
			key.thing:PivotTo(
				cframe
					* CFrame.new(key.x, key.row * 27, -2)
					* CFrame.Angles(0, 0, if key.row > 0 then math.pi else 0)
					* CFrame.Angles(-angle, 0, 0)
			)
		end
	end,
}

-- Two clappers like the jaws of a crocodile, 100 studs from tip to tip, close where the flyer was.
local clapper = {
	name = "clapper",
	build = function(place: Any, _: Any, at: Any)
		room(place, at.cframe.Position, 100)
		at.data.parts = {}
		for side = -1, 1, 2 do
			table.insert(at.data.parts, {
				side = side,
				board = place:Put("film/clapper", at.cframe, { scale = 5.4, shadow = false }),
				arm = place:Put("film/clapper_arm", at.cframe, { scale = 5.4, shadow = false }),
			})
		end
	end,
	step = function(place: Any, at: Any, since: number)
		if since > 3 or since < -8 then
			return
		end
		if once(at, "title", since, -0.75) then
			title(place, at, "TAKE 13!", -44)
		end
		if once(at, "clap", since, 0.3) then
			place.Stage.Sound:Play("wood", { at = at.cframe.Position, volume = 1.2, pitch = 0.7 })
			place.Stage.Camera:Kick({ fov = 3 })
			place.Stage.Fx:Burst("impact", at.cframe.Position, { size = 5, colour = PAPER })
		end
		local t = drawn(since)
		local shut = soft((t - 0.16) / 0.14)
		-- Nervous before the clap: it cannot wait.
		local open = 0.62 + 0.05 * math.sin(t * 20)
		for _, row in at.data.parts do
			-- One before the other, each with its hinge on another side.
			local base = at.cframe
				* CFrame.new(0, 0, row.side * -16)
				* CFrame.Angles(0, 0, if row.side > 0 then math.pi else 0)
				* CFrame.new(-58, 0, 0)
			local jaw = open * (1 - shut)
			row.board:PivotTo(base * CFrame.Angles(0, 0, -jaw) * CFrame.new(0, 0, 0))
			row.arm:PivotTo(base * CFrame.Angles(0, 0, jaw))
		end
	end,
}

-- ─── Act 2 ──────────────────────────────────────────────────────────────────────────

local RADIUS = 46 -- of the rails: the smallest ring that leaves the wheels 22 studs of air
local railway = {
	name = "railway",
	build = function(place: Any, _: Any, at: Any)
		room(place, at.cframe.Position, 88)
		for index = 0, 7 do
			place:Put("film/rail", at.cframe * CFrame.Angles(0, 0, index / 8 * TAU), { shadow = false })
		end
		at.data.train = {}
		local angle = 0
		for index, name in { "engine", "wagon", "wagon", "wagon" } do
			table.insert(at.data.train, {
				angle = angle,
				index = index,
				thing = place:Put(
					"film/" .. name,
					at.cframe,
					{ shadow = false, scale = if index == 1 then 0.92 else 0.86 }
				),
			})
			angle -= if index == 1 then 0.56 else 0.4
		end
		-- The smoke is always a little faster than the train. That is the whole story.
		for index = 1, 4 do
			table.insert(at.data.train, {
				angle = 0.62 + index * 0.44,
				index = index,
				smoke = true,
				thing = place:Put("film/smoke", at.cframe, { shadow = false, scale = 0.75 + 0.18 * index }),
			})
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -8 then
			return
		end
		if once(at, "title", since, -0.7) then
			title(place, at, "CATCH THAT SMOKE!", 20)
		end
		for index = 0, 3 do
			if once(at, "chuff" .. index, since, -1.5 + index * 0.5) then
				place.Stage.Sound:Play("breath", { at = at.cframe.Position, volume = 0.8, pitch = 1.4 })
			end
		end
		local t = drawn(since)
		for _, car in at.data.train do
			local a = car.angle + t * 1.7
			local hop = if car.smoke
				then 2 + 3 * math.abs(math.sin((beat + car.index * 0.23) * TAU))
				else 0.5 * math.abs(math.sin((beat * 2 + car.index * 0.3) * TAU))
			-- The rails are the lowest point of the ring turned to angle a; wheels outwards, roofs inwards.
			car.thing:PivotTo(
				at.cframe
					* CFrame.Angles(0, 0, a)
					* CFrame.new(0, -RADIUS + 0.4 + hop, 0)
					* CFrame.Angles(0, 0, math.sin(beat * TAU + car.index) * 0.05)
			)
		end
	end,
}

local GLOVES = 10
local applause = {
	name = "applause",
	build = function(place: Any, _: Any, at: Any)
		room(place, at.cframe.Position, 90)
		at.data.gloves = {}
		for index = 1, GLOVES do
			at.data.gloves[index] = place:Put("film/glove", at.cframe, { scale = 2.8, shadow = false })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -8 then
			return
		end
		if once(at, "title", since, -0.7) then
			title(place, at, "BRAVO!", 20)
		end
		for index = 0, 2 do
			if once(at, "clap" .. index, since, -1 + index * 0.5) then
				place.Stage.Sound:Play("cheer", { at = at.cframe.Position, volume = 0.5 + 0.2 * index })
			end
		end
		-- Pairs that clap on the beat; fingers point at the flyer, more and more of them stretch.
		local clap = math.abs(math.sin(math.floor(beat * 6) / 6 * math.pi))
		for index, glove in at.data.gloves do
			local pair, side = (index - 1) // 2, (index - 1) % 2 * 2 - 1
			local a = pair / (GLOVES / 2) * TAU + 0.3
			local apart = 0.22 + 0.13 * clap
			glove:PivotTo(
				at.cframe
					* CFrame.Angles(0, 0, a + side * apart)
					* CFrame.new(0, 60 - 3 * clap, 0)
					* CFrame.Angles(0, side * -0.4, 0)
					* CFrame.Angles(0, 0, math.pi)
			)
		end
	end,
}

-- ─── Act 3 ──────────────────────────────────────────────────────────────────────────

local BLADES = 12
local AWAY = CFrame.new(0, 0, 40000) -- aside, not below: who falls looks down, and what lies far below is still drawn
local FREE = 25 -- the hole, when it is smallest
local iris = {
	name = "iris",
	build = function(place: Any, _: Any, at: Any)
		room(place, at.cframe.Position, 120)
		at.data.blades = {}
		for index = 1, BLADES do
			at.data.blades[index] = place:Put("film/blade", at.cframe, { shadow = false })
		end
	end,
	step = function(place: Any, at: Any, since: number)
		if since > 3 or since < -8 then
			return
		end
		if once(at, "title", since, -0.6) then
			title(place, at, "THE END?", 14)
		end
		if once(at, "shut", since, -0.05) then
			place.Stage.Sound:Play("whoosh", { at = at.cframe.Position, volume = 0.9 })
		end
		-- Closes until the flyer is through, then springs open: not yet!
		local t = drawn(since)
		local hole = if t < 0 then FREE + 50 * soft(-t / 0.95) else FREE + 80 * soft((t - 0.15) / 0.3)
		-- Before its turn it is not there; then twelve edges swing into a wall.
		if t < -1.35 then
			for _, blade in at.data.blades do
				blade:PivotTo(AWAY)
			end
			return
		end
		local folded = math.pi / 2 * (1 - soft((t + 1.35) / 0.4))
		for index, blade in at.data.blades do
			local a = index / BLADES * TAU
			blade:PivotTo(
				at.cframe
					* CFrame.Angles(0, 0, a + (hole - FREE) * 0.008)
					* CFrame.new(0, hole, (index % 2) * 1.8)
					* CFrame.Angles(0, 0.06 + folded, 0)
			)
		end
	end,
}

-- The projector stands at the end of its own light and films whoever comes.
local projector = {
	name = "projector",
	build = function(place: Any, _: Any, at: Any)
		room(place, at.cframe.Position, 70)
		-- Beside the way, 40 studs off, the light falls along it towards the flyer.
		local look = at.cframe.LookVector
		local side = look:Cross(Vector3.yAxis).Unit
		if side:Dot(at.cframe.Position) > 0 then
			side = -side
		end
		-- It stands 80 studs further and a little aside: the flyer comes up through the light, right at the lens.
		at.data.home = CFrame.lookAt(
			at.cframe.Position + look * 80 + side * 66,
			at.cframe.Position - look * 40
		) * CFrame.Angles(0, math.pi, 0)
		room(place, at.data.home.Position, 70)
		at.data.body = place:Put("film/projector", at.data.home, { scale = 1.3, shadow = false })
		at.data.beam = place:Put("film/beam", at.data.home, { scale = 1.3, shadow = false })
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -8 then
			return
		end
		if once(at, "title", since, -0.7) then
			title(place, at, "STARRING: YOU!", 20)
			place.Stage.Sound:Play("toggle", { at = at.data.home.Position })
		end
		local step = math.floor(beat * 6)
		local shake = CFrame.new(0, (step % 2) * 0.5, 0)
			* CFrame.Angles(0.02 * math.sin(step * 2.1), 0.03 * math.sin(step * 1.3), 0)
		-- The light searches the sky, and finds somebody.
		local search = 1.9 * (1 - soft((drawn(since) + 1.5) / 0.8))
		local home = at.data.home * CFrame.Angles(0, search, 0) * shake
		at.data.body:PivotTo(home)
		at.data.beam:PivotTo(home * CFrame.Angles(0, 0, step * 0.4))
	end,
}

-- ─── Which one ──────────────────────────────────────────────────────────────────────

-- By the seed of the flight; a way without one is told apart by its height. All who watch it see the same.
function Moments.Pick(way: Any, act: number, count: number): number
	local n = way.Seed or math.floor((way.Top or 0) * 997 + 0.5)
	return Rng.new(Rng.seed(n, "film", act)):Int(1, count)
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
	act(1, 0.22, { piano, clapper }),
	act(2, 0.5, { railway, applause }),
	act(3, 0.78, { iris, projector }),
}

return Moments
