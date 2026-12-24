-- The flower that shuts: she alone, with a friend on the cushion, and whoever only waits inside.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Plan = t.Shared("Tasks", "Kinds.Flower")
	local Rules = t.Shared("Tasks", "Rules")

	local id
	for _, place in Rules.places() do
		if place.kind == "flower" then
			id = id or place.id
		end
	end

	local function start(lights)
		local w = World.new()
		local p = w:Join(lights)
		local place = w.Tasks:Place(id)
		w:Go(p, place.x + 50, place.z)
		w.h:Advance(0.4)
		return w, p, place
	end
	local function cushion(w, place)
		local now = w:State(id).now
		local at = Plan.make(now.seed).cushions[now.round]
		return place.x + at.x, place.z + at.z
	end

	describe("The flower that shuts", function()
		it("opens under whoever lies on the cushion, and a kitten slips in three times", function()
			local w, p = start(1)
			w:Play(p, id, 60)
			expect({ w.paid.star, w:State(id).till ~= false }).toEqual({ 100, true })
		end)

		it("is held open by a friend she has set down there, and stays open", function()
			local w, p, place = start(3)
			local pal = "m_" .. p.UserId .. "_2"
			w.Big:SetSize(p, pal, 1)
			for round = 1, Plan.ROUNDS do
				local x, z = cushion(w, place)
				w.out[p] = { { key = pal, x = x, z = z } }
				w:Go(p, place.x + 40, place.z)
				w.h:Advance(6)
				local now = w:State(id).now
				expect({ now.round, now.lights }).toEqual({ round, 1 })
				w:Go(p, place.x, place.z) -- she was a kitten all the time
				w.h:Advance(0.4)
				w:Go(p, place.x + 40, place.z)
				w.h:Advance(Plan.REST + 0.4)
			end
			expect(w.paid.star).toBe(100)
		end)

		it("lets nobody in who weighs nothing on it, nor who waits inside for the next round", function()
			local w, p, place = start(1)
			local x, z = cushion(w, place)
			w:Go(p, x, z) -- as a kitten
			w.h:Advance(6)
			w:Go(p, place.x, place.z)
			w.h:Advance(1)
			expect({ w:State(id).now.round, w.paid.star }).toEqual({ 1, 0 })
		end)
	end)
end
