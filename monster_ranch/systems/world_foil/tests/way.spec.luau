--[[
	Foil Fair: nothing in the way of the flyer. For the next world copy this file and change the lines up to FREE.
	Measured from all eight ranches, with one client: Stack:Clear() between two ways builds everything anew, because moments
	make room for themselves among the islands.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local PACK, PLACE = "world_foil", 5
	-- Hollow or only light: these have a case of their own.
	local OWN = { ["foil/wheel"] = true, ["foil/ball"] = true, ["foil/beam"] = true }
	-- They come to the way on purpose and are gone when the flyer comes: the case below flies past them.
	local MOVES = {}
	for _, name in
		{
			"car",
			"head_cat",
			"head_bear",
			"head_bunny",
			"dog",
			"bunny",
			"elephant",
			"lion",
			"octopus",
			"moth",
			"heart",
		}
	do
		MOVES["foil/" .. name] = true
	end
	for _, name in { "cannon", "claw", "diva", "diva_jaw" } do
		MOVES["foil/" .. name] = true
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

	-- 1 or 2: which of the two moments in each place.
	local function choose(c, which: number)
		c:require(c.systems:FindFirstChild("WorldFoil").Moments).Force = which
	end

	describe(PACK .. ", the way", function()
		it("is free for 22 studs around, from every ranch", function()
			local c, Stack, Sky = client()
			local bad = {}
			for slot = 1, 8 do
				choose(c, slot % 2 + 1)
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
						if not thing or OWN[thing.Name] or (name == "moments" and MOVES[thing.Name]) then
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

		it("leaves room in every moment when the flyer is there, slow and fast", function()
			local c, Stack, Sky = client()
			local bad = {}
			for index, row in { { 1, 5.95, 3 }, { 2, 5.95, 6 }, { 1, 8.7, 1 }, { 2, 8.7, 8 } } do
				choose(c, row[1])
				local way = flight(Sky, row[3], row[2])
				Stack:Clear()
				Stack:On(way)
				Stack:Show(PLACE - 0.99, 0)
				stand(c, Stack)
				local worst, who = math.huge, "nobody"
				local till = (way:Crossing(PLACE + 1) or way.Climb) - 0.05
				for at = way:Crossing(PLACE), till, 1 / 30 do
					Stack:Show(way:UpZ(at), at)
					local here = way:Up(at).Position
					c.world.workspace.CurrentCamera.CFrame = t.Roblox.CFrame.new(here)
					c.world:Frame(1 / 30)
					for _, record in Stack._rows[PLACE].layers.moments.things do
						local thing = record.instance
						local far = math.huge
						if thing.Name == "foil/beam" then
							continue
						elseif thing.Name == "foil/wheel" then
							-- Six spokes and a rim, in a plane.
							local p = thing:GetPivot():PointToObjectSpace(here)
							local out, step = math.sqrt(p.X ^ 2 + p.Y ^ 2), math.pi / 3
							local angle = math.atan2(p.Y, p.X) % step
							local spoke = math.sin(math.min(angle, step - angle)) * out
							far = math.sqrt(
								math.max(0, math.min(spoke, math.abs(88 - out), math.abs(out - 21))) ^ 2
									+ p.Z ^ 2
							)
						elseif thing.Name == "foil/ball" then
							local p = thing:GetPivot():PointToObjectSpace(here)
							far = if p.X > 0
								then math.abs(p.Magnitude - 46)
								else math.sqrt((math.sqrt(p.Y ^ 2 + p.Z ^ 2) - 46) ^ 2 + p.X ^ 2)
						else
							for _, part in parts(thing) do
								local p, half = part.CFrame:PointToObjectSpace(here), part.Size / 2
								local dx = math.max(0, math.abs(p.X) - half.X)
								local dy = math.max(0, math.abs(p.Y) - half.Y)
								local dz = math.max(0, math.abs(p.Z) - half.Z)
								far = math.min(far, math.sqrt(dx * dx + dy * dy + dz * dz))
							end
						end
						if far < worst then
							worst, who = far, string.format("%s at %.2f", thing.Name, at)
						end
					end
				end
				if worst < 16 then
					table.insert(bad, string.format("flight %d: %.0f studs (%s)", index, worst, who))
				end
			end
			expect(table.concat(bad, "; ")).toBe("")
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)
	end)
end
