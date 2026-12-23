-- A flight through a floor in costume: what the client says and shows, and that the way itself is the floor's own.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local F = require("./Flights")(t)
	local FRAME = F.FRAME

	-- The day is chosen so that the dream is worn on the second floor.
	local function dressed(on: boolean, open: number)
		local c, Worlds, heard = F.world({ save = { open = open, best = open - 0.5 } })
		local Content = c.world.game:GetService("ReplicatedStorage").Content
		local Dreams, Laws = c:require(Content.Dreams), c:require(Content.Laws)
		local dream = Dreams.All[1]
		Dreams.List, Dreams.On, Dreams.FLOORS = { dream }, on, { 2 }
		local Stack = c.kernel.Core.World.Stack
		Stack:Add({
			Id = dream.id,
			Build = function(place)
				place:Put("toon/lolly", place:At(0.5, 0, 130))
			end,
			Items = { star = "toon/star" },
		})
		F.inside(c, function()
			Worlds:Home()
		end)
		c:Advance(0.5, FRAME)
		return c, Worlds, heard, dream, Laws
	end
	local function flight(on: boolean, open: number, top: number)
		local c, Worlds, heard, dream, Laws = dressed(on, open)
		local path = F.way(c, top)
		F.climb(c, Worlds, path, { best = open - 0.5, open = open })
		return { c = c, Worlds = Worlds, entered = heard.Entered, dream = dream, Laws = Laws, path = path }
	end
	local function banner(c): string
		local all = table.concat(c:Texts(c.playerGui), " | ")
		return if all:find("Today") then all else ""
	end

	describe("Worlds: a floor that wears a dream", function()
		it("is entered as the dream, and only where it is worn", function()
			local on, off = flight(true, 3, 2.6), flight(false, 3, 2.6)
			local function arts(one)
				local list = {}
				for _, info in one.entered do
					table.insert(list, info.place .. " " .. info.art)
				end
				return table.concat(list, ", ")
			end
			expect(arts(off)).toBe("2 jelly, 3 clay")
			expect(arts(on)).toBe(string.format("2 %s, 3 %s", on.dream.id, on.dream.id))
			-- The way and its floors are the same second by second.
			for place = 2, 3 do
				expect(on.path:Crossing(place)).toBe(off.path:Crossing(place))
			end
			expect(on.Laws.art(2)).toBe(off.Laws.art(2))
			expect(table.concat(on.c:Problems(), "; ")).toBe("")
			F.dive(on.c, on.Worlds, on.path, 2.6)
			expect(table.concat(on.c:Problems(), "; ")).toBe("")
		end)

		it("keeps its own nest in the Tower: a dream is only a costume", function()
			local c = dressed(true, 3)
			c:Open("Worlds.Tower")
			c:Advance(2, FRAME)
			local nests = {}
			for _, label in c.playerGui:GetDescendants() do
				if label.Name == "Found" then
					table.insert(nests, label.Text)
				end
			end
			expect(#nests).toBe(3)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("says so when somebody comes in, and is met as itself the first time", function()
			local c, Worlds = dressed(true, 2)
			local path = F.way(c, 2.6)
			local seen, look = "", {}
			F.climb(c, Worlds, path, { best = 1.5, open = 2 }, function()
				seen = if seen == "" then banner(c) else seen
			end)
			for place = 1, 3 do
				look[place] = Worlds:Look(place).id
			end
			expect(seen:find("Blossom Shrine") ~= nil).toBe(true)
			expect(look[1]).toBe("toon")
			expect(look[3]).toBe("clay") -- never been there: its own art
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)
	end)
end
