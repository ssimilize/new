-- What Magic draws, as numbers for sketch.py: the real Magic, Spells, Traits, Signs and Places; stand-ins for bodies and the world.
--		lune run systems/ring/tools/sketch <out.txt> [names, with commas] [mine] [its] [film]      film: a picture every tenth of a second
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local roblox = require("@lune/roblox")
local V, C, A = roblox.Vector3.new, roblox.CFrame.new, roblox.CFrame.Angles
local CLIENT = "systems/ring/src/client/"

local cache, env, services = {}, nil, nil
local function run(path: string): any
	if not cache[path] then
		cache[path] =
			luau.load(fs.readFile(path), { debugName = path, environment = env, injectGlobals = true })()
	end
	return cache[path]
end
services = {
	Content = { Big = "content/Big.luau" },
	Systems = { Ring = { Places = "systems/ring/src/shared/Places.luau" } },
}
local lens = { CFrame = C() }
env = {
	Vector3 = roblox.Vector3,
	CFrame = roblox.CFrame,
	Color3 = roblox.Color3,
	Enum = roblox.Enum,
	workspace = { CurrentCamera = lens },
	game = {
		GetService = function()
			return services
		end,
	},
	script = {
		Parent = setmetatable({}, {
			__index = function(_, name)
				return CLIENT .. name .. ".luau"
			end,
		}),
	},
	require = run,
	Instance = {
		new = function()
			return { Destroy = function() end }
		end,
	},
}
local Places = run("systems/ring/src/shared/Places.luau")
local Magic, Spells, Traits =
	run(CLIENT .. "Magic.luau"), run(CLIENT .. "Spells.luau"), run(CLIENT .. "Traits.luau").of

local out, look = {}, nil
local function nothing() end
local parts = {}
local kit = {
	Expect = function()
		return true
	end,
	Put = function(_, name)
		local part = { CFrame = C(), Size = V(1, 1, 1), Color = roblox.Color3.new(1, 1, 1), Transparency = 0 }
		part.name, part.IsA = name, function()
			return true
		end
		parts[part] = true
		return part
	end,
	Drop = function(_, part)
		parts[part] = nil
	end,
}
local Light = {
	Push = function(_, _, row)
		look = row
		return {
			Release = function()
				look = nil
			end,
		}
	end,
}
local stage = { Sound = { Play = nothing }, Light = Light }
local ctx = { World = { Kit = kit }, Stage = stage, Get = nothing }
local stand = {
	base = C(),
	World = function(_, point)
		return point
	end,
	Frame = function(_, frame)
		return frame
	end,
	stage = {
		Fx = { Burst = nothing },
		Sound = stage.Sound,
		Camera = { Shake = nothing },
		Freeze = nothing,
		Buzz = nothing,
	},
}

local mine, its = tonumber(process.args[3] or 1), tonumber(process.args[4] or 2)
local eye = Places.lens(mine, its)
lens.CFrame = C(0, eye.y, eye.z) * A(math.rad(eye.pitch), 0, 0)

local doubles = {}
local function fighter(who: string)
	local f = { size = if who == "me" then mine else its, lift = 0, who = who }
	f.home, f.turn = Places.home(who, mine, its)
	f.at, f.tall = f.home, Places.studs(f.size)
	local model = {}
	function model:Clone()
		local copy = { who = who, tall = f.tall, seen = 1 }
		copy.GetDescendants = function()
			return {}
		end
		copy.GetPivot = function()
			return f.body.place
		end
		copy.PivotTo = function(_, place)
			copy.place = place
		end
		copy.Destroy = function()
			doubles[copy] = nil
		end
		doubles[copy] = true
		return copy
	end
	f.body = { press = 1, model = model, Squash = nothing }
	function f.body:Place(place)
		self.place = place
	end
	f.Act = nothing
	function f:Head()
		return self.at + V(0, self.lift + self.tall, 0)
	end
	function f:Mouth()
		return self.at + V(0, self.lift + self.tall * 0.62, 0)
	end
	function f:Ghost()
		return { Destroy = nothing, PivotTo = nothing }
	end
	function f:Rest()
		self.body.press = 1
		self.body:Place(C(self.at + V(0, self.lift, 0)) * A(0, math.rad(self.turn) + math.pi, 0))
	end
	return f
