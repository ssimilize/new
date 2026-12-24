-- The diary of the bot counts what it should (scripts/evening/Diary): risk R6, wide is not samey.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Diary = require("../../../scripts/evening/Diary")

	local function live(diary, from: number, seconds: number, size: number, what: string, busy: string?)
		diary:Does(what)
		for i = 1, seconds do
			diary:Second(from + i, size, busy)
		end
		return from + seconds
	end

	describe("The diary", function()
		it("knows the share of each size, and that more than half of one is too much", function()
			local diary = Diary.new()
			local at = live(diary, 0, 60, 1, "ride")
			at = live(diary, at, 20, 0, "task hole")
			live(diary, at, 20, 2, "build")
			local n = diary:Numbers()
			expect(math.floor(n.sizes[1] * 100 + 0.5)).toBe(60)
			expect(n.wide).toBe(false)
			live(diary, 100, 40, 3, "be a hill")
			expect(diary:Numbers().wide).toBe(true)
		end)

		it("counts activities in ten minutes, and what holds her before what she meant to do", function()
			local diary = Diary.new()
			local at = live(diary, 0, 300, 1, "ride")
			at = live(diary, at, 200, 1, "ride", "fight")
			live(diary, at, 200, 0, "build")
			expect(diary:Numbers().tens).toEqual({ 3, 1 })
		end)

		it("knows what a minute of each kind of play pays, with the way there", function()
			local diary = Diary.new()
			local at = live(diary, 0, 20, 1, "ride")
			at = live(diary, at, 30, 1, "task race")
			diary:Star(at + 0.5, 90)
			at = live(diary, at, 3, 1, "looks round")
			at = live(diary, at, 7, 1, "ride")
			at = live(diary, at, 10, 1, "a wild one", "fight")
			diary:Star(at, 25)
			live(diary, at, 5, 1, "a wild one", "hold")
			local pay = diary:Pay()
			expect(pay["task race"]).toEqual({ times = 1, play = 30, way = 20, stars = 90 })
			expect(pay["a wild one"]).toEqual({ times = 1, play = 15, way = 10, stars = 25 })
		end)

		it("finds the longest stretch without anything new, and the same trick in a row", function()
			local diary = Diary.new()
			local at = live(diary, 0, 100, 1, "ride")
			diary:New(at, "friend budling")
			diary:New(at + 5, "friend budling") -- not new
			live(diary, at, 150, 1, "ride")
			local n = diary:Numbers()
			expect(n.calm .. " " .. n.calmAt).toBe("150 100")
			for i, verb in { "fit", "steer", "fit", "fit", "fit", "look" } do
				diary:Trick(i * 60, verb)
			end
			diary:Trick(365, "look") -- the second of four bricks is still the same deed
			diary:Trick(370, "look")
			n = diary:Numbers()
			expect(n.same .. " " .. n.sameTrick).toBe("3 fit")
			expect(#diary:Report() > 6).toBe(true)
		end)
	end)
end
