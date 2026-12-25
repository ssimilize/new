-- An egg from before an update took its weather out of the game: the real Friends beside the real Nests.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Layout = require("../../../scripts/lib/layout")
	local process = require("@lune/process")

	-- SAVE_FAULTS=1 runs a known fault as a plain case, which fails with what is wrong today. Without it the case passes as long as the
	-- fault is there (`says` = how it fails), and fails once it is mended: then make it an `it`. previews/reports/saves.md
	local function known(name: string, says: string, fn: () -> ())
		it(name, function()
			if process.env.SAVE_FAULTS then
				return fn()
			end
			local ok, why = pcall(fn)
			if ok then
				error("this fault is mended: make it a plain case")
			elseif not string.find(tostring(why), says, 1, true) then
				error(why, 0)
			end
		end)
	end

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

		known("in a weather that is not in the game any more opens once", "expected 3 to be 1", function()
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
