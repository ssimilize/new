-- The lawns in the whole game: every system of the open world is started, and then nothing may lie, stand or drive on them. By itself a lawn
-- has twice had a place that looked free: the dog and a sleeping Hill are only put on the ground when their systems start.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Layout = require("../../../scripts/lib/layout")

	local function everything(): { string }
		local Release = t.Content("Release")
		Release.choose("wild")
		local list = {}
		for _, system in Layout.systems(t.Root) do
			if (system :: any).server and not Release.Off[system.name] then
				table.insert(list, system.name)
			end
		end
		return list
	end

	describe("The lawns in the whole game", function()
		local h = t.TestKernel.new({ systems = everything() })
		local Lands, Ground = t.Content("Lands"), t.Shared("Land", "Ground")
		local Config, Rules = t.Shared("Plays", "Config"), t.Shared("Plays", "Rules")
		h:Join()
		h:Advance(3)
		local lawns = Rules.lawns()
		local Land, Mount, Plays = h:System("Land"), h:System("Mount"), h:System("Plays")

		it("there is one in each of the first three lands", function()
			expect(#lawns).toBe(3)
		end)
		for _, lawn in lawns do
			local home = Lands.ById[lawn.land]
			it("nobody lies on the lawn of " .. lawn.land .. ", and the ground under it is even", function()
				local high = -math.huge
				for r = 0, Config.EDGE, Config.EDGE / 7 do
					for n = 0, 23 do
						local a = n * math.pi / 12
						local x, z = lawn.x + math.sin(a) * r, lawn.z + math.cos(a) * r
						local top = Ground.Top(x, z)
						expect(top == nil or top <= Ground.Floor(x, z) + 0.5).toBe(true)
						high = math.max(high, Land:Height(x, z) - lawn.y)
					end
				end
				expect(high < 6).toBe(true)
			end)
			it("nothing stands on the lawn of " .. lawn.land, function()
				local found = {}
				for _, one in t.Shared("Land", "Things").of(lawn.land) do
					local far = math.sqrt((one.x - lawn.x) ^ 2 + (one.z - lawn.z) ^ 2)
					if (one.tall or 0) > 3 and far < Config.EDGE + math.min((one.wide or 0) * 0.35, 20) then
						found[one.recipe] = math.floor(far)
					end
				end
				expect(found).toEqual({})
			end)
			it("no rails, no ranch, no herd and no activity on the lawn of " .. lawn.land, function()
				local found = {}
				local function near(what: string, x: number, z: number, wide: number)
					if math.sqrt((x - lawn.x) ^ 2 + (z - lawn.z) ^ 2) < Config.EDGE + wide then
						table.insert(found, what)
					end
				end
				for _, at in t.Shared("Train", "Rails")[lawn.land] or {} do
					near("rails", home.x + at[1], home.z + at[3], 8)
				end
				for _, herd in t.Shared("Wild", "Herds")[lawn.land] or {} do
					near("herd " .. herd.line, home.x + herd.x, home.z + herd.z, herd.r)
				end
				for _, bed in Lands.BEDS do
					near("bed " .. bed.id, bed.x, bed.z, Lands.BED / 2)
				end
				for _, site in Lands.SITES do
					near("home " .. site.id, site.x, site.z, Lands.SITE / 2)
				end
				for _, one in t.Shared("Tasks", "Config").PLACES[lawn.land] or {} do
					if one.x and one.z then
						near("task " .. one.id, home.x + one.x, home.z + one.z, 6)
					end
				end
				expect(found).toEqual({})
			end)
			it("whoever stands on the lawn of " .. lawn.land .. " is taken into a round", function()
				local p = h:Join()
				h:Advance(1)
				h:Call(p, "Story.Seen", { step = "mama" })
				h:System("Friends"):Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
				local waited = 0
				while not Plays:In(p) and waited < 40 do
					Mount:Put(p, lawn.x + 12, Land:Height(lawn.x + 12, lawn.z + 8), lawn.z + 8, "spec")
					h:Advance(0.5)
					waited += 0.5
				end
				expect(Plays:In(p)).toBe(lawn.land)
				h:Leave(p)
			end)
		end
	end)
end
