--[[
	Moments of Plush Hills, in the order in which a climb meets them. Everything follows `since` (seconds until the flyer is
	there, negative before). 22 studs around the way stay free.
]]

type Any = any

local TAU = 2 * math.pi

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
local STITCHES = 24
local needle = {
	name = "needle",
	at = 0.3,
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
			data.thread[index] = place:Put("plush/stitch", CFrame.new(0, -4000, 0), { shadow = false })
		end
		data.needle = place:Put("plush/big_needle", CFrame.new(0, -4000, 0), { shadow = false })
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
				if index <= shown then data.spots[index].cframe else CFrame.new(0, -4000, 0)
			)
		end
		data.shown = shown
	end,
}

-- He has waited there the whole day with open arms. One flies through the middle of the hug.
local BEAR, ARMS, CHEST, LEAN = 1.25, 1.85, 96, math.rad(33)
local bear = {
	name = "bear",
	at = 0.57,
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
		data.face = place:Put("plush/bear_awake", data.bear, { scale = BEAR, shadow = false })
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
		if happy ~= (data.face.Name == "plush/bear_happy") then
			data.face = place:Swap(data.face, if happy then "plush/bear_happy" else "plush/bear_awake")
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
	name = "washing machine",
	at = 0.84,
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

-- A flight meets three. Later acts may have more than one moment; the flight picks (Moments.Force = 1 or 2 in scenes and specs).
Moments.List = { needle, bear, washer } :: { Any }
Moments.Force = nil :: number?

return Moments
