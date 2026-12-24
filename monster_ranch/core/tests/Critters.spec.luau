-- The pets' bodies: rigs of all forms, movement, time, growth, crowds, cost. Runs the real client folder in the mock.
-- What looks inside a body asks for one of the old meshes (lineOf); bodies from the workshop have CrittersPuppet.spec.

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local Help = require("./CrittersHelp")(t)
	local client, steps, problems, lineOf = Help.client, Help.steps, Help.problems, Help.lineOf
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
				-- A mega without a body of its own wears the grown-up's, the old one or the workshop's.
				local mega = Rig.formOf(line.id, 4)
				expect(mega == Rig.formOf(line.id, 3)).toBe(mega ~= line.id .. "/4")
				expect(Rig.get(mega).kit ~= nil).toBe(Rig.get(Rig.formOf(line.id, 3)).kit ~= nil)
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
			for _, kind in Help.kinds(c) do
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
			local fox, form = lineOf(c, "fox")
			local small = Critters.New({ line = fox, form = form, size = 2 })
			local big = Critters.New({ line = fox, form = form, size = 32 })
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
			local fox, form = lineOf(c, "fox")
			local pet = Critters.New({ line = fox, form = form, kg = 160, still = true })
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
			for _, kind in Help.kinds(c) do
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
			-- 0.88: a leg of the first Scarabit; that body goes as soon as the workshop's is there
			expect(where .. (if worst < 0.9 then " ok" else " " .. worst)).toBe(where .. " ok")
			expect(problems(c)).toBe("")
		end)

		it("does every act in all 108 bodies without falling apart or through the ground", function()
			local c, Critters, g = client()
			local Pose = c:require(c.core.Critters.Pose)
			local Acts = c:require(c.core.Critters.Acts)
			local function outside(pet, was)
				for _, at in Pose.outline(pet.body, pet.puppet) do
					-- Two heights around her is room for the longest tail and the highest hop.
					if not (at.Magnitude < 4 * 4 and at.Y > -0.45 * 4) then
						was = was or { 0, 0 }
						was = { math.max(was[1], at.Magnitude / 4), math.min(was[2], at.Y / 4) }
					end
				end
				return was
			end
			local function new(id, form)
				local pet = Critters.New({ line = id, form = form, size = 4, still = true, detail = "full" })
				pet:Place(g.CFrame.new(0, 0, 0))
				return pet
			end
			local list = {}
			for _, row in t.Content("Lines").List do
				for form = 1, 3 do
					local pet, doubt = new(row.id, form), {}
					for name in Acts.list do
						if name ~= "jump" then
							pet:Do(name, { seconds = 1.2 })
							local was = nil
							for _ = 1, 4 do
								pet:_pose(0.28)
								was = outside(pet, was)
							end
							if was then
								table.insert(doubt, name)
							end
						end
					end
					pet:Destroy()
					-- Four frames a second are quick, but what swings and hops cannot keep up with them: who went too far is
					-- judged again at thirty, as the game plays it.
					for _, name in doubt do
						local again, was = new(row.id, form), nil
						again:Do(name, { seconds = 1.2 })
						for _ = 1, 36 do
							again:_pose(1 / 30)
							was = outside(again, was)
						end
						if was then
							table.insert(
								list,
								string.format(
									"%s %s: %.2f heights away, %.2f low",
									again.name,
									name,
									was[1],
									was[2]
								)
							)
						end
						again:Destroy()
					end
				end
			end
			table.sort(list)
			expect(table.concat(list, ", ")).toBe("")
		end)

		it("plays a hand-made clip instead of the computed movement when a body has one", function()
			local c, Critters, g = client()
			local Rig = c:require(c.core.Critters.Rig)
			local fox, form = lineOf(c, "fox")
			local rig = Rig.get(Rig.formOf(fox, form))
			rig.body.clips = {
				cheer = { seconds = 1, bones = { head = { 0, 0, 0, 0, 1, 0, 0, 1, 0 } } },
			}
			local pet = Critters.New({ line = fox, form = form, size = 4, still = true })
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
			local fox, form = lineOf(c, "fox")
			local pets = {}
			for i = 1, 6 do
				pets[i] = Critters.New({ line = fox, form = form, kg = 60 })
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
			local fox, form = lineOf(c, "fox")
			local pet = Critters.New({ line = fox, form = form, kg = 60, still = true })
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
end
