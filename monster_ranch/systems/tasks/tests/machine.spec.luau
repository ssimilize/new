-- Machine doctor: three at once and a trick, once more the other way round; a house between the plates saves a light; nobody is paid for looking on.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Fit = t.Shared("Tasks", "Fit")
	local Plan = t.Shared("Tasks", "Kinds.Machine")
	local Big = t.Content("Big")
	local ID, STARS = "still_machine", t.Shared("Tasks", "Config").KINDS.machine.stars

	local function near(spot, size, x)
		return { x = x or spot.x, z = spot.z, size = size }
	end

	describe("The machine", function()
		it("wants a kitten, a horse and a house, and after its cough something else", function()
			local faults, parts = {}, {}
			for seed = 1, 200 do
				local plan = Plan.make(seed)
				expect(plan).toEqual(Plan.make(seed))
				faults[plan.fault] = true
				parts[plan.parts[1] .. plan.parts[2]] = true
				expect(plan.parts[1] ~= plan.parts[2]).toBe(true)
				local one, two = plan.steps[1], plan.steps[2]
				expect(one.a ~= two.a or one.hoop ~= two.hoop).toBe(true)
				for _, step in plan.steps do
					expect(Big.cost(step.a) + Big.cost(step.b)).toBe(4)
					local a, b, c = Plan.state(step, {
						near(Plan.PADS[1], step.a),
						near(Plan.PADS[2], step.b),
						near(Plan.HOOP, 0, Plan.HOOP.x * step.hoop),
					})
					expect({ a, b, c }).toEqual({ true, true, true })
				end
			end
			expect(faults).toEqual({ swap = true, jump = true })
			local many = 0
			for _ in parts do
				many += 1
			end
			expect(many).toBe(6)
		end)

		it("feels a house in the middle on both plates, a horse not, and no Hill", function()
			local step = Plan.make(1).steps[1]
			for size = 0, 3 do
				local right = size == 2
				local a, b, c = Plan.state(step, { { x = 0, z = Plan.PADS[1].z, size = size } })
				expect({ size, a, b, c }).toEqual({ size, right, right, false })
			end
		end)
	end)

	local function strike(w, p, x, z, power)
		w.h.kernel.Bus:Publish("Powers.Cast", p, { tx = x, tz = z, power = power, reach = 20, shape = "one" })
	end

	-- A friend in the hoop, she between the plates, as the hint says.
	local function alone(w, p, power)
		local pal, place = "m_" .. p.UserId .. "_2", w.Tasks:Place(ID)
		for _ = 1, 60 do
			if w:State(ID).till then
				return true
			end
			local hint = w.Tasks:Hint(p, ID)
			if hint.cast then
				if not power then
					return false
				end
				strike(w, p, place.x, place.z, power)
			else
				w:Go(p, hint.x, hint.z)
				if hint.set then
					w.Big:SetSize(p, pal, hint.size)
					w.out[p] = { { key = pal, x = hint.x, z = hint.z } }
				else
					w:Size(p, hint.size)
				end
			end
			w.h:Advance(0.4)
		end
		return false
	end

	describe("The doctor", function()
		it("needs three lights, a friend and a trick when she lies in the middle", function()
			local w = World.new()
			local p = w:Join(3)
			w:Go(p, w.Tasks:Place(ID).x, w.Tasks:Place(ID).z)
			w.h:Advance(1)
			expect(alone(w, p, "comet")).toBe(true)
			expect(w:State(ID).now.by).toBe("steam")
			expect(w.paid.star).toBe(STARS)
			-- it goes on for a whole day
			w.h:Advance(600)
			expect(w:State(ID).till ~= false).toBe(true)
			expect(w.paid.star).toBe(STARS)
		end)

		it("is not woken without a trick, nor by one from far away", function()
			local w = World.new()
			local p, place = w:Join(3), w.Tasks:Place(ID)
			w:Go(p, place.x, place.z)
			w.h:Advance(1)
			expect(alone(w, p)).toBe(false)
			strike(w, p, place.x + 90, place.z, "bolt")
			w.h:Advance(3)
			local now = w:State(ID).now
			expect({ now.n, now.ready, now.by }).toEqual({ 1, true, false })
			expect(w.paid.star).toBe(0)
		end)

		it("does nothing for one who runs from one to the other", function()
			local w = World.new()
			local p, place = w:Join(8), w.Tasks:Place(ID)
			local step = Plan.make(w:State(ID).now.seed).steps[1]
			for n = 1, 30 do
				local spot = (
					{ Plan.PADS[1], Plan.PADS[2], { x = Plan.HOOP.x * step.hoop, z = Plan.HOOP.z } }
				)[1 + n % 3]
				w:Go(p, Fit.out(place, spot.x, spot.z))
				w:Size(p, ({ step.a, step.b, 0 })[1 + n % 3])
				strike(w, p, place.x, place.z, "bolt")
				w.h:Advance(0.4)
			end
			expect(w:State(ID).now.n).toBe(1)
			expect(w.paid.star).toBe(0)
		end)

		it("pays three who share it, and not the one who looks on", function()
			local w = World.new()
			local place = w.Tasks:Place(ID)
			local crew, idle = { w:Join(3), w:Join(3), w:Join(3) }, w:Join(3)
			w:Go(idle, place.x, place.z - 40)
			for round = 1, 2 do
				local step = Plan.make(w:State(ID).now.seed).steps[round]
				local spots = {
					{ Plan.PADS[1].x, Plan.PADS[1].z, step.a },
					{ Plan.PADS[2].x, Plan.PADS[2].z, step.b },
					{ Plan.HOOP.x * step.hoop, Plan.HOOP.z, 0 },
				}
				for n, p in crew do
					w:Go(p, Fit.out(place, spots[n][1], spots[n][2]))
					w:Size(p, spots[n][3])
				end
				w.h:Advance(2)
				if round == 1 then
					strike(w, crew[3], place.x, place.z, "slam")
				end
				w.h:Advance(2)
			end
			expect(w:State(ID).till ~= false).toBe(true)
			expect(w:State(ID).now.by).toBe("thump")
			expect(w.paid.star).toBe(3 * STARS)
			expect(w.h:Section(idle, "Tasks").done[ID]).toBeNil()
		end)

		it("falls asleep again when everybody has gone", function()
			local w = World.new()
			local p, place = w:Join(3), w.Tasks:Place(ID)
			w:Go(p, place.x, place.z)
			w.h:Advance(1)
			alone(w, p)
			w.out[p] = {}
			w:Go(p, place.x + 900, place.z)
			w.h:Advance(5)
			local now = w:State(ID).now
			expect({ now.n, now.a, now.b, now.c, next(now.who) }).toEqual({ 1, false, false, false })
		end)
	end)
end
