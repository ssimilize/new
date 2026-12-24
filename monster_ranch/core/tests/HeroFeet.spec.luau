-- How she gets off her monster and flies down from a hill (core/client/Hero/Feet), and her footsteps under its paws (Paws): the rules,
-- with a hero who is only numbers. That Mount and she agree is in systems/hero/tests/client_feet.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Feet, Paws = t.Core("client", "Hero.Feet"), t.Core("client", "Hero.Paws")
	local Poses = t.Package("Wear").Poses
	local V3, CF = t.Roblox.Vector3, t.Roblox.CFrame

	local function set(look: any?): any
		local s: any = { said = {}, gusts = 0, pressed = 0 }
		local mover = {
			time = 0,
			Press = function()
				s.pressed += 1
			end,
			Said = function(word)
				table.insert(s.said, word)
			end,
		}
		s.hero = {
			_mover = mover,
			_k = 1,
			_look = look or {},
			Wind = function() end,
			Effect = function()
				s.gusts += 1
				return {
					state = {},
					Stop = function()
						s.gusts -= 1
					end,
				}
			end,
		}
		s.feet = Feet.new(s.hero)
		s.place, s.names = CF.new(0, 100, 0), {}
		s.foot = { speed = 34, turn = 0, vy = -15, air = true, glides = true, swim = 0 }
		-- each(place, shift, name) after every frame
		function s.go(seconds: number, dt: number, each: any?)
			for _ = 1, math.floor(seconds / dt + 0.5) do
				mover.time += dt
				s.place += V3.new(0, s.foot.vy * dt, -s.foot.speed * dt)
				local place, shift, name = s.feet:Step(dt, s.place, s.foot, "fall", 1)
				s.names[name] = (s.names[name] or 0) + 1
				if each then
					each(place, shift, name)
				end
			end
		end
		function s.heard(word: string): number
			local n = 0
			for _, one in s.said do
				n += if one == word then 1 else 0
			end
			return n
		end
		return s
	end

	describe("Hero: off her monster", function()
		it("has a movement for everything it names", function()
			for _, off in Poses.Feet.OFF do
				for _, side in { off.left, off.right } do
					expect(side[1][1]).toBe(0)
					for _, key in side do
						expect(Poses.ROWS[key[2]] ~= nil).toBe(true)
					end
				end
			end
			for _, by in Poses.Feet.GLIDE do
				for _, key in { "still", "turn", "dive" } do
					expect(by[key] == nil or Poses.ROWS[by[key]] ~= nil).toBe(true)
				end
			end
			for _, name in { "browleap", "skydive", "glidebarrel", "tuck" } do
				expect(Poses.ROWS[name] ~= nil).toBe(true)
			end
		end)

		it("leaves the saddle and arrives where Mount has her, without a jump in the picture", function()
			for size = 0, 2 do
				for _, dt in { 1 / 60, 1 / 20 } do
					local s = set()
					local tall = ({ 2, 8, 26 })[size + 1]
					-- A monster nobody has the fur of: down its side she falls as Mount does.
					local critter = { line = "nobody", place = CF.new(0, 0, 0), height = tall }
					s.feet:Off(CF.new(0, tall, 0), critter, size)
					expect(s.feet:Hopping()).toBe(true)
					local vy, y, last, worst = 26, tall, V3.new(0, tall, 0), 0
					local ends
					for _ = 1, math.floor(1.6 / dt) do
						vy = math.max(vy - 175 * dt, -75)
						y = math.max(y + vy * dt, 0)
						s.place = CF.new(6, y, 0)
						s.foot = { speed = 0, turn = 0, vy = vy, air = y > 0, glides = false }
						local place = s.feet:Step(dt, s.place, s.foot, "stand", 1)
						worst = math.max(worst, (place.Position - last).Magnitude / dt)
						last = place.Position
						ends = place
					end
					expect(s.feet:Hopping()).toBe(false)
					expect((ends.Position - s.place.Position).Magnitude).toBeLessThan(0.01)
					expect(worst).toBeLessThan(150) -- studs a second
				end
			end
		end)
	end)

	describe("Hero: down from a hill", function()
		it("opens what she has on her back once, and a leaf when she has nothing", function()
			expect(Feet.by({})).toBe("leaf")
			local s = set()
			s.go(1, 1 / 60)
			expect({ s.heard("open"), s.pressed, s.gusts }).toEqual({ 1, 1, 1 })
			expect(s.names.glideleaf ~= nil).toBe(true)
			s.foot.air, s.foot.vy, s.foot.speed = false, 0, 10
			s.go(0.2, 1 / 60)
			expect({ s.heard("down"), s.gusts }).toEqual({ 1, 0 })
			expect(s.feet.Open).toBe(nil)
		end)

		it("leans into a bend and comes level again, as far in a slow frame as in a fast one", function()
			local leans = {}
			for _, dt in { 1 / 60, 1 / 20 } do
				local s = set()
				s.go(0.5, dt)
				s.foot.turn = 1.4
				s.go(0.9, dt)
				table.insert(leans, s.feet.roll)
				expect(math.abs(s.feet.roll) > 0.2).toBe(true)
				s.foot.turn = 0
				s.go(6, dt)
				expect(math.abs(s.feet.roll)).toBeLessThan(0.05)
			end
			expect(math.abs(leans[1] - leans[2])).toBeLessThan(0.08)
		end)

		it("turns once round for joy when it goes straight ahead, and stands upright again", function()
			for _, dt in { 1 / 60, 1 / 20 } do
				local s = set()
				local down = 0
				s.go(3, dt, function(place, shift)
					local up = (place * (shift or CF.new())).LookVector
					down = math.max(down, -up:Dot(place.LookVector))
				end)
				expect(s.heard("whirl")).toBe(1)
				expect(down > 0.9).toBe(true) -- she has looked back once
				expect(s.feet.barrel).toBe(nil)
			end
		end)

		it("goes on over her shoulder when she comes down fast", function()
			local s = set()
			s.foot.vy = -70
			s.go(0.6, 1 / 60)
			s.foot.air, s.foot.vy, s.foot.speed = false, 0, 30
			s.names = {}
			s.go(1, 1 / 60)
			expect((s.names.tuck or 0) > 20).toBe(true)
			expect((s.names.fall or 0) > 10).toBe(true) -- and then what the walker says
		end)
	end)

	describe("Hero: footsteps", function()
		it("lie under the paws, one after the other, and stay where they were made", function()
			local paws = Paws.new({ _k = 1, Tall = 5 }, 2)
			local ride = { critter = { place = CF.new(100, 0, 0), height = 26 }, size = 2, speed = 36 }
			local downs, was = 0, nil
			paws:Step(1 / 30, ride)
			-- The world as an effect sees it: smaller, around one place that does not move.
			local about, k = paws.Whole._about, paws.Whole._k
			for i = 1, 90 do
				ride.critter.place = CF.new(100, 0, -i * 36 / 30)
				paws:Step(1 / 30, ride)
				expect(paws.Whole._about).toBe(about)
				local left, right = paws:At("leftankle").Position, paws:At("rightankle").Position
				local flat = if left.Y < right.Y then "left" else "right"
				if flat ~= was then
					downs += 1
					was = flat
				end
				local there = about + (paws:Feet().Position - about) * k
				expect((there - ride.critter.place.Position).Magnitude).toBeLessThan(0.01)
			end
			-- 108 studs in steps of 13.
			expect(math.abs(downs - 9) <= 1).toBe(true)
			expect(paws.Tall).toBe(5) -- everything else is hers
		end)
	end)
end
