-- She leaps behind a friend's Hill on the same board: her phone has planned the throw of her own kitten, the server says the friend's
-- (previews/reports/bugs_client_ring.md, 4: she jumped 21.9 studs in one frame).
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

	describe("Leap behind a friend", function()
		it(
			"behind a friend's Hill she goes over to the longer way without a jolt and comes down at its end",
			function()
				local h, _, c, board = game(0.3)
				local Big, Mount, q = h:System("Big"), h:System("Mount"), h:Join()
				Mount:Put(q, board.x, board.y, board.z - 12, "test")
				c:Advance(1)
				for reason in t.Content("Big").GRANTS do
					Big:Grant(q, reason)
				end
				Big:SetSize(q, Mount:Lead(q), 3)
				h:Call(q, "Leap.Jump", { seam = board.seam, off = 0 })
				local Leap = go(c, board)
				local root, was, last, jolt = c.character.HumanoidRootPart, nil, nil, nil
				local usual, most = 0, 0
				for _ = 1, 30 * 20 do
					c:Advance(1 / 30, 1 / 30)
					local flight = Leap:Flying()
					local far = if was then (root.Position - was).Magnitude else 0
					if not flight and last then
						break
					elseif flight and flight.id ~= 0 then
						jolt = jolt or far -- in this frame the server's word is there
						most = math.max(most, far)
						last = flight
					elseif flight then
						usual = math.max(usual, far)
					end
					was = root.Position
				end
				expect(last.size).toBe(3)
				if jolt > usual * 3 + 1 then
					error(
						string.format("%.1f studs in one frame when the word comes, %.1f before", jolt, usual)
					)
				end
				if most > 14 then
					error(string.format("%.1f studs in one frame", most))
				end
				local off = math.sqrt((was.X - last.tx) ^ 2 + (was.Z - last.tz) ^ 2)
				if off > 20 then
					error(string.format("%.1f studs beside the end of the way", off))
				end
			end
		)
	end)
end
