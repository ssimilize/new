-- Somebody who comes in the middle. The whole event: client_*.spec.luau.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, start = t.Shared("Hills", "Config"), require("./Whole")(t).start

	describe("A Hill on the screen", function()
		it("shows one who arrives in the middle what all see", function()
			local row = Config.Rows[1]
			local w = start(row, 2)
			w.gong()
			w.c:Advance(13)
			local late = w.h:Join()
			local c = t.ClientHarness.new(w.h, late, {
				clients = { "big", "land", "friends", "mount", "hud", "world_toon", "hills" },
				ground = false,
			})
			expect(w.Hills:Awake() and w.Hills:Awake().mood).toBe("itch")
			local waited = 0
			while not c.kernel:Get("Hills"):Awake() and waited < 10 do
				c:Advance(1)
				waited += 1
			end
			if waited >= 10 then
				error("after ten seconds she knows nothing of it: " .. table.concat(c:Problems(), " | "))
			end
			expect(c.kernel:Get("Hills"):Awake().mood).toBe("itch")
			expect(c.kernel:Get("Hills"):Where() ~= nil).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
