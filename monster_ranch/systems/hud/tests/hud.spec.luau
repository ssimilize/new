-- The edge of the screen: what stands there, what gives way, and that the cloth is really painted.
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

	describe("Hud", function()
		it("puts a control into its place, takes it away, and knows no other places", function()
			local c, Hud = boot()
			local made = 0
			local remove = Hud:Put("ladder", function(info)
				made += 1
				expect(info.mirror).toBe(false)
				return Hud.Kit.Ladder({ Line = "cometkit", Size = 1, Free = 2, Centre = info.centre })
			end)
			c:Advance(1)
			local root = Hud:Find("ladder")
			expect(root.AnchorPoint.X).toBe(1)
			expect(root.Visible).toBe(true)
			for size = 0, 3 do
				local button = find(root, "Size" .. size)
				expect(button.Size.X.Offset >= 44 and button.Size.Y.Offset >= 44).toBe(true)
			end
			remove()
			expect(Hud:Find("ladder")).toBeNil()
			expect(root.Parent).toBeNil()
			expect(made).toBe(1)
			expect(pcall(function()
				Hud:Put("shop", function() end)
			end)).toBe(false)
			-- heard although it was wrapped: a control nobody ever sees is a fault, not a matter of taste
			local loud = c:Problems()
			expect(#loud).toBe(1)
			expect(string.find(loud[1], "no place called shop", 1, true) ~= nil).toBe(true)
			c:ClearProblems() -- this one was asked for
		end)

		it("changes sides for the left hand", function()
			local c, Hud = boot()
			local mirror
			Hud:Put("ladder", function(info)
				mirror = info.mirror
				return Hud.Kit.Ladder({ Line = "cometkit", Size = 1, Free = 0, Mirror = info.mirror })
			end)
			c:Advance(1)
			c.kernel.Prefs.LeftHanded(true)
			c:Advance(1)
			expect(mirror).toBe(true)
			expect(Hud:Find("ladder").AnchorPoint.X).toBe(0)
			expect(c:Problems()).toEqual({})
		end)

		it("steps aside for a film, but keeps the ladder in a fight", function()
			local c, Hud = boot()
			local Kit = Hud.Kit
			Hud:Put("ladder", function()
				return Kit.Ladder({ Line = "cometkit", Size = 1, Free = 0 })
			end)
			Hud:Put("map", function()
				return Kit.Button({ Icon = "feather" })
			end)
			c:Advance(1)
			Hud:Quiet("fight", true)
			c:Advance(2)
			expect(Hud:Find("ladder").Visible).toBe(true)
			expect(Hud:Find("map").Visible).toBe(false)
			Hud:Quiet("film", true)
			c:Advance(2)
			expect(Hud:Find("ladder").Visible).toBe(false)
			Hud:Quiet("fight", false)
			Hud:Quiet("film", false)
			c:Advance(2)
			expect(Hud:Find("map").Visible).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("has no ladder for somebody without a friend, and only the tray for a builder", function()
			local c, Hud = boot()
			local team = {}
			c.kernel._systems.Friends = {
				state = "ready",
				module = {
					Name = "Friends",
					Team = function()
						return team
					end,
					Get = function()
						return { line = "staticat" }
					end,
					Key = function()
						return "m"
					end,
				},
			}
			for _, id in { "ladder", "tray", "tool" } do
				Hud:Put(id, function()
					return Hud.Kit.Button({ Name = id, Icon = "hand", Size = 50 })
				end)
			end
			local function there(id)
				c:Advance(1.5)
				return Hud:Find(id).Visible
			end
			expect(there("ladder")).toBe(false)
			Hud:Quiet("dream", true) -- the first film lends one
			expect(there("ladder")).toBe(true)
			Hud:Quiet("dream", false)
			expect(there("ladder")).toBe(false)
			team = { "a" } -- somebody comes along
			expect(there("ladder")).toBe(true)
			Hud:Quiet("build", true)
			expect({ there("ladder"), there("tool"), there("tray") }).toEqual({ false, false, true })
			Hud:Quiet("build", false)
			expect({ there("ladder"), there("tool"), there("tray") }).toEqual({ true, true, true })
			c.kernel._systems.Friends = nil
			expect(c:Problems()).toEqual({})
		end)

		-- What stands in a tray, as others build it: named buttons, and what each of them did.
		local function tray(c, Hud, id, names, how)
			local did = {}
			local remove = Hud:Put(id, function()
				local list = {}
				for i, name in names do
					list[i] = Hud.Kit.Button({
						Name = name,
						Icon = "hand",
						Size = 60,
						Position = t.Roblox.UDim2.fromOffset((i - 1) * 70, 0),
						Do = function()
							table.insert(did, name)
						end,
					})
				end
				return c.kernel.Core.UI.Make("Frame", {
					Name = "Tray",
					BackgroundTransparency = 1,
					Size = t.Roblox.UDim2.fromOffset(#names * 70, 60),
					Children = list,
				})
			end, how)
			return did, remove
		end

		it("lets a pad answer every tray: chosen by itself, B is the way out", function()
			local c, Hud = boot()
			c:UseGamepad(true)
			for id, one in
				{
					ring = { { "Keep", "Treat", "Back" }, "Back", "Back" },
					tray = { { "Swap_a", "SwapLeave", "SwapShake" }, "Swap_a", "SwapLeave" },
				}
			do
				local did, remove = tray(c, Hud, id, one[1])
				c:Advance(0.2)
				expect(c:Selected()).toBeNil() -- not yet: the A that ended the last thing is still down
				c:Advance(1.2)
				expect(c:Selected().Name).toBe(one[2])
				c:Press("ButtonA")
				c:Press("ButtonB")
				expect(did).toEqual({ one[2], one[3] })
				remove()
				expect(c:Selected()).toBeNil()
			end
			-- somebody who puts it there says what B is
			local shut = 0
			local did, remove = tray(c, Hud, "tray", { "Dance" }, {
				Back = function()
					shut += 1
				end,
			})
			c:Advance(1.4)
			c:Press("ButtonB")
			c:Press("Backspace")
			expect({ shut, #did }).toEqual({ 2, 0 })
			remove()
			-- a page over it has the pad, and gives it back
			did, remove = tray(c, Hud, "tray", { "Swap_a", "SwapLeave" })
			c:Advance(1.4)
			c.kernel.Router:Open("Hud.Settings")
			c:Advance(1)
			expect(c:Selected():IsDescendantOf(Hud:Find("tray"))).toBe(false)
			c:Press("ButtonB")
			expect(did).toEqual({})
			c:Advance(1.6)
			expect(c:Selected().Name).toBe("Swap_a")
			-- in a fight the cross is for the sizes
			remove()
			Hud:Quiet("fight", true)
			did, remove = tray(c, Hud, "ring", { "Seat1" })
			c:Advance(1.4)
			expect(c:Selected()).toBeNil()
			c:Press("ButtonB")
			expect(did).toEqual({})
			remove()
			expect(c:Problems()).toEqual({})
		end)

		it("lets keys answer where she is held, and names them as they are printed", function()
			local c, Hud = boot(nil, false)
			local did, remove = tray(c, Hud, "ring", { "Keep", "Treat", "Back" })
			c:Advance(1.4)
			expect(c:Selected()).toBeNil() -- a mouse is there
			c:Press("Right")
			expect(c:Selected().Name).toBe("Back")
			c:Press("Backspace")
			expect(did).toEqual({ "Back" })
			remove()
			Hud:Put("ladder", function()
				return Hud.Kit.Ladder({ Line = "staticat", Size = 0, Free = 8 })
			end)
			Hud:Put("power", function()
				return Hud.Kit.Button({ Name = "Power", Icon = "bolt", Size = 54 })
			end)
			c:Advance(1)
			for size = 0, 3 do
				expect(find(find(Hud:Find("ladder"), "Size" .. size), "Key") ~= nil).toBe(true)
			end
			expect(find(Hud:Find("power"), "Key") ~= nil).toBe(true)
			c:UseGamepad(true)
			c:Advance(0.2)
			expect(find(find(Hud:Find("ladder"), "Size1"), "Key")).toBeNil()
			expect(find(Hud:Find("power"), "Key") ~= nil).toBe(true) -- X
			expect(c:Problems()).toEqual({})
		end)

		it("has a door for everything that holds her, and steps aside for whoever has her", function()
			local c, Hud = boot()
			local busy
			c.kernel._systems.Mount = {
				state = "ready",
				module = {
					Name = "Mount",
					Busy = function()
						return busy
					end,
					Lead = function()
						return "m"
					end,
				},
			}
			Hud:Put("ladder", function()
				return Hud.Kit.Ladder({ Line = "staticat", Size = 0, Free = 8 })
			end)
			local function now(id)
				c:Advance(1.5)
				local gui = Hud:Find(id)
				return gui ~= nil and gui.Visible
			end
			local asked = {}
			local net = c.kernel.Net
			local real = net.Request
			net.Request = function(_, action)
				table.insert(asked, action)
				return true
			end
			expect({ now("ladder"), now("map"), now("wake") }).toEqual({ true, true, false })
			-- a mouse hole: she runs in it herself, the sizes stay
			c.kernel.Store:ApplyPatches({ { "session.Tasks", { now = { task = "hole", kind = "hole" } } } })
			expect({ now("ladder"), now("map"), now("wake") }).toEqual({ true, false, true })
			-- on a bridge she lies: there is nothing to tap
			busy = "task"
			expect({ now("ladder"), now("map"), now("wake") }).toEqual({ false, false, true })
			c:Press("ButtonB")
			expect(asked).toEqual({}) -- the first one only pulls the ribbon half out,
			expect(c:Selected()).toBeNil() -- and the A of the next leap does not leave
			c:Advance(3.5) -- it has gone back up
			c:Press("ButtonB")
			expect(asked).toEqual({})
			c:Press("ButtonB")
			expect(asked).toEqual({ "Tasks.Leave" })
			c:Click(Hud:Find("wake"))
			expect(#asked).toBe(2)
			c.kernel.Store:ApplyPatches({ { "session.Tasks", { now = false } } })
			busy = "balloon" -- a reason that says nothing here
			expect({ now("ladder"), now("map"), now("wake") }).toEqual({ false, false, false })
			busy = nil
			expect({ now("ladder"), now("map") }).toEqual({ true, true })
			net.Request = real
			c.kernel._systems.Mount = nil
			expect(c:Problems()).toEqual({})
		end)

		it("puts the way out of a fight where no thumb is, and Roblox's own lists out of the way", function()
			local c, Hud = boot(t.Roblox.Vector2.new(568, 320))
			Hud:Put("wake", function()
				return Hud.Kit.Ribbon({})
			end)
			Hud:Put("power", function()
				return Hud.Kit.Button({ Name = "Power", Icon = "bolt", Size = 54 })
			end)
			c:Advance(1)
			expect(Hud:Find("wake").AbsolutePosition.X > 400).toBe(true)
			Hud:Quiet("fight", true)
			c:Advance(1)
			expect(Hud:Find("wake").AbsolutePosition.X > 400).toBe(true) -- upper right, where a way out always hangs
			Hud:Quiet("fight", false)
			local off = Hud:Put("skip", function()
				return Hud.Kit.Ribbon({ Icon = "skip" })
			end)
			expect(Hud.Roblox.Filming).toBe(true) -- no chat over the film
			off()
			expect(Hud.Roblox.Filming).toBe(false)
			expect(c:Problems()).toEqual({})
		end)

		it("chooses nothing in the tray while she builds: A belongs to the lawn", function()
			local c, Hud = boot(t.Roblox.Vector2.new(568, 320))
			c:UseGamepad(true)
			local function tray()
				return Hud:Put("tray", function()
					return c.kernel.Core.UI.Make("Frame", {
						Size = t.Roblox.UDim2.fromOffset(60, 60),
						Children = {
							Hud.Kit.Button({ Name = "Bag", Icon = "bag", Size = 54, Do = function() end }),
						},
					})
				end)
			end
			Hud:Quiet("build", true)
			local off = tray()
			c:Advance(1.5)
			expect(c:Selected()).toBeNil()
			off()
			Hud:Quiet("build", false)
			tray()
			c:Advance(1.5)
			expect(c:Selected() and c:Selected().Name).toBe("Bag")
			expect(c:Problems()).toEqual({})
		end)

		it("shows nothing flat before a picture is painted, and plain cloth where none ever comes", function()
			local c, Hud, Kit = boot()
			Kit.Loom.On = true
			Kit.Loom.step = function() end -- pictures, but nobody paints them
			Hud:Put("power", function()
				return Kit.Button({ Name = "Power", Icon = "bolt", Size = 54, Do = function() end })
			end)
			local function flat(root): number
				local n = 0
				for _, one in root:GetDescendants() do
					if one:IsA("GuiObject") and one.Visible and one.BackgroundTransparency < 0.9 then
						n += 1
					end
				end
				return n
			end
			c:Advance(1)
			expect(flat(Hud:Find("power"))).toBe(0)
			c:Advance(4.5)
			expect(flat(Hud:Find("power")) > 0).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("shows keys to who has keys and a stick to who has a stick", function()
			local c, Hud = boot(nil, false)
			local back = Hud:Finger("drag")
			c:Advance(0.5)
			local root = find(layerOf(c), "Finger")
			expect({ root.Board.Visible, root.Stick.Visible, root.Tip.Visible }).toEqual({
				true,
				false,
				false,
			})
			c:UseGamepad(true)
			c:Advance(4)
			expect({ root.Board.Visible, root.Stick.Visible, root.Tip.Visible }).toEqual({
				false,
				true,
				false,
			})
			back()
			expect(c:Problems()).toEqual({})
		end)

		it("keeps the prompt off the face of a guest in the bowl", function()
			local V3, CF = t.Roblox.Vector3, t.Roblox.CFrame
			local c, Hud = boot(t.Roblox.Vector2.new(568, 320))
			local camera = c.globals.workspace.CurrentCamera
			camera.CFrame = CF.new(0, 9, 26) * CF.Angles(-0.12, 0, 0)
			local guest = { place = CF.new(0, 1, 0), height = 7 }
			c.kernel._systems.Wild = {
				state = "ready",
				module = {
					Name = "Wild",
					Near = function()
						return { { key = "g" } }
					end,
					Body = function()
						return guest
					end,
				},
			}
			c.localPlayer.Character:FindFirstChild("HumanoidRootPart").CFrame = CF.new(0, 0, 8)
			Hud:Offer("bowl", { icon = "bowl", x = 0, y = 0, z = 0, up = 2.5, fn = function() end })
			c:Advance(1.5)
			local prompt = find(layerOf(c), "Prompt")
			local low = camera:WorldToScreenPoint(V3.new(0, 1, 0))
			local high = camera:WorldToScreenPoint(V3.new(0, 8, 0))
			local long = low.Y - high.Y
			local at, size = prompt.Offer.AbsolutePosition, prompt.Offer.AbsoluteSize
			local over = at.X + size.X > low.X - long * 0.33
				and at.X < low.X + long * 0.33
				and at.Y < high.Y + long * 0.6
				and at.Y + size.Y > high.Y
			expect(long > 40).toBe(true)
			expect(over).toBe(false)
			guest = nil
			c:Advance(1.5)
			expect(math.abs(at.X + size.X / 2 - low.X) > 20).toBe(true)
			expect(math.abs(prompt.Offer.AbsolutePosition.X + size.X / 2 - low.X) < 4).toBe(true)
			c.kernel._systems.Wild = nil
			expect(c:Problems()).toEqual({})
		end)

		it("dyes the clouds one has made, and tells only of those", function()
			local c, Hud = boot()
			local made = { golden = 2, comet = 1 }
			local gui
			c.kernel.Core.UI.Mount(c.playerGui.Hud, function()
				gui = Hud:Weather({
					Made = function()
						return made
					end,
					Thanks = function()
						return 3
					end,
				})
				return gui
			end)
			c:Advance(1.5)
			expect(#gui:GetChildren() >= 13).toBe(true)
			expect(find(find(gui, "Sky_golden"), "Cloth").ImageTransparency).toBe(0)
			expect(find(find(gui, "Sky_frost"), "Cloth").ImageTransparency).toBe(0.5)
			expect(gui.Says.Text).toBe("Held up against the low sun")
			c:Click(find(gui, "Sky_frost")) -- how that one is made it does not say
			expect(gui.Says.Text).toBe("Held up against the low sun")
			c:Click(find(gui, "Sky_comet"))
			expect(gui.Says.Text).toBe("Tap it up 3 times at night")
			c.kernel.Prefs.Language("es")
			c:Advance(0.3)
			expect(gui.Says.Text).toBe("De noche, tócala 3 veces en el aire")
			expect(c:Problems()).toEqual({})
		end)

		it("shows one prompt: the highest order, then the nearest; a key presses it", function()
			local c, Hud = boot()
			local said = {}
			local root = c.character.HumanoidRootPart
			local at = root.Position
			local function offer(id, x, order)
				return Hud:Offer(id, {
					icon = "egg",
					x = at.X + x,
					z = at.Z,
					reach = 20,
					order = order,
					fn = function()
						table.insert(said, id)
					end,
				})
			end
			offer("far", 9)
			local near = offer("near", 4)
			offer("away", 60, 9)
			c:Advance(0.5)
			local layer = layerOf(c)
			expect(find(layer, "Prompt") ~= nil).toBe(true)
			c:Press("E")
			c:Advance(0.3)
			expect(said).toEqual({ "near" })
			local loud = offer("loud", 12, 3)
			c:Advance(0.5)
			c:Press("E")
			c:Advance(0.3)
			expect(said).toEqual({ "near", "loud" })
			loud()
			near()
			c:Advance(0.5)
			c:Press("E")
			c:Advance(0.3)
			expect(said).toEqual({ "near", "loud", "far" })
			local who = Hud:Offer("who", {
				icon = "egg",
				picture = { line = "cometkit", form = 1 },
				x = at.X,
				z = at.Z,
				reach = 20,
				order = 9,
				fn = function()
					table.insert(said, "who")
				end,
			})
			c:Advance(1)
			expect(find(find(layer, "Prompt"), "Who") ~= nil).toBe(true) -- she looks out, and the finger goes through her
			c:Click(find(find(layer, "Prompt"), "Offer"))
			c:Advance(0.3)
			expect(said[4]).toBe("who")
			who()
			c:Advance(0.5)
			Hud:Quiet("film", true)
			c:Advance(0.5)
			expect(find(layer, "Prompt")).toBeNil()
			expect(c:Problems()).toEqual({})
		end)

		it("pins three marks at most, the important ones first, and forgets old ones", function()
			local c, Hud = boot()
			local layer = layerOf(c)
			local function pinned()
				local list = {}
				for _, child in layer:GetChildren() do
					local id = string.match(child.Name, "^Mark_(.+)$")
					if id then
						table.insert(list, id)
					end
				end
				table.sort(list)
				return list
			end
			-- never two of a kind: one for now, one for today, one for this week
			for index, id in { "a", "b", "c", "d" } do
				Hud:Mark(id, { icon = "star", x = index * 50, z = 0 })
			end
			expect(pinned()).toEqual({ "d" })
			Hud:Mark("cap", { icon = "crown", x = 0, z = 90, when = "today" })
			Hud:Mark("wonder", { icon = "star", x = 0, z = 90, order = -1 }) -- known to be of today
			Hud:Mark("fold", { icon = "cloud", x = 90, z = 90, when = "week" })
			expect(pinned()).toEqual({ "cap", "d", "fold" })
			Hud:Mark("e", { icon = "heart", x = 0, z = 0, order = 5, till = c.kernel:Now() + 3 })
			expect(pinned()).toEqual({ "cap", "e", "fold" })
			expect(#Hud:Marks()).toBe(3)
			c:Advance(5)
			expect(pinned()).toEqual({ "cap", "d", "fold" })
			expect(c:Problems()).toEqual({})
		end)

		it("leaves the pin she is running to where it is", function()
			local c, Hud = boot()
			local V, CF = t.Roblox.Vector3, t.Roblox.CFrame
			local root = c.localPlayer.Character:FindFirstChild("HumanoidRootPart")
			local function shown()
				local icons = {}
				for _, one in Hud:Marks() do
					table.insert(icons, one.icon)
				end
				return table.concat(icons, " ")
			end
			root.CFrame = CF.new(0, 3, 0)
			local off = Hud:Mark("care", { icon = "heart", x = 0, z = 200, when = "today" })
			c:Advance(1)
			-- she stands: whoever is newer may hang there
			local moon = Hud:Mark("moon", { icon = "moon", x = 90, z = 0, when = "today" })
			expect(shown()).toBe("moon")
			moon()
			for z = 10, 90, 10 do
				root.CFrame = CF.new(V.new(0, 3, z))
				c:Advance(0.5)
			end
			Hud:Mark("post", { icon = "gift", x = -90, z = 0, when = "today", order = 5 })
			c:Advance(3)
			expect(shown()).toBe("heart")
			-- its owner takes it down and hangs it up again at the same place
			off()
			off = Hud:Mark("care", { icon = "heart", x = 1, z = 200, when = "today" })
			expect(shown()).toBe("heart")
			-- what she asks for herself comes at once
			local flag = Hud:Mark("map_hill", { icon = "flag", x = 50, z = 50, when = "today", order = 9 })
			expect(shown()).toBe("flag")
			flag()
			-- she has turned to something else
			c:Advance(12)
			expect(shown()).toBe("gift")
			-- it is gone for good: nobody holds its place
			for z = 80, 20, -10 do
				root.CFrame = CF.new(V.new(-60, 3, z))
				c:Advance(0.5)
			end
			Hud:Mark("late", { icon = "star", x = 0, z = 300, when = "today", order = 6 })
			expect(shown()).toBe("gift")
			off()
			expect(shown()).toBe("gift")
			expect(c:Problems()).toEqual({})
		end)

		it("never lays a prompt or a pin on the monster I ride", function()
			local c, Hud = boot(t.Roblox.Vector2.new(568, 320))
			local V, CF = t.Roblox.Vector3, t.Roblox.CFrame
			local camera = c.world.workspace.CurrentCamera
			camera.CameraType = t.Roblox.Enum.CameraType.Scriptable
			camera.CFrame = CF.new(0, 14, 34) * CF.Angles(0.12, 0, 0) -- lookAt of the test engine looks the other way
			local Mount = {
				Name = "Mount",
				Place = function()
					return CF.new(0, 0, 0)
				end,
				Size = function()
					return 2 -- a house in the middle of the picture
				end,
				Lead = function()
					return "one"
				end,
			}
			c.kernel._systems.Mount = { module = Mount, folder = nil, state = "ready" }
			Hud:Offer("bowl", { icon = "bowl", x = 0, y = 8, z = 0, up = 6, reach = 50, fn = function() end })
			Hud:Mark("behind", { icon = "flag", x = 0, y = 0, z = 90 })
			c:Advance(1.5)
			local layer = layerOf(c)
			local function points(at): any
				local p = camera:WorldToScreenPoint(at)
				return (t.Roblox.Vector2.new(p.X, p.Y) - layer.AbsolutePosition) / layer.UIScale.Scale
			end
			local feet, head = points(V.new(0, 0, 0)), points(V.new(0, 26, 0))
			local half = (feet.Y - head.Y) * 0.3
			for name, box in { Prompt = { 28, 78, 24 }, Mark_behind = { 17, 50, 14 } } do
				local at = find(layer, name).Position
				local x, y = at.X.Offset, at.Y.Offset
				expect(y - box[3] > head.Y and y - box[2] < feet.Y).toBe(true) -- at her height ...
				expect(math.abs(x - feet.X) >= half + box[1] - 1).toBe(true) -- ... and beside her
				expect(x > 20 and x < 548).toBe(true)
			end
			c.kernel._systems.Mount = nil
			expect(c:Problems()).toEqual({})
		end)

		it("hangs a prompt and a pin below the flags and the map, never on them", function()
			local c, Hud, Kit = boot(t.Roblox.Vector2.new(568, 320), true)
			local CF = t.Roblox.CFrame
			local camera = c.world.workspace.CurrentCamera
			camera.CameraType = t.Roblox.Enum.CameraType.Scriptable
			camera.CFrame = CF.new(0, 14, 34) * CF.Angles(0.12, 0, 0)
			c.localPlayer.Character:FindFirstChild("HumanoidRootPart").CFrame = CF.new(0, 0, 8)
			Hud:Put("team", function()
				return Kit.Team({
					Rows = function()
						return {
							{ id = "a", line = "cometkit", size = 0 },
							{ id = "b", line = "bubblin", size = 0 },
							{ id = "c", line = "dawnling", size = 0 },
						}
					end,
				})
			end)
			local layer = layerOf(c)
			local function free(gui): boolean
				local at, size = gui.AbsolutePosition, gui.AbsoluteSize
				for _, root in { Hud:Find("team"), Hud:Find("map") } do
					for _, one in { root, table.unpack(root:GetDescendants()) } do
						if one:IsA("GuiButton") then
							local p, q = one.AbsolutePosition, one.AbsoluteSize
							if
								at.X < p.X + q.X
								and at.X + size.X > p.X
								and at.Y < p.Y + q.Y
								and at.Y + size.Y > p.Y
							then
								return false
							end
						end
					end
				end
				return true
			end
			for _, x in { -22, -16, -10, 22 } do -- a present in the corner, high up
				local offer = Hud:Offer("gift", {
					icon = "gift",
					x = x,
					y = 22,
					z = 0,
					reach = 60,
					fn = function() end,
				})
				local mark = Hud:Mark("now", { icon = "gift", x = x, y = 20, z = 0 })
				c:Advance(1.5)
				expect(free(find(layer, "Prompt").Offer)).toBe(true)
				expect(free(find(layer, "Mark_now"))).toBe(true)
				offer()
				mark()
			end
			expect(c:Problems()).toEqual({})
		end)

		it("says a thing once, one after the other", function()
			local c, Hud = boot()
			Hud:Toast({ Text = "3 / 8", Raw = true })
			Hud:Toast({ Text = "3 / 8", Raw = true })
			Hud:Toast({ Text = "4 / 8", Raw = true })
			c:Advance(1)
			expect(find(layerOf(c), "Letters").Text).toBe("3 / 8")
			c:Advance(3)
			expect(find(layerOf(c), "Letters").Text).toBe("4 / 8")
			c:Advance(4)
			expect(find(layerOf(c), "Toast")).toBeNil()
			expect(c:Problems()).toEqual({})
		end)

		it("counts what the ladder can do from the free lights", function()
			local c, Hud, Kit = boot()
			local Live = c:require(c.world.game:GetService("ReplicatedStorage").Packages.Live) -- the client's own copy
			local size, free = Live.Value(1), Live.Value(0)
			local taps = {}
			Hud:Put("ladder", function(info)
				return Kit.Ladder({
					Line = "cometkit",
					Size = size,
					Free = free,
					Cap = 2,
					Centre = info.centre,
					Tap = function(to)
						table.insert(taps, to)
						size(to)
					end,
				})
			end)
			c:Advance(1)
			local function tap(to)
				c:Click(find(Hud:Find("ladder"), "Size" .. to))
				c:Advance(0.3)
			end
			tap(2) -- a house costs three lights, she has one
			expect(taps).toEqual({})
			free(2)
			c:Advance(0.2)
			tap(2)
			free(0)
			tap(3) -- she has never been a hill
			tap(0)
			expect(taps).toEqual({ 2, 0 })
			expect(c:Problems()).toEqual({})
		end)

		it("lets a fight say which sizes may be taken, and keeps its way out on the glass", function()
			local c, Hud, Kit = boot()
			local Live = c:require(c.world.game:GetService("ReplicatedStorage").Packages.Live)
			local closed = Live.Value(true)
			local taps, out = {}, 0
			Hud:Put("ladder", function(info)
				return Kit.Ladder({
					Line = "cometkit",
					Size = 1,
					Free = 9,
					Centre = info.centre,
					State = function(size)
						return if size == 2 and closed() then "no" else nil
					end,
					Tap = function(to)
						table.insert(taps, to)
					end,
				})
			end)
			Hud:Put("wake", function()
				return Kit.Ribbon({
					Do = function()
						out += 1
					end,
				})
			end)
			Hud:Quiet("fight", true)
			c:Advance(1)
			c:Click(find(Hud:Find("ladder"), "Size2"))
			expect(taps).toEqual({})
			closed(false)
			c:Advance(0.3)
			c:Click(find(Hud:Find("ladder"), "Size2"))
			expect(taps).toEqual({ 2 })
			expect(c:IsShown(Hud:Find("wake"))).toBe(true)
			c:Click(find(layerOf(c), "Close"))
			expect(out).toBe(1)
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("Minute one", function()
		local function shown(c, Hud, options)
			local Live = c:require(c.world.game:GetService("ReplicatedStorage").Packages.Live)
			local size, free = Live.Value(1), Live.Value(0)
			Hud:Put("ladder", function(info)
				local props =
					{ Line = "cometkit", Size = size, Free = free, Centre = info.centre, Tap = size }
				for name, value in options or {} do
					props[name] = value
				end
				return Hud.Kit.Ladder(props)
			end)
			c:Advance(1)
			return size, free
		end

		it("shows a grey size what is missing, and asks for nothing when no light is missing", function()
			local c, Hud = boot()
			local size = shown(c, Hud)
			local scale = find(Hud:Find("ladder"), "Light2").UIScale
			c:Click(find(Hud:Find("ladder"), "Size2"))
			c:Advance(0.1)
			expect(math.abs(scale.Scale - 1) > 0.02).toBe(true)
			expect(find(Hud:Find("ladder"), "Light1").UIScale.Scale).toBe(1) -- she has this one
			expect(size()).toBe(1)
			c:Advance(3)
			expect(math.abs(scale.Scale - 1) < 0.02).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it(
			"flares by itself when lights make a size possible, not while size and lights change places",
			function()
				local c, Hud = boot()
				local size, free = shown(c, Hud)
				free(2)
				c:Advance(0.6)
				expect(find(Hud:Find("ladder"), "Halo") ~= nil).toBe(true)
				c:Advance(3)
				expect(find(Hud:Find("ladder"), "Halo")).toBeNil()
				size(2) -- 3 lights in her, 2 beside: for one moment it looks like 5
				free(0)
				c:Advance(0.6)
				expect(find(Hud:Find("ladder"), "Halo")).toBeNil()
				expect(c:Problems()).toEqual({})
			end
		)

		it("keeps the first glow until it is taken, even where a fight still says no", function()
			local c, Hud = boot()
			local taken = {}
			local _, free = shown(c, Hud, {
				State = function(size)
					return if size == 1 then "now" else "no"
				end,
				Tap = function(size)
					table.insert(taken, size)
				end,
			})
			free(2)
			Hud:Lit(2)
			c:Advance(8)
			expect(find(Hud:Find("ladder"), "Halo") ~= nil).toBe(true)
			c:Click(find(Hud:Find("ladder"), "Size2"))
			c:Advance(0.3)
			expect(taken).toEqual({ 2 })
			expect(find(Hud:Find("ladder"), "Halo")).toBeNil()
			expect(c:Problems()).toEqual({})
		end)

		it("hangs a dark heart over the wild one for each light it can lose, and fills them", function()
			local c, Hud = boot(t.Roblox.Vector2.new(568, 320))
			shown(c, Hud)
			local left, got = 2, 0
			local head: any = t.Roblox.Vector2.new(300, 120)
			local foe = {
				Left = function()
					return left
				end,
				Got = function()
					return got
				end,
				Over = function()
					return head
				end,
			}
			local function row(): { number }
				local all, full = 0, 0
				local wishes = find(layerOf(c), "Wishes")
				for n = 1, 3 do
					local one = find(wishes, "Wish" .. n)
					if wishes.Visible and one.Visible then
						all += 1
						full += if find(one, "Full").Visible then 1 else 0
					end
				end
				return { all, full }
			end
			Hud:Heart(1, foe)
			c:Advance(1)
			expect(row()).toEqual({ 2, 0 })
			-- the rules have counted it, the eye has not: it is still on its way
			left, got = 1, 1
			Hud:Love(function()
				return head
			end)
			c:Advance(0.3)
			expect(row()).toEqual({ 2, 0 })
			c:Advance(1.2)
			expect(row()).toEqual({ 2, 1 })
			left = 0 -- smaller, but not in that body: this wish is gone
			c:Advance(1)
			expect(row()).toEqual({ 1, 1 })
			head = t.Roblox.Vector2.new(4000, -900) -- a hill: the head is out of the picture, the hearts are not
			c:Advance(2)
			local at = find(find(layerOf(c), "Wishes"), "Wish1").Position
			expect(at.X.Offset < 500 and at.Y.Offset > 10).toBe(true)
			Hud:Heart(nil)
			c:Advance(0.5)
			expect(row()).toEqual({ 1, 1 })
			c:Advance(3)
			expect(row()).toEqual({ 0, 0 })
			Hud:Heart(2) -- a fight without that knowledge: only the ladder
			c:Advance(0.5)
			expect(row()).toEqual({ 0, 0 })
			expect(c:Problems()).toEqual({})
		end)

		it("hangs one heart on one size, throws it, and grows a new one", function()
			local c, Hud = boot()
			shown(c, Hud)
			local function hearts()
				local where = {}
				for size = 0, 3 do
					if find(find(Hud:Find("ladder"), "Size" .. size), "Heart") then
						table.insert(where, size)
					end
				end
				return where
			end
			expect(hearts()).toEqual({})
			Hud:Heart(0)
			c:Advance(0.3)
			expect(hearts()).toEqual({ 0 })
			local landed = 0
			Hud:Love(function()
				return nil -- the chest is behind the camera: it still comes to an end
			end, function()
				landed += 1
			end)
			c:Advance(0.2)
			expect(hearts()).toEqual({})
			expect(find(layerOf(c), "Love") ~= nil).toBe(true)
			c:Advance(0.8)
			expect(landed).toBe(1)
			expect(find(layerOf(c), "Love")).toBeNil()
			expect(hearts()).toEqual({ 0 })
			Hud:Heart(2)
			c:Advance(0.2)
			expect(hearts()).toEqual({ 2 })
			Hud:Heart(nil)
			c:Advance(0.2)
			expect(hearts()).toEqual({})
			expect(c:Problems()).toEqual({})
		end)

		it("points with a finger of light, only at somebody who does nothing", function()
			local c, Hud = boot()
			shown(c, Hud)
			local back = Hud:Finger("tap", 2, 1)
			c:Advance(0.5)
			local gui = find(layerOf(c), "Finger")
			expect(gui.Visible).toBe(false) -- it waits
			c:Advance(1)
			expect(gui.Visible).toBe(true)
			c:Press("W")
			c:Advance(0.1)
			expect(gui.Visible).toBe(false)
			c:Advance(4)
			expect(gui.Visible).toBe(true)
			local second = Hud:Finger("drag")
			back() -- the old one has nothing to say any more
			c:Advance(1)
			expect(gui.Visible).toBe(true)
			second()
			c:Advance(0.1)
			expect(gui.Visible).toBe(false)
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("Tool and tray", function()
		it("stand clear of ladder, power, team and map on a phone, and step aside for a fight", function()
			local c, Hud, Kit = boot(t.Roblox.Vector2.new(568, 320))
			local function button()
				return Kit.Button({ Icon = "hammer", Size = 52, Do = function() end })
			end
			Hud:Put("ladder", function(info)
				return Kit.Ladder({ Line = "cometkit", Size = 1, Free = 2, Centre = info.centre })
			end)
			Hud:Put("power", button)
			Hud:Put("tool", button)
			Hud:Put("tray", button)
			c:Advance(1)
			local function box(id)
				local gui = Hud:Find(id)
				return gui.AbsolutePosition, gui.AbsolutePosition + gui.AbsoluteSize
			end
			local low, high = box("tool")
			for _, other in { "ladder", "power", "map" } do
				local a, b = box(other)
				expect(low.X >= b.X or high.X <= a.X or low.Y >= b.Y or high.Y <= a.Y).toBe(true)
			end
			Hud:Quiet("fight", true)
			c:Advance(1)
			expect(c:IsShown(Hud:Find("tool"))).toBe(false)
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("Team", function()
		it("says who stands somewhere by itself", function()
			local c, Hud, Kit = boot()
			local Live = c:require(c.world.game:GetService("ReplicatedStorage").Packages.Live)
			local away, taps = Live.Value(false), {}
			Hud:Put("team", function()
				return Kit.Team({
					Rows = function()
						return {
							{ id = "a", line = "cometkit", size = 0 },
							{ id = "b", line = "bubblin", size = 0, away = away() },
						}
					end,
					Do = function(id)
						table.insert(taps, id)
						away(not away())
					end,
				})
			end)
			c:Advance(0.5)
			expect(find(Hud:Find("team"), "Set")).toBeNil()
			c:Click(find(Hud:Find("team"), "Friend2"))
			c:Advance(0.3)
			expect(find(find(Hud:Find("team"), "Friend2"), "Set") ~= nil).toBe(true)
			c:Click(find(Hud:Find("team"), "Friend2"))
			c:Advance(0.3)
			expect(find(Hud:Find("team"), "Set")).toBeNil()
			expect(taps).toEqual({ "b", "b" })
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("Pages", function()
		it("open, close and leave nothing behind", function()
			local c, Hud = boot()
			Hud.Kit.Loom.Share = 5
			-- A screen's root stays once it was built; from then on every visit has to leave as much as it found.
			local function visit(name)
				c.kernel.Router:Open("Hud." .. name)
				c:Advance(0.8)
				expect(c.kernel.Router:IsOpen("Hud." .. name)).toBe(true)
				expect(find(c.playerGui, "Close") ~= nil).toBe(true)
				c.kernel.Router:Close("Hud." .. name)
				c:Advance(1.5)
				return #c.playerGui:GetDescendants()
			end
			for _, name in { "Map", "Settings", "Photo" } do
				local after = visit(name)
				visit(name)
				expect(name .. visit(name)).toBe(name .. after)
			end
			expect(c:Problems()).toEqual({})
		end)

		it("sets what one touches: a switch, a patch, a slide by the pad", function()
			local c = boot()
			local Prefs = c.kernel.Prefs
			c.kernel.Router:Open("Hud.Settings")
			c:Advance(0.6)
			c:Click(find(c.playerGui, "Pick_es"))
			expect(Prefs.Language()).toBe("es")
			c:Click(find(c.playerGui, "Pick_1"))
			expect(Prefs.Auto()).toBe(false)
			expect(Prefs.Quality()).toBe(1)
			c:Advance(0.4)
			expect(c:HasText("Ajustes")).toBe(true)
			c:Click(find(c.playerGui, "ToEasier"))
			c:Advance(0.5)
			c:Click(find(c.playerGui, "Buzz"))
			c:Click(find(c.playerGui, "Calm"))
			expect({ Prefs.Haptics(), Prefs.Motion() }).toEqual({ false, false })
			c:Click(find(c.playerGui, "Wild"))
			for _, name in { "Left", "Taps", "Gentle" } do
				c:Click(find(c.playerGui, name))
			end
			expect({ Prefs.Motion(), Prefs.LeftHanded(), Prefs.Taps(), Prefs.Gentle() }).toEqual({
				true,
				true,
				true,
				true,
			})
			c.kernel.Router:Close()
			c:Advance(0.6)
			c.kernel.Router:Open("Hud.Settings")
			c:Advance(0.6)
			expect(find(c.playerGui, "Pick_es") ~= nil).toBe(true) -- it begins at the first page again
			expect(c:Problems()).toEqual({})
		end)

		it("moves Roblox's stick and jump button for a left-handed child, and back", function()
			local c = boot()
			local new, U = c.Instance.new, t.Roblox.UDim2
			local gui, stick, jump = new("ScreenGui"), new("Frame"), new("ImageButton")
			gui.Name, stick.Name, jump.Name = "TouchGui", "DynamicThumbstickFrame", "JumpButton"
			stick.Position, stick.Size = U.new(0, 0, 1 / 3, 0), U.new(0.4, 0, 2 / 3, 0)
			jump.Position, jump.Size = U.new(1, -95, 1, -90), U.fromOffset(70, 70)
			stick.Parent, jump.Parent = gui, gui
			gui.Parent = c.playerGui
			c:Advance(0.2)
			expect(stick.Position.X.Scale).toBe(0)
			c.kernel.Prefs.LeftHanded(true)
			c:Advance(0.2)
			expect(math.abs(stick.Position.X.Scale - 0.6) < 0.001).toBe(true)
			expect({ jump.Position.X.Scale, jump.Position.X.Offset }).toEqual({ 0, 25 })
			jump.Position = U.new(1, -95, 1, -90) -- the phone was turned: Roblox lays it out anew
			c:Advance(0.2)
			expect(jump.Position.X.Offset).toBe(25)
			c.kernel.Prefs.LeftHanded(false)
			c:Advance(0.2)
			expect({ jump.Position.X.Scale, jump.Position.X.Offset }).toEqual({ 1, -95 })
			expect(math.abs(stick.Position.X.Scale) < 0.001).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("holds by tapping for who cannot hold", function()
			local c, Hud = boot()
			local did = {}
			local off = Hud:Put("skip", function()
				return Hud.Kit.Ribbon({
					Name = "Skip",
					Icon = "skip",
					Down = function()
						table.insert(did, "down")
					end,
					Up = function()
						table.insert(did, "up")
					end,
				})
			end)
			c:Advance(1)
			local ribbon = find(c.playerGui, "Skip")
			local function tap()
				Hud.Kit.Press(ribbon, true)
				c:Advance(0.1)
				Hud.Kit.Press(ribbon, false)
				c:Advance(0.1)
			end
			tap()
			expect(did).toEqual({ "down", "up" })
			c.kernel.Prefs.Taps(true)
			tap()
			expect(did).toEqual({ "down", "up", "down" })
			tap()
			expect(did).toEqual({ "down", "up", "down", "up" })
			tap()
			off() -- gone while it is held
			c:Advance(1)
			expect(did[#did]).toBe("up")
			expect(#did).toBe(6)
			expect(c:Problems()).toEqual({})
		end)

		it("takes a photo without anything in the way and tells who remembers", function()
			local c, Hud = boot()
			local told
			local pressed = 0
			c.kernel:_cue("Hud.Shutter"):Connect(function()
				pressed += 1
				expect(told).toBeNil() -- before the picture, not after it
			end)
			c.kernel:_cue("Hud.Photo"):Connect(function(what)
				told = what
			end)
			c.kernel.Router:Open("Hud.Photo")
			c:Advance(1)
			expect(c.playerGui.Dim:FindFirstChild("Dim", true).Visible).toBe(false) -- the world is the picture: no veil
			c:Click(find(c.playerGui, "Shutter"))
			c:Advance(0.05)
			expect(find(c.playerGui, "Shutter")).toBeNil()
			c:Advance(3)
			expect(told and told.land).toBe("toon")
			expect(pressed).toBe(1)
			expect(find(c.playerGui, "Print") ~= nil).toBe(true)
			c:Click(find(c.playerGui, "Again"))
			c:Advance(0.3)
			expect(find(c.playerGui, "Shutter") ~= nil).toBe(true)
			expect(Hud:Find("map") ~= nil).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("Budget", function()
		it("keeps the whole edge of the screen, with everything on it, under 250 gui objects", function()
			local c, Hud, Kit = boot()
			Kit.Loom.Share = 5
			Hud:Put("ladder", function(info)
				return Kit.Ladder({ Line = "cometkit", Size = 1, Free = 9, Centre = info.centre })
			end)
			Hud:Put("power", function()
				return Kit.Button({ Icon = "bolt", Tone = "main", Size = 54, Do = function() end })
			end)
			Hud:Put("team", function()
				return Kit.Team({
					Rows = function()
						return {
							{ id = "a", line = "cometkit", size = 1 },
							{ id = "b", line = "bubblin", size = 1 },
							{ id = "c", line = "dawnling", size = 0 },
						}
					end,
				})
			end)
			for i, icon in { "heart", "star", "egg" } do
				Hud:Mark(
					"m" .. i,
					{ icon = icon, x = i * 40, z = -40, when = ({ "now", "today", "week" })[i] }
				)
			end
			Hud:Toast({ Text = "In your gallery", Icon = "heart" })
			c:Advance(1.5)
			local count = 0
			for _, one in layerOf(c):GetDescendants() do
				if one:IsA("GuiObject") then
					count += 1
				end
			end
			print("Hud: gui objects " .. count)
			expect(count > 40 and count <= 250).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("Large text", function()
		it("grows, and what no longer fits is shown smaller instead of cut off", function()
			local c, _, Kit = boot()
			local Live = c:require(c.world.game:GetService("ReplicatedStorage").Packages.Live)
			local function album()
				return Live.Scope(function()
					return Kit.Label({ Text = "Album", Raw = true })
				end)
			end
			local layer = layerOf(c)
			local words = Kit.Text({ Text = "Hi", Raw = true }) -- one line high
			words.Parent = layer
			c:Advance(0.1)
			expect(words.TextScaled).toBe(false)
			words.Text = string.rep("Shakes, swings and fast flights. ", 12)
			c:Advance(0.1)
			expect(words.TextScaled).toBe(true)
			local small = album()
			Kit.Large(1.36)
			local large = album()
			expect(large.Size.X.Offset > small.Size.X.Offset).toBe(true)
			Kit.Large(1)
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("Outlines", function()
		it("are whole: 64 x 64 cells in every form", function()
			local c, _, Kit = boot()
			local folder = c.world.game:GetService("ReplicatedStorage").Systems.Hud.Outlines
			for _, module in folder:GetChildren() do
				for form, row in c:require(module) do
					local ok, made = pcall(Kit.Forms.monster, row)
					expect(module.Name .. form .. tostring(ok and #made.cells)).toBe(
						module.Name .. form .. "4096"
					)
				end
			end
		end)
	end)

	describe("Kit", function()
		it("paints once for all who want the same, and lets go of what nobody holds", function()
			local c, Hud, Kit = boot()
			local UI = c.kernel.Core.UI
			local Loom = Kit.Loom
			Loom.Share = 5
			local before = Loom.bytes()
			local stop = UI.Mount(layerOf(c), function()
				return { Kit.Button({ Icon = "egg" }), Kit.Button({ Icon = "egg" }) }
			end)
			c:Advance(0.5)
			expect(Loom.waiting()).toBe(0)
			local one = Loom.bytes()
			expect(one > before).toBe(true)
			local stopMore = UI.Mount(layerOf(c), function()
				return Kit.Button({ Icon = "egg" })
			end)
			c:Advance(0.5)
			expect(Loom.bytes()).toBe(one)
			stop()
			stopMore()
			Loom.Room = 0
			UI.Mount(layerOf(c), function()
				return Kit.Bead({ Size = 21 })
			end)
			c:Advance(0.5)
			expect(Loom.bytes() < one).toBe(true)
			local _ = Hud
			expect(c:Problems()).toEqual({})
		end)

		it("reads its words in three languages and finds them as text", function()
			local c, Hud, Kit = boot()
			local label
			Hud:Put("map", function()
				label = Kit.Label({ Text = "Later" })
				return label
			end)
			c:Advance(0.5)
			local words = find(label, "Letters")
			expect(words.Text).toBe("Later")
			c.kernel.Prefs.Language("es")
			c:Advance(0.5)
			expect(words.Text).toBe("Luego")
			expect(Kit.Alphabet.has("¿Mañana? ÇÃÕ ÁÉÍÓÚ ÂÊÔ ÀÜ 0123456789 + - / : ! ,.")).toBe(
				true
			)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
