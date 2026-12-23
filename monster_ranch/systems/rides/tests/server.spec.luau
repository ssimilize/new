-- Rides on the server: who sits on whom, with people coming and going; and the laziest cheats.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Cast, Config = t.Shared("Rides", "Cast"), t.Shared("Rides", "Config")

	local function world(count: number)
		local h = t.TestKernel.new({ systems = Cast.SYSTEMS, startTime = 1798891200 + 60 })
		local players = {}
		for index = 1, count do
			players[index] = h:Join()
			Cast.fill(h, players[index], index, t.Content("Laws"))
		end
		h:Advance(2)
		return h, players, h.kernel.State:GlobalRoot("Rides")
	end

	describe("Rides on the server", function()
		it("takes the player and one friend, and lets both down again", function()
			local h, p, state = world(3)
			local one = "u" .. p[1].UserId
			h:Call(p[1], "Rides.Mount", { line = "gravitoad" })
			expect(state.riders[one].kg).toBe(26000)
			h:Call(p[2], "Rides.Climb", { user = p[1].UserId })
			expect(state.riders[one].with.user).toBe(p[2].UserId)
			expect(h:System("Rides"):Riding(p[2])).toBe("gravitoad")
			h:Reject(p[3], "Rides.Climb", { user = p[1].UserId })
			h:Call(p[1], "Rides.Walk", { x = 100, z = -20, r = 50 })
			expect(h:LastEvent(p[3], "Rides.Walked").payload.x).toBe(100)
			expect(state.riders[one].x).toBe(nil)
			h:Call(p[1], "Rides.Walk", { x = 120, z = -20, r = 50, still = true })
			expect(state.riders[one].x).toBe(120)
			h:Call(p[1], "Rides.Trick", { kind = "nap" })
			expect(state.riders[one].nap).toBe(true)
			expect(h:LastEvent(p[2], "Rides.Did").payload.kind).toBe("nap")
			-- The friend rides alone: the first seat stays.
			h:Advance(2)
			h:Call(p[2], "Rides.Mount", { line = "pebblet" })
			expect(state.riders[one].with).toBe(false)
			expect(state.riders["u" .. p[2].UserId].line).toBe("pebblet")
			h:Call(p[1], "Rides.Off", {})
			expect(state.riders[one]).toBe(nil)
		end)

		it("survives people who leave in the middle", function()
			local h, p, state = world(3)
			h:Call(p[1], "Rides.Mount", { line = "aurowl" })
			h:Call(p[2], "Rides.Climb", { user = p[1].UserId })
			h:Leave(p[2])
			expect(state.riders["u" .. p[1].UserId].with).toBe(false)
			h:Call(p[3], "Rides.Climb", { user = p[1].UserId })
			h:Call(p[1], "Rides.Race", {})
			h:Leave(p[1])
			expect(next(state.riders)).toBe(nil)
			expect(next(state.races)).toBe(nil)
			expect(h:System("Rides"):Riding(p[3])).toBe(nil)
			h:Reject(p[3], "Rides.Climb", { user = p[1].UserId })
			h:Advance(40)
		end)

		it("refuses pets of others, kittens as horses, oneself as a friend", function()
			local h, p, state = world(2)
			h:Reject(p[2], "Rides.Mount", { line = "gravitoad" })
			h:Advance(2)
			h:Reject(p[1], "Rides.Mount", { line = "budling" })
			h:Advance(2)
			h:Reject(p[1], "Rides.Climb", { user = p[1].UserId })
			h:Advance(2)
			h:Reject(p[1], "Rides.Walk", { x = 9e9, z = 0, r = 0 })
			h:Call(p[1], "Rides.Walk", { x = 1, z = 0, r = 0 }) -- without a ride: nothing happens
			expect(h:LastEvent(p[2], "Rides.Walked")).toBe(nil)
			expect(next(state.riders)).toBe(nil)
		end)

		it("runs a race, counts cheers and clears up", function()
			local h, p, state = world(2)
			local plot = h:System("Ranch"):PlotOf(p[1])
			local jar = h:System("Pets"):Stars(p[1])
			h:Call(p[1], "Rides.Race", {})
			local run = state.races["p" .. plot]
			expect(#run.runners).toBe(5)
			expect(run.runners[1].line).toBe("budling")
			h:Advance(2)
			h:Reject(p[1], "Rides.Race", {})
			for _ = 1, 20 do
				h:Call(p[2], "Rides.Cheer", { plot = plot, lane = 2 })
				h:Advance(0.3)
			end
			expect(run.cheers[2]).toBe(Config.CHEERS)
			h:Call(p[2], "Rides.Cheer", { plot = plot % 8 + 1, lane = 1 }) -- no race there
			h:Advance(Config.READY + Config.LONGEST + Config.PARTY + 2)
			expect(state.races["p" .. plot]).toBe(nil)
			expect(h:System("Pets"):Stars(p[1]) - jar < 1).toBe(true)
			h:Call(p[1], "Rides.Race", {})
			expect(state.races["p" .. plot] ~= nil).toBe(true)
		end)
	end)
end
