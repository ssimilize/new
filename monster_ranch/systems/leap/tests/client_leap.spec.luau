-- From the prompt to the first step in the other land, on the real client.
local RobloxMock = require("../../../scripts/runtime/RobloxMock")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function game(lag: number?): (any, any, any, any)
		local h = t.TestKernel.new({ systems = { "bag", "big", "land", "friends", "mount", "leap" } })
		local p = h:Join()
		local c = t.ClientHarness.new(h, p, {
			clients = { "big", "land", "friends", "mount", "hud", "leap" },
			network = { lag = lag },
		})
		c:Advance(0.5)
		local board
		for _, row in h:System("Leap"):Boards("toon") do
			if row.to == "jelly" then
				board = row
			end
		end
		h:System("Mount"):Put(p, board.x, board.y, board.z - 12, "test")
		c:Advance(1.2)
		return h, p, c, board
	end
	local function go(c, board)
		local Leap = c.kernel:Get("Leap")
		for _, row in Leap:Boards() do
			if row.land == board.land and row.to == board.to then
				c.world:Run(function()
					Leap:Go(row)
				end)
			end
		end
		return Leap
	end

	describe("Leap on the screen", function()
		it("Toon to the Jelly Lagoon in ten seconds, and nobody holds her afterwards", function()
			local h, p, c, board = game(0.2)
			local Leap = go(c, board)
			c:Advance(1)
			-- What the engine says for the space bar, the jump button of a phone and A on a pad.
			RobloxMock.fire(c.world.game:GetService("UserInputService"), "JumpRequest")
			c:Advance(1)
			expect(Leap:Flying() ~= nil).toBe(true)
			expect(Leap:Flying().id > 0).toBe(true)
			expect(Leap:Flying().quality < 3).toBe(true) -- the tap was heard, a quarter of a second early
			expect(h:System("Mount"):Busy(p)).toBe("leap")
			c:Advance(8.4)
			expect(Leap:Flying()).toBe(nil)
			c:Advance(0.6)
			local at = h:System("Mount"):Where(p)
			expect(at.land).toBe("jelly")
			expect(h:System("Mount"):Busy(p)).toBe(nil)
			expect(c.kernel:Get("Mount"):Busy()).toBe(nil)
			local here = c.kernel:Get("Mount"):Place().Position
			expect(math.abs(here.X - at.x) + math.abs(here.Z - at.z) < 80).toBe(true)
			expect(#c:Problems()).toBe(0)
		end)

		it("the picture is never blind on the way, neither a kitten's nor a Hill's", function()
			for size = 0, 3, 3 do
				local h, p, c, board = game(0.1)
				local eyes = require("../../../core/tests/BlindHelp")(c)
				if size > 0 then
					for reason in t.Content("Big").GRANTS do
						h:System("Big"):Grant(p, reason)
					end
					h:System("Big"):SetSize(p, h:System("Mount"):Lead(p), size)
					c:Advance(1)
				end
				go(c, board)
				for _ = 1, 30 * 15 do
					c:Advance(1 / 30, 1 / 30)
					eyes.look(1 / 30)
				end
				expect(h:System("Mount"):Where(p).land).toBe("jelly")
				eyes.good()
			end
		end)

		it("a no of the server puts her softly back", function()
			local h, p, c, board = game()
			local Leap = go(c, board)
			h:System("Mount"):Take(p, "ring")
			c:Advance(3)
			expect(Leap:Flying()).toBe(nil)
			h:System("Mount"):Give(p, "ring")
			c:Advance(0.3)
			expect(c.kernel:Get("Mount"):Busy()).toBe(nil)
		end)
	end)
end
