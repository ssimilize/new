-- A cheat that works today: the book of one player goes into the book of another within half an hour, because "has stayed the night" is
-- asked of the calendar and not of the clock. Each 25 pages are a light for good.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local process = require("@lune/process")
	local Lines, Stuffs, Calendar = t.Content("Lines"), t.Content("Stuffs"), t.Content("Calendar")

	-- CHEATS=1 runs a known hole as a plain case, which fails with what is wrong today. Without it the case passes as long as the hole is
	-- there (`says` = how it fails), and fails once it is mended: then make it an `it`. previews/reports/cheats_2.md
	local function known(name: string, says: string, fn: () -> ())
		it(name, function()
			if process.env.CHEATS then
				return fn()
			end
			local ok, why = pcall(fn)
			if ok then
				error("this hole is mended: make it a plain case")
			elseif not string.find(tostring(why), says, 1, true) then
				error(why, 0)
			end
		end)
	end

	describe("Friends and a cheat", function()
		known("a book is not lent over five in the morning", "expected true to be false", function()
			local h = t.TestKernel.new({
				systems = {
					"big",
					"bag",
					"land",
					"friends",
					"mount",
					"wild",
					"hold",
					"story",
					"ring",
					"folk",
				},
			})
			local Friends, Mount, Big = h:System("Friends"), h:System("Mount"), h:System("Big")
			local clock, PAGES = h.adapters.Clock, 25
			local rich, new = h:Join(), h:Join()
			h:Advance(1)
			-- Neither is here for the first time: seven minutes before five in the morning, two days on.
			local first = clock.Unix()
			h.adapters.advance((Calendar.day(first) + 2) * 86400 + 18000 - 420 - first)
			h:Advance(1)
			for _, one in { rich, new } do
				if Mount:Busy(one) then
					Mount:Give(one, Mount:Busy(one))
				end
			end
			-- She has 25 pages, he has 25 of the commonest.
			local hers, his = {}, {}
			for _, stuff in Stuffs.List do
				for _, line in Lines.List do
					if #hers < PAGES and line.id ~= "budling" and line.id ~= "staticat" then
						table.insert(
							hers,
							Friends:Join(
								rich,
								{ line = line.id, stuff = stuff.id, way = "giveBack", start = 0 }
							)
						)
					end
				end
			end
			for n = 1, PAGES do
				his[n] = Friends:Join(new, { line = "budling", stuff = "ink", way = "giveBack", start = 0 })
			end
			h:Call(rich, "Friends.Team", { ids = { "m1" } })
			h:Call(new, "Friends.Team", { ids = { "m1" } })
			local at = Mount:Where(rich)
			Mount:Put(new, at.x + 6, at.y, at.z, "test")
			h:Advance(2)

			local function pages(player: any): number
				local n = 0
				for _ in h:Section(player, "Friends").book do
					n += 1
				end
				return n
			end
			-- One swap, by the requests of the two and nothing else; what each has then.
			local function swap(a: any, one: string, b: any, two: string): (string, string)
				h:Call(a, "Folk.Offer", { user = b.UserId })
				h:Call(b, "Folk.Offer", { user = a.UserId })
				h:Call(a, "Folk.Put", { id = one })
				h:Call(b, "Folk.Put", { id = two })
				h:Advance(6)
				h:Call(a, "Folk.Shake", {})
				h:Call(b, "Folk.Shake", {})
				h:Advance(1)
				local gotA = h:LastEvent(a, "Folk.Swapped").payload.got.id
				return gotA, h:LastEvent(b, "Folk.Swapped").payload.got.id
			end
			local began, pagesBefore, pool = clock.Unix(), pages(new), Big:Pool(new)
			for n = 1, PAGES do
				his[n], hers[n] = swap(rich, hers[n], new, his[n]) -- now each list holds what the other one owned
			end
			local lent = clock.Unix() - began
			local five = (Calendar.day(began) + 1) * 86400 + 18000
			while clock.Unix() < five + 61 do
				h:Advance(1)
			end
			for n = 1, PAGES do
				hers[n], his[n] = swap(rich, his[n], new, hers[n])
			end
			local took = clock.Unix() - began
			h:Advance(61)
			local back = 0
			for _, id in hers do
				back += if Friends:Get(rich, id) and Friends:Get(rich, id).line ~= "budling" then 1 else 0
			end
			print(
				string.format(
					"friends: %d swaps in %d s, then all of them back; after %d s she has %d of her %d again, his book went from %d pages to %d, his lights from %d to %d",
					PAGES,
					lent,
					took,
					back,
					PAGES,
					pagesBefore,
					pages(new),
					pool,
					Big:Pool(new)
				)
			)
			expect(back == PAGES and pages(new) >= pagesBefore + PAGES and Big:Pool(new) > pool).toBe(false)
		end)
	end)
end
