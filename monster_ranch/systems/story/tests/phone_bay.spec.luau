-- The sea in a bathtub, on the phone: thrown up to the hat, the tub on her back, a cherry that fits, and a whale that swims again.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")
	local C = t.Shared("Story", "Config").JELLY
	local FRAME = 1 / 20

	describe("The sea in a bathtub, on a phone", function()
		local function start(at: any, done: { string })
			local phone = Phone.start(t, { friend = true, poured = true, x = at.x, z = at.z })
			local Story = phone.h:System("Story")
			for _, name in done do
				Story:Turn(phone.p, "jelly", 0, name)
			end
			local c = phone.c
			local shelf = c.globals.workspace:FindFirstChild("Story"):FindFirstChild("Bay")
			local me = { phone = phone, c = c }
			function me.count(...: string): string
				local out = {}
				for i, name in { ... } do
					out[i] = 0
					for _, thing in shelf:GetChildren() do
						if thing.Name == "jelly/" .. name then
							out[i] += 1
						end
					end
				end
				return table.concat(out, " ")
			end
			function me.go(at: any)
				phone:Go(at.x, at.z)
				c:Advance(0.55, FRAME)
			end
			function me.wish(key: string, size: number)
				c.world:Run(function()
					phone.big:Wish(key, size)
				end)
				c:Advance(0.8, FRAME)
			end
			function me.land(): any
				return Story:Land(phone.p, "jelly")
			end
			c:Advance(0.5, FRAME)
			return me
		end

		it("throws a horse from cushion to cushion onto the hat of the duck", function()
			local first = C.CUSHIONS[1]
			local me = start({ x = first.x + 60, z = first.z - 60 }, {})
			expect(me.count("whale", "bay_bed", "bay_hole", "wall", "duck", "cherry", "sea_tub")).toBe(
				"1 1 1 3 1 1 1"
			)
			me.phone:Be(1)
			me.c:Advance(1, FRAME)
			me.go({ x = first.x + 4, z = first.z - 4 })
			expect(me.phone:Until(8, function()
				return me.land().done.hat
			end)).toBeTruthy()
			expect(me.c:Problems()).toEqual({})
		end)

		it("carries a sea on her back and makes it large", function()
			local me = start(C.TUB, { "hat" })
			local phone, c = me.phone, me.c
			phone:Tap()
			c:Advance(1, FRAME)
			local tub, back = C.TUB, C.HOLE
			for i = 1, 9 do
				me.go({ x = tub.x + (back.x - tub.x) * i / 9, z = tub.z + (back.z - tub.z) * i / 9 })
			end
			expect(me.land().done.tub).toBe(true)
			phone:Be(0) -- a house has all her lights in herself, and the plug wants them
			c:Advance(1, FRAME)
			me.wish("s_plug", 2)
			expect(me.land().done.plug).toBe(true)
			me.go({ x = C.DUCK.x, z = C.DUCK.z + 30 })
			me.wish("s_duck", 0)
			expect(phone.big:Size("s_duck", 3)).toBe(0)
			me.go(C.HOLE)
			phone:Tap()
			expect(phone:Until(6, function()
				return me.land().step == 1
			end)).toBeTruthy()
			c:Advance(7, FRAME)
			expect(
				me.count(
					"whale",
					"calf",
					"bay_bed",
					"bay_hole",
					"bay_water",
					"wall",
					"duck",
					"cherry",
					"sea_tub"
				)
			).toBe("1 4 0 0 0 0 1 0 1")
			expect(c:Problems()).toEqual({})
		end)
	end)
end
