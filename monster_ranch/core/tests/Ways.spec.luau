-- Thirty ways to get a monster (content/Ways): each of them is given by somebody. A new row without code is red here, and named.
local fs = require("@lune/fs")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Ways, Release = t.Content("Ways"), t.Content("Release")
	-- What gives a friend, an egg or a pair of paws to hold somebody in.
	local GIVES = { ":Join%(", ":Give%(", ":Offer%(", "[%.:]Add%(", "Leave%(" }

	local function read(folder: string, list: { string })
		if not fs.isDir(folder) then
			return
		end
		for _, name in fs.readDir(folder) do
			local path = folder .. "/" .. name
			if fs.isDir(path) then
				if name ~= "Kit" then
					read(path, list)
				end
			elseif string.find(name, "%.luau$") then
				table.insert(list, fs.readFile(path))
			end
		end
	end

	-- { [way] = { folders that give somebody by it } }
	local function givers(): { [string]: { string } }
		local found = {}
		local folders = fs.readDir(t.Root .. "/systems")
		table.sort(folders)
		for _, folder in folders do
			local name = string.gsub("_" .. folder, "_(%w)", string.upper)
			if table.find(Release.Only.sky, name) then
				continue -- the old game
			end
			local server, all = {}, {}
			read(t.Root .. "/systems/" .. folder .. "/src/server", server)
			local source = table.concat(server, "\n")
			local gives = false
			for _, pattern in GIVES do
				gives = gives or string.find(source, pattern) ~= nil
			end
			if gives then
				read(t.Root .. "/systems/" .. folder .. "/src/shared", all)
				source ..= "\n" .. table.concat(all, "\n")
				for way in string.gmatch(source, '%f[%w][wW][aA][yY]%s*=%s*"(%w+)"') do
					found[way] = found[way] or {}
					if found[way][#found[way]] ~= folder then
						table.insert(found[way], folder)
					end
				end
			end
		end
		-- The shelf of tasks keeps them as rows of a table, by the name of the kind or by an id of their own.
		for kind, row in t.Shared("Tasks", "Config").WAYS do
			local way = row.id or kind
			found[way] = found[way] or {}
			table.insert(found[way], "tasks")
		end
		return found
	end

	describe("The thirty ways", function()
		it("each has somebody who gives a friend by it", function()
			local found, nobody = givers(), {}
			for _, row in Ways.List do
				if not found[row.id] then
					table.insert(nobody, row.id .. " (" .. row.system .. ")")
				end
			end
			if #nobody > 0 then
				print("nobody gives: " .. table.concat(nobody, ", "))
			end
			expect(nobody).toEqual({})
		end)

		it("each is owned by the system that gives it", function()
			local found, wrong = givers(), {}
			for _, row in Ways.List do
				if found[row.id] and not table.find(found[row.id], row.system) then
					table.insert(
						wrong,
						row.id .. ": " .. row.system .. ", not " .. table.concat(found[row.id], " ")
					)
				end
			end
			expect(wrong).toEqual({})
		end)
	end)
end
