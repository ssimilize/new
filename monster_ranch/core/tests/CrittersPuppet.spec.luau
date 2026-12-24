-- Pets whose bodies come from the workshop (Content.pets): the same promises as every other pet, kept by another body.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
		local Critters = c:require(c.core.Critters)
		Critters.Attach({
			Steps = c:require(c.core.Steps).new(),
			Prefs = { Quality = 3, Motion = true, Effects = true },
			Core = {},
			Player = c.localPlayer,
		})
		c.world.workspace.CurrentCamera.CFrame = c.globals.CFrame.new(0, 3, 22)
		return c, Critters, c.globals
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
	-- The skinned part's own bone as the engine would place it, in studs from where she stands.
	local function boneOf(pet, name: string): any
		local bone = pet.mesh:FindFirstChild(name, true)
		local cf = bone.CFrame * bone.Transform
		local up = bone.Parent
		while up ~= pet.mesh do
			cf = up.CFrame * up.Transform * cf
			up = up.Parent
		end
		return pet.place:Inverse() * pet.mesh.CFrame * cf
	end
	-- Every line that has a body of this kind.
	local function lines(c): { string }
		local out = {}
		for _, line in c.globals.game:GetService("ReplicatedStorage").Content.pets:GetChildren() do
			table.insert(out, line.Name)
		end
		table.sort(out)
		return out
	end
	local function drawn(pet, name: string): boolean
		local one = pet.mesh:FindFirstChild(name, true)
		local solver = pet.puppet.solver
		if one and solver.hold then -- it hangs on the bone in which it waits: drawn is what lies on the face
			local face = boneOf(pet, solver.parent[name]) * (solver.offset[name] * pet.body.k)
			return (boneOf(pet, name).Position - face).Magnitude < 0.05 * pet.height
		end
		return one ~= nil and one.Transform.Position.Magnitude < 0.05 * pet.height
	end

	describe("Critters: bodies from the workshop", function()
		it("may be taken away in the very frame in which she arrives", function()
			local c, Critters, G = client()
			local gone = 0
			for index = 1, 5 do -- one after the other: only the player's own pet near the camera moves in every frame
				local pet = Critters.New({ line = "staticat", form = 1, size = 5, own = true })
				pet:Place(G.CFrame.new(0, 0, 0))
				steps(c, 0.5)
				pet:LookAt(pet.place.Position + G.Vector3.new(0, 0, 9)) -- as a twin does who runs to her sister
				pet:WalkTo(G.Vector3.new(0, 0, 8 + index * 0.13), { speed = 16 }):Then(function()
					pet:Destroy()
					gone += 1
				end)
				steps(c, 2.5)
			end
			expect(gone).toBe(5)
			expect(problems(c)).toBe("")
		end)

		it(
			"every line has three forms and an egg, a mega or her adult in its place, and all marks where a pet has them",
			function()
				local c = client()
				local Rig = c:require(c.core.Critters.Rig)
				local Shapes = c:require(c.core.Critters.Shapes)
				for _, line in lines(c) do
					expect(Shapes.rig(line, "egg") ~= nil).toBe(true)
					for form = 1, 4 do
						local rig = Rig.get(Rig.formOf(line, form))
						local own = form < 4 or Shapes.rig(line, "4") ~= nil
						expect(rig.kit.stage).toBe(tostring(if own then form else 3))
						expect(#rig.eyes).toBe(2)
						local marks = rig.marks
						expect(marks.head.at.Y > marks.mouth.at.Y).toBe(true)
						expect(marks.mouth.at.Z < marks.back.at.Z).toBe(true)
						expect(marks.eyes.at.Y > marks.mouth.at.Y).toBe(true)
						expect(rig.speeds[2] > 2 * rig.speeds[1]).toBe(true)
					end
				end
			end
		)

		it(
			"the head's bone goes with the head's anchor, at every size and in the middle of a squash",
			function()
				local c, Critters, g = client()
				local pet = Critters.New({ line = "staticat", form = 1, size = 4, still = true })
				pet:Place(g.CFrame.new(3, 1, 0))
				steps(c, 1)
				local rig = pet.rig
				for _, height in { 4, 9 } do
					pet:Resize(height, 0.2)
					steps(c, 1)
					for _, squash in { 0, 0.3 } do
						pet:Squash(squash)
						steps(c, 0.08)
						local anchor = pet.place:PointToObjectSpace(pet:Anchor("head").WorldPosition)
						local bone = boneOf(pet, "head")
						local reach = rig.marks.head.at - rig.p[rig.index.head]
						local shape = pet.body.scale * pet.body.k
						local at = bone * (reach * shape)
						expect((at - anchor).Magnitude / height).toBeLessThan(0.03)
					end
				end
				expect(problems(c)).toBe("")
			end
		)

		it(
			"lies flat as a pancake or gets long and thin while somebody says so, and trails its tail",
			function()
				local c, Critters, g = client()
				local pet = Critters.New({ line = "staticat", form = 1, size = 4, still = true })
				pet:Place(g.CFrame.new(3, 1, 0))
				steps(c, 1)
				local function look(press: number?): (number, number)
					pet.press = press
					pet.now = true
					steps(c, 0.1)
					return pet.body.scale.Y, pet.body.scale.X
				end
				local flat, wide = look(0.1)
				expect(flat < 0.16 and flat > 0.05).toBe(true)
				expect(wide > 1.8 and wide < 2.3).toBe(true)
				local long, thin = look(2)
				expect(long > 1.8 and thin < 0.8).toBe(true)
				expect(math.abs(look(nil) - 1) < 0.1).toBe(true)
				pet:Trail(1)
				steps(c, 1)
				expect(pet.puppet.trail).toBe(1)
				pet:Trail(nil)
				steps(c, 1)
				expect(pet.puppet.trail).toBe(0)
				expect(problems(c)).toBe("")
			end
		)

		it("keeps the foot on the spot while it stands on it, walking and running", function()
			for _, speed in { "walk", "run" } do
				local c, Critters, g = client()
				local pet = Critters.New({ line = "staticat", form = 1, size = 4, still = true })
				pet:Place(g.CFrame.new(0, 0, 14))
				c:Advance(0.2)
				pet:WalkTo(g.Vector3.new(0, 0, -300), { speed = speed })
				local camera = c.world.workspace.CurrentCamera
				local function beside() -- near enough to be posed every frame
					camera.CFrame = pet.place * g.CFrame.new(0, 2, 9)
				end
				steps(c, 2, 60, beside)
				local slid, walked, stood, last = 0, 0, 0, {}
				local solver = pet.puppet.solver
				steps(c, 2, 60, function()
					for name, foot in { FL = "armL3", FR = "armR3", HL = "legL3", HR = "legR3" } do
						local at = pet.place * boneOf(pet, foot).Position
						local low = at.Y < (solver.at[foot].Y + 0.012) * pet.height
						if low and last[name] then
							local d = at - last[name]
							slid += math.sqrt(d.X * d.X + d.Z * d.Z)
							stood += 1
						end
						last[name] = if low then at else nil
					end
					walked += pet.speed / 60
					beside()
				end)
				expect(stood > 60).toBe(true)
				expect(slid / (walked * stood / 120)).toBeLessThan(0.2)
			end
		end)

		it("takes slower steps the bigger she is", function()
			local c, Critters, g = client()
			local count = {}
			local cue = Critters.World.Cue
			Critters.World.Cue = function(self, name, critter, ...)
				if name == "step" then
					count[critter] = (count[critter] or 0) + 1
				end
				return cue(self, name, critter, ...)
			end
			local small = Critters.New({ line = "staticat", form = 1, size = 2 })
			local big = Critters.New({ line = "staticat", form = 1, size = 32 })
			small:WalkTo(g.Vector3.new(0, 0, -400))
			big:WalkTo(g.Vector3.new(0, 0, -400))
			steps(c, 6)
			expect(count[small] / count[big]).toBeGreaterThan(3)
			expect(count[small] / count[big]).toBeLessThan(6.5)
		end)

		it("crouches first, is long in the air, is flat after the landing and stands up again", function()
			local c, Critters, g = client()
			local pet = Critters.New({ line = "staticat", kg = 160, still = true })
			pet:Place(g.CFrame.new(0, 0, 10))
			steps(c, 1)
			local function top(): number
				return (pet:Anchor("head").WorldPosition.Y - pet.place.Position.Y) / pet.height
			end
			local rest = top()
			local crouched, flat = 9, 9
			pet:Do("jump", { seconds = 1.4, crouch = 0.5, to = g.Vector3.zero, height = 6 })
			steps(c, 0.5, 60, function()
				crouched = math.min(crouched, top())
			end)
			steps(c, 0.9)
			expect(pet.place.Position.Magnitude).toBeLessThan(0.01)
			steps(c, 0.4, 60, function()
				flat = math.min(flat, top())
			end)
			expect(crouched / rest).toBeLessThan(0.9)
			expect(flat / rest).toBeLessThan(0.85)
			steps(c, 3)
			expect(top() / rest).toBeNear(1, 0.05)
		end)

		it("does every act without a jump cut in a bone, and ends every one standing on her feet", function()
			local c, Critters, g = client()
			local Acts = c:require(c.core.Critters.Acts)
			local names = {}
			for name in Acts.list do
				table.insert(names, name)
			end
			table.sort(names)
			local wrong = {}
			local pet = Critters.New({ line = "staticat", form = 1, size = 3, still = true })
			pet:Place(g.CFrame.new(0, 0, 0))
			steps(c, 1)
			c.world.workspace.CurrentCamera.CFrame = g.CFrame.new(0, 2, 9) -- near: posed every frame
			local solver = pet.puppet.solver
			for _, name in names do
				local before
				pet:Do(name, { seconds = if name == "jump" then 1 else nil, to = g.Vector3.zero, height = 3 })
				steps(c, 0.7, 60, function()
					local now = solver.M.head
					local back = pet.puppet.back * now
					if before then
						local turned = (back.LookVector - before.LookVector).Magnitude
						local moved = (back.Position - before.Position).Magnitude
						if turned > 0.8 or moved > 0.3 then
							wrong[string.format("%s %.2f %.2f", name, turned, moved)] = true
						end
					end
					before = back
				end)
				pet:Stop()
				steps(c, 1.2)
				local low = math.huge
				for _, at in pet.puppet:Outline() do
					low = math.min(low, at.Y)
				end
				if math.abs(low) > 0.1 * pet.height then
					wrong[string.format("%s ends at %.2f", name, low)] = true
				end
			end
			local list = {}
			for what in wrong do
				table.insert(list, what)
			end
			table.sort(list)
			expect(table.concat(list, ", ")).toBe("")
			expect(problems(c)).toBe("")
		end)

		it("breathes, blinks, sleeps with shut eyes and opens her mouth for a star", function()
			local c, Critters, g = client()
			local pet = Critters.New({ line = "staticat", form = 1, size = 4, still = true })
			pet:Place(g.CFrame.identity)
			steps(c, 1)
			local low, high, shut = math.huge, -math.huge, false
			steps(c, 7, 60, function()
				local y = boneOf(pet, "chest").Y
				low, high = math.min(low, y), math.max(high, y)
				shut = shut or not drawn(pet, "openL")
			end)
			expect((high - low) / pet.height).toBeGreaterThan(0.002)
			expect(shut).toBe(true)
			pet:Do("sleep")
			steps(c, 4)
			expect(drawn(pet, "openL")).toBe(false)
			expect(drawn(pet, "openR")).toBe(false)
			pet:Stop()
			steps(c, 2)
			pet:Do("eat", { from = g.Vector3.new(0, 3, -4) })
			steps(c, 0.5)
			local open = false
			pet:Gulp()
			steps(c, 0.3, 60, function()
				open = open or drawn(pet, "mOpen") or drawn(pet, "mShout")
			end)
			expect(open).toBe(true)
			expect(problems(c)).toBe("")
		end)

		it("keeps the faces nobody sees in the bone the rig names: a toad has them in its belly", function()
			local c, Critters, g = client()
			local Shapes = c:require(c.core.Critters.Shapes)
			local seen = 0
			for _, line in lines(c) do
				if Shapes.rig(line, "1").hold then
					seen += 1
					for form = 1, 3 do
						local pet = Critters.New({ line = line, form = form, size = 4, still = true })
						pet:Place(g.CFrame.new(3, 0, 5) * g.CFrame.Angles(0, 1, 0))
						steps(c, 1.2, 30) -- out of the egg: while she wobbles nothing hangs exactly where it was drawn
						for _, act in { "cheer", "sleep" } do
							pet:Do(act)
							local solver, far, faces = pet.puppet.solver, 0, {}
							local unposed = 0
							steps(c, 2.5, 30, function()
								-- A body that came at the end of this frame: the next one poses it before it is drawn, and no later.
								unposed = if pet.fresh then unposed + 1 else 0
								expect(unposed <= 1).toBe(true)
								if pet.fresh then
									return
								end
								local keeper, mouths = boneOf(pet, solver.hold), 0
								for name, hide in solver.hide do
									if drawn(pet, name) then
										mouths += if name:sub(1, 1) == "m" then 1 else 0
										faces[name] = true
									elseif pet.mesh:FindFirstChild(name, true) then
										local off = boneOf(pet, name).Position - keeper * (hide * pet.body.k)
										far = math.max(far, off.Magnitude / pet.height)
									end
								end
								expect(mouths).toBe(1)
							end)
							expect(far).toBeLessThan(0.02)
							expect(next(faces) ~= nil).toBe(true)
							pet:Stop()
						end
						pet:Destroy()
					end
				end
			end
			expect(seen).toBeGreaterThan(0)
			expect(problems(c)).toBe("")
		end)

		it(
			"has glass that stays glass: seen through again after she was hidden, and without a shadow",
			function()
				local c, Critters, g = client()
				local Shapes = c:require(c.core.Critters.Shapes)
				for _, line in lines(c) do
					local clear = Shapes.rig(line, "1").clear
					if clear then
						local pet = Critters.New({ line = line, form = 1, size = 4, own = true })
						pet:Place(g.CFrame.new(0, 0, 0))
						steps(c, 1)
						local function check()
							for _, one in pet.puppet.parts do
								expect(one.part.Transparency).toBe(clear[one.name] or 0)
								if clear[one.name] then
									expect(one.part.CastShadow).toBe(false)
								end
							end
						end
						check()
						pet.puppet:Hide(true)
						for _, one in pet.puppet.parts do
							expect(one.part.Transparency).toBe(1)
						end
						pet.puppet:Hide(false)
						pet.puppet:Shadow(true)
						check()
						pet:Destroy()
					end
				end
				expect(problems(c)).toBe("")
			end
		)

		it("lays a long body behind the head again when she is put back a step", function()
			local c, Critters, g = client()
			local Pose = c:require(c.core.Critters.Pose)
			for _, line in { "wyrmlet", "gulperling" } do
				local pet = Critters.New({ line = line, form = 2, size = 4, still = true, detail = "full" })
				local at = g.CFrame.new(0, 0, 0)
				pet:Place(at)
				steps(c, 1)
				local function tail(): number -- how far she reaches behind her head, in heights
					local head, most = pet:Anchor("head").WorldPosition, 0
					for _, p in Pose.outline(pet.body, pet.puppet) do
						most = math.max(most, (head - p):Dot(at.LookVector) / 4)
					end
					return most
				end
				local rest = tail()
				for _, back in { 3, 5, 8 } do
					pet:WalkTo((at * g.CFrame.new(0, 0, -back)).Position)
					steps(c, 1.2)
					pet:Stop()
					pet:Place(at)
					steps(c, 0.6)
					expect(tail() > rest * 0.8).toBe(true) -- it lay through her own face: 0.9 instead of 2.3
				end
				pet:Destroy()
			end
			expect(problems(c)).toBe("")
		end)

		it("looks at what she is told to look at", function()
			local c, Critters, g = client()
			local pet = Critters.New({ line = "staticat", form = 1, size = 4, still = true })
			pet:Place(g.CFrame.identity)
			local seen = {}
			for _, x in { -12, 12 } do
				pet:LookAt(g.Vector3.new(x, 3, -12))
				steps(c, 2)
				table.insert(seen, boneOf(pet, "head").LookVector.X)
			end
			expect(seen[1]).toBeLessThan(-0.15)
			expect(seen[2]).toBeGreaterThan(0.15)
		end)

		it("evolves into every form of her line, up to the mega", function()
			local c, Critters, g = client()
			local Rig = c:require(c.core.Critters.Rig)
			for _, line in lines(c) do
				local pet = Critters.New({ line = line, kg = 20, still = true })
				pet:Place(g.CFrame.identity)
				steps(c, 1)
				for form = 2, 4 do
					local handle = pet:Evolve(form, { seconds = 2 })
					steps(c, 6)
					expect(handle.Done).toBe(true)
					expect(pet.name).toBe(Rig.formOf(line, form))
					expect(pet.mesh ~= nil and pet.egg == nil).toBe(true)
				end
				pet:Destroy()
			end
			expect(problems(c)).toBe("")
		end)

		it("moves the far copy with fewer drawings, and a coat on both", function()
			local c, Critters, g = client()
			for _, level in { "full", "light" } do
				local pet =
					Critters.New({ line = "staticat", form = 1, size = 4, detail = level, coat = "frost" })
				pet:Place(g.CFrame.identity)
				steps(c, 1)
				expect(pet.looks.painted).toBe(true)
				pet:Mood("sad")
				pet:Do("sneeze")
				steps(c, 2, 30, function()
					local mouths = 0
					for _, name in { "mSmile", "mOpen", "mSad", "mOh", "mShout", "mChew" } do
						if drawn(pet, name) then
							mouths += 1
						end
					end
					expect(mouths).toBe(1)
				end)
				pet:Destroy()
			end
			expect(problems(c)).toBe("")
		end)

		it("looks up at who flies, and forgets it afterwards", function()
			local c, Critters, g = client()
			local pets = {}
			for i = 1, 6 do
				pets[i] = Critters.New({ line = "staticat", form = 1, size = 4, still = true })
				pets[i]:Place(g.CFrame.new(i * 6 - 21, 0, 0))
			end
			steps(c, 1, 20)
			local up = 0
			local flyer = g.Vector3.new(0, 60, -40)
			local function where()
				return flyer
			end
			Critters.Watch("me", where)
			steps(c, 1.2, 20)
			for _, pet in pets do
				up += if pet.seen == where then 1 else 0
			end
			expect(up >= 4).toBe(true)
			Critters.Watch("me", nil)
			steps(c, 6, 20)
			for _, pet in pets do
				expect(pet.seen ~= where).toBe(true)
			end
			expect(problems(c)).toBe("")
		end)

		it("has her next body ready before she needs it", function()
			local c, Critters, g = client()
			local pet = Critters.New({ line = "staticat", kg = 40, own = true })
			pet:Place(g.CFrame.identity)
			steps(c, 1, 20)
			local meshes = Critters.World.meshes
			expect(meshes:Has("staticat/1", false)).toBe(true)
			expect(meshes:Has("staticat/2", false)).toBe(false)
			pet:Grow(70)
			steps(c, 2, 20)
			expect(pet.form).toBe(1)
			expect(meshes:Has("staticat/2", false)).toBe(true)
		end)

		it("lets go of bodies nobody wears, but not of the last ten and never of one that is worn", function()
			local c, Critters, g = client()
			local pet = Critters.New({ line = "staticat", form = 1, size = 4, own = true, still = true })
			pet:Place(g.CFrame.identity)
			steps(c, 1, 20)
			local meshes = Critters.World.meshes
			local gone = 0
			for i = 1, 14 do
				meshes.ready["old" .. i] = {
					parts = {},
					Destroy = function()
						gone += 1
					end,
				}
				meshes.asked["old" .. i] = c.globals.os.clock() - 500 - i
			end
			steps(c, 75, 4)
			-- 15 are spare with her light copy, which came later than the old ones: ten stay.
			expect(gone).toBe(5)
			expect(meshes.ready[pet.name] ~= nil and pet.mesh ~= nil).toBe(true)
			expect(meshes.ready.old14).toBeNil()
		end)

		it("leaves no part, connection or table behind after ten rounds", function()
			local c, Critters, g = client()
			local function round()
				local pet = Critters.New({ line = "staticat", form = 1, size = 4, coat = "frost" })
				pet:Place(g.CFrame.identity)
				steps(c, 0.4, 20)
				pet:Do("cheer")
				pet:Evolve(2, { seconds = 1 })
				steps(c, 2.5, 20)
				pet:Destroy()
				steps(c, 0.2, 20)
			end
			round()
			round()
			local before = #c.world.workspace:GetDescendants()
			for _ = 1, 10 do
				round()
			end
			expect(#c.world.workspace:GetDescendants() <= before).toBe(true)
			expect(#Critters.List()).toBe(0)
			local Shapes = c:require(c.core.Critters.Shapes)
			local live = Shapes.Live
			Critters.World.meshes:Destroy()
			expect(Shapes.Live <= live and Shapes.Live == 0).toBe(true)
		end)
	end)
end
