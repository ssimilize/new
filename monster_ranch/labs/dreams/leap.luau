-- What a body of each size really does: how far with a run, how high. lune run labs/dreams/leap          leap ink moon foil: with that stuff
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local function load(path, env)
	return luau.load(fs.readFile(path), { debugName = path, environment = env })()
end
local Big = load("content/Big.luau", {})
local Config = load("systems/mount/src/shared/Config.luau", {})
local tokens = { Big = Big, Config = Config }
local Motion = load("systems/mount/src/shared/Motion.luau", {
	game = {
		GetService = function()
			return { Content = { Big = "Big" } }
		end,
	},
	script = { Parent = { Config = "Config" } },
	require = function(what)
		return tokens[what]
	end,
})
local function world(gap, ledge)
	return {
		ground = function(_, z)
			return if z < 0 and z > -gap then 1 elseif z <= -gap then 60 + ledge else 60
		end,
		floor = function()
			return nil
		end,
		push = function(x, z, r, low)
			if 60 + ledge > low and z - r < -gap and z > -gap - 4 then
				return x, -gap + r, true, 1
			end
			return x, z, nil, 0
		end,
		roof = function()
			return math.huge
		end,
	}
end
local Stuffs = load("content/Stuffs.luau", {})
local law = nil
local function can(size, gap, ledge)
	for early = -1, 40 do -- -1 = she only runs
		local me = Motion.new(0, 60, 160, 0, size)
		me.law = law
		for _ = 1, 900 do
			local press = early >= 0 and me.z < early * 0.8 * (size + 1) * 0.4 + 0.3
			Motion.step(
				me,
				{ x = 0, z = -1, hold = press, press = press and not me.air },
				1 / 60,
				world(gap, ledge)
			)
			if me.y < 50 then
				break
			end
			if me.z < -gap - 5 and not me.air then
				return true
			end
		end
	end
	return false
end
local names = require("@lune/process").args
for _, name in if #names > 0 then names else { "" } do
	law = Stuffs.ById[name] and Stuffs.ById[name].move or nil
	if name ~= "" then
		print(name)
	end
	for size = 0, 3 do
		local far, high = 0, 0 -- the first one it cannot do ends the search
		for gap = 2, 140, 1 do
			if can(size, gap, 0) then
				far = gap
			else
				break
			end
		end
		for ledge = 1, 120, 1 do
			if can(size, 0, ledge) then
				high = ledge
			else
				break
			end
		end
		print(string.format("size %d: leaps %d, gets up %d", size, far, high))
	end
end
