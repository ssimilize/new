-- The twelve wonders on a bare field, in the size of a house. return require("../tools/wonders")(from, to)
-- or only some of them: ({ 2, 9 })
return function(from: any, to: number?)
	return function(s)
		s:Play({ systems = {}, clients = { "powers" } }, function() end)
		local Client = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Powers
		local Shared = s.game:GetService("ReplicatedStorage")
		local Play, Meetings = require(Client.Play), require(Shared.Systems.Powers.Meetings)
		local Core = s.Core
		Core.Stage.World("toon", 0)
		local floor = Instance.new("Part")
		floor.Anchored, floor.Size, floor.Position = true, Vector3.new(1400, 4, 1400), Vector3.new(0, -2, 0)
		floor.Color, floor.Material = Color3.fromRGB(126, 200, 92), Enum.Material.SmoothPlastic
		s.workspace.Ground:Destroy()
		floor.Parent = s.workspace
		s:Avatar(CFrame.new(16, 0, 16))
		local function none()
			return nil
		end
		local play = Play.new({
			kit = Core.World.Kit,
			stage = Core.Stage,
			parent = s.workspace,
			say = function(text)
				return text
			end,
			height = function()
				return 0
			end,
			thing = none,
			root = none,
		})
		s:Camera(CFrame.lookAt(Vector3.new(30, 26, 92), Vector3.new(0, 24, 0)), 55)
		s:Step(0.4)
		local list = if type(from) == "table" then from else {}
		for index = if type(from) == "table" then 1 else from, to or 0 do
			table.insert(list, index)
		end
		for _, index in list do
			local row = Meetings.List[index]
			play:Show({
				id = index,
				power = row.gives,
				size = 2,
				stuff = "none",
				shape = "ring",
				x = 0,
				z = 0,
				tx = 0,
				tz = -120,
				reach = 120,
				land = "toon",
				keys = {},
				user = 1,
				step = 2,
				from = false,
				meet = row.id,
				awake = 1,
				high = 8,
			}, true)
			local at = 0
			for _, stop in { 0.7, 2.4 } do
				while at < stop do
					play:Step(1 / 30)
					s:Step(1 / 30, 1 / 30)
					at += 1 / 30
				end
				s:Shot(string.format("%d %s  %.1f s", index, row.id, stop))
			end
			play:Clear()
			s:Step(0.6)
		end
	end
end
