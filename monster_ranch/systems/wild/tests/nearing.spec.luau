-- Whom she walks towards has its true body before she is there (client/Nearing, Critters.Foe): bus 6 filmed forty seconds of a sleeping bun.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Herd = t.Shared("Wild", "Herd")

	describe("Nearing", function()
		local function fresh()
			local h = t.TestKernel.new({ systems = {} })
			local c = t.ClientHarness.new(h, h:Join(), { noBoot = true, clients = { "wild" } })
			return c:require(c.systems.Wild.Nearing).new()
		end
		local function row(id, x, z, act, more)
			local one = {
				key = "w_" .. id,
				id = id,
				line = "staticat",
				size = 1,
				studs = 8,
				x = x,
				z = z,
				act = Herd.CODE[act or "graze"],
			}
			for k, v in more or {} do
				one[k] = v
			end
			return one
		end
		-- She walks from 0, 0 for a second and a half: vx, vz studs a second, looking north.
		local function walk(near, list, vx, vz, run)
			local got
			for i = 0, 5 do
				got = near:Pick(
					list,
					{ x = vx * i * 0.3, z = vz * i * 0.3, run = run or 60, eyeX = 0, eyeZ = -1 },
					i * 0.3
				)
			end
			return got and got.key
		end

		it("takes whom she walks towards, not who is a little nearer at her side or behind her", function()
			local list = { row(1, 45, 10), row(2, 10, -110), row(3, -8, 60) }
			expect(walk(fresh(), list, 0, -20)).toBe("w_2")
			expect(walk(fresh(), list, 0, 0)).toBe("w_2") -- she stands and looks there
			expect(walk(fresh(), list, 0, 25)).toBe("w_3")
			expect(walk(fresh(), list, 25, 0)).toBe("w_1")
		end)

		it(
			"from four seconds of her run away, and a sleeping one too when nobody else is in her way",
			function()
				expect(walk(fresh(), { row(1, 0, -230) }, 0, 0, 60)).toBe("w_1")
				expect(walk(fresh(), { row(1, 0, -260) }, 0, 0, 60)).toBe(nil)
				expect(walk(fresh(), { row(1, 0, -118) }, 0, 0, 20)).toBe("w_1")
				expect(walk(fresh(), { row(1, 0, -150) }, 0, 0, 20)).toBe(nil)
				expect(walk(fresh(), { row(1, 0, -80, "sleep"), row(2, 0, 90) }, 0, -20)).toBe("w_1")
				expect(walk(fresh(), { row(1, 0, -80, "sleep"), row(2, 9, -90) }, 0, -20)).toBe("w_2")
			end
		)

		it(
			"stays with the one it chose, but for one that bows to her, and sees nobody who is hidden",
			function()
				local near = fresh()
				local a, b = row(1, 6, -60), row(2, -6, -64)
				local her = { x = 0, z = 0, run = 60, eyeX = 0, eyeZ = -1 }
				expect(near:Pick({ a, b }, her, 0).key).toBe("w_1")
				for i = 1, 20 do -- to and fro: every change would throw away half a body
					b.z = if i % 2 == 0 then -56 else -66
					expect(near:Pick({ a, b }, her, i * 0.3).key).toBe("w_1")
				end
				b.act = Herd.CODE.bow
				expect(near:Pick({ a, b }, her, 7).key).toBe("w_2")
				b.hidden, a.veiled = true, true
				expect(near:Pick({ a, b }, her, 8)).toBe(nil)
			end
		)
	end)
end
