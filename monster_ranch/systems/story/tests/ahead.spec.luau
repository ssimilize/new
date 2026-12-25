-- What the light on her shoulder may call her to for the first time: toys that stand there, not the ones that come with their cap.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")
	local C = t.Shared("Toon", "Config")

	describe("What she could do and never has", function()
		it("leads to the rival himself on his road, not to his empty den", function()
			local names = table.clone(Phone.SERVER)
			for _, id in { "bag", "caps", "ring", "folk" } do
				if not table.find(names, id) then
					table.insert(names, id)
				end
			end
			local h = t.TestKernel.new({ systems = names })
			local p = h:Join()
			h:Advance(1)
			Phone.seen(h, p)
			for _, line in { "budling", "inklet", "pengling" } do
				h:System("Friends"):Join(p, { line = line, stuff = "ink", way = "giveBack" })
			end
			h:Section(p, "Story").seen.place = true
			local who
			for name, one in t.Shared("Folk", "Cast").Muchlings do
				who = if one.land == "toon" then name else who
			end
			local x, z = h:System("Folk"):Where(who)
			h:System("Mount"):Put(p, x + 100, 0, z, "test")
			h:Advance(4)
			local found
			for _, one in h:Client(p).session.Story.first do
				found = if one.id == "rival" then one else found
			end
			x, z = h:System("Folk"):Where(who)
			expect(found ~= nil and math.abs(found.x - x) + math.abs(found.z - z) < 60).toBe(true)
		end)

		it("are the toys near by, and only what she can see", function()
			local names = table.clone(Phone.SERVER)
			for _, id in { "bag", "caps", "toon" } do
				if not table.find(names, id) then
					table.insert(names, id)
				end
			end
			local h = t.TestKernel.new({ systems = names })
			local p = h:Join()
			h:Advance(1)
			Phone.seen(h, p)
			local function first(): any
				return (h:Client(p).session.Story or {}).first
			end
			h:System("Mount"):Put(p, C.STALK.x + 60, 0, C.STALK.z, "test")
			h:Advance(3)
			expect(first()).toBe(nil) -- in her first minutes there is enough
			h:Section(p, "Story").seen.place = true
			h:Advance(3)
			local stalk, last = nil, 0
			for _, one in first() do
				if one.away then
					continue -- after all the near ones: the next case
				end
				local row = t.Content("Firsts").ById[one.id]
				local by = string.match(row.when, "^%w+")
				expect(by == "Odd" or by == "Chords" or by == "Tasks" or by == "Stowaway").toBe(false)
				local far = math.sqrt((one.x - C.STALK.x - 60) ^ 2 + (one.z - C.STALK.z) ^ 2)
				expect(far >= last - 1 and far < 1001).toBe(true) -- the nearest first
				last = far
				stalk = if one.id == "stalk" then one else stalk
			end
			expect(stalk ~= nil and math.abs(stalk.x - C.STALK.x) < 1).toBe(true)
		end)

		it(
			"are, last of all, a family she has never met and the Hill that gets up next, wherever that is",
			function()
				local names = table.clone(Phone.SERVER)
				for _, id in { "bag", "caps", "toon", "home", "powers", "ring", "hold", "nests", "hills" } do
					if not table.find(names, id) then
						table.insert(names, id)
					end
				end
				local h = t.TestKernel.new({ systems = names })
				local p = h:Join()
				h:Advance(1)
				Phone.seen(h, p)
				h:Section(p, "Story").seen.place = true
				h:System("Mount"):Put(p, C.STALK.x + 60, 0, C.STALK.z, "test")
				local Hills, Friends = h:System("Hills"), h:System("Friends")
				local wakes = Hills:Next()
				Hills.Next = function() -- in four minutes
					return { land = wakes.land, hill = wakes.hill, at = h.adapters.Clock.Unix() + 240 }
				end
				local function away(): { [string]: string }
					h:Advance(12)
					local got, last, wilds, pages = {}, false, {}, {}
					for _, one in (h:Client(p).session.Story or {}).first or {} do
						expect(one.away == true or not last).toBe(true) -- nothing near comes after them
						last = last or one.away == true
						local kind, what = string.match(one.id, "^(%w+) (.+)$")
						if kind then
							expect(one.away).toBe(true)
							got[kind] = what
							local list = if kind == "wild" then wilds elseif kind == "page" then pages else {}
							expect(table.find(list, what)).toBe(nil) -- nobody twice
							table.insert(list, what)
						end
					end
					expect(#wilds <= 2 and #pages <= 3).toBe(true)
					got.wilds = #wilds
					return got
				end
				local got = away()
				expect(got.hill).toBe("g_" .. wakes.land .. "_" .. wakes.hill)
				expect(type(got.wild)).toBe("string")
				expect(got.wilds).toBe(2) -- a second family, for whoever does not want the first
				Friends:Join(p, { line = got.wild, stuff = "ink", way = "giveBack" })
				local later = away()
				expect(later.wild ~= got.wild).toBe(true) -- she knows it now: somebody else
				-- And one of a family she knows in a stuff her book does not have.
				for _, row in h:System("Wild"):Near(C.STALK.x, C.STALK.z, 3400) do
					if not Friends:Has(p, row.line) then
						Friends:Join(p, {
							line = row.line,
							stuff = if row.stuff == "ink" then "jelly" else "ink",
							way = "giveBack",
						})
						break
					end
				end
				local line, stuff = string.match(away().page or "", "^(.+)_([^_]+)$")
				expect(Friends:Has(p, line)).toBe(true)
				expect(Friends:HasPage(p, line, stuff)).toBe(false)
				Hills.Next = function() -- in half an hour: nobody walks to a Hill that sleeps
					return { land = wakes.land, hill = wakes.hill, at = h.adapters.Clock.Unix() + 1800 }
				end
				expect(away().hill).toBe(nil)
			end
		)
	end)
end
