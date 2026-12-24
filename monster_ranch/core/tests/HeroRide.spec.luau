-- She rides a real monster in four sizes (core/client/Hero/Ride): hands in the fur, thrown by a pop and back again, her hands
-- free for the light while her legs go on riding (Deed).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Help = require("./CrittersHelp")(t)
	local FRAME = 1 / 30

	local function set()
		local c, Critters, g = Help.client()
		local SIZES = t.Content("Big").SIZES
		local Fur = c:require(c.core.Hero.Fur)
		local Wear = c:require(c.world.game:GetService("ReplicatedStorage").Packages.Wear)
		local critter, walker
		c.world:Run(function()
			local Looks = c:require(c.world.game:GetService("ReplicatedStorage").Systems.Hero.Looks).storm
			critter =
				Critters.New({ line = "mossbun", form = 2, size = SIZES[2].studs, own = true, still = true })
			critter:Place(g.CFrame.new(0, 0, 0))
			walker = c:require(c.core.Hero).Walker({
				character = c.localPlayer.Character,
				look = { colours = Looks.colours, face = Looks.face, body = Looks.body, pieces = {} },
				own = true,
				now = true,
			})
		end)
		local ride = { critter = critter, size = 1, speed = 0, full = 60, turn = 0, vy = 0, air = false }
		local seat = { place = g.CFrame.new(0, 6, 0), size = 1, ride = ride }
		local at = g.CFrame.new(0, 0, 0)
		local it2 = {
			c = c,
			g = g,
			critter = critter,
			walker = walker,
			ride = ride,
			seat = seat,
			Fur = Fur,
			Wear = Wear,
		}
		function it2.go(seconds: number, each)
			for _ = 1, math.ceil(seconds / FRAME - 0.001) do
				c:Advance(FRAME, FRAME)
				c.world:Run(function()
					at *= g.CFrame.new(0, 0, -ride.speed * FRAME)
					critter:Place(at)
					local up = g.CFrame.new(0, critter.height * 0.7, 0)
					c.world.workspace.CurrentCamera.CFrame = at * up * g.CFrame.new(0, 0, critter.height + 8)
					seat.place = at * up
					walker:Carry(seat)
					walker:Step(FRAME)
				end)
				if each then
					each()
				end
			end
		end
		function it2.size(size: number)
			c.world:Run(function()
				ride.size, ride.full = size, SIZES[size + 1].speed
				seat.size = SIZES[size + 1].hero
				critter:Pop(size + 1)
				critter:Resize(SIZES[size + 1].studs, 0)
			end)
		end
		-- How far her palms are from the fur, in her own studs, and how far her seat is from where one sits on this one.
		function it2.palms(): (number, number, number)
			local hero = walker.Hero
			local fur = Fur.of("mossbun", ride.size + 1)
			local frame, stud = Fur.frame(critter, fur)
			local far = {}
			for _, side in { -1, 1 } do
				local palm = Wear.Reach.palm(hero._joints, side)
				local world = hero._place.Position + (palm - hero._place.Position) * hero._k
				far[side] = math.abs((Fur.skin(fur, frame:PointToObjectSpace(world) / stud))) * stud / hero._k
			end
			local off = (hero._place.Position - frame.Position).Magnitude / hero._k
			return far[-1], far[1], off
		end
		return it2
	end

	describe("Hero: on a monster", function()
		it("sits in the fur of a horse, thrown up and caught by every size, and gets down", function()
			local s = set()
			local walker, hero = s.walker, s.walker.Hero
			s.go(1)
			expect(walker:Riding()).toBe(true)
			local _, right, off = s.palms()
			expect(off).toBeLessThan(0.6)
			expect(right).toBeLessThan(0.3)
			-- A gallop: she stays where she sits, and both hands hold on.
			s.ride.speed = 60
			local most, least = 0, math.huge
			s.go(2, function()
				local _, _, now = s.palms()
				most = math.max(most, now)
			end)
			expect(most).toBeLessThan(1.1)
			s.ride.speed = 0
			-- Up and down through all sizes: she flies, and each time she comes down on the new one.
			for _, size in { 2, 3, 0, 1 } do
				s.size(size)
				local flew = false
				s.go(1.6, function()
					flew = flew or hero.Bond.Flying ~= nil
				end)
				expect(flew).toBe(true)
				expect(hero.Bond.Flying).toBe(nil)
				local left
				left, right, off = s.palms()
				expect(off).toBeLessThan(2.4)
				least = math.min(left, right)
				if size == 0 then
					expect(least).toBeLessThan(0.3)
				end
			end
			-- And down again.
			s.c.world:Run(function()
				walker:Carry(nil)
				walker:Step(FRAME)
			end)
			expect(walker:Riding()).toBe(false)
			expect(hero.Shift).toBe(nil)
			s.c.world:Run(function()
				walker:Destroy()
				s.critter:Destroy()
			end)
			expect(s.c:Problems()).toEqual({})
		end)

		it("pulls light with her hands while she rides, and has them back afterwards", function()
			local s = set()
			local walker, hero = s.walker, s.walker.Hero
			s.ride.speed = 30
			s.go(1)
			local parts = #hero.Model:GetDescendants()
			local mushroom = s.g.Vector3.new(9, 2, -40)
			local done = 0
			s.c.world:Run(function()
				expect(hero:Do("no such thing")).toBe(false)
				expect(hero:Do("pull3", {
					at = function()
						return mushroom
					end,
					count = 3,
					done = function()
						done += 1
					end,
				})).toBe(true)
			end)
			s.go(0.4)
			expect(hero:Deeds()).toBe("pull3")
			expect(walker:Riding()).toBe(true)
			-- There is a rope of light now.
			local lit = 0
			for _, one in hero.Model:GetDescendants() do
				if one.ClassName == "Beam" and one.Enabled then
					lit += 1
				end
			end
			expect(lit > 0).toBe(true)
			s.go(4)
			expect(hero:Deeds()).toBe(nil)
			expect(done).toBe(1)
			for _, one in hero.Model:GetDescendants() do
				if one.ClassName == "Beam" then
					expect(one.Enabled).toBe(false)
				end
			end
			-- A second pull makes nothing new: the rope is hers for good.
			local count = #hero.Model:GetDescendants()
			expect(count - parts < 40).toBe(true)
			s.c.world:Run(function()
				hero:Do("pull8", { at = mushroom, count = 8 })
			end)
			s.go(4)
			expect(#hero.Model:GetDescendants()).toBe(count)
			-- Nothing of it is left on her: her hand is back in the fur.
			local _, right = s.palms()
			expect(right).toBeLessThan(0.35)
			s.c.world:Run(function()
				walker:Destroy()
				s.critter:Destroy()
			end)
			expect(s.c:Problems()).toEqual({})
		end)
	end)
end
