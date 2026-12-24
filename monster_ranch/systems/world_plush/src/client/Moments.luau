--[[
	Moments of Plush Hills, in the order in which a climb meets them. Everything follows `since` (seconds until the flyer is
	there, negative before). 22 studs around the way stay free.
]]

type Any = any

local TAU = 2 * math.pi
local AWAY = CFrame.new(0, 0, 40000) -- aside, not below: who falls looks down, and what lies far below is still drawn

local Moments = {}

-- A noise once, and only when somebody is there to hear it.
local function noise(place: Any, at: Any, key: string, since: number, when: number, name: string)
	if since >= when and not at.data[key] then
		at.data[key] = true
		if since - when < 0.3 and place.Stage.Sound then
			place.Stage.Sound:Play(name)
		end
	end
end

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- A needle as long as a train sews the way ahead; one flies through the spiral of its thread.
local STITCHES = 14 -- it ends well before the bear, or it lies across his face
local needle = {
	build = function(place: Any, way: Any, at: Any)
		local data = at.data
		data.way, data.spots, data.thread = way, {}, {}
		-- Every 11 studs a sixth of a turn.
		local t, last = at.t - 0.35, nil :: Vector3?
		while #data.spots < STITCHES and t < way.Climb - 0.05 do
			local cframe = way:Up(t)
			if not last or (cframe.Position - last).Magnitude >= 11 then
				last = cframe.Position
				table.insert(
					data.spots,
					{ t = t, cframe = cframe * CFrame.Angles(0, 0, #data.spots * TAU / 6) }
				)
			end
			t += 0.004
		end
		for index in data.spots do
			data.thread[index] = place:Put("plush/stitch", CFrame.new(0, 0, 40000), { shadow = false })
		end
		data.needle = place:Put("plush/big_needle", CFrame.new(0, 0, 40000), { shadow = false })
		data.shown = 0
	end,
	step = function(place: Any, at: Any, since: number)
		if since < -6 or since > 4 then
			return
		end
		local data = at.data
		local count = #data.spots
		if count < 2 then
			return
		end
		noise(place, at, "start", since, -2.4, "ratchet")
		noise(place, at, "end", since, -0.5, "ding")
		-- Its point: as an index into the spots, and beyond the last one it flies on.
		local tip = 1 + (since + 2.5) / 2 * (count + 11)
		local base = math.clamp(math.floor(tip), 1, count)
		local spot = data.spots[base]
		local over = tip - base
		data.needle:PivotTo(
			spot.cframe
				* CFrame.Angles(0, 0, over * TAU / 6)
				* CFrame.new(46 + 4 * math.max(0, tip - count) ^ 1.2, 0, -over * 11)
				* CFrame.Angles(0.35 * math.sin(tip * 1.1), 0.12, 0)
		)
		-- The thread lies where its eye was.
		local shown = math.clamp(math.floor(tip - 10), 0, count)
		for index = math.min(shown, data.shown) + 1, math.max(shown, data.shown) do
			data.thread[index]:PivotTo(
				if index <= shown then data.spots[index].cframe else CFrame.new(0, 0, 40000)
			)
		end
		data.shown = shown
	end,
}

-- He has waited there the whole day with open arms. One flies through the middle of the hug.
local BEAR, ARMS, CHEST, LEAN = 1.25, 1.85, 96, math.rad(33)
local bear = {
	build = function(place: Any, _: Any, at: Any)
		local look = at.cframe.LookVector
		local out = look:Cross(Vector3.yAxis).Unit
		if out:Dot(at.cframe.Position) < 0 then
			out = -out
		end
		-- He sits outside, his chest to the way, and bends over it.
		local front = -out * math.cos(LEAN) - look * math.sin(LEAN)
		local up = look * math.cos(LEAN) - out * math.sin(LEAN)
		local chest = at.cframe.Position + out * CHEST
		local data = at.data
		data.bear = CFrame.lookAt(chest, chest - front, up)
		place:Clear(chest + out * 40, 150)
		place:Put("plush/bear", data.bear, { scale = BEAR, shadow = false })
		data.shut = place:Put("plush/bear_shut", AWAY, { scale = BEAR, shadow = false })
		data.arms = {
			place:Put("plush/bear_arm", data.bear, { scale = ARMS, shadow = false }),
			place:Put("plush/bear_arm", data.bear, { scale = ARMS, shadow = false }),
		}
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since < -9 or since > 4 then
			return
		end
		local data = at.data
		local happy = since > -0.12 and since < 3.5
		if happy ~= (data.happy == true) then
			data.happy = happy
			data.shut:PivotTo(if happy then data.bear else AWAY)
			if happy then
				place.Stage.Fx:Burst("hearts", (data.bear * CFrame.new(0, 40, 40)).Position, { size = 9 })
			end
		end
		noise(place, at, "hug", since, -0.05, "heart")
		local shut = smooth((since + 0.75) / 0.65)
		for index, arm in data.arms do
			local side = if index == 1 then 1 else -1
			local open = 0.2 + (1 - shut) * (0.95 + 0.1 * math.sin(beat * math.pi + index))
			arm:PivotTo(
				data.bear
					* CFrame.new(side * 52 * BEAR, 10 * BEAR, -20 * BEAR)
					* CFrame.Angles(0, side * open, 0)
					* CFrame.Angles(0, 0, if side == 1 then 0 else math.pi)
			)
		end
	end,
}

-- The washing machine: in at the door, through the drum with a sock and some clouds, out at the back, clean.
local LOAD = {
	{ "plush/sock", 0, -40, 1 },
	{ "plush/cloud", 0.2, -66, 0.7 },
	{ "plush/sock", 0.42, -80, 1.1 },
	{ "plush/cloud", 0.6, -48, 0.6 },
	{ "plush/duck", 0.8, -62, 1 },
}
local washer = {
	build = function(place: Any, _: Any, at: Any)
		local data = at.data
		place:Clear(at.cframe.Position, 100)
		data.box = place:Put("plush/washer", at.cframe, { shadow = false })
		data.drum = place:Put("plush/drum", at.cframe * CFrame.new(0, 0, -66), { shadow = false })
		data.load = {}
		for index, row in LOAD do
			data.load[index] = place:Put(row[1], at.cframe, { scale = row[4], shadow = false })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since < -9 or since > 4 then
			return
		end
		local data = at.data
		noise(place, at, "spin", since, -1.6, "spin")
		if since >= 0.1 and not data.out then
			data.out = true
			if since < 0.4 then
				place.Stage.Fx:Burst("bubbles", (at.cframe * CFrame.new(0, 0, -110)).Position, { size = 7 })
			end
		end
		-- It shakes more, the nearer he is: the spin cycle.
		local wild = smooth((since + 3) / 2.5)
		local shake = 1.6 * wild
		data.box:PivotTo(
			at.cframe
				* CFrame.new(shake * math.sin(since * 47), shake * math.cos(since * 41), 0)
				* CFrame.Angles(0, 0, 0.03 * math.sin(beat * TAU))
		)
		local turn = since * (3 + 3 * wild)
		data.drum:PivotTo(at.cframe * CFrame.new(0, 0, -66) * CFrame.Angles(0, 0, turn))
		for index, thing in data.load do
			local row = LOAD[index]
			local a = turn * 0.8 + row[2] * TAU
			thing:PivotTo(
				at.cframe
					* CFrame.Angles(0, 0, a)
					* CFrame.new(43, 0, row[3])
					* CFrame.Angles(0, 0, -a * 0.5 + index)
			)
		end
	end,
}

-- ─── The other three ────────────────────────────────────────────────────────────────

-- Whoever goes at the height of the way and looks at him. side = studs away from the tower.
local function beside(at: Any, side: number, dy: number, bend: number): CFrame
	local look = at.cframe.LookVector
	local flat = Vector3.new(look.X, 0, look.Z).Unit
	local out = look:Cross(Vector3.yAxis).Unit
	if out:Dot(at.cframe.Position) < 0 then
		out = -out
	end
	local spot = at.cframe.Position + out * side + Vector3.yAxis * dy
	return CFrame.lookAt(spot, spot + flat:Lerp(look, bend))
end

-- The mobile over a bed: a hoop with eight stars that turns to a lullaby. Nobody has ever flown through it.
local STARS = 8
local mobile = {
	build = function(place: Any, _: Any, at: Any)
		local data = at.data
		place:Clear(at.cframe.Position, 90)
		data.hoop = place:Put("plush/ring", at.cframe, { scale = 12, shadow = false })
		data.stars = {}
		for index = 1, STARS do
			data.stars[index] = {
				body = place:Put("plush/star", at.cframe, { scale = 4.6, shadow = false }),
				thread = place:Put("plush/string", at.cframe, { shadow = false }),
			}
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since < -9 or since > 4 then
			return
		end
		noise(place, at, "song", since, -1.8, "ding")
		noise(place, at, "off", since, 0, "chain")
		local data = at.data
		local fright = math.max(0, since + 0.12)
		local turn = beat * 0.22 + since * 0.5
		data.hoop:PivotTo(at.cframe * CFrame.Angles(0, 0, turn))
		for index, star in data.stars do
			local a = turn + (index - 0.5) / STARS * TAU
			local knot = at.cframe * CFrame.Angles(0, 0, a) * CFrame.new(47, 0, 0)
			-- They hang towards whoever comes, and fly up like a skirt when he is through.
			local swing = 0.5 + 0.22 * math.sin(beat * math.pi / 2 + index) + 1.9 * math.min(1, fright * 2.5)
			local thread = knot * CFrame.Angles(0, swing, 0)
			star.thread:PivotTo(thread)
			star.body:PivotTo(
				thread
					* CFrame.new(0, 0, 34)
					* CFrame.Angles(0, -swing, 0)
					* CFrame.Angles(0, 0, -a + 0.3 * math.sin(beat * math.pi + index) + fright * 9)
			)
		end
	end,
}

-- Something is there in the dark. Then somebody finds the switch.
local LIGHT = -0.9
local dark = {
	build = function(place: Any, _: Any, at: Any)
		local data = at.data
		data.spot = beside(at, 100, -52, 0.75)
		place:Clear(data.spot.Position, 90)
		data.shadow = place:Put("plush/shadow", data.spot, { scale = 1.15, shadow = false })
		data.bunny = place:Put("plush/bunny", AWAY, { scale = 6.6, shadow = false })
		data.lamp = beside(at, -86, 14, 0.7)
		place:Clear(data.lamp.Position, 60)
		data.off = place:Put(
			"plush/lamp",
			data.lamp,
			{ scale = 1.6, colour = Color3.fromRGB(74, 70, 128), shadow = false }
		)
		data.on = place:Put("plush/lamp", AWAY, { scale = 1.6, shadow = false })
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since < -9 or since > 5 then
			return
		end
		local data = at.data
		noise(place, at, "boo", since, -1.7, "whoosh")
		noise(place, at, "click", since, LIGHT, "toggle")
		noise(place, at, "hello", since, LIGHT + 0.3, "giggle")
		local swing = CFrame.Angles(0, 0, 0.12 * math.sin(beat * math.pi / 2))
		if since < LIGHT then
			-- It comes closer, on tiptoe.
			local near = smooth((since + 5) / 3.6)
			data.shadow:PivotTo(
				data.spot
					* CFrame.new(5 * math.sin(since * 2.2), -14 + 14 * near + 1.5 * math.sin(since * 13), 0)
					* CFrame.Angles(0, 0, 0.07 * math.sin(since * 2.2))
			)
			data.bunny:PivotTo(AWAY)
			data.off:PivotTo(data.lamp * swing)
			data.on:PivotTo(AWAY)
			return
		end
		if not data.lit then
			data.lit = true
			if since < LIGHT + 0.5 then
				place.Stage.Fx:Burst("stars", (data.spot * CFrame.new(0, 60, 30)).Position, { size = 9 })
			end
		end
		data.shadow:PivotTo(AWAY)
		data.off:PivotTo(AWAY)
		data.on:PivotTo(data.lamp * swing)
		local late = since - LIGHT
		local jump = 26 * math.exp(-2.4 * late) * math.abs(math.sin(late * 9))
		data.bunny:PivotTo(
			data.spot * CFrame.new(0, 2 + jump, 0) * CFrame.Angles(0, 0, 0.16 * math.sin(beat * math.pi))
		)
	end,
}

-- The cat has found the yarn. It goes around the way, and she would have it by now if somebody did not fly through there.
local cat = {
	build = function(place: Any, _: Any, at: Any)
		local data = at.data
		data.home = beside(at, 128, -20, 0.85)
		place:Clear(data.home.Position, 100)
		data.head = place:Put("plush/cat", data.home, { scale = 1.15, shadow = false })
		data.paw = place:Put("plush/paw", data.home, { scale = 1.15, shadow = false })
		data.ball = place:Put("plush/yarn", data.home, { scale = 5, shadow = false })
	end,
	step = function(place: Any, at: Any, since: number)
		if since < -9 or since > 4 then
			return
		end
		local data = at.data
		noise(place, at, "bat", since, -1.6, "bounce")
		noise(place, at, "bat2", since, -0.5, "bounce")
		noise(place, at, "miss", since, 0.25, "squeak")
		-- Once around the way in 1.1 seconds; she hits it whenever it comes by her side.
		local a = (since + 0.5) / 1.1 * TAU
		local out = at.cframe:VectorToObjectSpace((data.home.Position - at.cframe.Position).Unit)
		local base = math.atan2(out.Y, out.X)
		local ball = at.cframe
			* CFrame.Angles(0, 0, base + a)
			* CFrame.new(52 + 5 * math.cos(a), 0, 10 * math.sin(a * 0.5))
		data.ball:PivotTo(ball * CFrame.Angles(0, 0, -base - a) * CFrame.Angles(0, 0, since * 5))
		-- Her eyes never leave it.
		local seen = data.home:PointToObjectSpace(ball.Position)
		local yaw = math.clamp(math.atan2(seen.X, seen.Z + 130), -0.6, 0.6)
		local pitch = math.clamp(-seen.Y / 260, -0.4, 0.4)
		data.head:PivotTo(data.home * CFrame.Angles(pitch, yaw, 0.1 * math.sin(a)))
		local bat = math.max(0, math.cos(a)) ^ 3
		local reach = data.home:PointToObjectSpace(at.cframe.Position).X
		local side = if reach > 0 then 1 else -1
		data.paw:PivotTo(
			data.home
				* CFrame.new(side * (46 + 10 * bat), -40 + 18 * bat, 44)
				* CFrame.Angles(0.3 * bat, 0, -side * (0.25 + 0.75 * bat))
		)
	end,
}

-- ─── Which one ──────────────────────────────────────────────────────────────────────

-- Every flight goes to another height; whoever watches from below sees the same as the flyer.
-- Moments.Force = 1 or 2 in scenes and specs.
Moments.Force = nil :: number?

function Moments.Pick(way: Any, act: number, count: number): number
	local n = math.floor((way.Top or 0) * 997 + 0.5) + act * 11
	return (n * 31 // 7 + n) % count + 1
end

local function act(number: number, z: number, list: { Any }): Any
	return {
		name = "act " .. number,
		at = z,
		build = function(place: Any, way: Any, at: Any)
			local choice = list[Moments.Force or Moments.Pick(way, number, #list)]
			choice.build(place, way, at)
			at.data.play = choice
		end,
		step = function(place: Any, at: Any, since: number, beat: number, dt: number)
			at.data.play.step(place, at, since, beat, dt)
		end,
	}
end

Moments.List = {
	act(1, 0.3, { needle, mobile }),
	act(2, 0.57, { bear, dark }),
	act(3, 0.84, { washer, cat }),
} :: { Any }

return Moments
