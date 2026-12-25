-- Whoever stands still takes nothing from the others: three hours of a server, and how often something great happens for everybody (gongs,
-- wonders, the giants of dusk, the Baron's train). With nobody, with one newcomer who puts the phone away, and with one more every quarter of an
-- hour. 25 Dec 2026: a first Hill that went before everything else was kept for one idle newcomer again and again: one gong in two hours, and
-- nothing else at all. The train comes only every 95 minutes: twice in three hours, once at the least.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local SYSTEMS = {
		"big",
		"bag",
		"land",
		"friends",
		"mount",
		"wild",
		"hold",
		"story",
		"home",
		"nests",
		"hills",
		"train",
		"dusk",
	}
	local FROM, HOURS, STEP, EVERY = 1797000000, 3, 5, 900

	local function lives(joins: (number) -> boolean, begun: boolean?): { [string]: number }
		local h = t.TestKernel.new({ systems = SYSTEMS, startTime = FROM })
		local root = h.kernel.State:GlobalRoot("Hills")
		local count, last = { gong = 0, wonder = 0, giant = 0, train = 0 }, {}
		local function sees(kind: string, at: any)
			if at and at ~= last[kind] then
				count[kind] += 1
			end
			last[kind] = at
		end
		for second = 0, HOURS * 3600 - STEP, STEP do
			if joins(second) then
				local player = h:Join()
				if begun then
					h:Section(player, "Story").began = true
				end
			end
			h:Advance(STEP)
			local up, giant, train =
				h:System("Hills"):Awake(), h:System("Dusk"):Now(), h:System("Train"):Now()
			sees("gong", if up then up.woke or up.key or true else nil)
			sees("wonder", root.wonder and root.wonder.at)
			sees("giant", giant and giant.at)
			sees("train", train and train.at)
		end
		print(
			string.format(
				"%d gongs, %d wonders, %d giants of dusk, %d trains",
				count.gong,
				count.wonder,
				count.giant,
				count.train
			)
		)
		return count
	end

	describe("Three hours of a server", function()
		local empty
		it("something great happens again and again when nobody asks for it", function()
			empty = lives(function()
				return false
			end)
			for kind, n in empty do
				expect({ kind, n >= 1 }).toEqual({ kind, true })
			end
		end)

		for name, row in
			{
				["one who stands still from the first second"] = { from = 0, to = 0 },
				["one who has begun and then puts the phone away"] = { from = 0, to = 0, begun = true },
				["one more every quarter of an hour, all of them still"] = {
					from = 0,
					to = 11 * EVERY,
					begun = true,
				},
			}
		do
			it("as often as that with " .. name, function()
				local count = lives(function(second)
					return second % EVERY == 0 and second >= row.from and second <= row.to
				end, row.begun)
				local short = {}
				for kind, n in empty do
					if count[kind] < math.ceil(n * 2 / 3) then
						short[kind] = `{count[kind]} instead of {n}`
					end
				end
				expect(short).toEqual({})
			end)
		end
	end)
end
