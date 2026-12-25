-- The kraken on a server, and what his own two wishes do not take for an answer.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rng, Wishes = t.Package("Rng"), t.Shared("Dusk", "Wishes")
	local function nothing() end
	local function visit(id: string, folk: { any }): any
		local one = { see = { x = 0, z = 0, fx = 0, fz = -1, step = 1 }, rng = Rng.new(3), help = {} }
		Wishes.ById[id].begin(one, 0, folk)
		return one
	end

	describe("The kraken on the server", function()
		require("./Evening")(t).all("kraken")

		it(
			"counts a jump over the arm, not somebody who stands there, flies over it or keeps out of the ring",
			function()
				local Skip = Wishes.ById.skip
				local function play(up: (number, any) -> number, z: number): (number, number)
					local me = { user = 1, x = 0, z = z, up = 0, size = 0, lights = 0, moved = 0 }
					local one, work, facts = visit("skip", { me }), 0, {}
					for i = 1, 160 do
						me.up = up(i / 4, one.see.play)
						work += Skip.step(one, i / 4, 0.25, { me }, facts, nothing)
					end
					return work, #facts
				end
				local rounds = 8
				local jumps = play(function(now, row)
					return if math.abs(row.at + row.long / 2 - now) < 0.3 then 5 else 0
				end, 120)
				expect(jumps >= rounds).toBe(true)
				local stands, tripped = play(function()
					return 0
				end, 120)
				expect(stands).toBe(0)
				expect(tripped >= rounds).toBe(true)
				expect((play(function(now)
					return if now < 1 then 0 else 30
				end, 120))).toBe(0)
				expect((play(function()
					return 5
				end, 220))).toBe(0)
			end
		)

		it("takes the ball only from somebody who grows when it touches", function()
			local Juggle = Wishes.ById.juggle
			local function play(size: (number) -> number, away: number): number
				local me = { user = 1, x = 0, z = 0, up = 0, size = 0, lights = 0, moved = 0 }
				local one, work = visit("juggle", { me }), 0
				for i = 1, 240 do
					local ball = one.see.play[1]
					me.x, me.z, me.size = ball.x + away, ball.z, size(ball.at - i / 4)
					work += Juggle.step(one, i / 4, 0.25, { me }, {}, nothing)
				end
				return work
			end
			local function grows(left: number): number
				return if left < 0.1 and left > -1 then 2 else 0
			end
			expect(play(grows, 5) >= 8).toBe(true)
			expect(play(grows, 40)).toBe(0) -- beside it
			expect(play(function()
				return 2
			end, 0)).toBe(0) -- large all the time
			expect(play(function(left)
				return if left < 1.5 then 2 else 0
			end, 0)).toBe(0) -- too early
		end)
	end)
end
