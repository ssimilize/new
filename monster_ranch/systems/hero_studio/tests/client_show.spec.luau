-- The stage on the plaza through the buttons: up, filmed, a heart from somebody else, down by the button and by walking off.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local CFrame = t.Roblox.CFrame
	local start, FRAME = require("./lib/Client")(t)

	describe("HeroStudio client, the stage", function()
		it("a hero that is still being made: the player stays to be seen, and a parcel waits", function()
			local Spots = t.Shared("HeroStudio", "Spots")
			local w = start({ bag = { "wings/starfeather" } })
			local Hero = w.c:require(w.c.localPlayer.PlayerScripts.Core.Hero)
			local ready, made = Hero.Ready, false
			function Hero:Ready()
				return made and ready(self)
			end
			w.h:Section(w.p, "HeroStudio").first = true
			w.c.character:PivotTo(Spots.STAGE * CFrame.new(0, 3, 10))
			w.c:Advance(0.6, FRAME)
			local human = w.c.character:FindFirstChildOfClass("Humanoid")
			local none = t.Roblox.Enum.HumanoidDisplayDistanceType.None
			w.click("ShowMe", 2)
			expect(human.DisplayDistanceType ~= none).toBe(true)
			expect(w.find("ShowDown") == nil).toBe(true)
			made = true
			w.c:Advance(1, FRAME)
			expect(human.DisplayDistanceType).toBe(none)
			w.click("ShowDown", 2.4)
			made = false
			w.Router:Open("HeroStudio.Unpack")
			w.c:Advance(4.5, FRAME)
			expect(w.find("Found") == nil).toBe(true)
			made = true
			w.c:Advance(6, FRAME) -- these wings are rare: their moment comes before the card
			expect(w.find("Found") ~= nil).toBe(true)
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)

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
			local human = w.c.character:FindFirstChildOfClass("Humanoid")
			local names = human.DisplayDistanceType
			local function up()
				w.click("ShowMe", 3)
				-- Filmed from close, and nothing but one button and the hearts on the screen.
				expect(w.c.world.workspace.CurrentCamera.FieldOfView).toBeCloseTo(36, 1)
				local eye = w.c.world.workspace.CurrentCamera.CFrame.Position
				expect((eye - Spots.STAGE.Position).Magnitude < 27).toBe(true)
				expect(w.c:IsShown(w.find("ShowDown"))).toBe(true)
				expect(w.c:HasText("Step down")).toBe(true)
				expect(w.find("HeroShowButtons") == nil).toBe(true)
				expect(w.c:IsShown(w.find("ShowHearts"))).toBe(true)
				expect(human.DisplayDistanceType).toBe(t.Roblox.Enum.HumanoidDisplayDistanceType.None)
			end
			local function down()
				expect(w.find("ShowDown") == nil).toBe(true)
				expect(human.DisplayDistanceType).toBe(names)
				expect(w.c.world.workspace.CurrentCamera.FieldOfView > 50).toBe(true)
			end
			up()
			expect(w.h:Client(w.p).global.HeroStudio.stage.user).toBe(w.p.UserId)
			w.h:Call(q, "HeroStudio.Love", { user = w.p.UserId })
			w.c:Advance(0.5, FRAME)
			local folder = w.c.world.workspace:FindFirstChild("HeroShow")
			-- The cone of light stands behind her, seen from where one looks: before her it bleaches her.
			local cone = folder:FindFirstChild("Cone", true)
			local eye = w.c.world.workspace.CurrentCamera.CFrame.Position
			local flat = t.Roblox.Vector3.new(1, 0, 1)
			local her = ((Spots.STAGE * t.Roblox.CFrame.new(0, 0, 9)).Position - eye) * flat
			local foot = (cone.Attachment1.WorldPosition - eye) * flat
			expect(foot.Magnitude > her.Magnitude + 3).toBe(true)
			expect(w.h:Client(w.p).global.HeroStudio.stage.from).toBe(q.UserId)
			expect(w.find("ShowHearts"):FindFirstChild("Count", true).Text).toBe("1")
			w.c:Advance(1.5, FRAME)
			expect(save.loved).toBe(1)
			w.click("ShowDown", 2.4)
			w.h:Advance(1)
			w.c:Advance(0.4, FRAME)
			expect(w.h:Client(w.p).global.HeroStudio.stage).toBe(false)
			down()
			expect(w.c:IsShown(w.find("ShowMe"))).toBe(true)
			w.h:Call(q, "HeroStudio.Show", { on = true })
			w.c:Advance(0.6, FRAME)
			w.click("ShowLove", 0.8)
			expect(w.h:Section(q, "HeroStudio").loved).toBe(1)
			-- In the row, and away from the stage: the place is somebody else's.
			w.click("ShowMe", 0.8)
			w.c.character:PivotTo(Spots.STAGE * CFrame.new(0, 3, 60))
			w.c:Advance(1, FRAME)
			expect(w.find("HeroShowButtons") == nil).toBe(true)
			expect(w.h:Client(w.p).global.HeroStudio.stage.line).toBe(0)
			-- Up again, and simply walking off.
			w.h:Call(q, "HeroStudio.Show", { on = false })
			w.c.character:PivotTo(Spots.STAGE * CFrame.new(0, 3, 14))
			w.c:Advance(1, FRAME)
			up()
			w.c.character:PivotTo(Spots.STAGE * CFrame.new(7, 3, 14))
			w.c:Advance(1.6, FRAME)
			expect(w.h:Client(w.p).global.HeroStudio.stage).toBe(false)
			down()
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
