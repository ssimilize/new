--[[
	The cords and the walks of the Hills on the server, on stubs, in a second: who gets which wonder, whether they keep apart, when a Hill walks.

		lune run labs/hollow/evening
]]
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local expect = require("../../scripts/runtime/Expect")
local Marvel, Rounds = Loader.get("ServerSystems.Hills.Marvel"), Loader.get("ServerSystems.Hills.Rounds")
local Cords, Round = Loader.get("Systems.Hills.Cords"), Loader.get("Systems.Hills.Round")
local Clock = Loader.get("Systems.Hills.Clock")

local now, gong, woken = 1798200000 // 3600 * 3600 + 1500, 0, -1e9
local global: any, players: { any }, treats = {}, {}, {}
local LONG = 420
local wonders = {}
local ctx: any = {
	Global = function()
		return global
	end,
	DirtyGlobal = function(_, name, key)
		assert(name == nil or global[name] ~= nil, name)
		assert(key == nil or global[name][key] ~= nil, tostring(key))
	end,
	Exact = function()
		return now
	end,
	Players = function()
		return players
	end,
	PlayerByUserId = function(_, id)
		for _, p in players do
			if p.UserId == id then
				return p
			end
		end
		return nil
	end,
	Section = function(_, p)
		return p.save
	end,
	Dirty = function() end,
	RequestSave = function() end,
	GetSystem = function(_, name)
		return if name == "Bag"
			then {
				Add = function(_, p, kind)
					treats[p.UserId] = (treats[p.UserId] or 0) + (if kind == "treat" then 1 else 0)
				end,
			}
			else nil
	end,
	Bus = {
		Publish = function(_, topic, _, what)
			if topic == "Wonder" then
				table.insert(wonders, what)
			else
				print("  ", topic, what.land)
			end
		end,
	},
}
local marvel: any
marvel = Marvel.new(ctx, {
	Mount = {
		Where = function(_, p)
			return p.at
		end,
	},
	Story = { Sew = function() end },
	busy = function()
		return if now < woken + LONG then woken + LONG else nil
	end,
	quiet = function()
		gong = marvel:Free(gong, LONG)
	end,
})
local gongs = {}
local function step(seconds: number)
	for _ = 1, seconds do
		now += 1
		marvel:Step(now)
		if now >= gong then
			woken = now
			table.insert(gongs, now)
			gong = marvel:Free((Clock.next("gong", now) :: any).at, LONG)
		end
	end
end
gong = (Clock.next("gong", now) :: any).at
for id = 1, 6 do
	local at = Cords.ById.toon
	players[id] = {
		UserId = id,
		at = { x = at.x + 20, y = 0, z = at.z },
		save = { wonders = {}, pulls = {}, treats = { day = 0, n = 0 } },
	}
	marvel:Joined(players[id])
end

print("one alone, on a server of six")
local at, sure = marvel:Pull(players[1], "toon")
expect(sure).toBe(true)
expect(math.abs(at - now - Cords.NOTICE) < 2).toBe(true)
expect(global.hands.toon).toEqual({ 1 })
step(Cords.NOTICE + 2)
expect(global.wonder.by).toEqual({ 1 })
expect(global.hands.toon).toEqual({})
expect(players[1].save.pulls.toon ~= nil).toBe(true)
step(Cords.STAYS + 40)
expect(global.flowers.toon).toBe(6) -- all six were there; six people need no folk
expect(treats[1]).toBe(Cords.TREATS)

print("then five hands on toon, one on jelly, and one goes home")
local till = global.wonder.till
for id = 2, 6 do
	local when, told = marvel:Pull(players[id], "toon")
	expect(told).toBe(false)
	expect(when >= till + Cords.SAME).toBe(true)
end
marvel:Pull(players[2], "jelly")
local gone = table.remove(players, 6)
marvel:Gone(gone)
expect(global.hands.toon).toEqual({ 2, 3, 4, 5 })
expect(gone.save.pulls.toon).toBe(nil)
step(5000)
local own = {}
for i, one in wonders do
	print(
		string.format(
			"   +%5d s  %s  by %s",
			one.at - at,
			one.land,
			if type(one.by) == "table" then table.concat(one.by, " ") else "the clock"
		)
	)
	if i > 1 then
		expect(one.at - wonders[i - 1].till >= Cords.REST).toBe(true)
	end
	for _, g in gongs do
		expect(g >= one.till + Clock.QUIET or g + LONG + Clock.QUIET <= one.at).toBe(true)
	end
	if type(one.by) == "table" then
		own[one.land .. #one.by] = true
	end
end
print("   gongs", #gongs)
expect(own).toEqual({ toon1 = true, jelly1 = true, toon4 = true })
expect(#gongs >= 3).toBe(true) -- they are not pushed away

print("the walks at sunset")
local sewn, may, cleared = {}, true, 0
local frames = {}
local rounds = Rounds.new(ctx, {
	Mount = {
		Frames = function(_, name, fn)
			frames[name] = fn
		end,
	},
	Story = {
		Sewn = function(_, _, land)
			return sewn[land] == true
		end,
	},
	may = function()
		return may
	end,
	ground = function()
		return 5
	end,
	clear = function(hill, keep)
		cleared += 1
		assert(hill.key and keep(1e4, 1e4) == false)
	end,
})
now = Round.due(now) + 1440 - 5
rounds:Step(now)
now += 10
rounds:Step(now)
expect(global.rounds).toEqual({}) -- nobody has it
sewn.plush, may = true, false
rounds:Step(now)
expect(global.rounds).toEqual({})
may = true
rounds:Step(now)
local row = Round.ById.plush
expect(global.rounds.plush).toBe(now)
expect(rounds:On(row.key)).toBe(true)
expect(rounds:On("g_toon_1")).toBe(false)
local begin, n = now, 0
for _ = 0, row.long + 3 do
	now += 1
	rounds:Step(now)
	n += if frames.round_head_plush(now) then 1 else 0
end
expect(n > row.long - 3).toBe(true)
expect(global.rounds.plush).toBe(false)
expect(frames.round_basket_plush(now)).toBe(nil)
expect(cleared).toBe(2)
rounds:Step(now)
expect(global.rounds.plush).toBe(false) -- once an evening
print(string.format("   plush walked %d s", now - begin))
print("all good")
