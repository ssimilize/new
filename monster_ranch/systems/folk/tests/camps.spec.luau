-- The fires of those who have gone home: her three sit there and play as she plays; nobody can see whose they are.
local MockAdapters = require("../../../scripts/runtime/MockAdapters")
local World = require("./World")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Camp, Config = t.Shared("Folk", "Camp"), t.Shared("Folk", "Config")
	local Lands, Calendar, Lines = t.Content("Lands"), t.Content("Calendar"), t.Content("Lines")

	local TEAM = {
		{ line = "budling", stuff = "ink", coat = "golden", name = "Moppet" },
		{ line = "jellow", stuff = "jelly", name = "Bo" },
		{ line = "budling", stuff = "clay", name = "Mia" },
	}
	local function habit(n)
		local list = table.create(68, 0)
		list[1], list[7] = n, 3
		return list
	end
	local function fire(w, land)
		return w.h:Client(w.first).global.Folk.camps[land]
	end
	local function sit(w, p, land)
		local at = fire(w, land)
		w.at[p] = { x = at.x + 5, z = at.z }
	end

	describe("Camps", function()
		it("lie beside a road of every land, somewhere else each day, clear of everything", function()
			local Spots = t.Shared("Land", "Spots")
			for _, land in Lands.List do
				if not Lands.open(land.id) then
					continue
				end
				local seen = {}
				for day = 1, 12 do
					local at = Camp.places(land.id, day)[1]
					expect(at ~= nil).toBe(true)
					expect(Lands.at(at.x, at.z)).toBe(land.id)
					expect(Spots.near(land.id, at.x, at.z, Config.CAMP.ROOM)).toBe(false)
					seen[at.x .. "|" .. at.z] = true
				end
				local many = 0
				for _ in seen do
					many += 1
				end
				expect(many > 6).toBe(true)
			end
		end)

		it("somebody made up sits there as long as nobody has left", function()
			local w = World.new(t)
			local p = w:Join()
			w.h:Advance(2)
			local day = Calendar.day(w.h.adapters.Clock.Unix())
			for _, land in Lands.List do
				local at = fire(w, land.id)
				if not Lands.open(land.id) then
					expect(at).toBeNil() -- folded: nobody sits there
					continue
				end
				expect(at.day).toBe(day)
				expect(#at.team).toBe(3)
				for _, one in at.team do
					expect(Lines.ById[one.line] ~= nil).toBe(true)
				end
			end
			w.h:Reject(p, "Folk.Greet", { who = "camp_toon" }) -- from afar
			w.h:Advance(2)
			w.h:Reject(p, "Folk.Greet", { who = "camp_nowhere" })
			w.h:Advance(2)
			sit(w, p, "toon")
			w.h:Call(p, "Folk.Greet", { who = "camp_toon" })
			expect(w.fights[1].foe.key).toBe("f_camp_toon")
			expect(#w.fights[1].foe.team).toBe(3)
			expect(w.fights[1].foe.habit).toBeNil()
		end)

		it("the first win of a day is a jar, a lost ring costs nothing", function()
			local w = World.new(t)
			local p = w:Join()
			w.h:Advance(2)
			local function play(won)
				sit(w, p, "toon")
				w.h:Call(p, "Folk.Greet", { who = "camp_toon" })
				w:End(won)
				w.h:Advance(2)
			end
			play(false)
			play("draw")
			expect(#w.jars).toBe(0)
			expect(w.stars[p]).toBeNil()
			local coat = fire(w, "toon").coat
			play(true)
			play(true)
			expect(#w.jars).toBe(1)
			expect(w.jars[1].coat).toBe(coat)
			expect(w.stars[p]).toBe(Config.PAY.rival.stars)
			expect(w.h:Section(p, "Folk").sack).toBe(false)
			-- tomorrow there is another fire
			local was = fire(w, "toon")
			w.h.adapters.advance(86400)
			w.h:Advance(2)
			expect(fire(w, "toon").day).toBe(was.day + 1)
			play(true)
			expect(#w.jars).toBe(2)
		end)

		it("whoever leaves is there the next day, on every server, without a name", function()
			local network = MockAdapters.network()
			local w = World.new(t, { network = network })
			local p, stay = w:Join(4101), w:Join(4102)
			w.first = stay
			w.h:Advance(2)
			w.team[p], w.habit[p], w.pool[p] = TEAM, habit(50), 2
			w.h:Leave(p)
			w.h:Advance(1)
			local rows, key = nil, nil
			for name, record in network.shelf do
				if string.find(name, "^camps_") then
					rows, key = record.rows, name
				end
			end
			expect(string.sub(key, 1, 8)).toBe("camps_0_")
			expect(#rows).toBe(1)
			expect(rows[1].team).toEqual({
				{ line = "budling", stuff = "ink", coat = "golden" },
				{ line = "jellow", stuff = "jelly" },
				{ line = "budling", stuff = "clay" },
			})
			for name in rows[1] do
				expect(name == "team" or name == "habit").toBe(true)
			end
			-- on all shards, so that tomorrow's fire finds her
			for shard = 0, Config.CAMP.SHARDS - 1 do
				network.shelf["camps_0_" .. shard] = { rows = rows }
			end
			w.h.adapters.advance(86400)
			w.h:Advance(2)
			local at = fire(w, "toon")
			expect(at.team[2].line).toBe("jellow")
			expect(at.habit).toBeNil() -- nobody can read on the phone how she plays
			sit(w, stay, "toon")
			w.h:Call(stay, "Folk.Greet", { who = "camp_toon" })
			expect(w.fights[1].foe.habit[1]).toBe(50)
			-- another server, the same fire, even when the shelf has changed since
			for shard = 0, Config.CAMP.SHARDS - 1 do
				network.shelf["camps_0_" .. shard] = nil
			end
			local other = World.new(t, { network = network, start = w.h.adapters.Clock.Unix() })
			other:Join(4103)
			other.h:Advance(2)
			expect(fire(other, "toon").team).toEqual(at.team)
		end)

		it("takes only what it knows, and no store is no trouble", function()
			local good = Camp.row(TEAM, habit(50))
			expect(good ~= nil).toBe(true)
			expect(Camp.row(TEAM, habit(5))).toBeNil() -- nobody knows her yet
			expect(Camp.row({ TEAM[1] }, habit(50))).toBeNil()
			for _, bad in
				{
					{},
					{ team = {}, habit = habit(9) },
					{ team = { TEAM[1], TEAM[2], { line = "dragon", stuff = "ink" } }, habit = habit(9) },
					{ team = TEAM, habit = { 1, 2 } },
					{ team = TEAM, habit = table.create(68, 0 / 0) },
				}
			do
				expect(Camp.good(bad)).toBeNil()
			end
			expect(Camp.good({ team = TEAM, habit = table.create(68, 1e9) }).habit[3]).toBe(64)
			local network = MockAdapters.network()
			network.shelfDown = true
			local w = World.new(t, { network = network })
			local p = w:Join()
			w.team[p], w.habit[p] = TEAM, habit(50)
			w.h:Advance(2)
			expect(#fire(w, "plush").team).toBe(3)
			w.h:Leave(p)
			w.h:Advance(2)
		end)
	end)
end
