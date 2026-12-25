-- Found by reading (previews/reports/inputs.md, 25 Dec): the pad goes away (empty battery, cable, back to the phone) while its right stick is
-- pushed. The engine then says GamepadDisconnected and nothing more about the stick (Roblox's own PlayerModule sets its sticks to zero on that
-- signal for the same reason); nobody in the game listens to it, so the picture goes round and round until a pad comes back.
-- "control" is green; the other is red until the fault is mended. Whoever mends it may take it along.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("../../systems/odd/tests/Phone")
	local RobloxMock = require("../../scripts/runtime/RobloxMock")
	local Enum, Vector3 = t.Roblox.Enum, t.Roblox.Vector3
	local FRAME = 1 / 30

	local function boot()
		local r = Phone.boot(t)
		r:Go(r:Meadow())
		r.c:Advance(1, FRAME)
		r.c:UseGamepad(true)
		local g = { r = r }
		function g.push(x: number)
			local input = RobloxMock.newInput(r.c.world, {
				KeyCode = Enum.KeyCode.Thumbstick2,
				UserInputType = Enum.UserInputType.Gamepad1,
				UserInputState = if x == 0 then Enum.UserInputState.End else Enum.UserInputState.Change,
				Position = Vector3.new(x, 0, 0),
			})
			local uis = r.c.world.game:GetService("UserInputService")
			RobloxMock.fire(uis, if x == 0 then "InputEnded" else "InputChanged", input, false)
			r.c:Settle()
		end
		-- degrees the picture turns in one second
		function g.turns(): number
			local total, camera = 0, r.c.world.workspace.CurrentCamera
			local was = camera.CFrame.LookVector
			for _ = 1, 30 do
				r.c:Advance(FRAME, FRAME)
				local now = camera.CFrame.LookVector
				total += math.deg(math.acos(math.clamp(was:Dot(now), -1, 1)))
				was = now
			end
			return total
		end
		return g
	end

	describe("A pad that goes away in the middle", function()
		it("control: the stick turns the picture, and let go it stands", function()
			local g = boot()
			g.push(1)
			expect(g.turns() > 30).toBe(true)
			g.push(0)
			g.turns()
			expect(g.turns() < 5).toBe(true)
		end)

		it("unplugged with the stick pushed, the picture stands as well", function()
			local g = boot()
			g.push(1)
			g.turns()
			g.r.c:UseGamepad(false)
			g.turns()
			local still = g.turns()
			expect(if still < 5 then "it stands" else string.format("%.0f degrees a second", still)).toBe(
				"it stands"
			)
		end)
	end)
end
