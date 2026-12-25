-- Found by reading (previews/reports/inputs.md, 25 Dec): the one prompt hangs over its thing wherever that is on the glass, also in the lower
-- left corner, where the thumb walks. It keeps clear of the ladder, the flags and the map, not of the walking thumb (hud, World: frame(), uses
-- tools.thumb() and tools.taken(); tools.fingers() is asked for the pins only). So a thumb that sets out to walk presses it.
-- "control" is green; the other is red until the fault is mended. Whoever mends it may take it along.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("../../systems/odd/tests/Phone")
	local Vector2, Vector3 = t.Roblox.Vector2, t.Roblox.Vector3
	local FRAME = 1 / 30
	local THUMB = Vector2.new(72, 245) -- where a left thumb comes down, on the whole glass of 568 x 320

	-- A thing on the grass that lies at this point of the glass, with a prompt; what is pressed when a thumb comes down on THUMB?
	local function boot(point: any)
		local r = Phone.boot(t)
		r:Go(r:Meadow())
		r.c:Advance(1.5, FRAME)
		local feet = r.c.kernel:Get("Mount"):Place().Position
		local camera = r.c.world.workspace.CurrentCamera
		-- the prompt hangs 3 studs over it: where the ray through this point is so high over the grass
		local ray = camera:ViewportPointToRay(point.X, point.Y)
		expect(ray.Direction.Y < 0).toBe(true)
		local best = ray.Origin
			+ ray.Direction * ((feet.Y + 3 - ray.Origin.Y) / ray.Direction.Y)
			- Vector3.new(0, 3, 0)
		local pressed = { n = 0 }
		r.c.world:Run(function()
			r.c.kernel:Get("Hud"):Offer("inputs", {
				icon = "gift",
				x = best.X,
				y = best.Y,
				z = best.Z,
				reach = 80,
				order = 99,
				fn = function()
					pressed.n += 1
				end,
			})
		end)
		r.c:Advance(1.5, FRAME)
		expect(r.c.playerGui:FindFirstChild("Offer", true) ~= nil).toBe(true)
		return r, pressed
	end
	-- positions on the glass are told below Roblox's bar
	local function thumb(r)
		local inset = r.c.world.game:GetService("GuiService"):GetGuiInset()
		local finger = r.c:Finger(THUMB - Vector2.new(0, inset.Y))
		r.c:Advance(0.1, FRAME)
		finger:Up()
		r.c:Advance(0.2, FRAME)
	end

	describe("The prompt and the thumb that walks", function()
		it("control: a thing in the middle, and the thumb presses nothing", function()
			local r, pressed = boot(Vector2.new(284, 170))
			thumb(r)
			expect(pressed.n).toBe(0)
			r:Offer()
			expect(pressed.n).toBe(1)
		end)

		it("a thing lower left, and the thumb that sets out to walk presses nothing either", function()
			local r, pressed = boot(Vector2.new(72, 272))
			thumb(r)
			local at = r.c.playerGui:FindFirstChild("Offer", true).AbsolutePosition
			local what = if pressed.n == 0
				then "nothing"
				else string.format("the prompt, whose corner is at %.0f, %.0f", at.X, at.Y)
			expect(what).toBe("nothing")
		end)
	end)
end
