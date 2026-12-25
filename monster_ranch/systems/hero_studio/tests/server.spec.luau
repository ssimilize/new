-- HeroStudio, the server: outfits, hearts, wishes, parcels, what others see, and the laziest cheats.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Look, Rows, Rules, Config =
		t.Shared("HeroStudio", "Look"),
		t.Shared("HeroStudio", "Rows"),
		t.Shared("HeroStudio", "Rules"),
		t.Shared("HeroStudio", "Config")

	local function start()
		local h = t.TestKernel.new({
			systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "hero_studio" },
		})
		local p = h:Join()
		h:System("Pets"):Welcome(p, "staticat")
		return h, p, h:System("HeroStudio"), h:Section(p, "HeroStudio")
	end
	local function land(h, p, by)
		h.kernel.Bus:Publish("Flight.Landed", p, { by = by or "jump", metres = 400 })
	end
	local function look(changes)
		local out = Look.first(2)
		for key, value in changes or {} do
			if key == "wear" then
				for slot, id in value do
					out.wear[slot] = id
				end
			else
				out[key] = value
			end
		end
		return out
	end

	describe("HeroStudio server", function()
		it("every place for an outfit is there when she comes back, and a hole closes", function()
			local h, p, studio, save = start()
			local code = Look.code(look({ main = 12 }))
			local function places()
				local out = {}
				for n = 1, Config.LOOKS do
					out[n] = save.looks[n]
				end
				return out
			end
			local want = {}
			for n = 1, Config.LOOKS do
				want[n] = if n == 1 then code else false
			end
			-- From a time with one place only.
			save.looks = { code }
			p = h:Rejoin(p)
			save = h:Section(p, "HeroStudio")
			expect(places()).toEqual(want)
			-- The last place is as good as the first, the next time too.
			h:Call(p, "HeroStudio.Save", { outfit = Config.LOOKS, code = code })
			p = h:Rejoin(p)
			save = h:Section(p, "HeroStudio")
			want[Config.LOOKS] = code
			expect(places()).toEqual(want)
			-- A list with a hole in it (a store would move what stands behind it).
			save.looks = { [1] = code, [3] = code }
			studio.PlayerAdded(p)
			expect(save.looks[2]).toBe(false)
			expect(save.looks[3]).toBe(code)
			expect(#save.looks).toBe(Config.LOOKS)
		end)

		it("a new player already has a whole hero, and a look is kept and seen by everybody", function()
			local h, p, studio, save = start()
			expect(Look.read(studio:Code(p)) ~= nil).toBe(true)
			local code = Look.code(look({ main = 12 }))
			expect(h:Call(p, "HeroStudio.Save", { outfit = 1, code = code }).code).toBe(code)
			expect(save.first).toBe(true)
			h:Advance(4)
			local plot = h:Session(p, "Ranch").plot
			expect(h:Client(p).global.Ranch.plots["p" .. plot].hero).toBe(code)
			h:Call(p, "HeroStudio.Save", { outfit = 3, code = Look.code(look({ skin = 5 })) })
			h:Advance(2)
			h:Call(p, "HeroStudio.Wear", { outfit = 1 })
			expect(studio:Code(p)).toBe(code)
			expect(h:Reject(p, "HeroStudio.Wear", { outfit = 7 })).toContain("Nothing hangs")
		end)

		it("what she shows, everybody sees: only what is hers, but a dance may be joined", function()
			local h, p, studio = start()
			local q = h:Join()
			studio:Give(p, "hand/hammer", "test")
			studio:Give(p, "dance/starshuffle", "test")
			h:Advance(2)
			h:Call(p, "HeroStudio.Move", { path = "hand/hammer" })
			h:Advance(1)
			expect(h:LastEvent(q, "HeroStudio.Moved").payload).toEqual({
				user = p.UserId,
				path = "hand/hammer",
			})
			expect(h:Reject(q, "HeroStudio.Move", { path = "hand/hammer" })).toContain("Nobody knows")
			h:Advance(1)
			expect(h:Reject(p, "HeroStudio.Move", { path = "wings/starfeather" })).toContain("Nobody knows")
			h:Advance(1)
			h:Reject(p, "HeroStudio.Move", { path = 7 })
			h:Reject(q, "HeroStudio.Move", { path = "dance/starshuffle" })
			h:Advance(1)
			h:Call(p, "HeroStudio.Move", { path = "dance/starshuffle" })
			h:Advance(1)
			h:Call(q, "HeroStudio.Move", { path = "dance/starshuffle" })
			h:Call(p, "HeroStudio.Move", { path = "none" })
			h:Advance(1)
			expect(h:LastEvent(q, "HeroStudio.Moved").payload.path).toBe("none")
		end)

		it(
			"the laziest cheats: wings that are not hers, codes that are none, pieces for no hearts",
			function()
				local h, p, studio, save = start()
				local answer = h:Call(
					p,
					"HeroStudio.Save",
					{ outfit = 1, code = Look.code(look({ wear = { wings = "starfeather" } })) }
				)
				expect(answer.dropped).toEqual({ "wings/starfeather" })
				expect(Look.read(studio:Code(p)).wear.wings).toBe(nil)
				h:Advance(2)
				expect(h:Reject(p, "HeroStudio.Save", { outfit = 1, code = "BBBBBBBBBBBBBB" })).toContain(
					"not a hero code"
				)
				h:Reject(p, "HeroStudio.Save", { outfit = 9, code = answer.code })
				h:Reject(p, "HeroStudio.Save", { outfit = 1, code = { "x" } })
				h:Advance(2)
				expect(h:Reject(p, "HeroStudio.Buy", { path = "hair/starfall" })).toContain("hearts")
				expect(h:Reject(p, "HeroStudio.Buy", { path = "wings/starfeather" })).toContain(
					"cannot be bought"
				)
				h:Reject(p, "HeroStudio.Buy", { path = "wings/nobody" })
				h:Advance(2)
				h:Reject(p, "HeroStudio.Wish", { path = "wings/nobody" })
				expect(h:Reject(p, "HeroStudio.Unpack")).toContain("no parcel")
				expect(next(save.owned)).toBe(nil)
			end
		)

		it(
			"she shows a move to everybody: hers, the dance somebody dances already, and nothing else",
			function()
				local h, p, studio = start()
				local other = h:Join()
				h:System("Pets"):Welcome(other, "staticat")
				studio:Give(p, "dance/robot", "test")
				h:Advance(2)
				expect(h:Reject(other, "HeroStudio.Move", { path = "dance/robot" })).toContain("Nobody knows")
				h:Advance(2)
				expect(h:Call(p, "HeroStudio.Move", { path = "dance/robot" }).path).toBe("dance/robot")
				local heard = h:LastEvent(other, "HeroStudio.Moved")
				expect(heard.payload).toEqual({ user = p.UserId, path = "dance/robot" })
				h:Advance(2)
				-- One dances: others may join without having it.
				expect(h:Call(other, "HeroStudio.Move", { path = "dance/robot" }).path).toBe("dance/robot")
				h:Advance(2)
				h:Call(p, "HeroStudio.Move", { path = "none" })
				h:Call(other, "HeroStudio.Move", { path = "none" })
				h:Advance(2)
				expect(h:Reject(other, "HeroStudio.Move", { path = "dance/robot" })).toContain("Nobody knows")
				expect(h:Reject(p, "HeroStudio.Move", { path = "wings/starfeather" })).toContain(
					"Nobody knows"
				)
			end
		)

		it("a piece for hearts costs once", function()
			local h, p, studio = start()
			h:System("Pets"):AddHearts(p, "staticat", 40)
			local price = Rules.price("hair/starfall")
			local before = h:System("Decor"):Hearts(p)
			expect(h:Call(p, "HeroStudio.Buy", { path = "hair/starfall" }).hearts).toBe(before - price)
			h:Advance(2)
			expect(h:Call(p, "HeroStudio.Buy", { path = "hair/starfall" }).hearts).toBe(before - price)
			expect(studio:Has(p, "hair/starfall")).toBe(true)
		end)

		it(
			"parcels: five in the first hour, two a day after, never twice the same, the wish first",
			function()
				local h, p, studio, save = start()
				h:Call(p, "HeroStudio.Wish", { path = "neck/comettail" })
				for _ = 1, 30 do
					land(h, p)
				end
				land(h, p, "opening")
				expect(save.throws).toBe(30)
				expect(#save.bag <= #Config.FIRST).toBe(true)
				expect(save.bag[1]).toBe("neck/comettail")
				local seen = {}
				while #save.bag > 0 do
					local path = h:Call(p, "HeroStudio.Unpack").path
					expect(seen[path]).toBe(nil)
					seen[path] = true
					expect(studio:Has(p, path)).toBe(true)
					h:Advance(2)
				end
				expect(save.wish).toBe(false)
				expect(h:LastEvent(p, "HeroStudio.Got") ~= nil).toBe(true)
			end
		)

		it("the last piece of a set brings its aura and its awakening", function()
			local h, p, studio = start()
			local last
			for _, row in Rows.Set.stormstar do
				if row.way.kind == "parcel" then
					last = row.path
					expect(studio:Has(p, "aura/starstorm")).toBe(false)
					studio:Give(p, row.path, "test")
				end
			end
			expect(last ~= nil).toBe(true)
			expect(studio:Has(p, "aura/starstorm")).toBe(true)
			expect(studio:Has(p, "awakening/starstorm")).toBe(true)
			expect(studio:Give(p, last, "test")).toBe(false)
			h:Advance(1)
		end)
	end)

	describe("HeroStudio parcels, the pace", function()
		local function fresh()
			return {
				looks = {},
				on = 1,
				owned = {},
				bag = {},
				throws = 0,
				got = 0,
				day = 0,
				left = 0,
				wish = false,
			}
		end
		it("nothing is lost by staying away, and nothing piles up without end", function()
			local save = fresh()
			save.got, save.throws, save.day, save.left = #Config.FIRST, 60, 100, 0
			expect(Rules.due(save, 100)).toBe(0)
			expect(Rules.due(save, 101)).toBe(Config.DAILY)
			expect(Rules.due(save, 102)).toBe(2 * Config.DAILY)
			expect(Rules.due(save, 400)).toBe(Config.KEEP)
			expect(Rules.due(save, 99)).toBe(0)
		end)
		it("both sides say the same before the flight, and only worlds one has been to", function()
			local save = fresh()
			for throw = 1, 40 do
				local said = Rules.parcel(save, 5, 1)
				local got = Rules.fly(save, 5, 1)
				expect(got).toBe(said)
				if got then
					expect(Rows.ById[got].way.world).toBe("toon")
				end
				expect(#save.bag <= throw).toBe(true)
			end
		end)
	end)
end
