--[[
	Played: kinds on a phone in the real game: it stands there, is played by its hints to its feast, and goes without a trace.
		require("./Played")(t, { { task, stars it pays, asked first? } })      asked: it begins with a touch of its sign
]]
return function(t, rows)
	local describe, it, expect = t.describe, t.it, t.expect
	local phone = require("./Phone")(t)
	local FRAME = 1 / 20
	local Config = {}
	for _, place in t.Shared("Tasks", "Rules").places() do
		Config[place.id] = place
	end

	describe("Played on a phone by its hints", function()
		for _, row in rows do
			local task, stars, asked = row[1], row[2], row[3]
			it(task, function()
				local place = Config[task]
				local r, c = phone(3, place.x + 12, place.z)
				expect({ task, r:View(task) ~= nil }).toEqual({ task, true })
				local before, solved, own = r:Stars(), false, false
				if asked then
					r:Ask(task)
					c:Advance(1, FRAME)
					own = not not c:Store("session.Tasks.now") -- false: a game for everybody
				end
				for _ = 1, 500 do
					solved = r:Follow(task) or own and not c:Store("session.Tasks.now")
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
