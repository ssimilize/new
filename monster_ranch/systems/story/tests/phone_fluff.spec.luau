-- The cloud flock in the real game on a phone: a lamb out of the fur in the right breath, and the counting at the end.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")
	local C = t.Shared("Story", "Config").FLUFF
	local FRAME = 1 / 30

	describe("The sheep like snowflakes, on a phone", function()
		it("come out of the fur with one tap, ride on her back and stand in the pen", function()
			local at = C.PLACES.tail
			local phone = Phone.start(t, { x = at.x + 4, z = at.z + 2, friend = true, unfold = true })
			local c, h, p = phone.c, phone.h, phone.p
			local shelf = c.globals.workspace:FindFirstChild("Story"):FindFirstChild("Lambs")
			local function sheep(): number
				local n = 0
				for _, thing in shelf:GetChildren() do
					if thing.Name == "fluff/decor_sheep" then
						n += 1
					end
				end
				return n
			end
			local Story = h:System("Story")
			expect(phone:Until(3, function()
				return sheep() == 12
			end)).toBeTruthy()
			-- The prompt is there while she breathes out: within one breath it can be taken.
			expect(phone:Until(C.BREATH * 2, function()
				phone:Tap()
				c:Advance(0.5, FRAME)
				return phone.mount:Size() == 0
			end)).toBeTruthy()
			c:Advance(1, FRAME)
			phone:Go(C.PLACES.pen.x, C.PLACES.pen.z)
			c:Advance(1.5, FRAME)
			phone:Tap()
			c:Advance(1, FRAME)
			expect(Story:Land(p, "fluff").done.tail).toBe(true)
			expect(sheep()).toBe(12)
			expect(c:Problems()).toEqual({})
		end)

		it("jump the fence, and everybody sleeps for a while and wakes up again", function()
			local pen = C.PLACES.pen
			local phone = Phone.start(t, { x = pen.x, z = pen.z + 6, friend = true, unfold = true })
			local c, h, p = phone.c, phone.h, phone.p
			local Story = h:System("Story")
			for spot in C.SPOTS do
				Story:Turn(p, "fluff", 0, spot)
			end
			Story:Turn(p, "fluff", 3)
			c:Advance(1.5, FRAME)
			phone:Tap()
			c:Advance(1, FRAME)
			expect(Story:Land(p, "fluff").step).toBe(4)
			expect(phone.mount:Busy()).toBe(nil) -- her hands are free all the time
			c:Advance(12 * C.COUNT + C.SLEEP + 6, FRAME)
			local shelf = c.globals.workspace:FindFirstChild("Story"):FindFirstChild("Lambs")
			expect(shelf:FindFirstChild("toon/most_drop")).toBe(nil)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
