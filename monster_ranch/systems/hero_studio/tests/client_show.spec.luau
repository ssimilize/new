-- The stage on the plaza through the buttons: up, a heart from somebody else, down by walking away.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local CFrame = t.Roblox.CFrame
	local start, FRAME = require("./lib/Client")(t)

	describe("HeroStudio client, the stage", function()
		it("only near by; one shows the hero, others give a heart, walking away makes room", function()
			local Spots = t.Shared("HeroStudio", "Spots")
			local w = start({ clients = { "pets", "ranch", "seesaw", "flight", "rides", "hero_studio" } })
			local q = w.h:Join()
			local save = w.h:Section(w.p, "HeroStudio")
			save.first = true
			w.c.character:PivotTo(Spots.STAGE * CFrame.new(0, 3, 900))
			w.c.world.workspace.CurrentCamera.CFrame = Spots.STAGE * CFrame.new(0, 9, 900)
			w.c:Advance(0.2, FRAME)
			expect(w.c.world.workspace:FindFirstChild("HeroShow") == nil).toBe(true)
			w.c.character:PivotTo(Spots.STAGE * CFrame.new(0, 3, 10))
			w.c:Advance(0.6, FRAME)
			expect(w.c.world.workspace:FindFirstChild("HeroShow") ~= nil).toBe(true)
			expect(w.c:IsShown(w.find("HeroShowButtons"))).toBe(true)
			expect(w.c:IsShown(w.find("ShowLove"))).toBe(false)
			local me = w.find("ShowMe")
			local at, size = me.AbsolutePosition, me.AbsoluteSize
			expect(size.X >= 40 and size.Y >= 40).toBe(true)
			expect(at.X >= 0 and at.X + size.X <= 568 and at.Y >= 0 and at.Y + size.Y <= 130).toBe(true)
			w.click("ShowMe", 0.8)
			local stage = w.h:Client(w.p).global.HeroStudio.stage
			expect(stage.user).toBe(w.p.UserId)
			w.h:Call(q, "HeroStudio.Love", { user = w.p.UserId })
			w.c:Advance(0.6, FRAME)
			expect(save.loved).toBe(1)
			w.click("ShowMe", 0.8)
			w.h:Advance(1)
			expect(w.h:Client(w.p).global.HeroStudio.stage).toBe(false)
			w.h:Call(q, "HeroStudio.Show", { on = true })
			w.c:Advance(0.6, FRAME)
			w.click("ShowLove", 0.8)
			expect(w.h:Section(q, "HeroStudio").loved).toBe(1)
			w.click("ShowMe", 0.8)
			w.c.character:PivotTo(Spots.STAGE * CFrame.new(0, 3, 60))
			w.c:Advance(1, FRAME)
			expect(w.find("HeroShowButtons") == nil).toBe(true)
			expect(w.h:Client(w.p).global.HeroStudio.stage.line).toBe(0)
			w.c.character:PivotTo(Spots.STAGE * CFrame.new(0, 3, 900))
			w.c.world.workspace.CurrentCamera.CFrame = Spots.STAGE * CFrame.new(0, 9, 900)
			w.c:Advance(0.4, FRAME)
			expect(w.c.world.workspace:FindFirstChild("HeroShow") == nil).toBe(true)
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)

		it(
			"a gift of another system is told, and the button asks who one is if the opening did not",
			function()
				local w = start({})
				w.h:System("HeroStudio"):Give(w.p, "pose/float", "season")
				w.c:Advance(0.4, FRAME)
				expect(w.c:HasText("New for your hero: Light as air")).toBe(true)
				expect(w.c:IsShown(w.find("HeroStudioButton"))).toBe(false)
				w.save.throws = 1
				w.h.kernel.State:Dirty(w.p, { "profile", "HeroStudio" })
				w.c:Advance(0.4, FRAME)
				w.click("HeroStudioButton", 0.8)
				expect(w.Router:IsOpen("HeroStudio.First")).toBe(true)
				expect(w.c:Problems({ "left out" })).toEqual({})
			end
		)
	end)
end
