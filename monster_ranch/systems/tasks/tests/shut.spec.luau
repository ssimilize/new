-- The five places of Toon Meadows that were shut for long: lamps, flower, picnic, rope, boats. One plays each as the hint says, one cheats.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Config = t.Shared("Tasks", "Config")

	local function start(id: string, x: number, z: number, lights: number?)
		local w = World.new()
		local p, place = w:Join(lights or 3), w.Tasks:Place(id)
		w:Go(p, place.x + x, place.z + z)
		w:Size(p, 0)
		w.h:Advance(1)
		return w, p, place
	end

	describe("Toon Meadows", function()
		it("has nothing shut any more", function()
			for _, row in Config.PLACES.toon do
				expect({ row.id, row.later }).toEqual({ row.id, nil })
			end
		end)

		for _, row in
			{
				{ "sun_shade", 0, 30, 60 },
				{ "flower_door", 0, 30, 60 },
				{ "picnic", 0, 24, 90 },
				{ "hedge_cart", -24, 0, 60 },
				{ "third_stone", 0, 0, 60 },
			}
		do
			it(row[1] .. " is done by whoever does what one sees", function()
				local w, p, place = start(row[1], row[2], row[3])
				w:Play(p, row[1], row[4])
				expect(w.paid.star).toBe(Config.KINDS[place.kind].stars)
			end)
		end
	end)

	describe("One size alone", function()
		for _, row in
			{
				{ "sun_shade", 0 },
				{ "flower_door", 1 },
				{ "third_stone", 1 },
				{ "hedge_cart", 1 },
				{ "picnic", 2 },
			}
		do
			it("does not do it at " .. row[1], function()
				local w, p, place = start(row[1], 0, 0)
				w:Size(p, row[2])
				for n = 1, 40 do
					local a = n * 0.7
					local far = if row[1] == "third_stone" then 0 elseif row[1] == "hedge_cart" then 4 else 20
					local x = if row[1] == "hedge_cart" then -24 else 0
					w:Go(p, place.x + x + math.sin(a) * far, place.z + math.cos(a) * far)
					w.h:Advance(1)
				end
				expect(w.paid.star).toBe(0)
			end)
		end
	end)

	describe("The rope", function()
		local Rope = t.Shared("Tasks", "Kinds.Rope")
		it("wants a house against the heave and a horse in between, and more help helps", function()
			expect(Rope.pull("heave", 2) > Rope.pull("heave", 1)).toBe(true)
			expect(Rope.pull("pant", 1) > Rope.pull("pant", 2)).toBe(true)
			expect(Rope.sum("pant", { 1, 1 }) > Rope.sum("pant", { 1 })).toBe(true)
			expect(Rope.sum("heave", {}) < 0).toBe(true)
		end)
	end)
end
