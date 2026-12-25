-- Trying on never takes anything away: what is hers is still hers when the wardrobe closes.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Hers, Look = t.Shared("HeroStudio", "Hers"), t.Shared("HeroStudio", "Look")
	local Rows, Rules = t.Shared("HeroStudio", "Rows"), t.Shared("HeroStudio", "Rules")

	-- A mirror as client/State has it: { look, mine } and what she owns.
	local function mirror()
		Rows.use("wild")
		local owned = {}
		local function owns(path)
			return Rules.owns({ owned = owned }, path)
		end
		local function other(slot, but)
			for _, row in Rows.Slot[slot] do
				if row.id ~= but and not owns(row.path) then
					return row
				end
			end
		end
		local m = { owned = owned, owns = owns, other = other }
		-- A hat of her own, and two pieces in colours of her own (hats stand on the hair page: they take no paint). No set has
		-- free wings, so hers stay whatever set she looks at.
		local function painted(slot)
			for _, row in Rows.Slot[slot] do
				if not owns(row.path) and table.find(row.channels, "main") then
					return row
				end
			end
		end
		local hat, top, wings = other("hat"), painted("top"), painted("wings")
		owned[hat.path], owned[top.path], owned[wings.path] = true, true, true
		m.look = Look.first(1)
		m.look.wear.hat, m.look.wear.top, m.look.wear.wings = hat.id, top.id, wings.id
		m.look.paint = { top = {}, wings = {} }
		for i, part in Look.PAINT do
			m.look.paint.top[part], m.look.paint.wings[part] = i, i + 2
		end
		m.look = Look.clean(m.look, owns)
		m.mine, m.start = m.look, Look.code(m.look)
		function m.go(what, change)
			local after = Look.copy(m.look)
			change(after)
			m.mine = Hers.follow(m.mine, m.look, after, what, owns)
			m.look = after
		end
		function m.closed()
			return Hers.keep(m.look, m.mine, owns)
		end
		return m
	end
	local function put(row)
		return function(look)
			look.wear[row.slot] = row.id
			if look.paint then
				look.paint[row.slot] = nil
			end
		end
	end
	local function set(id)
		return function(look)
			for _, row in Rows.Set[id] do
				look.wear[row.slot] = row.id
			end
			look.paint, look.wear.fabric = nil, nil
		end
	end

	describe("HeroStudio: what is hers", function()
		it("a hat that was only tried on leaves her own on her head, in its colours", function()
			local m = mirror()
			m.go("put", put(m.other("hat", m.look.wear.hat)))
			expect(Look.code(m.closed())).toBe(m.start)
			-- Colours she chose meanwhile stay.
			m.go("colour", function(look)
				look.skin = look.skin + 1
			end)
			expect(m.closed().skin).toBe(m.look.skin)
			expect(m.closed().wear.hat).toBe(m.mine.wear.hat)
		end)

		it("a set that was only looked at changes nothing at all", function()
			local m = mirror()
			for _, id in { "stormstar", "stillwet", "setpoint" } do
				m.go("set", set(id))
			end
			local kept = m.closed()
			expect(kept.wear.hat).toBe(m.mine.wear.hat)
			expect(kept.wear.wings).toBe(m.mine.wear.wings)
			expect(kept.paint.wings ~= nil).toBe(true)
			for slot, name in Look.read(m.start).wear do
				if kept.wear[slot] ~= name then
					expect(m.owns(slot .. "/" .. kept.wear[slot])).toBe(true) -- a piece of the set that is free for all
				end
			end
		end)

		it("what she buys while she wears it is on her, and what she takes off is off", function()
			local m = mirror()
			local row = m.other("hat")
			m.go("put", put(row))
			m.owned[row.path] = true
			expect(m.closed().wear.hat).toBe(row.id)
			m.go("off", function(look)
				look.wear.hat = nil
				look.paint = nil
			end)
			expect(m.closed().wear.hat).toBeNil()
		end)

		it("a whole set of her own is worn as it was made", function()
			local m = mirror()
			for _, row in Rows.Set.stormstar do
				m.owned[row.path] = true
			end
			m.look.wear.hat, m.look.paint = nil, nil
			m.mine = m.look
			m.go("set", set("stormstar"))
			expect(Look.code(m.closed())).toBe(Look.code(Look.clean(m.look, m.owns)))
		end)
		it("leaves the rows as they were", function()
			Rows.use(t.Content("Release").Set)
			expect(#Rows.List > 0).toBe(true)
		end)
	end)
end
