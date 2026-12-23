-- Band, the server: friends on one stage, one stick, recordings, and those who would like to spoil it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Laws = t.Content("Laws")
	local Rules = t.Shared("Band", "Rules")
	local WAY = string.rep("50", 31) .. "a1"

	local function server()
		return t.TestKernel.new({
			systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "band" },
		})
	end
	local function come(h, name, lines, metres: number?)
		local p = h:Join(nil, name)
		for _, line in lines do
			h:System("Pets"):Welcome(p, line)
			h:Section(p, "Pets").pets[line].eaten = Laws.eatenFor(500)
		end
		h:System("Worlds"):Reach(p, metres or 50)
		return p
	end
	local function seats(h, p)
		return h:Client(p).global.Band.seats
	end

	describe("Band server", function()
		it("fills the stage, makes room for a friend and clears it when somebody leaves", function()
			local h = server()
			local all =
				{ "staticat", "budling", "inklet", "cometkit", "bubblin", "jellow", "pebblet", "mudpuff" }
			local mia = come(h, "Mia", all)
			local ben = come(h, "Ben", { "pebblet", "gravitoad" })
			for _, line in all do
				h:Call(mia, "Band.Sit", { line = line })
				h:Advance(1)
			end
			local count = 0
			for _ in seats(h, ben) do
				count += 1
			end
			expect(count).toBe(8)
			local part = h:Call(ben, "Band.Sit", { line = "gravitoad" }).part
			h:Advance(1)
			expect(seats(h, mia)[part].name).toBe("Ben")
			h:Leave(mia)
			h:Advance(1)
			local left = seats(h, ben)
			local names = {}
			for _, row in left do
				table.insert(names, row.name)
			end
			expect(names).toEqual({ "Ben" })
		end)

		it("one stick: nobody grabs it, a forgotten one is free again", function()
			local h = server()
			local mia, ben = come(h, "Mia", { "staticat" }), come(h, "Ben", { "pebblet" })
			h:Reject(mia, "Band.Conduct", {}) -- without a pet on the stage
			h:Call(mia, "Band.Sit", { line = "staticat" })
			h:Call(ben, "Band.Sit", { line = "pebblet" })
			h:Advance(1)
			h:Call(mia, "Band.Conduct", {})
			h:Reject(ben, "Band.Conduct", {})
			h:Reject(ben, "Band.Song", { world = "toon" })
			h:Call(mia, "Band.Lead", { e = 9, hit = 3 })
			h:Advance(0.5)
			expect(h:Client(ben).global.Band.energy).toBe(9)
			expect(h:LastEvent(ben, "Band.Hit").payload.hit).toBe(3)
			h:Call(ben, "Band.Lead", { e = 0 }) -- not his: nothing happens
			h:Advance(0.5)
			expect(h:Client(ben).global.Band.energy).toBe(9)
			h:Advance(32)
			expect(h:Client(ben).global.Band.stick).toBe(false)
			h:Call(ben, "Band.Conduct", {})
			h:Leave(ben)
			h:Advance(1)
			expect(h:Client(mia).global.Band.stick).toBe(false)
		end)

		it("records what the server knows, for everybody who played", function()
			local h = server()
			local mia = come(h, "Mia", { "staticat", "budling" }, 150)
			local ben, eva = come(h, "Ben", { "pebblet" }), come(h, "Eva", { "pebblet" })
			h:Call(mia, "Band.Sit", { line = "staticat" })
			h:Call(ben, "Band.Sit", { line = "pebblet" })
			h:Advance(1)
			h:Reject(mia, "Band.Song", { world = "moon" }) -- never been there
			-- A dream is a costume and has no song of its own to be learned: a kind no, not an error in the server.
			expect(h:Reject(mia, "Band.Song", { world = "shrine" })).toBe(
				"You learn this song when you get there."
			)
			h:Advance(1)
			h:Call(mia, "Band.Song", { world = "jelly" })
			h:Reject(mia, "Band.Tape", { way = WAY }) -- without the stick
			h:Call(mia, "Band.Conduct", {})
			h:Advance(2)
			h:Reject(mia, "Band.Tape", { way = WAY }) -- eight bars in two seconds
			h:Advance(15)
			h:Reject(mia, "Band.Tape", { way = string.rep("z", 64) })
			h:Advance(2)
			h:Call(mia, "Band.Tape", { way = WAY })
			local tape = h:Section(mia, "Band").tape
			expect(tape.song).toBe("jelly")
			expect(tape.way).toBe(WAY)
			expect(tape.seats.tune.line).toBe("staticat")
			expect(tape.seats.drum.line).toBe("pebblet")
			expect(h:LastEvent(ben, "Band.Taped").payload.mine).toBe(false)
			expect(h:Section(ben, "Band").tape).toBe(false) -- his own is not written over
			h:Call(ben, "Band.Keep", {})
			expect(h:Section(ben, "Band").tape.song).toBe("jelly")
			h:Reject(eva, "Band.Keep", {})
			h:Reject(eva, "Band.Play", { on = true })
			-- The neighbours hear it, until it is turned off.
			h:Advance(12)
			local plot = h:System("Ranch"):PlotOf(mia)
			expect(h:Client(eva).global.Ranch.plots["p" .. plot].band.way).toBe(WAY)
			h:Call(mia, "Band.Play", { on = false })
			h:Advance(12)
			expect(h:Client(eva).global.Ranch.plots["p" .. plot].band).toBe(nil)
		end)

		it("only one's own pets play, and only one's own come down", function()
			local h = server()
			local mia, ben = come(h, "Mia", { "staticat" }), come(h, "Ben", { "pebblet" })
			h:Reject(mia, "Band.Sit", { line = "pebblet" })
			h:Reject(mia, "Band.Sit", { line = "nobody" })
			h:Reject(mia, "Band.Sit", { line = "staticat", part = "boss" })
			h:Call(ben, "Band.Sit", { line = "pebblet" })
			h:Call(mia, "Band.Stand", { part = "drum" })
			h:Advance(1)
			expect(seats(h, mia).drum.name).toBe("Ben")
			h:Call(ben, "Band.Sit", { line = "pebblet", part = "bass" })
			h:Advance(1)
			expect(seats(h, mia).drum).toBe(nil)
			expect(seats(h, mia).bass.line).toBe("pebblet")
			expect(Rules.sound("pebblet", "bass")).toBe("Xylophone")
		end)
	end)
end
