--[[
	Nothing in the way of the flyer. For the next world copy this file and change the lines up to FREE.
	Measured from all eight ranches, with one client: Stack:Clear() between two ways builds everything anew, because moments
	make room for themselves among the islands.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local PACK, PLACE = "world_fluff", 8
	-- Hollow or moving: these are the six moments, and have cases of their own.
	local OWN = {}
	for _, name in
		{
			"mountain",
			"mountain_arm",
			"cushion",
			"fence",
			"sheep",
			"beast",
			"beast_nap",
			"beast_sneeze",
			"beast_ear",
			"tail",
			"tail_tip",
			"comb",
			"wave",
			"mobile",
			"moon",
		}
	do
		OWN["fluff/" .. name] = true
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
		it("is free for 22 studs around, from every ranch", function()
			local c, Stack, Sky = client()
			local bad = {}
			for slot = 1, 8 do
				local way = flight(Sky, slot, PLACE + 1.3 + slot * 0.013)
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

		-- Every frame of the flight: nothing of a moment comes nearer than FREE to the middle of the flyer's window.
		local function plays()
			local c, Stack, Sky = client()
			local Moments = c:require(c.systems:FindFirstChild("WorldFluff").Moments)
			return c, Stack, Sky, Moments
		end
		for force, title in { "pillow fight, sneeze, comb", "sheep, tail, mobile" } do
			it("is free in the middle of " .. title .. ", slow and fast", function()
				local c, Stack, Sky, Moments = plays()
				Moments.Force = force
				local bad = {}
				for _, top in { 8.95, 11.5 } do
					local way = flight(Sky, 3, top)
					Stack:Clear()
					Stack:On(way)
					Stack:Show(PLACE - 0.99, 0)
					stand(c, Stack)
					local worst, who = math.huge, "nobody"
					local from = way:Crossing(PLACE)
					local seen = 0
					for at = from, way:Crossing(PLACE + 1) or way.Climb, 1 / 30 do
						Stack:Show(way:UpZ(at), at)
						c.world:Frame(1 / 30)
						local here = way:Up(at).Position
						for _, record in Stack._rows[PLACE].layers.moments.things do
							local thing = record.instance
							if thing and thing.Name ~= "fluff/moon" then
								for _, part in parts(thing) do
									local p = part.CFrame:PointToObjectSpace(here)
									local half = part.Size / 2
									if thing.Name == "fluff/mobile" or thing.Name == "fluff/comb" then
										continue -- a hoop and a row of teeth: the gaps are measured in the recipe
									end
									seen += 1
									local dx = math.max(0, math.abs(p.X) - half.X)
									local dy = math.max(0, math.abs(p.Y) - half.Y)
									local dz = math.max(0, math.abs(p.Z) - half.Z)
									local far = math.sqrt(dx * dx + dy * dy + dz * dz)
									if thing.Name == "fluff/beast" then
										-- One box for a round head and two tusks before its middle: measured apart.
										local q = thing:GetPivot():PointToObjectSpace(here)
										local x, y = math.abs(q.X), math.max(0, math.abs(q.Y) - 58)
										local head = t.Roblox.Vector3.new(
											math.max(0, x - 52),
											y,
											math.max(0, math.abs(q.Z) - 48)
										)
										local tusk = t.Roblox.Vector3.new(
											math.max(0, x - 32),
											y,
											math.max(0, math.abs(q.Z) - 80)
										)
										far = math.min(head.Magnitude, tusk.Magnitude)
									end
									if far < worst then
										worst, who = far, string.format("%s at %.2f s", thing.Name, at - from)
									end
								end
							end
						end
					end
					expect(seen > 100).toBe(true)
					print(string.format("%s, top %.1f: nearest %.0f studs (%s)", title, top, worst, who))
					if worst < FREE then
						table.insert(bad, string.format("%.0f studs (%s)", worst, who))
					end
				end
				Moments.Force = nil
				expect(table.concat(bad, "; ")).toBe("")
				expect(table.concat(c:Problems(), "; ")).toBe("")
			end)
		end
	end)
end
