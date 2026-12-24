-- Every kind without a spec of its own, on a phone in the real game: it stands there, is played to its feast, and goes without a trace.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Real = require("./Real")
	local FRAME = 1 / 20
	local SOLVED = {
		-- task, stars it pays, asked first?
		{ "round_dog", 135, true },
		{ "snore", 100, false },
		{ "snail_scale", 60, false },
		{ "goose_crossing", 200, false },
		{ "bale_cork", 100, false },
		{ "lost_prints", 400, false },
	}

	describe("Played on a phone by its hints", function()
		for _, row in SOLVED do
			local task, stars, asked = row[1], row[2], row[3]
			it(task, function()
				local h = t.TestKernel.new({ systems = Real.SERVER })
				local p = h:Join()
				Real.ready(h, p)
				local c = t.ClientHarness.new(h, p, {
					clients = Real.CLIENT,
					viewport = t.Roblox.Vector2.new(568, 320),
				})
				c:Advance(1, FRAME)
				local r = Real.new(h, c, p, 3)
				local place = r.Tasks:Place(task)
				r:Go(place.x + 12, place.z)
				c:Advance(1.5, FRAME)
				expect({ task, r:View(task) ~= nil }).toEqual({ task, true })
				local before, solved = r:Stars(), false
				if asked then
					r:Ask(task)
					c:Advance(1, FRAME)
				end
				for _ = 1, 500 do
					solved = r:Follow(task)
					if solved then
						break
					end
					c:Advance(0.25, FRAME)
				end
				expect({ task, solved }).toEqual({ task, true })
				c:Advance(1.5, FRAME)
				expect(r:Stars() - before).toBe(stars)
				r:Go(-900, 900)
				c:Advance(2, FRAME)
				expect(r:View(task)).toBeNil()
				expect(c:Problems()).toEqual({})
			end)
		end
	end)
end
