--[[
	A picture scene of the train without the renderer: the real game and the real client in the harness of the specs, on a stage that writes down
	the camera and everything that has been put into the world. draw.py makes the pictures.  sh systems/train/tools/dry.sh story
]]
local fs, process, serde = require("@lune/fs"), require("@lune/process"), require("@lune/serde")

return function(t)
	t.it("dry", function()
		local name = process.env.SCENE or "story"
		local out = "build/labs/train/dry/" .. name
		if fs.isDir(out) then
			fs.removeDir(out)
		end
		fs.writeDir(out)
		local s: any = {
			dry = true,
			n = 0,
			CFrame = require("../../../scripts/runtime/FixedCFrame"),
			Vector3 = t.Roblox.Vector3,
		}
		local placed: { [any]: any } = setmetatable({}, { __mode = "k" }) :: any
		function s:Play(options)
			local h = t.TestKernel.new({ systems = options.systems })
			local p = h:Join()
			if options.save then
				options.save(h, p)
			end
			local c = t.ClientHarness.new(h, p, {
				clients = options.clients,
				ground = false,
				viewport = t.Roblox.Vector2.new(1136, 640),
			})
			s.c, s.game, s.Core, s.workspace = c, c.globals.game, c.kernel.Core, c.world.workspace
			local Kit = s.Core.World.Kit
			function Kit.Expect()
				return true
			end
			local Thing =
				c:require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Folk.World.Thing)
			local At = Thing.At
			function Thing:At(cframe, scale, squash, again)
				At(self, cframe, scale, squash, again)
				if self.it then
					placed[self.it] = self
				end
			end
			c:Advance(1, 0.1)
			return c, h, p
		end
		function s:Step(seconds)
			s.c:Advance(seconds, math.min(0.1, seconds))
		end
		function s:PaintedSky() end
		function s:Shot(label)
			s.n += 1
			local camera = s.workspace.CurrentCamera
			local at = if s.eye then s.eye[1]() else camera.CFrame
			local to = at.Position + at.LookVector * 50
			local view = {
				name = label,
				eye = { at.X, at.Y, at.Z },
				to = { to.X, to.Y, to.Z },
				fov = if s.eye then s.eye[2] else camera.FieldOfView,
				things = {},
				way = s.way, -- of the sweep: the middle of the rails, every two studs
			}
			for instance, record in s.Core.World.Kit._put do
				if instance:IsDescendantOf(s.workspace) then
					local own = placed[instance]
					local cf = if own then own.at else instance:GetPivot()
					local form = if own then own.form else nil
					local colour = record.colour
					table.insert(view.things, {
						record.entry.name,
						{ cf:GetComponents() },
						if own then own.scale else record.scale,
						if colour
							then math.round(colour.R * 255) * 65536
								+ math.round(colour.G * 255) * 256
								+ math.round(colour.B * 255)
							else -1,
						if form then { form.X, form.Y, form.Z } else { 1, 1, 1 },
					})
				end
			end
			local critter = s.c.kernel:Get("Mount"):Body()
			if critter and critter.place then
				table.insert(view.things, {
					"zz/her",
					{ critter.place:GetComponents() },
					critter.height,
					-1,
					{ 1, 1, 1 },
				})
			end
			fs.writeFile(`{out}/{label}.json`, serde.encode("json", view))
			print("shot", label, #view.things)
		end
		s.show = function() end
		require("../preview/" .. name .. ".scene")(s)
		for _, problem in s.c:Problems() do
			print("PROBLEM", string.sub(problem, 1, 600))
		end
	end)
end
