-- A hero who goes in the middle of her film (its player leaves, a screen closes) keeps neither camera nor light.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local lib = require("./lib/Client")(t)
	local client, make, run = lib.client, lib.make, lib.run

	describe("Awakening, cut short", function()
		it("gives back camera and light when she goes in the middle of her film", function()
			local c, Hero, Looks = client()
			local stage = c.kernel.Core.Stage
			for _, at in { 0.4, 2.2, 4.9 } do
				local hero = make(c, Hero, { look = Looks.storm, own = true, sheet = 256, stage = stage })
				run(c, hero, 0.2)
				local show
				c.world:Run(function()
					show = hero:Awaken("awakening/starstorm", { film = true, say = "STARSTORM" })
				end)
				run(c, hero, at)
				expect(show._take ~= nil).toBe(true)
				c.world:Run(function()
					hero:Destroy()
				end)
				expect(show.Done).toBe(true)
				expect(#stage.Camera._takes).toBe(0)
				for _, push in stage.Light._pushes do
					expect(push.name ~= "awakening" or push.goal == 0).toBe(true)
				end
				expect(show._dark == nil and show._rim == nil and show._title == nil).toBe(true)
			end
			c:Advance(1.5, 1 / 30)
			expect(stage.Camera:_top() == nil).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
