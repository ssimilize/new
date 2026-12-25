-- The lion who is still a pencil drawing, on the phone: every line she rides shows on him, and at last he is an autumn.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")
	local C = t.Shared("Story", "Config").PAINTED
	local FRAME = 1 / 20
	if not t.Content("Lands").open("painted") then
		return -- folded in this release (content/Lands): red at the whiskers since 24 Dec, to be looked at when it unfolds
	end

	describe("The brush as thin as a match, on a phone", function()
		it("grows a mane, whiskers and eyes, sneezes, and the brush paints the east", function()
			local phone =
				Phone.start(t, { friend = true, unfold = true, poured = true, x = C.PAN.x - 30, z = C.PAN.z })
			local c, h, p = phone.c, phone.h, phone.p
			local shelf = c.globals.workspace:FindFirstChild("Story"):FindFirstChild("Lion")
			local function count(name: string): number
				local n = 0
				for _, thing in shelf:GetChildren() do
					if thing.Name == "painted/" .. name then
						n += 1
					end
				end
				return n
			end
			local function go(at: any)
				phone:Go(at.x, at.z)
				c:Advance(0.55, FRAME)
			end
			local function done(): any
				return h:System("Story"):Land(p, "painted")
			end
			c:Advance(0.5, FRAME)
			expect(count("lion_sketch") .. " " .. count("guide_arc")).toBe("1 0")
			phone:Be(2)
			c:Advance(1, FRAME)
			go(C.PAN)
			go({ x = C.PAN.x + 50, z = C.PAN.z - 30 })
			expect(count("guide_arc")).toBe(12)
			for i = 0, 7 do
				local a = i / 14 * 2 * math.pi
				go({ x = C.RING.x - math.cos(a) * C.RING.r, z = C.RING.z + math.sin(a) * C.RING.r })
			end
			expect(count("lion_tuft") >= 6 and count("lion_tuft") <= 8).toBe(true)
			for i = 8, 13 do
				local a = i / 14 * 2 * math.pi
				go({ x = C.RING.x - math.cos(a) * C.RING.r, z = C.RING.z + math.sin(a) * C.RING.r })
			end
			expect(count("lion_tuft")).toBe(12)
			c:Advance(0.2, FRAME)
			expect(count("guide_arc") .. " " .. count("guide_line")).toBe("0 6")
			phone:Be(1)
			c:Advance(1, FRAME)
			for _, line in C.LINES do
				go(line[1])
				go(line[2])
			end
			expect(count("lion_whisker")).toBe(6)
			for _, id in { "eye1", "eye2" } do
				go(C.EYES[id])
				phone:Tap()
				expect(phone:Until(5, function()
					return done().done[id]
				end)).toBeTruthy()
			end
			c:Advance(0.3, FRAME)
			expect(count("lion_eye")).toBe(2)
			c:Advance(4, FRAME)
			expect(count("fox_brush")).toBe(1)
			go(C.CHIN)
			phone:Tap()
			expect(phone:Until(5, function()
				return phone.big:Size("s_snuff", 3) == 0
			end)).toBeTruthy()
			go(C.BRUSH)
			phone:Tap()
			expect(phone:Until(6, function()
				return done().step == 2
			end)).toBeTruthy()
			c:Advance(4, FRAME)
			expect(count("lion") .. " " .. count("lion_sketch") .. " " .. count("lion_tuft")).toBe("1 0 0")
			expect(c:Problems()).toEqual({})
		end)
	end)
end