end

local function hex(colour)
	local function c(x)
		return math.clamp(math.round(x * 255), 0, 255)
	end
	return c(colour.R) * 65536 + c(colour.G) * 256 + c(colour.B)
end
local function frame(place)
	return table.concat({ place:GetComponents() }, " ")
end
local function shot(magic, name: string, all)
	table.insert(out, "SHOT " .. name)
	local row = look or {}
	for _, key in { "top", "high", "low", "ground", "tint" } do
		if row[key] then
			table.insert(out, `LIGHT {key} {hex(row[key])}`)
		end
	end
	table.insert(out, `LIGHT wash {row.wash or 0}`)
	table.insert(out, `LIGHT colour {row.colour or 0}`)
	table.insert(out, `LIGHT bright {row.bright or 1}`)
	for _, f in all do
		local rim = magic.rims[f.body.model]
		local tint = if rim
			then `{hex(rim.rim.FillColor)} {rim.rim.FillTransparency} {hex(rim.rim.OutlineColor)} {rim.rim.OutlineTransparency}`
			else "0 1 0 1"
		table.insert(out, `BODY {f.who} {f.tall} {f.body.press} {tint} 1 {frame(f.body.place)}`)
	end
	for copy in doubles do
		if copy.place then
			local rim = magic.rims[copy]
			local line = if rim then hex(rim.rim.OutlineColor) else 0
			table.insert(out, `BODY {copy.who} {copy.tall} 1 {line} 0.8 {line} 0 1 {frame(copy.place)}`)
		end
	end
	for part in parts do
		table.insert(
			out,
			`SIGN {string.sub(part.name, 11)} {part.Transparency} {hex(part.Color)} {part.Size.X} {part.Size.Y} {part.Size.Z} {frame(
				part.CFrame
			)}`
		)
	end
end

table.insert(out, "LENS " .. frame(lens.CFrame) .. " " .. Places.FOV)
local wanted = process.args[2]
local names = string.split(
	if wanted and wanted ~= "all"
		then wanted
		else "bolt,updraft,copy,comet,bubble,float,blackhole,slam,lasso,cloud,bloom,echo,ink,jelly,clay,plush,foil,paint,film,fluff,moon",
	","
)
local DT = 1 / 30
for _, name in names do
	local row = Spells[name] or Traits[name]
	assert(row, "there is no " .. name)
	local me, it = fighter("me"), fighter("it")
	local all = { it, me }
	local magic = Magic.new(ctx, stand, {})
	local function go(seconds: number)
		for _ = 1, math.max(1, math.round(seconds / DT)) do
			for _, f in all do
				f:Rest()
			end
			magic:Step(DT)
		end
	end
	local peak = row.still[1] + 0.034
	local film = process.args[5] == "film"
	if Spells[name] then
		magic:Ready(me, name, it)
		go(0.5)
		shot(magic, name .. ": ready", all)
		magic:Use(name, me, it, { won = true })
	else
		go(0.1)
		shot(magic, name .. ": before", all)
		magic:Shows(name, me, it)
	end
	if film then
		for i = 1, 15 do
			go(0.1)
			shot(magic, string.format("%s %.1f", name, i / 10 - 0.03), all)
		end
	else
		go(peak)
		shot(magic, name .. ": clash", all)
		go(0.3)
		shot(magic, name .. ": after", all)
		magic:Beat()
		go(1.25 - peak)
		shot(magic, name .. ": next beat", all)
	end
	magic:Clear()
	parts, doubles = {}, {}
end
fs.writeFile(process.args[1], table.concat(out, "\n"))
print(#out, "lines")
