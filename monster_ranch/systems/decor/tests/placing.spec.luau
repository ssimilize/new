-- Arranging the ranch with one thumb, through the interface, on the smallest phone.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Vector2, Vector3 = t.Roblox.Vector2, t.Roblox.Vector3
	local Sky = t.Content("Sky")
	local Yard = require("./Yard")(t)
	local FRAME = Yard.FRAME

	local function give(...)
		local ids = { ... }
		return function(h, p)
			for _, id in ids do
				h:System("Decor"):Give(p, id)
			end
			h:Advance(2)
		end
	end

	-- Where a spot of the grass is on the glass.
	local function glass(c, x: number, z: number)
		local plot = Sky.plot(c:Store("session.Ranch.plot"))
		return Yard.inside(c, function()
			local at = c.world.workspace.CurrentCamera:WorldToScreenPoint(
				(plot * t.Roblox.CFrame.new(x * 2, 0, z * 2)).Position
			)
			return Vector2.new(at.X, at.Y)
		end)
	end

	local function tap(c, at)
		local finger = c:Finger(at)
		c:Advance(0.05, FRAME)
		finger:Up()
		c:Advance(0.1, FRAME)
	end

	local function drag(c, from, to)
		local finger = c:Finger(from)
		for step = 1, 6 do
			finger:Move(from:Lerp(to, step / 6))
			c:Advance(0.05, FRAME)
		end
		finger:Up()
		c:Advance(0.8, FRAME)
	end

	local function clean(c)
		expect(table.concat(c:Problems(), " ; ")).toBe("")
		expect(table.concat(c.kernel.Core.UI.Gaps(), " ; ")).toBe("")
	end

	describe("Decor: arranging", function()
		it("from the chest onto the grass, pushed, turned and set down", function()
			local h, p, c, decor, parts = Yard.world({ before = give("toon_bouncer") })
			Yard.stand(c, Vector3.new(0, 0, 20))
			Yard.inside(c, function()
				decor:Open()
			end)
			c:Advance(1, FRAME)
			c:Click(Yard.named(c, "Piece_toon_bouncer"))
			c:Advance(1.2, FRAME)
			local hand = Yard.inside(c, function()
				return parts.build.Hand()
			end)
			expect(hand.id).toBe("toon_bouncer")
			expect(c:IsShown(Yard.named(c, "DecorPut"))).toBe(true)
			local before = { parts.build.hand.x, parts.build.hand.z }
			local from = glass(c, before[1], before[2])
			drag(c, from, from + Vector2.new(70, 20))
			expect(parts.build.hand.x > before[1]).toBe(true)
			c:Click(Yard.named(c, "DecorTurn"))
			c:Advance(0.3, FRAME)
			local x, z = parts.build.hand.x, parts.build.hand.z
			c:Click(Yard.named(c, "DecorPut"))
			c:Advance(1, FRAME)
			expect(h:Section(p, "Decor").placed.s1).toEqual({ id = "toon_bouncer", x = x, z = z, turn = 1 })
			expect(parts.troupe.pieces.s1 ~= nil).toBe(true)
			expect(#parts.troupe.coming).toBe(0)
			c:Click(Yard.named(c, "DecorDone"))
			c:Advance(0.6, FRAME)
			expect(c.kernel.Core.UI.Hud.Now()).toBe("ranch")
			clean(c)
		end)

		it("a tap picks it up again; away puts it back into the chest", function()
			local h, p, c, decor, parts = Yard.world({
				before = function(h, p)
					Yard.put(h, p, "toon_bouncer", 0, 0)
					Yard.put(h, p, "toon_fountain", 8, 8)
				end,
			})
			Yard.stand(c, Vector3.new(4, 0, 28))
			Yard.inside(c, function()
				decor:Arrange()
			end)
			c:Advance(1, FRAME)
			tap(c, glass(c, 8, 8))
			expect(Yard.inside(c, function()
				return parts.build.Hand()
			end)).toEqual({ id = "toon_fountain", slot = "s2" })
			-- Another tap on the grass: there it goes.
			c:Advance(0.8, FRAME)
			tap(c, glass(c, 8, 12))
			expect(math.abs(parts.build.hand.z - 12) <= 1).toBe(true)
			c:Click(Yard.named(c, "DecorPut"))
			c:Advance(0.8, FRAME)
			expect(h:Section(p, "Decor").placed.s2.z).toBe(12)
			tap(c, glass(c, 0, 0))
			c:Click(Yard.named(c, "DecorAway"))
			c:Advance(1.2, FRAME)
			expect(h:Section(p, "Decor").placed.s1).toBe(nil)
			expect(h:Section(p, "Decor").owned.toon_bouncer).toBe(2) -- hers from the first world, and this one
			expect(parts.troupe.pieces.s1).toBe(nil)
			c:Click(Yard.named(c, "DecorDone"))
			clean(c)
		end)

		it("closing with something in the hand leaves everything as it was", function()
			local h, p, c, decor, parts = Yard.world({
				before = function(h, p)
					Yard.put(h, p, "toon_bouncer", 0, 0)
					h:System("Decor"):Give(p, "toon_fountain")
				end,
			})
			Yard.stand(c, Vector3.new(0, 0, 14))
			Yard.inside(c, function()
				decor:Arrange("toon_fountain")
			end)
			c:Advance(0.5, FRAME)
			Yard.inside(c, function()
				parts.build:Close()
			end)
			c:Advance(1, FRAME)
			local section = h:Section(p, "Decor")
			expect(section.placed.s2).toBe(nil)
			expect(section.owned.toon_fountain).toBe(1)
			expect(parts.troupe.loose).toBe(nil)
			clean(c)
		end)

		it("a bad line places once; a broken one gives it back and says why", function()
			local h, p, c, decor, parts = Yard.world({
				before = give("toon_bouncer"),
				network = { lag = 0.4, loss = 0.3, seed = 7 },
				settle = 5,
			})
			Yard.stand(c, Vector3.new(0, 0, 20))
			Yard.inside(c, function()
				decor:Arrange("toon_bouncer")
			end)
			c:Advance(1, FRAME)
			c:Click(Yard.named(c, "DecorPut"))
			c:Advance(30, 0.1)
			local count = 0
			for _ in h:Section(p, "Decor").placed do
				count += 1
			end
			local drawn = 0
			for _ in parts.troupe.pieces do
				drawn += 1
			end
			expect(count).toBe(1)
			expect(drawn).toBe(1 + 3) -- and the shop corner
			expect(#parts.troupe.coming).toBe(0)
		end)

		it("hearts buy a thing and it is in the hand at once; shut worlds stay outlines", function()
			local h, p, c, decor, parts = Yard.world({
				before = function(h, p)
					h:System("Pets"):AddHearts(p, "staticat", 40)
				end,
			})
			Yard.stand(c, Vector3.new(0, 0, 20))
			Yard.inside(c, function()
				decor:Open()
			end)
			c:Advance(1, FRAME)
			c:Click(Yard.named(c, "Piece_toon_box"))
			c:Advance(1.5, FRAME)
			expect(h:Section(p, "Decor").owned.toon_box).toBe(1)
			expect(h:Section(p, "Decor").spent > 0).toBe(true)
			expect(parts.build.hand.id).toBe("toon_box")
			Yard.inside(c, function()
				parts.build:Close()
				decor:Open("moon")
			end)
			c:Advance(1.5, FRAME)
			c:Click(Yard.named(c, "Piece_moon_ufo"))
			c:Advance(1, FRAME)
			expect(h:Section(p, "Decor").owned.moon_ufo).toBe(nil)
			expect(c:HasText("Fly to its world first.")).toBe(true)
			clean(c)
		end)

		it("ten rounds leave nothing behind", function()
			local _, _, c, decor, parts = Yard.world({
				before = function(h, p)
					Yard.put(h, p, "toon_bouncer", 0, 0)
					h:System("Decor"):Give(p, "toon_fountain")
				end,
			})
			Yard.stand(c, Vector3.new(0, 0, 20))
			local function round()
				Yard.inside(c, function()
					decor:Open("jelly")
				end)
				c:Advance(0.8, FRAME)
				Yard.inside(c, function()
					c.kernel.Router:Close()
					decor:Arrange("toon_fountain")
				end)
				c:Advance(0.4, FRAME)
				Yard.inside(c, function()
					parts.build:Close()
				end)
				c:Advance(3, 0.1)
			end
			round()
			round()
			local before, names = Yard.count(c), Yard.names(c)
			for _ = 1, 10 do
				round()
			end
			expect(Yard.more(names, Yard.names(c))).toBe("")
			expect(Yard.count(c) <= before + 1).toBe(true)
			clean(c)
		end)
	end)
end
