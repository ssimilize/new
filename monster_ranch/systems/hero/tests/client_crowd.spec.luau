-- Somebody else in the crowd: no pictures but her face, and painted clothes as soon as she comes near.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local lib = require("./lib/Client")(t)
	local client, make, run = lib.client, lib.make, lib.run

	describe("Hero, in the crowd", function()
		it("has her colours without pictures, gets them near by and gives them back", function()
			local c, Hero, Looks = client()
			local hero = make(c, Hero, { look = Looks.storm, detail = "crowd", stage = c.kernel.Core.Stage })
			local function pictures(): number
				local n = 0
				for _, part in hero.Parts do
					n += if part:FindFirstChild("Glow") then 1 else 0
				end
				return n
			end
			expect(hero:Ready()).toBe(true)
			expect(pictures()).toBe(1)
			local _, bytes = Hero.Live.kept()
			expect(bytes).toBe(128 * 128 * 4)
			-- What the meshes were made of is let go: it was more than all her pictures.
			for _, group in hero._groups do
				expect({ group.name, group.vertices or group.face or group.ids or false }).toEqual({
					group.name,
					false,
				})
			end
			local crowd, parts = hero._template, #hero.Parts
			c.world:Run(function()
				hero:As("far")
			end)
			c:Advance(12, 0.05)
			run(c, hero, 0.2)
			expect(hero._template ~= crowd).toBe(true)
			expect(#hero.Parts).toBe(parts)
			expect(pictures() > 1).toBe(true)
			-- Back in the same frame: what she wore in the crowd she has kept.
			c.world:Run(function()
				hero:As("crowd")
			end)
			expect(hero._template).toBe(crowd)
			expect(pictures()).toBe(1)
			c.world:Run(function()
				hero:Destroy()
			end)
			c:Advance(25, 0.1)
			expect((select(2, Hero.Live.kept()))).toBe(0)
			expect((select(2, Hero.Make.kept()))).toBe(0)
			expect(c:Problems()).toEqual({})
		end)

		it("gives pictures to the few that one sees large", function()
			local h = t.TestKernel.new({ systems = {} })
			local c = t.ClientHarness.new(h, h:Join(), { noBoot = true, clients = { "hero" } })
			local Crowd = c:require(c.systems.Hero.Crowd)
			local walkers = {}
			for i = 1, 12 do
				local hero = { Own = i == 12, Detail = "crowd", _k = 1 }
				function hero:Ready()
					return true
				end
				function hero:As(detail)
					self.Detail = detail
				end
				local walker = { Hero = hero, far = i * 4 }
				function walker:Away()
					return self.far
				end
				walkers[i] = walker
			end
			local function count(): number
				local n = 0
				for _, walker in walkers do
					n += if walker.Hero.Detail == "far" then 1 else 0
				end
				return n
			end
			c.world:Run(function()
				Crowd.step(1, walkers)
			end)
			expect(count()).toBe(Crowd.MOST)
			expect({ walkers[1].Hero.Detail, walkers[7].Hero.Detail, walkers[12].Hero.Detail }).toEqual({
				"far",
				"crowd",
				"crowd",
			})
			-- Nearly as near as somebody who has them: nobody changes clothes for that.
			walkers[6].far = 19
			c.world:Run(function()
				Crowd.step(1, walkers)
			end)
			expect(walkers[6].Hero.Detail).toBe("crowd")
			for _, walker in walkers do
				walker.far = 200
			end
			c.world:Run(function()
				Crowd.step(1, walkers)
			end)
			expect(count()).toBe(0)
		end)
	end)
end
