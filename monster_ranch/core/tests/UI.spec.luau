-- The interface kit in the real client: what it promises to everyone who builds a screen with it.
local RobloxMock = require("../../scripts/runtime/RobloxMock")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local TestKernel, ClientHarness = t.TestKernel, t.ClientHarness
	local Vector2, UDim2, Enum = t.Roblox.Vector2, t.Roblox.UDim2, t.Roblox.Enum
	local fire = RobloxMock.fire
	local PHONE = Vector2.new(568, 320)

	local function boot(options)
		local h = TestKernel.new({ fixtures = "core/tests/fixtures", systems = { "fixture_counter" } })
		local c = ClientHarness.new(h, h:Join(), options)
		local packages = c.world.game:GetService("ReplicatedStorage").Packages
		local UI = c.kernel.Core.UI
		assert(UI, "the interface kit did not load")
		return c, UI, c:require(packages.Live), c.kernel.Router.Layer
	end

	-- The other layers of the client have their own specs.
	local function problems(c)
		return c:Problems({ "Core%.%a+ failed", "%[Stage%]" })
	end

	local function named(root, name: string)
		return root:FindFirstChild(name, true)
	end

	-- A screen with every kind of block; `with` gets the Live values it shows.
	local function busy(UI, Live, with)
		local list = {}
		for index = 1, 12 do
			list[index] = { id = "pet" .. index, kg = index * 20 }
		end
		with.tab = Live.Value("crew")
		with.items = Live.Value(list)
		with.stars = Live.Value(950)
		with.off = Live.Value(false)
		with.value = Live.Value(0.4)
		with.on = Live.Value(true)
		return UI.Panel({
			Title = "Feed",
			Icon = "friends",
			Tabs = {
				{ id = "crew", icon = "paw", text = "Feed" },
				{ id = "bag", icon = "bag", text = "Jump" },
			},
			Tab = with.tab,
			Main = {
				UI.Button({
					Text = "Jump",
					Name = "Best",
					Icon = "jump",
					Kind = "main",
					Wants = true,
					Off = with.off,
					Do = function()
						with.pressed = (with.pressed or 0) + 1
					end,
				}),
			},
			Children = {
				UI.Column({
					Children = {
						UI.Stars({ Value = with.stars }),
						UI.Bar({ Value = with.value, Ghost = 0.8 }),
						UI.Slider({ Value = with.value, Icon = "music" }),
						UI.Toggle({ Value = with.on }),
						UI.Ring({ Value = with.value }),
						UI.Trick({ Icon = "bolt", Fill = with.value }),
						UI.Grid({
							Items = with.items,
							Key = function(item)
								return item.id
							end,
							Cell = Vector2.new(84, 88),
							Build = function(item, key)
								return UI.Portrait({
									Pet = { line = "staticat", form = 1 },
									Name = "Pet_" .. key,
									Text = function()
										return item().kg .. " kg"
									end,
									Raw = true,
								})
							end,
						}),
					},
				}),
			},
		})
	end

	-- Opens it the way a system does: through the Router.
	local function register(c, UI, Live, with)
		c.kernel.Router:Register("Test.Busy", function()
			return {
				Build = function()
					local root
					with.destroy = UI.Mount(nil, function()
						root = busy(UI, Live, with)
						return root
					end)
					return { Root = root }
				end,
			}
		end, nil)
	end

	describe("Make", function()
		it("follows Live values, and ends with its mount", function()
			local c, UI, Live, layer = boot()
			local wide, more = Live.Value(10), Live.Value(false)
			local clicks = 0
			local before = #layer:GetDescendants()
			local stop = UI.Mount(layer, function()
				return UI.Make("Frame", {
					Name = "Made",
					Size = function()
						return UDim2.fromOffset(wide(), 5)
					end,
					Children = {
						UI.Make("TextButton", {
							Name = "Hit",
							On = {
								Activated = function()
									clicks += 1
								end,
							},
						}),
						function()
							return more() and UI.Make("Frame", { Name = "More" }) or nil
						end,
					},
				})
			end)
			local made = layer:FindFirstChild("Made")
			expect(made.Size.X.Offset).toBe(10)
			wide(30)
			expect(made.Size.X.Offset).toBe(30)
			c:Click(made.Hit)
			expect(clicks).toBe(1)
			expect(made:FindFirstChild("More")).toBeNil()
			more(true)
			expect(made:FindFirstChild("More") ~= nil).toBe(true)
			more(false)
			expect(made:FindFirstChild("More")).toBeNil()
			stop()
			expect(#layer:GetDescendants()).toBe(before)
			wide(50) -- nobody listens any more
			expect(problems(c)).toEqual({})
		end)
	end)

	describe("A press", function()
		it("is answered in the frame it begins and acts on release", function()
			local c, UI, _, layer = boot()
			local done, down, up = 0, 0, 0
			UI.Mount(layer, function()
				return UI.Button({
					Name = "B",
					Text = "Feed",
					Do = function()
						done += 1
					end,
					Down = function()
						down += 1
					end,
					Up = function()
						up += 1
					end,
				})
			end)
			local button = layer.B
			local face = named(button, "Face")
			fire(button, "MouseButton1Down")
			expect(face.Position.Y.Offset > 3).toBe(true) -- no frame went by
			expect(done).toBe(0)
			expect(down).toBe(1)
			fire(button, "MouseButton1Up")
			fire(button, "Activated", nil, 1)
			expect(done).toBe(1)
			expect(up).toBe(1)
			c:Advance(1.5)
			expect(math.abs(face.Position.Y.Offset) < 0.1).toBe(true)
		end)

		it("on something switched off says why, and does nothing", function()
			local c, UI, Live, layer = boot({ localeId = "pt-br" })
			local reason: any = Live.Value("Jump")
			local done = 0
			UI.Mount(layer, function()
				return UI.Button({
					Name = "B",
					Text = "Feed",
					Off = reason,
					Do = function()
						done += 1
					end,
				})
			end)
			c:Click(layer.B)
			expect(done).toBe(0)
			expect(c:HasText("Pular")).toBe(true)
			c:Advance(3)
			expect(c:HasText("Pular")).toBe(false)
			reason(false)
			c:Click(layer.B)
			expect(done).toBe(1)
		end)

		it("counts nothing while busy", function()
			local c, UI, Live, layer = boot()
			local waiting = Live.Value(true)
			local done = 0
			UI.Mount(layer, function()
				return UI.Button({
					Name = "B",
					Text = "Feed",
					Busy = waiting,
					Do = function()
						done += 1
					end,
				})
			end)
			c:Click(layer.B)
			expect(done).toBe(0)
			waiting(false)
			c:Click(layer.B)
			expect(done).toBe(1)
			expect(problems(c)).toEqual({})
		end)
	end)

	describe("Controls", function()
		it("write the Live value they are given", function()
			local c, UI, Live, layer = boot()
			local on, tab = Live.Value(false), Live.Value("a")
			UI.Mount(layer, function()
				return {
					UI.Toggle({ Name = "T", Value = on }),
					UI.Tabs({
						Name = "Tabs",
						Value = tab,
						Tabs = { { id = "a", text = "Feed" }, { id = "b", text = "Jump" } },
					}),
				}
			end)
			c:Click(layer.T)
			expect(on()).toBe(true)
			c:Click(named(layer, "Tab_b"))
			expect(tab()).toBe("b")
		end)

		it("fill a trick and only then let it be pressed", function()
			local c, UI, Live, layer = boot()
			local fill, done = Live.Value(0.5), 0
			UI.Mount(layer, function()
				return UI.Trick({
					Name = "Trick",
					Icon = "bolt",
					Fill = fill,
					Do = function()
						done += 1
					end,
				})
			end)
			c:Click(layer.Trick)
			expect(done).toBe(0)
			fill(1)
			c:Click(layer.Trick)
			expect(done).toBe(1)
		end)

		it("roll a number to its new value", function()
			local c, UI, Live, layer = boot()
			local value = Live.Value(950)
			UI.Mount(layer, function()
				return UI.Count({ Name = "N", Value = value })
			end)
			local function shown(): string
				local cells = {}
				for _, child in layer.N:GetChildren() do
					if child.Name == "Digit" and child.Visible then
						table.insert(cells, child)
					end
				end
				table.sort(cells, function(a, b)
					return a.LayoutOrder < b.LayoutOrder
				end)
				local text = ""
				for _, cell in cells do
					text ..= cell.Letter.Text
				end
				return text
			end
			expect(shown()).toBe("950")
			value(12400)
			c:Advance(0.3)
			expect(shown() ~= "950" and shown() ~= "12.4K").toBe(true)
			c:Advance(3)
			expect(shown()).toBe("12.4K")
			c.kernel.Prefs.Language("pt")
			c:Advance(0.1)
			expect(shown()).toBe("12,4K")
			value(3)
			c:Advance(3)
			expect(shown()).toBe("3")
		end)
	end)

	describe("Grid", function()
		it("keeps what stays, lands what is new, lets go what is gone", function()
			local c, UI, Live, layer = boot()
			local items = Live.Value({ "a", "b", "c" })
			local built = {}
			UI.Mount(layer, function()
				return UI.Grid({
					Name = "G",
					Items = items,
					Cell = Vector2.new(50, 50),
					Build = function(_, key)
						built[key] = (built[key] or 0) + 1
						return UI.Make("Frame", { Size = UDim2.fromScale(1, 1) })
					end,
				})
			end)
			c:Advance(1)
			local b = layer.G.b
			local home = b.Position
			items({ "b", "c", "d" })
			c:Advance(1.5)
			expect(layer.G:FindFirstChild("a")).toBeNil()
			expect(layer.G.b).toBe(b)
			expect(b.Position.X.Offset < home.X.Offset).toBe(true)
			expect(built).toEqual({ a = 1, b = 1, c = 1, d = 1 })
			items({ "b", "a" }) -- one that left comes back while others go
			items({ "b", "a", "d" })
			c:Advance(1.5)
			local cells = {}
			for _, child in layer.G:GetChildren() do
				if child.Visible then
					table.insert(cells, child.Name)
				end
			end
			table.sort(cells)
			expect(cells).toEqual({ "a", "b", "d" })
			expect(problems(c)).toEqual({})
		end)

		it(
			"has its last columns from the first frame, also inside something that is still growing",
			function()
				local c, UI, Live, layer = boot()
				local scale
				UI.Mount(layer, function()
					scale = UI.Make("UIScale", { Scale = 0.1 })
					return UI.Make("Frame", {
						Name = "Growing",
						Size = UDim2.fromOffset(400, 200),
						Children = {
							scale,
							UI.Grid({
								Name = "G",
								Items = Live.Value({ 1, 2, 3, 4, 5, 6 }),
								Cell = Vector2.new(90, 50),
								Gap = 10,
								Build = function() end,
							}),
						},
					})
				end)
				c:Advance(0.05)
				local grid = named(layer, "G")
				local small = grid["4"].Position
				expect(small.X.Offset).toBe(355)
				scale.Scale = 1
				c:Advance(0.05)
				expect(grid["4"].Position).toEqual(small)
				expect(grid["5"].Position.X.Offset).toBe(45)
				expect(problems(c)).toEqual({})
			end
		)
	end)

	describe("New things", function()
		it("make their button wobble once, without a dot", function()
			local c, UI, Live, layer = boot()
			local motion = c:require(c.core.UI.Motion)
			local new = Live.Value(false)
			UI.Mount(layer, function()
				return UI.Round({ Name = "Book", Icon = "book", Kind = "plain", New = new })
			end)
			c:Advance(1)
			local still = motion.count()
			new(true)
			c:Advance(0.05)
			expect(motion.count() > still).toBe(true)
			c:Advance(2)
			expect(motion.count()).toBe(still)
			expect(named(layer, "Badge")).toBeNil()
			expect(problems(c)).toEqual({})
		end)
	end)

	describe("Language", function()
		it("translates every text and lists what has no line", function()
			local c, UI, _, layer = boot()
			UI.Mount(layer, function()
				return { UI.Text({ Text = "Feed" }), UI.Text({ Text = { "Nobody translated %s", "this" } }) }
			end)
			expect(c:HasText("Feed")).toBe(true)
			c.kernel.Prefs.Language("es")
			expect(c:HasText("Alimentar")).toBe(true)
			expect(c:HasText("Nobody translated this")).toBe(true)
			expect(UI.Gaps()).toEqual({ "Nobody translated %s" })
		end)
	end)

	describe("Skins", function()
		it("change everything but the places", function()
			local c, UI, Live, layer = boot({ viewport = PHONE })
			local with: any = {}
			UI.Mount(layer, function()
				return busy(UI, Live, with)
			end)
			c:Advance(1.5)
			local function places()
				local list = {}
				for _, button in c:Buttons(layer) do
					local p, s = button.AbsolutePosition, button.AbsoluteSize
					list[button.Name] = string.format("%d %d %d %d", p.X // 4, p.Y // 4, s.X // 4, s.Y // 4)
				end
				list.Title = nil
				return list
			end
			c.kernel.Prefs.Motion(false)
			local first = places()
			for _, world in { "jelly", "clay", "plush", "foil", "painted", "fluff", "moon" } do
				UI.Skin(world)
				c:Advance(0.2)
				expect(places()).toEqual(first)
			end
			expect(problems(c)).toEqual({})
		end)

		it("work without pictures made on the device", function()
			local c, UI, Live, layer = boot()
			local core = c.kernel.Core
			expect(core.UI).toBe(UI)
			c.world.game:GetService("AssetService") -- the switch for them is the owner's
			local paint = c:require(c.core.UI.Paint)
			paint.On = false
			UI.Mount(layer, function()
				return busy(UI, Live, {})
			end)
			for _, world in { "toon", "painted", "film" } do
				UI.Skin(world)
				c:Advance(0.2)
			end
			expect(problems(c)).toEqual({})
		end)
	end)

	describe("A screen", function()
		it("grows out of the control that opened it, and goes back into it in half the time", function()
			local c, UI, Live = boot({ viewport = PHONE })
			local with: any = {}
			register(c, UI, Live, with)
			UI.Hud:Add({
				id = "team",
				slot = "left",
				build = function()
					return UI.Round({
						Name = "Opener",
						Icon = "friends",
						Do = function()
							c.kernel.Router:Open("Test.Busy")
						end,
					})
				end,
			})
			c:Advance(1)
			local opener = c:Descendants(c.playerGui)
			for _, d in opener do
				if d.Name == "Opener" then
					opener = d
				end
			end
			fire(opener, "MouseButton1Down")
			fire(opener, "MouseButton1Up")
			fire(opener, "Activated", nil, 1)
			local root = c.kernel.Router:Root("Test.Busy")
			local stand = root.Parent
			expect(stand.Position.X.Scale < 0.2).toBe(true)
			expect(stand.UIScale.Scale < 0.2).toBe(true)
			c:Advance(0.6)
			expect(math.abs(stand.Position.X.Scale - 0.5) < 0.01).toBe(true)
			expect(math.abs(stand.UIScale.Scale - 1) < 0.01).toBe(true)
			c:Click(named(root, "Close"))
			c:Advance(0.1)
			expect(root.Visible).toBe(true)
			c:Advance(0.2)
			expect(root.Visible).toBe(false)
			expect(problems(c)).toEqual({})
		end)

		it("fits a small phone: everything inside, big enough to touch and to read, in Portuguese", function()
			for _, options in
				{ { viewport = PHONE, localeId = "pt-br" }, { viewport = Vector2.new(1136, 640) } }
			do
				local c, UI, Live = boot(options)
				register(c, UI, Live, {})
				for _, world in { "toon", "plush", "painted", "film", "foil" } do
					UI.Skin(world)
					c:Open("Test.Busy")
					c:Advance(1)
					local root = c.kernel.Router:Root("Test.Busy")
					local content = named(root, "Content")
					local bounds = options.viewport
					for _, button in c:Buttons(root) do
						local size, at = button.AbsoluteSize, button.AbsolutePosition
						if button.Name ~= "Dim" then
							expect(size.X >= 44 and size.Y >= 44).toBe(true)
						end
						if not button:IsDescendantOf(content) then
							expect(at.X >= 0 and at.X + size.X <= bounds.X).toBe(true)
							expect(at.Y + 58 >= 0 and at.Y + 58 + size.Y <= bounds.Y).toBe(true)
						end
					end
					for _, label in c:Descendants(root) do
						if label:IsA("TextLabel") and label.Text ~= "" and c:IsShown(label) then
							expect({ label.Text, label.TextFits }).toEqual({ label.Text, true })
						end
					end
				end
			end
		end)

		it("leaves nothing behind after fifty times", function()
			local c, UI, Live, layer = boot({ viewport = PHONE })
			local motion = c:require(c.core.UI.Motion)
			local function once()
				local with: any = {}
				local stop = UI.Mount(layer, function()
					return busy(UI, Live, with)
				end)
				c:Advance(0.1)
				with.stars(1200)
				with.items({ { id = "pet3", kg = 5 }, { id = "new", kg = 7 } })
				with.value(0.9)
				c:Advance(0.1)
				stop()
				c:Advance(0.05)
				return with
			end
			once()
			UI.Skin("jelly")
			UI.Skin("toon")
			local instances, moving = #c.playerGui:GetDescendants(), motion.count()
			t.Collect()
			local memory = gcinfo()
			for _ = 1, 50 do
				once()
			end
			expect(#c.playerGui:GetDescendants()).toBe(instances)
			expect(motion.count()).toBe(moving)
			t.Collect()
			-- 50 screens of about 700 instances would be tens of megabytes if one thing held them.
			expect(gcinfo() - memory < 3000).toBe(true)
			expect(problems(c)).toEqual({})
		end)
	end)

	describe("Reduced motion", function()
		it("moves nothing: screens stand where they belong at once and fade in 0.12 seconds", function()
			local c, UI, Live = boot()
			c.kernel.Prefs.Motion(false)
			register(c, UI, Live, {})
			c:Open("Test.Busy")
			local root = c.kernel.Router:Root("Test.Busy")
			expect(root.Parent.UIScale.Scale).toBe(1)
			expect(root.Parent.Position).toBe(UDim2.fromScale(0.5, 0.5))
			local best = named(root, "Best")
			local at = named(best, "Plate").Size
			c:Advance(0.4)
			expect(named(best, "Plate").Size).toBe(at) -- it wants to be pressed, and stands still
			local dim = c.playerGui.Dim.Dim
			expect(math.abs(dim.BackgroundTransparency - 0.54) < 0.01).toBe(true)
			c:Close()
			c:Advance(0.15)
			expect(root.Visible).toBe(false)
			expect(dim.Visible).toBe(false)
		end)
	end)

	describe("A gamepad", function()
		it("starts on a control of the screen, shows where it is, and B goes back", function()
			local c, UI, Live = boot()
			register(c, UI, Live, {})
			c:UseGamepad(true)
			c:Open("Test.Busy")
			c:Advance(0.6)
			local root = c.kernel.Router:Root("Test.Busy")
			local selected = c:Selected()
			expect(selected ~= nil and selected:IsDescendantOf(root)).toBe(true)
			expect(c.playerGui.Top.Layer.Selection.Visible).toBe(true)
			c:Press("ButtonB")
			c:Advance(0.5)
			expect(c.kernel.Router:Current()).toBeNil()
			expect(c:Selected()).toBeNil()
			c:UseGamepad(false)
			expect(c.playerGui.Top.Layer.Selection.Visible).toBe(false)
		end)
	end)

	describe("Questions and news", function()
		it("Ask waits for the answer", function()
			local c, UI = boot({ viewport = PHONE, localeId = "es-es" })
			local answer: any = "none"
			local function ask()
				c.world:Run(function()
					answer = UI.Ask({
						Title = "Feed",
						Text = "Jump",
						Choices = { { id = "yes", text = "Yes" }, { id = "no", text = "No" } },
					})
				end)
				c:Advance(0.5)
			end
			ask()
			expect(answer).toBe("none")
			c:Click(c:Button("Sí"))
			expect(answer).toBe("yes")
			c:Advance(0.5)
			expect(c.playerGui.Top.Layer:FindFirstChild("Ask")).toBeNil()
			ask()
			c:UseGamepad(true)
			c:Press("ButtonB")
			expect(answer).toBeNil()
			expect(problems(c)).toEqual({})
		end)

		it("the server's notes become toasts, two at a time, and leave by themselves", function()
			local c, UI = boot()
			for index = 1, 3 do
				UI.Toast({ Text = "News " .. index })
			end
			c:Advance(0.5)
			expect(c:HasText("News 1") and c:HasText("News 2")).toBe(true)
			expect(c:HasText("News 3")).toBe(false)
			c:Advance(3.6)
			expect(c:HasText("News 1")).toBe(false)
			expect(c:HasText("News 3")).toBe(true)
			c:Advance(4)
			expect(c:HasText("News 3")).toBe(false)
			c.server.kernel.Net:Fire(
				c.player,
				"Kernel.Notify",
				{ text = "Hello from the server", kind = "info" }
			)
			c:Advance(0.5)
			expect(c:HasText("Hello from the server")).toBe(true)
		end)
	end)

	describe("Hud", function()
		local function add(UI, id, slot, modes, size, order)
			UI.Hud:Add({
				id = id,
				slot = slot,
				modes = modes,
				order = order,
				build = function()
					return UI.Round({ Name = id, Icon = "star", Size = size })
				end,
			})
		end

		it("shows what belongs to the mode, thumbs in the corner, none over another", function()
			local c, UI = boot({ viewport = PHONE })
			add(UI, "jump", "bottomRight", { "ranch" }, 96, 1)
			add(UI, "feed", "bottomRight", { "ranch" }, 76, 2)
			for index = 1, 4 do
				add(UI, "side" .. index, "left", { "ranch" }, 48, index)
			end
			for index = 1, 3 do
				add(UI, "trick" .. index, "bottomRight", { "flight" }, 76, index)
			end
			local function shown()
				local list = {}
				for _, button in c:Buttons(c.playerGui.Hud) do
					table.insert(list, button)
				end
				for i, a in list do
					local ap, as = a.AbsolutePosition, a.AbsoluteSize
					expect(ap.X >= 0 and ap.X + as.X <= PHONE.X and ap.Y + 58 + as.Y <= PHONE.Y).toBe(true)
					for j = i + 1, #list do
						local bp, bs = list[j].AbsolutePosition, list[j].AbsoluteSize
						local apart = ap.X + as.X <= bp.X
							or bp.X + bs.X <= ap.X
							or ap.Y + as.Y <= bp.Y
							or bp.Y + bs.Y <= ap.Y
						expect({ a.Name, list[j].Name, apart }).toEqual({ a.Name, list[j].Name, true })
					end
				end
				return #list
			end
			c:Advance(2)
			expect(shown()).toBe(6)
			expect(UI.Hud:Find("jump").AbsolutePosition.X > PHONE.X / 2).toBe(true)
			UI.Hud:Mode("flight")
			c:Advance(2)
			expect(shown()).toBe(3)
			UI.Hud:Mode("off")
			c:Advance(2)
			expect(shown()).toBe(0)
			UI.Hud:Mode("ranch")
			c.kernel.Prefs.LeftHanded(true)
			c:Advance(2)
			expect(shown()).toBe(6)
			expect(UI.Hud:Find("jump").AbsolutePosition.X < PHONE.X / 2).toBe(true)
			expect(UI.Hud:Find("side1").AbsolutePosition.X > PHONE.X / 2).toBe(true)
			expect(problems(c)).toEqual({})
		end)

		it("the column at the side goes round the thumb, and what is not seen takes no room", function()
			local c, UI, Live = boot({ viewport = PHONE })
			add(UI, "jump", "bottomRight", { "ranch" }, 96, 1)
			add(UI, "feed", "bottomRight", { "ranch" }, 76, 2)
			add(UI, "band", "topRight", { "ranch" }, 48, 8)
			local seen = {}
			for index = 1, 5 do
				seen[index] = Live.Value(index == 5)
				UI.Hud:Add({
					id = "side" .. index,
					slot = "right",
					order = index,
					build = function()
						return UI.Round({
							Name = "side" .. index,
							Icon = "star",
							Size = 60,
							Text = "Name",
							Named = true,
							Visible = seen[index],
						})
					end,
				})
			end
			-- With the name that hangs 14 under a button, nothing of the column touches anything.
			local function check(count: number)
				c:Advance(2)
				local list = c:Buttons(c.playerGui.Hud)
				expect(#list).toBe(count)
				for i, a in list do
					for j, b in list do
						local low = if string.sub(a.Name, 1, 4) == "side" and #b.Name == 4 then 14 else 0
						local ap, as, bp, bs =
							a.AbsolutePosition, a.AbsoluteSize, b.AbsolutePosition, b.AbsoluteSize
						local apart = ap.X + as.X <= bp.X
							or bp.X + bs.X <= ap.X
							or ap.Y + as.Y + low <= bp.Y
							or bp.Y + bs.Y <= ap.Y
						expect({ a.Name, b.Name, i == j or apart }).toEqual({ a.Name, b.Name, true })
					end
				end
			end
			check(4)
			local alone = UI.Hud:Find("side5").AbsolutePosition
			expect(alone.Y < 80).toBe(true) -- the four hidden ones above it keep no place
			for index = 1, 4 do
				seen[index](true)
			end
			check(8)
			c.kernel.Prefs.LeftHanded(true)
			check(8)
			expect(problems(c)).toEqual({})
		end)

		it("shows nothing but what somebody asks for, until it is given back", function()
			local c, UI = boot({ viewport = PHONE })
			add(UI, "jump", "bottomRight", { "ranch" }, 96, 1)
			add(UI, "side", "left", { "ranch" }, 48, 1)
			UI.Hud:Only("first", { "jump" })
			add(UI, "late", "left", { "ranch" }, 48, 2)
			c:Advance(2)
			expect(#c:Buttons(c.playerGui.Hud)).toBe(1)
			UI.Hud:Mode("flight")
			c:Advance(2)
			expect(#c:Buttons(c.playerGui.Hud)).toBe(0)
			UI.Hud:Mode("ranch")
			UI.Hud:Only("first", nil)
			c:Advance(2)
			expect(#c:Buttons(c.playerGui.Hud)).toBe(3)
			expect(problems(c)).toEqual({})
		end)

		it("takes a control away again", function()
			local c, UI = boot()
			local remove = UI.Hud:Add({
				id = "x",
				slot = "top",
				build = function()
					return UI.Text({ Text = "Feed", Size = UDim2.fromOffset(80, 30) })
				end,
			})
			c:Advance(1)
			expect(c:HasText("Feed")).toBe(true)
			remove()
			expect(c:HasText("Feed")).toBe(false)
			expect(UI.Hud:Find("x")).toBeNil()
		end)
	end)

	describe("Beside the world", function()
		it("a bubble hangs on a part and ends with its mount; a card stays on the screen", function()
			local c, UI = boot({ viewport = PHONE })
			local part = c.Instance.new("Part")
			part.Position = t.Roblox.Vector3.new(500, 0, 0)
			part.Parent = c.world.workspace
			local card
			local stop = UI.Mount(nil, function()
				UI.Bubble({ At = part, Up = 2, Children = UI.Icon("feed") })
				card = UI.Card({ Size = UDim2.fromOffset(200, 150), Children = {} })
				card.Parent = c.kernel.Router.Layer
				UI.Beside(card, { At = part })
				return nil
			end)
			c:Advance(0.5)
			expect(c.playerGui.Bubbles.Bubble.Adornee).toBe(part)
			local at = card.AbsolutePosition
			expect(at.X >= 0 and at.X + 200 <= 568 and at.Y + 58 >= 0 and at.Y + 58 + 150 <= 320).toBe(true)
			stop()
			expect(#c.playerGui.Bubbles:GetChildren()).toBe(0)
			expect(Enum ~= nil).toBe(true)
			expect(problems(c)).toEqual({})
		end)
	end)
end
