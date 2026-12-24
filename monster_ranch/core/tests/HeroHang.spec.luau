-- What hangs on her and moves by itself (core/client/Hero/Hang): what it is told lies around it, with a hero who is only numbers.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Hang, Fur = t.Core("client", "Hero.Hang"), t.Core("client", "Hero.Fur")
	local V3, CF = t.Roblox.Vector3, t.Roblox.CFrame

	local function set(k: number?): any
		local s: any = { on = 0, made = 0 }
		s.place = CF.new(0, 0, 0)
		s.hero = {
			_k = k or 1,
			Ready = function()
				return true
			end,
			Feet = function()
				return s.place
			end,
			At = function()
				return CF.new(0, 4, 0)
			end,
			Effect = function(_, piece)
				s.on += 1
				s.made += 1
				s.piece = piece
				return {
					Stop = function()
						s.on -= 1
					end,
				}
			end,
		}
		s.hang = Hang.new(s.hero)
		return s
	end

	describe("Hero: what hangs on her", function()
		it("begins when one sees her, changes when it has grown, and is let go when nobody looks", function()
			local s = set()
			s.hang:Step(0.1, true)
			expect(s.made).toBe(0)
			s.hang:Wear("two hands")
			s.hang:Step(0.1, false)
			expect(s.made).toBe(0)
			for _ = 1, 5 do
				s.hang:Wear("two hands")
				s.hang:Step(0.1, true)
			end
			expect({ s.on, s.made }).toEqual({ 1, 1 })
			s.hang:Wear("three hands")
			s.hang:Step(0.1, true)
			expect({ s.on, s.made, s.piece }).toEqual({ 1, 2, "three hands" })
			-- A blink is no reason to begin anew.
			s.hang:Step(0.5, false)
			expect(s.on).toBe(1)
			s.hang:Step(1, false)
			expect(s.on).toBe(0)
			s.hang:Step(0.1, true)
			s.hang:Wear(nil)
			expect({ s.on, s.hero.Bodies, s.hero.Ground }).toEqual({ 0, nil, nil })
		end)

		it("lies on the back of her monster in every size, behind the seat and under the skin", function()
			for form, height in { 2, 8, 26, 96 } do
				local fur = Fur.of("mossbun", form)
				local stud = fur.stud * height
				local k = if form == 1 then 0.25 else 1
				local s = set(k)
				-- She sits up there and looks north; the monster stands on 10.
				local seat = CF.new(5, 10 + height * 0.8, 7)
				s.place = seat
				s.hang:Wear("a scarf")
				s.hang:Step(0.1, true, {
					fur = fur,
					frame = seat,
					stud = stud,
					critter = { place = CF.new(5, 10, 7) },
				})
				expect(#s.hero.Bodies).toBe(2)
				expect(math.abs(s.hero.Ground - (seat.Y - height * 0.8 / k)) < 0.01).toBe(true)
				for _, body in s.hero.Bodies do
					for _, at in { body.a, body.b } do
						-- As the seat sees it, in studs of the rider: under her skin, as thick as it says.
						local own = (at - seat.Position) * k / stud
						local under = Fur.skin(fur, own)
						if under > -0.05 then
							error(
								string.format(
									"size %d: %s of the body is %.2f under",
									form - 1,
									tostring(own),
									under
								)
							)
						end
						expect(math.abs(own.X) < 1).toBe(true)
					end
					expect(body.r * k / stud < 1.11 and body.r * k / stud > 0.29).toBe(true)
				end
				-- And her skin behind the seat is where that body ends: the wool lies on it, or as good as.
				local skin = Fur.near(fur, V3.new(0, 0.3, 0.8))
				local least = math.huge
				for _, body in s.hero.Bodies do
					for _, at in { body.a, body.b } do
						least = math.min(least, (skin - (at - seat.Position) * k / stud).Magnitude)
					end
				end
				if least > 1.12 or least < 0.25 then
					error(
						string.format(
							"size %d: the skin is %.2f from the middle of the body",
							form - 1,
							least
						)
					)
				end
			end
		end)

		it("goes round the neck of whoever stands beside, but not of a rider on a kitten", function()
			local s = set()
			local other, small = set().hero, set(0.25).hero
			s.hang:Wear("twenty hands", { other, small })
			s.hang:Step(0.1, true)
			expect(#s.hero.Necks).toBe(1)
			expect(s.hero.Necks[1].place.Position).toEqual(V3.new(0, 4, 0))
			other._gone = true
			s.hang:Step(0.1, true)
			expect(s.hero.Necks).toBe(nil)
		end)
	end)
end
