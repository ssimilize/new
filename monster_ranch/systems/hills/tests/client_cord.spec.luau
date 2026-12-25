-- The cord of a land and the song of a Hill on a true client: she really stands at the tassel until it gives, and hears that it has.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Cords = t.Shared("Hills", "Config"), t.Shared("Hills", "Cords")
	local Wonders = t.Content("Wonders")
	local start = require("./Whole")(t).start
	local CALM = 1798200000 // Wonders.HOUR * Wonders.HOUR + Wonders.FIRST + Wonders.HOUR / 2 - 300

	local function ready(sewn)
		local row = Config.ByKey.g_toon_1
		local w = start(row, 1, CALM, { "story" }) -- without it she has no hearts on her screen
		local p = w.players[1].p
		if sewn then
			for _, piece in t.Content("Hearts").List do -- a whole patch: all ten threads are lit by her alone
				w.h:System("Story"):Sew(p, "toon", piece.id)
			end
		end
		w.Big:SetSize(p, w.Mount:Lead(p), 0)
		w.heard = {}
		local Sound = w.c.kernel.Core.Stage.Sound
		for _, name in { "Play", "Voice" } do
			local real = Sound[name]
			Sound[name] = function(self, what, more, ...)
				w.heard[if name == "Voice" then what .. " " .. more else what] = true
				return real(self, what, more, ...)
			end
		end
		function w.go(x, z)
			w.Mount:Put(p, x, w.h:System("Land"):Height(x, z), z, "test")
		end
		return w, p, row
	end

	describe("The cord on a screen", function()
		it("gives under her hand, and she hears and sees that it has", function()
			local w, p = ready(true)
			local c, root, cord = w.c, w.h.kernel.State:GlobalRoot("Hills"), Cords.ById.toon
			w.go(cord.x + 40, cord.z)
			c:Advance(20) -- the light climbs the threads, the tassel comes down
			w.go(cord.x + 3, cord.z)
			c:Advance(Cords.HOLD + 2)
			expect(root.wonder and root.wonder.land).toBe("toon")
			expect(table.find(root.wonder.by or {}, p.UserId) ~= nil).toBe(true)
			expect(w.heard["hill.gong"]).toBe(true)
			c:Advance(4)
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("The song of a Hill", function()
		it("calls it from the lake", function()
			local w, _, row = ready(true)
			w.go(114, 72)
			w.c:Advance(1)
			w.c.world:Run(function()
				w.c.kernel:_cue(row.song.cue):Fire()
			end)
			w.c:Advance(2)
			local up = w.Hills:Awake()
			expect(up and up.key).toBe(row.key)
			expect(up.called).toBe(true)
			expect(w.c:Problems()).toEqual({})
		end)

		it("makes it stir for whoever has not all its hearts", function()
			local w, _, row = ready(false)
			w.go(114, 72)
			w.c:Advance(1)
			w.c.world:Run(function()
				w.c.kernel:_cue(row.song.cue):Fire()
			end)
			w.c:Advance(2)
			expect(w.Hills:Awake()).toBe(nil)
			expect(w.heard["staticat yawn"]).toBe(true)
			expect(w.c:Problems()).toEqual({})
		end)
	end)
end
