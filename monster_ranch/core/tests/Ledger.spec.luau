-- The test runner skips what cannot have changed (scripts/lib/ledger.luau). Its proof in full is tools/ledger_proof.py; here is what
-- must stay true of the runner's own files, so that nothing gets past the ledger unseen.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local fs = require("@lune/fs")
	local Ledger = require("../../scripts/lib/ledger")

	-- Files the worker is made of that reach out of it. What they read is written down (Loader, Watch), is part of what counts for
	-- every spec (ledger, tools), or switches the ledger off (MockPictures: PET_PICTURES, see scripts/test.luau). A new one here first
	-- says how the ledger gets to know what it reads.
	local REACHES = {
		["scripts/lib/layout.luau"] = true,
		["scripts/lib/ledger.luau"] = true,
		["scripts/runtime/Loader.luau"] = true,
		["scripts/runtime/MockPictures.luau"] = true,
		["scripts/runtime/Watch.luau"] = true,
		["scripts/runtime/worker.luau"] = true,
	}

	describe("Ledger", function()
		it("knows every file of the runner that reads files, starts something or asks the net", function()
			local _, own = Ledger.base("wild", "lune")
			expect(own["scripts/runtime/ClientHarness.luau"]).toBe(true)
			expect(own["core/server/Storable.luau"]).toBe(true)
			for file in own do
				local text = fs.readFile(file)
				for _, library in { "fs", "process", "net", "datetime" } do
					if string.find(text, '"@lune/' .. library .. '"', 1, true) and not REACHES[file] then
						error(file .. " uses @lune/" .. library .. ": see REACHES in this spec")
					end
				end
			end
		end)

		it("writes down what a spec asks the tree for, also what is not there", function()
			local used = t.Loader.used
			local systems = t.Loader.game:GetService("ReplicatedStorage").Systems
			local packages = t.Loader.game:GetService("ReplicatedStorage").Packages
			expect(systems:FindFirstChild("NobodyHasThisName")).toBeNil()
			expect(used.sides["shared/NobodyHasThisName"]).toBe(true)
			expect(packages:FindFirstChild("NobodyHasThisName")).toBeNil()
			expect(used.named[t.Root .. "/packages/NobodyHasThisName"]).toBe(true)
			expect(used.files[t.Root .. "/packages/Rng.luau"]).toBeNil()
			t.Package("Rng")
			expect(used.files[t.Root .. "/packages/Rng.luau"] ~= nil).toBe(true)
			expect(used.lists[t.Root .. "/packages"]).toBeNil()
			packages:GetChildren()
			expect(used.lists[t.Root .. "/packages"]).toBe(true)
		end)

		it("gives every file one name, however it is written", function()
			local short = Ledger.short
			expect(short("C:\\a\\b\\packages\\Rng.luau", "C:/a/b")).toBe("packages/Rng.luau")
			expect(short("systems/x/../y/./z.luau", "C:/a/b")).toBe("systems/y/z.luau")
			expect(short("C:/a/bc/z.luau", "C:/a/b")).toBe("C:/a/bc/z.luau")
			expect(short("C:/a/b", "C:/a/b")).toBe(".")
			expect(short("//", "C:/a/b") ~= ".").toBe(true)
		end)
	end)
end
