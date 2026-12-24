--# selene: allow(unused_variable)
-- Ranch, the client: what nobody asked for.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Yard = require("./Yard")(t)
	local Vector3, CFrame = t.Roblox.Vector3, t.Roblox.CFrame
	local FRAME = Yard.FRAME
	local HERD = { "staticat", "budling", "inklet", "cometkit" }

	local function look(c, plot, from, at)
		c.world.workspace.CurrentCamera.CFrame = plot * c.globals.CFrame.lookAt(from, at)
	end

	describe("Odd things", function()
		it("fence, daisies and gnome hop when a giant lands, and stand exactly where they stood", function()
			local h, p, c, ranch, parts = Yard.world({ settle = 4 })
			local Stage = c.kernel.Core.Stage
			local gnome = parts.odd.things.gnome
			local still, count = {}, 0
			for thing in parts.own.hops do
				still[thing] = thing:GetPivot()
				count += 1
			end
			expect(count > 30).toBe(true)
			local stood = gnome.place
			Yard.inside(c, function()
				Stage.Ground:Jolt((parts.plot * CFrame.new(gnome.spot)).Position, 1)
			end)
			local highest, moved = 0, {}
			for _ = 1, 150 do
				c:Advance(FRAME, FRAME)
				if gnome.place == stood then
					highest = math.max(highest, gnome.thing:GetPivot().Position.Y - stood.Position.Y)
				end
				for thing, home in still do
					if thing:GetPivot().Position.Y - home.Position.Y > 0.2 then
						moved[thing] = true
					end
				end
			end
			local hopped = 0
			for _ in moved do
				hopped += 1
			end
			expect(highest > 2).toBe(true)
			expect(hopped > 10).toBe(true)
			for thing, home in still do
				expect((thing:GetPivot().Position - home.Position).Magnitude < 1e-3).toBe(true)
			end
			expect((gnome.thing:GetPivot().Position - gnome.place.Position).Magnitude < 1e-3).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("all thirteen stand there, and every finger gets an answer in its frame", function()
			local h, p, c, ranch, parts =
				Yard.world({ lines = HERD, clients = { "ranch", "pets" }, settle = 3 })
			local odd = parts.odd
			local count = 0
			for _ in odd.things do
				count += 1
			end
			expect(count).toBe(13)
			local things = odd.things
			Yard.inside(c, function()
				parts.air:Weather(false)
				parts.air:Hour("day")
			end)
			Yard.stand(c, Vector3.new(26, 0, 6))
			c:Advance(0.3, FRAME)

			local spot = things.gnome.spot
			c:Click(Yard.named(c, "Odd_gnome"))
			expect(things.gnome.spot ~= spot).toBe(true)

			local big = things.duck.big
			for _ = 1, 5 do
				c:Click(Yard.named(c, "Odd_duck"))
				c:Advance(0.2, FRAME)
			end
			expect(things.duck.big > big).toBe(true)
			c:Click(Yard.named(c, "Odd_duck"))
			expect(things.duck.pops).toBe(1)
			expect(things.duck.big).toBe(1)

			for _ = 1, 6 do
				c:Click(Yard.named(c, "Odd_carrot"))
				c:Advance(0.2, FRAME)
			end
			expect(things.carrot.fly ~= nil).toBe(true)
			c:Advance(2.2, FRAME)
			expect(things.carrot.fly == nil).toBe(true)

			c:Click(Yard.named(c, "Odd_snail"))
			expect(things.snail.speed > 50).toBe(true)
			c:Click(Yard.named(c, "Odd_drizzle"))
			expect(things.drizzle.glad > 0).toBe(true)
			c:Click(Yard.named(c, "Odd_sprinkler"))
			expect(things.sprinkler.left > 0).toBe(true)
			c:Click(Yard.named(c, "Odd_sunflower"))
			c:Click(Yard.named(c, "Odd_scarecrow"))
			c:Advance(12, 1 / 30)
			expect(next(parts.friends.guests) == nil).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("the gnome moves only when nobody looks", function()
			local h, p, c, ranch, parts = Yard.world({ settle = 3 })
			local gnome, plot = parts.odd.things.gnome, parts.plot
			-- The client frames its own camera; ours is what the thing asks.
			local seen = true
			parts.odd._seen = function(_, at)
				return seen
			end
			local spot = gnome.spot
			c:Advance(25, 1 / 20)
			expect(gnome.spot == spot).toBe(true)
			seen = false
			c:Advance(0.2, FRAME)
			expect(gnome.spot ~= spot).toBe(true)
		end)
	end)
end
