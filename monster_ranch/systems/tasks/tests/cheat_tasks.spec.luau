-- Cheats that work today: a hole that leads through gives something to eat every time, not once a game day; and whoever lies across a bridge
-- keeps it for ever by moving her finger.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local process = require("@lune/process")
	local World = require("./World")(t)
	local Config, Fit, Hole, Plan =
		t.Shared("Tasks", "Config"),
		t.Shared("Tasks", "Fit"),
		t.Shared("Tasks", "Kinds.Hole"),
		t.Shared("Tasks", "Kinds.Through")
	local Rules = t.Shared("Tasks", "Rules")

	-- CHEATS=1 runs a known hole as a plain case, which fails with what is wrong today. Without it the case passes as long as the hole is
	-- there (`says` = how it fails), and fails once it is mended: then make it an `it`. previews/reports/cheats_2.md
	local function known(name: string, says: string, fn: () -> ())
		it(name, function()
			if process.env.CHEATS then
				return fn()
			end
			local ok, why = pcall(fn)
			if ok then
				error("this hole is mended: make it a plain case")
			elseif not string.find(tostring(why), says, 1, true) then
				error(why, 0)
			end
		end)
	end

	describe("Tasks and a cheat", function()
		known("a hole that leads through feeds her once a game day", "expected true to be false", function()
			local w = World.new()
			local h = w.h
			local p, place = w:Join(1), w.Tasks:Place("zip")
			local function go(ahead, right)
				w:Go(p, Fit.out(Hole.frame(place), right or 0, ahead))
				h:Advance(1) -- as long as a kitten needs from hollow to hollow
			end
			local began = h.adapters.Clock.Unix()
			local day, passes = Rules.day(began), 0
			while Rules.day(h.adapters.Clock.Unix() + 60) == day and passes < 12 or passes == 0 do
				w:Go(p, place.x, place.z)
				w:Size(p, 0)
				h:Call(p, "Tasks.Begin", { task = "zip" })
				local lost = w:State("zip").now.lost
				go(lost.z, lost.x)
				for n = 1, #Plan.FOLDS do
					go(Plan.hollow(n))
				end
				go(Plan.END + 4)
				passes += 1
				h:Advance(30) -- the way back over the grass
				if passes == 1 then
					day = Rules.day(h.adapters.Clock.Unix()) -- the first pass may have been the last of a day
				end
			end
			print(
				string.format(
					"tasks: %d passes through one hole in %d s, %d stars (once a game day: %d), %d things to eat",
					passes,
					h.adapters.Clock.Unix() - began,
					w.paid.star,
					Config.KINDS.hole.stars,
					w.paid.treat or 0
				)
			)
			expect(passes > 2 and w.paid.treat == passes).toBe(false)
		end)

		known(
			"nobody keeps a bridge from the others by moving a finger",
			"expected true to be false",
			function()
				local w = World.new()
				local h = w.h
				local id = "sheep_bridge"
				local place = w.Tasks:Place(id)
				local cheat, other = w:Join(12), w:Join(12)
				for _, one in { cheat, other } do
					w:Go(one, place.x, place.z)
					w:Size(one, Fit.needs(place.wide))
				end
				h:Call(cheat, "Tasks.Begin", { task = id })
				local refused, answer = 0, ""
				for _ = 1, 60 do -- a quarter of an hour
					h:Advance(15)
					h:Invoke(cheat, "Tasks.Act", { task = id, what = "loose" })
					local said = h:Invoke(other, "Tasks.Begin", { task = id })
					if not said.ok then
						refused += 1
						answer = said.err
					end
				end
				print(
					string.format(
						"tasks: %s asked for 60 times in 15 minutes, refused %d times: %s",
						id,
						refused,
						answer
					)
				)
				expect(refused == 60).toBe(false)
			end
		)
	end)
end
