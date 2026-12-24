-- The three stones before its nose: a kitten, a horse and a house play them, and the friend of the land wakes.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Event = t.Shared("Hills", "Config"), t.Shared("Hills", "Event")
	local Hearts = t.Content("Hearts")
	local start = require("./Whole")(t).start

	describe("The chord", function()
		it("calls the Hill when its land trusts her, and is only three stones before", function()
			local row = Config.Rows[1]
			local w = start(row, 1, 1790000400 + 60) -- a minute after a gong: nobody is called shortly before one
			local c, one = w.c, w.players[1]
			local Story, key = w.h:System("Story"), w.Mount:Lead(one.p)
			local trust = false
			-- The story of this screen is not loaded: only what the stones ask it.
			local Hills = c.kernel:Get("Hills")
			local real = c.kernel.Get
			function c.kernel.Get(self, name, ...)
				if name == "Story" then
					return {
						Hearts = function()
							return if trust then 10 else 0
						end,
					}
				end
				return real(self, name, ...)
			end
			local function play()
				for size = 0, 2 do
					w.Big:SetSize(one.p, key, size)
					one.b.x, one.b.z =
						Event.world(row, Config.STONES[size + 1][1], Config.STONES[size + 1][2])
					w.put(one)
					c:Advance(3)
				end
				c:Advance(1.5)
			end
			play()
			expect(Hills:Awake()).toBe(nil)
			trust = true
			for _, piece in Hearts.List do
				Story:Sew(one.p, row.land, piece.id)
			end
			play()
			expect(Hills:Awake() ~= nil).toBe(true)
			expect(Hills:Awake().key).toBe(row.key)
			expect(Hills:Awake().called).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
