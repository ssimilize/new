-- The rules of Hot Big and of the lawn, without a server.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local w = require("./World")(t)
	local Rules, Hot, Config = w.Rules, w.Hot, w.Config

	describe("A lawn", function()
		it("is flat, has a rim one runs over, and ends on the ground of the land", function()
			for _, lawn in Rules.lawns() do
				expect(Rules.floor(lawn, lawn.x, lawn.z)).toBe(lawn.y)
				expect(Rules.floor(lawn, lawn.x + 40, lawn.z)).toBe(lawn.y)
				expect(
					math.abs(Rules.floor(lawn, lawn.x + Config.RIM, lawn.z) - lawn.y - Config.RIDGE) < 0.01
				).toBe(true)
				expect(Rules.floor(lawn, lawn.x + 90, lawn.z)).toBe(nil)
				local was
				for d = 0, 71 do
					for n = 0, 7 do
						local a = n * math.pi / 4
						local y = Rules.floor(lawn, lawn.x + math.sin(a) * d, lawn.z + math.cos(a) * d)
						expect(y ~= nil).toBe(true)
						was = n == 0 and y or was
					end
				end
			end
		end)
		it("calls every 684 seconds, somewhere every 228", function()
			local now, seen = 1_800_000_000, {}
			for index = 1, 3 do
				local at, n = Rules.call(index, now)
				local again, m = Rules.call(index, at + 1)
				expect(again - at).toBe(Config.EVERY)
				expect(m - n).toBe(1)
				table.insert(seen, at)
			end
			table.sort(seen)
			expect(seen[2] - seen[1]).toBe(228)
			expect(seen[3] - seen[2]).toBe(228)
		end)
	end)

	describe("The ball", function()
		it("makes larger every three seconds, and pays more the larger", function()
			expect({ Hot.size(0), Hot.size(2.9), Hot.size(3), Hot.size(6), Hot.size(9), Hot.size(60) }).toEqual({
				0,
				0,
				1,
				2,
				3,
				3,
			})
			expect({ Hot.points(0.9), Hot.points(3), Hot.points(6), Hot.points(9), Hot.points(12) }).toEqual({
				0,
				3,
				9,
				21,
				45,
			})
		end)
		it("sneezes some time between 9 and 21 seconds", function()
			local least, most = 99, 0
			for n = 1, 300 do
				local s = Hot.breath(n * 7919, n % 5)
				least, most = math.min(least, s), math.max(most, s)
			end
			expect(least >= 9 and least < 10 and most <= 21 and most > 20).toBe(true)
		end)
		it("throws high, is slow at the top, and lands on the cushion", function()
			local fly = { x = 0, y = 5, z = 0, tx = 60, ty = 7, tz = 20, at = 100, till = 100 + Hot.FLY }
			local x, y, z = Hot.flight(fly, 100)
			expect({ x, y, z }).toEqual({ 0, 5, 0 })
			local mx, top = Hot.flight(fly, 100 + Hot.FLY / 2)
			expect(top - 7).toBe(Hot.HIGH)
			expect(math.abs(mx - 30) < 0.01).toBe(true)
			local _, later = Hot.flight(fly, 100 + Hot.FLY / 2 + 0.35)
			expect(top - later < 1.5).toBe(true)
			local ex, ey, ez = Hot.flight(fly, 100 + Hot.FLY)
			expect(math.abs(ex - 60) + math.abs(ey - 7) + math.abs(ez - 20) < 1e-6).toBe(true)
		end)
	end)
end
