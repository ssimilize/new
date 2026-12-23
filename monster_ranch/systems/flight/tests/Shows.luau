-- Watches trick shows frame by frame: how long they are, whether she is in the picture, what of the way she hides.
return function(t)
	local Course = t.Shared("Flight", "Course")
	local Lines = t.Content("Lines")
	local phone = require("./Phone")(t)

	-- One flight, all shows of these worlds at this strength. Returns a row for each show and the client.
	local function watch(worlds: { string }, strengths: { number })
		local h, p, c, flight =
			phone.start({ lines = { "staticat", "budling" }, viewport = t.Roblox.Vector2.new(1136, 640) })
		local plan =
			phone.launch(h, p, c, flight, { base = 420, crew = { "budling" }, seconds = { climb = 400 } })
		phone.answer(c, flight, plan)
		c:Advance(1, 1 / 30)
		local camera = c.world.workspace.CurrentCamera
		local rows = {}
		for _, line in Lines.List do
			for _, strength in if table.find(worlds, line.world) then strengths else {} do
				c.world:Run(function()
					flight._show(line.id, strength)
				end)
				local inside = flight._now()
				local tricks = inside.tricks
				local act = tricks._acts[1]
				local row =
					{ name = line.id .. " " .. strength, seconds = 0, seen = 0, hidden = 0, frames = 0 }
				local streak, steps = 0, 0
				while not act.landed and steps < 120 do
					c:Advance(1 / 30, 1 / 30)
					steps += 1
					row.seconds = act.life
					row.used = math.max(row.used or 0, tricks._made - #tricks._idle)
					-- Where the way goes 0.6 seconds from now, on the screen in heights.
					local tan = math.tan(math.rad(camera.FieldOfView) / 2)
					local function screen(at)
						local spot = camera.CFrame:PointToObjectSpace(at)
						local far = -spot.Z
						return spot.X / (2 * far * tan), spot.Y / (2 * far * tan), far
					end
					local x, y = Course.lineAt(inside.leg.Course, inside.leg.Now + 0.6)
					local wx, wy = screen(
						(
							inside.way:Ahead(inside.leg.Now * inside.pace, 0.6 * t.Content("Sky").APPROACH)
							* t.Roblox.CFrame.new(x, y, 0)
						).Position
					)
					local box, size = act.critter:Bounds()
					local hx, hy, far = screen(box.Position)
					local covered = false
					if far > 1 then
						local half = size / (4 * far * tan)
						covered = math.abs(wx - hx) < half.X * 1.1 and math.abs(wy - hy) < half.Y
					end
					for key, entry in act._props do
						if entry.at and string.sub(key, 1, 4) == "show" then
							local px, py, pfar = screen(entry.at.Position)
							local r = entry.scale * 1.7 / (2 * pfar * tan)
							covered = covered or (pfar > 1 and (px - wx) ^ 2 + (py - wy) ^ 2 < r * r)
						end
					end
					streak = if covered then streak + 1 / 30 else 0
					row.hidden = math.max(row.hidden, streak)
					if act.t >= 0 and act.t < act.show.seconds then
						row.frames += 1
						local inPicture = far > 1 and math.abs(hx) < 0.88 and math.abs(hy) < 0.5
						row.seen += if inPicture then 1 else 0
					end
				end
				table.insert(rows, row)
			end
		end
		return rows, c, flight
	end

	-- One flight, a duet of each of these pairs of lines, then whatever is left of them. Returns rows and the client.
	local function duets(pairs: { { string } })
		local h, p, c, flight =
			phone.start({ lines = { "budling", "inklet" }, viewport = t.Roblox.Vector2.new(568, 320) })
		local plan = phone.launch(
			h,
			p,
			c,
			flight,
			{ base = 420, crew = { "budling", "inklet" }, seconds = { climb = 400 } }
		)
		phone.answer(c, flight, plan)
		c:Advance(1, 1 / 30)
		local rows = {}
		for _, pair in pairs do
			local inside = flight._now()
			local tricks = inside.tricks
			c.world:Run(function()
				inside.plan.crew[2] = { line = pair[2], trick = "bolt", strength = 4 }
				flight._show(pair[1], 4, 1)
			end)
			c:Advance(0.8, 1 / 30)
			c.world:Run(function()
				flight._show(pair[2], 4, 2, true)
			end)
			local act = tricks._acts[#tricks._acts]
			local row = {
				name = act.finale and act.finale.name or "none",
				seconds = 0,
				both = #tricks._acts,
				lights = 0,
			}
			while (act.finale or not act.landed) and row.seconds < 5 do
				c:Advance(1 / 30, 1 / 30)
				row.seconds += 1 / 30
				row.lights = math.max(
					row.lights,
					act.finale and act.finale.high and #tricks._folder:GetChildren() or 0
				)
			end
			c:Advance(6, 1 / 10) -- the gifts run out
			row.left = tricks:Count()
			row.things = #tricks._folder:GetChildren() - tricks._made
			table.insert(rows, row)
		end
		return rows, c
	end

	return { watch = watch, duets = duets }
end
