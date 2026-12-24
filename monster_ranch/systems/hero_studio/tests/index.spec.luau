-- Index.luau is what the files say. (This spec loads all pieces; the game does not.)
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rows, Index = t.Shared("HeroStudio", "Rows"), t.Shared("HeroStudio", "Index")
	local HOW = "run: lune run systems/hero_studio/tools/index"

	local function same(a, b)
		if type(a) ~= "table" or type(b) ~= "table" then
			return a == b
		end
		for key, value in a do
			if not same(value, b[key]) then
				return false
			end
		end
		for key in b do
			if a[key] == nil then
				return false
			end
		end
		return true
	end

	describe("HeroStudio: the index of all pieces", function()
		it("says what the files say; if not, " .. HOW, function()
			local old, files = {}, Rows.files()
			for path, file in files do
				local system = file.Parent.Parent.Parent.Name
				local fine, piece = pcall(t.Shared, system, "Wear." .. string.gsub(path, "/", "."))
				if fine and type(piece) == "table" and not same(Rows.read(piece), Index[path]) then
					table.insert(old, path)
				end
			end
			for path in Index do
				if not files[path] then
					table.insert(old, path .. " is gone")
				end
			end
			table.sort(old)
			expect(table.concat(old, " ") .. (if #old > 0 then "   " .. HOW else "")).toBe("")
		end)
	end)
end
