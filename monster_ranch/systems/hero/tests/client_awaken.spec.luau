-- The awakening in the client: she wears the light, comes home as she was, and can be skipped in every second.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local lib = require("./lib/Client")(t)
	local client, make, run = lib.client, lib.make, lib.run

	describe("Awakening", function()
		it("awakens, wears the light, and comes home as she was", function()
			local c, Hero, Looks = client()
			local hero =
				make(c, Hero, { look = Looks.storm, own = true, sheet = 256, stage = c.kernel.Core.Stage })
			run(c, hero, 0.2)
			local before = #hero.Model:GetDescendants()
			local show, done
			c.world:Run(function()
				show = hero:Awaken("awakening/starstorm", {
					film = true,
					say = "STARSTORM",
					done = function()
						done = true
					end,
				})
			end)
			run(c, hero, 7.8)
			expect(done).toBe(true)
			expect(show.Awakened).toBe(true)
			c.world:Run(function()
				show:Home()
			end)
			run(c, hero, 3)
			expect(#hero.Model:GetDescendants()).toBe(before)
			expect(c.kernel.Core.Stage.Camera:_top() == nil).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("can be skipped in every second of the show", function()
			local c, Hero, Looks = client()
			local hero =
				make(c, Hero, { look = Looks.storm, own = true, sheet = 256, stage = c.kernel.Core.Stage })
			run(c, hero, 0.2)
			local before = #hero.Model:GetDescendants()
			for _, at in { 0.1, 1.4, 3.2, 4.6 } do
				local show
				c.world:Run(function()
					show = hero:Awaken("awakening/starstorm", { film = true })
				end)
				run(c, hero, at)
				c.world:Run(function()
					show:Skip()
				end)
				expect(show.Done and show.Awakened).toBe(true)
				run(c, hero, 0.3)
				c.world:Run(function()
					show:Home()
				end)
				run(c, hero, 2.4)
				expect(#hero.Model:GetDescendants()).toBe(before)
			end
			expect(c:Problems()).toEqual({})
		end)
	end)
end
