-- Eggs, the phone: ten eggs without a leak, and what a frame costs.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local nest = require("./Nest")(t)
	local start, draw, land, till = nest.start, nest.draw, nest.land, nest.till

	describe("Eggs client, budget", function()
		it("ten eggs leave nothing behind", function()
			-- All four of the first nest live here already: a new one would rightly stay.
			local w = start({ lines = { "staticat", "budling", "inklet", "cometkit" } })
			-- Not the pets (they get presents for their twins) and not the pool of the effects.
			local function standing(): number
				local count = #w.c.playerGui:GetDescendants()
				for _, one in w.c.world.workspace:GetDescendants() do
					local name = one:GetFullName()
					if
						not string.find(name, "Critters", 1, true)
						and not string.find(name, "StageFx", 1, true)
					then
						count += 1
					end
				end
				return count
			end
			local counts = {}
			for round = 1, 10 do
				land(w, true)(draw(w))
				till(w, nil)
				if round % 5 == 0 then
					w.c:Advance(80, 0.25) -- the toys are gone by then
				end
				counts[round] = standing()
			end
			expect({ counts[5], counts[10] <= counts[5] and counts[5] or counts[10] }).toEqual({
				counts[5],
				counts[5],
			})
			expect(#w.Eggs.Show().Toys._list).toBe(0)
			expect(table.concat(w.c:Problems(), "\n")).toBe("")
		end)

		it("a frame of it is cheap, and an empty cradle costs next to nothing", function()
			-- With the forecast on the lawn, a whim before the tap and a coat that runs over her.
			local w = start({
				lines = { "staticat", "budling", "inklet", "cometkit" },
				before = function(h, p)
					h:Section(p, "Worlds").open = 9
					h.kernel.State:Dirty(p, { "profile", "Worlds", "open" })
				end,
			})
			local job
			local names = ""
			for _, one in w.c.kernel.Steps._jobs do
				names ..= one.name .. " "
				job = if one.name == "Eggs" or one.name == "Eggs.Eggs" then one else job
			end
			expect({ names, job ~= nil }).toEqual({ names, true })
			local inner, times = job.fn, {}
			job.fn = function(dt)
				local from = os.clock()
				inner(dt)
				table.insert(times, (os.clock() - from) * 1000)
			end
			local function middle(): number
				table.sort(times)
				local value = times[math.ceil(#times / 2)]
				table.clear(times)
				return value
			end
			w.c:Advance(2)
			local rest = middle()
			land(w)(draw(w, { new = true, nest = 4, coat = "candy" }))
			w.Eggs.Show().Whim = "roll"
			till(w, nil)
			local busy = middle()
			print(string.format("eggs: %.3f ms at rest, %.3f ms while one opens", rest, busy))
			expect(rest < 0.3).toBe(true)
			expect(busy < 1.5).toBe(true)
		end)
	end)
end
