-- Friends on the screen: the two who go along, the album and the book.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function world(clients)
		local h = t.TestKernel.new({ systems = { "big", "friends" } })
		local p = h:Join()
		local Friends = h:System("Friends")
		Friends:Join(p, { line = "mochibun", stuff = "ink", way = "giveBack", start = 1 })
		Friends:Join(p, { line = "inklet", stuff = "jelly", way = "giveBack", start = 0 })
		local c = t.ClientHarness.new(h, p, { clients = clients or { "big", "friends" } })
		return h, p, Friends, c
	end

	describe("Friends on the screen", function()
		it("lets the two others run behind her, find something to do, and go", function()
			local h, p, Friends, c = world()
			c:Advance(3)
			expect(c:Problems()).toEqual({})
			local mine = c.kernel:Get("Friends")
			expect(#mine:Pack(p.UserId)).toBe(2)
			local root = c.character.PrimaryPart
			for _, critter in mine:Pack(p.UserId) do
				expect((critter.place.Position - root.Position).Magnitude < 14).toBe(true)
			end
			-- She walks off: they come after her.
			for _ = 1, 40 do
				root.CFrame += t.Roblox.Vector3.new(1, 0, 0)
				c:Advance(0.1)
			end
			expect(c:Problems()).toEqual({})
			for _, critter in mine:Pack(p.UserId) do
				expect((critter.place.Position - root.Position).Magnitude < 24).toBe(true)
			end
			c:Advance(30)
			expect(c:Problems()).toEqual({})
			h:Call(p, "Friends.Team", { ids = { "m1", "m3" } })
			c:Advance(1)
			expect(#mine:Pack(p.UserId)).toBe(1)
			expect(mine:Body(Friends:Key(p, "m3")) ~= nil).toBe(true)
			expect(mine:Body(Friends:Key(p, "m2"))).toBe(nil)
			h:Call(p, "Friends.Team", { ids = { "m1" } })
			c:Advance(1)
			expect(#mine:Pack(p.UserId)).toBe(0)
			expect(c:Problems()).toEqual({})
		end)

		it("shows of others only whom they have set down", function()
			local h, p, Friends, c = world()
			local q = h:Join()
			for _ = 1, 2 do
				Friends:Join(q, { line = "budling", stuff = "ink", way = "cub", start = 1 })
			end
			c:Advance(2)
			local mine, key = c.kernel:Get("Friends"), Friends:Key(q, "m2")
			expect(c:Store("global.Friends.packs")["u" .. q.UserId] ~= nil).toBe(true)
			expect(#mine:Pack(q.UserId)).toBe(0)
			expect(#mine:Pack(p.UserId)).toBe(2)
			expect(mine:Body(key)).toBe(nil)
			expect(c:Problems()).toEqual({})
		end)

		it("sets a friend down and calls it back with the same touch", function()
			local _, p, Friends, c = world()
			-- Her figure, as the engine shows it to the server.
			p.Character = {
				FindFirstChild = function(_, what)
					return if what == "HumanoidRootPart" then c.character.PrimaryPart else nil
				end,
			}
			c:Advance(2)
			local mine, key = c.kernel:Get("Friends"), Friends:Key(p, "m2")
			expect(mine:IsOut("m2")).toBe(false)
			expect((mine:Place("m2"))).toBe(true)
			c:Advance(1)
			expect(mine:IsOut("m2")).toBe(true)
			expect(#Friends:Out(p)).toBe(1)
			expect(mine:Body(key) ~= nil).toBe(true)
			expect((mine:Place("m2"))).toBe(true)
			c:Advance(1)
			expect(mine:IsOut("m2")).toBe(false)
			expect(#Friends:Out(p)).toBe(0)
			expect(c:Problems()).toEqual({})
		end)

		it("shows a friend in the album: name it, turn the page, let it lead", function()
			local _, p, Friends, c = world({ "big", "hud", "friends" })
			Friends:Remember(p, "race", "m2")
			c:Advance(1)
			c:Open("Friends.Album", { id = "m2" })
			c:Advance(1)
			expect(c:Problems()).toEqual({})
			local page = c:Screen("Friends.Album")
			local function part(name)
				return page:FindFirstChild(name, true)
			end
			-- The name one sees; the box for typing over it is never seen and keeps its last word.
			local function called()
				return part("Called"):FindFirstChild("Name").Text
			end
			expect(called()).toBe(c.kernel:Get("Friends"):Called("m2"))
			c:Type(part("Type"), "Pip", true)
			c:Advance(1)
			expect(Friends:Get(p, "m2").name).toBe("Pip")
			expect(called()).toBe("Pip")
			c:Click(part("Ride"))
			c:Advance(1)
			expect(Friends:Team(p)).toEqual({ "m2", "m1", "m3" })
			c:Click(part("Next"))
			c:Advance(1)
			expect(called()).toBe(c.kernel:Get("Friends"):Called("m3"))
			c:Click(part("Along")) -- it walks along already: it sits down, and its place stays empty
			c:Advance(2)
			expect(Friends:Team(p)).toEqual({ "m2", "m1" })
			c:Click(part("Along"))
			c:Advance(2)
			expect(Friends:Team(p)).toEqual({ "m2", "m1", "m3" })
			c:Click(part("Before"))
			c:Advance(1)
			expect(called()).toBe("Pip")
			c:Click(part("First_race"))
			c:Advance(0.5)
			local Memories = t.Content("Memories")
			expect(c:HasText(Memories.ById.race.name)).toBe(true) -- a touch says what it is
			c:Close("Friends.Album")
			c:Advance(1)
			expect(c:Problems()).toEqual({})
			expect(#page:GetChildren()).toBe(0)
		end)

		it("dresses a friend at the hanger, and says so when the basket is empty", function()
			local _, p, Friends, c = world({ "big", "hud", "friends" })
			Friends:Own(p, "coat", "golden")
			Friends:Own(p, "hat", "toon_party")
			c:Advance(1)
			c:Open("Friends.Album", { id = "m2" })
			c:Advance(1)
			local page = c:Screen("Friends.Album")
			local function press(name)
				c:Click(page:FindFirstChild(name, true))
				c:Advance(1.5)
			end
			expect(page:FindFirstChild("Tray", true)).toBe(nil)
			press("Hanger")
			press("Coat_golden")
			expect(Friends:Get(p, "m2").coat).toBe("golden")
			press("Coat_frost") -- not hers: nothing happens
			expect(Friends:Get(p, "m2").coat).toBe("golden")
			press("Hat_toon_party")
			expect(Friends:Get(p, "m2").hat).toBe("toon_party")
			press("Coat_golden") -- again: off
			expect(Friends:Get(p, "m2").coat).toBe(false)
			press("Bowl")
			expect(page:FindFirstChild("Coat_golden", true)).toBe(nil)
			expect(page:FindFirstChild("Empty", true) ~= nil).toBe(true)
			press("Bowl")
			expect(page:FindFirstChild("Tray", true)).toBe(nil)
			c:Close("Friends.Album")
			c:Advance(1)
			expect(c:Problems()).toEqual({})
		end)

		it("has the nine tricks and the weathers behind the lands", function()
			local _, _, _, c = world({ "big", "hud", "friends" })
			c:Open("Friends.Book", { land = "toon" })
			c:Advance(1)
			local page = c:Screen("Friends.Book")
			c:Click(page:FindFirstChild("Page_tricks", true))
			c:Advance(0.5)
			for _, stuff in t.Content("Stuffs").List do
				expect(page:FindFirstChild("Trick_" .. stuff.id, true) ~= nil).toBe(true)
			end
			expect(page:FindFirstChild("Glow", true).Visible).toBe(false)
			c:Click(page:FindFirstChild("Page_weather", true))
			c:Advance(0.5)
			expect(page:FindFirstChild("Trick_ink", true)).toBe(nil)
			expect(c:Problems()).toEqual({})
			c:Click(page:FindFirstChild("Land_toon", true))
			c:Advance(0.5)
			expect(page:FindFirstChild("Page_tricks", true) ~= nil).toBe(true)
			c:Close("Friends.Book")
			c:Advance(1)
		end)

		it("has a page of the book for every land", function()
			local _, _, _, c = world({ "big", "hud", "friends" })
			c:Open("Friends.Book", { land = "clay" })
			c:Advance(1)
			local page = c:Screen("Friends.Book")
			local Lines, Lands = t.Content("Lines"), t.Content("Lands")
			for _, land in Lands.List do
				c:Click(page:FindFirstChild("Land_" .. land.id, true))
				c:Advance(0.3)
				local n = 0
				for _, line in Lines.List do
					if line.world == land.id then
						n += 1
						expect(page:FindFirstChild("Family_" .. line.id, true) ~= nil).toBe(true)
					end
				end
				expect(n).toBe(4)
				expect(page:FindFirstChild("Closed", true) ~= nil).toBe(not Lands.open(land.id))
			end
			expect(c:Problems()).toEqual({})
			c:Close("Friends.Book")
			c:Advance(1)
			expect(#page:GetChildren()).toBe(0)
		end)
	end)
end
