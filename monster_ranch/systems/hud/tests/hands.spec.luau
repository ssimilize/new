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
