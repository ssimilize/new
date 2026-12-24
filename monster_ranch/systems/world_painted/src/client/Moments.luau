--[[
	Moments of the Painted Forest: three on every flight, each of them one of two. Which one follows from the flight itself,
	so it is the same for everybody who watches.

		0.22   the fox, or the fireflies     0.5   the picture, or the paper birds     0.8   the deer, or the wave

	Everything follows `since` (seconds until the flyer is there). 22 studs around the way stay free, or are free when
	the flyer comes; canvas is soft. Moments.Force = 1 or 2 picks for scenes and specs.
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Season = require(script.Parent.Season)

type Any = any

local TAU = 2 * math.pi
local V = Vector3.new

local Moments = { Force = nil :: number? }

local function colour(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end
local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
-- Level, square to the way, on the side of the tower.
local function inward(at: Any): Vector3
	local side = at.cframe.LookVector:Cross(Vector3.yAxis).Unit
	return if side:Dot(at.cframe.Position) > 0 then -side else side
end
-- A frame on the way that does not lean: y up along the way's back, looks along the way.
local function straight(at: Any): CFrame
	return CFrame.lookAt(at.cframe.Position, at.cframe.Position + at.cframe.LookVector)
end
local function speed(way: Any, at: Any): number
	return (way:Up(at.t + 0.05).Position - way:Up(at.t - 0.05).Position).Magnitude / 0.1
end
local function near(since: number): boolean
	return since < 5 and since > -9
end

-- ─── The fox: she holds her own tail like a brush and paints a tunnel around the way, just ahead of the flyer ──
local TONES = { 0xFF5A3C, 0xFF9A2E, 0xFFD23E, 0x62C95A, 0x3E9BEA, 0x8A6BE0 }
local FOX = 1.15 -- how large she is
local STROKES, STEP = 14, 14 -- pieces of a sixth of a round, studs along the way from one to the next
local brush = {
	name = "fox",
	build = function(place: Any, way: Any, at: Any)
		local data = at.data
		data.way, data.t, data.speed = way, at.t, speed(way, at)
		data.brush = place:Put("painted/fox_body", at.cframe, { shadow = false, scale = FOX })
		data.face = place:Put("painted/fox_head", at.cframe, { shadow = false, scale = 0.46 * FOX })
		data.strokes = {}
		-- Where the paint waits: nobody looks into the trunk.
		data.pot = CFrame.new(0, place.Floor + 180, 0)
		for index = 1, STROKES do
			local s = (index - STROKES / 2) * STEP
			local on = way:Ahead(at.t, s)
			data.strokes[index] = {
				thing = place:Put("painted/stroke", data.pot, {
					shadow = false,
					scale = 0.1,
					colour = colour(TONES[(index - 1) % #TONES + 1]),
				}),
				-- Its axis z lies along the way; the next one goes on where it ends.
				cframe = on * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(0, 0, index * math.pi / 3),
				s = s,
			}
		end
	end,
	step = function(place: Any, at: Any, since: number, _: number)
		if not near(since) then
			return
		end
		local data = at.data
		-- The brush is less than half a second ahead of the flyer.
		local head = since * data.speed + 0.4 * data.speed
		local first, last = data.strokes[1].s, data.strokes[STROKES].s
		for index, one in data.strokes do
			if not one.laid and head > one.s then
				one.laid = true
				place:Drop(one.thing)
				one.thing = place:Put("painted/stroke", one.cframe, {
					shadow = false,
					colour = colour(TONES[(index - 1) % #TONES + 1]),
				})
				local tip = (one.cframe * CFrame.new(54, 0, 0)).Position
				place.Stage.Fx:Burst(
					"paint",
					tip,
					{ colour = colour(TONES[(index - 1) % #TONES + 1]), size = 2.6 }
				)
				if index % 6 == 1 then -- fourteen strokes in a second: only some are heard
					place.Stage.Sound:Play("whoosh", { at = tip, pitch = 0.8 + index * 0.06, volume = 0.7 })
				end
			end
		end
		-- Where its tip is on the screw line of the strokes.
		local s = math.clamp(head, first - 60, last + 26)
		local turn = (s / STEP + STROKES / 2) * math.pi / 3
		local on = data.way:Ahead(data.t, s) * CFrame.Angles(0, math.pi, 0)
		local out = on:VectorToWorldSpace(V(math.cos(turn), math.sin(turn), 0))
		local along = on:VectorToWorldSpace(V(-math.sin(turn), math.cos(turn), 0))
		local far = 41 + 60 * smooth((head - last - 26) / 120) + 60 * smooth((first - 20 - head) / 60)
		local tip = on.Position + out * far
		-- She hangs outside of the way and leans back from where the paint goes; her face looks at the one who comes.
		local up = (out - along * 0.45 + Vector3.yAxis * 0.35).Unit
		local body = CFrame.lookAt(tip, tip + on.LookVector, up) * CFrame.Angles(0, math.pi, 0)
		data.brush:PivotTo(body)
		local neck = body * CFrame.new(0, 100 * FOX, 0)
		local want = neck:PointToObjectSpace(place:Eye())
		data.face:PivotTo(
			neck
				* CFrame.Angles(0, math.clamp(math.atan2(want.X, want.Z), -0.7, 0.7), 0)
				* CFrame.Angles(0.25, 0, 0.12 * math.sin(since * 9))
		)
	end,
}

-- ─── Fireflies: a crowd without a plan, then a cat's face as big as a house, and one flies through its mouth ─────
local CAT: { { at: Vector3, size: number, colour: number, eye: number? } } = {}
do
	local GOLD, MINT, ROSE = 0xFFF0C0, 0x9CFFD8, 0xFF9CB8
	local function add(x: number, y: number, size: number, tone: number, eye: number?)
		table.insert(CAT, { at = V(x, y, 0), size = size, colour = tone, eye = eye })
	end
	-- Half of the outline, from the chin to between the ears; the other half is its mirror.
	local HALF = { { 14, -50 }, { 40, -40 }, { 57, -14 }, { 60, 16 }, { 60, 62 }, { 36, 47 }, { 13, 45 } }
	for _, side in { -1, 1 } do
		for _, p in HALF do
			add(side * p[1], p[2], 1.35, GOLD)
		end
		-- Eyes: upright, three deep.
		for k = -1, 1 do
			add(side * 30, 27 + k * 5.5, if k == 0 then 2.5 else 1.8, MINT, side)
		end
		-- Ends of the whiskers.
		add(side * 80, 4, 1, GOLD)
		add(side * 80, -18, 1, GOLD)
	end
	-- An open mouth: the way goes through it.
	for i = 0, 8 do
		local a = i / 9 * TAU + 0.35
		add(math.cos(a) * 25, math.sin(a) * 24 - 2, 1.5, ROSE)
	end
end
local DUSK = {
	exposure = -0.55,
	bright = 1,
	tint = colour(0xB4C0FF),
	colour = 0.1,
	bloom = 0.9,
	bloomFrom = 0.9,
	shade = colour(0x5C5FA8),
	wash = 0.75,
	top = colour(0x16204E),
	high = colour(0x2A3C7C),
	low = colour(0x5A5FA6),
	ground = colour(0x2A3566),
	air = colour(0x3C4A8C),
	stars = 1,
}
local fireflies = {
	name = "fireflies",
	build = function(place: Any, _: Any, at: Any)
		local data = at.data
		data.frame = straight(at) * CFrame.Angles(0, math.pi, 0)
		place:Own(function()
			if data.dusk then
				data.dusk:Release(0.35)
				data.dusk = nil
			end
		end)
		data.flies = {}
		for index, one in CAT do
			data.flies[index] = place:Put(
				"painted/firefly",
				data.frame,
				{ shadow = false, scale = one.size, colour = colour(one.colour) }
			)
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if not near(since) then
			return
		end
		local data = at.data
		local form = smooth((since + 3.6) / 1.1) * (1 - smooth((since - 0.25) / 0.7))
		-- Dusk falls, or nobody would see them.
		if since < -0.15 and place:Eye().Y > place.Floor + 6 then
			data.dusk = data.dusk or place.Stage.Light:Push("painted.dusk", DUSK, 0.35)
		elseif data.dusk then
			data.dusk:Release(0.35)
			data.dusk = nil
		end
		-- When all are in their places, the line between them lights up.
		if form > 0.97 and since < 0.25 and place:Eye().Y > place.Floor + 6 then
			if not data.line then
				data.line = place:Put("painted/cat_line", data.frame, { shadow = false })
				place.Stage.Sound:Play("bell", { at = data.frame.Position, pitch = 1.5, volume = 0.7 })
			end
		elseif data.line then
			place:Drop(data.line)
			data.line = nil
			place.Stage.Sound:Play("purr", { at = data.frame.Position, volume = 0.8 })
		end
		-- It winks.
		local wink = since > -1.1 and since < -0.55
		for index, fly in data.flies do
			local seed = index * 2.399
			local r = 58 + 34 * math.sin(seed * 3)
			local wild = V(
				math.cos(seed + beat * 0.32) * r,
				math.sin(seed * 1.7 + beat * 0.27) * r,
				math.sin(seed * 2.3 + beat * 0.4) * 46 - 20
			)
			local own = CAT[index].at
			if wink and CAT[index].eye == 1 then
				-- A line where the eye was.
				own = V(30 + (own.Y - 27) * 1.6, 25, 0)
			end
			local spot = wild:Lerp(own, form)
				+ V(math.sin(beat * 2 + seed), math.cos(beat * 2.3 + seed), 0) * (1.2 + 2 * (1 - form))
			-- Nobody flies into the flyer's face.
			local flat = math.sqrt(spot.X * spot.X + spot.Y * spot.Y)
			if flat < 24 then
				spot = V(spot.X * 24 / math.max(flat, 1), spot.Y * 24 / math.max(flat, 1), spot.Z)
			end
			fly:PivotTo(data.frame * CFrame.new(spot) * CFrame.Angles(0, 0, 0.5 * math.sin(beat * 6 + seed)))
		end
	end,
}

-- ─── The picture: it hangs in the way and shows spring. Whoever tears through it is in it ───────────────────
local picture = {
	name = "picture",
	build = function(place: Any, _: Any, at: Any)
		local data = at.data
		data.frame = straight(at)
		for side = -1, 1, 2 do
			place:Clear(data.frame * V(side * 46, 0, 0), 60)
		end
		-- As made it lies on its back; here it stands and looks at the one who comes.
		data.stand = data.frame * CFrame.Angles(math.pi / 2, 0, 0)
		data.thing = place:Put("painted/picture", data.stand, { shadow = false, scale = 1.15 })
		data.guests = {}
		for index, name in { "painted/cub", "painted/hedgehog" } do
			data.guests[index] = place:Put(name, data.frame, { shadow = false, scale = 1.9 })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if not near(since) then
			return
		end
		local data = at.data
		if since > -0.06 and not data.torn then
			data.torn = true
			place:Drop(data.thing)
			data.thing = place:Put("painted/picture_torn", data.stand, { shadow = false, scale = 1.15 })
			Season.Turn(place, 2)
			local fx = place.Stage.Fx
			for index = 0, 3 do
				local a = index / 4 * TAU
				local spot = (data.frame * CFrame.new(math.cos(a) * 26, math.sin(a) * 26, -24)).Position
				fx:Burst("petals", spot, { size = 7, colour = colour(0xFF9CC4) })
			end
			place.Stage.Sound:Play("rip", { at = at.cframe.Position, volume = 1 })
			place.Stage.Sound:Play("bell", { at = at.cframe.Position, pitch = 1.3, volume = 0.5 })
		end
		local shake = if data.torn then 0.12 * math.exp(-since * 1.6) * math.sin(since * 16) else 0
		data.thing:PivotTo(
			data.stand
				* CFrame.Angles(shake + 0.02 * math.sin(beat * math.pi / 4), 0, 0.02 * math.sin(beat * 0.7))
		)
		-- The painter was not quite done with it.
		local face = data.frame * CFrame.Angles(0, math.pi, 0)
		data.guests[1]:PivotTo(
			face * CFrame.new(82, 10 + 3 * math.sin(beat * math.pi / 2), 6) * CFrame.Angles(0, -0.5, 0.1)
		)
		data.guests[2]:PivotTo(
			face
				* CFrame.new(-84 + 4 * math.sin(beat), -24 + 5 * math.cos(beat * 0.8), 6)
				* CFrame.Angles(0, 0.9, 0.12 * math.sin(beat))
		)
	end,
}

-- ─── Paper birds: one as big as a plane, small ones around it, all of them folded from old pictures ─────────────
local birds = {
	name = "birds",
	build = function(place: Any, way: Any, at: Any)
		local data = at.data
		data.way, data.t, data.speed, data.side = way, at.t, speed(way, at), inward(at)
		place:Clear(at.cframe.Position + data.side * 70, 70)
		data.birds = {}
		for index = 1, 1 + place:Few(12) do
			local scale = if index == 1 then 3.4 else 1.1 + 0.25 * (index % 3)
			local tone = colour(({ 0xFFFFFF, 0xFF7A5C, 0xFFD24A, 0x5FB4F0, 0x7FD89A })[index % 5 + 1])
			local function piece(name: string): Any
				return place:Put(name, at.cframe, { shadow = false, scale = scale, colour = tone })
			end
			data.birds[index] = {
				scale = scale,
				body = piece("painted/crane"),
				left = piece("painted/crane_wing"),
				right = piece("painted/crane_wing"),
			}
		end
		data.rider = place:Put("painted/cub", at.cframe, { shadow = false, scale = 1.7 })
	end,
	step = function(_: Any, at: Any, since: number, beat: number)
		if not near(since) then
			return
		end
		local data = at.data
		for index, bird in data.birds do
			local cframe
			local flap
			if index == 1 then
				-- The big one: the same way as the flyer, slower, one overtakes it.
				local on = data.way:Ahead(data.t, since * data.speed * 0.5 + 26)
				local spot = on.Position + data.side * 80 - on.UpVector * 18
				flap = 0.42 * math.sin(beat * math.pi / 2)
				cframe = CFrame.lookAt(spot, spot - on.LookVector - data.side * 0.25, on.UpVector)
					* CFrame.new(0, -5 * math.cos(beat * math.pi / 2), 0)
			else
				-- The small ones cross the way in a ring, before and behind.
				local s = since * data.speed * 0.55 + (index - 7) * 24
				local on = data.way:Ahead(data.t, s)
				local a = index * 1.9 + since * (if index % 2 == 0 then 0.5 else -0.4)
				local r = 50 + 5 * (index % 3)
				local spot = (on * CFrame.new(math.cos(a) * r, math.sin(a) * r, 0)).Position
				flap = 0.6 * math.sin(beat * math.pi + index)
				cframe = CFrame.lookAt(spot, spot - on.LookVector, on.UpVector)
			end
			bird.body:PivotTo(cframe)
			local joint = cframe * CFrame.new(0, 0.8 * bird.scale, 0)
			bird.right:PivotTo(joint * CFrame.Angles(0, 0, 0.35 + flap))
			bird.left:PivotTo(joint * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(0, 0, 0.35 + flap))
			if index == 1 then
				data.rider:PivotTo(cframe * CFrame.new(0, 10, 0) * CFrame.Angles(0.1 * flap, 0, 0.12 * flap))
			end
		end
	end,
}

-- ─── The deer: a hundred studs, bare antlers around the way; they blossom when somebody flies through ──────────
local DEER = 1.05
local deer = {
	name = "deer",
	build = function(place: Any, _: Any, at: Any)
		local data = at.data
		local look = at.cframe.LookVector
		local flat = V(look.X, 0, look.Z).Unit
		-- It bows its head: antlers in a plane across the way; the middle of their room is on the way.
		local lean = CFrame.lookAt(Vector3.zero, -(flat * 0.15 + look * 0.85).Unit)
			* CFrame.Angles(0, math.pi, 0)
		data.lean = lean
		data.root = CFrame.new(at.cframe.Position) * lean * CFrame.new(0, -46 * DEER, 0)
		-- lean: +z looks at the one who comes.
		local joint = (data.root * CFrame.new(0, -12 * DEER, -5 * DEER)).Position
		data.joint = joint
		local body = CFrame.lookAt(Vector3.zero, flat)
		data.body = CFrame.new(joint) * body * CFrame.new(0, -88 * DEER, -34 * DEER)
		place:Clear((data.body * CFrame.new(0, 40, 0)).Position, 74)
		place:Clear(at.cframe.Position, 72)
		place:Put("painted/deer", data.body, { shadow = false, scale = DEER })
		place:Put("painted/isle", data.body, { shadow = false, scale = 2.1, colour = colour(0xDCE9FF) })
		data.head =
			place:Put("painted/deer_head", CFrame.new(joint) * body, { shadow = false, scale = DEER * 1.15 })
		data.antlers = place:Put("painted/antlers", data.root, { shadow = false, scale = DEER })
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if not near(since) then
			return
		end
		local data = at.data
		if since > -0.75 and not data.bloom then
			data.bloom = true
			place:Drop(data.antlers)
			data.antlers = place:Put("painted/antlers_bloom", data.root, { shadow = false, scale = DEER })
			for index = 0, 3 do
				local x, y = (index % 2 * 2 - 1) * 44, 24 + 44 * (index // 2)
				place.Stage.Fx:Burst(
					"petals",
					(data.root * CFrame.new(x, y, 0)).Position,
					{ size = 6, colour = colour(0xFF9CC4) }
				)
			end
			place.Stage.Sound:Play("rustle", { at = data.joint, pitch = 0.8, volume = 1 })
			place.Stage.Sound:Play("bell", { at = data.joint, pitch = 0.9, volume = 0.5 })
		end
		-- Antlers and head breathe together; a nod for whoever has passed.
		local nod = 0.03 * math.sin(beat * math.pi / 4) + 0.1 * math.exp(-((since - 0.9) * 2) ^ 2)
		local turn = data.root * CFrame.new(0, 0, 0) * CFrame.Angles(nod, 0, 0)
		data.antlers:PivotTo(turn)
		data.head:PivotTo(turn * CFrame.new(0, -12 * DEER, -5 * DEER) * CFrame.Angles(0.12, 0, 0))
	end,
}

-- ─── The great wave: it rises beside the way, bends over it, and one flies through while it breaks ────────────────
local WAVE = 1.25
local wave = {
	name = "wave",
	build = function(place: Any, _: Any, at: Any)
		local data = at.data
		-- Along the way; its foot is on the outer side, its claws come down on the inner one.
		data.frame = straight(at) * CFrame.Angles(0, math.pi, 0)
		place:Clear(at.cframe.Position, 100)
		data.wave = place:Put("painted/wave", data.frame, { shadow = false, scale = WAVE })
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if not near(since) then
			return
		end
		local data = at.data
		-- It rolls towards the one who comes, stands for the moment they are in it, and breaks behind them.
		local roll = 1.9 * (1 - smooth((since + 2.6) / 2.4)) - 2.6 * smooth((since - 0.12) / 0.9) ^ 1.4
		local sink = 60 * smooth((since - 0.5) / 1.2)
		data.wave:PivotTo(
			data.frame
				* CFrame.new(0, -sink, 0)
				* CFrame.Angles(0, 0, roll + 0.05 * math.sin(beat * math.pi / 2))
		)
		if since > -0.1 and not data.wet then
			data.wet = true
			local fx = place.Stage.Fx
			fx:Burst("splash", at.cframe.Position, { size = 9, colour = colour(0xBFE9FF) })
			fx:Wave(at.cframe.Position, { size = 8, normal = at.cframe.LookVector })
			for index = 0, 2 do
				local a = 0.4 + index * 0.9
				fx:Burst(
					"splash",
					(data.frame * CFrame.new(math.cos(a) * 60, math.sin(a) * 60, 10)).Position,
					{ size = 7, colour = colour(0xFFFFFF) }
				)
			end
			place.Stage.Sound:Play("splash", { at = at.cframe.Position, pitch = 0.6, volume = 1 })
		end
	end,
}

-- By the seed of the flight; a way without one is told apart by its height. All who watch it see the same.
function Moments.Pick(way: Any, act: number, count: number): number
	local n = way.Seed or math.floor((way.Top or 0) * 997 + 0.5)
	return Rng.new(Rng.seed(n, "painted", act)):Int(1, count)
end

local function either(name: string, at: number, act: number, list: { Any }): Any
	return {
		name = name,
		at = at,
		build = function(place: Any, way: Any, spot: Any)
			local pick = list[Moments.Force or Moments.Pick(way, act, #list)]
			spot.data.pick = pick
			pick.build(place, way, spot)
		end,
		step = function(place: Any, spot: Any, since: number, beat: number, dt: number)
			spot.data.pick.step(place, spot, since, beat, dt)
		end,
	}
end

Moments.List = {
	either("fox or fireflies", 0.22, 1, { brush, fireflies }),
	either("picture or birds", 0.5, 2, { picture, birds }),
	either("deer or wave", 0.8, 3, { deer, wave }),
}

return Moments
