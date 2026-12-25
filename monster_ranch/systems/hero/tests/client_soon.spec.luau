-- Whoever plays is there soon: her light version first, a tenth of the work, and the fine one takes its place while she is worn (Hero:Look).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local lib = require("./lib/Client")(t)

	describe("Hero, there soon", function()
		it("wears her light version until the fine one is made, and lets go of it", function()
			local c, Hero, Looks = lib.client()
			local plain = table.clone(Looks.storm)
			plain.pieces = {}
			local worn = {}
			local wear = Hero._wear
			Hero._wear = function(hero, template, face)
				table.insert(worn, { key = template.key, triangles = template.triangles })
				return wear(hero, template, face)
			end
			local options =
				{ look = plain, own = true, sheet = 256, stage = c.kernel.Core.Stage, now = false }
			local hero = lib.make(c, Hero, options)
			for _ = 1, 600 do
				if #worn == 2 then
					break
				end
				lib.run(c, hero, 0.1)
				assert(hero:Ready() and hero.Parts[1].Parent == hero.Model, "she was gone in between")
			end
			lib.run(c, hero, 0.5)
			expect(#worn).toBe(2)
			expect(worn[1].key).toBe("farLive")
			expect(worn[2].key).toBe("nearLive")
			expect(worn[2].triangles > worn[1].triangles).toBe(true)
			expect(hero._template.key).toBe("nearLive")
			-- The same look once more is nothing new.
			local part = hero.Parts[1]
			c.world:Run(function()
				hero:Look(plain)
			end)
			lib.run(c, hero, 0.3)
			expect(hero.Parts[1]).toBe(part)
			expect(c:Problems()).toEqual({})
		end)

		it("goes straight to other clothes when they are put on in between", function()
			local c, Hero, Looks = lib.client()
			local plain, other = table.clone(Looks.storm), table.clone(Looks.storm)
			plain.pieces, other.pieces = {}, {}
			local hero = lib.make(
				c,
				Hero,
				{ look = plain, own = true, sheet = 256, stage = c.kernel.Core.Stage, now = false }
			)
			c.world:Run(function()
				hero:Look(other)
			end)
			for _ = 1, 600 do
				lib.run(c, hero, 0.1)
				if hero._template.key == "nearLive" then
					break
				end
			end
			expect(hero._template.key).toBe("nearLive")
			lib.run(c, hero, 2)
			expect(hero._template.look == Hero.Make.shape(other)).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
