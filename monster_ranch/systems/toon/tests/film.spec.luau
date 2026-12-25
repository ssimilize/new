-- The Crow Screen: which scenes, where everybody is, who gets the stars, and the sheet on a phone.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Film = t.Shared("Toon", "Film")
	local SYSTEMS = { "bag", "big", "land", "friends", "mount", "toon" }

	local function one(what: string, user: number)
		return { what = what, user = user, name = "p" .. user, line = "staticat", size = 1 }
	end

	describe("the film, its plan", function()
		it(
			"plays everybody once before anybody twice, and never the same act twice in a row if it can",
			function()
				local list = Film.program({
					one("shot", 1),
					one("gong", 1),
					one("dents", 1),
					one("floated", 1),
					one("shot", 2),
					one("shot", 3),
					one("nosed", 1),
					one("leant", 1),
				})
				expect(#list).toBe(Film.SCENES)
				local seen = {}
				for _, scene in list do
					seen[scene.user] = (seen[scene.user] or 0) + 1
				end
				expect(seen[2]).toBe(1)
				expect(seen[3]).toBe(1)
				for i = 2, #list do
					expect(list[i].what ~= list[i - 1].what).toBe(true)
				end
			end
		)

		it("has three scenes of its own when nobody was here", function()
			expect(#Film.program({})).toBe(3)
			expect(#Film.program({ one("shot", 1) })).toBe(3)
			expect(Film.program({ one("shot", 1) })[1].user).toBe(1)
		end)

		it("counts, plays each scene, ends with who sits there, and is over", function()
			local film = { at = 100, scenes = Film.program({}) }
			expect((Film.now(film, 99))).toBeNil()
			expect((Film.now(film, 101))).toBe("leader")
			local part, index = Film.now(film, 100 + Film.LEADER + Film.SCENE + 1)
			expect(part).toBe("scene")
			expect(index).toBe(2)
			expect((Film.now(film, 100 + Film.long(film) - 1))).toBe("end")
			expect((Film.now(film, 100.01 + Film.long(film)))).toBeNil()
		end)

		it("keeps everybody in the picture, in all sizes", function()
			local acts = { "touched", "nosed", "dents", "end" }
			for what in Film.PROPS do
				table.insert(acts, what)
			end
			for _, what in acts do
				for size = 1, 4 do
					local most = 0
					for i = 0, 100 do
						local picture = Film.pose(what, i / 100, Film.TALL[size], 3)
						for _, pet in picture.pets do
							local x, y = pet[1], pet[2]
							if x ~= x or y ~= y or x < -0.05 or x > 1.05 or y > 0.95 then
								error(string.format("%s, size %d at %d: %.2f, %.2f", what, size, i, x, y))
							end
							most = math.max(most, pet[3] - y)
						end
					end
					if most > 0.25 then
						error(string.format("%s, size %d: %.2f over the upper edge", what, size, most))
					end
				end
			end
		end)
	end)

	describe("the film, played", function()
		it("runs at six, shows what was done, and pays once a day who stays", function()
			local h = t.TestKernel.new({ systems = SYSTEMS })
			local p, far = h:Join(), h:Join()
			local Mount, Land = h:System("Mount"), h:System("Land")
			local function put(who, x, z)
				Mount:Put(who, x, Land:Height(x, z), z, "test")
			end
			put(p, 540, 540)
			put(far, 0, 300)
			h:Advance(1)
			local Lands = t.Content("Lands")
			local function till(hour)
				local left = (hour - Land:Hour()) % 24 / 24 * Lands.DAY
				h:Advance(left)
			end
			h.kernel.Bus:Publish("Mount.Nosed", p, { other = "x", light = 1 })
			till(17.9)
			expect((h:Client(p).global.Toon or {}).film).toBeNil()
			local stars = h:System("Bag"):Count(p, "star", "all")
			till(18.2)
			local film = (h:Client(p).global.Toon or {}).film
			expect(film ~= nil).toBe(true)
			local mine = false
			for _, scene in film.scenes do
				mine = mine or scene.user == p.UserId
			end
			expect(mine).toBe(true)
			put(p, 540, 540)
			put(far, 540, 545) -- comes when it runs already, but in time
			h:Advance(Film.long(film) + 3)
			expect((h:Client(p).global.Toon or {}).film).toBeNil()
			expect(h:System("Bag"):Count(p, "star", "all") - stars >= Film.STARS).toBe(true)
		end)
	end)

	describe("the film, on the sheet", function()
		it("lights up, casts who plays, turns the birds, and leaves nothing behind", function()
			local h = t.TestKernel.new({ systems = SYSTEMS })
			local p = h:Join()
			local Mount, Land = h:System("Mount"), h:System("Land")
			local c = t.ClientHarness.new(
				h,
				p,
				{ clients = { "big", "land", "friends", "mount", "toon" }, ground = false }
			)
			c:Advance(1)
			Mount:Put(p, 540, Land:Height(540, 540), 540, "test")
			c:Advance(1)
			local screen = c.kernel:Get("Toon")._screen
			expect(screen.view).toBeNil()
			local Lands = t.Content("Lands")
			h:Advance((18.12 - Land:Hour()) % 24 / 24 * Lands.DAY)
			Mount:Put(p, 540, Land:Height(540, 540), 540, "test")
			c:Advance(4)
			expect(screen.view ~= nil).toBe(true)
			c:Advance(6)
			expect(screen.view.part).toBe("scene")
			expect(#screen.view.stage.pets > 0).toBe(true)
			c:Advance(Film.long((h:Client(p).global.Toon or {}).film))
			expect(screen.view).toBeNil()
		end)
	end)
end
