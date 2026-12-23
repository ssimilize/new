-- Toys, the server: buying once, hats, trails, presents, saving; and the laziest cheats.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function start(hearts: number?)
		local h = t.TestKernel.new({
			systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "toys" },
		})
		local p = h:Join()
		h:System("Pets"):Welcome(p, "staticat")
		h:System("Pets"):AddHearts(p, "staticat", hearts or 0)
		return h, p, h:System("Toys"), h:Section(p, "Toys")
	end

	describe("Toys server", function()
		it("the first ball belongs to everybody; a toy costs its hearts once and for ever", function()
			local h, p, toys, save = start(10)
			expect(toys:Has(p, "toon_ball")).toBe(true)
			expect(toys:Has(p, "toon_disc")).toBe(false)
			expect(h:Call(p, "Toys.Buy", { id = "toon_disc" })).toEqual({ hearts = 7 })
			h:Advance(2)
			expect(h:Call(p, "Toys.Buy", { id = "toon_disc" })).toEqual({ hearts = 7 })
			expect(save.toys).toEqual({ toon_disc = true })
		end)

		it("hats: bought, put on, taken off, for everybody at the same time", function()
			local h, p, toys, save = start(20)
			h:System("Pets"):Welcome(p, "budling")
			h:Call(p, "Toys.Buy", { id = "toon_crown" })
			h:Call(p, "Toys.Wear", { line = "staticat", hat = "toon_crown" })
			h:Call(p, "Toys.Wear", { line = "budling", hat = "toon_crown" })
			expect(toys:Worn(p)).toEqual({ staticat = "toon_crown", budling = "toon_crown" })
			h:Advance(4)
			local plot = h:Session(p, "Ranch").plot
			expect(h:Client(p).global.Ranch.plots["p" .. plot].hats.budling).toBe("toon_crown")
			h:Call(p, "Toys.Wear", { line = "budling", hat = "none" })
			expect(save.worn).toEqual({ staticat = "toon_crown" })
		end)

		it("a trail is seen by the flight", function()
			local h, p, _, save = start(200)
			h:Call(p, "Toys.Buy", { id = "rainbow" })
			h:Call(p, "Toys.Trail", { id = "rainbow" })
			expect(save.trail).toBe("rainbow")
			h:Advance(2)
			h:Call(p, "Toys.Trail", { id = "none" })
			expect(save.trail).toBe(false)
		end)

		it("the laziest cheats", function()
			local h, p, _, save = start(0)
			expect(h:Reject(p, "Toys.Buy", { id = "toon_crown" })).toContain("hearts")
			h:System("Pets"):AddHearts(p, "staticat", 90)
			h:Advance(2)
			expect(h:Reject(p, "Toys.Buy", { id = "moon_ufo" })).toContain("Fly to its world")
			h:Reject(p, "Toys.Buy", { id = "toon_crown", hearts = 0 })
			h:Reject(p, "Toys.Buy", { id = "toon_sword" })
			h:Advance(2)
			h:Reject(p, "Toys.Wear", { line = "staticat", hat = "toon_crown" })
			h:Reject(p, "Toys.Wear", { line = "budling", hat = "none" })
			h:Reject(p, "Toys.Wear", { line = "staticat", hat = "toon_ball" })
			h:Advance(2)
			h:Reject(p, "Toys.Trail", { id = "comet" })
			expect(save.hats).toEqual({})
			expect(save.worn).toEqual({})
		end)

		it(
			"a full page brings its hat once; a present she has is not given again; all is there tomorrow",
			function()
				local h, p, toys = start(9)
				h:Section(p, "Worlds").pages = { 1 }
				h.kernel.Bus:Publish("Worlds.PageDone", p, { place = 1 })
				h.kernel.Bus:Publish("Worlds.PageDone", p, { place = 1 })
				expect(toys:Has(p, "toon_party")).toBe(true)
				expect(toys:Give(p, "toon_party", "season")).toBe(false)
				expect(toys:Give(p, "moon_ufo", "season")).toBe(true)
				expect(toys:Give(p, "nothing", "season")).toBe(false)
				h:Call(p, "Toys.Wear", { line = "staticat", hat = "moon_ufo" })
				local back = h:Rejoin(p) or p
				expect(h:Section(back, "Toys").worn).toEqual({ staticat = "moon_ufo" })
				expect(h:Section(back, "Toys").hats).toEqual({ toon_party = true, moon_ufo = true })
			end
		)
	end)
end
