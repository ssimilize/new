-- One look on the glass: the words and the questions of all systems come out sewn, and nobody of the open world builds with
-- the kit of the old game any more.
local fs = require("@lune/fs")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local V2 = t.Roblox.Vector2

	local function boot(viewport, touch, locale)
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(
			h,
			h:Join(),
			{ clients = { "hud" }, viewport = viewport or V2.new(568, 320), touch = touch, localeId = locale }
		)
		c:Advance(1)
		return c, c.kernel:Get("Hud"), h
	end
	local function find(root, name)
		return root:FindFirstChild(name, true)
	end
	local function top(c)
		return c.playerGui.Top.Layer
	end

	-- Asks as a system does, in a thread of its own. -> { id, done }
	local function ask(c, q)
		local got = { done = false }
		c.world:Run(function()
			got.id = c.kernel.Core.UI.Ask(q)
			got.done = true
		end)
		c:Advance(1)
		return got
	end
	local GATE = {
		Title = "Who may come in?",
		Icon = "friends",
		Choices = {
			{ id = "none", text = "Nobody", icon = "lock" },
			{ id = "friends", text = "Friends", icon = "heart" },
			{ id = "all", text = "Everybody", icon = "home", kind = "main" },
		},
	}

	describe("One look", function()
		it("sews the words that go through the old kit, also those of the server, and over a page", function()
			local c, Hud = boot()
			local UI = c.kernel.Core.UI
			c.world:Run(function()
				UI.Toast({ Text = { "From %s", "Mia" }, Icon = "no such picture", Kind = "good", Seconds = 1 })
				UI.Toast({ Text = { "From %s", "Mia" } }) -- said already
			end)
			c:Advance(0.5)
			expect(find(find(c.playerGui.Hud.Layer, "Toast"), "Letters").Text).toBe("From Mia")
			expect(find(top(c), "Toast")).toBeNil()
			c:Advance(1.5)
			expect(find(c.playerGui, "Toast")).toBeNil()
			c.kernel.Router:Open("Hud.Settings")
			c:Advance(0.6)
			c.world:Run(function()
				UI.Toast("One moment!")
			end)
			c:Advance(1)
			local toast = find(top(c), "Toast")
			expect(find(toast, "Letters").Text).toBe("One moment!")
			expect(toast.AbsolutePosition.Y >= top(c).AbsolutePosition.Y).toBe(true)
			expect(c:Problems()).toEqual({})
			local _ = Hud
		end)

		it(
			"asks on a sewn page that is as large as it has to be, and no word is broken in three languages",
			function()
				for _, locale in { "en-us", "es-es", "pt-br" } do
					local c = boot(nil, true, locale)
					local got = ask(c, GATE)
					local page = find(top(c), "Ask")
					expect(find(page, "Cloth") ~= nil).toBe(true)
					expect(page.AbsoluteSize.Y < 180).toBe(true) -- no empty half
					local last = -1
					for _, one in GATE.Choices do
						local button = find(page, "Choice_" .. one.id)
						local word = find(button, "Letters")
						expect(word.TextWrapped).toBe(false)
						expect(word.AbsoluteSize.X <= button.AbsoluteSize.X - 24).toBe(true)
						expect(button.AbsoluteSize.Y >= 44).toBe(true)
						expect(button.AbsolutePosition.X > last).toBe(true)
						last = button.AbsolutePosition.X + button.AbsoluteSize.X
					end
					expect(last <= page.AbsolutePosition.X + page.AbsoluteSize.X).toBe(true)
					c:Click(find(page, "Choice_friends"))
					c:Advance(0.5)
					expect(got).toEqual({ done = true, id = "friends" })
					expect(find(top(c), "Ask")).toBeNil()
					expect(c:Problems()).toEqual({})
				end
			end
		)

		it("puts four long answers with words and a strip of faces on the glass of a phone", function()
			local c = boot(nil, true)
			local strip = c.Instance.new("Frame")
			strip.Name, strip.Position = "Friends", t.Roblox.UDim2.fromOffset(30, 74)
			strip.Size = t.Roblox.UDim2.new(1, -60, 0, 54)
			ask(c, {
				Title = "Build here together?",
				Text = "You both can move, shrink and pocket what stands here. At the gate you can change your mind.",
				Choices = {
					{ id = 1, text = "Together", icon = "friends" },
					{ id = 2, text = "To the gate", icon = "flag" },
					{ id = 3, text = "Not now", icon = "moon" },
					{ id = 4, text = "Ask me tomorrow", icon = "clock" },
				},
				Children = strip,
			})
			local page = find(top(c), "Ask")
			local from = page.AbsolutePosition.Y - top(c).AbsolutePosition.Y
			expect(from >= 0 and from + page.AbsoluteSize.Y <= 320).toBe(true)
			local under = strip.AbsolutePosition.Y + strip.AbsoluteSize.Y
			for n = 1, 4 do
				local button = find(page, "Choice_" .. n)
				expect(button.AbsolutePosition.Y >= under - 1).toBe(true)
				expect(button.AbsolutePosition.X >= page.AbsolutePosition.X).toBe(true)
				expect(
					button.AbsolutePosition.Y + button.AbsoluteSize.Y
						<= page.AbsolutePosition.Y + page.AbsoluteSize.Y
				).toBe(true)
			end
			expect(c:Problems()).toEqual({})
		end)

		it("is closed by the ribbon, the veil, B and a fight; the next question waits its turn", function()
			local c, Hud = boot()
			local ways = {
				function()
					c:Click(find(find(top(c), "Ask"), "Close"))
				end,
				function()
					c:Click(find(top(c), "Veil"))
				end,
				function()
					c:UseGamepad(true)
					c:Press("ButtonB")
				end,
				function()
					Hud:Quiet("fight", true)
				end,
			}
			for _, close in ways do
				local got = ask(c, GATE)
				local second = ask(c, { Title = "Tonight, here, together?" })
				expect(find(find(top(c), "Ask"), "Title").Text).toBe("Who may come in?")
				close()
				c:Advance(0.8)
				expect(got.done).toBe(true)
				expect(got.id).toBeNil()
				expect(second.done).toBe(false)
				expect(find(find(top(c), "Ask"), "Title").Text).toBe("Tonight, here, together?")
				c:Click(find(top(c), "Choice_true"))
				c:Advance(0.8)
				expect(second.id).toBe(true)
				expect(find(top(c), "Ask")).toBeNil()
			end
			expect(c:Problems()).toEqual({})
		end)

		it("gives a pad the answer that holds now", function()
			local c = boot()
			c:UseGamepad(true)
			local got = ask(c, GATE)
			expect(c:Selected().Name).toBe("Choice_all")
			c:Press("ButtonA")
			c:Advance(0.6)
			expect(got.id).toBe("all")
			expect(c:Problems()).toEqual({})
		end)

		it("has a card that takes the place of the old one in a row", function()
			local c, Hud = boot(nil, true)
			local taps, size = 0, t.Roblox.UDim2.fromOffset(66, 66)
			Hud:Put("tray", function()
				return c.kernel.Core.UI.Row({
					Gap = 8,
					Children = {
						Hud.Kit.Card({
							Name = "Post_a",
							Size = size,
							LayoutOrder = 1,
							Do = function()
								taps += 1
							end,
							Children = { c.kernel.Core.UI.Make("Frame", { Name = "Picture" }) },
						}),
						Hud.Kit.Card({
							Name = "Post_b",
							Size = size,
							LayoutOrder = 2,
							Kind = "main",
							Badge = "3",
						}),
					},
				})
			end)
			c:Advance(1)
			local a, b = find(c.playerGui.Hud.Layer, "Post_a"), find(c.playerGui.Hud.Layer, "Post_b")
			expect(find(a, "Picture") ~= nil).toBe(true)
			expect(find(b, "Letters").Text).toBe("3")
			expect(b.AbsolutePosition.X - a.AbsolutePosition.X >= 66).toBe(true)
			c:Click(a)
			c:Advance(0.5)
			expect(taps).toBe(1)
			expect(c:Problems()).toEqual({})
		end)

		it("shows a page on paper at once, also before its cloth is painted", function()
			local c, _, _ = boot()
			local Kit = c.kernel:Get("Hud").Kit
			Kit.Loom.On = true
			Kit.Loom.step = function() end -- nobody paints
			c.kernel.Router:Open("Hud.Settings")
			c:Advance(0.5)
			local page = find(c.playerGui.Screens, "Page")
			expect(page.BackgroundTransparency < 0.2).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("keeps the letter of the prompt off the numbers of the sizes", function()
			local c, Hud = boot(V2.new(844, 390), false)
			Hud:Put("ladder", function()
				return c.kernel.Core.UI.Make(
					"Frame",
					{ Name = "Sizes", Size = t.Roblox.UDim2.fromOffset(150, 170) }
				)
			end)
			local camera = c.world.workspace.CurrentCamera
			camera.CFrame = t.Roblox.CFrame.new(0, 9, 26) * t.Roblox.CFrame.Angles(-0.12, 0, 0)
			local pushed = 0
			c.localPlayer.Character:FindFirstChild("HumanoidRootPart").CFrame = t.Roblox.CFrame.new(0, 0, 8)
			for x = 2, 26, 3 do
				local off =
					Hud:Offer("bowl", { icon = "bowl", x = x, y = 0, z = 0, reach = 60, fn = function() end })
				c:Advance(1)
				local prompt, ladder =
					find(c.playerGui.Hud.Layer, "Prompt"), find(c.playerGui.Hud.Layer, "Sizes")
				local key = find(prompt, "Key")
				local right = key.AbsolutePosition.X + key.AbsoluteSize.X
				local beside = right <= ladder.AbsolutePosition.X - 20
				local above = key.AbsolutePosition.Y + key.AbsoluteSize.Y <= ladder.AbsolutePosition.Y + 12
				expect(beside or above).toBe(true)
				pushed += if beside and right > ladder.AbsolutePosition.X - 60 then 1 else 0
				off()
			end
			expect(pushed > 0).toBe(true) -- the case has met the ladder at all
			expect(c:Problems()).toEqual({})
		end)
	end)

	-- Who still builds with the old kit: the number of places in a file may fall, never rise. Most stand behind "if not Kit"
	-- for a game without this hud. Everything else: Kit.Button, Kit.Card, Kit.Pick, Kit.Page (README.md).
	local LEFT = {
		["folk/src/client/World/Beside.luau"] = 1,
		["folk/src/client/World/Blanket.luau"] = 2,
		["home/src/client/Bar.luau"] = 2,
		["home/src/client/init.luau"] = 1,
		["home/src/client/World/Box.luau"] = 1, -- the only one on the glass: UI.Card becomes Kit.Card
	}
	local OLD =
		{ "Button", "Round", "Card", "Panel", "Tabs", "Toggle", "Slider", "Badge", "Ring", "Trick", "Thumb" }

	it("finds nobody in the open world who builds with the old kit", function()
		local list = string.match(fs.readFile("content/Release.luau"), "\n\twild = {(.-)\n\t}")
		assert(list, "content/Release.luau has no list of the open world")
		local more = {}
		local function look(folder: string, short: string)
			for _, name in if fs.isDir(folder) then fs.readDir(folder) else {} do
				local path = folder .. "/" .. name
				if fs.isDir(path) then
					look(path, short .. "/" .. name)
				elseif string.match(name, "%.luau$") then
					local text, n = fs.readFile(path), 0
					for _, part in OLD do
						local _, count = string.gsub(text, "UI%." .. part .. "%f[%W]", "")
						n += count
					end
					if n > (LEFT[short .. "/" .. name] or 0) then
						table.insert(more, `{short}/{name}: {n}`)
					end
				end
			end
		end
		local seen = 0
		for name in string.gmatch(list, '"(%w+)"') do
			local id = string.lower(string.gsub(name, "(%l)(%u)", "%1_%2"))
			seen += 1
			look("systems/" .. id .. "/src/client", id .. "/src/client")
		end
		expect(seen > 30).toBe(true)
		expect(more).toEqual({})
	end)
end
