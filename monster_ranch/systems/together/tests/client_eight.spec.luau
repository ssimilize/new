-- One phone on a full server: four giants are ridden past it, the band plays, a race runs, and the Great Launch comes.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Together", "Rules")
	local Cast = t.Shared("Rides", "Cast")
	local Spots = t.Shared("Together", "Spots")
	local SYSTEMS, CLIENTS = table.clone(Cast.SYSTEMS), table.clone(Cast.CLIENTS)
	table.insert(SYSTEMS, "band")
	table.insert(CLIENTS, "band")
	local OURS = { "Together.Friends", "Rides.Rides", "Band.Band" }

	describe("One phone among eight players", function()
		it("sees all of it, and a frame stays cheap", function()
			local h = t.TestKernel.new({ systems = SYSTEMS, startTime = 1790000000 // 900 * 900 + 840 })
			local kids = {}
			for index = 1, 8 do
				kids[index] = h:Join(nil, "Kid" .. index)
				Cast.fill(h, kids[index], (index - 1) % 2 + 1, t.Content("Laws"))
				h:System("Worlds"):Reach(kids[index], t.Content("Laws").metres(3))
			end
			h:Advance(2)
			local c = t.ClientHarness.new(h, kids[1], {
				clients = CLIENTS,
				viewport = t.Roblox.Vector2.new(568, 320),
			})
			c:Advance(1.5, 1 / 30)
			c.character:PivotTo(
				Spots.PLAZA * t.Roblox.CFrame.new(Spots.STAND + t.Roblox.Vector3.new(0, 3, 0))
			)
			for index = 2, 5 do
				local line = if index % 2 == 0 then "pebblet" else "aurowl"
				h:Call(kids[index], "Rides.Mount", { line = line })
			end
			for index = 6, 8 do
				h:Call(kids[index], "Band.Sit", { line = "budling" })
				h:Call(kids[index], "Band.Sit", { line = "cometkit" })
			end
			-- A tower of ten in front of it: nobody else needs more bodies on the plaza.
			for index = 2, 8 do
				h:Call(kids[index], "Together.Stack", { line = "budling", x = 0 })
			end
			for index = 6, 8 do
				h:Advance(2)
				h:Call(kids[index], "Together.Stack", { line = "cometkit", x = 0 })
			end
			h:Call(kids[6], "Band.Conduct", {})
			h:Call(kids[2], "Rides.Race", {})
			local worst, looks = { all = 0 }, {}
			local function look(seconds: number)
				local costs = c:Costs(seconds, 1 / 30)
				local all = 0
				for _, name in OURS do
					local cost = costs[name]
					if cost then
						all += cost.average
						worst[name] = math.max(worst[name] or 0, cost.average)
					end
				end
				worst.all = math.max(worst.all, all)
				table.insert(looks, all)
			end
			expect(#h.kernel.State:GlobalRoot("Together").tower.rows).toBe(10)
			for step = 1, 6 do
				for index = 2, 5 do
					local at = Spots.PLAZA * t.Roblox.Vector3.new(index * 12 - 40, 0, step * 9 - 30)
					h:Call(
						kids[index],
						"Rides.Walk",
						{ x = math.floor(at.X * 10), z = math.floor(at.Z * 10), r = 0 }
					)
				end
				look(1)
			end
			expect(#c.kernel:Get("Rides"):_parts().others:Mounts()).toBe(4)
			c:Advance(math.max(0, Rules.great(h.kernel.Clock.Unix()) - 15 - h.kernel.Clock.Unix()), 1 / 15)
			for index = 2, 8 do
				h:Call(kids[index], "Together.Join", {})
			end
			look(3)
			c:Advance(13, 1 / 15)
			for index = 2, 8 do
				local go = h:LastEvent(kids[index], "Together.Go")
				h:Invoke(kids[index], "Seesaw.Taps", {
					id = go.payload.launch.id,
					taps = table.create(#go.payload.launch.jumpers, 0),
				})
			end
			look(4)
			expect(c:Problems()).toEqual({})
			-- Milliseconds of this PC. The usual look is judged strictly; the worst one loosely, because another program on
			-- the PC may take the processor for a moment.
			table.sort(looks)
			local usual = looks[(#looks + 1) // 2]
			if usual > 1.4 or worst.all > 5 then
				local list = { string.format("usual %.2f", usual) }
				for name, cost in worst do
					table.insert(list, string.format("%s %.2f", name, cost))
				end
				error("too slow: " .. table.concat(list, ", "))
			end
		end)
	end)
end
