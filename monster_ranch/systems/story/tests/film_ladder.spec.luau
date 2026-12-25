-- The first minute with fingers: the four silhouettes work on Big Mama, one can ride off, and the light one taps is one's own.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Film = require("./Film")(t)
	local world, FRAME = Film.world, Film.FRAME
	local Sizes = t.Content("Big").SIZES

	describe("the first minute", function()
		it("lets her be a kitten, a horse, a house and a hill again, with him on her", function()
			local w = world()
			local big = w.c.kernel:Get("Big")
			big:Tap(0) -- before the third second she is still a picture
			w.until_("ride", 16)
			local reel = w.story:Reel()
			expect(reel.size).toBe(3)
			w.blind = {}
			for _, size in { 0, 2, 1, 3, 0, 3 } do
				big:Tap(size)
				w.until_(nil, 1.6) -- from a hill down to a kitten he falls for more than a second
				expect(reel.size).toBe(size)
				expect(math.abs((reel.mama.height or reel.tall) / Sizes[size + 1].studs - 1) < 0.35).toBe(
					true
				)
				-- Whatever of hers sits beside the way makes room for the eye behind a small one: a duck is larger than a kitten's whole picture.
				local eye = w.c.globals.workspace.CurrentCamera.CFrame.Position
				for _, one in if size < 3 then reel.flock.list else {} do
					if one.state == "sits" and not one.kind.bends then
						expect((one.at - eye).Magnitude > 5 * one.big + 3).toBe(true)
					end
				end
				local up = reel.sits.Y - reel.at.Y
				expect(up > Sizes[size + 1].studs * 0.35 and up < Sizes[size + 1].studs * 1.4).toBe(true)
			end
			expect(w.story:Film()).toBe("ride")
			expect(w.c:Problems()).toEqual({})
			local blind = 0
			for _, long in w.blind do
				blind += long
			end
			if blind > 0.6 then
				expect(w.blind).toEqual({})
			end
		end)

		it("comes to who has ridden off, as a hill again, and gives her the light she taps", function()
			local w = world()
			local big = w.c.kernel:Get("Big")
			w.until_("ride", 16)
			w.push(-1, 0)
			big:Tap(1)
			local time = w.until_("thief", 60)
			expect(time > 36 and time < 41).toBe(true) -- forty seconds after the first picture
			local reel = w.story:Reel()
			expect(reel.size).toBe(3)
			w.push(0, 0)
			w.until_("catch", 12)
			expect(reel.size).toBe(0)
			big:Tap(3) -- not now
			w.c:Advance(0.6, FRAME)
			expect(reel.size).toBe(0)
			-- A finger on the third one: that very one is hers.
			local wanted = reel.loose[3]
			local seen = w.c.globals.workspace.CurrentCamera:WorldToViewportPoint(wanted.at)
			local glass = w.p and w.c.localPlayer.PlayerGui.StoryCatch.Glass
			local Mock = require("../../../scripts/runtime/RobloxMock")
			local bar = w.c.globals.game:GetService("GuiService"):GetGuiInset()
			Mock.fire(glass, "InputBegan", {
				UserInputType = t.Roblox.Enum.UserInputType.Touch,
				Position = t.Roblox.Vector3.new(seen.X - bar.X, seen.Y - bar.Y, 0),
			})
			expect(reel.spark == wanted.thing).toBe(true)
			expect(w.c.localPlayer.PlayerGui:FindFirstChild("StoryCatch")).toBe(nil)
			local _, long = w.until_(nil, 12)
			expect((long.catch or 0) < 1).toBe(true)
			expect(w.c:Problems()).toEqual({})
		end)
	end)
end
