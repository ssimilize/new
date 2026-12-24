--[[
	The screen while playing, twice each: over black and over white. labs/hud/over.py lays it over pictures of the world.
	    python labs/hud/over.py 568x320 1280x720 1024x768
]]
return function(s)
	s:Play({ systems = {}, clients = { "hud" } }, function(c, _h, _player)
		local Hud = c.kernel:Get("Hud")
		local Kit = Hud.Kit
		local UI = s.Core.UI
		local Live = s.Packages.Live
		Kit.Loom.Share = 5
		local back
		UI.Mount(s.gui, function()
			return UI.Make("ScreenGui", {
				DisplayOrder = 4,
				ScreenInsets = Enum.ScreenInsets.None,
				Children = {
					UI.Make("Frame", {
						Size = UDim2.fromScale(1, 1),
						Ref = function(frame)
							back = frame
						end,
					}),
				},
			})
		end)
		local size, free, cap, line = Live.Value(1), Live.Value(4), Live.Value(2), Live.Value("cometkit")
		Hud:Put("ladder", function(info)
			return Kit.Ladder({
				Line = line,
				Size = size,
				Free = free,
				Cap = cap,
				Centre = info.centre,
				Mirror = info.mirror,
				Tap = size,
			})
		end)
		Hud:Put("power", function()
			return Kit.Button({ Icon = "bolt", Tone = "main", Size = 54, Do = function() end })
		end)
		Hud:Put("team", function()
			return Kit.Team({
				Rows = function()
					return {
						{ id = "a", line = line(), size = size() },
						{ id = "b", line = "bubblin", size = 1 },
						{ id = "c", line = "dawnling", size = 0 },
					}
				end,
			})
		end)
		local here = Vector3.new(0, 0, 0)
		s:Camera(CFrame.lookAt(Vector3.new(0, 14, 30), Vector3.new(0, 6, 0)), 60)
		Hud:Offer("egg", {
			icon = "egg",
			at = function()
				return here + Vector3.new(-7, 0, 3)
			end,
			reach = 60,
			fn = function() end,
		})
		Hud:Mark("far", { icon = "heart", x = 13, z = -40 })
		Hud:Mark("behind", { icon = "star", x = -190, z = -40 })
		local function shoot(name)
			for _ = 1, 10 do
				s:Step(1 / 60)
			end
			s:Step(1)
			for _, colour in { Color3.new(0, 0, 0), Color3.new(1, 1, 1) } do
				back.BackgroundColor3 = colour
				s:Step(1 / 60)
				s:Shot(name .. (if colour.R > 0.5 then " white" else " black"))
			end
		end
		UI.Skin("toon")
		shoot("toon")
		UI.Skin("plush")
		size(2)
		free(9)
		cap(3)
		Hud:Toast({ Text = "Giggle Meadow", Raw = true })
		shoot("plush")
		UI.Skin("moon")
		s.kernel.Prefs.LeftHanded(true)
		size(0)
		free(1)
		shoot("moon left")
	end)
end
