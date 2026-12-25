-- The edge of the screen, second part: without a finger, and what one has learned and won.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function boot(viewport, touch)
		local h = t.TestKernel.new({ systems = {} })
		local p = h:Join()
		local c = t.ClientHarness.new(h, p, { clients = { "hud" }, viewport = viewport, touch = touch })
		c:Advance(1)
		local Hud = c.kernel:Get("Hud")
		return c, Hud, Hud.Kit
	end

	local function find(root, name)
		return root:FindFirstChild(name, true)
	end

	local function layerOf(c)
		return c.playerGui.Hud.Layer
	end

	describe("Without a finger", function()
		it("opens the map with M, closes it with M and with B", function()
			local c = boot()
			local Router = c.kernel.Router
			c:Press("M")
			c:Advance(0.5)
			expect(Router:Current()).toBe("Hud.Map")
			c:Press("M")
			c:Advance(0.6)
			expect(Router:Current()).toBeNil()
			c:UseGamepad(true)
			c:Press("DPadRight")
			c:Advance(0.5)
			expect(Router:Current()).toBe("Hud.Map")
			expect(c:Selected() ~= nil).toBe(true)
			c:Press("ButtonB")
			c:Advance(0.6)
			expect(Router:Current()).toBeNil()
			expect(c:Problems()).toEqual({})
		end)

		it("takes a photo with the pad and always has the next button in hand", function()
			local c = boot()
			c:UseGamepad(true)
			c.kernel.Router:Open("Hud.Photo")
			c:Advance(1)
			expect(c:Selected().Name).toBe("Shutter")
			c:Press("ButtonA")
			c:Advance(3)
			local name = c:Selected() and c:Selected().Name
			expect(name == "Keep" or name == "Again").toBe(true)
			c:Press("ButtonB")
			c:Advance(1)
			expect(c.kernel.Router:IsOpen("Hud.Photo")).toBe(false)
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("Friends of mine and of others", function()
		it("sets the second and the third down with F2, F3, LB and RB, but not in a fight", function()
			local c, Hud = boot(nil, false)
			local placed = {}
			local lines = { a = "cometkit", b = "bubblin", d = "dawnling" }
			c.kernel._systems.Friends = {
				state = "ready",
				module = {
					Name = "Friends",
					Team = function()
						return { "a", "b", "d" }
					end,
					Get = function(_, id)
						return { id = id, line = lines[id] }
					end,
					Place = function(_, id)
						table.insert(placed, id)
						return true
					end,
					IsOut = function()
						return false
					end,
				},
			}
			c:Advance(1)
			expect(find(find(find(Hud:Find("team"), "Friend2"), "Key"), "Letters").Text).toBe("F2")
			for _, key in { "F2", "F3" } do
				c:Press(key)
				c:Advance(0.2)
			end
			Hud:Quiet("fight", true)
			c:Press("F2")
			Hud:Quiet("fight", false)
			c:UseGamepad(true)
			c:Advance(1)
			expect(find(find(find(Hud:Find("team"), "Friend3"), "Key"), "Letters").Text).toBe("RB")
			c:Press("ButtonR1")
			c:Press("ButtonL1")
			c:Advance(0.2)
			expect(placed).toEqual({ "b", "d", "d", "b" })
			c.kernel._systems.Friends = nil
			expect(c:Problems()).toEqual({})
		end)

		it("shows the ranches of the others on the map, friends first, and a tap visits", function()
			local c, Hud = boot(t.Roblox.Vector2.new(568, 320), true)
			local sent = {}
			local old = c.kernel.Net.Request
			c.kernel.Net.Request = function(self, name, args)
				if name == "Home.Visit" then
					table.insert(sent, args.site)
					return false, "The gate is shut just now."
				end
				return old(self, name, args)
			end
			local sites = {}
			for n = 1, 7 do
				sites["s" .. n] = { user = 70 + n, name = "N", step = 1, rev = 1 }
			end
			c.kernel.Store:ApplyPatches({
				{ "global.Home", { sites = sites } },
				{ "session.Home", { friends = { u75 = true } } },
				{ "session.Hud", { hidden = { u71 = true } } },
			})
			c.kernel.Router:Open("Hud.Map")
			c:Advance(1)
			local map = find(c.playerGui.Screens, "Map")
			expect(find(map, "Ranch_s1")).toBe(nil) -- hidden
			local first, second = find(map, "Ranch_s5"), find(map, "Ranch_s2")
			expect(first.AbsolutePosition.Y < second.AbsolutePosition.Y).toBe(true)
			expect(first.AbsolutePosition.X >= 0 and first.AbsoluteSize.X >= 44).toBe(true)
			c:Click(first)
			c:Advance(1)
			expect(sent).toEqual({ "s5" })
			expect(find(find(c.playerGui, "Toast"), "Letters").Text).toBe("The gate is shut just now.")
			expect(c:Problems()).toEqual({})
			local _ = Hud
		end)
	end)

	describe("Who may invite me", function()
		it("is a switch of the settings, and whoever is hidden can be shown again", function()
			local c = boot(t.Roblox.Vector2.new(568, 320), true)
			local sent = {}
			local old = c.kernel.Net.Request
			c.kernel.Net.Request = function(self, name, args)
				if name == "Folk.Asks" or name == "Hud.Show" then
					table.insert(sent, name .. (args.who or args.user or ""))
					return true
				end
				return old(self, name, args)
			end
			c.kernel.Store:ApplyPatches({
				{ "profile.Folk", { asks = "friends" } },
				{ "profile.Hud", { hides = { u7 = 1, u8 = 2 } } },
			})
			c.kernel.Router:Open("Hud.Settings")
			c:Advance(1)
			local page = c.playerGui.Screens
			c:Click(find(find(page, "Asks"), "Pick_none"))
			c:Advance(0.3)
			-- Their faces in a row; a touch brings back that one only.
			c:Click(find(page, "ShowAll"))
			c:Advance(0.5)
			expect(find(page, "Asks")).toBe(nil)
			c:Click(find(page, "Hidden_7"))
			c:Advance(0.5)
			expect(find(page, "Hidden_7")).toBe(nil)
			expect(find(page, "Hidden_8") ~= nil).toBe(true)
			c:Click(find(page, "Hidden_8"))
			c:Advance(0.5)
			expect(sent).toEqual({ "Folk.Asksnone", "Hud.Show7", "Hud.Show8" })
			expect(find(page, "ShowAll")).toBe(nil)
			expect(find(page, "Asks") ~= nil).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("What one has learned and won", function()
		it("tells every one of the nine habits, and thinks it over a head", function()
			local c, Hud = boot(t.Roblox.Vector2.new(568, 320), true)
			for _, stuff in { "ink", "jelly", "clay", "plush", "foil", "paint", "film", "fluff", "moon" } do
				for _, known in { true, false } do
					local card
					c.kernel.Core.UI.Mount(layerOf(c), function()
						card = Hud:TrickCard({ Stuff = stuff, Known = known, Line = "cometkit" })
						return card
					end)
					expect(find(card, "Trick") ~= nil).toBe(known)
				end
			end
			local head: any = t.Roblox.Vector2.new(560, 12) -- in a corner: the thought stays on the glass
			local away = Hud:Trick({
				Stuff = "film",
				Line = "cometkit",
				Over = function()
					return head
				end,
			})
			c:Advance(1)
			local thought = find(layerOf(c), "Thought")
			expect(thought.Visible).toBe(true)
			expect(thought.Position.X.Offset < 568).toBe(true)
			expect(thought.Position.Y.Offset > 0).toBe(true)
			head = nil
			c:Advance(0.2)
			expect(thought.Visible).toBe(false)
			away()
			c:Advance(0.2)
			expect(find(layerOf(c), "Thought")).toBe(nil)
			expect(find(layerOf(c), "Thought1")).toBe(nil)
			expect(c:Problems()).toEqual({})
		end)

		it("shows what she has won one after the other, and never in a fight", function()
			local c, Hud = boot()
			local worn = {}
			Hud:Quiet("fight", true)
			for _, name in { "Hat", "Wings", "Hat" } do
				Hud:Gift({
					Text = name,
					Raw = true,
					Key = name,
					Do = function()
						table.insert(worn, name)
					end,
				})
			end
			c:Advance(1)
			expect(find(layerOf(c), "Gift")).toBe(nil)
			Hud:Quiet("fight", false)
			c:Advance(1)
			c:Click(find(find(layerOf(c), "Gift"), "PutOn"))
			c:Advance(2)
			expect(worn).toEqual({ "Hat" })
			expect(find(layerOf(c), "Gift") ~= nil).toBe(true)
			c:Advance(9) -- nobody has to answer
			expect(find(layerOf(c), "Gift")).toBe(nil)
			expect(worn).toEqual({ "Hat" })
			expect(c:Problems()).toEqual({})
		end)

		it("has her ranch on the map, and says in how many mornings a land opens", function()
			local c, Hud = boot()
			local went = 0
			c.kernel._systems.Home = {
				state = "ready",
				module = {
					Name = "Home",
					Where = function()
						return t.Roblox.Vector3.new(300, 0, 300)
					end,
					Go = function()
						went += 1
						return true
					end,
				},
			}
			local Opening = c:require(c.world.game:GetService("ReplicatedStorage").Content.Opening)
			local built = Opening.ById.painted.built
			Opening.pretend(18)
			Opening.ById.painted.built = true
			c.kernel.Router:Open("Hud.Map")
			c:Advance(1)
			local map = find(c.playerGui.Screens, "Map")
			local soon = find(find(map, "Land_painted"), "Soon")
			expect(find(soon, "Letters").Text).toBe("3")
			c:Click(find(map, "Home"))
			c:Advance(1)
			expect(went).toBe(1)
			expect(c.kernel.Router:IsOpen("Hud.Map")).toBe(false)
			Opening.pretend(nil)
			Opening.ById.painted.built = built
			expect(c:Problems()).toEqual({})
			local _ = Hud
		end)
	end)
end
