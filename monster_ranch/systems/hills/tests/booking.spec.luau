-- Who gets the time of the server: gongs, wonders, and whatever else is great and asks for it by its name. Pure, on a shelf of its own.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Clock, Cords = t.Shared("Hills", "Clock"), t.Shared("Hills", "Cords")
	local Wonders, Hearts = t.Content("Wonders"), t.Content("Hearts")
	local LONG = Clock.rows[1].long
	local NAMES = { "dusk", "warm", "train", "care", "night" }

	local function shelf(began: number, players: any?)
		local s: any = { now = began, busy = nil, walks = nil, told = 0, players = players or {} }
		local global = {}
		s.global = global
		s.ctx = {
			Global = function()
				return global
			end,
			DirtyGlobal = function() end,
			Exact = function()
				return s.now
			end,
			Players = function()
				return s.players
			end,
			Section = function(_, p)
				return p.save
			end,
			Bus = { Publish = function() end },
		}
		s.marvel = t.Server("Hills", "Marvel").new(s.ctx, {
			quiet = function()
				s.told += 1
			end,
			busy = function()
				return s.busy
			end,
			walks = function()
				return s.walks
			end,
			Story = {
				Sewn = function(_, p, _, piece)
					return p.has[string.match(piece, "^%a+")] == true
				end,
			},
		})
		return s
	end

	-- When the gong of this moment of the clock would come.
	local function gong(s, at: number): number
		return s.marvel:Free(at, LONG)
	end

	describe("The time of the server", function()
		it("is booked once for each name: asking again moves it, zero gives it back", function()
			local s = shelf(1000)
			local at = s.marvel:Claim(5000, 440, "dusk")
			expect(at).toBe(5000)
			for _ = 1, 500 do
				expect(s.marvel:Claim(5000, 440, "dusk")).toBe(5000)
			end
			expect(gong(s, 5000)).toBe(5000 + 440 + Clock.QUIET)
			expect(s.marvel:Claim(9000, 440, "dusk")).toBe(9000)
			expect(gong(s, 5000)).toBe(5000)
			s.marvel:Claim(9000, 0, "dusk")
			expect(gong(s, 9000)).toBe(9000)
		end)

		it("counts whoever gives no name as one, too", function()
			local s = shelf(1000)
			for _ = 1, 500 do
				s.marvel:Claim(5000, 440)
			end
			expect(gong(s, 5000)).toBe(5000 + 440 + Clock.QUIET)
		end)

		it("lets no gong wait longer than for one booking and one wonder, whoever asks how often", function()
			local dog = 0
			for _, row in Wonders.List do
				dog = math.max(dog, row.long)
			end
			math.randomseed(7)
			for _ = 1, 150 do
				local s = shelf(100000)
				local long = 0
				local global = s.global
				if math.random() < 0.7 then
					global.wonder = { land = "toon", at = 100000 + math.random(0, 3000) }
					global.wonder.till = global.wonder.at + dog
				end
				s.busy = if math.random() < 0.3 then 100000 + 400 else nil
				for _ = 1, 40 do
					local own = math.random(200, 600)
					long = math.max(long, own)
					local from = 100000 + math.random(0, 9000)
					local at = s.marvel:Claim(from, own, NAMES[math.random(1, #NAMES)])
					expect(at >= from).toBe(true)
				end
				for due = 100000, 125000, 300 do
					local waits = gong(s, due) - due
					if waits > long + dog + 2 * (LONG + 2 * Clock.QUIET) then -- and two gaps that are a little too short for it
						error("a gong waits " .. waits .. " s")
					end
				end
				-- and nothing lies in anything else
				local all = {}
				for _, one in s.marvel.claims do
					table.insert(all, one)
				end
				if global.wonder then
					table.insert(all, global.wonder)
				end
				table.sort(all, function(a, b)
					return a.at < b.at
				end)
				for i = 2, #all do
					expect(all[i].at >= all[i - 1].till + Clock.QUIET).toBe(true)
				end
			end
		end)

		it("keeps the wonder of a land behind the walk of its own Hill", function()
			local s = shelf(100000)
			s.walks = 100400
			expect(s.marvel:_soonest("toon", 100000) > 100400).toBe(true)
		end)
	end)

	describe("Many hands on a cord", function()
		-- Whole hearts of these kinds.
		local function player(id: number, ...)
			local has = {}
			for _, kind in { ... } do
				has[kind] = true
			end
			return { UserId = id, has = has, save = { pulls = {} } }
		end
		local function pull(...)
			local players = { ... }
			local s = shelf(100000, players)
			local users = {}
			for _, p in players do
				s.marvel:Joined(p)
				if not p.looks then
					table.insert(users, p.UserId)
				end
			end
			s.global.hands.toon = users
			s.marvel:_threads("toon")
			return s.global
		end

		it(
			"lay their patches on each other first: ten different hearts are enough, without a dream",
			function()
				local whole = 0
				for _, piece in Hearts.List do
					whole += if string.match(piece.id, "^%a+") ~= "dream" then piece.twelfths else 0
				end
				expect(whole // 12 >= 10).toBe(true)
				local a = player(1, "baron", "wrong", "champion", "family")
				local b = player(2, "hole", "hill", "game", "shape", "rain")
				expect(pull(a).threads.toon ~= Cords.ALL).toBe(true)
				expect(pull(b).threads.toon ~= Cords.ALL).toBe(true)
				expect(pull(a, b).threads.toon).toBe(Cords.ALL)
			end
		)

		it("count the same heart once", function()
			local a, b = player(1, "baron", "wrong"), player(2, "baron", "wrong")
			expect(pull(a, b).threads.toon).toBe(pull(player(3, "baron", "wrong")).threads.toon)
		end)

		it("names somebody here who has what is still dark", function()
			local a, b = player(1, "baron", "wrong"), player(2, "hole")
			b.looks = true
			local global = pull(a, b)
			expect(global.could.toon["5"]).toBe(2)
			expect(global.could.toon["6"]).toBe(nil)
			expect(global.reach.toon).toBe(false)
		end)
	end)
end
