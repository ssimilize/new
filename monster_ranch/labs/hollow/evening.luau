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

local Wonders = Loader.get("Content.Wonders")
local now, gong, woken =
	1798200000 // Wonders.HOUR * Wonders.HOUR + Wonders.FIRST + Wonders.HOUR / 2 - 300, 0, -1e9
local global: any, players: { any }, treats = {}, {}, {}
local LONG = 420
local wonders, stars = {}, {}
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
				Add = function(_, p, kind, _, n)
					treats[p.UserId] = (treats[p.UserId] or 0) + (if kind == "treat" then 1 else 0)
					stars[p.UserId] = (stars[p.UserId] or 0) + (if kind == "star" then n else 0)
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
	Story = {
		Sew = function() end,
		Sewn = function(_, p, land, piece)
			local kinds = p.kinds and p.kinds[land]
			return not kinds or table.find(kinds, (string.match(piece, "^%a+"))) ~= nil
		end,
	},
	busy = function()
		return if now < woken + LONG then woken + LONG else nil
	end,
	walks = function()
		return nil
	end,
	quiet = function()
		gong = marvel:Free(gong, LONG)
	end,
})
local gongs = {}
local function step(seconds: number)
	local till = now + seconds
	while now < till - 0.01 do
		now += 0.7 -- the clock of a server never strikes whole seconds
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
		save = { wonders = {}, pulls = {}, paid = {}, treats = { day = 0, n = 0 } },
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
expect(stars[1]).toBe(500)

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
print("   stars", table.concat({ stars[1], stars[2], stars[6] or 0 }, " "))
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

print("many hands: six hearts here, four there")
now += 86400
players[2].kinds = { toon = { "baron", "wrong", "hole", "hill" } }
players[3].kinds = { toon = { "champion", "family", "game", "shape", "rain", "dream" } }
players[4].kinds, players[5].kinds, players[1].kinds = { toon = {} }, { toon = { "hole" } }, { toon = {} }
for _, p in players do
	marvel:Sewn(p)
end
step(Wonders.HOUR - (now - Wonders.FIRST) % Wonders.HOUR + Wonders.HOUR / 2 - 300)
expect(global.reach.toon).toBe(true)
expect(marvel:Lit(players[2], "toon")).toBe(1 + 2 + 16 + 32)
marvel:Pull(players[2], "toon")
expect(global.threads.toon).toBe(51)
expect(global.could.toon).toEqual({
	["3"] = 3,
	["4"] = 3,
	["7"] = 3,
	["8"] = 3,
	["9"] = 3,
	["10"] = 3,
})
local before = #wonders
step(1500) -- one hand with four hearts wakes nothing, whatever the clock does
for i = before + 1, #wonders do
	expect(wonders[i].by).toBe(nil)
end
expect(global.hands.toon).toEqual({ 2 })
marvel:Pull(players[3], "toon")
expect(global.threads.toon).toBe(Cords.ALL)
expect(global.could.toon).toEqual({})
for _ = 1, 5000 do
	step(1)
	if global.wonder and type(global.wonder.by) == "table" then
		break
	end
end
expect(global.wonder.by).toEqual({ 2, 3 })
expect(global.threads.toon).toBe(0)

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
