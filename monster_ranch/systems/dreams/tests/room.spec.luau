-- Asleep in her own house: the dream has its floor although the room says she has gone, and when she wakes the room is about her again.
-- Mount:World has two places for that (systems/mount), and the room takes her in without a door (systems/home World/Inside).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Dreams", "Config")
	local HomeRules, Rooms = t.Shared("Home", "Rules"), t.Shared("Home", "Rooms")

	describe("A dream in one's own house", function()
		it("has a floor of its own, and gives the floor of the room back", function()
			local h = t.TestKernel.new({
				systems = { "big", "bag", "land", "friends", "mount", "wild", "hold", "home", "dreams" },
			})
			local p = h:Join()
			h.kernel.Data:Get(p)._meta.created -= 15 * 86400 -- her own day 15
			p = h:Rejoin(p)
			local Friends, Big, Mount, Home =
				h:System("Friends"), h:System("Big"), h:System("Mount"), h:System("Home")
			local ids = { Friends:Lead(p) }
			for _, line in { "pebblet", "mochibun" } do
				table.insert(
					ids,
					(Friends:Join(p, { line = line, stuff = "clay", way = "visitor", start = 2 }))
				)
			end
			for _, land in
				{ "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
			do
				Big:Grant(p, land)
			end
			h:Section(p, "Friends").grown = true -- the evening of her twelfth light is long over: else her three grow by themselves
			local slot = Home:Add(p, "toon/cottage", 0, 10)
			assert(slot, "no house")
			expect(Big:SetSize(p, HomeRules.key(p.UserId, slot), 1)).toBe(true)
			Big:SetSize(p, Mount:Lead(p), 0)
			h:Step()
			local c = t.ClientHarness.new(h, p, {
				clients = {
					"big",
					"land",
					"friends",
					"mount",
					"hud",
					"home",
					"world_halls",
					"world_sugar",
					"dreams",
				},
				ground = false,
			})
			c:Advance(1.5)
			local riding, dreams, home = c.kernel:Get("Mount"), c.kernel:Get("Dreams"), c.kernel:Get("Home")
			local frame = Home:Frame(p)
			-- No server bakes here, and two hundred things of the worlds stand in the line before her room: it goes to the front.
			local kit = home:Yard().ctx.World.Kit
			for _, name in { "roof", "trim", "floor", "comfort", "wall", "coat" } do
				local entry = kit:_entry("toon/home_" .. name .. "_" .. Rooms.shape("toon/cottage"))
				entry.wanted, entry.queued = true, true
				table.insert(kit._queue, 1, entry)
			end
			c:Advance(4)
			-- Towards the door in steps, as somebody who rides.
			for _, z in { 32, 26, 22, 19, 17, 15 } do
				local at = frame * t.Roblox.CFrame.new(0, 0, z)
				Mount:Put(p, at.X, at.Y, at.Z, "test")
				c:Advance(0.5)
				if home:Yard().open then
					break -- it has heard her: she hops over the step by herself
				end
			end
			c:Advance(3) -- the hop, and until the server knows where she stands
			expect(home:Yard().open).toBe(slot)
			local before = riding:Place().Position
			c.world:Run(function()
				dreams:Fall(ids)
			end)
			c:Advance(3)
			expect(dreams:Now() ~= nil).toBe(true)
			-- Three seconds in the dream: she stands on its tile and has not fallen through.
			local _, y = dreams:At()
			expect(math.abs(y - Config.HIGH) < 1).toBe(true)
			c.world:Run(function()
				dreams:Wake()
			end)
			c:Advance(3)
			expect(dreams:Now()).toBeNil()
			local after = riding:Place().Position
			print(
				string.format(
					"room: before %s, after %s, open %s",
					tostring(before),
					tostring(after),
					tostring(home:Yard().open)
				)
			)
			expect(math.abs(after.Y - before.Y) < 0.6).toBe(true)
			expect(home:Yard().open).toBe(slot)
			expect(Rooms.left(home:Yard().room.frame, 1, after)).toBe(false)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
