-- design/hero/sets.json has the last word on what a set is called and what it is. Here it shows when the two drift apart.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local fs, serde = require("@lune/fs"), require("@lune/serde")
	local Sets, Text = t.Shared("HeroStudio", "Sets"), t.Shared("HeroStudio", "Text")
	local OURS = { stormstar = true } -- the first hero, older than the page of the sets

	describe("HeroStudio sets", function()
		it("are called and described as in design/hero/sets.json, in three languages", function()
			local wrong, known = {}, {}
			for _, row in serde.decode("json", fs.readFile("design/hero/sets.json")) do
				known[row.id] = true
				local set = Sets.ById[row.id]
				local idea = string.upper(string.sub(row.idea, 1, 1)) .. string.sub(row.idea, 2)
				if not set then
					table.insert(wrong, row.id .. " is missing in Sets.luau")
				elseif set.name ~= row.name or set.idea ~= idea then
					table.insert(wrong, row.id .. ": the design says " .. row.name .. " / " .. idea)
				end
			end
			for _, set in Sets.List do
				if not known[set.id] and not OURS[set.id] then
					table.insert(wrong, set.id .. " is not in the design")
				end
				for _, text in { set.name, set.idea } do
					if not (Text.es[text] and Text.pt[text]) then
						table.insert(wrong, set.id .. " needs es and pt: " .. text)
					end
				end
			end
			expect(wrong).toEqual({})
		end)
	end)
end
