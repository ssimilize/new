-- His face and his limbs: nothing but a lid ever lies on his eyes, his legs hold together, and asleep he is in nobody's way.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Vector3, CFrame = t.Roblox.Vector3, t.Roblox.CFrame
	local Umble, Pose = t.Shared("Walk", "Umble"), t.Shared("Walk", "Pose")
	local Recipes = t.Package("Craft.Recipes")
	local Kit = t.Shared("Walk", "Kit")
	local r, V = Umble.EYE.r, Vector3.new

	-- Places all over the triangles of a piece, in its own frame.
	local function skin(name: string, near: number?): { any }
		local list = {}
		local recipe = Kit["toon/" .. name]
		local make = if type(recipe) == "function" then recipe else recipe.make
		for _, one in Recipes.compute({ name = "toon/" .. name, world = "toon", make = make }).pieces do
			local m = one.mesh
			local v, f, mid = m.vertices, m.face, m.centre
			for i = 1, #f, 3 do
				local p = {}
				for k = 0, 2 do
					local n = f[i + k] * 3 - 2
					p[k + 1] = Vector3.new(v[n] + mid[1], v[n + 1] + mid[2], v[n + 2] + mid[3])
				end
				local middle = (p[1] + p[2] + p[3]) / 3
				local eye = Umble.EYE
				if
					near
					and (V(math.abs(middle.X), middle.Y, math.max(middle.Z, eye.z)) - V(
							eye.x,
							eye.y,
							eye.z
						)).Magnitude
						> near
				then
					continue -- the back of his head
				end
				for a = 0, 3 do
					for b = 0, 3 - a do
						table.insert(list, p[1] * (a / 3) + p[2] * (b / 3) + p[3] * ((3 - a - b) / 3))
					end
				end
			end
		end
		return list
	end

	-- How many of them lie on the ball or before it inside the slit between the lids (degrees), seen from straight ahead.
	local function through(list: { any }, at: any, eye: any, slit: { number }): number
		local back, count = eye:Inverse() * at, 0
		for _, p in list do
			local q = back * p
			local far = q.Magnitude
			local turn = math.deg(math.atan2(q.Y, q.Z))
			if
				turn < slit[1] - 2
				and turn > slit[2] + 2
				and math.abs(q.X) < far * 0.95
				and far > r * 0.97
				and far < r * 1.1
			then
				count += 1
			elseif q.Z > 0 and far > r and math.sqrt(q.X ^ 2 + q.Y ^ 2) < r * 0.9 then
				local up = math.deg(math.asin(math.clamp(q.Y / r, -1, 1)))
				count += if up < slit[1] - 2 and up > slit[2] + 2 then 1 else 0
			end
		end
		return count
	end

	describe("The face of the one underneath", function()
		it("no skin lies on his eyes, whatever face he makes and however far the lids are", function()
			local head, jaw, crown, nose =
				skin("umble_head", 16), skin("umble_jaw"), skin("umble_crown", 16), skin("umble_nose")
			local brow = { _l = skin("umble_brow_l"), _r = skin("umble_brow_r") }
			local ear = { _l = skin("umble_ear_l"), _r = skin("umble_ear_r") }
			local lid, low = skin("umble_lid"), skin("umble_low")
			local bad = {}
			for name in Umble.FACES do
				for _, shut in { 0, 0.6 } do
					local face = Umble.face(name)
					face.lid, face.nose = shut, 1 - shut
					local at = Umble.parts(face)
					for _, side in { 1, -1 } do
						local s = if side == 1 then "_l" else "_r"
						local eye, slit = Umble.eye(side), Umble.open(face, side)
						local function look(what, list, place)
							local n = through(list, place, eye, slit)
							if n > 0 then
								table.insert(
									bad,
									string.format("%s lid %.1f%s: %s %d", name, shut, s, what, n)
								)
							end
						end
						look("head", head, CFrame.new())
						look("crown", crown, CFrame.new())
						look("jaw", jaw, at.jaw)
						look("nose", nose, at.nose)
						look("brow", brow[s], at["brow" .. s])
						for _, flap in { -14, 30 } do -- as far as Giant lets them swing
							look("ear " .. flap, ear[s], Umble.ear(side, flap, 0))
						end
						for what, list in { lid = lid, low = low } do -- and the ball does not come through its lids
							for _, p in list do
								local q = eye:Inverse() * at[what .. s] * p
								if q.Z > 0 and q.Magnitude < r * 0.99 then
									table.insert(bad, name .. " the ball through " .. what .. s)
									break
								end
							end
						end
					end
				end
			end
			expect(table.concat(bad, "\n")).toBe("")
		end)

		it("goes from one face to the next without a jump", function()
			local face = Umble.face("asleep")
			for _ = 1, 60 do
				Umble.blend(face, Umble.FACES.yawn, 0.2)
			end
			expect(math.abs(face.jaw - Umble.FACES.yawn.jaw) < 0.1).toBe(true)
			expect(Umble.FACES.asleep.jaw).toBe(0)
		end)
	end)

	describe("His limbs", function()
		it("bend at elbow and knee and always end at the ankle", function()
			local way = Vector3.new(0, 0, 1)
			for _, fore in { true, false } do
				for step = -14, 14, 7 do
					for _, high in { 12, 25, 37 } do
						local hip, ankle = Vector3.new(0, high, 0), Vector3.new(0, 0, step)
						local upper, lower = Pose.leg(hip, ankle, way, fore)
						expect((upper.Position - hip).Magnitude < 0.01).toBe(true)
						expect((upper * Vector3.new(0, -Pose.BONE, 0) - lower.Position).Magnitude < 0.05).toBe(
							true
						)
						expect((lower * Vector3.new(0, -Pose.BONE, 0) - ankle).Magnitude < 0.05).toBe(true)
						local knee = lower.Position - (hip + ankle) / 2
						expect((knee.Z < 0) == fore).toBe(true)
					end
				end
			end
		end)

		it("asleep he leaves the gate free, and the cushions beside it", function()
			local function flat()
				return 0
			end
			local parts = {
				head = skin("umble_head"),
				jaw = skin("umble_jaw"),
				ear_l = skin("umble_ear_l"),
				paw1 = skin("umble_foot"),
				neck = skin("umble_neck"),
			}
			for _, edge in { 34, 48 } do
				for _, now in { 0, 2 } do
					local pose = Pose.rest(edge, now, flat)
					for name, list in parts do
						local at = if name == "jaw" then pose.head else pose[name]
						local most = -math.huge
						for _, p in list do
							most = math.max(most, (at * p).X)
						end
						if most > -7 then
							error(string.format("%s reaches x = %.1f at edge %d", name, most, edge))
						end
					end
				end
			end
		end)
	end)
end
