return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Meadow = require("./Meadow")(t)
	local Config, Mirror = t.Shared("Ring", "Config"), t.Shared("Ring", "Mirror")

	local TEAM = {
		{ line = "staticat", stuff = "ink", start = 0 },
		{ line = "budling", stuff = "jelly", start = 0 },
		{ line = "gravitoad", stuff = "clay", start = 0 },
	}

	local function pair(cup: number, options: any?)
		local m = Meadow.new(options)

		local a, b = m:Join(TEAM, 1), m:Join(TEAM, 12)
		m.at[b] = { x = 30, z = 0 }
		m.h:Advance(1)
		return m, a, b, cup
	end

	local function duel(cup: number)
		local m, a, b = pair(cup)
		m.h:Call(a, "Ring.Duel", { user = b.UserId, cup = cup })
		expect(m.h:System("Ring"):Of(a)).toBeNil() -- it takes two
		m.h:Call(b, "Ring.Duel", { user = a.UserId, cup = 3 })
		return m, a, b
	end

	it(
		"the week of the other one's team: each plays what the other has brought, and nothing of it stays",
		function()
			local m = Meadow.new({ weather = "clear" })
			local a = m:Join({ { line = "staticat", stuff = "ink", start = 0 } }, 1)
			local b = m:Join({
				{ line = "gravitoad", stuff = "clay", start = 0 },
				{ line = "budling", stuff = "jelly", start = 0 },
			}, 12)
			m.at[b] = { x = 30, z = 0 }
			m.h:Advance(1)
			local Ring = m.h:System("Ring")
			local id = Ring:Duel(a, b, 3, 8)
			expect(id ~= nil).toBe(true)
			local row = Ring:Of(a)
			local mine, its = row.sides["u" .. a.UserId], row.sides["u" .. b.UserId]
			expect(row.law).toBe("lent")
			expect({ #mine.team, mine.team[1].line, mine.team[2].line }).toEqual({ 2, "gravitoad", "budling" })
			expect({ #its.team, its.team[1].line, its.team[1].stuff }).toEqual({ 1, "staticat", "ink" })
			expect(row.foe.line).toBe("staticat")
			expect({ mine.most, its.most }).toEqual({ 2, 2 })
			-- They play it to the end with what they were given; nobody's own monster has learnt or lost anything.
			for _ = 1, 60 do
				row = Ring:Of(a)
				if not row or row.over then
					break
				end
				for _, one in { a, b } do
					local side = row.sides["u" .. one.UserId]
					for size = (row.beat + (if one == a then 0 else 1)) % 3, 6 do
						if bit32.btest(side.may, bit32.lshift(1, size % 3)) then
							m.h:Invoke(
								one,
								"Ring.Answer",
								{ fight = row.id, beat = row.beat, size = size % 3 }
							)
							break
						end
					end
				end
				m.h:Advance(1)
			end
			m.h:Advance(12)
			expect(Ring:Of(a)).toBeNil()
			expect(Ring:Of(b)).toBeNil()
			-- A rival whose cup says so lends his, and takes hers.
			Ring:Start({ a }, {
				key = "f_cup",
				line = "budling",
				stuff = "ink",
				team = { { line = "inklet", stuff = "ink" }, { line = "budling", stuff = "ink" } },
				size = 1,
				kind = "rival",
				brain = "even",
				cup = 3,
				law = 8,
			})
			row = Ring:Of(a)
			expect(row.sides["u" .. a.UserId].team[1].line).toBe("inklet")
			expect({ row.foe.line, #row.foe.team }).toEqual({ "staticat", 1 })
		end
	)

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
			m.h:Call(b, "Ring.Answer", { fight = row.id, beat = 1, size = 2 })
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
			-- the beat is over: now it is open
			m.h:Call(a, "Ring.Answer", { fight = row.id, beat = 1, size = 3 })
			m:Next(a)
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
			m.h:Call(a, "Ring.Answer", { fight = row.id, beat = 1, size = 2 })
			expect(m.h:Invoke(b, "Ring.Answer", { fight = row.id, beat = 1, size = 3 }).ok).toBe(false)
			m.h:Advance(0.3)
			m.h:Call(b, "Ring.Answer", { fight = row.id, beat = 1, size = 1 })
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
				m.h:Call(a, "Ring.Answer", { fight = row.id, beat = row.beat, size = x })
				m.h:Call(b, "Ring.Answer", { fight = row.id, beat = row.beat, size = y })
				m.h:Advance(row.ends - m.h.kernel.Clock.Unix() + 0.1)
			end
			m.h:Advance(Config.OVER + 1.5)
			expect(m:Row(a)).toBeNil()
			local told = {}
			for _, entry in m.log do
				if entry.topic == "Over" then
					told[entry.player] = entry.detail
				end
			end
			expect(told[a].won).toBe(true)
			expect(told[b].won).toBe(false)
			expect(told[a].first and told[b].first).toBe(true)
			expect(told[b].real).toBe(true)
			expect(m.busy[a]).toBeNil()
			expect(m.busy[b]).toBeNil()
		end)

		it("counts once a day for each pair, and only when the loser was there", function()
			local m, a, b = duel(3)
			local function over(plays: boolean)
				for _ = 1, 200 do
					local row = m:Row(a)
					if not row or row.over then
						break
					end
					local mine = row.sides["u" .. a.UserId]
					for body = 0, 2 do -- she taps something, the other one never does
						if bit32.band(mine.may, 2 ^ body) ~= 0 then
							m.h:Invoke(a, "Ring.Answer", { fight = row.id, beat = row.beat, size = body })
							break
						end
					end
					if plays then
						local hers = row.sides["u" .. b.UserId]
						for body = 0, 2 do
							if bit32.band(hers.may, 2 ^ body) ~= 0 then
								m.h:Invoke(b, "Ring.Answer", { fight = row.id, beat = row.beat, size = body })
							end
						end
					end
					m.h:Advance(0.4)
				end
				m.h:Advance(Config.OVER + 1.5)
				local list = {}
				for _, entry in m.log do
					if entry.topic == "Over" then
						list[entry.player] = entry.detail
					end
				end
				return list
			end
			local told = over(false) -- b has walked off: it is over for him, and nobody has earned anything
			expect(told[a].first).toBe(false)
			expect(told[b].real).toBe(false)
			local function again()
				m.h:Advance(30)
				m.h:Call(a, "Ring.Duel", { user = b.UserId, cup = 3 })
				m.h:Call(b, "Ring.Duel", { user = a.UserId, cup = 3 })
				return over(true)
			end
			told = again()
			expect(told[a].first and told[b].first).toBe(true)
			told = again()
			expect(told[a].first or told[b].first).toBe(false)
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
			m.h:Call(b, "Ring.Duel", { user = a.UserId, cup = 3 })
			for _ = 1, 3 do
				local row = table.clone(m:Row(a))
				local odd = row.beat % 2
				m.h:Advance(0.3)
				m.h:Call(a, "Ring.Answer", { fight = row.id, beat = row.beat, size = 1 + odd })
				m.h:Call(b, "Ring.Answer", { fight = row.id, beat = row.beat, size = 2 - odd })
				m.h:Advance(row.ends - m.h.kernel.Clock.Unix() + 0.1)
			end
			local row = m:Row(a)
			expect(row.beat).toBe(4)
			m.h:Call(a, "Ring.Power", { fight = row.id, beat = 4 })
			m.h:Advance(0.2)
			expect(m.h:LastEvent(a, "Ring.Sees")).toBeNil() -- he has not chosen yet
			expect(m.h:Client(b).global.Ring.fights[row.id].sides["u" .. a.UserId].use).toBe(false)
			m.h:Call(b, "Ring.Answer", { fight = row.id, beat = 4, size = 0 })
			local seen = m.h:LastEvent(a, "Ring.Sees").payload
			expect(seen.kitten).toBe(true)
			expect(seen.body).toBeNil()
			expect(m.h:LastEvent(b, "Ring.Sees")).toBeNil()
		end)

		it("a question runs out, goes with whoever asked, and nobody pushes in between", function()
			local m, a, b = pair(3)
			local c = m:Join(TEAM, 1)
			local function asks(from, to)
				return m.h:Invoke(from, "Ring.Duel", { user = to.UserId, cup = 3 }).ok
			end
			expect(asks(a, b)).toBe(true)
			expect(asks(c, b)).toBe(false)
			m.h:Advance(26)
			expect(asks(b, a)).toBe(true) -- too late for a yes: this is a question of his own
			expect(m:Row(a)).toBeNil()
			m.h:Advance(26)
			expect(asks(a, b)).toBe(true)
			m.h:Leave(a)
			m.h:Advance(1.1)
			expect(asks(c, b)).toBe(true)
			expect(m:Row(b)).toBeNil()
		end)

		it("who may ask whom is folk's to say, and folk hears the yes", function()
			local told, open = {}, false
			local folk = {

				MayAsk = function()
					return open, "Not just now."
				end,
				Ask = function(_, from, to, kind, seconds, more)
					table.insert(told, { from, to, kind, seconds > 10, more.cup })
				end,
				Said = function(_, from, to, yes)
					table.insert(told, { from, to, yes })
				end,
			}
			local m, a, b = pair(3, { folk = folk })
			expect(m.h:Invoke(a, "Ring.Duel", { user = b.UserId, cup = 8 }).ok).toBe(false)
			open = true

			m.h:Advance(1.1)
			m.h:Call(a, "Ring.Duel", { user = b.UserId, cup = 8 })
			m.h:Call(b, "Ring.Duel", { user = a.UserId, cup = 3 })
			expect(#told).toBe(2)
			expect(told[1][3]).toBe("ring")
			expect(told[1][5]).toBe(8)
			expect(told[2][1] == a and told[2][2] == b and told[2][3]).toBe(true)
			expect(m:Row(a).foe.cup).toBe(8) -- the cup of whoever has asked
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
