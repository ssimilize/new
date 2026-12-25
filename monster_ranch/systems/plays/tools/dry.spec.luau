--[[
	The scenes of plays without the renderer: a picture waits an hour in the queue, and here one hears in a minute whether she is in it.
		SCENE=sock lune run scripts/runtime/worker -- systems/plays/tools/dry.spec.luau
	One line for every picture: phase, where she is from the middle of the lawn, her size, and where in the picture she and the goal of the
	round are (-1 the left edge, 1 the right one; "off" = behind the camera or outside).
]]
local process = require("@lune/process")
local CFrame = require("../../../scripts/runtime/FixedCFrame")

return function(t)
	t.it("dry", function()
		local s: any = { dry = true, CFrame = CFrame, Vector3 = t.Roblox.Vector3 }
		function s:Play(options, fn)
			local h = t.TestKernel.new({ systems = options.systems })
			local p = h:Join()
			if options.save then
				options.save(h, p)
				p = h:Rejoin(p, 1)
			end
			local c = t.ClientHarness.new(h, p, {
				clients = options.clients,
				ground = false,
				viewport = t.Roblox.Vector2.new(1136, 640),
			})
			s.c, s.h, s.player, s.game, s.kernel = c, h, p, c.globals.game, c.kernel
			s.Core, s.workspace = c.kernel.Core, c.world.workspace
			s.Core.World.Kit.Ready = function()
				return true
			end
			c:Advance(1, 0.1)
			if fn then
				fn(c, h, p)
			end
			return c, h, p
		end
		function s.need(module)
			return s.c:require(module)
		end
		function s:Step(seconds)
			s.c:Advance(seconds, math.min(0.05, seconds))
		end
		function s:PaintedSky() end
		function s:Shot(label)
			local camera, g = s.workspace.CurrentCamera, s.g
			local w = g.w
			local row, frame = w.Row(), camera.CFrame
			local function seen(at): string
				local p = frame:PointToObjectSpace(at)
				local tall = math.tan(math.rad(camera.FieldOfView / 2))
				local x, y = p.X / -p.Z / tall * 320 / 568, p.Y / -p.Z / tall
				return if p.Z > 0 or math.abs(x) > 1 or math.abs(y) > 1
					then "off"
					else string.format("%.1f %.1f", x, y)
			end
			local me = g.Mount:Place().Position
			local play = w.Plays:_lawn(w.land).play
			local ball = play and play.ball
			local hold = row.now and row.now.hold
			print(
				string.format("  %-26s", label),
				row.phase .. " " .. tostring(row.round),
				string.format("at %.0f %.0f %.0f", me.X - w.at.x, me.Y - w.at.y, me.Z - w.at.z),
				"size " .. g.Mount:Size(),
				if row.who["u" .. g.p.UserId] then "in" else "OUT",
				"she " .. seen(me + s.Vector3.new(0, 2, 0)),
				if ball
					then "ball " .. seen(
						(CFrame.new(w.at.x, w.at.y + 3, w.at.z) * CFrame.Angles(0, w.at.turn, 0))
							* s.Vector3.new(ball.x, 0, ball.z)
					)
					else "",
				if hold then "has it: " .. hold.key else "",
				if row.now and row.now.fly then "flies: " .. row.now.fly.key else ""
			)
		end
		require("../preview/" .. (process.env.SCENE or "hot") .. ".scene")(s)
		for _, problem in s.c:Problems() do
			print("PROBLEM", string.sub(problem, 1, 400))
		end
	end)
end
