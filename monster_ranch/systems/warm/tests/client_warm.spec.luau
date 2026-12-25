-- One player on a small phone with the real client: a light, the call, the ride, a slide, a star, home again.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Ride = t.Shared("Warm", "Config"), t.Shared("Warm", "Ride")
	local FRAME = 1 / 30

	describe("Warm on a phone", function()
		for _, land in { "toon", "jelly" } do -- in jelly her head is turned: her numbers are not those of the world
			it(`is played to the end with thumb and prompt in {land}`, function()
				local list = {
					"big",
					"land",
					"friends",
					"mount",
					"bag",
					"wild",
					"hold",
					"story",
					"home",
					"nests",
					"hills",
					"warm",
				}
				local h = t.TestKernel.new({ systems = list, startTime = 1_800_000_720 })
				local p = h:Join()
				h:System("Friends"):Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
				local story = h:Section(p, "Story")
				story.seen.hill, story.under = true, true -- the time of her first Hill is not kept free any more
				h:Advance(200)
				local Mount, Warm = h:System("Mount"), h:System("Warm")
				local see = Warm:Come(land, 0.98)
				Mount:Put(p, see.x, h:System("Land"):Height(see.x, see.z), see.z + 9, "test")
				h:Advance(1)
				local c = t.ClientHarness.new(h, p, {
					clients = { "big", "land", "friends", "mount", "bag", "hud", "folk", "warm" },
					viewport = t.Roblox.Vector2.new(568, 320),
				})
				local function live(seconds, frame)
					c:Advance(seconds, frame or FRAME)
				end
				local function tap()
					local root = c.playerGui.Hud.Layer:FindFirstChild("Prompt", true)
					local button = root
						and (
							if root:IsA("GuiButton")
								then root
								else root:FindFirstChildWhichIsA("GuiButton", true)
						)
					expect(button ~= nil).toBe(true)
					c:Click(button)
				end
				live(3)
				local place = c.kernel:Get("Warm"):Place()
				expect(place ~= nil).toBe(true)
				for _ = 1, 200 do -- her pieces are made here, a little each frame
					if place.made then
						break
					end
					live(0.5)
				end
				expect(place.made).toBe(true)
				live(1) -- the button is there
				local free = h:System("Big"):Free(p)
				tap()
				live(2)
				expect(Warm:Now().glows).toBe(1)
				expect(h:System("Big"):Free(p)).toBe(free - 1)
				local waited = 0
				while Warm:Now().phase ~= "call" and waited < 1100 do
					live(5, 0.25)
					waited += 5
				end
				expect(Warm:Now().phase).toBe("call")
				live(Config.CALL - 2, 0.2)
				local CMount = c.kernel:Get("Mount")
				local seen = {}
				while Warm:Now().phase ~= "up" do
					live(0.5)
					seen[Warm:Now().phase] = CMount:Place().Position.Y
				end
				expect(CMount:Busy() == nil or CMount:Busy() == "warm").toBe(true)
				live(3)
				expect(CMount:Busy()).toBe(nil)
				expect(CMount:Deck()).toBe("warm_head")
				expect(CMount:Place().Position.Y > 300).toBe(true)
				for _ = 1, 100 do
					if place.top and place.top.made then
						break
					end
					live(0.5)
				end
				expect(place.top ~= nil and place.top.made).toBe(true)

				-- onto a tuft: down the ear, onto a cloud, and the clouds bring her back
				local function floor(x, z)
					return h:System("Land"):Floor(x, z)
				end
				local function go(x, z)
					local now = h.kernel.Clock.Unix()
					local at = Ride.head(Warm:Now(), now, floor)
						* t.Roblox.Vector3.new(x, Ride.back(x, z) + 0.5, z)
					Mount:Put(p, at.X, at.Y, at.Z, "test")
				end
				local tuft = Ride.TUFTS[1]
				go(tuft.x, tuft.z)
				live(1.5)
				expect(CMount:Busy()).toBe("warm_slide")
				live(Ride.SLIDE + 0.4)
				expect(CMount:Busy()).toBe(nil)
				local low, most = math.huge, 0
				local hops = 0
				for _ = 1, 40 do
					live(0.25)
					local head = Ride.head(Warm:Now(), h.kernel.Clock.Unix(), floor)
					local me = head:PointToObjectSpace(CMount:Place().Position)
					low = math.min(low, me.Y)
					most = math.max(most, me.Y)
					if place.top and place.top.rest > 0 then
						hops += 1
					end
				end
				expect(hops > 0).toBe(true)
				expect(low > Ride.ROOM.low).toBe(true) -- she did not fall off

				-- a star
				local caught = false
				for _ = 1, 40 do
					go(17 * Ride.S, 4 * Ride.S)
					live(0.5)
					if place.top.reach then
						place.top:Catch()
						live(1.2)
						caught = next(h.kernel.State:GlobalRoot("Warm").caught) ~= nil
						break
					end
				end
				expect(caught).toBe(true)

				while Warm:Now().phase == "up" do
					live(5, 0.25)
				end
				live(Config.DOWN)
				expect(CMount:Busy()).toBe(nil)
				local at = CMount:Place().Position
				expect(math.abs(at.Y - floor(at.X, at.Z)) < 4).toBe(true)
				live(3)
				expect(c.kernel:Get("Warm"):Now().phase).toBe("nap")
				expect(h.kernel.State:GlobalRoot("Warm").star.points).toBe(1)
				live(Config.NAP, 0.25)
				expect(c.kernel:Get("Warm"):Now()).toBe(nil)
				expect(c.kernel:Get("Warm"):Place()).toBe(nil)
			end)
		end
	end)
end
