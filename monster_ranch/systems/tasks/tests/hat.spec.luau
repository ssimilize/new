-- The hat thief: crept up to and blown bald; it hears the large, sees the restless, and nobody gets it by running or by waiting.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Plan = t.Shared("Tasks", "Kinds.Hat")
	local Mount = t.Content("Big").SIZES
	local ID = "hat_den"

	local function start(lights: number, size: number, far: number)
		local w = World.new()
		local p, place = w:Join(lights), w.Tasks:Place(ID)
		w:Size(p, size)
		w:Go(p, place.x, place.z + far)
		w.h:Advance(1)
		return w, p, place
	end
	-- Where it will stand when it has arrived: whoever chases it cannot know more.
	local function thief(w, place): (number, number)
		local _, _, x, z = Plan.at(w:State(ID).now, math.huge)
		return place.x + x, place.z + z
	end

	describe("The hat thief", function()
		it("has other hats every time, and no hat twice", function()
			for seed = 1, 60 do
				local plan, seen = Plan.make(seed), {}
				expect({ #plan.hats, #plan.lost }).toEqual({ Plan.THINGS, #Plan.HATS - Plan.THINGS })
				for _, list in { plan.hats, plan.lost } do
					for _, name in list do
						expect(seen[name]).toBeNil()
						seen[name] = true
					end
				end
			end
		end)

		it("is up long enough to stop, sees only then, and cannot be counted", function()
			for seed = 1, 40 do
				local now = { seed = seed, n = 1, a = 0, turn = 0, at = 0, caught = 0, bald = false }
				local since, blind, times = nil, 0, {}
				for step = 0, 600 do
					local lift, sees = Plan.looks(now, step / 30)
					if lift > 0 then
						if not since then
							table.insert(times, blind)
							since, blind = step / 30, 0
						end
					else
						since = nil
						blind += 1
					end
					if sees then
						expect(lift).toBe(1)
						expect(step / 30 - since > 0.6).toBe(true)
					end
				end
				expect(#times > 4).toBe(true)
				expect(times[2] ~= times[3] or times[3] ~= times[4]).toBe(true)
			end
		end)

		it("runs away from her, faster than a horse", function()
			expect(Plan.SPEED > Mount[2].speed).toBe(true)
			for step = 0, 11 do
				local a = step * math.pi / 6
				local now = { seed = 1, n = 0, a = 0.5, turn = 0, at = 0, caught = 0, bald = false }
				local x, z = math.sin(a) * 40, math.cos(a) * 40
				now.turn = Plan.flees(now, 5, x, z)
				local _, runs, hx, hz = Plan.at(now, 20)
				expect(runs).toBe(false)
				expect(math.sqrt((hx - x) ^ 2 + (hz - z) ^ 2) > Plan.reach(1)).toBe(true)
			end
		end)

		it("is robbed of all its hats by somebody small who grows beside it, with one light", function()
			local w, p = start(1, 0, 60)
			w:Play(p, ID, 90)
			expect(w.paid.star).toBe(100)
			expect(w:State(ID).till ~= false).toBe(true)
			expect(w.h:Session(p, "Tasks").now).toBe(false) -- it has never held her
		end)

		it("is never caught by a horse that runs after it", function()
			local w, p, place = start(3, 1, 60)
			for _ = 1, 150 do
				local x, z = thief(w, place)
				local at = w.where[p]
				local dx, dz = x - at.x, z - at.z
				local far = math.max(0.1, math.sqrt(dx * dx + dz * dz))
				local step = math.min(far, 12)
				w:Go(p, at.x + dx / far * step, at.z + dz / far * step)
				w.h:Advance(0.2)
			end
			expect({ w:State(ID).now.caught, w.paid.star }).toEqual({ 0, 0 })
			expect(w:State(ID).now.n > 5).toBe(true)
			local what = w.h:LastEvent(p, "Tasks.Oops").payload.what
			expect(what == "heard" or what == "seen").toBe(true)
		end)

		it("has all its hats again when everybody has gone, and pays nobody who only stood about", function()
			local w, p = start(1, 0, 60)
			local idle, place = w:Join(1), w.Tasks:Place(ID)
			w:Size(idle, 0)
			w:Go(idle, place.x + 70, place.z)
			for _ = 1, 300 do
				if w:State(ID).now.caught > 0 then
					break
				end
				local hint = w.Tasks:Hint(p, ID)
				w:Go(p, hint.x, hint.z)
				w:Size(p, hint.size)
				w.h:Advance(0.2)
			end
			expect(w:State(ID).now.caught).toBe(1)
			expect(w:State(ID).now.who).toEqual({ ["u" .. p.UserId] = true })
			for _, one in { p, idle } do
				w:Go(one, place.x + 900, place.z)
			end
			w.h:Advance(2)
			expect({ w:State(ID).now.caught, w:State(ID).now.bald }).toEqual({ 0, false })
		end)
	end)
end
