--[[
	What the camera of a flight sees of this world: nothing may stand before the lens. For the next world copy this file and
	change the lines up to WAIT. The camera is the flight's own (systems/flight Film), on its way up and down, in three
	flights of different height and with the thumb at the left, in the middle and at the right.
	Each picture is drawn in 32 x 18 dots from the triangles of the kit, only what is nearer than NEAR studs. A thing that
	fills more than FULL of the picture for longer than WAIT seconds is a wall, whatever it was meant to be.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local PACK, PLACE, FOLDER = "world_jelly", 2, "WorldJelly"
	local NEAR = 45 -- studs from the lens
	-- The lid that gives way fills the picture on purpose, for one second, with a face in it; but it never comes between the
	-- lens and the flyer, who is 14.5 studs away.
	local LID = { ["jelly/dough"] = 16, ["jelly/dough_wide"] = 16 }
	local FULL = 0.4 -- of the picture
	local WAIT = 0.25 -- seconds
	local WIDE, HIGH = 32, 18
	local STEP = 1 / 30

	local CFrame, Vector3 = t.Roblox.CFrame, t.Roblox.Vector3

	local function client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { clients = { PACK } })
		c.kernel.Prefs.Auto(false)
		c.kernel.Prefs.Quality(3)
		return c, c.kernel.Core.World.Stack
	end

	-- The triangles of a recipe, and how far they reach from its middle.
	local entries, forms = {}, {}
	local Recipes = t.Package("Craft.Recipes")
	for _, entry in Recipes.collect(t.Loader.game:GetService("ReplicatedStorage").Systems) do
		entries[entry.name] = entry
	end
	local function form(name: string): any
		if not forms[name] then
			local shapes, reach = {}, 0
			for _, piece in Recipes.compute(entries[name]).pieces do
				local shape = piece.shape
				table.insert(shapes, shape)
				for index = 1, #shape.x do
					reach = math.max(reach, shape.x[index] ^ 2 + shape.y[index] ^ 2 + shape.z[index] ^ 2)
				end
			end
			forms[name] = { shapes = shapes, reach = math.sqrt(reach) }
		end
		return forms[name]
	end

	-- Draws a triangle (in front of the lens, x and y in dots, w = 1 / depth) into the picture.
	local function draw(picture, owner, who, ax, ay, aw, bx, by, bw, cx, cy, cw)
		local area = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)
		if math.abs(area) < 1e-9 then
			return
		end
		for y = math.max(0, math.ceil(math.min(ay, by, cy) - 0.5)), math.min(HIGH - 1, math.floor(math.max(ay, by, cy) - 0.5)) do
			for x = math.max(0, math.ceil(math.min(ax, bx, cx) - 0.5)), math.min(WIDE - 1, math.floor(math.max(ax, bx, cx) - 0.5)) do
				local px, py = x + 0.5, y + 0.5
				local u = ((bx - px) * (cy - py) - (by - py) * (cx - px)) / area
				local v = ((cx - px) * (ay - py) - (cy - py) * (ax - px)) / area
				local s = 1 - u - v
				if u >= 0 and v >= 0 and s >= 0 then
					local w = u * aw + v * bw + s * cw
					local at = y * WIDE + x + 1
					if w > picture[at] then
						picture[at], owner[at] = w, who
					end
				end
			end
		end
	end

	-- Name -> share of the picture it fills from nearer than NEAR.
	local function look(Stack, lens, fov: number): { [string]: number }
		local picture, owner = table.create(WIDE * HIGH, 1 / NEAR), {}
		local zoom = HIGH / 2 / math.tan(math.rad(fov) / 2)
		for _, layer in Stack._rows[PLACE].layers do
			for _, record in layer.things do
				local thing = record.instance
				if not thing or not entries[thing.Name] then
					continue
				end
				local scale, pivot = record.options.scale or 1, thing:GetPivot()
				local away = (pivot.Position - lens.Position).Magnitude
				if away > 700 then
					continue
				end
				local one = form(thing.Name)
				if away - one.reach * scale > NEAR then
					continue
				end
				local x0, y0, z0, r1, r2, r3, r4, r5, r6, r7, r8, r9 = lens:ToObjectSpace(pivot)
					:GetComponents()
				for _, shape in one.shapes do
					local sx, sy, sz, f = shape.x, shape.y, shape.z, shape.f
					local x, y, z = {}, {}, {}
					for index = 1, #sx do
						local a, b, c = sx[index] * scale, sy[index] * scale, sz[index] * scale
						x[index] = x0 + a * r1 + b * r2 + c * r3
						y[index] = y0 + a * r4 + b * r5 + c * r6
						z[index] = -(z0 + a * r7 + b * r8 + c * r9)
					end
					for index = 1, #f, 3 do
						local corners = { f[index], f[index + 1], f[index + 2] }
						local nearest = math.min(z[corners[1]], z[corners[2]], z[corners[3]])
						local farthest = math.max(z[corners[1]], z[corners[2]], z[corners[3]])
						if nearest > (LID[thing.Name] or NEAR) or farthest < 0.5 then
							continue
						end
						-- What lies behind the lens is cut off.
						local cut = {}
						for corner = 1, 3 do
							local p, q = corners[corner], corners[corner % 3 + 1]
							if z[p] >= 0.5 then
								table.insert(cut, { x[p], y[p], z[p] })
							end
							if (z[p] >= 0.5) ~= (z[q] >= 0.5) then
								local s = (0.5 - z[p]) / (z[q] - z[p])
								table.insert(cut, { x[p] + (x[q] - x[p]) * s, y[p] + (y[q] - y[p]) * s, 0.5 })
							end
						end
						for _, p in cut do
							p[1], p[2], p[3] =
								WIDE / 2 + p[1] / p[3] * zoom, HIGH / 2 - p[2] / p[3] * zoom, 1 / p[3]
						end
						for corner = 3, #cut do
							local a, b, d = cut[1], cut[corner - 1], cut[corner]
							draw(
								picture,
								owner,
								thing.Name,
								a[1],
								a[2],
								a[3],
								b[1],
								b[2],
								b[3],
								d[1],
								d[2],
								d[3]
							)
						end
					end
				end
			end
		end
		local share = {}
		for _, who in owner do
			share[who] = (share[who] or 0) + 1 / (WIDE * HIGH)
		end
		return share
	end

	-- Flies through the place, up or down, and tells every wall. At the floor the picture stands still for a second, as it
	-- does when nobody has been here before.
	local function fly(c, Stack, way, down: boolean, thumb: number): { string }
		local world = c.world
		local Film = t.Loader.chunk(t.Loader.root .. "/systems/flight/src/client/Film.luau", {
			math = math,
			CFrame = CFrame,
			Vector3 = Vector3,
			workspace = world.workspace,
		})()
		local eye = world.workspace.CurrentCamera
		local from, till
		if down then
			from, till = way:Falling(PLACE + 1) or 0, way:Falling(PLACE) :: number
		else
			from, till = way:Crossing(PLACE) :: number, way:Crossing(PLACE + 1) or way.Climb
		end
		local hole = if down then till else from
		local first = math.max(0, from - 1.2)
		local view = {
			Frame = if down then way:Down(first) else way:Up(first),
			X = 14 * thumb,
			Y = 0,
			VX = 0,
			Speed = 0.6,
			Roll = 0,
			Over = 0,
			Turn = 0,
			Lift = 0,
			Tide = 0,
			Hole = 0,
			Near = 0,
			Ground = 0,
			Aside = 1,
		}
		local camera = c.kernel.Core.Stage.Camera:Take({
			name = "Sight",
			priority = 90,
			blend = 0,
			step = if down then Film.dive(view, false) else Film.climb(view, false),
		})
		local since, worst, walls = {}, {}, {}
		local last = view.Frame.Position
		local at, clock, still, broken = first, 0, 0, false
		while at < till + (if down then 0.4 else 0) do
			local before = at
			at += if still > 0 then 0 else STEP -- the flight stops its course there
			clock += STEP
			if before < hole and at >= hole and not broken and still <= 0 and not down then
				still = 1
			end
			if still > 0 then
				still -= STEP
			end
			if at >= hole and still <= 0 and not broken then
				broken = true
				Stack:Burst(PLACE, if down then way:Down(hole) else way:Up(hole), not down)
			end
			view.Frame = if down then way:Down(at) else way:Up(at)
			local quick = math.clamp((view.Frame.Position - last).Magnitude / STEP / 330, 0, 1)
			view.Speed += (quick - view.Speed) * STEP * 3
			last = view.Frame.Position
			local beside = at - hole
			local open =
				math.max(0, 1 - (if beside < 0 then -beside / 0.55 else math.max(0, beside - 0.12) / 0.35))
			view.Hole = if down then 0 else open * open * (3 - 2 * open)
			Stack:Show(if down then way:DownZ(at) else way:UpZ(at), at)
			world:Frame(STEP)
			local seen = look(Stack, eye.CFrame, eye.FieldOfView)
			for who, share in seen do
				if share > FULL then
					since[who] = since[who] or { clock, at }
					worst[who] = math.max(worst[who] or 0, share)
				end
			end
			for who, when in since do
				if (seen[who] or 0) <= FULL then
					if clock - when[1] > WAIT then
						local z = if down then way:DownZ(when[2]) else way:UpZ(when[2])
						table.insert(
							walls,
							string.format(
								"%s fills %.0f%% for %.2f s from z %.3f",
								who,
								worst[who] * 100,
								clock - when[1],
								z
							)
						)
					end
					since[who], worst[who] = nil, nil
				end
			end
		end
		camera:Release(0)
		return walls
	end

	describe(PACK .. ", what the camera sees", function()
		for which = 1, 2 do
			it("has no wall before the lens, moments " .. which, function()
				local c, Stack = client()
				c:require(c.systems:FindFirstChild(FOLDER).Moments).Force = which
				local Sky = c:require(c.world.game:GetService("ReplicatedStorage").Content.Sky)
				local bad = {}
				for index, top in { PLACE + 0.2, PLACE + 0.7, 9 } do
					local plot = Sky.plot(index * 3 - 1)
					local way = Sky.way({
						from = (plot * CFrame.new(20, 6, -34)).Position,
						to = (plot * CFrame.new(38, 1, 2)).Position,
						top = top,
					})
					for _, down in { false, true } do
						local thumb = index - 2
						Stack:Clear()
						if down then
							way:Rocket(top + 0.05)
						end
						Stack:On(way, down)
						Stack:Show(PLACE - 0.99, 0)
						for _ = 1, 200 do
							c.world:Frame(1 / 60)
						end
						for _, wall in fly(c, Stack, way, down, thumb) do
							table.insert(
								bad,
								string.format("top %.1f %s: %s", top, if down then "down" else "up", wall)
							)
						end
					end
				end
				print(table.concat(bad, "\n"))
				expect(table.concat(bad, "; ")).toBe("")
				expect(table.concat(c:Problems(), "; ")).toBe("")
			end)
		end
	end)
end
