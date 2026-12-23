-- HeroStudio, the stage on the plaza: one at a time, the row, hearts that cannot be farmed, somebody who leaves.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("HeroStudio", "Config")

	describe("HeroStudio show", function()
		it("one turns, the next one waits, and gets the place when she steps down or leaves", function()
			local h = t.TestKernel.new({
				systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "hero_studio" },
			})
			local a, b, c = h:Join(), h:Join(), h:Join()
			local function stage()
				return h.kernel.State and h:Client(c).global.HeroStudio.stage
			end
			expect(h:Call(a, "HeroStudio.Show", { on = true })).toEqual({ place = 1 })
			expect(h:Call(b, "HeroStudio.Show", { on = true })).toEqual({ place = 2 })
			h:Advance(2)
			expect(h:Call(b, "HeroStudio.Show", { on = true })).toEqual({ place = 2 })
			expect(stage().user).toBe(a.UserId)
			expect(stage().line).toBe(1)
			expect(h:Call(c, "HeroStudio.Love", { user = a.UserId })).toEqual({ hearts = 1 })
			h:Advance(2)
			expect(h:Reject(c, "HeroStudio.Love", { user = a.UserId })).toContain("tomorrow")
			expect(h:Reject(a, "HeroStudio.Love", { user = a.UserId })).toContain("others")
			expect(h:Reject(c, "HeroStudio.Love", { user = b.UserId })).toContain("empty")
			expect(h:Section(a, "HeroStudio").loved).toBe(1)
			expect(h:Reject(c, "HeroStudio.Shine")).toContain("empty")
			expect(h:Reject(a, "HeroStudio.Shine")).toContain("awakening")
			h:Advance(Config.SHOW)
			expect(stage().user).toBe(b.UserId)
			h:Leave(b)
			h:Advance(2)
			expect(stage()).toBe(false)
		end)

		it("the awakening is for everybody, and not every second", function()
			local h = t.TestKernel.new({
				systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "hero_studio" },
			})
			local a = h:Join()
			local Look = t.Shared("HeroStudio", "Look")
			h:System("HeroStudio"):Give(a, "awakening/starstorm", "test")
			local look = Look.first(1)
			look.wear.awakening = "starstorm"
			h:Call(a, "HeroStudio.Save", { outfit = 1, code = Look.code(look) })
			h:Call(a, "HeroStudio.Show", { on = true })
			h:Call(a, "HeroStudio.Shine")
			h:Advance(2)
			expect(h:Reject(a, "HeroStudio.Shine")).toContain("Breathe")
			h:Advance(Config.SHINE)
			h:Call(a, "HeroStudio.Shine")
		end)
	end)
end
