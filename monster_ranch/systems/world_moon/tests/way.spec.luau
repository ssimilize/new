--[[
	Nothing in the way of the flyer. For the next world copy this file and change the lines up to FREE.
	Measured from all eight ranches, with one client: Stack:Clear() between two ways builds everything anew, because moments
	make room for themselves among the islands.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local PACK, PLACE = "world_moon", 9
	-- Hollow or moving: these have a case of their own.
	local OWN = {
		["moon/cow"] = true,
		["moon/fresh"] = true,
		["moon/peel"] = true,
		["moon/scope"] = true,
		["moon/hare"] = true, -- the big one; the small ones stand in the body
	}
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
	local function stand(c, Stack, passing: boolean?)
		for _ = 1, 400 do
			c.world:Frame(1 / 60)
			local layers = Stack._rows[PLACE] and Stack._rows[PLACE].layers
			if
				layers
				and layers.moments
				and layers.moments.state == "full"
				and (passing or Stack:Ready(PLACE))
			then
				return
			end
		end
		local states = {}
		for kind, layer in Stack._rows[PLACE] and Stack._rows[PLACE].layers or {} do
			table.insert(states, kind .. "=" .. tostring(layer.state))
		end
		error("the place was not built in 400 frames: " .. table.concat(states, " "))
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
		it("is free for 22 studs around, from every ranch", function()
			local c, Stack, Sky = client()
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
						if not thing or name == "moments" and OWN[thing.Name] then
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

		it("goes through moon and telescope, and nobody who moves comes near, at every speed", function()
			local c, Stack, Sky = client()
			-- Free around the axis of the hollow ones, and half their length along it.
			local HOLLOW = { ["moon/fresh"] = { 29, 8 }, ["moon/scope"] = { 27, 52 } }
			local bad = {}
			for index, top in { 8.7, 9.2, 11 } do
				local way = flight(Sky, index * 2 + 1, top)
				Stack:Clear()
				Stack:On(way)
				Stack:Show(PLACE - 0.99, way:Crossing(PLACE))
				Stack._need = 0.6 -- not how fast this computer builds
				stand(c, Stack, true) -- who only touches the Moon gets no islands
				local closest, who, passed = math.huge, "nobody", {}
				for at = way:Crossing(PLACE), way:Crossing(PLACE + 1) or way.Climb, 1 / 60 do
					Stack:Show(way:UpZ(at), at)
					c.world:Frame(1 / 60)
					local here = way:Up(at).Position
					local layer = Stack._rows[PLACE].layers.moments
					for _, record in if layer then layer.things else {} do
						local thing = record.instance
						local hollow = thing and HOLLOW[thing.Name]
						for _, part in if thing then parts(thing) else {} do
							local far
							if hollow then
								local p = thing:GetPivot():PointToObjectSpace(here)
								if math.abs(p.Z) < hollow[2] then
									far = hollow[1] - math.sqrt(p.X ^ 2 + p.Y ^ 2)
									passed[thing.Name] = true
								end
							else
								local p, half = part.CFrame:PointToObjectSpace(here), part.Size / 2
								far = t.Roblox.Vector3.new(
									math.max(0, math.abs(p.X) - half.X),
									math.max(0, math.abs(p.Y) - half.Y),
									math.max(0, math.abs(p.Z) - half.Z)
								).Magnitude
							end
							if far and far < closest then
								closest, who = far, string.format("%s at z %.2f", thing.Name, way:UpZ(at))
							end
						end
					end
				end
				if closest < 17 then
					table.insert(bad, string.format("top %.1f: %.0f studs (%s)", top, closest, who))
				end
				if not passed["moon/fresh"] then
					table.insert(
						bad,
						string.format(
							"top %.1f: not through the moon, %.2f s in this world",
							top,
							(way:Crossing(PLACE + 1) or way.Climb) - way:Crossing(PLACE)
						)
					)
				end
				if not passed["moon/scope"] and top > 8.8 then
					table.insert(bad, string.format("top %.1f: not through the telescope", top))
				end
			end
			expect(table.concat(bad, "; ")).toBe("")
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)
	end)
end
