--!strict
--[[
	The night light: five mushrooms stand in a row before a warm nest, and out of the dusk come small shy shadows that want to slip in. A
	shadow that comes into the light yawns, curls up and sleeps where it is. A mushroom shines as far as it is large, and there is never
	enough Big for all five: light is taken away where they have gone by, and put where they will come.

		Night.make(seed) -> { shades = { { lane, from, side } } }     from = seconds after the beginning; side = which way it sways first
		Night.at(shade, age) -> x, z, state        in the frame of the place; state = "waits" "walks" "in"
		Night.reach(size) -> studs                 how far a mushroom of this size shines
		Night.lit(shade x, z, sizes) -> n | nil    the mushroom in whose light it stands
		Night.look(plan, now, time, sizes) -> news, slipped, awake      goes on with `now`
		Night.wants(plan, now, time, lights) -> { sizes }    what the five should be now for whoever knows the game and has so many lights
	now = { seed, keys = { key }, at = when the first light went on | false, wave = { [s<n>] = when it set out again }, 
	        yawn = { [s<n>] = since when it stands in the light }, sleep = { [s<n>] = { x, z } }, slips }
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Night = {}

Night.LANES = { -40, -20, 0, 20, 40 }
Night.ROW = 28 -- studs from the nest to the mushrooms
Night.FAR = 92 -- where they step out of the dusk
Night.PACE = 8.5 -- studs a second
Night.FIRST = 1.5 -- seconds until the first one sets out
Night.AGAIN = 4 -- seconds one that got into the nest hides there, giggles, and is out in the dusk again
Night.YAWN = 1.6 -- seconds it has to stand in the light
local VEER = 14 -- from here they run straight to the nest
local REACH = { 0, 12.5, 25 } -- a kitten of a mushroom only glimmers
-- how many at once, and seconds after the wave before
local WAVES = { { 1, 0 }, { 1, 5.5 }, { 2, 6 }, { 1, 5.5 }, { 2, 5.5 }, { 3, 6.5 } }

function Night.make(seed: number): any
	local rng, shades, time, last = Rng.new(seed), {}, Night.FIRST, {} :: { number }
	for _, wave in WAVES do
		time += wave[2]
		local lanes
		repeat
			lanes = {}
			if wave[1] == 3 then
				-- three side by side: one large mushroom in the middle is one slide, three small ones are three
				local middle = 2 + math.floor(rng:Next() * 3)
				lanes = { middle - 1, middle, middle + 1 }
			else
				while #lanes < wave[1] do
					local lane = 1 + math.floor(rng:Next() * 5)
					if not table.find(lanes, lane) then
						table.insert(lanes, lane)
					end
				end
				table.sort(lanes)
			end
		until lanes[1] ~= last[1]
		last = lanes
		for n, lane in lanes do
			table.insert(shades, {
				lane = lane,
				from = time + (n - 1) * 0.35,
				side = if rng:Next() < 0.5 then -1 else 1,
			})
		end
	end
	return { shades = shades }
end

function Night.at(shade: any, age: number): (number, number, string)
	local x0 = Night.LANES[shade.lane]
	if age < 0 then
		return x0, Night.FAR, "waits"
	end
	local z = Night.FAR - age * Night.PACE
	if z > VEER then
		return x0 + shade.side * math.sin(age * 1.7) * 3.5, z, "walks"
	end
	local x1 = x0 + shade.side * math.sin((Night.FAR - VEER) / Night.PACE * 1.7) * 3.5
	local long = math.sqrt(x1 * x1 + VEER * VEER)
	local t = (VEER - z) * 1.5 / long -- the last bit they run
	if t >= 1 then
		return 0, 0, "in"
	end
	return x1 * (1 - t), VEER * (1 - t), "walks"
end

function Night.reach(size: number): number
	return REACH[math.min(size, 2) + 1]
end

function Night.lit(x: number, z: number, sizes: { number }): number?
	for n, size in sizes do
		local reach = Night.reach(size)
		if reach > 0 and (x - Night.LANES[n]) ^ 2 + (z - Night.ROW) ^ 2 <= reach * reach then
			return n
		end
	end
	return nil
end

-- One look at all of them, five times a second -> somebody has yawned, sleeps or got in; how many got in; how many are awake.
function Night.look(plan: any, now: any, time: number, sizes: { number }): (boolean, number, number)
	local news, slipped, awake = false, 0, 0
	for n, shade in plan.shades do
		local id = "s" .. n
		if now.sleep[id] then
			continue
		end
		awake += 1
		local from, yawn = now.wave[id] or now.at + shade.from, now.yawn[id]
		local x, z, state = Night.at(shade, (if yawn then yawn else time) - from)
		if state == "in" then
			now.wave[id] = time + Night.AGAIN
			slipped += 1
			news = true
		elseif state == "walks" then
			local lit = Night.lit(x, z, sizes) ~= nil
			if lit and not yawn then
				now.yawn[id], news = time, true
			elseif not lit and yawn then
				-- the light has gone away too soon: on it goes from where it stands
				now.wave[id], now.yawn[id], news = from + time - yawn, nil, true
			elseif yawn and time - yawn >= Night.YAWN then
				now.sleep[id] = { x = math.round(x * 10) / 10, z = math.round(z * 10) / 10 }
				now.yawn[id], news = nil, true
				awake -= 1
			end
		end
	end
	return news, slipped, awake
end

function Night.wants(plan: any, now: any, time: number, lights: number): { number }
	local lanes: { number } = {}
	local list = {}
	for n, shade in plan.shades do
		if not now.sleep["s" .. n] then
			local age = time - (now.wave["s" .. n] or (now.at + shade.from))
			local _, z = Night.at(shade, age)
			if z > VEER or now.yawn["s" .. n] then
				table.insert(list, { lane = shade.lane, age = age })
			end
		end
	end
	table.sort(list, function(a, b)
		return a.age > b.age
	end)
	for _, one in list do
		if #lanes < math.min(3, lights) and one.age > 0.5 and not table.find(lanes, one.lane) then
			table.insert(lanes, one.lane)
		end
	end
	local want = { 0, 0, 0, 0, 0 }
	table.sort(lanes)
	if #lanes == 3 and lanes[3] - lanes[1] == 2 then
		want[lanes[2]] = 2
	else
		for _, lane in lanes do
			want[lane] = 1
		end
	end
	return want
end

return Night
