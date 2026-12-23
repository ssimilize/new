-- One busy screen: tabs, a grid of pets, a bar, the main action; opened from its round button by the Router.
--   python tools/shot.py ui_panel --size 568x320        python tools/shot.py ui_panel --size 1136x640
return function(s)
	local Live = s.Packages.Live
	local UI = s.Core.UI
	local lines = { "staticat", "budling", "inklet" }
	local ok, content = pcall(function()
		return s.Content.Lines
	end)
	if ok and content.List then
		lines = {}
		for _, row in content.List do
			table.insert(lines, row.id)
		end
	end
	s:Camera(CFrame.lookAt(Vector3.new(0, 8, 24), Vector3.new(0, 6, 0)), 60)
	local ground = s.c.Instance.new("Part")
	ground.Size, ground.Position, ground.Anchored = Vector3.new(300, 2, 300), Vector3.new(0, -1, 0), true
	ground.Color = Color3.fromRGB(116, 219, 76)
	ground.Parent = s.workspace

	local pets = {}
	for index = 1, 14 do
		pets[index] =
			{ id = index, line = lines[(index * 5) % #lines + 1], kg = math.floor(20 * 1.9 ^ index) }
	end
	local items, tab, chosen = Live.Value(pets), Live.Value("crew"), Live.Value(3)
	local Text = s.Packages.Text
	UI.AddWords({
		es = { ["Team"] = "Equipo", ["Eggs"] = "Huevos", ["Bag"] = "Mochila", ["Best"] = "Los más pesados" },
		pt = { ["Team"] = "Equipe", ["Eggs"] = "Ovos", ["Bag"] = "Mochila", ["Best"] = "Os mais pesados" },
	})
	local root
	UI.Mount(nil, function()
		root = UI.Panel({
			Title = "Team",
			Icon = "friends",
			Tabs = {
				{ id = "crew", icon = "paw", text = "Team" },
				{ id = "eggs", icon = "egg", text = "Eggs", badge = true },
				{ id = "bag", icon = "bag", text = "Bag" },
			},
			Tab = tab,
			Main = { UI.Button({ Text = "Best", Icon = "crown", Kind = "main", Wants = true, Width = 150 }) },
			Note = UI.Bar({
				Value = 0.62,
				Ghost = 0.8,
				Icon = "flag",
				Text = "340 m",
				Raw = true,
				Kind = "good",
			}),
			Children = {
				UI.Grid({
					Items = items,
					Key = function(pet)
						return pet.id
					end,
					Cell = Vector2.new(84, 90),
					Build = function(pet, key)
						return UI.Portrait({
							Pet = function()
								return { line = pet().line, form = key % 3 + 1 }
							end,
							Kind = function()
								return if chosen() == key then "main" else "card"
							end,
							Text = function()
								return Text.weight(pet().kg)
							end,
							Raw = true,
							LayoutOrder = key,
							Do = function()
								chosen(key)
							end,
						})
					end,
				}),
			},
		})
		return nil
	end)
	s.kernel.Router:Register("Scene.Team", function()
		return {
			Build = function()
				return { Root = root }
			end,
		}
	end, nil)
	UI.Mount(nil, function()
		UI.Hud:Add({
			id = "team",
			slot = "left",
			build = function()
				return UI.Round({
					Icon = "friends",
					Name = "Opener",
					Do = function()
						s.kernel.Router:Open("Scene.Team")
					end,
				})
			end,
		})
		return nil
	end)
	s:Step(1)
	local opener = UI.Hud:Find("team")
	s.c:Click(opener)
	for index, wait in { 0.02, 0.06, 0.06, 0.1, 0.16 } do
		s:Step(wait)
		if index < 5 then
			s:Shot("opening " .. index)
		end
	end
	s:Step(1.5)
	s:Shot("open")
	for _, language in { "pt", "es" } do
		s.kernel.Prefs.Language(language)
		s:Step(0.6)
		s:Shot(language)
	end
	s.kernel.Prefs.Language("en")
	for _, id in { "clay", "foil", "film", "fluff", "painted" } do
		UI.Skin(id)
		s:Step(0.8)
		s:Shot(id)
	end
end
