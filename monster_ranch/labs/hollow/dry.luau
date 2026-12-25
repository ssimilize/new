--[[
	The life of a finished Hollow without a client, in seconds: its module runs on stubs, a point walks through it.

		lune run labs/hollow/dry [key]        g_toon_3, g_plush_1, g_plush_2, g_plush_3, g_jelly_2, g_jelly_3; without a key all of them

	Says what has happened (sounds, bursts, Draw), what is left of it at the end, and how long a step takes. No picture, no server.
]]
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Loader = require("../../scripts/runtime/Loader")
Loader.init(string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", ""))
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3
local function Shared(name: string): any
	return Loader.get("Systems.Hills." .. name)
end

local quiet = setmetatable({}, {
	__index = function()
		return function() end
	end,
})
local modules: { [string]: any } = {}
local function lamp()
	return { Brightness = 0, Color = roblox.Color3.new(1, 1, 1), Parent = {} }
end
modules.Inside = {
	warm = roblox.Color3.new(1, 1, 1),
	holder = function()
		return quiet
	end,
	lamp = lamp,
	beam = lamp,
	part = function()
		return { Destroy = function() end }
	end,
	shine = function(one, level)
		assert(one.thing and level == level, "shine")
	end,
}
local function client(name: string): any
	if modules[name] then
		return modules[name]
	end
	local tree = setmetatable({}, {
		__index = function(_, key)
			return { client = key }
		end,
	})
	local hills = setmetatable({}, {
		__index = function(_, key)
			return { shared = key }
		end,
	})
	local env = setmetatable({
		script = { Parent = tree },
		game = {
			GetService = function()
				return { Systems = { Hills = hills } }
			end,
		},
		require = function(what)
			return if what.client then client(what.client) else Shared(what.shared)
		end,
		task = {
			spawn = function(fn)
				fn()
			end,
		},
	}, {
		__index = function(_, key)
			return (roblox :: any)[key] or (getfenv and getfenv()[key]) or nil
		end,
	})
	for _, lib in { "math", "table", "string" } do
		env[lib] = ({ math = math, table = table, string = string })[lib]
	end
	for key, fn in
		{
			setmetatable = setmetatable,
			assert = assert,
			error = error,
			select = select,
			next = next,
			type = type,
			typeof = typeof,
			tostring = tostring,
			pairs = pairs,
			ipairs = ipairs,
			print = print,
		}
	do
		env[key] = fn
	end
	modules[name] = luau.load(
		fs.readFile("systems/hills/src/client/" .. name .. ".luau"),
		{ debugName = name, environment = env, injectGlobals = false }
	)()
	return modules[name]
end

local Hollow, Config = Shared("Hollow"), Shared("Config")
local MODULE = {
	g_toon_3 = "Blot",
	g_plush_1 = "Mizzle",
	g_plush_2 = "Granny",
	g_plush_3 = "Floe",
	g_jelly_2 = "Pancake",
	g_jelly_3 = "Lamplight",
}

local walks: { [string]: () -> { { number } } } = {
	g_toon_3 = function()
		local Sketch, list = Shared("Sketch"), {}
		for n = 1, 9 do -- more than there are pictures
			local r = ({ 3.4, 7, 5 })[n % 3 + 1]
			table.insert(list, { Sketch.PUDDLE.x, Sketch.PUDDLE.z, 0.2 })
			for i = 0, math.ceil(2 * math.pi * r / 0.9) + 2 do
				table.insert(list, { math.cos(i * 0.9 / r) * r, math.sin(i * 0.9 / r) * r, 0 })
			end
			table.insert(list, { 0, 4, 2 })
		end
		table.insert(list, { Sketch.EASEL.x, Sketch.EASEL.z + 14, 6 })
		return list
	end,
	g_plush_1 = function()
		local Wash, list = Shared("Wash"), {}
		for i, lamb in Wash.LAMBS do
			table.insert(list, { lamb.x + 2, lamb.z, 0.7 })
			table.insert(list, { Wash.MAT.x + 3, Wash.MAT.z + 9, 7 })
			table.insert(list, { Wash.PEGS[i].x, Wash.PEGS[i].z, 3 })
		end
		for _, one in Wash.PUDDLES do
			table.insert(list, { one.x, one.z, 3 })
		end
		for n = 1, Wash.BUTTON.many do
			local a = (n - 0.5) / Wash.BUTTON.many * 2 * math.pi
			table.insert(list, { math.cos(a) * 51, math.sin(a) * 51, 1 })
		end
		table.insert(list, { 0, 10, 8 })
		return list
	end,
	g_plush_2 = function()
		local Covers, list = Shared("Covers"), {}
		for n = Covers.MANY, 1, -1 do
			local corner = Covers.CORNERS[n]
			local share = 1 + (Covers.PULL + 2) / math.sqrt(corner.x ^ 2 + corner.z ^ 2)
			table.insert(list, { corner.x, corner.z, 0.6 })
			table.insert(list, { corner.x * share, corner.z * share, 0.8 })
		end
		table.insert(list, { 20, 24, 24 })
		return list
	end,
	g_plush_3 = function()
		local list = {}
		for _, egg in Shared("Eggs").List do
			table.insert(list, { egg.x, egg.z, 7 })
		end
		table.insert(list, { 0, -16, 10 })
		return list
	end,
	g_jelly_2 = function()
		local Airs, list = Shared("Airs"), {}
		for _, guest in Airs.GUESTS do
			local pad = Airs.PADS[guest.want]
			table.insert(list, { pad.x, pad.z, 1.6 })
			table.insert(list, { guest.x, guest.z + 4, 1.6 })
		end
		table.insert(list, { 0, 10, 40 })
		return list
	end,
	g_jelly_3 = function()
		local list = {}
		for _, one in Shared("Lamps").List do
			table.insert(list, { one.x * 0.88, one.z * 0.88, 0.5 })
		end
		for _, more in { { 14, 6, 3 }, { 0, 0, 9 }, { 14, 6, 1 }, { 0, 0, 3 }, { 14, 6, 1 }, { 0, 0, 3 } } do
			table.insert(list, more)
		end
		return list
	end,
}

local EFFECTS: { [string]: boolean } = {}
for name in string.gmatch(fs.readFile("core/client/Stage/Effects.luau"), "\n\t(%w+) = {") do
	EFFECTS[name] = true
end

local bad = 0
local function run(key: string)
	local row, den = Config.ByKey[key], Hollow.DENS[key]
	local said, order = {}, {}
	local function say(what: string)
		if not said[what] then
			said[what] = 0
			table.insert(order, what)
		end
		said[what] += 1
	end
	local names = {}
	for _, name in den.names() do
		names[name] = true
	end
	local out = 0
	local function thing(name: string)
		if not names[name] then
			error(name .. " is put up, but not in names()")
		end
		out += 1
		return {
			PivotTo = function(_, at)
				if at.X ~= at.X or at.Y ~= at.Y or at.Z ~= at.Z or math.abs(at.X) > 1e5 then
					error(name .. " has gone nowhere: " .. tostring(at))
				end
			end,
		}
	end
	local ctx: any = {
		Stage = {
			Sound = {
				Play = function(_, name)
					say("sound " .. name)
				end,
				Note = function(_, n)
					say("note " .. n)
				end,
				Voice = function(_, _, name)
					say("voice " .. name)
				end,
			},
			Fx = {
				Burst = function(_, name, at)
					assert(at.X == at.X, "burst nowhere")
					assert(EFFECTS[name], "there is no effect called " .. name) -- as core/client/Stage/Fx
					say("burst " .. name)
				end,
			},
			Camera = quiet,
		},
		World = {
			Kit = {
				Put = function(_, name)
					return thing(name)
				end,
				Drop = function()
					out -= 1
				end,
			},
		},
		Store = {
			Get = function()
				return nil
			end,
		},
		Net = {
			Request = function(_, _, args)
				assert(table.find(den.KINDS, args.kind), "the server says no to " .. args.kind)
				say("DRAW " .. args.kind)
			end,
		},
		Get = function()
			return {
				Size = function()
					return 0
				end,
				Fling = function()
					say("flung")
				end,
			}
		end,
	}
	local cave = {
		ctx = ctx,
		row = row,
		frame = Hollow.frame(row),
		lit = -9,
		_put = function(_, name)
			return thing(name)
		end,
	}
	local life = client(MODULE[key]).new(cave)
	local x, z, now, steps, began, most = 0, 40, 100, 0, os.clock(), 0
	local function step()
		now += 1 / 30
		local from = os.clock()
		life:Step(now, Vector3.new(x, den.height(x, z), z))
		most = math.max(most, os.clock() - from)
		steps += 1
	end
	for _, to in walks[key]() do
		repeat
			local dx, dz = to[1] - x, to[2] - z
			local far = math.sqrt(dx * dx + dz * dz)
			local go = math.min(far, 0.9)
			if far > 0.01 then
				x, z = x + dx / far * go, z + dz / far * go
			end
			step()
		until far < 0.3
		for _ = 1, math.ceil(to[3] * 30) do
			step()
		end
	end
	local ms = (os.clock() - began) / steps * 1000
	life:Destroy()
	table.sort(order)
	print(
		string.format("%s  %s  %.0f s, %.3f ms a step (most %.2f)", key, row.name, now - 100, ms, most * 1000)
	)
	for _, what in order do
		print("    " .. what .. "  x" .. said[what])
	end
	if not string.find(table.concat(order, " "), "DRAW") then
		bad += 1
		print("    NOBODY comes home with her")
	end
end

for key in MODULE do
	if not process.args[1] or process.args[1] == key then
		local ok, err = xpcall(run, function(e)
			return tostring(e) .. "\n" .. debug.traceback()
		end, key)
		if not ok then
			bad += 1
			print("FAIL " .. key .. "\n" .. string.sub(err, 1, 900))
		end
	end
end
print(if bad == 0 then "all good" else bad .. " bad")
