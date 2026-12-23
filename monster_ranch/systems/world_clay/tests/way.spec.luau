--[[
	Nothing in the way of the flyer. For the next world copy this file and change the lines up to FREE.
	Measured from all eight ranches, with one client: Stack:Clear() between two ways builds everything anew, because moments
	make room for themselves among the islands.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local PACK, PLACE = "world_clay", 3
	-- Hollow or moving: these have a case of their own.
	local OWN = {
		["clay/zoetrope"] = true,
		["clay/hop_1"] = true,
		["clay/hop_2"] = true,
		["clay/hop_3"] = true,
		["clay/hop_4"] = true,
		["clay/snail"] = true,
		["clay/llama"] = true,
		["clay/owl"] = true,
		["clay/pots"] = true,
		["clay/pin"] = true,
		["clay/dillo"] = true,
		["clay/dillo_ball"] = true,
		["clay/hand"] = true,
		["clay/thumb"] = true,
		["clay/clod"] = true,
		["clay/splat"] = true,
		["clay/goat"] = true,
		["clay/goat_throw"] = true,
		["clay/face_1"] = true,
		["clay/face_2"] = true,
		["clay/face_3"] = true,
		["clay/mound_1"] = true,
		["clay/mound_2"] = true,
		["clay/mound_3"] = true,
	}
	-- 1 or 2: which of the two moments in each act.
	local function choose(c, which: number)
		c:require(c.systems:FindFirstChild("WorldClay").Moments).Force = which
	end
	local FREE = 22 -- studs around the way

	local function client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { clients = { PACK } })
		c.kernel.Prefs.Auto(false)
		c.kernel.Prefs.Quality(3)
		local Sky = c:require(c.world.game:GetService("ReplicatedStorage").Content.Sky)
		return c, c.kernel.Core.World.Stack, Sky
	end
	local function flight(Sky, slot: number, top: number)
		local plot = Sky.plot(slot)
		local C = t.Roblox.CFrame.new
		return Sky.way({
			from = (plot * C(20, 6, -34)).Position,
			to = (plot * C(38, 1, 2)).Position,
			top = top,
		})
	end
	-- Until body and moments of the place stand.
	local function stand(c, Stack)
		for _ = 1, 400 do
			c.world:Frame(1 / 60)
			local layers = Stack._rows[PLACE] and Stack._rows[PLACE].layers
			if layers and layers.moments and layers.moments.state == "full" and Stack:Ready(PLACE) then
				return
			end
		end
		error("the place was not built in 400 frames")
	end
	local function parts(thing): { any }
		if thing:IsA("BasePart") then
			return { thing }
		end
		local out = {}
		for _, one in thing:GetDescendants() do
			if one:IsA("BasePart") then
				table.insert(out, one)
			end
		end
		return out
	end

	describe(PACK .. ", the way", function()
		for which = 1, 2 do
			it("is free for 22 studs around, from every ranch, moments " .. which, function()
				local c, Stack, Sky = client()
				choose(c, which)
				local bad = {}
				for slot = 1, 8 do
					local way = flight(Sky, slot, PLACE + 1.4)
					Stack:Clear()
					Stack:On(way)
					Stack:Show(PLACE - 0.99, 0)
					stand(c, Stack)
					local from, till = way:Crossing(PLACE) or 0.6, way:Crossing(PLACE + 1)
					local spots = {}
					for at = from + 0.1, till - 0.1, 0.05 do
						table.insert(spots, way:Up(at).Position)
					end
					local worst, who = math.huge, "nobody"
					for _, name in { "body", "moments" } do
						for _, record in Stack._rows[PLACE].layers[name].things do
							local thing = record.instance
							if not thing or (name == "moments" and OWN[thing.Name]) then
								continue
							end
							for _, part in parts(thing) do
								local cframe, half = part.CFrame, part.Size / 2
								local middle, reach = cframe.Position, half.Magnitude + FREE + 20
								for index, spot in spots do
									local x, y, z = spot.X - middle.X, spot.Y - middle.Y, spot.Z - middle.Z
									if x * x + y * y + z * z < reach * reach then
										-- How far is the spot from the box of the part?
										local p = cframe:PointToObjectSpace(spot)
										local dx = math.max(0, math.abs(p.X) - half.X)
										local dy = math.max(0, math.abs(p.Y) - half.Y)
										local dz = math.max(0, math.abs(p.Z) - half.Z)
										local far = math.sqrt(dx * dx + dy * dy + dz * dz)
										if far < worst then
											worst = far
											who = string.format(
												"%s at %.2f s",
												thing.Name,
												from + 0.1 + (index - 1) * 0.05
											)
										end
									end
								end
							end
						end
					end
					if worst < FREE then
						table.insert(bad, string.format("ranch %d: %.0f studs (%s)", slot, worst, who))
					end
				end
				expect(table.concat(bad, "; ")).toBe("")
				expect(table.concat(c:Problems(), "; ")).toBe("")
			end)
		end

		-- Every corner of the meshes themselves, where they are in the very moment in which he is there.
		for which = 1, 2 do
			it("leads through what is open and past what moves, at every speed, moments " .. which, function()
				local c, Stack, Sky = client()
				choose(c, which)
				local entries, corners = {}, {}
				local Recipes = t.Package("Craft.Recipes")
				for _, entry in Recipes.collect(t.Loader.game:GetService("ReplicatedStorage").Systems) do
					entries[entry.name] = entry
				end
				local function cornersOf(name: string): any
					if not corners[name] then
						local list = {}
						for _, piece in Recipes.compute(entries[name]).pieces do
							for index = 1, #piece.shape.x do
								table.insert(
									list,
									t.Roblox.Vector3.new(
										piece.shape.x[index],
										piece.shape.y[index],
										piece.shape.z[index]
									)
								)
							end
						end
						corners[name] = list
					end
					return corners[name]
				end
				for index, top in { PLACE + 0.2, PLACE + 1.5, 9 } do
					local way = flight(Sky, index * 3 - 1, top)
					Stack:Clear()
					Stack:On(way)
					Stack:Show(PLACE - 0.99, 0)
					stand(c, Stack)
					local closest, who = math.huge, "nobody"
					for at = way:Crossing(PLACE) + 0.1, (way:Crossing(PLACE + 1) or way.Climb) - 0.1, 1 / 30 do
						Stack:Show(way:UpZ(at), at)
						c.world:Frame(1 / 30)
						local here = way:Up(at).Position
						for _, record in Stack._rows[PLACE].layers.moments.things do
							local thing = record.instance
							if not thing or not OWN[thing.Name] then
								continue
							end
							local pivot = thing:GetPivot()
							if (pivot.Position - here).Magnitude > 190 then
								continue
							end
							local scale = record.options.scale or 1
							local spot = pivot:PointToObjectSpace(here) / scale
							for _, corner in cornersOf(thing.Name) do
								local far = (corner - spot).Magnitude * scale
								if far < closest then
									closest, who = far, string.format("%s at %.2f s", thing.Name, at)
								end
							end
						end
					end
					print(
						string.format(
							"moments %d, top %.1f: %.0f studs to the nearest (%s)",
							which,
							top,
							closest,
							who
						)
					)
					expect(closest >= FREE).toBe(true)
				end
				expect(table.concat(c:Problems(), "; ")).toBe("")
			end)
		end
	end)
end
