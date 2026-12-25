--[[
	Every picture that acts and every new drawing, at the size of a button on a phone and large. Several moments of the same second.
	    python labs/hud/dry.py acts --size 1100x450 --scale 2 --strip 4
]]
return function(s)
	s:Play({ systems = {}, clients = { "hud" } }, function(c, _h, _player)
		local Kit = c.kernel:Get("Hud").Kit
		local Make, Acts = s.Core.UI.Make, c:require(c.systems.Hud.Kit.Acts)
		Kit.Loom.Share = 50
		s.Core.UI.Mount(s.gui, function()
			local children: { any } = {
				Make(
					"Frame",
					{ Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(116, 196, 108) }
				),
			}
			local n = 0
			local function put(name: string)
				local x, y = (n % 9) * 120, (n // 9) * 84
				n += 1
				for _, one in { { 26, 44 }, { 82, 72 } } do
					table.insert(
						children,
						Kit.Button({
							Icon = name,
							Tone = if n % 2 == 0 then "main" else "soft",
							Size = one[2],
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromOffset(x + one[1], y + 44),
						})
					)
				end
			end
			local names: { string } = {}
			for _, list in { Acts.Scenes, Acts.Plain } do
				local own = {}
				for name in list do
					table.insert(own, name)
				end
				table.sort(own)
				table.move(own, 1, #own, #names + 1, names)
			end
			for _, name in names do
				put(name)
			end
			local function at(gui: any, x: number, y: number)
				gui.AnchorPoint, gui.Position = Vector2.new(0.5, 0.5), UDim2.fromOffset(x, y)
				table.insert(children, gui)
			end
			local GOLD = Color3.fromRGB(255, 200, 60)
			for i, how in { "now", "can", "no", "chalk" } do
				local x = i * 82 - 40
				at(
					Kit.Size({
						Line = "cometkit",
						Form = i,
						Size = ({ 34, 46, 58, 70 })[i],
						State = how,
						Loop = GOLD,
					}),
					x,
					320
				)
				at(
					Kit.Size({ Line = "bubblin", Form = 5 - i, Size = 64, State = how, Loop = GOLD }),
					x + 340,
					320
				)
			end
			for i, big in { 25, 60 } do
				at(Kit.Heart({ Size = big }), 700 + i * 60, 290)
				at(Kit.Heart({ Size = big, Dark = true }), 700 + i * 60, 345)
				for n, how in { "free", "empty", "dark", "sewn" } do
					at(Kit.Jar({ Size = ({ 14, 44 })[i], State = how }), 850 + n * 50, 270 + i * 30)
				end
			end
			for i, stuff in { "plush", "paint", "clay", "moon" } do
				at(
					c.kernel:Get("Hud"):TrickCard({
						Stuff = stuff,
						Known = true,
						Wide = 180,
						High = 72,
						Line = "bubblin",
						Mine = "cometkit",
					}),
					i * 200,
					408
				)
			end
			return Make(
				"ScreenGui",
				{ DisplayOrder = 50, ScreenInsets = Enum.ScreenInsets.None, Children = children }
			)
		end)
		for _ = 1, 40 do
			s:Step(1 / 60)
		end
		for shot = 1, 4 do
			s:Step(0.37)
			s:Shot("moment " .. shot)
		end
	end)
end
