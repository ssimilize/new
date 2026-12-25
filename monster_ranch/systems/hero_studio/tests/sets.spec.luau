-- design/hero/sets.json and anime-sets.json have the last word on what a set is called and what it is; a set that has its own
-- page in design/hero/lands has its name there, in the heading: "Name" (set `id`, ...). Here it shows when they
-- and the game drift apart.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local fs, serde = require("@lune/fs"), require("@lune/serde")
	local Sets, Text = t.Shared("HeroStudio", "Sets"), t.Shared("HeroStudio", "Text")
	local OURS = { stormstar = true, stillwet = true, wobble = true, byhand = true, readyornot = true } -- older than the page of the sets; design/hero/lands

	describe("HeroStudio sets", function()
		it("are called and described as in the design, in three languages", function()
			local wrong, known = {}, {}
			local rows = serde.decode("json", fs.readFile("design/hero/sets.json"))
			for _, row in serde.decode("json", fs.readFile("design/hero/anime-sets.json")) do
				table.insert(rows, row)
			end
			for _, row in rows do
				known[row.id] = true
				local set = Sets.ById[row.id]
				local idea = string.upper(string.sub(row.idea, 1, 1)) .. string.sub(row.idea, 2)
				if not set then
					table.insert(wrong, row.id .. " is missing in Sets.luau")
				elseif set.name ~= row.name or set.idea ~= idea then
					table.insert(wrong, row.id .. ": the design says " .. row.name .. " / " .. idea)
				end
			end
			local paged = {}
			for _, file in fs.readDir("design/hero/lands") do
				local name, id = string.match(
					fs.readFile("design/hero/lands/" .. file),
					'^# [^\n]-"([^"]+)" %(set `(%w+)`'
				)
				if id then
					paged[id] = name
				end
			end
			for _, set in Sets.List do
				if paged[set.id] and paged[set.id] ~= set.name then
					table.insert(wrong, set.id .. ": its page says " .. paged[set.id])
				end
				if not known[set.id] and not paged[set.id] and not OURS[set.id] then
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
