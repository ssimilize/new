-- Toon Meadows: inside its budget, nothing in the way of the flyer, awake when somebody comes, and gone without a trace.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local FREE = 22 -- studs around the way

	local function client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { clients = { "world_toon" } })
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
	local function run(c, frames: number)
		for _ = 1, frames do
			c.world:Frame(1 / 60)
		end
	end
	-- How far a point is from the box of a part.
	local function gap(part, point): number
		local p = part.CFrame:PointToObjectSpace(point)
		local s = part.Size / 2
		return t.Roblox.Vector3.new(
			math.max(0, math.abs(p.X) - s.X),
			math.max(0, math.abs(p.Y) - s.Y),
			math.max(0, math.abs(p.Z) - s.Z)
		).Magnitude
	end
	local function parts(thing): { any }
		local out = {}
		if not thing then
			return out -- somebody's own business (place:Own)
		end
		for _, one in thing:GetDescendants() do
			if one:IsA("BasePart") then
				table.insert(out, one)
			end
		end
		if thing:IsA("BasePart") then
			table.insert(out, thing)
		end
		return out
	end

	describe("Toon Meadows", function()
		it("stands in full with at most 320 parts, as a silhouette with at most 12", function()
			local c, Stack = client()
			Stack:Show(0.1)
			run(c, 240)
			local clock, worst = os.clock(), 0
			for _ = 1, 300 do
				local before = os.clock()
				Stack:_step(1 / 60)
				worst = math.max(worst, os.clock() - before)
			end
			print(
				string.format(
					"Stack with Toon Meadows, a frame: %.3f ms, longest %.2f ms",
					(os.clock() - clock) / 300 * 1000,
					worst * 1000
				)
			)
			local all = Stack:Count()
			local full, far = 0, 0
			for kind, layer in Stack._rows[1].layers do
				for _, record in layer.things do
					local count = #parts(record.instance)
					if kind == "farFloor" or kind == "farBody" then
						far += count
					else
						full += count
					end
				end
			end
			print(string.format("Toon Meadows in full: %d parts, everything that stands: %d", full, all))
			expect(full > 150).toBe(true)
			expect(full <= 320).toBe(true)
			-- Coming home from far above.
			Stack:Show(3.5)
			run(c, 240)
			Stack:Show(2.5)
			run(c, 240)
			far = 0
			for kind, layer in (Stack._rows[1] or { layers = {} }).layers do
				expect(kind == "body").toBe(false)
				for _, record in layer.things do
					far += #parts(record.instance)
				end
			end
			print(string.format("As a silhouette: %d parts", far))
			expect(far > 0 and far <= 12).toBe(true)
			expect(#c:Problems()).toBe(0)
		end)

		it("leaves 22 studs around the way free, from every ranch", function()
			local bad = false
			for slot = 1, 8 do
				local c, Stack, Sky = client()
				local way = flight(Sky, slot, 2.4)
				Stack:On(way)
				Stack:Show(0.01, 0)
				run(c, 200)
				local gate = way:Crossing(2)
				local worst, who = math.huge, "nobody"
				for _, layerName in { "body", "moments" } do
					local layer = Stack._rows[1].layers[layerName]
					for _, record in layer and layer.things or {} do
						local name = if record.instance then record.instance.Name else "goose"
						-- Hollow or moving: these have a case of their own.
						if
							name ~= "toon/pants"
							and name ~= "toon/mill_sails"
							and not string.find(name, "goose")
						then
							for _, part in parts(record.instance) do
								for at = 0.6, gate - 0.1, 0.05 do
									local far = gap(part, way:Up(at).Position)
									if far < worst then
										worst, who = far, string.format("%s at %.2f s", name, at)
									end
								end
							end
						end
					end
				end
				print(string.format("ranch %d: %.0f studs free (%s)", slot, worst, who))
				bad = bad or worst < FREE
			end
			expect(bad).toBe(false)
		end)

		it("lets the flyer through between two sails, at every speed", function()
			local c, Stack, Sky = client()
			for _, top in { 1.2, 3.5, 9 } do
				local way = flight(Sky, 3, top)
				Stack:On(way)
				Stack:Show(0.01, 0)
				run(c, 200)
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
				Stack:Clear()
			end
		end)

		it("wakes up when somebody comes and falls asleep again", function()
			local c, Stack = client()
			local camera = c.world.workspace.CurrentCamera
			local function awake(): number
				local count = 0
				for _, record in Stack._rows[1].layers.body.things do
					if record.instance and record.instance.Name == "toon/knot" then
						count += 1
					end
				end
				return count
			end
			camera.CFrame = t.Roblox.CFrame.new(2000, 0, 0)
			Stack:Show(0.1)
			run(c, 240)
			local before = awake()
			camera.CFrame = t.Roblox.CFrame.new(120, 260, 0)
			run(c, 30)
			expect(awake() > before).toBe(true)
			camera.CFrame = t.Roblox.CFrame.new(2000, 0, 0)
			run(c, 30)
			expect(awake()).toBe(before)
			expect(#c:Problems()).toBe(0)
		end)

		it("gives the ground back its look when it goes", function()
			local c, Stack = client()
			local ground = c.world.workspace:FindFirstChild("Ground")
			if ground then
				local was = ground.Color
				Stack:Show(0.1)
				run(c, 240)
				expect(ground.Color ~= was).toBe(true)
				Stack:Clear()
				run(c, 240)
				expect(ground.Color).toBe(was)
			end
		end)
	end)
end
