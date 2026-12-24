-- The party cake: lit once, by who lives there and stands beside it; five minutes later only the last small piece is left.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Party = t.Server("Work", "Party")
	local SECONDS = t.Shared("Work", "Config").PARTY.seconds

	local function world(cake)
		local w = {
			now = 100,
			save = { cake = cake },
			global = {},
			piece = { recipe = "made_party", x = 0, z = 0, size = 2 },
			at = {},
			calls = 0,
			likes = {},
			told = {},
			p = { UserId = 7 },
			friend = { UserId = 8 },
		}
		w.at[w.p], w.at[w.friend] = 10, 20
		local saves = { [w.p] = w.save, [w.friend] = {} }
		local ctx = {
			Exact = function()
				return w.now
			end,
			Global = function()
				return w.global
			end,
			Section = function(_, player)
				return saves[player]
			end,
			Players = function()
				return { w.p, w.friend }
			end,
			DirtyGlobal = function() end,
			Dirty = function() end,
			RequestSave = function() end,
			Bus = {
				Publish = function(_, topic, player, news)
					table.insert(w.told, topic .. player.UserId .. " of " .. news.owner)
				end,
			},
		}
		w.party = Party.new(ctx, {
			Home = {
				Find = function(_, player)
					if player == w.p and w.piece then
						return "p3", w.piece
					end
					return nil, nil
				end,
				Spot = function(_, _, x, z)
					return x, z
				end,
				Call = function()
					w.calls += 1
				end,
				Guests = function()
					return { g1 = {}, g2 = {} }
				end,
				Like = function(_, _, name)
					table.insert(w.likes, name)
				end,
			},
			Mount = {
				Near = function(_, player, _, _, reach)
					return w.at[player] < reach
				end,
			},
			Big = {
				SetSize = function(_, _, key, size)
					expect(key).toBe("h_7_3")
					w.piece.size = size
					return true
				end,
			},
		})
		function w.run(seconds)
			for _ = 1, seconds do
				w.now += 1
				w.party:Step()
			end
		end
		return w
	end

	describe("Work, party", function()
		it(
			"goes on for five minutes; visitors come at once, and whoever is there at the end is told",
			function()
				local w = world("fresh")
				local ok, news = w.party:Light(w.p)
				expect({ ok, news.till, w.calls }).toEqual({ true, 100 + SECONDS, 1 })
				expect((w.party:Light(w.p))).toBe(true) -- the answer got lost: the same party
				expect(w.calls).toBe(1)
				w.run(SECONDS - 1)
				expect({ w.piece.size, w.global.party.u7 ~= nil }).toEqual({ 2, true })
				w.at[w.friend] = 300 -- went home early
				w.run(1)
				table.sort(w.likes)
				expect({ w.piece.size, w.global.party.u7 == nil, w.told, w.likes }).toEqual({
					0,
					true,
					{ "Partied7 of 7" },
					{ "g1", "g2" },
				})
				-- Made large again by hand it is still the old one.
				w.piece.size = 2
				expect((w.party:Light(w.p))).toBe(false)
				w.party:Fresh(w.p)
				expect((w.party:Light(w.p))).toBe(true)
			end
		)

		it("is not lit from afar, by somebody without a cake, or when it is small", function()
			local w = world("fresh")
			w.at[w.p] = 200
			expect((w.party:Light(w.p))).toBe(false)
			expect((w.party:Light(w.friend))).toBe(false)
			w.at[w.p], w.piece.size = 5, 0
			expect((w.party:Light(w.p))).toBe(false)
			expect({ w.save.cake, w.calls }).toEqual({ "fresh", 0 })
		end)

		it(
			"is over when somebody makes the cake small, and when its owner leaves in the middle it is eaten all the same",
			function()
				local w = world("fresh")
				w.party:Light(w.p)
				w.piece.size = 1
				w.run(1)
				expect({ w.global.party.u7 == nil, w.piece.size, #w.told }).toEqual({ true, 0, 0 })
				w = world("fresh")
				w.party:Light(w.p)
				w.party:Go(w.p)
				expect(w.global.party.u7).toBeNil()
				w.run(1) -- she is back
				expect({ w.piece.size, w.save.cake == nil }).toEqual({ 0, true })
			end
		)
	end)
end
