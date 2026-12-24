-- The rules of the ring (design/wild/DESIGN.md, section 4) and the picture of all sixteen pairs, as numbers.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	-- Both are pure, so no kernel has to start: each is loaded by itself, with the engine's Vector3.
	local function pure(name: string): any
		local source = fs.readFile("labs/ring/systems/ring_lab/src/shared/" .. name .. ".luau")
		return luau.load(source, { environment = { Vector3 = roblox.Vector3 }, injectGlobals = true })()
	end
	local Rules, Places = pure("Rules"), pure("Places")

	describe("RingRules", function()
		it("the larger one wins, but the kitten beats house and hill", function()
			local wins = { { 4, 3 }, { 4, 2 }, { 3, 2 }, { 2, 1 }, { 1, 3 }, { 1, 4 } }
			for _, pair in wins do
				expect(Rules.winner(pair[1], pair[2])).toBe(1)
				expect(Rules.winner(pair[2], pair[1])).toBe(2)
			end
			for size = 1, 4 do
				expect(Rules.winner(size, size)).toBe(0)
			end
		end)

		it("who holds 0, 1, 3, 8 lights may be kitten, horse, house, hill", function()
			for lights, most in { [0] = 1, [1] = 2, [2] = 2, [3] = 3, [7] = 3, [8] = 4, [20] = 4 } do
				expect(Rules.most(lights)).toBe(most)
			end
		end)

		it("mine may stay when it is allowed to, the wild one only when it has one other body", function()
			local fight = Rules.new({ mine = 4, wild = 1, itsSize = 2, stay = { me = true, it = "alone" } })
			expect(#Rules.choices(fight, "me")).toBe(3)
			expect(#Rules.choices(fight, "it")).toBe(2)
			fight = Rules.new({ mine = 4, wild = 3 })
			expect(table.find(Rules.choices(fight, "me"), fight.me.size)).toBe(nil)
			expect(#Rules.choices(fight, "it")).toBe(2)
		end)

		it("two stars shrink the loser by one body and its lights go to the winner, none is lost", function()
			local state = Rules.new({ mine = 4, wild = 3 })
			local all = state.me.lights + state.it.lights
			local first = Rules.play(state, 3, 1, 0, 0.1)
			expect(first.winner).toBe("me")
			expect(first.star).toBe(1)
			expect(first.shrank).toBe(nil)
			local second = Rules.play(state, 2, 3, 0, 0.1)
			expect(second.star).toBe(2)
			expect(second.shrank ~= nil).toBe(true)
			expect(state.it.lights < 3).toBe(true)
			expect(state.me.lights + state.it.lights).toBe(all)
		end)

		it("a fight always ends", function()
			for seed = 1, 200 do
				local state, rounds = Rules.new({ mine = 4, wild = 3 }), 0
				local n = seed
				local function pick(list)
					n = (n * 16807) % 2147483647
					return list[n % #list + 1]
				end
				local over
				repeat
					rounds += 1
					over = Rules.play(
						state,
						pick(Rules.choices(state, "it")),
						pick(Rules.choices(state, "me")),
						0.1,
						0.1
					).over
				until over or rounds > 200
				expect(over ~= nil).toBe(true)
			end
		end)
	end)

	describe("RingPicture", function()
		-- 568 x 320, the smallest phone. 1 = the whole height.
		local function pairs_(fn)
			for a = 1, 4 do
				for b = 1, 4 do
					fn(a, b, Places.box("me", a, b, Places.PHONE), Places.box("it", a, b, Places.PHONE))
				end
			end
		end

		it("nobody is smaller than a fifth of the picture, and nobody hides the other", function()
			pairs_(function(_, _, me, it)
				expect(me.share > 0.2 and it.share > 0.2).toBe(true)
				expect((me.left + me.right) / 2 < (it.left + it.right) / 2 - 0.4).toBe(true)
			end)
		end)

		it("the head is in the picture, and the feet of everybody but a hill", function()
			pairs_(function(a, b, me, it)
				expect(me.top <= 1.02 or a == 4).toBe(true)
				expect(it.top <= 1.02 or b == 4).toBe(true)
				expect(me.bottom >= -1.05 and it.bottom >= -1.05).toBe(true)
			end)
		end)

		it("whatever a body has on its head or under its feet, it stands as tall as the others", function()
			expect(math.abs(Places.fit(1.61, 1.61, 0) * 1.61 - 1) < 0.01).toBe(true) -- yeti
			expect(Places.fit(0.63, 1.1, 0.62) < 0.75).toBe(true) -- manta, floating
			expect(Places.fit(0.75, 0.75, 0) > 1.25).toBe(true) -- a low flower grows
			expect(Places.fit(1, 1, 0)).toBe(1)
		end)

		it("a larger body is always larger on the screen", function()
			pairs_(function(a, b, me, it)
				if a > b then
					expect(me.share > it.share * 1.18).toBe(true)
				elseif b > a then
					expect(it.share > me.share * 1.18).toBe(true)
				end
			end)
		end)
	end)
end
