-- The screen of the climb: height, chain, three tricks that fill, stars. One picture a world, at another moment.
--   python tools/shot.py ui_flight --size 568x320       python tools/shot.py ui_flight --size 1136x640
return function(s)
	local Live = s.Packages.Live
	local UI = s.Core.UI
	local worlds = s.Content.Worlds
	local height, from, to = Live.Value(64), Live.Value(0), Live.Value(100)
	local chain, stars = Live.Value(3), Live.Value(42)
	local fills = { Live.Value(0.35), Live.Value(1), Live.Value(0.8) }
	local back
	UI.Mount(s.gui, function()
		back = UI.Make("ScreenGui", {
			DisplayOrder = 1,
			IgnoreGuiInset = true,
			Children = {
				UI.Make("Frame", {
					Size = UDim2.fromScale(1, 1),
					Children = {
						UI.Make("UIGradient", {
							Rotation = 90,
							Color = function()
								local sky = worlds.ById[UI.Skin()].sky
								return ColorSequence.new(sky.top, sky.horizon)
							end,
						}),
					},
				}),
			},
		})
		return back
	end)
	UI.Hud:Mode("flight")
	UI.Mount(nil, function()
		local flight = { "flight" }
		UI.Hud:Add({
			id = "height",
			slot = "top",
			modes = flight,
			build = function()
				return UI.Hud.Height({ Metres = height, From = from, To = to })
			end,
		})
		UI.Hud:Add({
			id = "caught",
			slot = "left",
			modes = flight,
			build = function()
				return UI.Stars({ Value = stars, Width = 112 })
			end,
		})
		UI.Hud:Add({
			id = "chain",
			slot = "topRight",
			modes = flight,
			build = function()
				return UI.Hud.Chain({ Value = chain })
			end,
		})
		for index, icon in { "bolt", "snow", "flame" } do
			UI.Hud:Add({
				id = "trick" .. index,
				slot = "bottomRight",
				order = index,
				modes = flight,
				build = function()
					return UI.Trick({ Icon = icon, Fill = fills[index], Phase = index * 0.2 })
				end,
			})
		end
		return nil
	end)
	local moments = {
		{ "toon", 0.64, 3, 0.35, 42 },
		{ "jelly", 0.8, 6, 0.6, 210 },
		{ "clay", 0.33, 7, 0.75, 480 },
		{ "foil", 0.93, 12, 1, 2150 },
		{ "film", 0.12, 1, 0.1, 9400 },
		{ "moon", 0.7, 10, 0.9, 31000 },
	}
	for _, m in moments do
		local place = worlds.ById[m[1]]
		UI.Skin(m[1])
		from(place.floor)
		local above = nil
		for _, row in worlds.List do
			if row.floor > place.floor and (above == nil or row.floor < above) then
				above = row.floor
			end
		end
		to(above or place.floor * 1.5)
		height(from() + (to() - from()) * m[2])
		chain(m[3])
		fills[1](m[4])
		stars(m[5])
		s:Step(2.2)
		s:Shot(m[1])
	end
end
