--[[
	Feel: what the numbers of Mount come to, for each size: how high, how far, how fast. Seconds, no Studio.

		lune run labs/body/feel
]]

local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init(string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", ""))
local Motion = Loader.get("Systems.Mount.Motion")
local Rules = Loader.get("Content.Big")

local DT = 1 / 60
local flat = {
	ground = function()
		return 0
	end,
	floor = function()
		return nil
	end,
	push = function(x, z)
		return x, z, nil, 0
	end,
	roof = function()
		return math.huge
	end,
}

local function run(me, seconds, input, each)
	for i = 1, math.floor(seconds / DT + 0.5) do
		local now = if type(input) == "function" then input(i * DT, me) else input
		local did = Motion.step(me, now, DT, flat)
		if each and each(i * DT, me, did) then
			return i * DT
		end
	end
	return nil
end

local STILL, AHEAD = { x = 0, z = 0 }, { x = 0, z = -1 }
print("size     high  hop  aloft   gap  to 80%  stop   circle  back   (studs, seconds)")
for size = 0, 3 do
	local top = Rules.SIZES[size + 1].speed
	local me = Motion.new(0, 0, 0, 0, size)
	Motion.step(me, { x = 0, z = 0, press = true, hold = true }, DT, flat)
	local aloft = run(me, 5, { x = 0, z = 0, hold = true }, function(_, m)
		return not m.air
	end)
	local high = me.peak
	me = Motion.new(0, 0, 0, 0, size)
	Motion.step(me, { x = 0, z = 0, press = true, hold = true }, DT, flat)
	run(me, 5, STILL, function(_, m)
		return not m.air
	end)
	local hop = me.peak
	me = Motion.new(0, 0, 0, 0, size)
	local quick = run(me, 5, AHEAD, function(_, m)
		return Motion.speed(m) > top * 0.8
	end)
	run(me, 2, AHEAD)
	local from = me.z
	Motion.step(me, { x = 0, z = -1, press = true, hold = true }, DT, flat)
	run(me, 5, { x = 0, z = -1, hold = true }, function(_, m)
		return not m.air
	end)
	local gap = from - me.z
	from = me.z
	run(me, 5, STILL, function(_, m)
		return Motion.speed(m) < 0.1
	end)
	local stop = from - me.z
	-- a quarter to the side at full speed: how wide is the bow
	me = Motion.new(0, 0, 0, 0, size)
	run(me, 2, AHEAD)
	local x0 = me.x
	run(me, 5, { x = 1, z = 0 }, function(_, m)
		return math.abs(m.vz) < 1
	end)
	local bow = me.x - x0
	me = Motion.new(0, 0, 0, 0, size)
	run(me, 2, AHEAD)
	local back = run(me, 5, { x = 0, z = 1 }, function(_, m)
		return m.vz > top * 0.8
	end)
	print(
		string.format(
			"%-7s %5.1f %4.1f %5.2f %6.1f %6.2f %6.1f %7.1f %6.2f",
			Rules.SIZES[size + 1].id or tostring(size),
			high,
			hop,
			aloft or -1,
			gap,
			quick or -1,
			stop,
			bow,
			back or -1
		)
	)
end

-- the tricks
local me = Motion.new(0, 0, 0, 0, 1)
run(me, 1.5, AHEAD)
Motion.resize(me, 0)
local z0 = me.z
run(me, 1, AHEAD)
print(string.format("horse -> kitten at a gallop: %.0f studs in the first second", z0 - me.z))
for _, from in { 1, 2, 3 } do
	me = Motion.new(0, 0, 0, 0, from)
	Motion.step(me, { x = 0, z = -1, press = true, hold = true }, DT, flat)
	run(me, 3, { x = 0, z = -1, hold = true }, function(_, m)
		return m.vy <= 0
	end)
	local far = me.z
	Motion.resize(me, 0)
	local long = run(me, 20, { x = 0, z = -1, hold = true }, function(_, m)
		return not m.air
	end)
	print(
		string.format(
			"jump as %d, kitten at the top: up %.0f, flies %.1f s, %.0f studs",
			from,
			me.peak,
			long or -1,
			far - me.z
		)
	)
end
for to = 1, 3 do
	me = Motion.new(0, 0, 0, 0, 0)
	Motion.step(me, { x = 0, z = 0, press = true, hold = true }, DT, flat)
	run(me, 0.28, { x = 0, z = 0, hold = true })
	Motion.resize(me, to)
	local force
	local long = run(me, 5, STILL, function(_, m, did)
		for _, d in did do
			if d[1] == "land" then
				force = d[2]
			end
		end
		return not m.air
	end)
	print(
		string.format(
			"kitten jumps, becomes %d: down after %.2f s with force %.2f",
			to,
			long or -1,
			force or -1
		)
	)
end
