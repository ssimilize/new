-- She rides a real monster in four sizes (core/client/Hero/Ride): hands in the fur, thrown by a pop and back again, her hands
-- free for the light while her legs go on riding (Deed).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Help = require("./CrittersHelp")(t)
	local FRAME = 1 / 30

	local function set(other: boolean?)
		local c, Critters, g = Help.client()
		local SIZES = t.Content("Big").SIZES
		local Fur = c:require(c.core.Hero.Fur)
		local Wear = c:require(c.world.game:GetService("ReplicatedStorage").Packages.Wear)
		local critter, walker, look
		c.world:Run(function()
			local Looks = c:require(c.world.game:GetService("ReplicatedStorage").Systems.Hero.Looks).storm
			look = { colours = Looks.colours, face = Looks.face, body = Looks.body, pieces = {} }
			critter =
				Critters.New({ line = "mossbun", form = 2, size = SIZES[2].studs, own = true, still = true })
			critter:Place(g.CFrame.new(0, 0, 0))
			walker = c:require(c.core.Hero).Walker({
				character = c.localPlayer.Character,
				look = look,
				own = not other,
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
			look = look,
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
					c.world.workspace.CurrentCamera.CFrame = at
						* up
						* g.CFrame.new(0, 0, critter.height + (it2.away or 8))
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
				-- as Mount does it: another body in one frame, without the show of an evolution
				critter:_drop()
				critter:_wearForm(size + 1)
				critter.hitK = nil
				critter:_scale()
				critter.wear:Dress()
				critter:_fetch()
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
			-- It stands still for long: she falls asleep on it, and is awake when it walks on or somebody wants something.
			for _, size in { 1, 2, 0 } do
				if s.ride.size ~= size then
					s.size(size)
					s.go(2.8) -- in the air for a second, and then she laughs for another
				end
				hero.Bond.calm = 60
				s.go(0.6)
				expect({ size, hero.Bond:Asleep() }).toEqual({ size, true })
				s.c.world:Run(function()
					walker:Pose("wave", 1)
				end)
				s.go(0.4)
				expect({ size, hero.Bond:Asleep() }).toEqual({ size, false })
				s.go(1.6)
				hero.Bond.calm = 60
				s.go(0.2)
				s.ride.speed = 12
				s.go(0.2)
				expect(hero.Bond:Asleep()).toBe(false)
				s.ride.speed = 0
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

		it(
			"is stepped every fourth frame far away, and goes along with her monster in those between",
			function()
				local w = set(true)
				w.away = 120
				w.go(1)
				local hero, steps = w.walker.Hero, 0
				local step = hero.Step
				function hero:Step(dt)
					steps += 1
					return step(self, dt)
				end
				w.ride.speed = 60 -- two studs a frame
				w.go(1)
				steps = 0
				local last, most, n = nil, 0, 0
				w.go(1, function()
					local now = w.critter.place:PointToObjectSpace(hero.Parts[1].Position)
					most = math.max(most, if last then (now - last).Magnitude else 0)
					last, n = now, n + 1
				end)
				expect(steps <= n / 3).toBe(true)
				expect(most).toBeLessThan(0.4)
			end
		)

		it("rides in a film too, where there is no walker and somebody else counts the time", function()
			local s = set()
			local hero
			local ride = { critter = s.critter, size = 1, speed = 0, full = 60 }
			s.c.world:Run(function()
				local Hero = s.c:require(s.c.core.Hero)
				hero = Hero.New({ look = s.look, own = true, now = true })
				hero.Laid = true
			end)
			local place, flew = nil, false
			-- A camera looks at them, as in a film: a monster nobody sees has no body. And she is made in her own time.
			s.go(1)
			for _ = 1, 100 do
				if hero and hero:Ready() then
					break
				end
				s.go(0.1)
			end
			if not hero then
				error("she was never made: " .. table.concat(s.c:Problems(), " | "))
			end
			local function film(seconds: number)
				for _ = 1, math.ceil(seconds / FRAME) do
					s.c:Advance(FRAME, FRAME)
					s.c.world:Run(function()
						place = hero:Rides(ride, FRAME)
						hero:Step(FRAME)
					end)
					flew = flew or hero.Bond.Flying ~= nil
				end
			end
			local function off(): number
				local frame = s.Fur.frame(s.critter, s.Fur.of("mossbun", ride.size + 1))
				return (hero._place.Position - frame.Position).Magnitude / hero._k
			end
			film(1)
			expect(place ~= nil).toBe(true)
			expect(flew).toBe(false)
			expect(off()).toBeLessThan(0.6)
			s.size(2)
			ride.size = 2
			film(1.6)
			expect(flew).toBe(true)
			expect(hero.Bond.Flying).toBe(nil)
			expect(off()).toBeLessThan(2.4)
			s.c.world:Run(function()
				expect(hero:Rides(nil, FRAME)).toBe(nil)
				expect(hero.Bond).toBe(nil)
				hero:Step(FRAME)
				hero:Destroy()
				s.walker:Destroy()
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

		it(
			"has her trail only when she really goes: a monster that stands has no clothes-line in the picture",
			function()
				local s = set()
				local worn, trails = s.walker._worn, nil
				local step = worn.Step
				worn.Step = function(self, dt, now)
					trails = now.trails
					return step(self, dt, now)
				end
				s.go(0.3)
				expect(trails).toBe(false)
				-- And on the lowest quality her hair swings in every second picture, however near she is.
				local Worn = s.c:require(s.c.core.Hero).Worn
				local quality = Worn.Quality
				expect(type(s.walker.Hero.Half)).toBe("boolean")
				Worn.Quality = function()
					return 1
				end
				s.go(0.1)
				expect(type(s.walker.Hero.Half)).toBe("number")
				Worn.Quality = quality
				s.ride.speed = 14 -- it walks
				s.go(0.3)
				expect(trails).toBe(false)
				s.ride.speed = 50 -- it runs
				s.go(0.3)
				expect(trails).toBe(true)
				s.ride.speed, s.ride.air = 5, true
				s.go(0.2)
				expect(trails).toBe(true)
				s.c.world:Run(function()
					s.walker:Destroy()
					s.critter:Destroy()
				end)
				expect(s.c:Problems()).toEqual({})
			end
		)

		it("shows a star over a friend on a hill who is too far away to be seen", function()
			local s = set()
			local V3 = s.g.Vector3
			s.c.world:Run(function()
				local star = s.c:require(s.c.core.Hero.Star).new(s.c.world.workspace)
				local at, eye = V3.new(0, 96, 0), V3.new(600, 10, 0)
				for _ = 1, 60 do
					star:Step(FRAME, at, eye)
				end
				expect(star.part.Transparency).toBe(0)
				expect(star.part.Size.X > 4 and star.part.Size.X < 9).toBe(true)
				expect(star.part.Position.Y > at.Y + 8).toBe(true)
				-- Near enough to see her, and when she comes down: nothing is left of it.
				for _ = 1, 60 do
					star:Step(FRAME, at, V3.new(40, 96, 0))
				end
				expect(star.part.Transparency).toBe(1)
				for _ = 1, 60 do
					star:Step(FRAME, at, eye)
				end
				star:Step(FRAME, nil, eye)
				expect(star.part.Transparency).toBe(1)
				star:Destroy()
				s.walker:Destroy()
				s.critter:Destroy()
			end)
			expect(s.c:Problems()).toEqual({})
		end)
	end)
end
