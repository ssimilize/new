-- Effects, screen effects, light and moments of core/client/Stage: they play, stay bounded and leave nothing behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local roblox = require("@lune/roblox")
	local Vector3, Color3, Vector2, CFrame = roblox.Vector3, roblox.Color3, roblox.Vector2, roblox.CFrame

	local function client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join())
		c:Advance(3) -- the little pictures are drawn
		return c, c.kernel.Core.Stage
	end
	local function problems(c)
		local mine = {}
		for _, text in c:Problems() do
			if string.find(text, "Stage", 1, true) then
				table.insert(mine, text)
			end
		end
		return mine
	end
	local function jobs(c): { string }
		local names = {}
		for _, job in c.kernel.Steps:Costs() do
			if string.find(job.name, "Stage.", 1, true) then
				table.insert(names, job.name)
			end
		end
		table.sort(names)
		return names
	end
	local function count(folder, class: string): number
		local n = 0
		for _, item in folder:GetDescendants() do
			n += if item.ClassName == class then 1 else 0
		end
		return n
	end
	-- Everything the stage may own: world, light, sound, interface.
	local function instances(c): number
		local game = c.world.game
		return #game:GetService("Workspace"):GetDescendants()
			+ #game:GetService("Lighting"):GetDescendants()
			+ #c.playerGui:GetDescendants()
	end

	describe("Effects", function()
		it("has every effect the game asks for, and each one plays", function()
			local c, Stage = client()
			local Effects = c:require(c.core.Stage.Effects)
			local wanted = "dust step land stars ring chain fever comet sparks bubbles crumbs feathers smoke splash paint "
				.. "snow embers petals hearts zzz shatter evolve hatch rare legendary rocket birth coin confetti wave impact crack"
			for name in string.gmatch(wanted, "%a+") do
				expect(Effects[name] ~= nil).toBe(true)
				Stage.Fx:Burst(name, Vector3.new(0, 1, 0), { colour = Color3.new(1, 0.5, 0) })
				c:Advance(1.2, 1 / 30)
			end
			expect(problems(c)).toEqual({})
		end)

		it("light up no wide disc for whoever wants it calm; the rest of a burst plays", function()
			local c, Stage = client()
			local fx, at, big = Stage.Fx, Vector3.new(0, 1, 0), { size = 4, colour = Color3.new(1, 0.5, 0) }
			local function sent(): number
				local before = fx.Sent
				fx:Burst("impact", at, big)
				c:Advance(1, 1 / 30)
				return fx.Sent - before
			end
			local all = sent()
			expect(fx:Bright("impact", big)).toBe(true)
			expect(fx:Bright("stars")).toBe(false) -- a hoop as small as a hand
			c.kernel.Prefs.Motion(false)
			expect(fx:Bright("impact", big)).toBe(false)
			expect(sent()).toBe(all - 1)
			expect(problems(c)).toEqual({})
		end)

		it("leaves nothing behind after 200 bursts, and never grows past its pools", function()
			local c, Stage = client()
			c:Advance(1)
			local before, running = instances(c), jobs(c)
			local names = {}
			for name in c:require(c.core.Stage.Effects) do
				table.insert(names, name)
			end
			table.sort(names)
			local workspace = c.world.game:GetService("Workspace")
			local emitters = 0
			for index = 1, 200 do
				Stage.Fx:Burst(names[index % #names + 1], Vector3.new(index % 7, 1, 0))
				c:Advance(1 / 30, 1 / 30)
				emitters = math.max(emitters, count(workspace.StageFx, "ParticleEmitter"))
				expect(count(workspace.StageFx, "PointLight") <= 3).toBe(true)
			end
			expect(emitters > 10 and emitters <= 40).toBe(true)
			c:Advance(20)
			expect(#workspace.StageFx:GetChildren()).toBe(0)
			expect(instances(c)).toBe(before)
			expect(jobs(c)).toEqual(running)
		end)

		it("draws less on a weak phone", function()
			local most = {}
			for level = 1, 3, 2 do
				local c, Stage = client()
				c.kernel.Prefs.Auto(false)
				c.kernel.Prefs.Quality(level)
				local folder = c.world.game:GetService("Workspace").StageFx
				most[level] = 0
				for _ = 1, 40 do
					Stage.Fx:Burst("impact", Vector3.zero, { size = 2 })
					c:Advance(1 / 30, 1 / 30)
					most[level] = math.max(most[level], #folder:GetDescendants())
				end
			end
			expect(most[1] < most[3] * 0.6).toBe(true)
		end)

		it(
			"never hides behind dust what the dust is about, however big the one is who threw it up",
			function()
				local c, Stage = client()
				local folder = c.world.game:GetService("Workspace").StageFx
				local camera = c.world.game:GetService("Workspace").CurrentCamera
				camera.CFrame = CFrame.new(0, 6, 40)
				local high = 2 * 40 * math.tan(math.rad(camera.FieldOfView) / 2)
				Stage.Fx:Burst("impact", Vector3.zero, { size = 12 })
				c:Advance(0.3, 1 / 60)
				local seen = 0
				for _, one in folder:GetDescendants() do
					if
						one:IsA("ParticleEmitter")
						and one.Orientation == t.Roblox.Enum.ParticleOrientation.FacingCamera
					then
						for _, key in one.Size.Keypoints do
							seen += 1
							expect(key.Value < high * 0.31).toBe(true)
						end
					end
				end
				expect(seen > 0).toBe(true)
			end
		)

		it("holds still while the picture is held", function()
			local c, Stage = client()
			Stage.Fx:Burst("impact", Vector3.zero)
			c:Advance(0.1, 1 / 60)
			local folder = c.world.game:GetService("Workspace").StageFx
			local chunk = folder:FindFirstChild("Debris")
			Stage.Freeze(0.1)
			c:Advance(1 / 60, 1 / 60)
			local at = chunk.Position
			expect(folder:FindFirstChildWhichIsA("ParticleEmitter", true).TimeScale).toBe(0)
			c:Advance(0.05, 1 / 60)
			expect(chunk.Position).toBe(at)
			c:Advance(0.2, 1 / 60)
			expect(chunk.Position == at).toBe(false)
		end)

		it("ends loops and trails, also when what they hang on is destroyed", function()
			local c, Stage = client()
			c:Advance(1)
			local before = instances(c)
			local workspace = c.world.game:GetService("Workspace")
			for index = 1, 6 do
				local part = c.Instance.new("Part")
				part.Parent = workspace
				local loop = Stage.Fx:Loop("comet", part, { size = 2 })
				local trail = Stage.Fx:Trail(part, { width = 2 })
				expect(count(part, "Trail")).toBe(1)
				c:Advance(0.5, 1 / 30)
				if index % 2 == 0 then
					part:Destroy()
				end
				loop:Stop()
				trail:Stop()
				c:Advance(2, 1 / 30)
				if index % 2 == 1 then
					expect(#part:GetChildren()).toBe(0)
					part:Destroy()
				end
			end
			c:Advance(20)
			expect(instances(c)).toBe(before)
			expect(problems(c)).toEqual({})
		end)
	end)

	describe("Screen effects", function()
		it("flies everything home and says so, one by one", function()
			local c, Stage = client()
			c:Advance(1)
			local before = instances(c)
			local got, calls, ended = 0, 0, 0
			Stage.Fx:Fly({
				from = Vector2.new(100, 200),
				to = Vector2.new(20, 20),
				count = 500,
				kind = "star",
				each = function(amount, index)
					got += amount
					calls += 1
					expect(index).toBe(calls)
				end,
				done = function()
					ended += 1
				end,
			})
			c:Advance(0.5, 1 / 30)
			expect(got < 500).toBe(true)
			c:Advance(6, 1 / 30)
			expect(got).toBe(500)
			expect(ended).toBe(1)
			expect(calls > 20 and calls <= 96).toBe(true)
			c:Advance(20)
			expect(instances(c)).toBe(before)
		end)

		it("brings everything at once with reduced motion, and shows no lines or confetti", function()
			local c, Stage = client()
			c.kernel.Prefs.Motion(false)
			local got = 0
			Stage.Fx:Fly({
				from = Vector2.new(100, 200),
				to = Vector2.new(20, 20),
				count = 12,
				each = function(amount)
					got += amount
				end,
			})
			expect(got).toBe(12)
			Stage.Fx:Lines(1)
			Stage.Fx:Confetti()
			c:Advance(0.3, 1 / 30)
			expect(count(c.playerGui.StageBack, "ImageLabel")).toBe(0)
			expect(count(c.playerGui.StageFront, "ImageLabel")).toBe(0)
		end)

		it("pops words, draws lines and a rim, and cleans up", function()
			local c, Stage = client()
			c:Advance(1)
			local before = instances(c)
			for index = 1, 25 do
				Stage.Fx:Pop("+" .. index, Vector3.new(index, 3, -10), { colour = Color3.new(1, 0.8, 0) })
				c:Advance(0.05, 0.05)
			end
			Stage.Fx:Lines(1)
			Stage.Fx:Edge(Color3.new(1, 0, 0), 0.8)
			c:Advance(0.5, 1 / 30)
			expect(count(c.playerGui.StageBack, "ImageLabel") >= 10).toBe(true)
			expect(c.playerGui.StageBack.Edge.Visible).toBe(true)
			Stage.Fx:Lines(0)
			Stage.Fx:Edge(Color3.new(1, 0, 0), 0)
			c:Advance(20)
			expect(instances(c)).toBe(before)
			expect(c.playerGui.StageBack.Edge.Visible).toBe(false)
		end)

		it("flashes at most three times a second", function()
			local c, Stage = client()
			local flashes, bright = 0, false
			for _ = 1, 60 do
				Stage.Fx:Flash(Color3.new(1, 1, 1), 0.05)
				c:Advance(1 / 60, 1 / 60)
				local now = c.playerGui.StageFront.Flash.Visible
				flashes += if now and not bright then 1 else 0
				bright = now
			end
			expect(flashes <= 3).toBe(true)
		end)
	end)

	describe("Light", function()
		it("has nine looks, turns them for the Deep Sky, and blends without a jump", function()
			local c, Stage = client()
			local Worlds = c:require(c.world.game:GetService("ReplicatedStorage").Content.Worlds)
			local lighting = c.world.game:GetService("Lighting")
			Stage.Light:Look("toon", 0)
			c:Advance(0.1)
			for _, world in Worlds.List do
				Stage.Light:Look(world.id, 1)
				local bright = lighting.Brightness
				for _ = 1, 40 do
					c:Advance(1 / 30, 1 / 30)
					expect(math.abs(lighting.Brightness - bright) < 0.25).toBe(true)
					bright = lighting.Brightness
				end
				local deep = Stage.Light.deep(world.id, 2)
				expect(deep.top == Stage.Light.Now.top).toBe(false)
				expect(deep == Stage.Light.deep(world.id, 2)).toBe(true)
			end
			expect(jobs(c)).toEqual({ "Stage.Clock", "Stage.Sky" })
			expect(problems(c)).toEqual({})
		end)

		it("keeps every place and every moment within what the engine shows as it was painted", function()
			local c = client()
			local content = c.world.game:GetService("ReplicatedStorage").Content
			local stage = c.world.game:GetService("ReplicatedStorage"):FindFirstChild("Stage", true)
			for _, item in if stage then {} else c.world.game:GetDescendants() do
				if item.Name == "Measure" and item.Parent.Name == "Stage" then
					stage = item.Parent
				end
			end
			local Looks, Measure = c:require(stage.Looks), c:require(stage.Measure)
			local wrong, seen = {}, 0
			local function look(name: string, what: any)
				local is = Measure.of(what)
				local shade = 0.3 * is.shade.R + 0.59 * is.shade.G + 0.11 * is.shade.B
				seen += 1
				-- A white wall in the sun is white, not three times that.
				if is.bright * 0.5 + shade > 1.7 then
					table.insert(
						wrong,
						string.format("%s burns out: sun %.2f, shade %.2f", name, is.bright, shade)
					)
				end
				if is.mirror > 0.36 or is.dense > 0.2 or is.offset ~= 0 or is.bloomFrom < 1.8 then
					table.insert(wrong, name .. " lies in milk")
				end
				if is.contrast > 0.5 or is.colour > 0.9 then
					table.insert(wrong, name .. " is gaudy")
				end
			end
			for _, list in { c:require(content.Worlds).List, c:require(content.Dreams).All } :: { any } do
				for _, world in list do
					look(world.id, Looks[world.id])
					for zone = 1, 8 do
						look(world.id .. " in zone " .. zone, Looks.Deep(world.id, zone))
					end
					for name, change in Looks.Changes do
						local now = table.clone(Looks[world.id])
						for key, value in change do
							now[key] = value
						end
						look(world.id .. " with " .. name, now)
					end
				end
			end
			expect(wrong).toEqual({})
			expect(seen > 200).toBe(true)
		end)

		it("keeps the engine's sun up all night, or its painted sky would be black", function()
			local c, Stage = client()
			local lighting = c.world.game:GetService("Lighting")
			Stage.Light:Look("toon", 0)
			c:Advance(0.2)
			local day = lighting.Brightness / Stage.Light.Now.bright
			for _, clock in { 18.5, 21, 0, 3, 5.5 } do
				local push = Stage.Light:Push("hour", { clock = clock, latitude = 20 }, 0)
				c:Advance(0.2, 1 / 30)
				expect(lighting.ClockTime).toBeNear((clock + 12) % 24, 0.01)
				expect(lighting.GeographicLatitude).toBeNear(27, 0.01) -- where the moon stood, there he stands now
				expect(lighting.Brightness / Stage.Light.Now.bright < day * 0.5).toBe(true)
				push:Release(0)
				c:Advance(0.2, 1 / 30)
			end
			expect(lighting.Brightness / Stage.Light.Now.bright).toBeNear(day, 0.001)
		end)

		it("is never night at home, and the day costs two steps a second", function()
			local c, Stage = client()
			Stage.Light:Look("toon", 0)
			local lighting = c.world.game:GetService("Lighting")
			local low, high = 24, 0
			for _ = 1, 100 do
				c:Advance(10, 0.5)
				low, high = math.min(low, lighting.ClockTime), math.max(high, lighting.ClockTime)
			end
			expect(low > 9 and high < 17).toBe(true)
			expect(high - low > 5).toBe(true)
		end)

		it("lays changes over a look and takes them away again", function()
			local c, Stage = client()
			Stage.Light:Look("moon", 0)
			c:Advance(0.2)
			local exposure = Stage.Light.Now.exposure
			local dark = Stage.Light:Push("dark", nil, 0.3)
			local mine = Stage.Light:Push("mine", { exposure = 1 }, 0.3)
			c:Advance(0.5, 1 / 30)
			expect(Stage.Light.Now.exposure).toBeNear(1, 0.001)
			mine:Release(0.2)
			c:Advance(0.4, 1 / 30)
			expect(Stage.Light.Now.exposure).toBeNear(-1.1, 0.001)
			dark:Release(0.2)
			c:Advance(0.4, 1 / 30)
			expect(Stage.Light.Now.exposure).toBeNear(exposure, 0.001)
		end)

		it("lays only so much of a change over a look as it is told", function()
			local c, Stage = client()
			Stage.Light:Look("moon", 0)
			c:Advance(0.2)
			local exposure = Stage.Light.Now.exposure
			local shade = Stage.Light:Push("shade", { exposure = exposure - 1 }, 0.3)
			shade:To(0.5, 0.3)
			c:Advance(0.5, 1 / 30)
			expect(Stage.Light.Now.exposure).toBeNear(exposure - 0.5, 0.001)
			shade:To(1, 0.3)
			c:Advance(0.5, 1 / 30)
			expect(Stage.Light.Now.exposure).toBeNear(exposure - 1, 0.001)
			shade:Release(0.2)
			c:Advance(0.4, 1 / 30)
			expect(Stage.Light.Now.exposure).toBeNear(exposure, 0.001)
		end)

		it(
			"shows a flash that is let go in the same frame, and a slow change that was let go not at all",
			function()
				local c, Stage = client()
				Stage.Light:Look("film", 0)
				c:Advance(0.2)
				local exposure = Stage.Light.Now.exposure
				Stage.Light:Push("burn", { exposure = exposure + 1 }, 0.02):Release(0.5)
				c:Advance(1 / 60, 1 / 60)
				expect(Stage.Light.Now.exposure > exposure + 0.9).toBe(true)
				c:Advance(0.6, 1 / 60)
				expect(Stage.Light.Now.exposure).toBeNear(exposure, 0.001)
				Stage.Light:Push("slow", { exposure = exposure + 1 }, 0.5):Release(0.5)
				c:Advance(1 / 60, 1 / 60)
				expect(Stage.Light.Now.exposure).toBeNear(exposure, 0.001)
			end
		)

		it("has shadows on good devices and none on a weak phone", function()
			local c, Stage = client()
			c.kernel.Prefs.Auto(false)
			Stage.Light:Look("toon", 0)
			local lighting = c.world.game:GetService("Lighting")
			c.kernel.Prefs.Quality(3)
			expect(lighting.GlobalShadows).toBe(true)
			c.kernel.Prefs.Quality(1)
			expect(lighting.GlobalShadows).toBe(false)
			-- The style is a setting of the place: a script that writes it stops with an error.
			expect(lighting.LightingStyle.Name).toBe("Realistic")
		end)
	end)

	describe("Moments", function()
		it("all play, and a skip loses nothing the game hangs on", function()
			local c, Stage = client()
			Stage.World("toon", 0)
			for name in c:require(c.core.Stage.Moments) do
				Stage.Moment(name, Vector3.new(0, 1, -20), { colour = Color3.new(1, 0.7, 0.1) })
				c:Advance(3.5, 1 / 30)
				expect(Stage.Time()).toBe(1)
			end
			local show = Stage.Moment("legendary", Vector3.new(0, 1, -20))
			show:Skip()
			c:Advance(4, 1 / 30)
			expect(c.playerGui.StageBack.Edge.Visible).toBe(false)
			c.world.log.notes = {}
			c:Advance(2.2)
			expect(#c.world.log.notes > 0).toBe(true) -- the band plays again
			expect(problems(c)).toEqual({})
		end)

		it("are there for every craft, weight and rarity, and leave nothing behind", function()
			local c, Stage = client()
			local at = Vector3.new(0, 1, -20)
			local function play(name, options)
				Stage.Moment(name, at, options)
				c:Advance(1.8, 1 / 20)
				expect(Stage.Time()).toBe(1)
			end
			for _, world in t.Content("Worlds").List do
				play("floor", { craft = world.id })
				play("evolve", { craft = world.id, size = 4 })
				play("fever", { craft = world.id })
			end
			for _, kg in { 0, 20, 200, 2000, 20000, 1e6 } do
				play("bang", { kg = kg })
			end
			for _, rarity in { "common", "uncommon", "rare", "legendary" } do
				play("hatch", { rarity = rarity })
			end
			c:Advance(14, 1 / 10)
			expect(#c.world.workspace.StageFx:GetChildren()).toBe(0)
			expect(problems(c)).toEqual({})
		end)
	end)

	describe("The ground under a giant", function()
		it("everything small hops, in a wave, and stands exactly where it stood", function()
			local c, Stage = client()
			local C = CFrame.new
			local near, far, gone = c.Instance.new("Part"), c.Instance.new("Part"), c.Instance.new("Part")
			for index, part in { near, far, gone } do
				part.Anchored = true
				part.CFrame = C(index * 40 - 30, 2, 0)
				part.Parent = c.world.workspace
			end
			local rises = {}
			local removes = { Stage.Ground:Add(near), Stage.Ground:Add(far), Stage.Ground:Add(gone) }
			Stage.Ground:Add(function(rise)
				table.insert(rises, rise)
			end)
			Stage.Moment("land.giant", Vector3.new(0, 0, 0), {})
			local first, second = nil, nil
			for frame = 1, 90 do
				c:Advance(1 / 60, 1 / 60)
				first = first or near.Position.Y > 2.2 and frame or nil
				second = second or far.Position.Y > 2.2 and frame or nil
				if frame == 25 then
					gone.Parent = nil
				end
			end
			expect(first ~= nil and second ~= nil and second > first).toBe(true)
			c:Advance(2, 1 / 30)
			for x, part in { [10] = near, [50] = far } do
				expect((part.Position - Vector3.new(x, 2, 0)).Magnitude < 1e-4).toBe(true)
				expect(part.CFrame.UpVector.Y > 0.99999).toBe(true)
			end
			expect(#rises > 5 and rises[#rises]).toBe(0)
			for _, remove in removes do
				remove()
			end
			Stage.Moment("land.giant", Vector3.new(0, 0, 0), {})
			c:Advance(0.4, 1 / 60)
			expect(math.abs(near.Position.Y - 2) < 1e-4).toBe(true)
			expect(problems(c)).toEqual({})
		end)

		it("feet leave prints that heal; never more than the pool", function()
			local c, Stage = client()
			for step = 1, 60 do
				Stage.Ground:Print(CFrame.new(step, 0, 0), 5, { craft = "moon" })
				c:Advance(0.1, 1 / 20)
			end
			local prints = c.world.workspace.StagePrints
			expect(#prints:GetChildren() <= 14 * 4).toBe(true)
			c:Advance(30, 1 / 10)
			for _, part in prints:GetChildren() do
				expect(part.Position.Y < -1000).toBe(true)
			end
			expect(problems(c)).toEqual({})
		end)
	end)

	-- A sky is about a second of work, a few milliseconds in every frame: whoever flies fast must not wait for it.
	describe("Painted sky", function()
		-- Here no time passes while code runs. So a fine picture is made to take a second and a draft a quarter of one,
		-- and both are small: these specs are about what comes when.
		local function painter()
			local c, Stage = client()
			local Sky = c:require(c.core.Stage.Sky)
			local sky = Stage.Light.Sky
			Sky.DRAFT, Sky.SIDES = 16, { 64, 64, 64 }
			local paint, wait = Sky.Paint, c.world.task.wait
			Sky.Paint = function(look, side, pause)
				for _ = 1, side do
					wait(1 / 64)
					pause()
				end
				return paint(look, side)
			end
			return c, Stage, sky, Sky
		end
		local function until_(c, done: () -> boolean, most: number): number
			for step = 1, most * 60 do
				if done() then
					return (step - 1) / 60
				end
				c:Advance(1 / 60, 1 / 60)
			end
			return math.huge
		end
		local function ids(skies): { string }
			local list = {}
			for id in skies do
				table.insert(list, id)
			end
			table.sort(list)
			return list
		end

		it("shows a draft first, and the fine picture in its place", function()
			local c, Stage, sky = painter()
			local box = c.world.game:GetService("Lighting"):FindFirstChildOfClass("Sky")
			Stage.World("jelly", 0.35)
			local draft = until_(c, function()
				return sky._shown == "jelly"
			end, 10)
			local first = box.SkyboxFrontContent
			expect(draft < 1).toBe(true)
			expect(sky._done.jelly).toBe(nil)
			local fine = until_(c, function()
				return sky._done.jelly ~= nil
			end, 10)
			c:Advance(0.1, 1 / 60)
			expect(fine > 0.5).toBe(true)
			expect(box.SkyboxFrontContent == first).toBe(false)
			expect(sky._cover).toBe(0)
			expect(problems(c)).toEqual({})
		end)

		it("has something to show in every world of a race through all of them", function()
			local c, Stage, sky = painter()
			local Worlds = c:require(c.world.game:GetService("ReplicatedStorage").Content.Worlds)
			for _, world in Worlds.List do
				Stage.Sketch(world.id)
			end
			until_(c, function()
				return not sky._busy
			end, 30)
			expect(ids(sky._done)).toEqual({})
			local last
			for _, world in Worlds.List do
				last = world.id
				Stage.World(last, 0.2)
				c:Advance(0.25, 1 / 60)
				expect(sky._shown).toBe(last)
			end
			-- Nine in two seconds: only the last one gets finely painted, and what was begun on the way.
			until_(c, function()
				return not sky._busy
			end, 30)
			expect(#ids(sky._done) <= 3).toBe(true)
			expect(sky._done[last] ~= nil).toBe(true)
			expect(problems(c)).toEqual({})
		end)

		it("lets a draft go before a fine picture that nobody waits for", function()
			local c, Stage, sky = painter()
			Stage.Ahead("clay")
			until_(c, function()
				return sky._doing == "clay"
			end, 10)
			Stage.World("plush", 0.35)
			local shown = until_(c, function()
				return sky._shown == "plush"
			end, 10)
			expect(shown < 0.7).toBe(true)
			expect(sky._done.clay).toBe(nil)
			until_(c, function()
				return not sky._busy
			end, 30)
			expect(ids(sky._done)).toEqual({ "clay", "plush" })
		end)

		it("makes the sky over her head fine before it sketches the neighbours'", function()
			local c, Stage, sky = painter()
			Stage.World("jelly", 0)
			for _, id in { "clay", "plush", "toon" } do
				Stage.Sketch(id)
			end
			until_(c, function()
				return sky._done.jelly ~= nil
			end, 10)
			expect(ids(sky._drafts)).toEqual({ "jelly" })
			until_(c, function()
				return not sky._busy
			end, 10)
			expect(ids(sky._drafts)).toEqual({ "clay", "jelly", "plush", "toon" })
			expect(ids(sky._done)).toEqual({ "jelly" })
		end)

		it("shows the fine faces before the sun has his, and then the sun too", function()
			local c, Stage, sky, Sky = painter()
			local sun, wait = Sky.Sun, c.world.task.wait
			Sky.Sun = function(look, share, pause)
				if share >= 0.5 then
					for _ = 1, 64 do
						wait(1 / 64)
						pause()
					end
				end
				return sun(look, math.min(share, 0.1))
			end
			Sky.SIDES = { 64, 64, 64 }
			Stage.World("jelly", 0)
			until_(c, function()
				return sky._sharp == true
			end, 10)
			local before = sky._sun._what
			expect(before).toBe(sky._drafts.jelly.sun)
			until_(c, function()
				return not sky._busy
			end, 10)
			expect(sky._sun._what == before).toBe(false)
			expect(sky._sun._what).toBe(sky._done.jelly.sun)
			expect(problems(c)).toEqual({})
		end)

		it("keeps few fine skies in memory, and a draft of the others", function()
			local c, Stage, sky, Sky = painter()
			Sky.KEEP = { 2, 2, 2 }
			for _, id in { "jelly", "clay", "plush" } do
				Stage.Ahead(id)
			end
			until_(c, function()
				return not sky._busy
			end, 30)
			expect(ids(sky._done)).toEqual({ "clay", "plush" })
			expect(ids(sky._drafts)).toEqual({ "clay", "jelly", "plush" })
		end)
	end)

	describe("At rest", function()
		it("does nothing at all when nothing happens", function()
			local c = client()
			c:Advance(12)
			expect(jobs(c)).toEqual({ "Stage.Clock", "Stage.Sky" })
		end)
	end)
end
