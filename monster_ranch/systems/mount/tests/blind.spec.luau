-- She never looks at nothing (design/wild/CAMERA.md): the real client rides the ways of the films through Toon Meadows, and four times a second
-- it is asked from outside whether one can see her. Ground and things are asked point by point, not in the way Sight does it.
local fs = require("@lune/fs")
local RobloxMock = require("../../../scripts/runtime/RobloxMock")

return function(t)
	local it, expect = t.it, t.expect
	local Rules = t.Content("Big")
	local Ground = t.Shared("Land", "Ground")
	local V3 = t.Roblox.Vector3

	-- { size, x, z, seconds at most, jump }
	local WAYS: { [string]: any } = {
		ride = {
			at = { -445, 330 },
			steps = {
				{ 0, -445, 245, 6, true },
				{ 1, -442, 150, 4, true },
				{ 1, -385, 105, 4, true },
				{ 1, -425, 20, 4 },
				{ 2, -445, -20, 3 },
				{ 3, -250, 60, 6 },
				{ 3, -398, -18, 5 },
				{ 0, -330, 40, 6, true },
			},
		},
		village = {
			at = { 14, -470 },
			steps = {
				{ 0, 14, -455, 2 },
				{ 1, 15, -400, 3 },
				{ 1, -120, -375, 4 },
				{ 1, -250, -350, 4, true },
				{ 0, -330, -330, 6 },
				{ 2, -290, -260, 3 },
				{ 3, -375, -310, 5 },
				{ 0, -420, -240, 6 },
			},
		},
		brook = {
			at = { -60, 190 },
			steps = {
				{ 1, -25, 205, 2 },
				{ 0, 40, 200, 5, true },
				{ 1, 143, 378, 6 },
				{ 0, 160, 400, 4 },
				{ 2, 60, 366, 4 },
				{ 0, 20, 330, 4 },
			},
		},
	}

	local function inside(thing: any, p: any): boolean
		local dx, dz = (p.X - thing.x) / thing.scale, (p.Z - thing.z) / thing.scale
		local lx, lz = thing.c * dx - thing.s * dz, thing.s * dx + thing.c * dz
		local y = (p.Y - thing.y) / thing.scale
		for _, row in thing.shape.rows do
			if y > row[1] and y < row[2] then
				local u, v = (lx - row[3]) / row[5], (lz - row[4]) / row[6]
				if if row[7] == 1 then u * u + v * v < 1 else math.abs(u) < 1 and math.abs(v) < 1 then
					return true
				end
			end
		end
		return false
	end

	for name, way in WAYS do
		it("the way " .. name .. ": at every moment one sees her", function()
			local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount" } })
			local Big = h:System("Big")
			function Big:Pool()
				return 12
			end
			local p = h:Join()
			local c = t.ClientHarness.new(h, p)
			c:Advance(1)
			h:System("Mount"):Put(p, way.at[1], Ground.Height(way.at[1], way.at[2]), way.at[2], "lab", 0)
			c:Advance(0.1)
			c:Advance(3, 0.1)
			local mine = c.kernel:Get("Mount")
			local solids, eye = mine:Solids(), mine:Eye()
			local through, tell = {}, eye.see
			eye.see = function(see: any)
				through = see
				tell(see)
			end
			local human = c.character:FindFirstChildOfClass("Humanoid")
			local camera = c.world.workspace.CurrentCamera

			-- what is there: "ground", a recipe, or nil
			local function what(at: any): string?
				if at.Y < math.max(Ground.Height(at.X, at.Z), 0) - 0.05 then
					return "ground"
				end
				local hit = nil
				solids:Near(at.X, at.Z, 0, function(thing)
					if not thing.soft and not through[thing] and inside(thing, at) then
						hit = thing.recipe
					end
				end)
				return hit
			end
			local function first(from: any, to: any, share: number): string?
				local steps = 48
				for i = 1, steps do
					local hit = what(from:Lerp(to, share * i / steps))
					if hit then
						return hit
					end
				end
				return nil
			end

			local asked, blind = 0, {}
			local function ask(step: number)
				asked += 1
				local cframe, fov = camera.CFrame, math.rad(camera.FieldOfView)
				local high = math.tan(fov / 2)
				local wide = high * 844 / 390
				local seen = mine:Seen(p.UserId)
				local points = { eye.focus }
				for i = 1, 6 do
					table.insert(points, seen.at + V3.new(0, seen.tall * (i - 0.5) / 6, 0))
				end
				local good, why, near = 0, "out of the picture", (cframe.Position - eye.focus).Magnitude
				local hero = false
				for i, point in points do
					local on = cframe:PointToObjectSpace(point)
					local deep = -on.Z
					if deep > 0.3 and math.abs(on.X) < deep * wide and math.abs(on.Y) < deep * high then
						local hit = first(cframe.Position, point, 0.97)
						if not hit then
							good += 1
							hero = hero or i == 1
						else
							why = hit
						end
					end
				end
				-- what covers the picture before one gets to her
				local covered = {}
				local most, by = 0, nil
				for ix = -3, 3 do
					for iy = -2, 2 do
						local dir = cframe:VectorToWorldSpace(V3.new(ix / 3.5 * wide, iy / 2.5 * high, -1))
						local hit = first(cframe.Position, cframe.Position + dir * near, 0.5)
						if hit then
							covered[hit] = (covered[hit] or 0) + 1
							if covered[hit] > most then
								most, by = covered[hit], hit
							end
						end
					end
				end
				local wrong = if not hero and good < 3
					then why
					elseif most > 17 then "covered by " .. tostring(by)
					else nil
				if wrong then
					table.insert(
						blind,
						string.format(
							"%s step %d size %d at %.0f %.0f %.0f, eye %.0f %.0f %.0f, %.1f away: %s",
							name,
							step,
							mine:Size(),
							seen.at.X,
							seen.at.Y,
							seen.at.Z,
							cframe.X,
							cframe.Y,
							cframe.Z,
							near,
							wrong
						)
					)
				end
			end

			for index, step in way.steps do
				c.world:Run(function()
					c.kernel:Get("Big"):Tap(step[1])
				end)
				for i = 1, step[4] * 4 do
					local at = mine:Place().Position
					local dx, dz = step[2] - at.X, step[3] - at.Z
					local far = math.sqrt(dx * dx + dz * dz)
					if far < 4 + Rules.SIZES[step[1] + 1].studs * 0.3 then
						break
					end
					RobloxMock.rawSet(human, "MoveDirection", V3.new(dx / far, 0, dz / far))
					RobloxMock.rawSet(human, "Jump", step[5] == true and i % 5 == 3)
					c:Advance(0.25, 1 / 24)
					ask(index)
				end
				RobloxMock.rawSet(human, "MoveDirection", V3.zero)
				RobloxMock.rawSet(human, "Jump", false)
				for _ = 1, 6 do
					c:Advance(0.25, 1 / 24)
					ask(index)
				end
			end
			-- the meter itself: an eye that looks away, and one under the ground, are blind
			local rides, cframe = #blind, camera.CFrame
			camera.CFrame = cframe * t.Roblox.CFrame.Angles(0, math.pi, 0)
			ask(0)
			camera.CFrame = cframe - V3.new(0, cframe.Position.Y + 60, 0)
			ask(0)
			expect(#blind - rides).toBe(2)
			expect(asked > 80).toBe(true)
			for _ = 1, 2 do
				table.remove(blind)
			end
			-- all of them, for whoever mends it: build/body/blind_<way>.txt
			fs.writeDir("build/body")
			fs.writeFile("build/body/blind_" .. name .. ".txt", table.concat(blind, "\n"))
			if #blind > asked / 60 then
				error(string.format("%d of %d moments blind; the first: %s", #blind, asked, blind[1]), 0)
			end
			expect(c:Problems()).toEqual({})
		end)
	end
end
