--[[
	The nine shells as they are baked, without a game: from the front, close, as dark shapes, and broken in two.
	  python tools/shot.py eggs_craft --size 1136x640
]]
return function(s)
	local ORDER = { "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
	local EXTRA = { jelly = "jelly/egg_fish", foil = "foil/egg_key", moon = "moon/egg_ring" }
	local OFF = {
		jelly = CFrame.new(0.1, -0.2, 0) * CFrame.Angles(0, 1.1, 0),
		foil = CFrame.new(1.35, 0.3, 0),
		moon = CFrame.Angles(0.42, 0.4, 0.2),
	}
	local Kit = s.Core.World.Kit
	local UP = CFrame.new(0, 400, 0)
	s.Core.Stage.World("toon", 0)

	local function row(part: string, dark: boolean?, turn: number)
		local folder = Instance.new("Folder")
		folder.Parent = workspace
		local names = {}
		for index, world in ORDER do
			local at = UP
				* CFrame.new(
					((index - 1) % 5 - 2) * 5.6 + (if index > 5 then 2.8 else 0),
					if index > 5 then -6 else 0,
					0
				)
				* CFrame.Angles(0, turn, 0)
			local colour = if dark then Color3.new(0, 0, 0) else nil
			table.insert(names, world .. "/" .. part)
			Kit:Put(world .. "/" .. part, at, { parent = folder, colour = colour })
			if EXTRA[world] and part == "egg" then
				table.insert(names, EXTRA[world])
				Kit:Put(EXTRA[world], at * OFF[world], { parent = folder, colour = colour })
			end
		end
		Kit:Ready(names, 60)
		return folder
	end
	local function look(name: string, from: Vector3, to: Vector3, fov: number)
		s:Camera(UP * CFrame.lookAt(from, to), fov)
		s:Step(0.1)
		s:Shot(name)
	end
	local MIDDLE = Vector3.new(0, -2.7, 0)
	local folder = row("egg", false, 0.25)
	look("front", Vector3.new(0, 1, 26), MIDDLE, 32)
	look("left", Vector3.new(-6.5, 1.5, 12), Vector3.new(-6.5, 0, 0), 42)
	look("right", Vector3.new(6, 1.5, 12), Vector3.new(7, 0, 0), 42)
	look("low", Vector3.new(0, -4.5, 13), Vector3.new(0, -6, 0), 50)
	folder:Destroy()
	folder = row("egg", false, 2.6)
	look("back", Vector3.new(0, 1, 26), MIDDLE, 32)
	folder:Destroy()
	folder = row("egg", true, 0.25)
	look("dark", Vector3.new(0, 1, 26), MIDDLE, 32)
	folder:Destroy()
	folder = row("egg_cup", false, 0.25)
	look("cups", Vector3.new(0, 9, 24), MIDDLE, 32)
	folder:Destroy()
	folder = row("egg_top", false, 0.25)
	look("tops", Vector3.new(0, -1, 26), MIDDLE, 32)
	folder:Destroy()
end
