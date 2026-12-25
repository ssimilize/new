--# selene: allow(mixed_table)
-- Time, camera, shows, buzz and quality of core/client/Stage.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local roblox = require("@lune/roblox")
	local Vector3, CFrame = roblox.Vector3, roblox.CFrame

	local FRAME = 1 / 60

	local function client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join())
		c:Advance(0.2)
		local camera = c.world.game:GetService("Workspace").CurrentCamera
		camera.CameraType = c.world.Enum and c.world.Enum.CameraType.Custom or roblox.Enum.CameraType.Custom
		camera.CFrame = CFrame.new(0, 6, 14)
		camera.FieldOfView = 70
		return c, c.kernel.Core.Stage, camera
	end

	-- Plays `seconds` and gives the biggest step of the camera between two frames: studs, radians, degrees of fov, lean.
	local function film(c, camera, seconds: number, each: ((number) -> ())?)
		local most = { move = 0, turn = 0, fov = 0, roll = 0 }
		local last, fov = camera.CFrame, camera.FieldOfView
		for index = 1, math.round(seconds / FRAME) do
			if each then
				each(index)
			end
			c:Advance(FRAME, FRAME)
			local now = camera.CFrame
			local _, _, roll = now:ToOrientation()
			most.move = math.max(most.move, (now.Position - last.Position).Magnitude)
			most.turn = math.max(most.turn, math.acos(math.clamp(now.LookVector:Dot(last.LookVector), -1, 1)))
			most.fov = math.max(most.fov, math.abs(camera.FieldOfView - fov))
			most.roll = math.max(most.roll, math.abs(roll))
			last, fov = now, camera.FieldOfView
		end
		return most
	end

	-- Only what the stage itself says: other layers have specs of their own.
	local function problems(c)
		local mine = {}
		for _, text in c:Problems() do
			if string.find(text, "[Stage]", 1, true) or string.find(text, "client/Stage", 1, true) then
				table.insert(mine, text)
			end
		end
		return mine
	end

	describe("Camera", function()
		it("goes over to another camera without a jump, with a level horizon, and home again", function()
			local c, Stage, camera = client()
			local target = Vector3.new(80, 40, -120)
			local take = Stage.Camera:Take({
				name = "Far",
				blend = 0.8,
				step = function()
					return Stage.Camera.look(target, Vector3.new(0, 90, 0)), 90
				end,
			})
			local most = film(c, camera, 1.2)
			expect(camera.CFrame.Position:FuzzyEq(target, 0.01)).toBe(true)
			expect(camera.FieldOfView).toBeNear(90, 0.01)
			expect(camera.CameraType.Name).toBe("Scriptable")
			-- 156 studs in 48 frames: the fastest frame of a smooth curve makes less than twice the average.
			expect(most.move < 156 / 48 * 2).toBe(true)
			expect(most.turn < math.pi / 48 * 2).toBe(true)
			expect(most.roll < 1e-3).toBe(true)
			take:Release(0.6)
			most = film(c, camera, 1)
			expect(camera.CameraType.Name).toBe("Custom")
			expect(camera.FieldOfView).toBeNear(70, 0.01)
			expect(most.move < 170 / 36 * 2).toBe(true)
			for _, job in c.kernel.Steps:Costs() do
				expect(job.name ~= "Stage.Camera").toBe(true)
			end
		end)

		it("keeps the speed of the picture when the camera changes in full flight", function()
			local c, Stage, camera = client()
			local z = 0
			Stage.Camera:Take({
				name = "Flight",
				blend = 0,
				step = function(dt)
					z -= 120 * dt
					return CFrame.new(0, 50, z), 80
				end,
			})
			film(c, camera, 0.5)
			Stage.Camera:Take({
				name = "Stop",
				priority = 5,
				blend = 0.6,
				step = function()
					return CFrame.new(0, 50, -60), 60
				end,
			})
			local last, speed = camera.CFrame.Position, 120 * FRAME
			for _ = 1, 45 do
				c:Advance(FRAME, FRAME)
				local step = (camera.CFrame.Position - last).Magnitude
				last = camera.CFrame.Position
				-- never a jolt: the speed changes by little from frame to frame
				expect(math.abs(step - speed) < 0.75).toBe(true)
				speed = step
			end
			expect(last:FuzzyEq(Vector3.new(0, 50, -60), 0.05)).toBe(true)
		end)

		it("does not swing on through the ground after a fast fall", function()
			local c, Stage, camera = client()
			local y = 130
			Stage.Camera:Take({
				name = "Dive",
				blend = 0,
				step = function(dt)
					y -= 200 * dt
					return CFrame.new(0, y, 0), 80
				end,
			})
			film(c, camera, 0.5)
			Stage.Camera:Take({
				name = "Meadow",
				priority = 5,
				blend = 0.8,
				step = function()
					return CFrame.new(0, 10, 12), 60
				end,
			})
			for _ = 1, 60 do
				c:Advance(FRAME, FRAME)
				expect(camera.CFrame.Position.Y > 2).toBe(true)
			end
		end)

		it("gives the picture to the highest priority and back to the next one", function()
			local c, Stage, camera = client()
			local function at(x: number, priority: number)
				return Stage.Camera:Take({
					name = "At" .. x,
					priority = priority,
					blend = 0.1,
					step = function()
						return CFrame.new(x, 0, 0)
					end,
				})
			end
			local low = at(1, 1)
			local high = at(2, 9)
			local middle = at(3, 5)
			c:Advance(0.5, FRAME)
			expect(camera.CFrame.Position.X).toBeNear(2, 0.01)
			expect(high.Filming()).toBe(true)
			high:Release(0.1)
			c:Advance(0.5, FRAME)
			expect(camera.CFrame.Position.X).toBeNear(3, 0.01)
			low:Release()
			middle:Release(0)
			c:Advance(0.5, FRAME)
			expect(camera.CameraType.Name).toBe("Custom")
		end)

		it("bounds piled up shakes and kicks, and comes to rest exactly where it was", function()
			local c, Stage, camera = client()
			local home = camera.CFrame
			local far, wide, lean = 0, 0, 0
			for index = 1, 240 do
				if index <= 120 then
					Stage.Camera:Shake(1)
					Stage.Camera:Kick({ fov = 26, roll = 8, push = 3 })
				end
				c:Advance(FRAME, FRAME)
				local _, _, roll = camera.CFrame:ToOrientation()
				far = math.max(far, (camera.CFrame.Position - home.Position).Magnitude)
				wide = math.max(wide, math.abs(camera.FieldOfView - 70))
				lean = math.max(lean, math.abs(math.deg(roll)))
			end
			expect(far > 1 and far < 7.5).toBe(true)
			expect(wide > 20 and wide < 32.5).toBe(true)
			expect(lean > 3 and lean < 15).toBe(true)
			c:Advance(3, FRAME)
			expect(camera.CFrame).toBe(home)
			expect(camera.FieldOfView).toBe(70)
		end)

		it("kicks the lens by what was asked", function()
			local c, Stage, camera = client()
			Stage.Camera:Kick({ fov = 26 })
			local widest, when = 70, 0
			for index = 1, 40 do
				c:Advance(FRAME, FRAME)
				if camera.FieldOfView > widest then
					widest, when = camera.FieldOfView, index
				end
			end
			expect(widest).toBeNear(96, 1)
			expect(when <= 6).toBe(true)
		end)

		it("does not fly with reduced motion: it cuts, softly", function()
			local c, Stage, camera = client()
			c.kernel.Prefs.Motion(false)
			local shades, soften = 0, Stage.Camera.Soften
			Stage.Camera.Soften = function()
				shades += 1
				soften()
			end
			local there = CFrame.new(80, 40, -120)
			local take = Stage.Camera:Take({
				name = "Far",
				blend = 1.2,
				step = function()
					return there, 70
				end,
			})
			c:Advance(FRAME, FRAME)
			c:Advance(FRAME, FRAME)
			expect((camera.CFrame.Position - there.Position).Magnitude < 0.01).toBe(true)
			expect(shades).toBe(1)
			take:Release()
			expect(problems(c)).toEqual({})
		end)

		it("does not shake, kick or lean with reduced motion", function()
			local c, Stage, camera = client()
			c.kernel.Prefs.Motion(false)
			local home = camera.CFrame
			Stage.Camera:Shake(1)
			Stage.Camera:Kick({ fov = 26, roll = 8, push = 3 })
			c:Advance(0.1, FRAME)
			expect(camera.CFrame).toBe(home)
			Stage.Camera:Take({
				name = "Lean",
				blend = 0,
				step = function()
					return CFrame.Angles(0, 0, 0.3), 70
				end,
			})
			c:Advance(0.1, FRAME)
			local _, _, roll = camera.CFrame:ToOrientation()
			expect(math.abs(roll) < 1e-4).toBe(true)
		end)

		it("stays in front of a wall and slides out again slowly", function()
			local c, Stage, camera = client()
			local wall = false
			c.world.raycast = function(origin, direction)
				return if wall
					then {
						Position = origin + direction * 0.4,
						Distance = direction.Magnitude * 0.4,
						Instance = nil,
					}
					else nil
			end
			Stage.Camera:Take({
				name = "Follow",
				blend = 0,
				step = function()
					return CFrame.new(0, 0, 20), 70, Vector3.zero
				end,
			})
			c:Advance(0.2, FRAME)
			expect(camera.CFrame.Position.Z).toBeNear(20, 0.01)
			wall = true
			c:Advance(FRAME, FRAME)
			expect(camera.CFrame.Position.Z <= 8.01).toBe(true)
			wall = false
			local most = film(c, camera, 2)
			expect(most.move < 1).toBe(true)
			expect(camera.CFrame.Position.Z).toBeNear(20, 0.1)
		end)

		it("plays a track in one smooth line and says when it is done", function()
			local c, Stage, camera = client()
			local track = Stage.Camera:Play({
				blend = 0,
				release = 0,
				{ time = 0, position = Vector3.new(0, 5, 30), target = Vector3.zero, fov = 60 },
				{ time = 1, position = Vector3.new(30, 15, 0), target = Vector3.zero, fov = 70 },
				{ time = 2, position = Vector3.new(0, 25, -30), target = Vector3.zero, fov = 50 },
				{
					time = 3,
					position = Vector3.new(0, 60, 0.1),
					target = Vector3.zero,
					fov = 40,
					curve = "inOutCubic",
				},
			})
			c:Advance(FRAME, FRAME)
			local most = film(c, camera, 2.9)
			expect(most.move < 2.6).toBe(true)
			expect(most.roll < 1e-3).toBe(true)
			expect(track.Done()).toBe(false)
			c:Advance(0.3, FRAME)
			expect(track.Done()).toBe(true)
			expect(camera.CameraType.Name).toBe("Custom")
		end)
	end)

	describe("Time", function()
		it("holds the picture for a few frames, once for a flurry of blows", function()
			local c, Stage = client()
			local held = 0
			for index = 1, 30 do
				if index <= 10 then
					Stage.Freeze(0.05)
				end
				c:Advance(FRAME, FRAME)
				held += if Stage.Time() == 0 then 1 else 0
			end
			expect(held >= 2 and held <= 4).toBe(true)
			Stage.Freeze(5)
			c:Advance(0.2, FRAME)
			expect(Stage.Time()).toBe(1)
		end)

		it("glides into slow motion and out again; the camera and shows follow it", function()
			local c, Stage = client()
			local shown
			Stage.Slow(0.3, 1)
			Stage.Show({ {
				0.5,
				function()
					shown = c.world.elapsed
				end,
			} })
			local started = c.world.elapsed
			local last = 1
			for _ = 1, 60 do
				c:Advance(FRAME, FRAME)
				expect(math.abs(Stage.Time() - last) < 0.2).toBe(true)
				last = Stage.Time()
			end
			c:Advance(1, FRAME)
			expect(Stage.Time()).toBe(1)
			expect(shown - started > 0.85).toBe(true)
		end)
	end)

	describe("Show", function()
		it("runs in order, and a skip runs what is left at once", function()
			local c, Stage = client()
			local ran = {}
			local function step(name: string)
				return function(skipped)
					table.insert(ran, name .. (if skipped then "!" else ""))
				end
			end
			local show =
				Stage.Show({ { 2, step("c") }, { 0, step("a") }, { 0.5, step("b") }, { 3, step("d") } })
			expect(ran).toEqual({ "a" })
			c:Advance(1, FRAME)
			expect(ran).toEqual({ "a", "b" })
			local after = 0
			show:Then(function()
				after += 1
			end)
			show:Skip()
			show:Skip()
			expect(ran).toEqual({ "a", "b", "c!", "d!" })
			expect(show.Done()).toBe(true)
			expect(after).toBe(1)
			c:Advance(4, FRAME)
			expect(#ran).toBe(4)
		end)

		it("goes on after a step that fails", function()
			local c, Stage = client()
			local ended = false
			Stage.Show({
				{
					0,
					function()
						error("broken")
					end,
				},
				{
					0.1,
					function()
						ended = true
					end,
				},
			})
			c:Advance(0.5, FRAME)
			expect(ended).toBe(true)
			expect(#problems(c)).toBe(1)
			c:ClearProblems()
		end)
	end)

	describe("Quality and buzz", function()
		it("begins low on a phone, in the middle elsewhere", function()
			for touch, quality in { [true] = 1, [false] = 2 } do
				local h = t.TestKernel.new({ systems = {} })
				local c = t.ClientHarness.new(h, h:Join(), { touch = touch, quality = false })
				expect(c.kernel.Prefs.Quality()).toBe(quality)
			end
		end)

		it("does not take the loading for a slow machine", function()
			local c = client()
			local prefs = c.kernel.Prefs
			local first = c.world.game:GetService("ReplicatedFirst")
			first:SetAttribute("Covered", true)
			c:Advance(8, 1 / 15)
			expect(prefs.Quality()).toBe(2) -- behind the cover nothing counts
			first:SetAttribute("Covered", nil)
			c:Advance(6, 1 / 20)
			expect(prefs.Quality()).toBe(1) -- slow is slow ...
			c:Advance(11, FRAME)
			expect(prefs.Quality()).toBe(2) -- ... but so early it is tried again as soon as it runs well
		end)

		it("goes down after five bad seconds, up only after twenty good ones", function()
			local c = client()
			local prefs = c.kernel.Prefs
			prefs.Auto(false)
			c:Advance(50, 1 / 30) -- the start is over
			local first = c.world.game:GetService("ReplicatedFirst")
			first:SetAttribute("Covered", true)
			c:Advance(0.1, FRAME) -- and a new window begins
			first:SetAttribute("Covered", nil)
			prefs.Auto(true)
			prefs.Quality(3)
			c:Advance(6, 1 / 30)
			expect(prefs.Quality()).toBe(2)
			c:Advance(15, FRAME)
			expect(prefs.Quality()).toBe(2)
			c:Advance(60, FRAME)
			expect(prefs.Quality()).toBe(2) -- level 3 just failed
			c:Advance(150, FRAME)
			expect(prefs.Quality()).toBe(3)
			prefs.Auto(false)
			c:Advance(12, 1 / 20)
			expect(prefs.Quality()).toBe(3)
		end)

		it("buzzes once for one moment, stronger over weaker, never when it is off", function()
			local c, Stage = client()
			Stage.Buzz("light")
			Stage.Buzz("light")
			Stage.Buzz("heavy")
			expect(c.world.log.buzzes).toEqual({ "UIClick", "GameplayExplosion" })
			c.kernel.Prefs.Haptics(false)
			c:Advance(1)
			Stage.Buzz("medium")
			expect(#c.world.log.buzzes).toBe(2)
		end)
	end)
end
