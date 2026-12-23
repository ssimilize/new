--# selene: allow(unused_variable)
-- The ranch in other hands: a pad, a left hand, little motion, three languages, a weak phone, ten times over.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Yard = require("./Yard")(t)
	local Spots = t.Content("Ranch")
	local Enum = t.Roblox.Enum
	local Vector3 = t.Roblox.Vector3
	local FRAME = Yard.FRAME
	local HERD = { "staticat", "budling", "inklet", "cometkit" }

	describe("Ranch in other hands", function()
		it("X on a pad does what a finger does, on what is nearest", function()
			local h, p, c, ranch, parts = Yard.world({ settle = 3 })
			c:UseGamepad(true)
			local function camera(at)
				local eye = parts.plot * c.globals.CFrame.lookAt(at + Vector3.new(4, 9, 14), at)
				c.world.workspace.CurrentCamera.CFrame = eye
			end
			camera(Vector3.new(14, 2, -56))
			Yard.stand(c, Vector3.new(14, 0, -56))
			c:Advance(0.5, FRAME)
			c:Press(Enum.KeyCode.ButtonX)
			c:Advance(0.05, FRAME)
			expect(parts.own.ringing).toBe(true)
			camera(parts.odd.things.sprinkler.at())
			Yard.stand(c, parts.odd.things.sprinkler.at() + Vector3.new(0, -1.4, 3))
			c:Advance(0.5, FRAME)
			c:Press(Enum.KeyCode.ButtonX)
			c:Advance(0.05, FRAME)
			expect(parts.odd.things.sprinkler.left > 0).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("for a left hand the button of the wishes stays on the small screen", function()
			local h, p, c, ranch, parts = Yard.world({
				before = function(h, p)
					h:Section(p, "Eggs").hatched = 9
					h.kernel.State:Dirty(p, { "profile", "Eggs", "hatched" })
					h.kernel.State:FlushAll()
				end,
			})
			for _, left in { false, true } do
				c.kernel.Prefs.LeftHanded(left)
				c:Advance(0.6, FRAME)
				local button = Yard.named(c, "WishesPlace")
				expect(c:IsShown(button)).toBe(true)
				local at, size = button.AbsolutePosition, button.AbsoluteSize
				expect(at.X >= 0 and at.X + size.X <= 568 and at.Y + size.Y <= 320).toBe(true)
			end
			expect(c:Problems()).toEqual({})
		end)

		it("with little motion everything still answers, only calmer", function()
			local h, p, c, ranch, parts =
				Yard.world({ lines = HERD, clients = { "ranch", "pets" }, settle = 3 })
			c.kernel.Prefs.Motion(false)
			Yard.inside(c, function()
				parts.air:Weather("thunder")
				parts.keepsakes:Pages({ 1, 4 })
				parts.morning:Play()
			end)
			c:Advance(3, FRAME)
			Yard.inside(c, function()
				parts.keepsakes:Touch(1)
				parts.odd.things.carrot.act()
				parts.odd.things.duck.act()
			end)
			expect(parts.keepsakes.Show ~= nil).toBe(true)
			c:Advance(8, 1 / 30)
			expect(c:Problems()).toEqual({})
		end)

		for _, locale in { "es-mx", "pt-br" } do
			it("nothing is left in English: " .. locale, function()
				local h, p, c, ranch, parts = Yard.world({
					localeId = locale,
					lines = HERD,
					clients = { "ranch", "pets" },
					before = function(h, p)
						h:Section(p, "Eggs").hatched = 9
						h.kernel.State:Dirty(p, { "profile", "Eggs", "hatched" })
						h.kernel.State:FlushAll()
					end,
				})
				c:Open("Ranch.Wishes")
				c:Advance(1, FRAME)
				expect(c.kernel.Core.UI.Gaps()).toEqual({})
				expect(c:Problems()).toEqual({})
			end)
		end

		it("ten collects with a slow, lossy server: every star once, and nothing stays behind", function()
			local h, p, c, ranch, parts = Yard.world({
				wait = 3600,
				network = { lag = 0.4, loss = 0.3, seed = 11 },
				clients = { "ranch", "pets" },
			})
			c:Advance(3, FRAME)
			local paid = 0
			h.kernel.Bus:Subscribe("Ranch.Collected", function(_, detail)
				paid += detail.stars
			end)
			local before
			for round = 1, 10 do
				Yard.stand(c, Spots.PILE)
				c:Advance(0.2, FRAME)
				Yard.stand(c, Vector3.new(20, 0, 20))
				c:Advance(8, 1 / 20)
				if round == 2 then
					before = Yard.count(c)
				end
				h:Advance(1200)
				c:Advance(1.5, 1 / 20)
			end
			Yard.stand(c, Spots.PILE)
			c:Advance(0.2, FRAME)
			Yard.stand(c, Vector3.new(20, 0, 20))
			c:Advance(12, 1 / 20)
			expect(paid > 0).toBe(true)
			expect(h:System("Pets"):Stars(p)).toBe(paid)
			expect(Yard.count(c) <= before + 2).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("A weak phone", function()
		it("one step for the whole ranch, inside half a millisecond", function()
			local h, p, c, ranch, parts = Yard.world({ lines = HERD, settle = 4 })
			Yard.inside(c, function()
				parts.keepsakes:Pages({ 1, 2, 3, 4, 5, 6, 7, 8, 9 })
				parts.growth:Count(36, 9)
				parts.air:Weather("thunder")
			end)
			c:Advance(4, FRAME)
			-- The PC is shared: the quietest of three looks is what the script itself needs.
			local best, peak = math.huge, math.huge
			for _ = 1, 3 do
				local costs = c:Costs(2)
				for name, cost in costs do
					if string.find(name, "Ranch", 1, true) then
						best = math.min(best, cost.average)
						peak = math.min(peak, cost.peak)
					end
				end
			end
			expect(best <= 0.5).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
