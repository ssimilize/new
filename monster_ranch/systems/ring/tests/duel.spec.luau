return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Meadow = require("./Meadow")(t)
	local Mirror = t.Shared("Ring", "Mirror")

	local TEAM = {
		{ line = "staticat", stuff = "ink", start = 0 },
		{ line = "budling", stuff = "jelly", start = 0 },
		{ line = "gravitoad", stuff = "clay", start = 0 },
	}

	local function pair(cup: number)
		local m = Meadow.new()
		local a, b = m:Join(TEAM, 1), m:Join(TEAM, 12)
		m.at[b] = { x = 30, z = 0 }
		m.h:Advance(1)
		return m, a, b, cup
	end

	local function duel(cup: number)
		local m, a, b = pair(cup)
		m.h:Call(a, "Ring.Duel", { user = b.UserId, cup = cup })
		expect(m.h:System("Ring"):Of(a)).toBeNil() -- it takes two
		m.h:Call(b, "Ring.Accept", { user = a.UserId })
		return m, a, b
	end

	-- Everything a client is told, as one text.
	local function text(value: any, into: { string }?, path: string?): { string }
		local list = into or {}
		local names = {}
		for key in value do
			table.insert(names, key)
		end
		table.sort(names, function(x, y)
			return tostring(x) < tostring(y)
		end)
		for _, key in names do
			local at = (path or "") .. "." .. tostring(key)
			if type(value[key]) == "table" then
				text(value[key], list, at)
			else
				table.insert(list, at .. "=" .. tostring(value[key]))
			end
		end
		return list
	end

	describe("Two people", function()
		it("nobody hears what the other one has chosen before the beat closes", function()
			local m, a, b = duel(8)
			m.h:Advance(0.8)
			local row = m:Row(a)
			local function seen()
				local fights = m.h:Client(a).global.Ring.fights
				return text(fights[row.id])
			end
			local sizes = m.h:Client(a).global.Big and text(m.h:Client(a).global.Big) or {}
			local before = seen()
			local events = #m.h:Events(a)
			m.h:Call(b, "Ring.Answer", { fight = row.id, beat = 1, size = 2, off = 0 })
			m.h:Advance(0.2)
			local after = seen()
			local changed = {}
			for i, line in after do
				if line ~= before[i] then
					table.insert(changed, line)
				end
			end
			expect(changed).toEqual({ ".sides.u" .. b.UserId .. ".answered=true" })
			expect(m.h:Client(a).global.Big and text(m.h:Client(a).global.Big) or {}).toEqual(sizes)
			expect(#m.h:Events(a)).toBe(events)
			-- both have answered: now it is open
			m.h:Call(a, "Ring.Answer", { fight = row.id, beat = 1, size = 3, off = 0 })
			m.h:Advance(0.2)
			local told = m.h:LastEvent(a, "Ring.Beat").payload
			expect(told.foe).toBe(2)
			expect(told.sides["u" .. a.UserId].won).toBe(1)
		end)

		it("have the same lights whatever they own, and nobody's Big moves", function()
			local m, a, b = duel(3)
			m.h:Advance(0.6)
			local row = m:Row(a)
			expect(row.sides["u" .. a.UserId].may).toBe(7) -- kitten, horse, house
			expect(row.sides["u" .. b.UserId].may).toBe(7)
			local free = m.Big:Free(b)
			m.h:Call(a, "Ring.Answer", { fight = row.id, beat = 1, size = 2, off = 0 })
			expect(m.h:Invoke(b, "Ring.Answer", { fight = row.id, beat = 1, size = 3, off = 0 }).ok).toBe(
				false
			)
			m.h:Advance(0.3)
			m.h:Call(b, "Ring.Answer", { fight = row.id, beat = 1, size = 1, off = 0 })
			expect(m.Big:Free(b)).toBe(free)
			expect(m.Big:Size("m_" .. a.UserId .. "_1")).toBe(0)
		end)

		it("one wins when the three of the other one sit, and both hear it", function()
			local m, a, b = duel(8)
			local clash = t.Content("Big").clash
			for _ = 1, 40 do
				local row = m:Row(a)
				if not row or row.over then
					break
				end
				m.h:Advance(0.3)
				local mine, hers = row.sides["u" .. a.UserId], row.sides["u" .. b.UserId]
				local best, x, y = -9, 0, 0
				for i = 0, 3 do
					for j = 0, 3 do
						if
							bit32.band(mine.may, 2 ^ i) ~= 0
							and bit32.band(hers.may, 2 ^ j) ~= 0
							and clash(i, j) > best
						then
							best, x, y = clash(i, j), i, j
						end
					end
				end
				m.h:Call(a, "Ring.Answer", { fight = row.id, beat = row.beat, size = x, off = 0 })
				m.h:Call(b, "Ring.Answer", { fight = row.id, beat = row.beat, size = y, off = 200 })
				m.h:Advance(row.ends - m.h.kernel.Clock.Unix() + 0.1)
			end
			m.h:Advance(3)
			expect(m:Row(a)).toBeNil()
			local won = {}
			for _, entry in m.log do
				if entry.topic == "Over" then
					won[entry.player] = entry.detail.won
				end
			end
			expect(won[a]).toBe(true)
			expect(won[b]).toBe(false)
			expect(m.busy[a]).toBeNil()
			expect(m.busy[b]).toBeNil()
		end)

		it("a slow cloud tells her, and only her, whether a kitten comes", function()
			local cloudy = nil
			for _, line in t.Content("Lines").List do
				if line.trick == "cloud" then
					cloudy = line.id
				end
			end
			local m = Meadow.new()
			local one = { { line = cloudy, stuff = "ink", start = 0 } }
			local a, b = m:Join(one, 1), m:Join(one, 1)
			m.at[b] = { x = 30, z = 0 }
			m.h:Advance(1)
			m.h:Call(a, "Ring.Duel", { user = b.UserId, cup = 8 })
			m.h:Call(b, "Ring.Accept", { user = a.UserId })
			for _ = 1, 3 do
				local row = table.clone(m:Row(a))
				local size = if row.beat % 2 == 0 then 1 else 2
				m.h:Advance(0.3)
				for _, p in { a, b } do
					m.h:Call(p, "Ring.Answer", { fight = row.id, beat = row.beat, size = size, off = 10 })
				end
				m.h:Advance(row.ends - m.h.kernel.Clock.Unix() + 0.1)
			end
			local row = m:Row(a)
			expect(row.beat).toBe(4)
			m.h:Call(a, "Ring.Power", { fight = row.id, beat = 4 })
			m.h:Advance(0.2)
			expect(m.h:LastEvent(a, "Ring.Sees")).toBeNil() -- he has not chosen yet
			expect(m.h:Client(b).global.Ring.fights[row.id].sides["u" .. a.UserId].use).toBe(false)
			m.h:Call(b, "Ring.Answer", { fight = row.id, beat = 4, size = 0, off = 10 })
			local seen = m.h:LastEvent(a, "Ring.Sees").payload
			expect(seen.kitten).toBe(true)
			expect(seen.body).toBeNil()
			expect(m.h:LastEvent(b, "Ring.Sees")).toBeNil()
		end)

		it("a question is not repeated, runs out, and goes with whoever asked", function()
			local m, a, b = pair(3)
			local c = m:Join(TEAM, 1)
			m.h:Call(a, "Ring.Duel", { user = b.UserId, cup = 3 })
			expect(m.h:Invoke(c, "Ring.Duel", { user = b.UserId, cup = 3 }).ok).toBe(false)
			expect(m.h:Invoke(b, "Ring.Accept", { user = c.UserId }).ok).toBe(false)
			m.h:Advance(26)
			expect(m.h:Invoke(b, "Ring.Accept", { user = a.UserId }).ok).toBe(false)
			m.h:Call(a, "Ring.Duel", { user = b.UserId, cup = 3 })
			m.h:Leave(a)
			m.h:Advance(1)
			expect(next(m.h:Client(b).global.Ring.asks)).toBeNil()
		end)

		it("both see themselves on their own side", function()
			local row = {
				over = false,
				foe = { user = 2, max = 2, need = 3, name = "Bo" },
				sides = {
					u1 = { user = 1, line = "a", stuff = "ink", coat = false, body = 2, stars = 1, act = 1 },
					u2 = { user = 2, line = "b", stuff = "clay", coat = false, body = 0, stars = 2, act = 2 },
				},
			}
			expect(Mirror.row(row, "u1").foe.line).toBe("b")
			expect(Mirror.row(row, "u2").foe.line).toBe("a")
			expect(Mirror.row(row, "u2").sides.u1).toBeNil()
			expect(Mirror.row(row, "u9").foe.line).toBe("b")
			local event = {
				foe = 0,
				foeStars = 2,
				foeIndex = 2,
				lost = 0,
				over = "us",
				power = "bolt",
				rests = { foe = 2 },
				sides = { u1 = { body = 1, won = 1, tie = false, got = 0, gain = 1, stars = 1, monster = 1 } },
			}
			local hers = Mirror.beat(event, row, "u2")
			expect(hers.foe).toBe(1)
			expect(hers.sides.u2.won).toBe(-1)
			expect(hers.sides.u2.body).toBe(0)
			expect(hers.sides.u2.stars).toBe(2)
			expect(hers.sides.u2.power).toBe("bolt")
			expect(hers.rests).toEqual({ u2 = 2 })
			expect(hers.over).toBe("foe")
			expect(Mirror.beat(event, row, "u1")).toBe(event)
		end)
	end)
end
