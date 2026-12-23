--# selene: allow(unused_variable)
-- What nobody asked for, what comes with a growing family, and the weather and the night over the ranch.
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

		it("feet play: stones, fence, daisies; who holds still gets a mole and a butterfly", function()
			local h, p, c, ranch, parts = Yard.world({ settle = 3 })
			local things = parts.odd.things
			for index = 1, 8 do
				local at = things.stones.list[1][index]
				Yard.stand(c, Vector3.new(at[1], 0, at[2]))
				c:Advance(0.1, FRAME)
			end
			expect(things.stones.played).toBe(8)
			for index = 1, 40 do
				Yard.stand(c, Vector3.new(58, 0, -30 + index * 0.5))
				c:Advance(FRAME, FRAME)
			end
			expect(things.fence.count > 4).toBe(true)
			Yard.stand(c, Vector3.new(20, 0, -8))
			c:Advance(0.1, FRAME)
			expect(things.daisies.count > 0).toBe(true)
			c:Advance(9, 1 / 30)
			expect(things.mole.goal).toBe(1)
			expect(things.butterflies.list[1].sits).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("Around the camera", function()
		it(
			"butterflies and the cloud never come close to it, wherever it stands, and stay above the lawn",
			function()
				local h, p, c, ranch, parts = Yard.world({ settle = 3 })
				local things = parts.odd.things
				local plot = parts.odd.plot
				local bugs = things.butterflies.list
				Yard.stand(c, Vector3.new(4, 0, 4))
				local near, low, met = math.huge, math.huge, 0
				for index = 1, 240 do
					-- The camera goes and stands exactly where one of them is, high and low.
					local who = ({ bugs[1], bugs[2], things.drizzle })[index // 20 % 3 + 1]
					if index % 20 == 0 then
						local eye = who.place * Vector3.new(1, if index % 40 == 0 then 0.4 else 1, 1)
						look(c, plot, eye, eye + Vector3.new(0, 0, -10))
						met += 1
					end
					c:Advance(FRAME * 2, FRAME)
					local eye = plot:PointToObjectSpace(c.world.workspace.CurrentCamera.CFrame.Position)
					for _, bug in bugs do
						near = math.min(near, (bug.place - eye).Magnitude)
						low = math.min(low, bug.place.Y)
					end
					near = math.min(near, (things.drizzle.place - eye).Magnitude - 2)
				end
				expect(met).toBe(12)
				expect(near > 5.9).toBe(true)
				expect(low >= 0.99).toBe(true)
				expect(c:Problems()).toEqual({})
			end
		)

		it("the round grass is open: nothing the ranch puts there stands on it", function()
			local h, p, c, ranch, parts = Yard.world({ settle = 3 })
			-- 20 to the left and 43 ahead of the first look (labs/film)
			local from, to = Vector3.new(47, 0, 10), Vector3.new(6, 0, -36)
			local spot = (t.Roblox.CFrame.lookAt(from, to) * CFrame.new(-20, 0, -43)).Position
			for name, thing in parts.odd.things do
				if name ~= "mole" and name ~= "gnome" and name ~= "drizzle" and thing.at then
					local way = (thing.at() - spot) * Vector3.new(1, 0, 1)
					expect(way.Magnitude > 10).toBe(true)
				end
			end
		end)
	end)

	describe("Growth", function()
		it("stands there at once for who has it, and falls from the sky when it is new", function()
			local h, p, c, ranch, parts = Yard.world({ settle = 2 })
			local growth = parts.growth
			expect(next(growth.has) == nil).toBe(true)
			Yard.inside(c, function()
				growth:Count(6, 0)
			end)
			c:Advance(0.1, FRAME)
			expect(#growth.falling).toBe(2)
			c:Advance(2, FRAME)
			expect(#growth.falling).toBe(0)
			Yard.inside(c, function()
				growth:Count(36, 9)
				growth:Count(36, 9)
			end)
			c:Advance(3, FRAME)
			local count = 0
			for _, things in growth.has do
				count += #things
			end
			expect(count).toBe(9)
			-- Everything there is, on one plot: still inside the budget.
			local partCount = 0
			for _, thing in parts.own.Folder:GetDescendants() do
				partCount += if thing:IsA("BasePart") then 1 else 0
			end
			expect(partCount <= 160).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("Sky over the ranch", function()
		it("rain fills prints and turns the socks; every coat comes and goes without a rest", function()
			local h, p, c, ranch, parts = Yard.world({ settle = 3 })
			local air = parts.air
			Yard.inside(c, function()
				air:Hour("day")
				air:Weather(false)
			end)
			c:Advance(10, 1 / 20)
			local before = Yard.count(c)
			for _, coat in
				{
					"thunder",
					"frost",
					"rainbow",
					"golden",
					"shadow",
					"candy",
					"comet",
					"aurora",
					"ember",
					"prism",
				}
			do
				Yard.inside(c, function()
					air:Weather(coat)
				end)
				c:Advance(3, 1 / 20)
				expect(air.coat).toBe(coat)
				if coat == "thunder" then
					expect(parts.small.wet).toBe(1)
					expect(math.abs(parts.own.gust) > 0.2).toBe(true)
				end
			end
			Yard.inside(c, function()
				air:Weather(false)
			end)
			c:Advance(14, 1 / 20)
			expect(parts.small.wet).toBe(0)
			expect(Yard.count(c) <= before).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("in the evening pets light the lanterns, in the morning they go out", function()
			local h, p, c, ranch, parts =
				Yard.world({ lines = HERD, clients = { "ranch", "pets" }, settle = 3 })
			local air = parts.air
			local function lit()
				local count = 0
				for _, lamp in air.lamps do
					count += if lamp.on then 1 else 0
				end
				return count
			end
			Yard.inside(c, function()
				air:Weather(false)
				air:Hour("day")
			end)
			c:Advance(1.5, FRAME)
			expect(#air.lamps).toBe(5)
			Yard.inside(c, function()
				air:Hour("evening")
			end)
			c:Advance(3, FRAME)
			expect(next(parts.friends.guests) ~= nil).toBe(true)
			c:Advance(18, 1 / 30)
			expect(lit()).toBe(5)
			Yard.inside(c, function()
				air:Hour("night")
			end)
			c:Advance(2, FRAME)
			expect(air.flies ~= nil).toBe(true)
			Yard.inside(c, function()
				air:Hour("dawn")
			end)
			c:Advance(6, FRAME)
			expect(lit()).toBe(0)
			expect(air.flies == nil).toBe(true)
			Yard.stand(c, Vector3.new(28, 0, 14))
			c:Advance(0.2, FRAME)
			c:Click(Yard.named(c, "Lantern_1"))
			expect(lit()).toBe(1)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
