-- The new game starts whole: all nineteen systems together, on both sides, beside the old ones that stay.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Layout = require("../../scripts/lib/layout")

	-- The systems a server ("server") or a client ("client") starts with a set, as boot/ does it.
	local function names(set: string, side: string): { string }
		local Release = t.Content("Release")
		local was = Release.Set
		Release.choose(set)
		local list = {}
		for _, system in Layout.systems(t.Root) do
			if (system :: any)[side] and not Release.Off[system.name] then
				table.insert(list, system.name)
			end
		end
		Release.choose(was)
		return list
	end

	local function boot(set: string)
		local h = t.TestKernel.new({ systems = names(set, "server") })
		local p = h:Join()
		local c = t.ClientHarness.new(h, p, { clients = names(set, "client") })
		c:Advance(1)
		expect(c:Problems()).toEqual({})
		for _, warning in t.warnings do
			error("the server warned: " .. warning)
		end
		return h, c, p
	end

	describe("The open world", function()
		it("starts all nineteen systems, on both sides, and none of the old game", function()
			local h, c = boot("wild")
			local new = t.Content("Release").Only.wild
			expect(#new).toBe(19)
			for _, name in new do
				expect(c.kernel:Get(name) ~= nil).toBe(true)
				if name ~= "Hud" then
					expect(h.kernel:SystemState(name)).toBe("ready")
				end
			end
			expect(h.kernel:SystemState("Pets")).toBeNil()
			expect(h.kernel:SystemState("Things")).toBe("ready")
		end)

		it("saves every new section with a version from the first day", function()
			local h, _, p = boot("wild")
			local versions = h.kernel.Data:Get(p)._meta.versions
			for _, name in
				{ "Big", "Bag", "Friends", "Story", "Tasks", "Home", "Work", "Dreams", "Folk", "Nests" }
			do
				expect(versions[name] ~= nil).toBe(true)
			end
			h:Rejoin(p, 60)
			expect(t.warnings).toEqual({})
		end)

		it("leaves the old game as it was", function()
			local h = boot("sky")
			expect(h.kernel:SystemState("Pets")).toBe("ready")
			expect(h.kernel:SystemState("Big")).toBeNil()
		end)
	end)
end
