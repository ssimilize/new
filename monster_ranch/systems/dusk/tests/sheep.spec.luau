-- The sheep on a server, and what their own two wishes do not take for an answer.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rng, Wishes = t.Package("Rng"), t.Shared("Dusk", "Wishes")
	local function nothing() end
	local function visit(id: string, folk: { any }): any
		local one = { see = { x = 0, z = 0, fx = 0, fz = -1, step = 1 }, rng = Rng.new(3), help = {} }
		Wishes.ById[id].begin(one, 0, folk)
		return one
	end

	describe("The sheep on the server", function()
		require("./Evening")(t).all("sheep")

		it("jump only over somebody who is as large as the print and stands on it", function()
			local Leap = Wishes.ById.leap
			local function play(pool: number, wrong: number, away: number): (number, { [number]: boolean })
				local me = { user = 1, x = 0, z = 0, up = 0, size = 0, pool = pool, lights = pool, moved = 0 }
				local one, work, seen = visit("leap", { me }), 0, {}
				for i = 1, 320 do
					local print = one.see.play
					me.x, me.z, me.size = print.x + away, print.z, (print.size + wrong) % 4
					seen[print.size] = true
					work += Leap.step(one, i / 4, 0.25, { me }, {}, nothing)
				end
				return work, seen
			end
			local work, seen = play(4, 0, 0)
			expect(work >= 8).toBe(true)
			expect(seen[3]).toBe(nil) -- nobody here can be a hill, so none comes
			local _, all = play(12, 0, 0)
			expect(all[3]).toBe(true)
			expect((play(4, 1, 0))).toBe(0)
			expect((play(4, 0, 60))).toBe(0)
		end)

		it(
			"fly only when somebody comes down on the pad out of a jump, higher for somebody larger",
			function()
				local Thump = Wishes.ById.thump
				local function play(size: number, up: (number) -> number, away: number): (number, number)
					local me = { user = 1, x = 0, z = 0, up = 0, size = size, lights = 12, moved = 0 }
					local one, work, high = visit("thump", { me }), 0, 0
					local x, z = Thump.spot(one.see)
					me.x, me.z = x + away, z
					for i = 1, 80 do
						me.up = up(i)
						work += Thump.step(one, i / 4, 0.25, { me }, {}, nothing)
						high = math.max(high, (Thump.fly(one.see.play, i / 4)))
					end
					return work, high
				end
				local function jumps(i: number): number
					return if i % 8 < 4 then 12 else 0
				end
				local horse, low = play(1, jumps, 0)
				local hill, high = play(3, jumps, 0)
				expect(horse > 0).toBe(true)
				expect(hill > horse).toBe(true)
				expect(high > low).toBe(true)
				expect((play(3, jumps, 60))).toBe(0) -- beside the pad
				expect((play(3, function()
					return 0
				end, 0))).toBe(0) -- only standing there
				expect((play(3, function()
					return 30
				end, 0))).toBe(0) -- flying over it
				expect((play(3, function(i)
					return if i % 2 == 0 then 2 else 0
				end, 0))).toBe(0) -- trembling
			end
		)
	end)
end
