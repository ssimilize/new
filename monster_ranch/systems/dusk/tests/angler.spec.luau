-- The lamp fish on a server, and what his own two wishes do not take for an answer.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rng, Wishes, Big = t.Package("Rng"), t.Shared("Dusk", "Wishes"), t.Content("Big")
	local function visit(id: string): any
		local one = { see = { x = 0, z = 0, fx = 0, fz = -1, step = 1 }, rng = Rng.new(3), help = {} }
		Wishes.ById[id].begin(one, 0, {})
		return one
	end
	local function nothing() end

	describe("The lamp fish on the server", function()
		require("./Evening")(t).all("angler")

		it("takes no light from somebody who was large elsewhere, or only for a blink", function()
			local Glow, work = Wishes.ById.glow, 0
			local one, me =
				visit("glow"), { user = 1, x = 400, z = 0, up = 0, size = 3, lights = 8, moved = 0 }
			local function step(now: number, lights: number, z: number)
				me.lights, me.z, me.x = lights, z, if z == 0 then 400 else 0
				work += Glow.step(one, now, 0.25, { me }, {}, nothing)
			end
			step(0, 8, 0)
			step(2, 8, 0)
			step(2.25, 0, Glow.AHEAD) -- large far away, small here
			expect(work).toBe(0)
			step(3, 8, Glow.AHEAD)
			step(3.25, 0, Glow.AHEAD) -- a blink
			expect(work).toBe(0)
			step(4, 8, Glow.AHEAD)
			step(5, 0, Glow.AHEAD)
			expect(work).toBe(8)
		end)

		it("fills every outline of the sheet from somewhere with a body of three lights or less", function()
			local Shade = Wishes.ById.shade
			for size = 0, 3 do
				expect(Shade.TALL[size]).toBe(Big.SIZES[size + 1].studs)
			end
			for _, face in { { 0, -1 }, { 0.6, 0.8 }, { -1, 0 } } do
				local see = { x = 30, z = -20, fx = face[1], fz = face[2] }
				for _, high in { 15, 34, 62, 94 } do
					local ways = 0
					for size = 0, 2 do
						local x, z = Shade.from(see, { high = high, side = 31 }, size)
						if x then
							local aside, tall = Shade.cast(see, x, z, size)
							expect(math.abs(aside - 31) < 0.01 and math.abs(tall - high) < 0.01).toBe(true)
							ways += 1
						end
					end
					expect(ways >= 1).toBe(true)
				end
			end
		end)

		it("keeps nobody who only runs through the light", function()
			local Shade, work = Wishes.ById.shade, 0
			local one = visit("shade")
			for i = 1, 200 do
				local me = {
					user = 1,
					x = math.sin(i / 3) * 80,
					z = 60 + i % 40 * 3.4,
					up = 0,
					size = 1,
					lights = 1,
					moved = 9,
				}
				work += Shade.step(one, i / 4, 0.25, { me }, {}, nothing)
			end
			expect(work).toBe(0)
		end)
	end)
end
