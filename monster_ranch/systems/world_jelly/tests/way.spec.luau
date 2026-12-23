--[[
	Nothing in the way of the flyer. For the next world copy this file and change the lines up to FREE.
	Measured from all eight ranches, with one client: Stack:Clear() between two ways builds everything anew, because moments
	make room for themselves among the islands.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local PACK, PLACE = "world_jelly", 2
	-- Hollow or moving: these have a case of their own.
	local OWN = {
		["jelly/whale"] = true,
		["jelly/whale_lid"] = true,
		["jelly/whale_fin"] = true,
		["jelly/whale_heart"] = true,
		["jelly/octo"] = true, -- the waiter in the whale; the others of its kind sit on islands far out
		["jelly/rib"] = true,
		["jelly/rib_lit"] = true,
	}
	local Vector3 = t.Roblox.Vector3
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

	-- Which of the two plays of every act.
	local function choose(c, which: number)
		c:require(c.systems:FindFirstChild("WorldJelly").Moments).Force = which
	end

	describe(PACK .. ", the way", function()
		it("stays free while the second plays move, at every speed", function()
			local c, Stack, Sky = client()
			choose(c, 2)
			local bad = {}
			for index, top in { PLACE + 0.97, PLACE + 3, 9 } do
				local way = flight(Sky, index * 2, top)
				Stack:Clear()
				Stack:On(way)
				Stack:Show(PLACE - 0.99, 0)
				stand(c, Stack)
				local worst, who = math.huge, "nobody"
				for at = way:Crossing(PLACE) or 0.5, way:Crossing(PLACE + 1) or way.Climb, 1 / 40 do
					Stack:Show(way:UpZ(at), at)
					c.world:Frame(1 / 40)
					local layer = Stack._rows[PLACE] and Stack._rows[PLACE].layers.moments
					local here = way:Up(at).Position
					for _, record in if layer then layer.things else {} do
						local thing = record.instance
						if not thing or (thing:GetPivot().Position - here).Magnitude > 160 then
							continue
						end
						for _, part in parts(thing) do
							local p, half = part.CFrame:PointToObjectSpace(here), part.Size / 2
							local far = Vector3.new(
								math.max(0, math.abs(p.X) - half.X),
								math.max(0, math.abs(p.Y) - half.Y),
								math.max(0, math.abs(p.Z) - half.Z)
							).Magnitude
							if far < worst then
								worst, who = far, string.format("%s at z %.2f", thing.Name, way:UpZ(at))
							end
						end
					end
				end
				if worst < 14 then
					table.insert(bad, string.format("top %.1f: %.0f studs (%s)", top, worst, who))
				end
			end
			expect(table.concat(bad, "; ")).toBe("")
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("is free for 22 studs around, from every ranch", function()
			local c, Stack, Sky = client()
			local bad = {}
			for slot = 1, 8 do
				choose(c, slot % 2 + 1) -- both sets of moments, from four ranches each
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
						if not thing or OWN[thing.Name] then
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

		it("leads in at the mouth of the whale and out at her back door, at every speed", function()
			local c, Stack, Sky = client()
			choose(c, 1)
			for _, top in { 2.2, 3.5, 9 } do
				local way = flight(Sky, 3, top)
				Stack:Clear()
				Stack:On(way)
				Stack:Show(1.01, 0)
				stand(c, Stack)
				local own = {}
				local function find(name: string)
					local layer = Stack._rows[2].layers.moments
					for _, record in if layer then layer.things else {} do
						if record.instance and record.instance.Name == name then
							return record.instance
						end
					end
					return nil
				end
				own.body, own.lid = find("jelly/whale"), find("jelly/whale_lid")
				expect(own.body ~= nil and own.lid ~= nil).toBe(true)
				local widest, inside, lit, first, last = 0, 0, 0, nil, nil
				for at = way:Crossing(2) :: number, (way:Crossing(3) or way.Climb), 1 / 60 do
					Stack:Show(way:UpZ(at), at)
					c.world:Frame(1 / 60)
					own.body, own.lid = find("jelly/whale"), find("jelly/whale_lid") -- the Kit may have changed them
					if not own.body or not own.lid then
						break -- through the next floor
					end
					local here = way:Up(at).Position
					local p = own.body:GetPivot():PointToObjectSpace(here)
					if math.abs(p.Z) < 97 then
						inside += 1 / 60
						widest = math.max(widest, math.sqrt(p.X ^ 2 + p.Y ^ 2))
						first, last = first or p.Z, p.Z
						if find("jelly/rib_lit") then
							lit += 1
						end
					end
					-- The door is out of the way when somebody goes through it.
					if math.abs(p.Z + 97) < 12 then
						local q = own.lid:GetPivot():PointToObjectSpace(here)
						if q.Z > -84 and q.Z < 6 and q.Y < 0 and q.Y > -72 then
							error(
								string.format(
									"top %.1f: into the door at %.2f s, %.0f from her middle, door %.0f %.0f",
									top,
									at,
									p.Z,
									q.Y,
									q.Z
								)
							)
						end
					end
				end
				print(
					string.format(
						"top %.1f: %.1f s in the whale, %.0f studs off her middle",
						top,
						inside,
						widest
					)
				)
				local fine = first
					and first > 60
					and last < -60
					and widest < 14
					and inside > (if top > 8 then 0.25 else 1)
					and inside < 3.6
					and lit > 5
				if not fine then
					error(
						string.format(
							"top %.1f: %.1f s in the whale, from %s to %s, %.0f studs off her middle, ribs lit in %d frames",
							top,
							inside,
							tostring(first),
							tostring(last),
							widest,
							lit
						)
					)
				end
			end
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)
	end)
end
