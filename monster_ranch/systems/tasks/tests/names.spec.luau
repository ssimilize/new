-- Every sound, burst and picture that tasks, work and burrow ask for by its name is there: an unknown sound is silent, an unknown burst or
-- picture stops the step it stands in.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local fs = require("@lune/fs")

	local function files(folder: string, list: { string }): { string }
		for _, name in fs.readDir(folder) do
			local path = folder .. "/" .. name
			if fs.isDir(path) then
				files(path, list)
			elseif string.find(name, "%.luau$") then
				table.insert(list, path)
			end
		end
		return list
	end
	local function missing(pattern: string, there: any): { string }
		local list = {}
		for _, system in { "tasks", "work", "burrow" } do
			for _, path in files(`{t.Root}/systems/{system}/src`, {}) do
				for name in string.gmatch(fs.readFile(path), pattern) do
					if there[name] == nil then
						table.insert(list, name .. " in " .. string.sub(path, #t.Root + 2))
					end
				end
			end
		end
		return list
	end

	describe("Names", function()
		it("of sounds", function()
			expect(missing('Sound:Play%(%s*"([%w_%.]+)"', t.Core("client", "Stage.Sounds"))).toEqual({})
		end)
		it("of bursts", function()
			expect(missing('Fx:Burst%(%s*"([%w_%.]+)"', t.Core("client", "Stage.Effects"))).toEqual({})
		end)
		it("of the pictures of every kind", function()
			local Pictures = t.Core("client", "UI.Pictures")
			for kind, row in t.Shared("Tasks", "Config").KINDS do
				expect({ kind, row.icon, Pictures[row.icon] ~= nil }).toEqual({ kind, row.icon, true })
			end
		end)
	end)
end
