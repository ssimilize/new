-- An egg from before an update took its weather out of the game: the real Friends beside the real Nests.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Layout = require("../../../scripts/lib/layout")

	local function boot(coat: any)
		local Release = t.Content("Release")
		local was, list = Release.Set, {}
		Release.choose("wild")
		for _, system in Layout.systems(t.Root) do
			if (system :: any).server and not Release.Off[system.name] then
				table.insert(list, system.name)
			end
		end
		Release.choose(was)
		local h = t.TestKernel.new({ systems = list })
		local p = h:Join()
		h:Advance(2)
		local save = h:Section(p, "Nests")
		local id = h:System("Nests"):Give(p, { line = "budling", way = "nest" })
		for _, land in t.Content("Lands").List do
			save.eggs[id].warm[land.id] = 9999 -- warm enough wherever she stands
		end
		save.eggs[id].coat = coat
		save.carry, save.tail = id, false
		return h, p, id
	end

	local function friends(h, p): number
		local n = 0
		for _ in h:Section(p, "Friends").monsters do
			n += 1
		end
		return n
	end

	describe("An egg from before an update", function()
		it("in a weather of the game opens once", function()
			local h, p, id = boot("golden")
			local before = friends(h, p)
			for _ = 1, 3 do
				h:Invoke(p, "Nests.Open", { egg = id })
				h:Advance(2)
			end
			expect(friends(h, p) - before).toBe(1)
			expect(h:Section(p, "Nests").eggs[id]).toBeNil()
		end)

		it("in a weather that is not in the game any more opens once", function()
			local h, p, id = boot("not_in_the_game")
			local before = friends(h, p)
			for _ = 1, 3 do
				h:Invoke(p, "Nests.Open", { egg = id })
				h:Advance(2)
			end
			expect(friends(h, p) - before).toBe(1)
		end)
	end)
end
