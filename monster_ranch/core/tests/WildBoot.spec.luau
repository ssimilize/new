-- The new game starts whole: all its systems together, on both sides, beside the old ones that stay.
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
		local c = t.ClientHarness.new(h, p, { clients = names(set, "client"), ground = set == "sky" })
		c:Advance(1)
		expect(c:Problems()).toEqual({})
		for _, warning in t.warnings do
			error("the server warned: " .. warning)
		end
		return h, c, p
	end

	describe("The open world", function()
		it("lists every system that needs one of the new game", function()
			local Release = t.Content("Release")
			local serde = require("@lune/serde")
			local fs = require("@lune/fs")
			local missing = {}
			for _, system in Layout.systems(t.Root) do
				local about = t.Root .. "/" .. system.dir .. "/system.json"
				if
					table.find(Release.Only.wild, system.name)
					or not (system.server or system.client)
					or not fs.isFile(about)
				then
					continue
				end
				for _, id in (serde.decode("json", fs.readFile(about)) :: any).depends_on or {} do
					if table.find(Release.Only.wild, Layout.pascal(id)) then
						table.insert(
							missing,
							system.name .. " needs " .. Layout.pascal(id) .. ": put it into content/Release"
						)
						break
					end
				end
			end
			expect(missing).toEqual({})
		end)

		it("starts all its systems, on both sides, and none of the old game", function()
			local h, c = boot("wild")
			local new = t.Content("Release").Only.wild
			expect(#new >= 19).toBe(true)
			local sides = {}
			for _, system in Layout.systems(t.Root) do
				sides[system.name] = system
			end
			for _, name in new do
				if t.Content("Release").Off[name] then
					continue -- a place that was built without what opens later (Release.Later)
				end
				local side = sides[name]
				if side.client and not c.kernel:Get(name) then
					error(name .. " is not there on the client")
				end
				if side.server and h.kernel:SystemState(name) ~= "ready" then
					error(name .. " is not ready on the server")
				end
			end
			expect(h.kernel:SystemState("Pets")).toBeNil()
			-- The tower of worlds and its twenty-four packs are the old game's.
			expect(c.kernel.Core.World.Stack).toBeNil()
			expect(c.kernel:Get("WorldToon")).toBeNil()
			expect(h.kernel:SystemState("Things")).toBe("ready")
		end)

		it("saves every new section with a version from the first day", function()
			local h, _, p = boot("wild")
			local versions = h.kernel.Data:Get(p)._meta.versions
			for _, name in
				{ "Big", "Bag", "Friends", "Story", "Tasks", "Home", "Work", "Dreams", "Folk", "Nests" }
			do
				expect(versions[name] ~= nil or t.Content("Release").Off[name] == true).toBe(true)
			end
			h:Rejoin(p, 60)
			expect(t.warnings).toEqual({})
		end)

		it("starts without what opens later, as the place for players is built", function()
			local Release = t.Content("Release")
			local late = Release.Late
			Release.Late = false
			Release.choose("wild")
			local ok, fault = pcall(function()
				local h, c, p = boot("wild")
				for name, day in Release.Later do
					expect(Release.Off[name]).toBe(true)
					expect(day > 0).toBe(true)
					expect(h.kernel:SystemState(name)).toBeNil()
					expect(c.kernel:Get(name)).toBeNil()
				end
				-- Ten seconds of the game, a night's sleep of the server and the way back in: nobody asks for them.
				c:Advance(10)
				h:Rejoin(p, 60)
				expect(c:Problems()).toEqual({})
				expect(t.warnings).toEqual({})
			end)
			Release.Late = late
			Release.choose("wild")
			if not ok then
				error(fault, 0)
			end
		end)

		it("leaves the old game as it was", function()
			-- A copy that is built has lost the files only the old game reads (scripts/closed): there is no old game to start.
			if not require("@lune/fs").isFile(t.Root .. "/systems/band/src/shared/Config.luau") then
				return
			end
			local h, c = boot("sky")
			expect(c.kernel.Core.World.Stack ~= nil).toBe(true)
			expect(h.kernel:SystemState("Pets")).toBe("ready")
			expect(h.kernel:SystemState("Big")).toBeNil()
		end)
	end)
end
