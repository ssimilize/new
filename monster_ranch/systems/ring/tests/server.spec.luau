-- A fight on the server: from the bow to the lights in her hand, and everything a cheat or a bad line can do to it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Meadow = require("./Meadow")(t)
	local Config = t.Shared("Ring", "Config")

	local function events(m, p)
		return m.h:Events(p, "Ring.Beat")
	end

	local function challenge(m, p, key)
		return m.h:Call(p, "Ring.Challenge", { key = key }).fight
	end

	-- Plays to the end with the right answer each time. Returns the number of beats.
	local function win(m, p)
		local beats = 0
		for _ = 1, 200 do
			local row = m:Seen(p)
			if not row then
				return beats
			end
			if not row.over and row.beat > beats then
				beats = row.beat
				local r = m.h:Invoke(p, "Ring.Answer", { fight = row.id, beat = row.beat, size = m:Right(p) })
				assert(r.ok, r.error)
			end
			m.h:Advance(0.3)
		end
		error("no end")
	end

	describe("The bow", function()
		it("waits for a body that has not come to her phone, once and never longer than it may", function()
			local m = Meadow.new()
			local p = m:Join(nil, 3)
			local id = challenge(m, p, m:Wild({ size = 2 }))
			local ends = m:Row(p).ends
			m.h:Call(p, "Ring.Stay", { fight = id, here = false })
			expect(math.abs(m:Row(p).ends - ends - Config.STAY) < 0.01).toBe(true)
			m.h:Advance(1.5)
			expect(m:Row(p).foe.turn ~= 1).toBe(true) -- it has not changed yet
			m.h:Call(p, "Ring.Stay", { fight = id, here = true })
			local late = m:Row(p).ends - ends
			expect(late >= 1.5 and late < 2.2).toBe(true)
			-- Whoever wants more than that gets nothing.
			m.h:Advance(0.6)
			m.h:Invoke(p, "Ring.Stay", { fight = id, here = false })
			expect(math.abs(m:Row(p).ends - ends - late) < 0.01).toBe(true)
			expect(win(m, p) >= 5).toBe(true)
		end)
		it("begins by itself when that phone says nothing more, and later beats wait for nobody", function()
			local m = Meadow.new()
			local p = m:Join(nil, 3)
			m.h:Section(p, "Ring").fights = 99 -- somebody new is waited for in any case
			local id = challenge(m, p, m:Wild({ size = 2 }))
			m.h:Call(p, "Ring.Stay", { fight = id, here = false })
			m.h:Advance(Config.BOW + Config.STAY + 3.4)
			local row = m:Row(p)
			expect(row.beat >= 2).toBe(true)
			m.h:Invoke(p, "Ring.Stay", { fight = id, here = false })
			expect(m:Row(p).ends).toBe(row.ends)
		end)
	end)

	describe("A fight against a wild one", function()
		it("goes from the bow to its lights in her hand", function()
			local m = Meadow.new()
			local p = m:Join(nil, 3)
			local key = m:Wild({ size = 2 })
			local id = challenge(m, p, key)
			expect(m.busy[p]).toBe("ring")
			expect(m.held[key]).toBe("ring")
			local row = m:Row(p)
			expect(row.id).toBe(id)
			expect(row.foe.body).toBe(2)
			local beats = win(m, p)
			expect(beats >= 5 and beats <= 16).toBe(true)
			m.h:Advance(3)
			expect(m:Row(p)).toBeNil()
			expect(m.busy[p]).toBeNil()
			expect(m.held[key]).toBeNil()
			local over = m.log[#m.log]
			expect(over.topic).toBe("Over")
			expect(over.detail.won).toBe(true)
			expect(over.detail.first).toBe(true)
			expect(over.detail.foe.size).toBe(2)
			local chosen = 0
			for _, n in m.Ring:Habit(p) do
				chosen += n
			end
			expect(chosen).toBe(beats)
			-- House to horse 2 lights, horse to kitten 1: they are hers for a while.
			expect(m.Big:Size(key)).toBe(0)
			expect(m.h:Session(p, "Big").pool).toBe(3)
			local borrowed = 0
			for _, loan in m.h:Session(p, "Big").loans do
				borrowed += loan.n
			end
			expect(borrowed).toBe(3)
			expect(m.bag["u" .. p.UserId .. " star all"]).toBe(Config.STARS[3])
			expect(m.memories["u" .. p.UserId .. " m1 fight"]).toBe(true)
			expect(m.memories["u" .. p.UserId .. " m1 giant"]).toBe(true)
		end)

		it("won or lost: from now on she knows what this stuff does", function()
			local m = Meadow.new()
			local p = m:Join(nil, 3)
			local function known()
				return m.h:Section(p, "Ring").tricks or {}
			end
			challenge(m, p, m:Wild({ size = 1, stuff = "foil" }))
			expect(m:Row(p).foe.trick).toBe(true)
			win(m, p)
			expect(known()).toEqual({ foil = true })
			local last = m.h:LastEvent(p, "Ring.Beat").payload
			expect(last.learnt).toEqual({ ["u" .. p.UserId] = true })
			m.h:Advance(Config.OVER + 2.5)
			expect(m.h:Client(p).profile.Ring.tricks.foil).toBe(true)
			-- Losing teaches as much.
			challenge(m, p, m:Wild({ size = 1, stuff = "jelly" }))
			for _ = 1, 30 do
				local row = m:Seen(p)
				if not row or row.over then
					break
				end
				m.h:Invoke(p, "Ring.Answer", { fight = row.id, beat = row.beat, size = m:Wrong(p) })
				m:Next(p)
			end
			m.h:Advance(Config.OVER + 2.5)
			expect(m.log[#m.log].detail.won).toBe(false)
			expect(known()).toEqual({ foil = true, jelly = true })
			-- The second time it is no news; an old hill has no habit of its own; whoever runs away has seen nothing.
			challenge(m, p, m:Wild({ size = 1, stuff = "foil" }))
			win(m, p)
			expect(m.h:LastEvent(p, "Ring.Beat").payload.learnt).toBeNil()
			m.h:Advance(Config.OVER + 2.5)
			local id = challenge(m, p, m:Wild({ size = 1, stuff = "moon" }))
			m.h:Call(p, "Ring.Flee", { fight = id })
			m.h:Advance(Config.OVER + 2.5)
			challenge(m, p, m:Wild({ size = 3, stuff = "clay" }))
			expect(m:Row(p).foe.trick).toBe(false)
			expect(known()).toEqual({ foil = true, jelly = true })
			local told = 0
			for _, one in m.log do
				told += if one.topic == "Trick" then 1 else 0
			end
			expect(told).toBe(2)
		end)

		it("pays once a day", function()
			local m = Meadow.new()
			local p = m:Join(nil, 3)
			local key = m:Wild({ size = 1 })
			for _ = 1, 2 do
				challenge(m, p, key)
				win(m, p)
				m.h:Advance(3)
			end
			expect(m.log[#m.log].detail.won).toBe(true)
			expect(m.log[#m.log].detail.first).toBe(false)
			expect(m.bag["u" .. p.UserId .. " star all"]).toBe(Config.STARS[2])
		end)

		it("shows its body before the clash, and only shortly before it has it", function()
			local m = Meadow.new()
			local p = m:Join(nil, 3)
			m.h:Section(p, "Ring").fights = 99 -- nobody waits for her
			challenge(m, p, m:Wild({ size = 3 }))
			for _ = 1, 3 do
				local row = m:Seen(p)
				if not row then
					break
				end
				local now = m.h.kernel.Clock.Unix()
				expect(now >= row.at - Config.LEAD - 0.01).toBe(true)
				expect(now < row.at + 0.1).toBe(true)
				expect(row.ends - row.at > 0.55).toBe(true)
				m.h:Invoke(p, "Ring.Answer", { fight = row.id, beat = row.beat, size = m:Right(p) })
				m.h:Advance(row.ends - now + 0.1)
			end
		end)

		it("waits for whoever has gone silent, and trots off after a while: nobody has lost", function()
			local m = Meadow.new()
			local p = m:Join({ {}, {}, {} }, 1)
			local key = m:Wild({ size = 3 })
			m.h:Section(p, "Ring").fights = 99
			challenge(m, p, key)
			local began = m.h.kernel.Clock.Unix()
			m.h:Advance(Config.BOW + 2.4 + 6) -- one beat goes by without a word of hers, the second one waits
			expect(m:Row(p).beat).toBe(2)
			expect(math.abs(m:Row(p).hush - began) < 0.3).toBe(true)
			m.h:Advance(14)
			expect(m:Row(p).beat).toBe(2)
			-- A tap, and it goes on where it stood.
			m.h:Call(p, "Ring.Answer", { fight = m:Row(p).id, beat = 2, size = m:Right(p) })
			m.h:Advance(1)
			expect(m:Row(p).beat).toBe(3)
			expect(m:Row(p).hush).toBe(false)
			local said = m.h.kernel.Clock.Unix() - 1
			while m.h.kernel.Clock.Unix() < said + Config.GONE + 1 do
				expect(m:Row(p).over).toBe(false)
				m.h:Advance(1)
				if m:Row(p).over then
					break
				end
			end
			expect(m:Row(p).over).toBe("draw")
			expect(m:Row(p).away).toBe(true)
			expect(math.abs(m.h.kernel.Clock.Unix() - said - Config.GONE) < 1.5).toBe(true)
			m.h:Advance(Config.TROT + 0.5)
			expect(m:Row(p)).toBeNil()
			expect(m.busy[p]).toBeNil()
			expect(m.held[key]).toBeNil()
			expect(m.log[#m.log].detail.won).toBe(false)
			expect(m.log[#m.log].detail.draw).toBe(true)
		end)

		it("nose to nose nothing is chosen any more", function()
			local m = Meadow.new()
			local p = m:Join(nil, 3)
			challenge(m, p, m:Wild({ size = 1 }))
			local row = m:Seen(p)
			m.h:Advance(3) -- the beat waits for her: her tap closes it at once, and it is a tie
			m.h:Call(p, "Ring.Answer", { fight = row.id, beat = 1, size = m:Row(p).foe.body })
			m.h:Reject(p, "Ring.Answer", { fight = row.id, beat = 1, size = 0 })
			expect(m.Big:Size("m_" .. p.UserId .. "_1")).toBe(m:Row(p).foe.body)
			expect(m.h:LastEvent(p, "Ring.Nose") ~= nil).toBe(true)
		end)

		it("does not begin without somebody new: the first question waits for her first tap", function()
			local m = Meadow.new()
			local p = m:Join(nil, 3)
			challenge(m, p, m:Wild({ size = 1 }))
			m.h:Advance(Config.GONE - 6)
			expect(m:Row(p).beat).toBe(1)
			m.h:Call(p, "Ring.Answer", { fight = m:Row(p).id, beat = 1, size = m:Right(p) })
			m.h:Advance(1)
			expect(m:Row(p).beat).toBe(2)
			expect(events(m, p)[1].payload.sides["u" .. p.UserId].won).toBe(1)
		end)

		it("tells when one monster alone has won, with nobody on the bench and no friend", function()
			local function won(team: any, friend: boolean): any
				local m = Meadow.new()
				local p, q = m:Join(team, 12), m:Join(nil, 3)
				local id = challenge(m, p, m:Wild({ size = 1 }))
				if friend then
					m.h:Call(q, "Ring.Join", { fight = m:Row(p).id })
				end
				for _ = 1, 200 do
					local row = m:Row(p)
					if not row or row.over then
						break
					end
					row = m:Seen(p)
					if row and not row.over then
						m.h:Invoke(p, "Ring.Answer", { fight = row.id, beat = row.beat, size = m:Right(p) })
					end
					m.h:Advance(0.6)
				end
				m.h:Advance(Config.OVER + 2.5)
				for _, one in m.log do
					if one.topic == "Over" and one.player == p then
						expect(one.detail.won).toBe(true)
						return one.detail.alone
					end
				end
				return id
			end
			local one = { { line = "staticat" } }
			expect(won(one, false)).toBe("staticat")
			expect(won(one, true)).toBe(false)
			expect(won({ { line = "staticat" }, { line = "budling" } }, false)).toBe(false)
		end)

		it("waits for the first tap of somebody new, and only for hers", function()
			local m = Meadow.new()
			local p = m:Join(nil, 3)
			challenge(m, p, m:Wild({ size = 1 }))
			local row = m:Seen(p)
			local beat, ends = row.beat, row.ends
			expect(row.patient).toBe(Config.PATIENCE)
			m.h:Advance(ends + 0.5 - m.h.kernel.Clock.Unix())
			m.h:Call(p, "Ring.Answer", { fight = row.id, beat = beat, size = m:Right(p) })
			expect(#events(m, p)).toBe(1)
			expect(events(m, p)[1].payload.sides["u" .. p.UserId].won).toBe(1)
			expect(m:Row(p).ends > ends + 0.5 + 1.5).toBe(true) -- the next one begins after that
			-- That second melts: after ten fights it is whole, half way to the twenty-fifth it is half, then it is gone.
			expect(Config.patience(0)).toBe(Config.PATIENCE)
			expect(Config.patience(Config.FIRST)).toBe(Config.PATIENCE)
			expect(math.abs(Config.patience(17.5) - Config.PATIENCE / 2) < 0.01).toBe(true)
			expect(Config.patience(Config.MELTS)).toBe(false)
			m.h:Section(p, "Ring").fights = Config.MELTS
			m.h:Call(p, "Ring.Flee", { fight = row.id })
			m.h:Advance(3)
			challenge(m, p, m:Wild({ size = 1 }))
			expect(m:Row(p).patient).toBe(false)
		end)

		it("in a land farther out it shows itself later, and glows before it does its trick", function()
			local lag = Config.lag
			expect(lag(1)).toBe(0.5)
			expect(lag(3)).toBe(0.7)
			expect(lag(9)).toBe(1)
			expect(lag(9, true)).toBe(1.6)
			local function played(land)
				local at = t.Content("Lands").ById[land]
				local m = Meadow.new()
				local p = m:Join(nil, 3)
				m.at[p] = { x = at.x, z = at.z }
				challenge(
					m,
					p,
					m:Wild({ x = at.x + 10, z = at.z, size = 2, line = "silklet", stuff = "paint" })
				)
				local glowed, used = nil, nil
				for _ = 1, 60 do
					local row = m:Row(p)
					if not row or used then
						break
					end
					if row.foe.glows then
						glowed = glowed or row.beat
					end
					if row.foe.turn == row.beat and row.foe.use then
						used = row.beat
					elseif row.foe.turn == row.beat then
						-- the wrong answer each time would end it too early: one and one
						local size = if row.beat % 2 == 0 then m:Right(p) else m:Wrong(p)
						m.h:Invoke(p, "Ring.Answer", { fight = row.id, beat = row.beat, size = size })
					end
					m.h:Advance(0.25)
				end
				return glowed, used
			end
			-- Counted as they open, not as they lie on the map: Plush is the second land, Jelly the third.
			expect(played("toon")).toBe(nil)
			expect(played("plush")).toBe(nil)
			local glowed, used = played("jelly")
			expect(glowed ~= nil).toBe(true)
			expect(used).toBe(glowed + 1)
		end)

		it("a moon one yawns before it becomes a kitten, and only then", function()
			local m = Meadow.new()
			local p = m:Join(nil, 8)
			local yawned, kittens = 0, 0
			for _ = 1, 12 do
				local id = challenge(m, p, m:Wild({ size = 2, line = "twinklet", stuff = "moon" }))
				local seen, was = {}, 2
				for _ = 1, 60 do
					local row = m:Row(p)
					if not row or row.over then
						break
					end
					if row.foe.turn ~= row.beat then
						seen[row.beat] = row.foe.yawns
					elseif seen[row.beat] ~= nil then
						local kitten = row.foe.body == 0 and was > 0
						expect(seen[row.beat]).toBe(kitten)
						kittens += if kitten then 1 else 0
						yawned += if seen[row.beat] then 1 else 0
						was, seen[row.beat] = row.foe.body, nil
						m.h:Invoke(p, "Ring.Answer", { fight = id, beat = row.beat, size = m:Wrong(p) })
					end
					m.h:Advance(0.1)
				end
				if m:Row(p) and not m:Row(p).over then
					m.h:Invoke(p, "Ring.Flee", { fight = id })
				end
				m.h:Advance(5)
			end
			expect(yawned > 2).toBe(true)
			expect(yawned).toBe(kittens)
		end)

		it("an old hill of the last lands feints, and is honest at the clash", function()
			local function feints(x: number, z: number): (number, number)
				local m = Meadow.new()
				local p = m:Join(nil, 8)
				m.at[p] = { x = x, z = z }
				challenge(m, p, m:Wild({ x = x + 10, z = z, size = 3, line = "twinklet", stuff = "moon" }))
				local lies, beats, shown = 0, 0, {}
				for _ = 1, 400 do
					local row = m:Row(p)
					if not row or row.over then
						break
					end
					local beat = row.beat
					if row.foe.turn == beat then
						if shown[beat] == nil then
							beats += 1
						elseif shown[beat] ~= row.foe.body then
							lies += 1
							-- She has time to answer what it really is.
							expect(row.ends - row.at >= Config.CLOSE + Config.LEAST - 0.01).toBe(true)
						end
						shown[beat] = row.foe.body
						-- Right and wrong in turns: it is to last.
						local size = if beat % 2 == 0 then m:Right(p) else m:Wrong(p)
						m.h:Invoke(p, "Ring.Answer", { fight = row.id, beat = beat, size = size })
					end
					m.h:Advance(0.1)
				end
				for _, event in events(m, p) do
					expect(event.payload.foe).toBe(shown[event.payload.beat])
				end
				return lies, beats
			end
			local lies, beats = feints(1300, -1300)
			expect(beats > 3).toBe(true)
			expect(lies > 0 and lies < beats).toBe(true)
			expect((feints(0, 0))).toBe(0)
		end)
	end)

	describe("The laziest cheats", function()
		it("a body she has no lights for, the one she has, another beat; and the last word counts", function()
			local m = Meadow.new()
			local p = m:Join(nil, 1)
			challenge(m, p, m:Wild({ size = 3 }))
			local row = table.clone(m:Seen(p))
			local function answer(size, beat)
				m.h:Advance(0.26) -- not because she is too fast
				return m.h:Invoke(p, "Ring.Answer", { fight = row.id, beat = beat or row.beat, size = size })
			end
			expect(answer(2).ok).toBe(false)
			expect(answer(3).ok).toBe(false)
			expect(answer(1, row.beat + 1).ok).toBe(false)
			expect(answer(1).ok).toBe(true)
			expect(answer(0).ok).toBe(true) -- she has thought better of it
			expect(answer(1).ok).toBe(true)
			m:Next(p)
			row = table.clone(m:Seen(p))
			expect(row.beat).toBe(2)
			expect(events(m, p)[1].payload.sides["u" .. p.UserId].body).toBe(1)
			expect(answer(0, 3).ok).toBe(false)
			expect(answer(1).ok).toBe(false) -- she is one already
			expect(answer(0).ok).toBe(true)
		end)

		it("a tap after the beat has closed, or from outside the fight", function()
			local m = Meadow.new()
			local p, q = m:Join(nil, 3), m:Join(nil, 3)
			challenge(m, p, m:Wild({ size = 3 }))
			m.h:Section(p, "Ring").fights = 99
			m.h:Call(p, "Ring.Flee", { fight = m:Row(p).id })
			m.h:Advance(3)
			challenge(m, p, m:Wild({ size = 3 }))
			local row = m:Seen(p)
			local beat, ends = row.beat, row.ends
			m.h:Reject(q, "Ring.Answer", { fight = row.id, beat = beat, size = 1 })
			m.h:Advance(ends - m.h.kernel.Clock.Unix())
			m.h:Reject(p, "Ring.Answer", { fight = row.id, beat = beat, size = 1 })
			expect(#events(m, p)).toBe(1)
		end)

		it("a tap that was on its way still counts", function()
			local m = Meadow.new()
			local p = m:Join(nil, 3)
			challenge(m, p, m:Wild({ size = 3 }))
			local row = m:Seen(p)
			m.h:Advance(row.ends - Config.CLOSE + Config.GRACE - 0.06 - m.h.kernel.Clock.Unix())
			m.h:Call(p, "Ring.Answer", { fight = row.id, beat = row.beat, size = 1 })
		end)

		it("a fight from far away, two at once, one that belongs to somebody else", function()
			local m = Meadow.new()
			local p, q = m:Join(nil, 3), m:Join(nil, 3)
			local far, near = m:Wild({ x = 400 }), m:Wild({ x = 30 })
			local hers = m:Wild({ only = 77 })
			m.h:Reject(p, "Ring.Challenge", { key = far })
			m.h:Advance(2)
			m.h:Reject(p, "Ring.Challenge", { key = hers })
			m.h:Advance(2)
			challenge(m, p, near)
			m.h:Advance(2)
			m.h:Reject(q, "Ring.Challenge", { key = near })
			expect(m.busy[q]).toBeNil()
			m.h:Reject(p, "Ring.Challenge", { key = m:Wild({ x = 10 }) })
			m.h:Advance(2)
			m.h:Reject(p, "Ring.Power", { fight = m:Row(p).id, beat = m:Row(p).beat }) -- it is not charged yet
		end)

		it("nobody else can hold it while it is in a fight, and her lights come back", function()
			local m = Meadow.new()
			local p = m:Join(nil, 3)
			local key = m:Wild({ size = 2 })
			challenge(m, p, key)
			win(m, p)
			m.h:Advance(100)
			expect(m.Big:Size(key)).toBe(2)
			expect(#m.h:Session(p, "Big").loans).toBe(0)
		end)
	end)

	describe("Coming and going", function()
		it("she runs away: everything is free again", function()
			local m = Meadow.new()
			local p = m:Join(nil, 3)
			local key = m:Wild({})
			local id = challenge(m, p, key)
			m:Seen(p)
			m.h:Call(p, "Ring.Flee", { fight = id })
			expect(m:Row(p)).toBeNil()
			expect(m.held[key]).toBeNil()
			expect(m.busy[p]).toBeNil()
			expect(m.log[#m.log].detail.won).toBe(false)
			m.h:Advance(5)
			challenge(m, p, key)
		end)

		it("she leaves while the last clash is still on its way to her: she has won", function()
			local m = Meadow.new()
			local p = m:Join(nil, 3)
			local id, said = challenge(m, p, m:Wild({ size = 2 })), 0
			for _ = 1, 900 do
				local row = m:Row(p)

				if row.over then
					break
				end
				if row.foe.turn == row.beat and row.beat > said then
					said = row.beat
					m.h:Call(p, "Ring.Answer", { fight = id, beat = row.beat, size = m:Right(p) })
				end
				m.h:Advance(0.05)
			end
			m.h:Call(p, "Ring.Flee", { fight = id })
			m.h:Advance(Config.OVER + 2.5)
			expect(m.log[#m.log].detail.won).toBe(true)
			expect(m.log[#m.log].detail.first).toBe(true)
			expect(m:Row(p)).toBeNil()
		end)

		it("her line breaks in the middle", function()
			local m = Meadow.new()
			local p = m:Join(nil, 3)
			local key = m:Wild({})
			challenge(m, p, key)
			m:Seen(p)
			m.h:Leave(p)
			m.h:Advance(6)
			expect(m.held[key]).toBeNil()
			expect(next(m.h.kernel.Global and m.h.kernel.Global.Ring and m.h.kernel.Global.Ring.fights or {})).toBeNil()
		end)

		it(
			"a friend walks in, two right answers are two stars, and the fight goes on when the first one leaves",
			function()
				local m = Meadow.new()
				local p, q = m:Join(nil, 3), m:Join({ {}, {} }, 3)
				local key = m:Wild({ size = 3 })
				local id = challenge(m, p, key)
				m:Seen(p)
				m.h:Call(q, "Ring.Join", { fight = id })
				expect(#m:Row(q).sides["u" .. q.UserId].team).toBe(1) -- a friend brings one
				local two = false
				for _ = 1, 3 do
					local row = m:Seen(p)
					for _, who in { p, q } do
						local side = row.sides["u" .. who.UserId]
						if side then
							m.h:Invoke(
								who,
								"Ring.Answer",
								{ fight = id, beat = row.beat, size = m:Right(who) }
							)
						end
					end
					expect(row.foe.need).toBe(3) -- a friend makes nothing harder
					m:Next(q)
					local last = events(m, q)
					two = two or (#last > 0 and last[#last].payload.lost == 2)
				end
				expect(two).toBe(true)
				m.h:Leave(p)
				expect(m.held[key]).toBe("ring")
				win(m, q)
				m.h:Advance(3)
				expect(m.held[key]).toBeNil()
				expect(m.log[#m.log].player).toBe(q)
				expect(m.log[#m.log].detail.won).toBe(true)
			end
		)

		it(
			"a helper's monster sits down and watches, the owner fights on, and who only watched has not helped",
			function()
				local m = Meadow.new()
				local p, q = m:Join(nil, 3), m:Join(nil, 3)
				local key = m:Wild({ size = 2 })
				local id = challenge(m, p, key)
				m:Seen(p)
				m.h:Call(q, "Ring.Join", { fight = id })
				for _ = 1, 160 do
					local row = m:Seen(p)
					if not row or row.over then
						break
					end
					m.h:Invoke(p, "Ring.Answer", { fight = id, beat = row.beat, size = m:Right(p) })
					local size = m:Wrong(q)
					-- Where nothing is wrong she keeps still: then it stays what it was, which is wrong as well.
					if row.sides["u" .. q.UserId].stands > 0 and size ~= m:Right(q) then
						m.h:Invoke(q, "Ring.Answer", { fight = id, beat = row.beat, size = size })
					end
					m.h:Advance(0.4)
				end
				m.h:Advance(Config.OVER + 2.5)
				local told = {}
				for _, one in m.log do
					if one.topic == "Over" then
						told[one.player] = one.detail
					end
				end
				expect(told[p].won).toBe(true)
				expect(told[p].first and told[p].helped and told[p].real).toBe(true)
				expect(told[q].won).toBe(true)
				expect(told[q].first).toBe(false) -- no star, no trust
				expect(told[q].helped).toBe(false)
				expect(m.bag["u" .. q.UserId .. " star all"]).toBeNil()
			end
		)

		it("whoever has sat down lends light into the fight, and it flies home as every loan", function()
			local m = Meadow.new()
			local p, q, z = m:Join(nil, 1), m:Join(nil, 3), m:Join(nil, 3)
			local key = m:Wild({ size = 2 })
			local id = challenge(m, p, key)
			m:Seen(p)
			m.h:Call(q, "Ring.Join", { fight = id })
			local lend = { fight = id, user = p.UserId }
			m.h:Reject(q, "Ring.Lend", lend) -- hers still stands
			m.h:Reject(z, "Ring.Lend", lend) -- not in it
			local its = "u" .. q.UserId
			for _ = 1, 160 do
				local row = m:Seen(p)
				if row.sides[its].stands == 0 then
					break
				end
				m.h:Invoke(p, "Ring.Answer", { fight = id, beat = row.beat, size = m:Right(p) })
				m.h:Invoke(q, "Ring.Answer", { fight = id, beat = row.beat, size = m:Wrong(q) })
				m.h:Advance(0.4)
			end
			local row = m:Seen(p)
			expect(row.over).toBe(false)
			expect(row.sides[its].stands).toBe(0)
			local had, hers, most = m.Big:Free(p), m.Big:Free(q), row.sides["u" .. p.UserId].most
			expect(hers > 0).toBe(true)
			m.h:Reject(p, "Ring.Lend", { fight = id, user = q.UserId }) -- hers still stands, and the other one has sat down
			m.h:Call(q, "Ring.Lend", lend)
			expect(m.Big:Free(p)).toBe(had + 1)
			expect(m.Big:Free(q)).toBe(hers - 1)
			local told = m.h:LastEvent(p, "Ring.Lent").payload
			expect(told).toEqual({ fight = id, from = its, to = "u" .. p.UserId, n = 1 })
			for _ = 2, hers do
				m.h:Advance(0.5)
				m.h:Invoke(q, "Ring.Lend", lend)
			end
			expect(m:Row(p).id).toBe(id)
			expect(m:Row(p).sides["u" .. p.UserId].most > most).toBe(true) -- a body more, in this very beat
			m.h:Advance(0.5)
			m.h:Reject(q, "Ring.Lend", lend) -- nothing left
			m.h:Call(p, "Ring.Flee", { fight = id })
			m.h:Advance(100)
			for _, one in { p, q } do -- all of it is where it belongs: in the hand, or in the body one rides away on
				local worn = t.Content("Big").cost(m.Big:Size("m_" .. one.UserId .. "_1"))
				expect(m.Big:Free(one) + worn).toBe(m.Big:Pool(one))
			end
		end)

		it("when the owner's own sits down it is over, though her helper still stands", function()
			local m = Meadow.new()
			local p, q = m:Join(nil, 3), m:Join(nil, 3)
			local id = challenge(m, p, m:Wild({ size = 3 }))
			m:Seen(p)
			m.h:Call(q, "Ring.Join", { fight = id })
			for _ = 1, 160 do
				local row = m:Seen(p)
				if not row or row.over then
					break
				end
				m.h:Invoke(p, "Ring.Answer", { fight = id, beat = row.beat, size = m:Wrong(p) })
				if row.beat > 1 then
					m.h:Invoke(q, "Ring.Answer", { fight = id, beat = row.beat, size = m:Right(q) })
				end
				m.h:Advance(0.4)
			end
			m.h:Advance(Config.OVER + 1.5)
			expect(m:Row(p)).toBeNil()
			local last = m.log[#m.log].detail
			expect(last.won).toBe(false)
			expect(last.beats < 16).toBe(true)
			expect(m.held).toEqual({})
		end)

		it("a stranger waits at the rope until the paw goes up", function()
			local m = Meadow.new({ strangers = true })
			local p, q, r = m:Join(nil, 3), m:Join(nil, 3), m:Join(nil, 3)
			local id = challenge(m, p, m:Wild({ size = 3 }))
			local row = m:Row(p)
			expect(row.owner).toBe("u" .. p.UserId)
			expect(row.help).toBe(false)
			m.h:Reject(q, "Ring.Join", { fight = id })
			m.h:Call(q, "Ring.Help") -- somebody who only waves is not asked
			m.h:Advance(1.1)
			expect(m:Row(p).help).toBe(false)
			m.h:Reject(q, "Ring.Join", { fight = id })
			m.h:Call(p, "Ring.Help")
			m.h:Advance(1.1)
			expect(m.h:Client(q).global.Ring.fights[id].help).toBe(true)
			m.h:Call(q, "Ring.Join", { fight = id })
			m.h:Call(q, "Ring.Help") -- a helper cannot call either, but it costs nothing now
			m.h:Call(r, "Ring.Join", { fight = id })
			expect(m:Row(q).sides["u" .. q.UserId].love).toBe(false) -- the heart asks only the owner
		end)

		it("when it takes long the paw goes up by itself", function()
			local long = Config.HELP
			expect(long).toBe(60)
			Config.HELP = 6
			local m = Meadow.new({ strangers = true })
			local p, q = m:Join(nil, 3), m:Join(nil, 3)
			local id = challenge(m, p, m:Wild({ size = 3 }))
			local began = m.h.kernel.Clock.Unix()
			local function plays()
				local row = m:Seen(p)
				local size = if row.beat % 2 == 0 then m:Right(p) else m:Wrong(p)
				m.h:Invoke(p, "Ring.Answer", { fight = id, beat = row.beat, size = size })
				m:Next(p)
			end
			plays()
			expect(m:Row(p).help).toBe(false)
			while m.h.kernel.Clock.Unix() - began < 7 do
				plays()
			end
			expect(m:Row(p).help).toBe(true)
			m.h:Call(q, "Ring.Join", { fight = id })
			Config.HELP = long
		end)

		it("four against one is enough", function()
			local m = Meadow.new()
			local list = {}
			for n = 1, 5 do
				list[n] = m:Join(nil, 3)
			end
			local id = challenge(m, list[1], m:Wild({ size = 3 }))
			for n = 2, 4 do
				m.h:Call(list[n], "Ring.Join", { fight = id })
			end
			m.h:Reject(list[5], "Ring.Join", { fight = id })
			expect(m.busy[list[5]]).toBeNil()
		end)

		it("a house that sits down lets go of its lights for the next one", function()
			local m = Meadow.new()
			local p = m:Join({ { stuff = "clay" }, { line = "budling" }, { line = "inklet" } }, 3)
			m.Ring:Start({ p }, {
				key = "rival",
				line = "budling",
				stuff = "ink",
				size = 3,
				kind = "rival",
				brain = "giantkitten",
			})
			local uid = "u" .. p.UserId
			local function key(n: number): string
				return "m_" .. p.UserId .. "_" .. n
			end
			for _ = 1, 60 do
				local row = m:Seen(p)
				if row.sides[uid].team[1].stars >= 3 then
					break
				end
				local side, wrong = row.sides[uid], m:Wrong(p)
				-- as a house, whenever that is not right
				local house = math.floor(side.may / 4) % 2 == 1 and row.foe.body ~= 1
				m.h:Invoke(
					p,
					"Ring.Answer",
					{ fight = row.id, beat = row.beat, size = if house then 2 else wrong }
				)
				m:Next(p)
			end
			local row = m:Seen(p)
			expect(row.sides[uid].team[1].stars).toBe(3)
			expect(m.Big:Size(key(1))).toBe(0)
			expect(row.sides[uid].most).toBe(2)
		end)

		it("another one of her team hops in, as a kitten", function()
			local m = Meadow.new()
			local p = m:Join({ {}, { line = "budling" } }, 3)
			local id = challenge(m, p, m:Wild({ size = 3 }))
			for _ = 1, 2 do
				local row = m:Seen(p)
				m.h:Call(p, "Ring.Answer", { fight = id, beat = row.beat, size = m:Right(p) })
				m:Next(p)
			end
			local row = m:Seen(p)
			m.h:Call(p, "Ring.Swap", { fight = id, id = "m2" })
			m.h:Reject(p, "Ring.Answer", { fight = id, beat = row.beat, size = 1 })
			m.h:Call(p, "Ring.Answer", { fight = id, beat = row.beat, size = 0 })
			m:Next(p)
			expect(m:Row(p).sides["u" .. p.UserId].line).toBe("budling")
			expect(m.Big:Size("m_" .. p.UserId .. "_1")).toBe(0)
		end)

		it("against a wild house her friends hop in too, and the first that rests ends it", function()
			local m = Meadow.new()
			local p = m:Join({ {}, { line = "budling" }, { line = "inklet" } }, 3)
			local id = challenge(m, p, m:Wild({ size = 2 }))
			local uid = "u" .. p.UserId
			local row = m:Seen(p)
			expect(#row.sides[uid].team).toBe(3)
			m.h:Call(p, "Ring.Swap", { fight = id, id = "m3" })
			m.h:Call(p, "Ring.Answer", { fight = id, beat = row.beat, size = 0 })
			m:Next(p)
			expect(m:Row(p).sides[uid].line).toBe("inklet")
			for _ = 1, 30 do -- now always the wrong one
				row = m:Seen(p)
				if not row or row.over then
					break
				end
				m.h:Invoke(p, "Ring.Answer", { fight = id, beat = row.beat, size = m:Wrong(p) })
				m.h:Advance(0.5)
			end
			m.h:Advance(Config.OVER + 2.5)
			local told = m.log[#m.log]
			expect(told.topic).toBe("Over")
			expect(told.detail.won).toBe(false)
			expect(told.detail.draw).toBe(false)
			expect(told.detail.beats < 12).toBe(true)
		end)

		it("whoever hops in may do his trick at once, when the lights on his collar are lit", function()
			local m = Meadow.new()
			local p = m:Join({ { line = "staticat" }, { line = "budling" } }, 12)
			local id = challenge(m, p, m:Wild({ size = 3 }))
			local uid = "u" .. p.UserId
			local function beat(swap: string?, use: boolean?): any
				local row = m:Seen(p)
				if swap then
					m.h:Call(p, "Ring.Swap", { fight = id, id = swap })
				end
				if use then
					m.h:Call(p, "Ring.Power", { fight = id, beat = row.beat })
				end
				local size = if swap then 0 else m:Right(p)
				m.h:Call(p, "Ring.Answer", { fight = id, beat = row.beat, size = size })
				m:Next(p)
				return events(m, p)[#events(m, p)].payload.sides[uid]
			end
			expect(m:Seen(p).sides[uid].team[2].can).toBe(0) -- no light yet
			for _ = 1, 2 do
				beat()
			end
			beat("m2")
			local row = m:Seen(p)
			expect(row.sides[uid].team[1].charge).toBe(2) -- they stay lit on the bench
			expect(row.sides[uid].team[1].can).toBe(1) -- as a kitten
			expect(beat("m1", true).power).toBe("bolt")
			expect(m:Seen(p).sides[uid].team[2].may).toBe(false) -- two hops, no more
		end)
	end)

	it(
		"two powers on one beat are a duet, for both of them; the first fight of a day shakes off the dew",
		function()
			local m = Meadow.new({ dew = true })
			local p, q = m:Join({ { line = "staticat" } }, 12), m:Join({ { line = "budling" } }, 12)
			local id = challenge(m, p, m:Wild({ size = 3 }))
			m.h:Call(q, "Ring.Join", { fight = id })
			local function beat(one: boolean, two: boolean)
				local row = m:Seen(p)
				for player, use in { [p] = one, [q] = two } do
					if use then
						m.h:Call(player, "Ring.Power", { fight = id, beat = row.beat })
					end
					m.h:Invoke(player, "Ring.Answer", { fight = id, beat = row.beat, size = m:Right(player) })
				end
				m:Next(p)
			end
			beat(false, false)
			beat(false, false)
			beat(false, false)
			expect(m.memories["u" .. p.UserId .. " m1 duet"]).toBeNil()
			beat(true, true)
			expect(m.memories["u" .. p.UserId .. " m1 duet"]).toBe(true)
			expect(m.memories["u" .. q.UserId .. " m1 duet"]).toBe(true)
			expect(m.dew).toEqual({})
			for _ = 1, 30 do
				if not m:Row(p) then
					break
				end
				beat(false, false)
			end
			m.h:Advance(4)
			expect(m.dew["u" .. p.UserId .. " ring"]).toBe(1)
		end
	)

	describe("What goes out to everybody", function()
		it("is only what is new, and it adds up to the whole", function()
			local m = Meadow.new()
			local p, q = m:Join({ {}, { line = "budling" } }, 3), m:Join(nil, 3)
			local id = challenge(m, p, m:Wild({ size = 3 }))
			local state = m.h.kernel.State
			local paths, dirty = {}, state.DirtyGlobal
			function state.DirtyGlobal(self, parts)
				if parts[1] == "Ring" then
					table.insert(paths, table.concat(parts, "."))
				end
				return dirty(self, parts)
			end
			for n = 1, 6 do
				local row = m:Seen(p)
				m.h:Invoke(p, "Ring.Answer", { fight = id, beat = row.beat, size = m:Right(p) })
				if n == 3 then
					m.h:Call(q, "Ring.Join", { fight = id })
				end
				m:Next(p)
			end
			for _, path in paths do
				expect(path ~= "Ring.fights." .. id).toBe(true)
			end
			m.h:Advance(0.5)
			expect(m.h:Client(q).global.Ring.fights[id]).toEqual(m.h.kernel.State._global.Ring.fights[id])
		end)
	end)

	describe("The heart on the ladder", function()
		local function fight(line: string, lights: number, size: number)
			local m = Meadow.new()
			local p = m:Join({ { line = "staticat" } }, lights)
			m.Ring:Start({ p }, {
				key = m:Wild({ line = line, size = size }),
				line = line,
				stuff = "ink",
				size = size,
				kind = "wild",
				brain = "giantkitten",
			})
			local love = m:Seen(p).sides["u" .. p.UserId].love
			while m:Row(p) and not m:Row(p).over do
				local row = m:Seen(p)
				m.h:Call(p, "Ring.Answer", { fight = row.id, beat = row.beat, size = m:Right(p) })
				m:Next(p)
			end
			m.h:Advance(Config.OVER + Config.HUG + 2)
			local over = m.log[#m.log].detail
			expect(over.won).toBe(true)
			return love, over, events(m, p)
		end

		it("a pop in the body it loves is a heart, another body is none", function()
			-- It is a kitten, then as large as it can be: a house bumps the horse smaller, and that is what an inklet loves.
			local love, over, beats = fight("inklet", 12, 1)
			expect(love).toBe(2)
			expect(over.hearts).toBe(1)
			expect(over.loved).toBe(true)
			local _, side = next(beats[2].payload.sides)
			expect(side.hearts).toBe(1)
			-- a kitten tickles the house smaller, and a house the horse
			love, over = fight("budling", 12, 2)
			expect(love).toBe(0)
			expect(over.hearts).toBe(1)
			expect(over.loved).toBe(false)
			love, over = fight("staticat", 12, 2)
			expect(love).toBe(1)
			expect(over.hearts).toBe(0)
			expect(over.loved).toBe(false)
		end)

		it("is on the power when only the power wins it now, and then it does", function()
			local said, others = 0, 0
			for _, line in { "inklet", "budling", "staticat" } do
				local m = Meadow.new()
				local p = m:Join({ { line = "cometkit" }, { line = "staticat" } }, 12)
				local uid = "u" .. p.UserId
				m.Ring:Start({ p }, {
					key = m:Wild({ line = line, size = 3 }),
					line = line,
					stuff = "ink",
					size = 3,
					kind = "wild",
					brain = "giantkitten",
				})
				while m:Row(p) and not m:Row(p).over do
					local row = m:Seen(p)
					local mine = row.sides[uid]
					local now = mine.brings
					local hearts, size = mine.hearts or 0, if now then mine.love else m:Right(p)
					if now then
						m.h:Call(p, "Ring.Power", { fight = row.id, beat = row.beat })
					end
					m.h:Call(p, "Ring.Answer", { fight = row.id, beat = row.beat, size = size })
					m:Next(p)
					if now then
						local list = events(m, p)
						local _, side = next(list[#list].payload.sides)
						expect(side.hearts).toBe(hearts + 1)
						said += 1
					else
						others += 1
					end
				end
			end
			expect(said > 0).toBe(true)
			expect(others > said).toBe(true)
		end)

		it("is on the largest body she can be, and a kitten has none", function()
			expect((fight("cometkit", 1, 2))).toBe(1)
			local love, over = fight("staticat", 12, 0)
			expect(love).toBe(false)
			expect(over.hearts).toBe(0)
			expect(over.loved).toBe(false)
		end)
	end)

	describe("The first fight", function()
		it("is house, kitten, horse, kitten, and one light wins every beat of it", function()
			local m = Meadow.new()
			local p = m:Join(nil, 1)
			local key = m:Wild({ size = 2, only = p.UserId })
			local id = m.Ring:Start(
				{ p },
				{ key = key, line = "budling", stuff = "ink", size = 2, kind = "wild", brain = "first" }
			)
			expect(type(id)).toBe("string")
			local seen = {}
			expect(m:Seen(p).sides["u" .. p.UserId].may).toBe(1) -- only the kitten is lit
			for _ = 1, 60 do
				local row = m:Seen(p)
				if not row then
					break
				end
				if not row.over and seen[row.beat] == nil then
					seen[row.beat] = row.foe.body
					m.h:Call(p, "Ring.Answer", { fight = id, beat = row.beat, size = m:Right(p) })
				end
				m.h:Advance(0.4)
			end
			expect(seen).toEqual({ 2, 0, 1, 0 })
			m.h:Advance(3)
			for _, event in events(m, p) do
				expect(event.payload.sides["u" .. p.UserId].won).toBe(1)
			end
			expect(m.log[#m.log].detail.won).toBe(true)
			expect(m.log[#m.log].detail.own).toBe(true)
		end)

		it(
			"a friend of Roblox stands beside her as a kitten: four beats all the same, all the light is hers",
			function()
				local m = Meadow.new()
				local p, q = m:Join(nil, 1), m:Join(nil, 12)
				local key = m:Wild({ size = 2, only = p.UserId })
				local id = m.Ring:Start(
					{ p },
					{ key = key, line = "budling", stuff = "ink", size = 2, kind = "wild", brain = "first" }
				)
				m:Seen(p)
				m.h:Call(q, "Ring.Join", { fight = id })
				local its = "u" .. q.UserId
				local free = m.Big:Free(q)
				local seen, wins = {}, 0
				for _ = 1, 90 do
					local row = m:Seen(p)
					if not row then
						break
					end
					if not row.over and seen[row.beat] == nil then
						expect(row.sides[its].may).toBe(1) -- nothing but a kitten, whatever she has
						expect(row.sides[its].can).toBe(0)
						m.h:Invoke(q, "Ring.Answer", { fight = id, beat = row.beat, size = 0 })
						m.h:Advance(4)
						expect(m:Row(p).beat).toBe(row.beat) -- it waits for the one whose fight it is, not for her friend
						expect(m:Row(p).over).toBe(false)
						seen[row.beat] = row.foe.body
						m.h:Call(p, "Ring.Answer", { fight = id, beat = row.beat, size = m:Right(p) })
					end
					m.h:Advance(0.4)
				end
				expect(seen).toEqual({ 2, 0, 1, 0 })
				m.h:Advance(3)
				for _, event in events(m, p) do
					expect(event.payload.sides["u" .. p.UserId].won).toBe(1)
					local one = event.payload.sides[its]
					wins += if one.won > 0 and not one.even then 1 else 0
				end
				expect(wins).toBe(1) -- the house: a kitten tickles it; two kittens only bounce
				expect(#m.h:Events(q, "Ring.Nose")).toBe(0)
				expect(m.Big:Free(q)).toBe(free)
				local told = {}
				for _, one in m.log do
					if one.topic == "Over" then
						told[one.player] = one.detail
					end
				end
				expect(told[p].won and told[p].own).toBe(true)
				expect(told[q].won and told[q].helped and told[q].first).toBe(true)
				expect(told[q].own).toBe(false)
				expect((m.bag[its .. " star all"] or 0) > 0).toBe(true)
				expect(m.bag[its .. " star all"]).toBe(m.bag["u" .. p.UserId .. " star all"])
			end
		)

		it(
			"a wild one that belongs to nobody's land has no key: the fight goes to its end, also when one leaves",
			function()
				for _, key in { false, 0 } do -- 0 stands for: not named at all
					local m = Meadow.new()
					local p, q = m:Join(nil, 3), m:Join(nil, 3)
					local id, why = m.Ring:Start({ p, q }, {
						key = if key == false then false else nil,
						line = "sheep",
						stuff = "ink",
						size = 1,
						kind = "wild",
					})
					expect(why).toBeNil()
					m:Seen(p)
					m:Seen(q)
					m.h:Call(p, "Ring.Flee", { fight = id })
					expect(m:Row(q).id).toBe(id)
					for _ = 1, 200 do
						local row = m:Row(q)
						if not row then
							break
						elseif not row.over then
							m.h:Invoke(q, "Ring.Answer", { fight = id, beat = row.beat, size = m:Right(q) })
						end
						m.h:Advance(0.4)
					end
					expect(m:Row(q)).toBeNil()
					expect(m.busy[p]).toBeNil()
					expect(m.busy[q]).toBeNil()
					local told
					for _, one in m.log do
						if one.topic == "Over" and one.player == q then
							told = one.detail
						end
					end
					expect(told ~= nil and told.first).toBe(false) -- nothing in the land, so nothing to pay
				end
			end
		)

		it("when she leaves it is over for her friend, too; the story lets her in by itself", function()
			local m = Meadow.new()
			local p, q, late = m:Join(nil, 1), m:Join(nil, 3), m:Join(nil, 3)
			local key = m:Wild({ size = 2, only = p.UserId })
			local id = m.Ring:Start(
				{ p },
				{ key = key, line = "budling", stuff = "ink", size = 2, kind = "wild", brain = "first" }
			)
			m:Seen(p)
			expect(m.Ring:Enter(q, id)).toBe(true)
			expect(m.Ring:Enter(q, id)).toBe(false) -- she stands there already
			expect(m:Row(q).id).toBe(id)
			m.h:Call(p, "Ring.Flee", { fight = id })
			expect(m.Ring:Enter(late, id)).toBe(false)
			expect(m.busy[late]).toBeNil()
			m.h:Advance(3)
			expect(m.busy[q]).toBeNil()
			expect(m:Row(q)).toBeNil()
			expect(m.held[key]).toBeNil()
		end)

		it(
			"who may ask: nobody. Then no friend walks in either, unless she holds up the paw; and nobody reads a given name",
			function()
				local asks = "none"
				local m = Meadow.new({
					folk = {
						Asking = function()
							return asks
						end,
					},
				})
				local p, q = m:Join(nil, 3), m:Join(nil, 3)
				local id = challenge(m, p, m:Wild({ size = 3 }))
				m:Seen(p)
				m.h:Reject(q, "Ring.Join", { fight = id })
				for _, monster in m:Row(p).sides["u" .. p.UserId].team do
					expect(monster.name).toBeNil()
				end
				m.h:Call(p, "Ring.Help", {})
				m.h:Advance(1.5)
				m.h:Call(q, "Ring.Join", { fight = id })
				expect(m:Row(q).sides["u" .. q.UserId] ~= nil).toBe(true)
				asks = "all"
				local r = m:Join(nil, 3)
				m.h:Call(r, "Ring.Join", { fight = id })
			end
		)

		it(
			"Ring:Slow makes every later beat so much longer, a second at most, and only in a fight",
			function()
				local function lengths(slow: number, times: number): { number }
					local m = Meadow.new()
					local p = m:Join(nil, 3)
					expect(m.Ring:Slow(p, 0.25)).toBe(false)
					challenge(m, p, m:Wild({ size = 3 }))
					local list, was = {}, m:Seen(p).ends
					for _ = 1, times do
						if slow > 0 then
							expect(m.Ring:Slow(p, slow)).toBe(true)
						end
					end
					for beat = 1, 2 do
						local row = m:Seen(p)
						m.h:Call(p, "Ring.Answer", { fight = row.id, beat = row.beat, size = m:Right(p) })
						m:Next(p)
						list[beat] = m:Seen(p).ends - was
						was += list[beat]
					end
					return list
				end
				local plain, slow, most = lengths(0, 0), lengths(0.25, 1), lengths(0.25, 9)
				for beat = 1, 2 do
					expect(math.abs(slow[beat] - plain[beat] - 0.25) < 1e-3).toBe(true)
					expect(math.abs(most[beat] - plain[beat] - 1) < 1e-3).toBe(true)
				end
			end
		)

		it("nobody else walks into it, and its lights wait as long as she does", function()
			local m = Meadow.new({ strangers = true })
			local p, q = m:Join(nil, 1), m:Join(nil, 3)
			local key = m:Wild({ size = 2, only = p.UserId })
			local id = m.Ring:Start(
				{ p },
				{ key = key, line = "budling", stuff = "ink", size = 2, kind = "wild", brain = "first" }
			)
			m:Seen(p)
			m.h:Reject(q, "Ring.Join", { fight = id })
			expect(m.busy[q]).toBeNil()
			local size = m.Big:Size(key)
			while m.Big:Size(key) == size do
				local row = m:Seen(p)
				m.h:Call(p, "Ring.Answer", { fight = id, beat = row.beat, size = m:Right(p) })
				m:Next(p)
			end
			local free = m.Big:Free(p)
			m.h:Advance(300) -- the phone lies on the table
			expect(m:Row(p).id).toBe(id)
			expect(m.Big:Free(p)).toBe(free)
			m.h:Call(p, "Ring.Flee", { fight = id })
			m.h:Advance(100)
			expect(#m.h:Session(p, "Big").loans).toBe(0) -- nobody has held it: they have gone home
		end)
	end)
end
