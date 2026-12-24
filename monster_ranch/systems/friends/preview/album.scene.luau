-- Album and book on a phone.  python tools/shot.py friends/album --strip 2 --size 568x320
return function(s)
	s:Play(
		{ systems = { "big", "land", "friends", "mount", "wild" }, clients = { "big", "hud", "friends" } },
		function(c, _h, p)
			local Friends = s.h:System("Friends")
			local Memories = s.game:GetService("ReplicatedStorage").Content.Memories
			s.Core.UI.Mount(s.gui, function()
				return s.Core.UI.Make("ScreenGui", {
					DisplayOrder = -5,
					ScreenInsets = Enum.ScreenInsets.None,
					Children = {
						s.Core.UI.Make("Frame", {
							Size = UDim2.fromScale(1, 1),
							BackgroundColor3 = Color3.fromRGB(116, 196, 108),
						}),
					},
				})
			end)
			c.kernel:Get("Hud").Kit.Loom.Share = 5
			local id = Friends:Join(p, { line = "mochibun", stuff = "ink", way = "giveBack", start = 1 })
			Friends:Join(p, { line = "inklet", stuff = "jelly", way = "giveBack", start = 0 })
			Friends:Join(p, { line = "cometkit", stuff = "foil", way = "giveBack", start = 0 })
			for i, row in require(Memories).List do
				if i % 3 == 1 and i < 34 then
					Friends:Remember(p, row.id, id)
				end
			end
			Friends:Trust(p, "gulperling", 1)
			for i, coat in require(s.game:GetService("ReplicatedStorage").Content.Coats).List do
				Friends:Page(p, "staticat", "jelly", coat.id) -- a full one, a half one, one with a single coat
				if i % 2 == 0 then
					Friends:Page(p, "budling", "ink", coat.id)
				end
			end
			Friends:Page(p, "inklet", "moon", "golden")
			s:Step(1)
			c.kernel.Router:Open("Friends.Album", { id = id })
			s:Step(4)
			s:Shot("album")
			local page = s.gui:FindFirstChild("Album", true)
			local hanger = page and page:FindFirstChild("Hanger", true)
			for _, coat in { "golden", "frost", "aurora" } do
				Friends:Own(p, "coat", coat)
			end
			s.h:Call(p, "Friends.Dress", { id = id, coat = "golden" })
			if hanger then
				c:Click(hanger)
			end
			s:Step(3)
			s:Shot("hanger")
			c.kernel.Router:Open("Friends.Album", { id = "m4" })
			s:Step(3)
			s:Shot("young")
			c.kernel.Router:Open("Friends.Book", { land = "toon" })
			s:Step(4)
			s:Shot("book")
			c.kernel.Router:Open("Friends.Book", { land = "tricks" })
			s:Step(3)
			s:Shot("tricks")
			c.kernel.Router:Open("Friends.Book", { land = "moon" })
			s:Step(3)
			s:Shot("moon")
		end
	)
end
