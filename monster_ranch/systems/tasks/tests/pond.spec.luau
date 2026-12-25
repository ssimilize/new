-- The footprint pond with a can from the workplace: her own print, near enough, and only once.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Pond = t.Shared("Tasks", "Kinds.Pond")
	local ID = "soft_ground"

	describe("A can in a footprint", function()
		it("fills only her own print, and whoever lives in it comes to a kitten that sits still", function()
			local w = World.new()
			local p, other = w:Join(3), w:Join(3)
			local place = w.Tasks:Place(ID)
			w:Go(p, place.x, place.z)
			expect(w.Tasks:Water(p)).toBe(false) -- there is no print yet
			w:Size(p, 1)
			w.h:Call(p, "Tasks.Begin", { task = ID })
			w:Go(other, place.x, place.z)
			expect(w.Tasks:Water(other)).toBe(false)
			w:Go(p, place.x + 300, place.z)
			expect(w.Tasks:Water(p)).toBe(false)

			w:Size(p, 0)
			w:Go(p, place.x, place.z + Pond.wide(1) / 2 + 5)
			w:Go(other, place.x + 600, place.z)
			expect(w.Tasks:Water(p)).toBe(true)
			w.h:Advance(1)
			expect(w.h:Section(p, "Tasks").ponds[ID].full).toBe(10)
			expect(w.Tasks:Water(p)).toBe(false) -- it is full
			w.h:Advance(Pond.STILL + 1)
			expect(w.h:Section(p, "Tasks").ponds[ID]).toBeNil()
			expect(w.paid.star).toBe(t.Shared("Tasks", "Config").KINDS.pond.stars)
		end)
	end)
end
