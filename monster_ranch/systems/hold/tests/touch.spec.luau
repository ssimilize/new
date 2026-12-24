-- The eight touch games: whoever does what its body asks is done in good time, whoever does not is helped, and nothing never ends.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Touch, Config = t.Shared("Hold", "Touch"), t.Shared("Hold", "Config")
	local Lines, Foods = t.Content("Lines"), t.Content("Foods")
	local DT = 1 / 30

	-- Plays one game to its end; hand(s) = where the finger is.
	local function play(game, seed, hand, dt)
		local s = Touch.new(game, seed)
		while s.full < 1 and s.t < 60 do
			Touch.step(s, dt or DT, hand(s))
		end
		return s
	end

	describe("Hold.Touch", function()
		it("gives every family one of the eight, and four different ones in Toon", function()
			local used, toon = {}, {}
			for _, line in Lines.List do
				local game = Config.game(line.id)
				expect(Touch.Games[game] ~= nil).toBe(true)
				local listed = false
				for _, lines in Config.GAMES do
					listed = listed or table.find(lines, line.id) ~= nil
				end
				expect(listed).toBe(true)
				used[game] = (used[game] or 0) + 1
				if line.world == "toon" then
					toon[game] = true
				end
				expect(Foods.ById[Config.favourite(line.id)].world).toBe(line.world)
			end
			local n, m = 0, 0
			for _, count in used do
				n += 1
				expect(count >= 4 and count <= 5).toBe(true)
			end
			for _ in toon do
				m += 1
			end
			expect(n).toBe(8)
			expect(m).toBe(4)
		end)

		it("takes four to ten seconds for a hand that does what is asked, at any frame rate", function()
			for game in Config.GAMES do
				for seed = 1, 12 do
					for _, dt in { 1 / 60, 1 / 30, 1 / 15 } do
						local s = play(game, seed, Touch.auto, dt)
						if s.t < 3.5 or s.t > 10.5 or Touch.share(s) < 85 then
							error(
								string.format(
									"%s %d at %.3f: %.1f s, %d %%",
									game,
									seed,
									dt,
									s.t,
									Touch.share(s)
								)
							)
						end
					end
				end
			end
		end)

		it("ends by itself for whoever does nothing, and that is worth nothing", function()
			for game in Config.GAMES do
				local s = play(game, 3, function()
					return { down = false, x = 0, y = 0 }
				end)
				expect(s.t <= Touch.MOST + 0.1).toBe(true)
				expect(Touch.share(s)).toBe(0)
				expect(s.wrong).toBe(0)
			end
		end)

		it("feels the difference: what is right for one is wrong for another", function()
			-- A thumb that rubs wildly everywhere, and one that only lies there.
			local function wild(s)
				return { down = true, x = math.sin(s.t * 23), y = math.cos(s.t * 19) * 0.8 }
			end
			local function lies()
				return { down = true, x = 0, y = 0.1 }
			end
			for game in Config.GAMES do
				expect(Touch.share(play(game, 5, wild)) < Config.RIGHT).toBe(true)
			end
			expect(play("still", 5, wild).wrong > 3).toBe(true)
			for _, game in { "rub", "scratch", "rock", "tickle", "lift", "hum", "look" } do
				expect(Touch.share(play(game, 5, lies)) < 20).toBe(true)
			end
			expect(Touch.share(play("still", 5, lies)) > 90).toBe(true)
			expect(play("look", 5, lies).wrong > 0).toBe(true)
		end)
	end)
end
