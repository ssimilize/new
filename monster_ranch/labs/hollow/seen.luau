--[[
	The cord of a land, the walk of a Hill and the gold paws on the client, on stubs, in seconds: does every step run, is everything put away?

		lune run labs/hollow/seen
]]
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Loader = require("../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local expect = require("../../scripts/runtime/Expect")
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3
local camera = { CFrame = CFrame.new(0, 20, 0) }
Loader.setGlobal("workspace", { CurrentCamera = camera })
Loader.setGlobal("Instance", {
	new = function()
		return { Destroy = function() end }
	end,
})
local Scripts = Loader.game:GetService("StarterPlayer").StarterPlayerScripts.Systems.Hills
local Cord = Loader.require(Scripts.Cord)
local Rounder = Loader.require(Scripts.Rounder)
local Paws = Loader.require(Scripts.Paws)
local Cords, Round = Loader.get("Systems.Hills.Cords"), Loader.get("Systems.Hills.Round")
local Config = Loader.get("Systems.Hills.Config")

local said: { [string]: number } = {}
local function say(what: string)
	said[what] = (said[what] or 0) + 1
end
local out, now, store, answer = 0, 1000, {}, nil
local function put(name: string)
	out += 1
	return {
		at = CFrame.new(),
		GetPivot = function(self)
			return self.at
		end,
		PivotTo = function(self, at)
			self.at = at
			assert(at.X == at.X and at.Y == at.Y and math.abs(at.X) < 1e5, name .. " has gone nowhere")
		end,
	}
end
local pet = setmetatable({}, {
	__index = function(_, what)
		return function(_, value)
			if what == "Place" then
				assert(value.X == value.X, "pet nowhere")
			else
				say("pet " .. what)
			end
		end
	end,
})
local ctx: any = {
	Player = { UserId = 1 },
	Now = function()
		return now
	end,
	Stage = {
		Sound = {
			Play = function(_, name)
				say("sound " .. name)
			end,
			Voice = function(_, _, name)
				say("voice " .. name)
			end,
		},
		Fx = {
			Burst = function(_, name)
				say("burst " .. name)
			end,
		},
		Camera = { Shake = function() end },
		Buzz = function() end,
	},
	World = {
		Life = {
			Add = function()
				return nil
			end,
		},
		Kit = {
			Expect = function()
				return true
			end,
			Put = function(_, name)
				return put(name)
			end,
			Drop = function()
				out -= 1
			end,
		},
	},
	Critters = {
		New = function()
			return pet
		end,
	},
	Store = {
		Get = function(_, path)
			return store[path]
		end,
	},
	Net = {
		Request = function()
			say("REQUEST")
			return answer ~= nil, answer or "no"
		end,
	},
	Get = function(_, name)
		return if name == "Land"
			then {
				Height = function()
					return 6
				end,
				Water = function()
					return 0
				end,
			}
			else {
				Frames = function(_, id, fn)
					say((if fn then "frame " else "no frame ") .. id)
				end,
			}
	end,
}
local function told(title: string)
	local list = {}
	for what, n in said do
		table.insert(list, what .. " x" .. n)
	end
	table.sort(list)
	print(title .. "\n    " .. table.concat(list, ", "))
	table.clear(said)
end
Loader.setGlobal("task", {
	spawn = function(fn)
		fn()
	end,
})

-- ─── The cord ───
local row = Cords.ById.toon
local cord = Cord.new(ctx, row)
camera.CFrame = CFrame.new(row.x, 30, row.z + 80)
local state: any = {
	shows = true,
	down = true,
	grown = 1,
	lit = Cords.ALL,
	all = 0,
	spent = false,
	hands = {},
	flowers = 0,
	free = 0,
}
local function go(seconds: number, me: any, size: number)
	for _ = 1, seconds * 30 do
		now += 1 / 30
		cord:Step(now, 1 / 30, me, size, state)
	end
end
local away, under = Vector3.new(row.x + 300, 6, row.z), Vector3.new(row.x + 6, 6, row.z)
go(16, away, 0)
expect(said["sound bell"]).toBe(3) -- it trembles: ready
expect(said.REQUEST).toBe(nil)
told("ready")
answer = { rest = now + 900 }
go(1, under, 0)
expect(said.REQUEST).toBe(nil) -- a second is not enough
go(4, under, 0)
expect(said.REQUEST).toBe(1)
state.hands, state.mine, state.free, state.all = { 1, 2 }, true, now + 900, Cords.ALL
go(12, under, 0)
expect(said.REQUEST).toBe(1) -- my mitten is there already
expect(cord.up > 20).toBe(true)
told("the land still rests")
state.hands, state.mine, state.all, state.lit, state.free = { 1 }, true, 7, 7, 0
state.could = { ["4"] = 2, ["5"] = 1 }
state.where = function(user)
	return if user == 2 then away else nil
end
go(10, away, 0)
expect(cord.up < 4).toBe(true) -- it stays where the others reach it
told("three of ten: it calls the fourth")
state.all = Cords.ALL
go(3, away, 0)
expect(said["sound bell"] >= 7).toBe(true)
told("the other seven")
state.hands, state.mine, state.all, state.lit, state.free = {}, false, 0, 7, 0
state.down, state.grown, state.could = false, 0, nil
go(8, under, 0)
expect(cord.up > 40).toBe(true) -- nobody here could do it: one sees what is missing
expect(said.REQUEST).toBe(nil)
state.down, state.grown, state.lit = true, 1, Cords.ALL
state.hands, state.mine, state.free, state.flowers = {}, false, 0, 4
go(10, away, 0)
answer = { at = now + 120 }
go(3, under, 3)
expect(said.REQUEST).toBe(1)
state.spent = true
go(8, away, 0)
told("pulled")
state.wonder = { land = "toon", at = now, till = now + 60 }
go(1, away, 0)
expect(cord.there).toBe(false)
state.wonder = nil
go(1, away, 0)
cord:Destroy()
expect(out).toBe(0)

-- ─── The walk ───
for _, one in Round.List do
	local bed = {
		root = { Position = Vector3.new(one.hill.x, 6, one.hill.z) },
		Show = function() end,
		Hole = function() end,
	}
	local walk = Rounder.new(ctx, one, bed, function()
		return 6
	end)
	walk:Step(now)
	expect(out).toBe(0)
	local at = now
	store["global.Hills.rounds"] = { [one.land] = at }
	local began, steps, most = os.clock(), 0, 0
	while now < Round.till(one, at) + 1 do
		now += 1 / 30
		local x, y, z = Round.body(one, at, now, function()
			return 6
		end)
		camera.CFrame = CFrame.new(x + 90, y + 60, z)
		local from = os.clock()
		walk:Step(now)
		most = math.max(most, os.clock() - from)
		steps += 1
		if now - at < one.long - 1 then
			expect(out).toBe(2)
		end
	end
	expect(out).toBe(0)
	told(
		string.format(
			"%s walks, %.3f ms a step (most %.2f)",
			one.land,
			(os.clock() - began) / steps * 1000,
			most * 1000
		)
	)
	store["global.Hills.rounds"] = { [one.land] = false }
	walk:Step(now)
	walk:Destroy()
end

-- ─── The paws ───
for _, hill in Config.Rows do
	local paws = Paws.new(ctx, hill)
	paws:Step({ budling = true }, true)
	expect(out).toBe(1)
	paws:Step({ budling = true, inklet = true }, true)
	expect(out).toBe(2)
	paws:Step({ budling = true }, false)
	expect(out).toBe(0)
	paws:Destroy()
end
expect(said["sound star"]).toBe(#Config.Rows)
told("paws")
-- ─── What stands round the giant of the dusk, each of his wishes once ───
local Table = Loader.require(Loader.game:GetService("StarterPlayer").StarterPlayerScripts.Systems.Dusk.Table)
local Wishes = Loader.get("Systems.Dusk.Wishes")
local Giants = Loader.get("Systems.Dusk.Config").Giants
local Figures = Loader.game:GetService("StarterPlayer").StarterPlayerScripts.Systems.Dusk.Figures
for _, row in Giants do
	local board = Table.new(ctx, function()
		return 0
	end, row)
	local Figure = Loader.require(if row.figure == "king" then Figures.King else Figures.Kitten)
	local figure = Figure.new(ctx, row.scale)
	local mine = out
	for step, wish in Wishes.List do
		local see: any = {
			giant = row.id,
			x = 0,
			z = 0,
			fx = 0,
			fz = -1,
			since = now,
			step = step,
			share = 0,
			spot = 2,
			wish = wish.id,
		}
		see.mood = "wish"
		if wish.plates then
			see.plates = 3
			see.lifts = { { on = true, at = now + 2 }, { on = false, at = 0 }, { on = true, at = now + 2 } }
		end
		local began, frames = os.clock(), 0
		for i = 1, 8 * 30 do
			now += 1 / 30
			frames += 1
			if i == 120 and see.lifts then
				see.lifts[3] = { on = false, at = now }
			end
			board:Step(1 / 30, now, see)
			figure:Pose(roblox.CFrame.new(0, 0, 0), {
				now = now,
				mood = "wish",
				wish = wish.id,
				squash = 1 + 0.1 * math.sin(now * 9),
				share = i / 240,
				hop = 0,
				bare = wish.id == "cherry",
				open = i / 240,
				eyes = roblox.Vector3.new(128 * math.cos(now), 8, 128 * math.sin(now)),
			})
		end
		print(string.format("%s, %s: %.2f ms a frame", row.id, wish.id, (os.clock() - began) / frames * 1000))
		expect(out > mine).toBe(true)
		for _ = 1, 60 do
			now += 1 / 30
			board:Step(1 / 30, now, nil)
		end
		expect(out).toBe(mine)
	end
	figure:Destroy()
	expect(out).toBe(0)
end
print("all good")
