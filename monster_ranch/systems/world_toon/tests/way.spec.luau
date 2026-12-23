--[[
	Nothing in the way of the flyer. For the next world copy this file and change the lines up to FREE.
	Measured from all eight ranches, with one client: Stack:Clear() between two ways builds everything anew, because moments
	make room for themselves among the islands.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local PACK, PLACE = "world_toon", 1
	-- Hollow or moving: these have a case of their own.
	local OWN = {
		["toon/sunflower"] = true, -- a door: closed until he is nearly there
		["toon/pants"] = true,
		["toon/mill_sails"] = true,
		["toon/goose"] = true,
		["toon/goose_wing"] = true,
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
		c:require(c.systems:FindFirstChild("WorldToon").Moments).Force = which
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

		it("goes between two sails of the mill, at every speed", function()
			local c, Stack, Sky = client()
			choose(c, 1)
			for _, top in { 1.2, 3.5, 9 } do
				local way = flight(Sky, 3, top)
				Stack:Clear()
				Stack:On(way)
				Stack:Show(0.01, 0)
				stand(c, Stack)
				local moment
				for _, record in Stack._rows[1].layers.moments.things do
					if record.instance and record.instance.Name == "toon/mill_sails" then
						moment = record.instance
					end
				end
				expect(moment ~= nil).toBe(true)
				local closest = math.huge
				for at = 0, way:Crossing(2), 1 / 60 do
					Stack:Show(way:UpZ(at), at)
					c.world:Frame(1 / 60)
					local here = way:Up(at)
					for _, part in parts(moment) do
						local p = part.CFrame:PointToObjectSpace(here.Position)
						-- In the plane of the wheel: how far from the nearest arm?
						if math.abs(p.Z) < 7 then
							local out = math.sqrt(p.X ^ 2 + p.Y ^ 2)
							local angle = math.atan2(p.X, p.Y) % (math.pi / 2)
							local away = math.min(angle, math.pi / 2 - angle)
							if out < 95 then
								closest = math.min(closest, out * math.sin(away))
							end
						end
					end
				end
				print(string.format("top %.1f: %.0f studs to the nearest arm", top, closest))
				expect(closest > 15).toBe(true)
			end
		end)
	end)
end
