-- Flight, client: with a hero studio the player's own hero flies, and whoever else is in the air is a hero too.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local phone = require("./Phone")(t)

	local function start()
		local h = t.TestKernel.new({
			systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "hero_studio" },
		})
		local p = h:Join()
		h:System("Pets"):Welcome(p, "staticat")
		local c = t.ClientHarness.new(h, p, {
			clients = { "flight", "hero_studio" },
			viewport = t.Roblox.Vector2.new(568, 320),
		})
		c:Advance(0.5)
		return h, p, c, c.kernel:Get("Flight")
	end

	describe("Flight client, the hero", function()
		it("flies in her own clothes, looks at the egg, and is gone after the landing", function()
			local h, p, c, flight = start()
			local studio = c.kernel:Get("HeroStudio")
			local Hero = c:require(c.world.game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
			c:Advance(3, 1 / 15)
			expect(Hero.Make.ready(studio:Look())).toBe(true) -- made before anybody jumps
			local before = #c.world.workspace.Flight:GetDescendants()
			local plan, ended = phone.launch(h, p, c, flight, { seconds = phone.SHORT, nest = false })
			phone.answer(c, flight, plan)
			local hero, looked, after = nil, false, nil
			phone.play(c, flight, plan, {
				each = function(now)
					hero = hero or now.flyer.Hero
					looked = looked or (now.phase == "gift" and now.flyer.Hero._at ~= nil)
					if now.phase == "dive" then
						after = now.flyer.Hero._at
					end
					return 0
				end,
			})
			expect(hero ~= nil).toBe(true)
			expect(looked).toBe(true)
			expect(after).toBe(nil)
			expect(#ended).toBe(1)
			expect(#c.world.workspace.Flight:GetDescendants() <= before).toBe(true)
			expect(c:Problems({ "left out" })).toEqual({})
		end)

		it("another player in the air is a hero, and a broken hero leaves the doll", function()
			local h, _, c, flight = start()
			local Hero = c:require(c.world.game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
			local made, real = {}, Hero.Flyer
			Hero.Flyer = function(options)
				table.insert(made, options)
				return real(options)
			end
			local other = h:Join()
			h:System("Pets"):Welcome(other, "staticat")
			c:Advance(0.5)
			assert(
				h:System("Flight")
					:Fly(other, { by = "jump", base = 180, jumpers = { "staticat" }, crew = {} })
			)
			h.kernel.State:FlushAll()
			c:Advance(1, 1 / 20)
			expect(#made).toBe(1)
			expect(made[1].own).toBe(false)
			expect(made[1].look ~= nil).toBe(true)
			local studio = c.kernel:Get("HeroStudio")
			studio.Look = function()
				error("broken look")
			end
			local flyer
			c.world:Run(function()
				flyer = flight:Flyer()
			end)
			expect(flyer.Hero).toBe(nil)
			expect(flyer.Doll ~= nil).toBe(true)
			flight:Release()
		end)
	end)
end
