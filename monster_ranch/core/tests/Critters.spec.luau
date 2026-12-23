-- The pets' bodies: rigs of all forms, movement, time, growth, crowds, cost. Runs the real client folder in the mock.

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	-- A client with nothing but the critters in it. Prefs, stage and player can be put in.
	local function client(prefs, stage)
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
		local steps = c:require(c.core.Steps).new()
		local Critters = c:require(c.core.Critters)
		local kernel = {
			Steps = steps,
			Prefs = prefs or { Quality = 3, Motion = true, Effects = true },
			Core = { Stage = stage },
			Player = c.localPlayer,
		}
		Critters.Attach(kernel)
		local g = c.globals
		local camera = c.world.workspace.CurrentCamera
		camera.CFrame = g.CFrame.new(0, 3, 22)
		return c, Critters, g, kernel
	end
	local function steps(c, seconds: number, fps: number?, each)
		local rate = fps or 60
		for _ = 1, math.floor(seconds * rate + 0.5) do
			c:Advance(1 / rate, 1 / rate)
			if each then
				each()
			end
		end
	end
	-- What the client warned about, without what other parts of the client say about themselves.
	local function problems(c): string
		local ours = {}
		for _, text in c:Problems() do
			if
				string.find(text, "Critters", 1, true) and not string.find(text, "Core.UI failed", 1, true)
			then
				table.insert(ours, text)
			end
		end
		return table.concat(ours, " | ")
	end
	local KINDS = { "fox", "bunny", "golem", "blob", "slug", "moth", "bug", "sprite" }
	-- The first line and form with this kind of body.
	local function lineOf(c, kind: string): (string, number)
		local Bodies = c:require(c.core.Critters.Bodies)
		for _, line in t.Content("Lines").List do
			for form = 1, 3 do
				if Bodies[(string.gsub(string.lower(line.names[form]), " ", ""))].kind == kind then
					return line.id, form
				end
			end
		end
		error("no line of kind " .. kind)
	end
	-- Where a leg's foot is in the world, worked out from the bones' own numbers, as the engine would.
	local function footOf(pet, leg): any
		local rig = pet.rig
		local cf = pet.mesh.CFrame
		local chain = {}
		local i = leg.bone
		while i > 0 do
			table.insert(chain, 1, i)
			i = rig.parent[i]
		end
		for _, at in chain do
			local one = pet.body.bones[at]
			cf *= one.CFrame * one.Transform
		end
		-- The foot hangs on the bone; squash moves it as the mesh's own size does.
		local reach = leg.reach * pet.body.scale * pet.body.k
		return cf * (rig.bx[leg.bone] * reach.X + rig.by[leg.bone] * reach.Y + rig.bz[leg.bone] * reach.Z)
	end

	describe("Critters: rigs", function()
		it("has a body with head, eyes, mouth, neck and back for all 108 forms", function()
			local c = client()
			local Rig = c:require(c.core.Critters.Rig)
			local count = 0
			for _, line in t.Content("Lines").List do
				for form = 1, 3 do
					local rig = Rig.get(Rig.formOf(line.id, form))
					count += 1
					expect(#rig.eyes).toBe(2)
					for _, mark in { "head", "mouth", "neck", "back", "feet" } do
						expect(rig.marks[mark] ~= nil).toBe(true)
					end
					for i = 1, rig.n do
						expect(rig.parent[i] < i).toBe(true)
					end
				end
				expect(Rig.formOf(line.id, 4)).toBe(Rig.formOf(line.id, 3))
			end
			expect(count).toBe(108)
		end)
	end)

	describe("Critters: a body", function()
		it("loads, stands at the height of her weight and breathes", function()
			local c, Critters, g = client()
			local pet = Critters.New({ line = "staticat", kg = 160, still = true })
			pet:Place(g.CFrame.new(0, 0, 0))
			c:Advance(0.1)
			expect(pet.mesh ~= nil).toBe(true)
			expect(math.abs(pet.height - 4)).toBeLessThan(0.01)
			local low, high = math.huge, 0
			steps(c, 6, 60, function()
				low, high = math.min(low, pet.mesh.Size.Y), math.max(high, pet.mesh.Size.Y)
			end)
			expect(high - low).toBeGreaterThan(0.03)
			expect(problems(c)).toBe("")
		end)
	end)

	describe("Critters: walking", function()
		for _, kind in { "fox", "golem", "blob", "bug" } do
			it("a " .. kind .. " keeps the foot on the spot while it stands on it", function()
				local c, Critters, g = client()
				local line, form = lineOf(c, kind)
				local pet = Critters.New({ line = line, form = form, size = 4, still = true })
				pet:Place(g.CFrame.new(0, 0, 14))
				c:Advance(0.2)
				pet:WalkTo(g.Vector3.new(0, 0, -200))
				steps(c, 2)
				local slid, walked, last = 0, 0, {}
				local stood = 0
				steps(c, 2, 60, function()
					for i, leg in pet.rig.legs do
						local at = footOf(pet, leg)
						local low = at.Y < 0.002 * pet.height
						if low and last[i] then
							local d = at - last[i]
							slid += math.sqrt(d.X * d.X + d.Z * d.Z)
							stood += 1
						end
						last[i] = if low then at else nil
					end
					walked += pet.speed / 60
				end)
				expect(stood > 100).toBe(true)
				-- A foot that slid with the body would have made the whole way of the body on every frame it stood.
				expect(slid / (walked * stood / 120)).toBeLessThan(0.12)
			end)
		end

		it("arrives exactly, facing where she was told, and says so", function()
			local c, Critters, g = client()
			for _, kind in KINDS do
				local line, form = lineOf(c, kind)
				local pet = Critters.New({ line = line, form = form, size = 3 })
				pet:Place(g.CFrame.new(0, 0, 0))
				local goal = g.Vector3.new(6, 1, 5)
				local handle = pet:WalkTo(goal, { speed = "run" })
				steps(c, 12)
				expect(handle.Done).toBe(true)
				expect(handle.Cut).toBe(false)
				expect((pet.place.Position - goal).Magnitude < 1e-3).toBe(true)
				pet:Destroy()
			end
		end)

		it("takes slower steps the bigger she is", function()
			local c, Critters, g = client()
			local small = Critters.New({ line = "staticat", form = 1, size = 2 })
			local big = Critters.New({ line = "staticat", form = 1, size = 32 })
			small:WalkTo(g.Vector3.new(0, 0, -400))
			big:WalkTo(g.Vector3.new(0, 0, -400))
			steps(c, 3)
			local a, b = small.body.phase, big.body.phase
			steps(c, 2)
			expect((small.body.phase - a) / (big.body.phase - b)).toBeNear(4, 0.8)
		end)
	end)

	describe("Critters: the leap", function()
		it("lands on the spot, on the frame that was asked for, at any frame rate", function()
			for _, fps in { 10, 24, 60, 144 } do
				local c, Critters, g = client()
				local pet = Critters.New({ line = "staticat", kg = 300 })
				pet:Place(g.CFrame.new(0, 20, 30))
				c:Advance(0.05)
				local to = g.Vector3.new(4, 2, 0)
				local handle = pet:Do("jump", { seconds = 1.5, to = to, height = 12 })
				local time, at, top = 0, nil, 0
				for _ = 1, fps * 3 do
					c:Advance(1 / fps, 1 / fps)
					time += 1 / fps
					top = math.max(top, pet.place.Position.Y)
					if handle.Done then
						at = time
						break
					end
				end
				expect(at ~= nil).toBe(true)
				expect(at - 1.5 >= -1e-6 and at - 1.5 <= 1 / fps + 1e-6).toBe(true)
				expect((pet.place.Position - to).Magnitude < 1e-4).toBe(true)
				expect(top > 31 and top <= 32.001).toBe(true)
				expect(pet:Doing()).toBe("land")
			end
		end)

		it("crouches first, stretches in the air, is pressed flat by the landing and springs back", function()
			local c, Critters, g = client()
			local pet = Critters.New({ line = "staticat", kg = 160, still = true })
			pet:Place(g.CFrame.new(0, 0, 10))
			c:Advance(0.2)
			pet:Do("jump", { seconds = 1.4, crouch = 0.5, to = g.Vector3.zero, height = 6 })
			local crouched, stretched, flat, after = 9, 0, 9, 0
			steps(c, 0.5, 60, function()
				crouched = math.min(crouched, pet.body.sq)
			end)
			steps(c, 0.9, 60, function()
				stretched = math.max(stretched, pet.body.sq)
			end)
			steps(c, 0.35, 60, function()
				flat = math.min(flat, pet.body.sq)
				after = math.max(after, pet.body.sq)
			end)
			expect(crouched).toBeLessThan(0.82)
			expect(stretched).toBeGreaterThan(1.1)
			expect(flat).toBeLessThan(0.64)
			expect(after).toBeGreaterThan(1.04)
			steps(c, 3)
			expect(pet.body.sq).toBeNear(1, 0.04)
		end)
	end)

	describe("Critters: acting", function()
		it("does every act on every kind of body without a jump cut in a bone", function()
			local c, Critters, g = client()
			local Acts = c:require(c.core.Critters.Acts)
			local names = {}
			for name in Acts.list do
				table.insert(names, name)
			end
			table.sort(names)
			local QUICK = { jump = true, land = true, shake = true, roll = true, trick = true }
			local worst, where = 0, ""
			for _, kind in KINDS do
				local line, form = lineOf(c, kind)
				local pet = Critters.New({ line = line, form = form, size = 3, still = true })
				pet:Place(g.CFrame.new(0, 0, 0))
				c:Advance(0.1)
				local before
				for _, name in names do
					pet:Do(
						name,
						{ seconds = if name == "jump" then 1 else nil, to = g.Vector3.zero, height = 3 }
					)
					-- Acts are cut off in the middle here; only a somersault is allowed to end.
					steps(c, if name == "roll" or name == "trick" then 2 else 0.7, 60, function()
						local now = table.clone(pet.body.r)
						if before then
							for i, r in now do
								-- A leap goes off and lands within two frames, a wet dog shakes at 6 Hz, a somersault is one: twice as quick.
								local d = (r - before[i]).Magnitude * (if QUICK[name] then 0.5 else 1)
								if d > worst then
									worst, where = d, kind .. " " .. name .. " " .. pet.rig.names[i]
								end
							end
						end
						before = now
					end)
				end
				pet:Destroy()
			end
			expect(where .. (if worst < 0.75 then " ok" else " " .. worst)).toBe(where .. " ok")
			expect(problems(c)).toBe("")
		end)

		it("does every act in all 108 bodies without falling apart or through the ground", function()
			local c, Critters, g = client()
			local Pose = c:require(c.core.Critters.Pose)
			local Acts = c:require(c.core.Critters.Acts)
			local wrong = {}
			for _, row in t.Content("Lines").List do
				for form = 1, 3 do
					local pet =
						Critters.New({ line = row.id, form = form, size = 4, still = true, detail = "full" })
					pet:Place(g.CFrame.new(0, 0, 0))
					for name in Acts.list do
						if name ~= "jump" then
							pet:Do(name, { seconds = 1.2 })
							for _ = 1, 4 do
								pet:_pose(0.28)
								for _, at in Pose.outline(pet.body) do
									-- Two heights around her is room for the longest tail and the highest hop.
									if not (at.Magnitude < 4 * 4 and at.Y > -0.45 * 4) then
										wrong[pet.name .. " " .. name] = true
									end
								end
							end
						end
					end
					pet:Destroy()
				end
			end
			local list = {}
			for what in wrong do
				table.insert(list, what)
			end
			table.sort(list)
			-- One hair of lightning at her tail tip hangs on the ear bone in the old mesh and follows that instead.
			expect(table.concat(list, ", ")).toBe("voltpanther roll")
		end)

		it("plays a hand-made clip instead of the computed movement when a body has one", function()
			local c, Critters, g = client()
			local Rig = c:require(c.core.Critters.Rig)
			local rig = Rig.get("staticat")
			rig.body.clips = {
				cheer = { seconds = 1, bones = { head = { 0, 0, 0, 0, 1, 0, 0, 1, 0 } } },
			}
			local pet = Critters.New({ line = "staticat", form = 1, size = 4, still = true })
			pet:Place(g.CFrame.new(0, 0, 0))
			steps(c, 0.2)
			pet:Do("cheer", { seconds = 2 })
			steps(c, 1.5)
			local turned = pet.body.r[rig.head]
			rig.body.clips = nil
			expect(turned.Y).toBeGreaterThan(0.6)
		end)

		it("keeps breathing whatever she does, and no two in the same phase", function()
			local c, Critters, g = client()
			local pets = {}
			for i = 1, 6 do
				pets[i] = Critters.New({ line = "staticat", kg = 60 })
				pets[i]:Place(g.CFrame.new(i * 3, 0, 0))
			end
			pets[1]:Do("sleep")
			pets[2]:Do("sit")
			local seen = {}
			steps(c, 1)
			for _, pet in pets do
				for _, other in seen do
					expect(math.abs(other - pet.body.t % 2.6) > 0.001).toBe(true)
				end
				table.insert(seen, pet.body.t % 2.6)
			end
			local low, high = { 9, 9 }, { 0, 0 }
			steps(c, 4, 60, function()
				for i = 1, 2 do
					low[i], high[i] = math.min(low[i], pets[i].body.sq), math.max(high[i], pets[i].body.sq)
				end
			end)
			expect(high[1] - low[1]).toBeGreaterThan(0.02)
			expect(high[2] - low[2]).toBeGreaterThan(0.005)
		end)

		it("keeps her volume when she is squashed", function()
			local c, Critters, g = client()
			local line, form = lineOf(c, "golem")
			local pet = Critters.New({ line = line, form = form, size = 4, still = true })
			pet:Place(g.CFrame.identity)
			c:Advance(0.1)
			local size = pet.mesh.Size
			local volume = size.X * size.Y * size.Z
			pet:Squash(0.5)
			steps(c, 0.12)
			local now = pet.mesh.Size
			expect(now.Y / size.Y).toBeLessThan(0.8)
			expect(now.X / size.X).toBeGreaterThan(1.1)
			expect(now.X * now.Y * now.Z / volume).toBeNear(1, 0.05)
		end)

		it("shuts her eyes when she blinks and gives the lids back", function()
			local c, Critters, g = client()
			local pet = Critters.New({ line = "staticat", kg = 60, still = true })
			pet:Place(g.CFrame.identity)
			local shut, open = false, false
			steps(c, 9, 60, function()
				if pet.lids then
					shut = true
				elseif shut then
					open = true
				end
			end)
			expect(shut).toBe(true)
			expect(open).toBe(true)
		end)
	end)

	describe("Critters: growing", function()
		it("swells with every mouthful and settles at the new height", function()
			local c, Critters, g = client()
			local pet = Critters.New({ line = "staticat", kg = 20, still = true })
			pet:Place(g.CFrame.identity)
			c:Advance(0.1)
			pet:Do("eat", { from = g.Vector3.new(0, 3, -4) })
			local top = 0
			for i = 1, 4 do
				pet:Gulp()
				pet:Grow(20 + 20 * i, 0.5)
				steps(c, 0.4, 60, function()
					top = math.max(top, pet.height)
				end)
			end
			steps(c, 3)
			expect(pet.height).toBeNear(Critters.Height(100), 0.001)
			expect(top >= pet.height).toBe(true)
			expect(pet.mesh.Size.Y / pet.body.scale.Y / pet.height).toBeNear(1, 0.02)
		end)

		it("evolves: rolls up, is only light for a while, and stands there in the next form", function()
			local c, Critters, g = client()
			local pet = Critters.New({
				line = "staticat",
				kg = 990,
				rank = 2,
				outfit = { scarf = true, hat = "party" },
			})
			pet:Place(g.CFrame.identity)
			steps(c, 0.3)
			local before, burst = pet.name, false
			local handle = pet:Evolve(3, {
				seconds = 2,
				kg = 1000,
				onBurst = function()
					burst = true
				end,
			})
			steps(c, 1)
			expect(pet.hidden).toBe(true)
			steps(c, 1.2)
			expect(handle.Done).toBe(true)
			expect(burst).toBe(true)
			expect(pet.name ~= before).toBe(true)
			expect(pet.form).toBe(3)
			expect(pet.mesh.Transparency).toBe(0)
			expect(pet.model:FindFirstChild("Light")).toBe(nil)
			local again = pet:Evolve(4, { seconds = 2 })
			steps(c, 0.4)
			again:Stop()
			expect(pet.form).toBe(4)
			steps(c, 0.5)
			expect(pet.hidden).toBe(false)
		end)

		it("can be small on a back and real for a trick, whatever she weighs", function()
			local c, Critters, g = client()
			local pet = Critters.New({ line = "staticat", kg = 100000, size = 1.6 })
			pet:Place(g.CFrame.identity)
			c:Advance(0.1)
			expect(pet.height).toBe(1.6)
			pet:Resize(nil, 0.3)
			steps(c, 2)
			expect(pet.height).toBeNear(Critters.Height(100000), 0.05)
			pet:Resize(1.6, 0)
			expect(pet.height).toBe(1.6)
		end)
	end)

	describe("Critters: things on her", function()
		it("wears every coat, rank and hat, and leaves nothing behind", function()
			local c, Critters, g = client()
			local Wear = c:require(c.core.Critters.Wear)
			local pet = Critters.New({ line = "staticat", form = 4, still = true })
			pet:Place(g.CFrame.identity)
			pet:Anchor("back")
			steps(c, 0.2)
			local bare = #pet.model:GetDescendants()
			for _, coat in t.Content("Coats").List do
				pet:Coat(coat.id)
				steps(c, 0.2)
				expect(#pet.model:GetDescendants() > bare + 2).toBe(true)
			end
			pet:Coat(nil)
			for rank = 1, 9 do
				pet:Rank(rank)
				steps(c, 0.05)
			end
			pet:Rank(0)
			for hat in Wear.HATS do
				pet:Dress({ hat = hat, scarf = true })
				steps(c, 0.05)
			end
			for back in Wear.BACKS do
				pet:Dress({ back = back })
				steps(c, 0.05)
			end
			pet:Dress({})
			steps(c, 0.1)
			expect(#pet.model:GetDescendants() - (if pet.lids then 12 else 0)).toBe(bare)
			expect(problems(c)).toBe("")
		end)

		it("paints a coat over the body's own picture, and never the eyes", function()
			local c, Critters, g = client()
			local Skins = c:require(c.core.Critters.Skins)
			local ramp = Skins.ramp({
				strength = 1,
				stops = {
					{ 0, g.Color3.new(0, 0, 0) },
					{ 0.5, g.Color3.new(1, 0, 0) },
					{ 1, g.Color3.new(1, 1, 1) },
				},
			})
			local pixels = buffer.create(12)
			for i, grey in { 10, 128, 255 } do
				buffer.writeu32(pixels, (i - 1) * 4, grey * 0x010101 + 0xFF000000)
			end
			Skins.paint(pixels, 3, 0, 0, ramp)
			expect(buffer.readu32(pixels, 0)).toBe(10 * 0x010101 + 0xFF000000) -- the eye
			expect(buffer.readu8(pixels, 4)).toBeGreaterThan(250) -- the middle is red ...
			expect(buffer.readu8(pixels, 5)).toBeLessThan(8)
			expect(buffer.readu8(pixels, 9)).toBe(255) -- ... and what was white is white

			-- Two of the same share one picture; without the right to read it she keeps her own colours.
			local plain = Critters.New({ line = "budling", form = 1, coat = "frost" })
			steps(c, 0.5)
			expect(plain.looks.painted).toBe(false)
			g.game:GetService("AssetService"):SetAttribute("Pictures", "grey")
			local one = Critters.New({ line = "staticat", form = 1, coat = "frost" })
			local two = Critters.New({ line = "staticat", form = 1, coat = "frost" })
			steps(c, 1)
			expect(one.looks.painted and two.looks.painted).toBe(true)
			expect(one.mesh.TextureContent == two.mesh.TextureContent).toBe(true)
			one:Coat(nil)
			expect(one.looks.painted).toBe(false)
		end)

		it("carries what is attached, and the anchor goes with the pose", function()
			local c, Critters, g = client()
			local pet = Critters.New({ line = "staticat", kg = 160, still = true })
			pet:Place(g.CFrame.new(5, 0, 0))
			steps(c, 0.2)
			local star = g.Instance.new("Part")
			local free = pet:Attach(star, "mouth", g.CFrame.new(0, 0, -0.2))
			local anchor = pet:Anchor("mouth")
			steps(c, 0.2)
			expect((star.Position - anchor.WorldPosition).Magnitude).toBeNear(0.2, 0.02)
			expect((star.Position - g.Vector3.new(5, 2, 0)).Magnitude).toBeLessThan(4)
			free()
			expect(star.Parent).toBe(nil)
			expect(Critters.FromPart(pet.hit)).toBe(pet)
		end)

		it("is a soft, breathing egg while the body is on its way", function()
			local c, Critters, g = client()
			local meshes = Critters.World.meshes
			local get = meshes.Get
			local ready
			meshes.Get = function(self, form, light, fn)
				ready = function()
					meshes.Get = get
					local part = get(self, form, light, fn)
					if part and fn then
						fn(part)
					end
				end
				return nil
			end
			local pet = Critters.New({ line = "jellow", kg = 40 })
			pet:Place(g.CFrame.identity)
			steps(c, 0.5)
			expect(pet.mesh).toBe(nil)
			expect(pet.egg ~= nil).toBe(true)
			local shell = pet.model.Egg:GetChildren()[1]
			local low, high = 99, 0
			steps(c, 3, 60, function()
				low, high = math.min(low, shell.Size.Y), math.max(high, shell.Size.Y)
			end)
			expect(high - low).toBeGreaterThan(0.01)
			ready()
			steps(c, 0.1)
			expect(pet.mesh ~= nil).toBe(true)
			expect(pet.egg).toBe(nil)
		end)

		it("shows in a frame, still or turning", function()
			local c, Critters = client()
			local frame, pet = Critters.Portrait("staticat", 4, { turn = true, coat = "golden" })
			frame.Parent = c.playerGui
			local yaw = pet.place.LookVector
			steps(c, 1)
			expect((pet.place.LookVector - yaw).Magnitude).toBeGreaterThan(0.2)
			expect(pet.mesh:IsDescendantOf(frame)).toBe(true)
			frame:Destroy()
			expect(pet.gone).toBe(true)
			expect(#Critters.List()).toBe(0)
		end)

		it("never hands on the eyelids of a picture that was destroyed with them", function()
			local c, Critters, g = client()
			local frame, pet = Critters.Portrait("staticat", 1)
			frame.Parent = c.playerGui
			pet:Mood("sleepy")
			steps(c, 0.5)
			expect(pet.lids ~= nil).toBe(true)
			frame:Destroy()
			steps(c, 0.1)
			expect(pet.gone).toBe(true)
			local other = Critters.New({ line = "staticat", kg = 40 })
			other:Place(g.CFrame.identity)
			other:Mood("sleepy")
			steps(c, 0.5)
			expect(other.lids ~= nil).toBe(true)
			expect(problems(c)).toBe("")
		end)

		it("shows every line and form whole and large in her picture, wings and crown too", function()
			local c, Critters, g = client()
			local Picture = c:require(c.core.Critters.Picture)
			local wrong = {}
			for _, size in { g.Vector2.new(100, 100), g.Vector2.new(60, 120), g.Vector2.new(160, 80) } do
				for _, row in t.Content("Lines").List do
					for form = if size.X == size.Y then 1 else 4, 4 do
						local frame, pet = Critters.Portrait(row.id, form)
						frame.Size = g.UDim2.fromOffset(size.X, size.Y)
						frame.Parent = c.playerGui
						steps(c, 0.1)
						local name = row.id .. " " .. form .. " in " .. tostring(size)
						local narrow = math.min(1, size.X / size.Y)
						local free = 1 -- the least that ever stays free of the smaller side, on the tightest side
						for _ = 1, 9 do -- while she breathes and beats her wings
							steps(c, 0.15, 7)
							local low, high = Picture.seen(pet.portrait:Points(), frame.CurrentCamera.CFrame)
							for _, edge in { -low.X, high.X, -low.Y, high.Y } do
								free = math.min(free, (1 - edge / narrow) / 2)
							end
						end
						if free < 0.04 or free > 0.14 then
							table.insert(wrong, string.format("%s leaves %.3f", name, free))
						end
						frame:Destroy()
					end
				end
			end
			expect(table.concat(wrong, ", ")).toBe("")
		end)
	end)

	describe("Critters: on the real stage", function()
		it(
			"is heard and seen in every act, landing, meal and evolution, and the stage knows every name",
			function()
				local h = t.TestKernel.new({ systems = {} })
				local c = t.ClientHarness.new(h, h:Join())
				c:Advance(0.2)
				local g = c.globals
				local core = c.kernel.Core
				local Critters, Stage = core.Critters, core.Stage
				local heard, seen, moments = {}, {}, {}
				local play, burst, moment = Stage.Sound.Play, Stage.Fx.Burst, Stage.Moment
				Stage.Sound.Play = function(self, name, options)
					heard[name] = true
					return play(self, name, options)
				end
				Stage.Fx.Burst = function(self, name, where, options)
					seen[name] = true
					return burst(self, name, where, options)
				end
				Stage.Moment = function(name, where, options)
					moments[name] = true
					return moment(name, where, options)
				end
				for i, size in { 3, 9, 30 } do
					local pet =
						Critters.New({ line = "staticat", form = 1, size = size, still = true, own = true })
					local home = c.world.workspace.CurrentCamera.CFrame * g.CFrame.new(0, 0, -size * 3)
					pet:Place(g.CFrame.new(home.Position))
					steps(c, 0.2)
					for _, act in
						{ "sneeze", "yawn", "cheer", "pet", "bump", "trick", "tumble", "sleep", "eat" }
					do
						pet:Do(act)
						steps(c, if act == "sleep" then 12 else 2, 30)
					end
					pet:Do("jump", { seconds = 1, to = pet.place.Position, height = 4 })
					steps(c, 1.5, 30)
					pet:Do("jump", { seconds = 1, to = pet.place.Position, height = 4, show = true })
					steps(c, 1.5, 30)
					pet:Gulp()
					pet:WalkTo(pet.place.Position + g.Vector3.new(size * 3, 0, 0))
					steps(c, 2, 30)
					local handle = pet:Evolve(2, { seconds = 2, show = i == 1 })
					steps(c, 4, 30)
					expect(handle.Done).toBe(true)
					pet:Destroy()
				end
				for _, name in
					{
						"sneeze",
						"yawn",
						"cheer",
						"purr",
						"bump",
						"snore",
						"eat",
						"gulp",
						"jump",
						"land",
						"thud",
						"evolve",
					}
				do
					expect(name .. tostring(heard[name])).toBe(name .. "true")
				end
				for _, name in { "step.light", "step.heavy", "step.giant" } do
					expect(name .. tostring(heard[name])).toBe(name .. "true")
				end
				for _, name in
					{ "dust", "zzz", "hearts", "stars", "crumbs", "step", "land", "rare", "evolve" }
				do
					expect(name .. tostring(seen[name])).toBe(name .. "true")
				end
				for _, name in { "land.light", "land.heavy", "land.giant", "evolve" } do
					expect(name .. tostring(moments[name])).toBe(name .. "true")
				end
				expect(Critters.World.told).toBe(nil)
				expect(problems(c)).toBe("")
			end
		)
	end)

	describe("Critters: many", function()
		it("gives 20 a full and 12 a light body, her own first, and hides the rest", function()
			local c, Critters, g = client()
			for i = 1, 50 do
				local pet = Critters.New({ line = "staticat", kg = 60, own = i > 40 })
				pet:Place(g.CFrame.new((i % 10) * 3 - 15, 0, -(i // 10) * 4))
			end
			steps(c, 1)
			local stats = Critters.Stats()
			expect(stats.full).toBe(20)
			expect(stats.light).toBe(12)
			expect(stats.off).toBe(18)
			for _, pet in Critters.List() do
				if pet.own then
					expect(pet.level).toBe("full")
				end
			end
		end)

		it("stays in the budget of writes", function()
			local c, Critters, g = client()
			local lines = t.Content("Lines").List
			local pets = {}
			for i = 1, 32 do
				local pet = Critters.New({ line = lines[i].id, form = i % 3 + 1, size = 3 })
				pet:Place(g.CFrame.new((i % 8) * 5 - 18, 0, -(i // 8) * 7))
				pets[i] = pet
			end
			steps(c, 1)
			Critters.Stats()
			steps(c, 2, 60, function()
				for i, pet in pets do
					if not pet.goal then
						pet:WalkTo(pet.place.Position + g.Vector3.new(math.sin(i) * 9, 0, math.cos(i) * 9))
					end
				end
			end)
			local stats = Critters.Stats()
			local writes, sizes = stats.writes / 120, stats.sizes / 120
			expect(stats.full + stats.light).toBe(32)
			expect(writes).toBeLessThan(180) -- 105 when this was written
			expect(sizes).toBeLessThan(14) -- 8
		end)

		it("leaves no part, connection or table behind after 100 lives", function()
			local c, Critters, g = client()
			local function life(count)
				for i = 1, count do
					local pet = Critters.New({
						line = "staticat",
						kg = 60,
						coat = if i % 2 == 0 then "thunder" else nil,
						rank = i % 10,
						outfit = { scarf = true, hat = "crown" },
					})
					pet:Place(g.CFrame.identity)
					pet:Do("cheer")
					pet:Anchor("head")
					c:Advance(1 / 30)
					pet:Destroy()
				end
			end
			life(5)
			steps(c, 0.5)
			local folder = Critters.World.folder
			expect(#folder:GetDescendants()).toBe(0)
			t.Collect()
			local before = gcinfo()
			life(100)
			steps(c, 0.5)
			expect(#folder:GetDescendants()).toBe(0)
			expect(#Critters.List()).toBe(0)
			t.Collect()
			expect(gcinfo() - before).toBeLessThan(900)
			Critters.Detach()
			expect(folder.Parent).toBe(nil)
		end)
	end)
end
