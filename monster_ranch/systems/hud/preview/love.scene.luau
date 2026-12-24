-- A wild fight: the heart on one silhouette, its flight, the new one; and a friend that was set down.
return function(s)
	for _, skin in { "toon", "jelly" } do
		s:Play({ systems = {}, clients = { "hud" } }, function(c)
			local Hud = c.kernel:Get("Hud")
			local Kit, Live = Hud.Kit, s.Packages.Live
			Kit.Loom.Share = 5
			s.Core.UI.Skin(skin)
			local size = Live.Value(1)
			Hud:Put("ladder", function(info)
				return Kit.Ladder({
					Line = "cometkit",
					Size = size,
					Free = 2,
					Centre = info.centre,
					Tap = size,
				})
			end)
			Hud:Put("team", function()
				return Kit.Team({
					Rows = function()
						return {
							{ id = "a", line = "cometkit", size = 1 },
							{ id = "b", line = "bubblin", size = 1, away = true },
							{ id = "c", line = "dawnling", size = 0 },
						}
					end,
				})
			end)
			local function go(seconds)
				for _ = 1, math.floor(seconds * 60 + 0.5) do
					s:Step(1 / 60)
				end
			end
			Hud:Heart(0)
			go(2.1)
			s:Shot(skin .. " kitten, please")
			local left, got = 3, 0
			local foe = {
				Left = function()
					return left
				end,
				Got = function()
					return got
				end,
				Over = function()
					return Vector2.new(300, 90)
				end,
			}
			Hud:Heart(2, foe)
			go(1)
			s:Shot(skin .. " house, please: three to win")
			local function hit(done)
				left, got = left - 1, got + 1
				Hud:Love(function()
					return Vector2.new(300, 150)
				end, done)
			end
			hit()
			go(0.3)
			s:Shot(skin .. " it flies")
			go(1.2)
			s:Shot(skin .. " one is in")
			left -= 1
			go(0.8)
			s:Shot(skin .. " a wish is gone")
			hit(function()
				Hud:Heart(nil)
			end)
			go(1.5)
			s:Shot(skin .. " all that could be")
		end)
	end
end
