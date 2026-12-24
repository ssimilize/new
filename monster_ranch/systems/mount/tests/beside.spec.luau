-- The hero on her own feet and the monster at her side, as numbers: milliseconds.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Motion, Beside = t.Shared("Mount", "Motion"), t.Shared("Mount", "Beside")
	local Solids, Config = t.Shared("Mount", "Solids"), t.Shared("Mount", "Config")
	local Rules = t.Content("Big")
	local DT = 1 / 60

	local function meadow(things: { any }?): any
		local solids = Solids.new()
		for i, row in things or {} do
			solids:Set("t" .. i, row[1], row[2], 0, row[3], 0, row[4] or 1, {})
		end
		return {
			ground = function()
				return 0
			end,
			floor = function(...)
				return solids:Floor(...)
			end,
			push = function(...)
				return solids:Push(...)
			end,
			roof = function(...)
				return solids:Roof(...)
			end,
		}
	end
	-- Off the back of a body of this size, as Mount does it.
	local function off(size: number): (any, any)
		local me = Motion.new(0, 0, 0, 0, size)
		local hop = Config.FOOT.off[size + 1]
		return Beside.new(me), Motion.afoot(me, 0, me.tall * 0.95, 0, hop[2], hop[1], -hop[3])
	end
	local function run(pal: any, her: any, seconds: number, x: number, z: number, world: any, each: any?)
		for _ = 1, seconds / DT do
			local high = her.y - her.level > Config.FOOT.sails
			her.law = if her.air and (high or her.glides) then Config.FOOT.glide else nil
			Motion.step(her, { x = x, z = z, hold = her.law ~= nil }, DT, world)
			her.x, her.z = Beside.out(pal, her.x, her.y, her.z, her.tall)
			Beside.step(pal, her, DT, world)
			if each then
				each()
			end
		end
	end
	local function between(a: any, b: any): number
		return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
	end

	describe("On her own feet", function()
		it(
			"she strokes it: it comes so near that her hand gets there, turns to her, and stays until she has had enough",
			function()
				for size = 0, 3 do
					local pal, her = off(size)
					run(pal, her, 9, 0, 0, meadow())
					local thick = Config.FEEL[size + 1].wide * pal.tall * 1.1 -- how fat it is there
					pal.cuddle = 9
					run(pal, her, 5, 0, 0, meadow(), function()
						pal.cuddle = between(pal, her) - thick
					end)
					expect(pal.cuddle < 1.75 and pal.cuddle > 0).toBe(true)
					expect(pal.mood).toBe("waits")
					local x, z = pal.x, pal.z
					run(pal, her, 5, 0, 0, meadow(), function()
						pal.cuddle = between(pal, her) - thick
					end)
					expect(math.abs(pal.x - x) + math.abs(pal.z - z) < 0.2).toBe(true)
					if size < 3 then
						local want = math.atan2(pal.x - her.x, pal.z - her.z)
						expect(math.abs(Motion.wrap(pal.yaw - want)) < 0.7).toBe(true)
					end
					pal.cuddle = nil
					run(pal, her, 5, 0, 0, meadow())
					expect(pal.goes).toBe(false)
				end
			end
		)

		it("off every size she comes down beside it, and stands", function()
			for size = 0, 3 do
				local pal, her = off(size)
				run(pal, her, 9, 0, 0, meadow())
				expect(her.air).toBe(false)
				expect(her.y).toBe(0)
				expect(between(pal, her) > pal.tall * Config.FEEL[size + 1].wide * 0.8).toBe(true)
				expect(her.tall).toBe(Config.FOOT.studs)
			end
		end)

		it("from a hill she sails far with one thumb, and never falls hard", function()
			local pal, her = off(3)
			local fastest, t = 0, 0
			run(pal, her, 9, 0, -1, meadow(), function()
				if her.air then
					t += DT
					fastest = math.max(fastest, -her.vy)
				end
			end)
			expect(t > 4 and t < 9).toBe(true)
			expect(-her.z > 130).toBe(true)
			expect(fastest < 40).toBe(true)
		end)

		it("walks at her own pace, and the monster of every size is at her side", function()
			for size = 0, 3 do
				local pal, her = off(size)
				local world = meadow()
				run(pal, her, 9, 0, 0, world)
				local x = her.x
				local furthest = 0
				run(pal, her, 14, 1, 0, world, function()
					furthest = math.max(furthest, between(pal, her))
				end)
				expect(math.abs((her.x - x) / 14 - Config.FOOT.speed) < 1.5).toBe(true)
				expect(furthest < pal.tall * 0.8 + 26).toBe(true)
				expect(pal.jumps).toBe(0)
				-- and never inside it
				expect(between(pal, her) > pal.tall * Config.FEEL[size + 1].wide * 0.8).toBe(true)
				run(pal, her, 5, 0, 0, world)
				expect(pal.mood).toBe("sits")
				expect(Motion.speed(pal) < 0.1).toBe(true)
			end
		end)

		it("she turns round and round: it does not dance about her", function()
			local pal, her = off(1)
			local world = meadow()
			run(pal, her, 3, 0, 0, world)
			local way, last = 0, { x = pal.x, z = pal.z }
			for i = 1, 40 do
				run(pal, her, 0.25, math.cos(i * 0.8), math.sin(i * 0.8), world, function()
					way += between(pal, last)
					last.x, last.z = pal.x, pal.z
				end)
			end
			expect(way < 90).toBe(true) -- she has run 180
		end)

		it("nudges her after twenty seconds, for a moment, and again later", function()
			local pal, her = off(1)
			local asked, before = 0, ""
			run(pal, her, 70, 0, 0, meadow(), function()
				if pal.mood == "asks" and before ~= "asks" then
					asked += 1
				end
				before = pal.mood
			end)
			expect(asked).toBe(2)
		end)

		it("called, it comes from anywhere, also past a wall of cottages, or is simply there", function()
			for size = 0, 3 do
				local world = meadow({
					{ "toon/cottage", 0, -60 },
					{ "toon/cottage", 24, -60 },
					{ "toon/cottage", -24, -60 },
				})
				local pal, her = off(size)
				run(pal, her, 9, 0, 0, world)
				her.x, her.z = 0, -120
				pal.called = true
				local seconds = 0
				while not Beside.near(pal, her) and seconds < 12 do
					run(pal, her, 0.1, 0, 0, world)
					seconds += 0.1
				end
				expect(seconds < 11).toBe(true)
			end
		end)

		it("somebody put her somewhere else: it is there too", function()
			local pal, her = off(2)
			local world = meadow()
			run(pal, her, 2, 0, 0, world)
			her.x, her.z = 1500, 900
			run(pal, her, 0.5, 0, 0, world)
			expect(between(pal, her) < 40).toBe(true)
			expect(pal.jumps).toBe(1)
			expect(Rules.SIZES[pal.size + 1].studs).toBe(pal.tall)
		end)
	end)
end
