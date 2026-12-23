-- Temple of the Winds: at most three flashes a second on the way up and home, and none with reduced motion (core/tests/lib/Flashes.luau).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local dressed = require("./Dressed")(t)
	local Flashes = require("../../../core/tests/lib/Flashes")
	local PLACE = 3

	local function fly(down: boolean, motion: boolean): (number, number, string)
		local c, Stack, Sky = dressed(PLACE)
		c.kernel.Prefs.Motion(motion)
		local plot, C = Sky.plot(1), t.Roblox.CFrame.new
		local way = Sky.way({
			from = (plot * C(20, 6, -34)).Position,
			to = (plot * C(38, 1, 2)).Position,
			top = 5.4,
		})
		if down then
			way:Rocket(5.45)
		end
		Stack:On(way, down)
		Stack:Show(if down then PLACE - 0.05 else PLACE - 0.9, 0)
		for _ = 1, 200 do
			c.world:Frame(1 / 60)
		end
		local from = if down then way:Falling(PLACE + 1) else way:Crossing(PLACE)
		local till = if down then way:Falling(PLACE) else way:Crossing(PLACE + 1)
		local pack = Stack._packs.temple
		local place = Stack._rows[PLACE].place
		local gate = if down then till else from
		local camera, flashes, through = c.world.workspace.CurrentCamera, Flashes(c), false
		for at = from - 1, till + 0.6, 1 / 30 do
			local here = if down then way:Down(at) else way:Up(at)
			camera.CFrame = here * C(0, 3, 22)
			Stack:Show(if down then way:DownZ(at) else way:UpZ(at), at)
			if not through and at >= gate then
				through = true
				pack.Burst(place, here, not down)
			end
			c.world:Frame(1 / 30)
			flashes.Step(1 / 30)
		end
		expect(through).toBe(true)
		local worst, all, what = flashes.Stop()
		expect(table.concat(c:Problems(), "; ")).toBe("")
		return worst, all, what
	end

	describe("Temple of the Winds, flashes", function()
		for _, down in { false, true } do
			it("three a second at most, on the way " .. (if down then "home" else "up"), function()
				local worst, all, what = fly(down, true)
				print(
					string.format(
						"Temple of the Winds, %s: %d in the worst second, %d in all: %s",
						if down then "home" else "up",
						worst,
						all,
						what
					)
				)
				expect(all > 0).toBe(true) -- the count itself works
				expect(if worst <= 3 then "fine" else worst .. ": " .. what).toBe("fine")
			end)
			it("none with reduced motion, on the way " .. (if down then "home" else "up"), function()
				local _, all, what = fly(down, false)
				expect(if all == 0 then "none" else what).toBe("none")
			end)
		end
	end)
end
