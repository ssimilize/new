-- The living face, as numbers: eyes that move are the eyes of the painted face, and what she feels has a face for it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Wear = t.Package("Wear")
	local Face, Gaze, Mood = Wear.Face, Wear.Gaze, Wear.Mood
	local SIDE = 128
	local FACE = { skin = 0xFFD9BE, eye = 0xF08A24, eye2 = 0xFFD65A }

	local function face(eyes: string, pupils: string?): any
		local one = table.clone(FACE)
		one.eyes, one.pupils = eyes, pupils
		return one
	end
	local function lay(picture: buffer, pixels: buffer, x: number, y: number, wide: number, tall: number)
		for row = 0, tall - 1 do
			buffer.copy(picture, ((y + row) * SIDE + x) * 4, pixels, row * wide * 4, wide * 4)
		end
	end
	-- How many texels are clearly another colour.
	local function apart(a: buffer, b: buffer): number
		local count = 0
		for at = 0, SIDE * SIDE * 4 - 4, 4 do
			local most = 0
			for k = 0, 2 do
				most = math.max(most, math.abs(buffer.readu8(a, at + k) - buffer.readu8(b, at + k)))
			end
			if most > 24 then
				count += 1
			end
		end
		return count
	end

	describe("eyes that move", function()
		it("are the painted ones when nothing is said, for every row of eyes", function()
			for id in Face.EYES do
				local whole = Face.paint(face(id), "neutral", SIDE)
				local picture = Face.paint(face(id), "neutral", SIDE)
				for i = 1, 2 do
					local eye = Gaze.new(face(id), "neutral", SIDE, i)
					expect(eye.moves).toBe(true)
					local pixels, x, y, wide, tall = eye:Write({})
					expect(buffer.len(pixels)).toBe(wide * tall * 4)
					expect(x >= 0 and y >= 0 and x + wide <= SIDE and y + tall <= SIDE).toBe(true)
					lay(picture, pixels, x, y, wide, tall)
				end
				local off = apart(whole, picture)
				if off > 6 then
					error(id .. ": " .. off .. " texels are not as painted")
				end
			end
		end)

		it("look left and right, blink with the mouth as it was, and leave nothing behind", function()
			for _, id in { "star", "screen", "bead", "galaxy" } do
				local eye = Gaze.new(face(id), "happy", SIDE, 2)
				local whole = Face.paint(face(id), "happy", SIDE)
				local function after(states: { any }): buffer
					local picture = buffer.create(buffer.len(whole))
					buffer.copy(picture, 0, whole)
					local was = nil
					for _, state in states do
						local pixels, x, y, wide, tall, now = eye:Write(state, was)
						was = now
						lay(picture, pixels, x, y, wide, tall)
					end
					return picture
				end
				local rest = after({ {} })
				local left, right = after({ { x = -1 } }), after({ { x = 1 } })
				expect(apart(left, right) > 8).toBe(true)
				local shut = after({ { lid = 2 } })
				expect(apart(shut, rest) > 20).toBe(true)
				-- Whatever was before: the same state is the same picture.
				local again = after({
					{ x = -1 },
					{ lid = 1, y = 1 },
					{ lid = 2 },
					{ sx = 1.4, sy = 1.4, turn = 1 },
					{},
				})
				expect(apart(again, rest)).toBe(0)
				-- Below the eye nothing has moved: her mouth stays open in a blink.
				for at = SIDE * 100 * 4, SIDE * 110 * 4 - 4, 4 do
					expect(buffer.readu32(shut, at)).toBe(buffer.readu32(whole, at))
				end
			end
		end)

		it("stay as they are where a look keeps them shut", function()
			expect(Gaze.new(face("star"), "joy", SIDE, 1).moves).toBe(false)
			expect(Gaze.new(face("star"), "wink", SIDE, 1).moves).toBe(true)
			expect(Gaze.new(face("star"), "wink", SIDE, 2).moves).toBe(false)
		end)
	end)

	describe("moods", function()
		local function known(name: string)
			if not Face.OF[name] then
				error("no face is called " .. name)
			end
		end
		local function run(mood: any, seconds: number, state: any): { [string]: number }
			local seen = {}
			for _ = 1, math.ceil(seconds * 30) do
				local one = mood:Step(1 / 30, state)
				known(one.look)
				seen[one.look] = (seen[one.look] or 0) + 1
				assert(math.abs(one.x) <= 1 and math.abs(one.y) <= 1, "the eye leaves its place")
				assert(
					one.sx > 0.3 and one.sx < 2.2 and one.shine >= 0 and one.shine <= 1.3,
					"the pupil goes wild"
				)
			end
			return seen
		end

		it("have a face for everything that can happen to her", function()
			for name, row in Mood.FEEL do
				for _, part in row do
					known(part[1])
				end
				local mood = Mood.new()
				mood:Feel(name)
				local seen = run(mood, 4, { look = "neutral" })
				expect(seen[row[1][1]] ~= nil and seen.neutral ~= nil).toBe(true)
			end
			expect(Mood.FEEL.nothing).toBe(nil)
			Mood.new():Feel("nothing")
		end)

		it("never leave her standing like a doll, and never talk over somebody", function()
			local idle = run(Mood.new(3), 52, { look = "neutral", idle = true })
			expect(idle.yawn ~= nil and idle.calm ~= nil and idle.surprised ~= nil).toBe(true)
			-- Most of the time she just stands there.
			expect(idle.neutral > 52 * 30 * 0.5).toBe(true)
			local held = Mood.new(3)
			held:Feel("star")
			local seen = run(held, 2, { look = "sad", held = true, idle = true })
			expect(seen.sad > 50 and seen.sparkle == nil).toBe(true)
			local talks = Mood.new()
			talks:Say(2)
			seen = run(talks, 4, { look = "neutral" })
			expect(seen.talk > 5 and seen.talk2 > 3).toBe(true)
			local dive = run(Mood.new(), 5, { look = "determined", air = true, fall = 120 })
			expect(dive.gale > 5 and dive.gale2 > 5 and dive.determined > 30).toBe(true)
		end)

		it("are the same on two screens, and look where somebody says", function()
			local one, two = Mood.new(5), Mood.new(5)
			for i = 1, 300 do
				local a = one:Step(1 / 30, { look = "neutral", idle = true })
				local b = two:Step(1 / 30, { look = "neutral", idle = true })
				assert(a.x == b.x and a.blink[1] == b.blink[1] and a.look == b.look, "apart after " .. i)
			end
			local out
			for _ = 1, 10 do
				out = one:Step(1 / 30, { look = "neutral", x = 0.8, y = -0.5 })
			end
			expect(math.abs(out.x - 0.8) < 0.06 and math.abs(out.y + 0.5) < 0.06).toBe(true)
			-- Every sort of pupil moves in its own way, and none runs away.
			for id in Face.PUPILS do
				run(Mood.new(), 3, { look = "love", pupil = id, held = true })
				run(Mood.new(), 3, { look = "power", pupil = id, awake = 1 })
			end
		end)
	end)
end
