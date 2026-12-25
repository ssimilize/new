-- The braggart (way 10): a ring one has to lose, read like every other one, only the other way round.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Chords", "Braggart")

	local function world()
		local busy = {}
		local w
		w = require("./World")(t, {
			systems = { "ring" },
			mount = {
				Take = function(_, player, why)
					busy[player] = why
					return true
				end,
				Give = function(_, player)
					busy[player] = nil
				end,
				Busy = function(_, player)
					return busy[player]
				end,
			},
		})
		w.p = w.Join(150, 150, 0)
		w.Friends:Join(w.p, { line = "budling", stuff = "ink", way = "giveBack", start = 0 })
		w.Lead(w.p, w.Friends:Team(w.p)[1])
		w.Cap(w.p, "braggart")
		w.Live(6)
		w.id, w.row = next(w.h.kernel.State:GlobalRoot("Chords").shows)
		function w.Dare(player)
			w.Go(player, w.row.x + 6, w.row.z)
			w.h:Advance(1)
			return w.h:Invoke(player, "Chords.Dare", { id = w.id })
		end
		-- Through the ring: choose(its body, most) -> the body she becomes, or nil to sleep.
		function w.Fight(player, choose)
			local uid, last = "u" .. player.UserId, 0
			for _ = 1, 1200 do
				local row = nil
				for _, one in w.h.kernel.State:GlobalRoot("Ring").fights do
					row = if one.sides[uid] then one else row
				end
				if not row then
					return
				end
				local now = w.h.adapters.Clock.Unix()
				if not row.over and row.beat > last and now >= row.at and now >= (row.foe.turn or 0) then
					last = row.beat
					local size = choose(row.foe.body, row.sides[uid].most)
					if size then
						w.h:Invoke(player, "Ring.Answer", { fight = row.id, beat = row.beat, size = size })
					end
				end
				w.h:Advance(0.1)
			end
			local still = "gone"
			for _, one in w.h.kernel.State:GlobalRoot("Ring").fights do
				still = `beat {one.beat}, over {one.over}`
			end
			error("no end: " .. still)
		end
		return w
	end

	describe("The braggart", function()
		it(
			"goes round so that somebody with one light can always lose, and never the same thing twice",
			function()
				for most = 1, 3 do
					local round = Rules.ROWS[Rules.brain(most)]
					for n, body in round do
						local size = Rules.loses(body, most)
						expect(size ~= nil and size <= most).toBe(true)
						expect(body ~= round[n % #round + 1]).toBe(true)
					end
				end
			end
		)

		it("comes along after three lost beats, once, and another one stays for somebody else", function()
			local w = world()
			expect(w.row.mood).toBe("proud")
			expect(w.Wild:Get(w.row.key).size).toBe(0)
			local far = w.h:Invoke(w.p, "Chords.Dare", { id = w.id })
			expect(far.ok).toBe(false)
			local q = w.Join(w.row.x + 40, w.row.z, 0)
			w.Friends:Join(q, { line = "budling", stuff = "ink", way = "giveBack", start = 0 })
			w.Lead(q, w.Friends:Team(q)[1])
			w.Cap(q, "braggart")
			w.h:Advance(2)
			local told = w.Dare(w.p)
			expect(told.ok).toBe(true)
			expect(w.row.user).toBe(w.p.UserId)
			expect(w.Dare(q).ok).toBe(false) -- one after the other
			w.Fight(w.p, Rules.loses)
			expect(w.row.mood).toBe("won")
			w.Live(Rules.BOWS + 1)
			expect(#w.met).toBe(1)
			expect(w.Mine(w.p)[w.met[1].line]).toBe("braggart")
			expect(w.Dare(w.p).ok).toBe(false) -- it rests for her
			expect(w.Dare(q).ok).toBe(true)
			w.Fight(q, Rules.loses)
			w.Live(Rules.BOWS + 1)
			expect(w.met[2].player).toBe(q)
			expect(next(w.h.kernel.State:GlobalRoot("Chords").shows)).toBeNil() -- nobody wants it any more
		end)

		it("sulks when she wins, yawns when she sleeps, and both times it may be tried again", function()
			local w = world()
			local BEATS = { [0] = 1, [1] = 2, [2] = 0 }
			expect(w.Dare(w.p).ok).toBe(true)
			w.Fight(w.p, function(body, most)
				local size = BEATS[body]
				return if size <= most then size else most
			end)
			expect(#w.met).toBe(0)
			expect(w.row.mood == "sulk" or w.row.mood == "bored").toBe(true)
			w.Live(Rules.SULKS + 0.5)
			expect(w.row.mood).toBe("proud")
			expect(w.Dare(w.p).ok).toBe(true)
			w.Fight(w.p, function()
				return nil
			end)
			expect(w.row.mood).toBe("bored")
			w.Live(Rules.BORED + 0.5)
			expect(#w.met).toBe(0)
			expect(w.row.mood).toBe("proud")
		end)

		it("does not wait for somebody who has left the game in the middle of it", function()
			local w = world()
			local q = w.Join(w.row.x + 40, w.row.z, 0)
			w.Cap(q, "braggart")
			expect(w.Dare(w.p).ok).toBe(true)
			w.at[w.p] = nil
			w.h:Leave(w.p)
			w.Live(2)
			expect(w.row.user).toBe(false)
			expect(w.row.mood).toBe("proud")
		end)
	end)
end
