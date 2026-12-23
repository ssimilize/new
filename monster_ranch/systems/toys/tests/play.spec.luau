-- Toys on the grass, with one thumb on a small phone: throwing, fetching, feeding, luring.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local FRAME = World.FRAME
	local Vector3 = t.Roblox.Vector3
	local DecorRules = t.Shared("Decor", "Rules")
	local Foods = t.Content("Foods")

	-- A short touch on this place of the plot.
	local function touch(c, spot, to)
		local finger = c:Finger(World.finger(c, spot))
		c:Advance(0.15, FRAME)
		if to then
			for _ = 1, 5 do
				finger:Move(World.finger(c, if type(to) == "function" then to() else to))
				c:Advance(FRAME, FRAME)
			end
		end
		finger:Up()
	end
	local function play(c, toys, kind, id)
		World.inside(c, function()
			toys:Play(kind, id)
		end)
		c:Advance(2.5, FRAME)
	end
	local function until_(c, seconds, fn)
		for _ = 1, seconds * 5 do
			c:Advance(0.2, FRAME)
			if fn() then
				return true
			end
		end
		return false
	end

	describe("Toys: in the hand", function()
		it("a ball flies where the finger was and a pet brings it back", function()
			local _, _, c, toys, parts = World.start()
			local fetched, threw = World.heard(c, "Toys.Fetched"), World.heard(c, "Toys.Threw")
			play(c, toys, "toy", "toon_ball")
			expect(parts.hand.thing ~= nil).toBe(true)
			local goal = parts.hand.look + Vector3.new(6, 0, 10)
			touch(c, goal)
			c:Advance(FRAME, FRAME)
			expect(#threw).toBe(1)
			local ball = parts.hand.game.balls[1]
			expect((ball.path.hops[1].to - Vector3.new(goal.X, 1, goal.Z)).Magnitude < 1.5).toBe(true)
			c:Advance(0.8, FRAME)
			expect(parts.hand.thing ~= nil).toBe(true)
			expect(until_(c, 14, function()
				return #fetched > 0
			end)).toBe(true)
			World.clean(c)
		end)

		it("she eats, she loves, she refuses; the first love brings a heart", function()
			local h, p, c, toys, parts = World.start({ lines = { "staticat" } })
			local ate = World.heard(c, "Toys.Ate")
			local love = DecorRules.favourite("staticat")
			h:System("Worlds"):Reach(p, 5000)
			h:System("Pets"):AddHearts(p, "staticat", 0)
			local no
			for _, food in Foods.List do
				if DecorRules.taste("staticat", food.id) == "no" then
					no = food.id
				end
			end
			for index, food in { love, no } do
				play(c, toys, "food", food)
				local member = parts.hand.crew.all.staticat
				expect(member ~= nil).toBe(true)
				until_(c, 8, function()
					return parts.hand.crew.time >= member.busy
				end)
				touch(c, parts.hand.look + Vector3.new(-2, 1, -3), function()
					return member:At() + Vector3.new(0, member.body.height / 2, 0)
				end)
				expect(until_(c, 4, function()
					return #ate == index
				end)).toBe(true)
				expect(ate[index][2]).toBe(food)
				c:Advance(4, FRAME)
			end
			expect(ate[1][3]).toBe("love")
			expect(ate[2][3]).toBe("no")
			expect(h:Section(p, "Decor").loved.staticat).toBe(love)
			World.clean(c)
		end)

		it("a feather and a spot of light are hunted", function()
			local _, _, c, toys, parts = World.start()
			local fetched = World.heard(c, "Toys.Fetched")
			for _, id in { "plush_feather", "film_spot" } do
				local before = #fetched
				play(c, toys, "toy", id)
				touch(c, parts.hand.look + Vector3.new(0, 0, 5), parts.hand.look + Vector3.new(8, 0, 8))
				expect(until_(c, 15, function()
					return #fetched > before
				end)).toBe(true)
			end
			World.clean(c)
		end)

		it(
			"the seesaw calls: everything is put away in this frame, and nothing is left after ten rounds",
			function()
				local _, _, c, toys, parts = World.start()
				local function round(id)
					play(c, toys, "toy", id)
					touch(c, parts.hand.look + Vector3.new(3, 0, 8))
					c:Advance(0.6, FRAME)
					World.inside(c, function()
						c.kernel.Core.UI.Hud:Mode("show")
					end)
					expect(parts.hand.On()).toBe(false)
					expect(next(parts.hand.crew.all)).toBe(nil)
					World.inside(c, function()
						c.kernel.Core.UI.Hud:Mode("ranch")
					end)
					c:Advance(1.5, FRAME)
				end
				for _, id in { "toon_ball", "toon_disc", "plush_feather", "film_spot" } do
					round(id)
				end
				c:Advance(6, FRAME)
				local before = World.count(c)
				for index = 1, 10 do
					round(({ "toon_ball", "toon_disc", "plush_feather", "film_spot" })[index % 4 + 1])
				end
				c:Advance(6, FRAME)
				expect(World.count(c) <= before + 6).toBe(true)
				World.clean(c)
			end
		)

		it("playing costs little", function()
			local _, _, c, toys, parts =
				World.start({ lines = { "staticat", "cindlet", "budling", "mudpuff" } })
			play(c, toys, "toy", "toon_ball")
			touch(c, parts.hand.look + Vector3.new(3, 0, 8))
			local mean
			for name, cost in c:Costs(3, FRAME) do
				if string.find(tostring(name), "Toys", 1, true) then
					mean = cost.average
				end
			end
			expect(if mean and mean < 1 then "" else "a frame costs " .. tostring(mean)).toBe("")
		end)
	end)
end
