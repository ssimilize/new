-- The boot scripts themselves: every folder starts, a switched-off or broken one is skipped. The last
-- case starts everything the game really has.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local TestKernel, ClientHarness, Loader = t.TestKernel, t.ClientHarness, t.Loader

	-- Runs boot/server/Main.server.luau on mock adapters and returns the kernel it started.
	local function runServerBoot(isStudio: boolean?)
		local service = Loader.game:GetService("ServerScriptService")
		local Adapters = Loader.require(service.Core.Adapters)
		local Kernel = Loader.require(service.Core.Kernel)
		local realAdapters, realNew = Adapters.Roblox, Kernel.new
		local kernel
		Adapters.Roblox = function()
			local adapters = t.MockAdapters.new()
			adapters.IsStudio = isStudio == true
			return adapters
		end
		Kernel.new = function(...)
			kernel = realNew(...)
			return kernel
		end
		Loader.resetSystems()
		local ok, err = pcall(Loader.run, service.Boot.Main)
		Adapters.Roblox, Kernel.new = realAdapters, realNew
		if not ok then
			error(err, 0)
		end
		return kernel
	end

	describe("Boot", function()
		it("starts everything the game has, on both sides", function()
			local kernel = runServerBoot()
			local names = {}
			for name, entry in kernel._systems do
				if entry.state ~= "ready" then
					error(name .. " did not start: " .. tostring(entry.error))
				end
				table.insert(names, name)
			end
			for _, warning in t.warnings do
				error("the server warned: " .. warning)
			end
			local h = TestKernel.new({ systems = names })
			local c = ClientHarness.new(h, h:Join())
			c:Advance(1)
			expect(c:Problems()).toEqual({})
		end)

		it("starts folders it was never told about, except those switched off", function()
			Loader.mount("core/tests/fixtures")
			expect(runServerBoot():SystemState("FixtureCounter")).toBe("ready")
			local Off = t.Content("Release").Off
			Off.FixtureBonus = true
			local kernel = runServerBoot()
			Off.FixtureBonus = nil
			expect(kernel:SystemState("FixtureCounter")).toBe("ready")
			expect(kernel:SystemState("FixtureBonus")).toBeNil()
		end)

		it("reports a system that does not load and starts the rest", function()
			local files = Loader.files
			local path = t.Root .. "/core/tests/fixtures/fixture_bonus/src/server/init.luau"
			local source = files[path]
			for _, broken in
				{ 'error("no")', "return 5", 'return { Name = "Other" }', "return nil", "this is not Luau" }
			do
				Loader.setSource(path, broken)
				table.clear(t.warnings)
				local kernel = runServerBoot()
				expect(kernel:SystemState("FixtureCounter")).toBe("ready")
				expect(kernel:SystemState("FixtureBonus")).toBeNil()
				expect(#t.warnings).toBe(1)
				expect(t.warnings[1]).toContain("system FixtureBonus failed to load")
			end
			Loader.setSource(path, source)
		end)
	end)
end
