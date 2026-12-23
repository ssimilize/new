--[[
	Moments of Foil Fair: three on every flight, each of them one of two. Which one follows from the flight itself, so it
	is the same for everybody who watches.

		0.22   the big wheel, or the cannon       0.5   the train, or the parade       0.8   the mirror ball, or the claws

	Everything follows `since` (seconds until the flyer is there). 22 studs around the way stay free, or are free when
	the flyer comes. Moments.Force = 1 or 2 picks for scenes and specs.
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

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
-- A frame on the way that does not lean: x away from the tower, y up along the way's back, looks along the way.
local function straight(at: Any): CFrame
	return CFrame.lookAt(at.cframe.Position, at.cframe.Position + at.cframe.LookVector)
end
local function near(since: number): boolean
	return since < 5 and since > -9
end

-- ─── The big wheel: its cabins are pets, and between two spokes there is just room ────
local wheel = {
	name = "wheel",
	build = function(place: Any, _: Any, at: Any)
		local look, side = at.cframe.LookVector, inward(at)
		local flat = V(look.X, 0, look.Z).Unit
		local hub = at.cframe.Position + side * 54
		place:Clear(hub, 104)
		local data = at.data
		data.hub = CFrame.lookAt(hub, hub + look:Lerp(flat, 0.2))
		local gap = data.hub:PointToObjectSpace(at.cframe.Position)
		data.phase = math.atan2(gap.Y, gap.X) + TAU / 12
		data.wheel = place:Put("foil/wheel", data.hub, { shadow = false })
		data.cabins = {}
		local names = { "foil/head_cat", "foil/head_bear", "foil/head_bunny" }
		for index = 1, 9 do
			data.cabins[index] = place:Put(names[index % 3 + 1], data.hub, { shadow = false, scale = 0.85 })
		end
		-- The cabins look at whoever comes.
		data.face = CFrame.lookAt(Vector3.zero, flat:Lerp(look, 0.55))
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if not near(since) then
			return
		end
		place:Say(at, since, -1.3, "creak", { pitch = 0.8 })
		local data = at.data
		local turn = data.phase + since * 0.42
		data.wheel:PivotTo(data.hub * CFrame.Angles(0, 0, turn))
		for index, cabin in data.cabins do
			local a = turn + index / #data.cabins * TAU
			local spot = (data.hub * CFrame.new(math.cos(a) * 88, math.sin(a) * 88, 11)).Position
			cabin:PivotTo(
				CFrame.new(spot)
					* data.face
					* CFrame.Angles(0, 0, 0.16 * math.sin(beat * math.pi / 2 + index))
			)
		end
	end,
}

-- ─── The cannon: every beat an animal flies over the way, and is delighted ────────────
local SHOTS = { "foil/dog", "foil/bunny", "foil/elephant", "foil/lion", "foil/dog" }
local cannon = {
	name = "cannon",
	build = function(place: Any, _: Any, at: Any)
		local side = inward(at)
		local data = at.data
		data.frame = straight(at)
		data.muzzle = data.frame * CFrame.new(0, 0, -64)
		local stand = data.muzzle.Position + side * 74
		place:Clear(stand, 62)
		-- Its barrel points over the way.
		data.stand = CFrame.lookAt(stand, stand + side * 0.72 - data.frame.UpVector * 0.5 + V(0, -0.1, 0))
		data.gun = place:Put("foil/cannon", data.stand, { shadow = false, scale = 1.45 })
		data.shots = {}
		for index, name in SHOTS do
			data.shots[index] = {
				thing = place:Put(name, data.stand, { shadow = false, scale = 1.5 }),
				at = -2.4 + index * 0.5,
			}
		end
		data.out = -side
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if not near(since) then
			return
		end
		local data = at.data
		local kick = 0
		for index, shot in data.shots do
			local u = (since - shot.at) / 1.7
			if u > 0 and not shot.fired and u < 0.3 then
				shot.fired = true
				local mouth = data.stand * CFrame.new(0, 0, 40)
				place.Stage.Fx:Burst("confetti", mouth.Position, { size = 4 })
				place.Stage.Sound:Play("whoosh", { at = mouth.Position, pitch = 0.7, volume = 0.7 })
			end
			if u <= 0 then
				-- They wait inside the mast.
				shot.thing:PivotTo(CFrame.new(0, place.Floor + 160 + index * 40, 0))
			else
				kick = math.max(kick, math.exp(-u * 9))
				local at2 = data.stand.Position
					+ data.out * (30 + u * 150)
					+ data.frame.UpVector * (22 + 46 * math.sin(math.min(u, 1.3) * math.pi * 0.8))
					- data.frame.LookVector * (index % 2 * 8)
				shot.thing:PivotTo(
					CFrame.new(at2)
						* CFrame.lookAt(Vector3.zero, data.frame.LookVector)
						* CFrame.Angles(beat * 2.2 + index, 0, u * 5)
				)
			end
		end
		data.gun:PivotTo(
			data.stand * CFrame.new(0, 0, -7 * kick) * CFrame.Angles(0.06 * math.sin(beat * math.pi), 0, 0)
		)
	end,
}

-- ─── The train: for four beats it winds around the flyer, then the rails end ──────────
local REACH = 235 -- studs of rail before and behind
local function helix(data: Any, s: number): Vector3
	local x = s / REACH
	local a = data.start + x * math.pi * 1.25
	local r = 37 + 17 * math.min(x * x, 1.6)
	local mid = data.way:Ahead(data.t, s)
	return (mid * CFrame.new(math.cos(a) * r, math.sin(a) * r, 0)).Position
end
local train = {
	name = "train",
	build = function(place: Any, way: Any, at: Any)
		local data = at.data
		data.way, data.t = way, at.t
		data.start = math.rad(200)
		data.speed = (way:Up(at.t + 0.05).Position - way:Up(at.t - 0.05).Position).Magnitude / 0.1
		data.rail = function(s: number): CFrame
			local here = helix(data, s)
			local mid = way:Ahead(at.t, s).Position
			local along = (helix(data, s + 4) - helix(data, s - 4)).Unit
			-- Heads towards the flyer: this is a loop.
			return CFrame.lookAt(here, here - along, mid - here)
		end
		-- Always one piece length apart, however the way bends.
		local s, count = -REACH, 0
		while s < REACH and count < 22 do
			place:Put("foil/rail", data.rail(s), { shadow = false })
			s += 32 * 8 / (helix(data, s + 20) - helix(data, s + 12)).Magnitude
			count += 1
		end
		data.cars = {}
		for index = 1, 5 do
			data.cars[index] = place:Put("foil/car", at.cframe, {
				shadow = false,
				scale = 1.1,
				colour = colour(({ 0xFF7ABF, 0x62DCFF, 0xFFD25A, 0xA2F47E, 0xC39BFF })[index]),
			})
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if not near(since) then
			return
		end
		local data = at.data
		place:Say(at, since, -2.4, "chuff")
		-- The first car comes to the end of the rails.
		place:Say(at, since, (REACH - 65) / data.speed, "cheer", { at = data.rail(REACH - 6).Position })
		for index, car in data.cars do
			local s = since * data.speed + 72 - index * 13
			if s < REACH - 6 then
				car:PivotTo(
					data.rail(math.max(s, -REACH + 70 - index * 13))
						* CFrame.new(0, 0.6 + 0.5 * math.abs(math.sin(beat * math.pi + index)), 0)
						-- They sit backwards: that is much worse, and one sees them scream.
						* CFrame.Angles(0, math.pi, 0)
				)
			else
				-- Nobody had finished building here. Weeeee!
				local over = (s - REACH + 6) / data.speed
				local edge = data.rail(REACH - 6)
				local spot = edge.Position
					- edge.LookVector * over * 170
					- edge.UpVector * (over * 34)
					- V(0, 55 * over * over, 0)
				car:PivotTo(
					CFrame.new(spot)
						* edge.Rotation
						* CFrame.Angles(over * (2 + index % 3), 0, over * (index % 2 * 4 - 2))
				)
			end
		end
	end,
}

-- ─── The parade: a hippo sings, lions drum, and all of them fly ──────────────────────
local DIVA = 1.15 -- scale of the singer
local parade = {
	name = "parade",
	build = function(place: Any, way: Any, at: Any)
		local data = at.data
		local side = inward(at)
		data.way, data.t = way, at.t
		data.speed = (way:Up(at.t + 0.05).Position - way:Up(at.t - 0.05).Position).Magnitude / 0.1
		data.side = side
		place:Clear(at.cframe.Position + side * 60, 76)
		data.diva = place:Put("foil/diva", at.cframe, { shadow = false, scale = DIVA })
		data.jaw = place:Put("foil/diva_jaw", at.cframe, { shadow = false, scale = DIVA })
		data.band = {}
		for index, name in
			{ "foil/lion", "foil/octopus", "foil/lion", "foil/moth", "foil/lion", "foil/heart" }
		do
			data.band[index] = place:Put(name, at.cframe, { shadow = false, scale = 1.35 })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if not near(since) then
			return
		end
		local data = at.data
		-- They fly the same way, half as fast: one overtakes them and sees every tooth.
		local function spot(ahead: number, out: number, up: number, share: number): CFrame
			local on = data.way:Ahead(data.t, since * data.speed * 0.45 + ahead)
			local here = on.Position + data.side * out + V(0, up, 0)
			local eye = place:Eye() - here
			local flat = V(eye.X, eye.Y * share, eye.Z)
			-- Upright for the camera, not for the ground.
			return CFrame.lookAt(here, here - (if flat.Magnitude > 1 then flat else V(0, 0, 1)), on.UpVector)
		end
		local hop = math.abs(math.sin(beat * math.pi / 2))
		local diva = spot(58, 66, -58 + 5 * hop, 1.1)
			* CFrame.Angles(0.2, 0, 0.09 * math.sin(beat * math.pi / 2))
		data.diva:PivotTo(diva)
		place:Say(at, since, -1.4, "proud", { at = diva.Position, pitch = 0.7 })
		place:Say(at, since, 0.2, "proud", { at = diva.Position, pitch = 1.05 })
		-- A long high note on every fourth beat.
		local note = if beat % 4 > 2
			then 0.5 + 0.06 * math.sin(beat * 40)
			else 0.14 + 0.26 * math.abs(math.sin(beat * math.pi))
		data.jaw:PivotTo(diva * CFrame.new(0, 12 * DIVA, 4 * DIVA) * CFrame.Angles(note, 0, 0))
		for index, one in data.band do
			local a = index / #data.band * TAU + since * 0.3
			local cframe = spot(
				34 + 26 * math.sin(a),
				-44 - 8 * math.cos(a),
				34 * math.cos(a) + 5 * math.abs(math.sin(beat * math.pi + index)),
				0.8
			)
			one:PivotTo(cframe * CFrame.Angles(0, 0, 0.14 * math.sin(beat * math.pi + index)))
		end
	end,
}

-- ─── The mirror ball: too big, right in the way, and it opens like an egg ──────────────
local GUESTS = { "foil/bunny", "foil/dog", "foil/elephant" }
local ball = {
	name = "mirrorball",
	build = function(place: Any, _: Any, at: Any)
		local data = at.data
		data.frame = straight(at)
		for side = -1, 1, 2 do
			place:Clear(data.frame * V(side * 62, 0, 0), 66)
		end
		data.halves, data.guests, data.beams = {}, {}, {}
		for index = 1, 2 do
			data.halves[index] = place:Put("foil/ball", data.frame, { shadow = false })
			for k, name in GUESTS do
				table.insert(data.guests, {
					thing = place:Put(name, data.frame, { shadow = false, scale = 1.25 }),
					half = index,
					a = k / 3 * TAU + index,
				})
			end
		end
		for index = 1, place:Few(6) do
			data.beams[index] = place:Put("foil/beam", data.frame, {
				shadow = false,
				colour = colour(({ 0xFF8AD0, 0x9DF1FF, 0xFFE27A, 0xC9A0FF })[index % 4 + 1]),
			})
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if not near(since) then
			return
		end
		place:Say(at, since, -1.2, "shatter", { volume = 0.6 })
		local data = at.data
		local open = smooth((since + 1.2) / 0.55) * (1 - smooth((since - 1.4) / 0.8))
		local whirl = beat * 0.12
		for index, half in data.halves do
			local cframe = data.frame
				* CFrame.Angles(0, if index == 1 then 0 else math.pi, 0)
				* CFrame.new(61 * open, 0, 0)
				-- Both open towards the one who comes.
				* CFrame.Angles(0, math.rad(if index == 1 then 44 else -44) * open, 0)
			half:PivotTo(cframe * CFrame.Angles(whirl * (if index == 1 then 1 else -1), 0, 0))
			for _, guest in data.guests do
				if guest.half == index then
					local a = guest.a + beat * 0.3
					local hop = 3 * math.abs(math.sin(beat * math.pi + guest.a))
					local spot = cframe * V(27 - hop, 17 * math.sin(a), 17 * math.cos(a))
					local out = -cframe.RightVector
					guest.thing:PivotTo(
						CFrame.lookAt(spot, spot - out, data.frame.UpVector)
							* CFrame.Angles(0, 0, 0.3 * math.sin(beat * math.pi + guest.a))
							* CFrame.new(0, -7, 0)
					)
				end
			end
		end
		for index, beam in data.beams do
			local a = index / #data.beams * TAU + beat * 0.22
			local lean = 0.5 + 0.35 * math.sin(beat * 0.4 + index * 2)
			beam:PivotTo(
				data.frame
					* CFrame.Angles(0, 0, a)
					* CFrame.new(0, 48 + 20 * open, 0)
					* CFrame.Angles(-math.pi / 2 - lean, 0, 0)
			)
		end
	end,
}

-- ─── The claws of a prize machine. The prize is the flyer ────────────────────────────
local claws = {
	name = "claws",
	build = function(place: Any, way: Any, at: Any)
		local data = at.data
		data.way, data.t, data.side = way, at.t, inward(at)
		data.speed = (way:Up(at.t + 0.05).Position - way:Up(at.t - 0.05).Position).Magnitude / 0.1
		data.claws = {}
		for index = 1, 5 do
			local a = index * 0.618 * TAU
			data.claws[index] = {
				thing = place:Put("foil/claw", at.cframe, { shadow = false, scale = 1.5 }),
				s = index * 46 - 130,
				a = a,
			}
		end
		data.prize = place:Put("foil/head_bear", at.cframe, { shadow = false, scale = 1.5 })
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if not near(since) then
			return
		end
		local data = at.data
		for index, claw in data.claws do
			local on = data.way:Ahead(data.t, claw.s)
			-- When is the flyer beside it? Just then it snaps, always a little too late.
			local late = since - claw.s / data.speed
			local grab = math.exp(-((late - 0.12) * 3.2) ^ 2)
			local flat = V(math.cos(claw.a), 0, math.sin(claw.a))
			local r = 90 - 18 * grab
			local tip = on.Position + flat * r + V(0, 34 - 46 * grab, 0)
			-- Its cable goes up; its hook, 105 below the pivot, leans in.
			local cframe = CFrame.new(tip + V(0, 105, 0))
				* CFrame.Angles(0, math.atan2(-on.LookVector.X, -on.LookVector.Z), 0)
				* CFrame.Angles(
					0.03 * math.sin(beat * math.pi / 2 + index) - 0.05 * grab,
					0.35 * math.sin(beat * 0.5 + index) * (1 - grab),
					0
				)
			claw.thing:PivotTo(cframe)
			if index % 2 == 1 then -- all five would be a rattle
				place:Say(at, since, claw.s / data.speed + 0.12, "clank", { at = tip })
			end
			if index == 4 then
				-- This one has already caught somebody, who thinks it is a lift.
				data.prize:PivotTo(
					cframe * CFrame.new(0, -113, 0) * CFrame.Angles(0, 0, 0.2 * math.sin(beat * math.pi))
				)
			end
		end
	end,
}

-- By the seed of the flight; a way without one is told apart by its height. All who watch it see the same.
function Moments.Pick(way: Any, act: number, count: number): number
	local n = way.Seed or math.floor((way.Top or 0) * 997 + 0.5)
	return Rng.new(Rng.seed(n, "foil", act)):Int(1, count)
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
	either("wheel or cannon", 0.22, 1, { wheel, cannon }),
	either("train or parade", 0.5, 2, { train, parade }),
	either("mirror ball or claws", 0.8, 3, { ball, claws }),
}

return Moments
