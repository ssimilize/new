--# selene: allow(unused_variable)
-- Big Mama's jump of the day on the client, with good and bad networks.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Yard = require("./Yard")(t)
	local FRAME = Yard.FRAME

	local WITH = { "ranch", "seesaw" }

	describe("Big Mama", function()
		it("leaps in the frame of the tap, the server agrees, and she goes home to bed", function()
			local h, p, c, _, parts = Yard.world({ clients = WITH })
			local mama = parts.mama
			expect(mama.State).toBe("doze")
			local called = Yard.heard(c, "Seesaw.Called")
			local jumped = 0
			h.kernel.Bus:Subscribe("Ranch.MamaJumped", function()
				jumped += 1
			end)
			c:Click(Yard.named(c, "Mama"))
			expect(#called).toBe(1)
			expect(called[1][1].by).toBe("mama")
			expect(mama.State).toBe("up")
			c:Advance(6, FRAME)
			expect(jumped).toBe(1)
			expect(c:Store("session.Ranch.mama")).toBe(false)
			-- The server's launch and the one that was played are the same height.
			c:Advance(16, FRAME)
			expect(mama.State).toBe("sleep")
			expect((mama.body.place.Position - mama.bed.Position).Magnitude < 1).toBe(true)
			c:Click(Yard.named(c, "Mama"))
			c:Advance(2, FRAME)
			expect(mama.State).toBe("sleep")
			expect(#called).toBe(1)
			expect(c:Problems()).toEqual({})
		end)

		it("a lossy, slow server: one jump, and it counts", function()
			local h, p, c, _, parts =
				Yard.world({ clients = WITH, network = { lag = 0.3, loss = 0.4, seed = 3 }, settle = 4 })
			c:Click(Yard.named(c, "Mama"))
			c:Advance(9, FRAME)
			expect(h:System("Ranch"):MamaAwake(p)).toBe(false)
			c:Advance(16, FRAME)
			expect(parts.mama.State).toBe("sleep")
			expect(c:Problems()).toEqual({})
		end)

		it("asleep, she only turns over, as often as one likes", function()
			local h, p, c, _, parts = Yard.world({
				clients = WITH,
				before = function(h, p)
					h:System("Ranch"):SpendMama(p)
				end,
			})
			local called, stirred = Yard.heard(c, "Seesaw.Called"), Yard.heard(c, "Ranch.MamaStirred")
			expect(parts.mama.State).toBe("sleep")
			c:Advance(8, FRAME)
			c:Click(Yard.named(c, "Mama")) -- the first tap makes what is kept: the buzz in the hand
			c:Advance(12, FRAME)
			table.clear(stirred)
			local before = Yard.count(c)
			for _ = 1, 10 do
				c:Click(Yard.named(c, "Mama"))
				c:Advance(0.7, FRAME)
			end
			expect(#called).toBe(0)
			expect(#stirred).toBe(10)
			c:Advance(20, FRAME)
			expect(Yard.count(c) <= before).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("woken a second time she yawns and says what she would like, until she jumps", function()
			local h, p, c, _, parts = Yard.world({
				clients = WITH,
				before = function(h, p)
					h:System("Ranch"):SpendMama(p)
				end,
			})
			local mama = parts.mama
			expect(mama.State).toBe("sleep")
			h:Section(p, "Ranch").mama = 0
			c:Advance(6, FRAME) -- the server looks every three seconds
			expect(mama.State).toBe("doze")
			expect(mama.unsay ~= nil).toBe(true)
			c:Click(Yard.named(c, "Mama"))
			c:Advance(0.3, FRAME)
			expect(mama.State).toBe("up")
			expect(mama.unsay).toBe(nil)
			expect(c:Problems()).toEqual({})
		end)

		it("lent to another show: a body, quiet, no jump of the day, and back to bed", function()
			local h, p, c, ranch, parts = Yard.world({ clients = WITH })
			local mama = parts.mama
			local called, stirred = Yard.heard(c, "Seesaw.Called"), Yard.heard(c, "Ranch.MamaStirred")
			local before
			ranch:MamaBack() -- nobody has her: nothing happens
			expect(mama.State).toBe("doze")
			for round = 1, 3 do
				local body = ranch:BorrowMama("Opening")
				expect(body == mama.body).toBe(true)
				expect(ranch:BorrowMama("Opening")).toBe(nil)
				expect(mama.State).toBe("up")
				-- She is where the other one puts her, and stays there.
				local there = mama.bed * c.globals.CFrame.new(0, 0, -45)
				body:Place(there)
				mama:Tap()
				mama:Yawn()
				c:Advance(2, FRAME)
				expect((body.place.Position - there.Position).Magnitude < 1).toBe(true)
				for _, bird in mama.birds do
					expect((bird.thing:GetPivot().Position - mama.bed.Position).Magnitude > 100).toBe(true)
				end
				ranch:MamaBack()
				expect(mama.State).toBe("home")
				expect(ranch:BorrowMama("Opening")).toBe(nil)
				c:Advance(14, FRAME)
				expect(mama.State).toBe("doze")
				expect((body.place.Position - mama.bed.Position).Magnitude < 1).toBe(true)
				for _, bird in mama.birds do
					expect(bird.home).toBe(true)
				end
				before = before or Yard.count(c)
				expect(Yard.count(c) <= before).toBe(true)
			end
			expect(#called).toBe(0)
			expect(#stirred).toBe(0)
			expect(h:System("Ranch"):MamaAwake(p)).toBe(true)
			-- Her own jump is hers: MamaBack does not end it.
			c:Click(Yard.named(c, "Mama"))
			expect(#called).toBe(1)
			ranch:MamaBack()
			expect(mama.State).toBe("up")
			expect(c:Problems()).toEqual({})
		end)

		it("without a seesaw she just turns over", function()
			local h, p, c, _, parts = Yard.world()
			c:Click(Yard.named(c, "Mama"))
			c:Advance(1, FRAME)
			expect(parts.mama.State).toBe("doze")
			expect(h:System("Ranch"):MamaAwake(p)).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
