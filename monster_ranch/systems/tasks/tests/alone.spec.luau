-- A newcomer with three lights and nobody beside her solves every kind that does not say it wants two (bodies), wherever it lies in the
-- lands of the first release, as its hint says. The look-out wants a hill, eight lights: that is for later, or for somebody who lends.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Config = t.Shared("Tasks", "Config")
	local ASKED = {
		bridge = true,
		copy = true,
		cork = true,
		hole = true,
		lookout = true,
		picture = true,
		race = true,
		seek = true,
	}
	local LONG = { trail = 240, picnic = 180, pond = 0 }

	describe("Alone, with three lights", function()
		for _, land in { "toon", "plush", "jelly" } do
			it("everything in " .. land .. " can be solved", function()
				local w = World.new()
				local p = w:Join(3)
				local bad = {}
				for _, row in Config.PLACES[land] do
					local kind = Config.KINDS[row.kind]
					local most = LONG[row.kind] or 120
					if kind.bodies or row.kind == "lookout" or row.later or row.problem or most == 0 then
						continue
					end
					local fine, why = pcall(function()
						local place = w.Tasks:Place(row.id)
						local how = w.Tasks:Hint(p, row.id) or {}
						w:Size(p, how.size or 0)
						w:Go(p, how.x or place.x, how.z or place.z)
						w.h:Advance(1)
						local before = w.paid.star
						if ASKED[row.kind] then
							w.h:Call(p, "Tasks.Begin", { task = row.id })
						end
						w:Play(p, row.id, most)
						assert(w.paid.star > before, "nothing paid")
					end)
					if not fine then
						table.insert(
							bad,
							`{row.id} ({row.kind}): {string.sub(tostring(why), -260)} [{w:Tell(p, row.id)}]`
						)
						pcall(function()
							w.h:Call(p, "Tasks.Leave")
						end)
						w.h:Advance(1)
					end
				end
				expect(table.concat(bad, "\n")).toBe("")
			end)
		end
	end)
end
