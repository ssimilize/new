-- The folk on the screen: they come, greet, laugh; a sack is opened by hand. Without any neighbour's client.
local RobloxMock = require("../../../scripts/runtime/RobloxMock")
local World = require("./World")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function screen(w, p, clients)
		local c = t.ClientHarness.new(w.h, p, { clients = clients or { "folk" } })
		return c
	end
	local function stand(w, c, p, x, z)
		w.at[p] = { x = x, z = z }
		c.character:PivotTo(c.globals.CFrame.new(x, 3, z))
	end
	local function find(c, name)
		return c.world.workspace:FindFirstChild(name, true)
	end

	-- The test client knows nobody but its own player: another one who stands there has to be put in.
	local function other(c, player, x, z)
		local guest = RobloxMock.newInstance(c.world, "Player")
		RobloxMock.rawSet(guest, "Name", player.Name)
		RobloxMock.rawSet(guest, "UserId", player.UserId)
		local character = c.Instance.new("Model")
		local root = c.Instance.new("Part")
		root.Name = "HumanoidRootPart"
		root.CFrame = c.globals.CFrame.new(x, 3, z)
		root.Parent = character
		character.Parent = c.world.workspace
		RobloxMock.rawSet(guest, "Character", character)
		RobloxMock.rawSet(guest, "Parent", c.world.game:GetService("Players"))
	end

	-- What is built over several frames comes later when this computer has much to do: it is waited for, not timed.
	local function soon(c, name)
		for _ = 1, 40 do
			local gui = c.playerGui:FindFirstChild(name, true)
			if gui then
				return gui
			end
			c:Advance(0.1)
		end
		return nil
	end

	-- A part of a thing of the Kit, as soon as it is more than an empty place.
	local function solid(c, folder, name)
		for _ = 1, 100 do
			local it = folder:FindFirstChild(name, true)
			local part = it
				and (if it:IsA("BasePart") then it else it:FindFirstChildWhichIsA("BasePart", true))
			if part then
				return part
			end
			c:Advance(0.1)
		end
		error("never came: " .. name)
	end

	describe("Folk on the screen", function()
		it("Nib walks where the server says, sees me, and is gone when I am far", function()
			local w = World.new(t)
			local p = w:Join()
			local c = screen(w, p)
			stand(w, c, p, 5000, 5000)
			c:Advance(1)
			expect(c:Problems()).toEqual({})
			expect(find(c, "Folk_nib")).toBeNil()
			local x, z = w.h:System("Folk"):Where("nib")
			stand(w, c, p, x + 10, z)
			c:Advance(1.5)
			expect(c:Problems()).toEqual({})
			local nib = find(c, "Folk_nib")
			expect(nib ~= nil).toBe(true)
			x, z = w.h:System("Folk"):Where("nib")
			local host = nib:FindFirstChild("Host").Position
			expect(math.abs(host.X - x) + math.abs(host.Z - z) < 9).toBe(true)
			expect(c.kernel:Get("Folk"):Near()).toBe("nib")
			expect(find(c, "folk/sack") ~= nil).toBe(true)
			stand(w, c, p, 5000, 5000)
			c:Advance(1)
			expect(find(c, "Folk_nib")).toBeNil()
			expect(c:Problems()).toEqual({})
		end)

		it(
			"a champion says something new when she comes again: a hill, his family, lost, won, each once",
			function()
				local w = World.new(t)
				local p = w:Join()
				local save = w.h:Section(p, "Folk")
				save.met.honk = { losses = 1 }
				w.h.kernel.State:Dirty(p, { "profile", "Folk" })
				w.h.kernel.State:FlushAll()
				local c = screen(w, p)
				local size, line = 3, "budling"
				local get = c.kernel.Get
				c.kernel.Get = function(self, name)
					if name == "Hud" then
						return {
							Lead = function()
								return { line = line }
							end,
							Offer = function()
								return function() end
							end,
						}
					elseif name == "Mount" then
						return {
							Place = function() end,
							Lead = function()
								return "m_1_1"
							end,
							Size = function()
								return size
							end,
						}
					end
					return get(self, name)
				end
				local back = t.Shared("Folk", "Cast").Champions.honk.back
				local x, z = w.h:System("Folk"):Where("honk")
				local function comes()
					stand(w, c, p, 5000, 5000)
					c:Advance(1)
					stand(w, c, p, x + 12, z)
					c:Advance(1)
					expect(c:Problems()).toEqual({})
					local heard
					for word, text in back do
						heard = if c:HasText(text) then word else heard
					end
					return heard
				end
				expect(comes()).toBe("hill")
				-- His banner hangs down, and is rolled up when he has paid this week.
				local folder = find(c, "Folk_banner")
				local function long()
					return solid(c, folder, "folk/cloth").Size.Y
				end
				local whole = long()
				save.met.honk.week = t.Content("Calendar").week(w.h.adapters.Clock.Unix())
				w.h.kernel.State:Dirty(p, { "profile", "Folk" })
				c:Advance(3)
				expect(c:Problems()).toEqual({})
				expect(long() < whole * 0.3).toBe(true)
				expect(comes()).toBe("family")
				expect(comes()).toBe("lost")
				expect(comes()).toBeNil()
				size, line = 1, "pengling"
				save.beaten.honk, save.met.honk.losses = 1, 0
				w.h.kernel.State:Dirty(p, { "profile", "Folk" })
				expect(comes()).toBe("beaten")
			end
		)

		it("a won sack stands there, wriggles, says which body it wants, and opens", function()
			local w = World.new(t)
			local p = w:Join()
			w:To(p, "nib")
			w.h:Call(p, "Folk.Greet", { who = "nib" })
			w:End(true)
			local save = w.h:Section(p, "Folk")
			local c = screen(w, p)
			stand(w, c, p, save.sack.x + 5, save.sack.z)
			c:Advance(1)
			expect(c:Problems()).toEqual({})
			expect(find(c, "Folk_sack") ~= nil).toBe(true)
			local function pull()
				c:Advance(0.4) -- a thumb is slower than a look around
				local button = soon(c, "sack")
				w:Until(true)
				c:Advance(0.02)
				c:Click(button)
				c:Advance(0.6)
				expect(c:Problems()).toEqual({})
			end
			-- too large: four paws, one is meant
			w:Grow(p, 3)
			pull()
			expect(save.sack.step).toBe(1)
			expect(soon(c, "Bubble") ~= nil).toBe(true)
			for step = 1, 3 do
				w:Grow(p, step - 1)
				c:Advance(0.5)
				pull()
			end
			expect(#w.joined).toBe(1)
			expect(save.sack).toBe(false)
			expect(#c.kernel.Core.Critters.List()).toBe(1)
			c:Advance(6)
			expect(#c.kernel.Core.Critters.List()).toBe(0)
			expect(find(c, "Folk_sack")).toBeNil()
			expect(c:Problems()).toEqual({})
		end)

		it("a ring ends with a laugh or with once more, and leaves nothing behind", function()
			local w = World.new(t)
			local p = w:Join()
			local c = screen(w, p)
			w:To(p, "nib")
			stand(w, c, p, w.at[p].x, w.at[p].z)
			c:Advance(1.2)
			for _, won in { false, true } do
				c:Request("Folk.Greet", { who = "nib" })
				w:End(won)
				c:Advance(1)
				expect(c:Problems()).toEqual({})
				expect(c.playerGui:FindFirstChild("Bubble", true) ~= nil).toBe(true)
				c:Advance(4)
			end
			-- a champion on the road throws me a jar of weather: it flies, and is gone
			local before = #c.world.workspace:GetDescendants()
			w.h.kernel.Net:Fire(p, "Folk.Met", { who = "nib", won = true, stars = 0, jar = "frost" })
			c:Advance(0.4)
			expect(c:Problems()).toEqual({})
			expect(#c.world.workspace:GetDescendants() > before).toBe(true)
			c:Advance(6)
			expect(c:Problems()).toEqual({})
		end)

		it("the lanterns of a cup: a paw on the bowl, everybody on the board, a sash at the end", function()
			local w = World.new(t)
			local p = w:Join()
			local c = screen(w, p)
			local spot = t.Shared("Folk", "Rules")
				.square("toon", t.Shared("Land", "Spots").of("toon", "square"))
			stand(w, c, p, spot.x + 6, spot.z + 6)
			c:Advance(1)
			expect(c:Problems()).toEqual({})
			expect(find(c, "Folk_lanterns") ~= nil).toBe(true)
			-- The rule of the week hangs on every post, and she reads it before anybody plays.
			local Turns = t.Shared("Folk", "Turns")
			local law = Turns.now(w.h.adapters.Clock.Unix())
			local signs = 0
			for _, one in find(c, "Folk_lanterns"):GetChildren() do
				signs += if one.Name == Turns.patch(law) then 1 else 0
			end
			expect(signs).toBe(8)
			expect(c:HasText(Turns.List[law].says)).toBe(true)
			expect(c.playerGui:FindFirstChild("Rule", true) ~= nil).toBe(true)
			c:Click(soon(c, "cup_3"))
			c:Advance(1)
			c:Advance(0.5) -- the news came with the last frame
			expect(c:Problems()).toEqual({})
			local cup = select(2, next(c:Store("global.Folk.cups")))
			expect(cup.phase).toBe("gather")
			if c.playerGui:FindFirstChild("cup_8", true) then
				local ring = find(c, "Folk_lanterns")
				error(
					string.format(
						"the other bowl is still open: cup %s %s in %s, ring %s, cup_3 %s, bubble %s, %s",
						tostring(cup.cup),
						cup.phase,
						cup.land,
						tostring(ring),
						tostring(c.playerGui:FindFirstChild("cup_3", true)),
						tostring(c.playerGui:FindFirstChild("Bubble", true)),
						table.concat(c.world.warnings, " | ")
					)
				)
			end
			for _ = 1, 60 do
				for n, fight in w.fights do
					if not fight.over then
						w:End(true, n)
					end
				end
				c:Advance(1)
			end
			expect(c:Problems()).toEqual({})
			expect(w.h:Section(p, "Folk").cup.sashes.cup).toBe(1)
			expect(w.h:Section(p, "Folk").cup.belt[Turns.key(law)] ~= nil).toBe(true)
			c:Advance(20)
			expect(next(c:Store("global.Folk.cups"))).toBeNil()
			expect(c:Problems()).toEqual({})
			stand(w, c, p, 5000, 5000)
			c:Advance(1)
			expect(find(c, "Folk_lanterns")).toBeNil()
		end)

		it("after a win at a fire the next team hops in, and a number hangs over the flames", function()
			local w = World.new(t)
			local p = w:Join()
			local c = screen(w, p)
			c:Advance(1)
			local at = c:Store("global.Folk.camps").toon
			stand(w, c, p, at.x + 5, at.z)
			c:Advance(1)
			expect(find(c, "Folk_camp") ~= nil).toBe(true)
			expect(c.playerGui:FindFirstChild("Bubble", true)).toBeNil()
			for n = 1, 2 do
				c:Request("Folk.Greet", { who = "camp_toon" })
				w:End(true)
				c:Advance(6)
				expect(c:Store("session.Folk.fire").n).toBe(n)
				expect(c.playerGui:FindFirstChild("Bubble", true) ~= nil).toBe(true)
				expect(#c.kernel.Core.Critters.List()).toBe(3)
				expect(c:Problems()).toEqual({})
			end
			-- a nose touches the first of them: it is glad
			c.kernel:_cue("Mount.Nosed"):Fire(p.UserId, "camp_toon", t.Roblox.Vector3.new(at.x, 3, at.z))
			c.kernel:_cue("Mount.Nosed"):Fire(p.UserId, "u1002", t.Roblox.Vector3.new(at.x, 3, at.z)) -- not for us
			c:Advance(1)
			expect(c:Problems()).toEqual({})
			stand(w, c, p, 5000, 5000)
			c:Advance(2)
			expect(find(c, "Folk_camp")).toBeNil()
			expect(#c.kernel.Core.Critters.List()).toBe(0)
			expect(c:Problems()).toEqual({})
		end)

		it(
			"one light too few for the hill: the first at the fire stretches its neck, and the kiss makes her one",
			function()
				local w = World.new(t)
				local p = w:Join()
				local c = screen(w, p)
				c:Advance(1)
				local at = c:Store("global.Folk.camps").toon
				local free, size, lies, wished = 5, 0, nil, {}
				local quiet = {
					__index = function()
						return function() end
					end,
				}
				local Big = setmetatable({
					Free = function()
						return free
					end,
					Size = function()
						return size
					end,
					Wish = function(_, key, to)
						table.insert(wished, { key, to })
						size, free = to, 0
						return true
					end,
					Lights = function()
						return setmetatable({
							Lay = function(_, _, how)
								lies = how
							end,
						}, quiet)
					end,
				}, quiet)
				local Mount = setmetatable({
					Lead = function()
						return "m_1_1"
					end,
					Size = function()
						return size
					end,
					Place = function()
						local here = w.at[p]
						return c.globals.CFrame.new(here.x, 3, here.z)
					end,
				}, quiet)
				local get = c.kernel.Get
				c.kernel.Get = function(self, name)
					return if name == "Big" then Big elseif name == "Mount" then Mount else get(self, name)
				end
				stand(w, c, p, at.x + 30, at.z)
				c:Advance(2)
				expect(#c.kernel.Core.Critters.List()).toBe(3)
				expect(lies).toBeNil() -- three are missing: nobody gets up
				free = 7
				c:Advance(2)
				expect(lies and lies.count).toBe(1)
				local nose = lies.at()
				expect(math.sqrt((nose.X - at.x) ^ 2 + (nose.Z - at.z) ^ 2) < 16).toBe(true)
				free = 8 -- she has them all: it sits down again
				c:Advance(3)
				expect(lies).toBeNil()
				free = 7
				c:Advance(2)
				expect(lies ~= nil).toBe(true)
				c.kernel:_cue("Mount.Nosed"):Fire(p.UserId, "camp_toon", t.Roblox.Vector3.new(at.x, 3, at.z))
				c:Advance(0.5)
				expect(#wished).toBe(0) -- not before the light is in her hand
				free = 8
				c:Advance(1)
				expect(wished).toEqual({ { "m_1_1", 3 } })
				-- Once a day of the land: it has given its light.
				size, free = 0, 7
				c:Advance(3)
				expect(lies).toBeNil()
				expect(c:Problems()).toEqual({})
			end
		)

		it("the Baron stands beside what he did, one part too large, until it is put right", function()
			local w = World.new(t)
			local p = w:Join()
			local c = screen(w, p)
			local sewn, met = false, false
			local get = c.kernel.Get
			c.kernel.Get = function(self, name)
				if name == "Story" then
					return {
						Did = function()
							return met
						end,
						Sewn = function(_, land, piece)
							return sewn and land == "toon" and piece == "baron"
						end,
						Hearts = function()
							return 0
						end,
					}
				end
				return get(self, name)
			end
			local row = t.Shared("Folk", "Cast").Barons.toon
			local home = t.Content("Lands").ById.toon
			stand(w, c, p, home.x + row.x + 12, home.z + row.z)
			c:Advance(1)
			expect(find(c, "Folk_baron")).toBeNil() -- she has not met him yet
			met = true
			c:Advance(1)
			local folder = find(c, "Folk_baron")
			expect(folder ~= nil).toBe(true)
			local function hat()
				-- its parts are moved, not its pivot (World/Thing)
				return solid(c, folder, "toon/baron_hat").Position.Y
			end
			expect(hat() > 0).toBe(true)
			sewn = true
			c:Advance(4)
			expect(c:Problems()).toEqual({})
			stand(w, c, p, 5000, 5000)
			c:Advance(1)
			expect(find(c, "Folk_baron")).toBeNil()
			expect(c:Problems()).toEqual({})
		end)

		it("his den: an empty sack on the line for each one opened", function()
			local w = World.new(t)
			local p = w:Join()
			w.h:Section(p, "Folk").opened = 4
			w.h.kernel.State:Dirty(p, { "profile", "Folk" })
			w.h.kernel.State:FlushAll()
			local c = screen(w, p)
			local Cast = t.Shared("Folk", "Cast")
			local land = c:require(c.world.game:GetService("ReplicatedStorage").Content.Lands).ById.toon
			stand(w, c, p, land.x + Cast.Muchlings.nib.den.x, land.z + Cast.Muchlings.nib.den.z + 30)
			c:Advance(1)
			expect(c:Problems()).toEqual({})
			local n = 0
			for _, one in find(c, "Folk_den"):GetChildren() do
				n += if one.Name == "folk/sack_flat" then 1 else 0
			end
			expect(n).toBe(4)
		end)

		it("the blanket: both bodies lie there, the tray puts one down, and it goes away again", function()
			local rows = {
				m1 = {
					line = "staticat",
					stuff = "ink",
					coat = false,
					name = "",
					way = "mama",
					at = 1,
					memories = {},
				},
				m2 = {
					line = "budling",
					stuff = "ink",
					coat = false,
					name = "",
					way = "freed",
					at = 2,
					memories = {},
				},
			}
			local w = World.new(t, {
				Friends = {
					Get = function(_, _, id)
						return rows[id]
					end,
					List = function()
						return { "m1", "m2" }
					end,
					Holds = function()
						return 1
					end,
				},
			})
			local p, q = w:Join(1001), w:Join(1002)
			w.at[q] = { x = 8, z = 0 }
			local c = screen(w, p, { "hud", "folk" }) -- the tray has its place on the real screen
			stand(w, c, p, 0, 0)
			other(c, q, 8, 0)
			-- One prompt over her, and in the tray what we can do together.
			c:Advance(0.5)
			c:Click(soon(c, "player"))
			c:Advance(0.3)
			expect(c.playerGui:FindFirstChild("BesideSwap", true) ~= nil).toBe(true)
			expect(c.playerGui:FindFirstChild("BesideHide", true) ~= nil).toBe(true)
			c:Click(soon(c, "player"))
			c:Advance(0.3)
			expect(c.playerGui:FindFirstChild("BesideSwap", true)).toBeNil()
			-- She asks: her picture and a cross.
			w.h:Call(q, "Folk.Offer", { user = 1001 })
			c:Advance(0.5)
			expect(c:Problems()).toEqual({})
			expect(c.playerGui:FindFirstChild("BesideNo", true) ~= nil).toBe(true)
			c:Click(soon(c, "BesideYes"))
			c:Advance(0.5)
			expect(c:Problems()).toEqual({})
			expect(find(c, "folk/blanket") ~= nil).toBe(true)
			expect(c.playerGui:FindFirstChild("SwapShake", true) ~= nil).toBe(true)
			expect(c.playerGui:FindFirstChild("SwapBack", true)).toBeNil() -- nothing to take back
			c:Request("Folk.Put", { id = "m2" })
			w.h:Call(q, "Folk.Put", { id = "m2" })
			c:Advance(0.5)
			expect(#c.kernel.Core.Critters.List()).toBe(2)
			c:Advance(5)
			c:Click(soon(c, "SwapShake"))
			c:Advance(0.5)
			expect(c:Store("session.Folk.swap").ready).toBe(true)
			c:Click(soon(c, "SwapLeave"))
			c:Advance(1)
			expect(c:Problems()).toEqual({})
			expect(c:Store("session.Folk.swap")).toBe(false)
			expect(find(c, "folk/blanket")).toBeNil()
			expect(#c.kernel.Core.Critters.List()).toBe(0)
		end)

		it(
			"somebody at the foot of my hill would like to come up: a yes lifts her, also out of the picture",
			function()
				local w = World.new(t)
				local p, q = w:Join(1001), w:Join(1002)
				w.at[q] = { x = 60, z = 0 }
				local c = screen(w, p, { "hud", "folk" })
				stand(w, c, p, 0, 0)
				other(c, q, 60, 0)
				c:Advance(0.5)
				expect(c.playerGui:FindFirstChild("player", true)).toBeNil() -- too far for a gift
				local lifted, get = {}, c.kernel.Get
				c.kernel.Get = function(self, name)
					if name ~= "Mount" then
						return get(self, name)
					end
					return {
						Place = function() end,
						Size = function()
							return 0
						end,
						Lead = function() end,
						Busy = function() end,
						Where = function() end,
						Lift = function(_, user)
							table.insert(lifted, user)
						end,
					}
				end
				w.h:System("Folk"):Ask(q, p, "ride", 20)
				w.h.kernel.State:FlushAll()
				c:Advance(1)
				expect(c:Problems()).toEqual({})
				c:Click(soon(c, "BesideYes"))
				c:Advance(0.5)
				expect(lifted).toEqual({ 1002 })
				expect(c:Problems()).toEqual({})
			end
		)
		it("at the face of who sits behind me: down, and she slides off", function()
			local w = World.new(t)
			local p, q = w:Join(1001), w:Join(1002)
			w.at[q] = { x = 8, z = 0 }
			local c = screen(w, p, { "hud", "folk" })
			stand(w, c, p, 0, 0)
			other(c, q, 8, 0)
			local down, get = {}, c.kernel.Get
			c.kernel.Get = function(self, name)
				if name ~= "Mount" then
					return get(self, name)
				end
				return {
					Place = function() end,
					Size = function()
						return 0
					end,
					Lead = function() end,
					Busy = function() end,
					Where = function() end,
					Climb = function() end,
					Carries = function()
						return false
					end,
					Down = function(_, user)
						table.insert(down, user)
					end,
				}
			end
			c:Advance(0.5)
			c:Click(soon(c, "player"))
			c:Advance(0.3)
			expect(c.playerGui:FindFirstChild("BesideDown", true)).toBeNil() -- she walks beside me
			c:Click(soon(c, "player"))
			c:Advance(0.3)
			c.kernel.Store:ApplyPatches({ { "global.Mount", { riders = { u1002 = { behind = 1001 } } } } })
			c:Click(soon(c, "player"))
			c:Advance(0.3)
			c:Click(soon(c, "BesideDown"))
			c:Advance(0.5)
			expect(down).toEqual({ 1002 })
			expect(c:Problems()).toEqual({})
		end)
	end)
end
