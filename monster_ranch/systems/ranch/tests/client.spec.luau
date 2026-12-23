--# selene: allow(unused_variable)
--[[
	Ranch, the client: the player stands at home, the pile bursts in the frame somebody runs into it, and whatever the network does
	no star is counted twice or lost. Real servers; of the other client halves only the herd is there, where it is needed.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Spots = t.Content("Ranch")
	local Sky = t.Content("Sky")
	local Vector3 = t.Roblox.Vector3
	local FRAME = 1 / 60

	local Yard = require("./Yard")(t)
	local world, stand = Yard.world, Yard.stand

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

		it(
			"the first of the team waits behind the cover, then runs up and waves into the first picture",
			function()
				local h, p, c, ranch = world({ clients = { "pets", "ranch" }, cover = true, settle = 1 })
				local plot = Sky.plot(c:Store("session.Ranch.plot"))
				local body = c.kernel:Get("Pets"):Body("staticat")
				local spawn = plot:PointToObjectSpace(c.character.PrimaryPart.Position)
				local eye = ranch.View(plot).Position
				local function far(from): number
					return ((body.place.Position - from) * Vector3.new(1, 0, 1)).Magnitude
				end
				c:Advance(12, FRAME) -- a slow phone: she does not lose her patience
				local before = far(eye)
				expect(before < 30).toBe(true)
				Yard.lift(c)
				c:Advance(2.5, FRAME)
				expect(far(eye) < before - 5).toBe(true)
				expect(far(eye) > 7 and far(eye) < 14).toBe(true)
				-- Beside the player, not in front: nobody covers the other.
				expect(far(c.character.PrimaryPart.Position) > 3).toBe(true)
				-- She looks at whoever holds the phone.
				local way = (eye - body.place.Position) * Vector3.new(1, 0, 1)
				expect(body.place.LookVector:Dot(way.Unit) > 0.9).toBe(true)
				-- Then she has her own day again, and the seesaw may have her at once.
				c:Advance(12, FRAME)
				expect(far(plot * spawn) > 6).toBe(true)
				expect(c.kernel:Get("Pets"):Borrow("staticat", "spec") ~= nil).toBe(true)
				expect(c:Problems()).toEqual({})
			end
		)

		it("says when everything of the first picture stands", function()
			local h, p, c, ranch, parts = world({ cover = true, settle = FRAME })
			local waited = 0
			while not ranch:Standing() and waited < 5 do
				c:Advance(FRAME, FRAME)
				waited += FRAME
			end
			expect(ranch:Standing()).toBe(true)
			expect(parts.mama ~= nil or ranch:_parts().mama ~= nil).toBe(true)
			expect(parts.slices:Busy()).toBe(false)
			expect(c:Problems()).toEqual({})
		end)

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
