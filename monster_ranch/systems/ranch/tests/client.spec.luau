--# selene: allow(unused_variable)
--[[
	Ranch, the client: the player stands at home, the pile bursts in the frame somebody runs into it, and whatever the network does
	no star is counted twice or lost. Real servers; of the other client halves only the herd is there, where it is needed.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Ranch", "Rules")
	local Config = t.Shared("Ranch", "Config")
	local Spots = t.Content("Ranch")
	local Sky = t.Content("Sky")
	local Vector2 = t.Roblox.Vector2
	local Vector3 = t.Roblox.Vector3
	local CFrame = t.Roblox.CFrame
	local FRAME = 1 / 60

	local function world(options)
		options = options or {}
		local h = t.TestKernel.new({ systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch" } })
		local p = h:Join()
		for _, line in options.lines or { "staticat" } do
			h:System("Pets"):Welcome(p, line)
		end
		if options.before then
			options.before(h, p)
		end
		h:Advance(options.wait or 0)
		local c = t.ClientHarness.new(h, p, {
			clients = options.clients or { "ranch" },
			viewport = options.viewport or Vector2.new(568, 320),
			touch = options.touch,
			network = options.network,
			localeId = options.localeId,
		})
		c:Advance(1.5, FRAME)
		return h, p, c, c.kernel:Get("Ranch")
	end

	local function inside(c, fn: () -> any): any
		local out
		c.world:Run(function()
			out = fn()
		end)
		return out
	end

	local function stand(c, spot)
		local plot = Sky.plot(c:Store("session.Ranch.plot"))
		c.character.PrimaryPart.CFrame = plot * CFrame.new(spot + Vector3.new(0, 3, 0))
	end

	describe("Ranch client", function()
		it("puts the player beside the flower, with 22 studs a second, after every spawn", function()
			local h, p, c = world()
			local plot = Sky.plot(c:Store("session.Ranch.plot"))
			local at = plot:PointToObjectSpace(c.character.PrimaryPart.Position)
			expect(math.abs(at.X - 47) < 0.5 and math.abs(at.Z - 10) < 0.5).toBe(true)
			expect(c.character:FindFirstChildOfClass("Humanoid").WalkSpeed).toBe(22)
			-- In front of the player: the seesaw.
			local way = plot:VectorToObjectSpace(c.character.PrimaryPart.CFrame.LookVector)
			expect(way.Z < -0.5 and way.X < -0.4).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("the pile bursts in the frame somebody runs into it, and is right with the server", function()
			local h, p, c, ranch = world({ wait = 3 * 3600 })
			local cue = {}
			c.kernel:_cue("Ranch.PileBurst"):Connect(function(stars)
				table.insert(cue, stars)
			end)
			local there = h:System("Ranch"):Pile(p)
			expect(there > 10).toBe(true)
			expect(math.abs(ranch:_parts().pile:Amount() - there) <= 1).toBe(true)
			stand(c, Spots.PILE)
			c:Advance(2 * FRAME, FRAME)
			expect(#cue).toBe(1)
			expect(math.abs(cue[1] - there) <= 1).toBe(true)
			expect(ranch:_parts().pile.index).toBe(0)
			c:Advance(1, FRAME)
			expect(math.abs(h:System("Pets"):Stars(p) - there) <= 1).toBe(true)
			-- Whoever stays there does not collect every star that grows.
			c:Advance(20, FRAME)
			expect(#cue).toBe(1)
			expect(c:Problems()).toEqual({})
		end)

		for _, net in { { "slow", { lag = 1.5 } }, { "lossy", { lag = 0.2, loss = 0.45, seed = 5 } } } do
			it("no star twice, none lost, with a " .. net[1] .. " server", function()
				local h, p, c, ranch =
					world({ wait = 2 * 3600, network = net[2], clients = { "ranch", "pets" } })
				c:Advance(4, FRAME)
				local pile = ranch:_parts().pile
				local paid, promised = 0, 0
				h.kernel.Bus:Subscribe("Ranch.Collected", function(_, detail)
					paid += detail.stars
				end)
				c.kernel:_cue("Ranch.PileBurst"):Connect(function(stars)
					promised += stars
				end)
				for round = 1, 3 do
					stand(c, Spots.PILE)
					c:Advance(0.1, FRAME)
					-- It is gone, and it stays gone while the answer is on its way.
					for _ = 1, 40 do
						expect(pile:Amount() <= 1).toBe(true)
						c:Advance(0.05, FRAME)
					end
					stand(c, Vector3.new(20, 0, 20))
					c:Advance(17, FRAME)
					expect(pile.stand == nil).toBe(true)
					expect(math.abs(pile:Amount() - h:System("Ranch"):Pile(p)) <= 1).toBe(true)
					if round < 3 then
						h:Advance(1800)
						c:Advance(4, FRAME)
					end
				end
				expect(promised > 0 and math.abs(paid - promised) <= 3).toBe(true)
				expect(h:System("Pets"):Stars(p)).toBe(paid)
				expect(c:Problems()).toEqual({})
			end)
		end

		it("nine sizes, in order", function()
			local h, p, c, ranch = world()
			local pile = getmetatable(ranch:_parts().pile)
			local last = 0
			for minutes = 0, 480, 5 do
				local index, scale = pile.size(minutes / 60)
				expect(index >= last and index <= 9 and scale > 0.5 and scale <= 1.001).toBe(true)
				last = index
			end
			expect(last).toBe(9)
			expect((pile.size(0))).toBe(0)
		end)

		it("a sock for every flight of morning wind", function()
			local h, p, c, ranch = world()
			local own = ranch:_parts().own
			local function blowing(): number
				local count = 0
				for _, sock in own.socks do
					count += if sock.blows then 1 else 0
				end
				return count
			end
			c:Advance(1, FRAME)
			expect(#own.socks).toBe(6)
			expect(blowing()).toBe(6)
			h:Section(p, "Ranch").wind = { day = math.floor(h.kernel.Clock.Now() / 86400), used = 4 }
			h:Advance(4)
			c:Advance(1, FRAME)
			expect(blowing()).toBe(2)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
