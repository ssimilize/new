-- Friends that work at home, with the real Big, Mount, Home and Work around them. Each block says what ought to be true: red while the
-- fault is there.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function world()
		local h = t.TestKernel.new({
			systems = { "big", "land", "friends", "mount", "bag", "home", "work" },
		})
		local w = { h = h, Big = h:System("Big"), Friends = h:System("Friends"), Mount = h:System("Mount") }
		w.p = h:Join()
		for _, reason in { "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film" } do
			w.Big:Grant(w.p, reason)
		end
		w.a = w.Friends:Join(w.p, { line = "staticat", stuff = "ink", way = "giveBack", start = 3 })
		h:Advance(1)
		function w.key(id)
			return w.Friends:Key(w.p, id)
		end
		function w.row()
			return h:Section(w.p, "Work").places.mill
		end
		function w.team(...)
			h:Advance(1.2)
			h:Call(w.p, "Friends.Team", { ids = { ... } })
			h:Advance(2)
		end
		-- `a` is shown at the mill and made a house there, with the light of the home.
		local Home = h:System("Home")
		local _, piece = Home:Find(w.p, "work_mill")
		local x, z = Home:Spot(w.p, piece.x, piece.z)
		w.team(w.a, "m1")
		w.Mount:Put(w.p, x, h:System("Land"):Height(x, z), z, "scene", 0)
		h:Advance(1.2)
		h:Call(w.p, "Work.Show", { place = "mill", id = w.a })
		h:Advance(1.2)
		w.before = { hand = w.Big:Free(w.p), home = w.Big:Free(w.p, "home") }
		local ok, why = w.Big:SetSize(w.p, w.key(w.a), 2)
		assert(ok, why)
		h:Advance(1.2)
		expect({ w.row().size, w.Big:Size(w.key(w.a)) }).toEqual({ 2, 2 })
		expect(w.Big:Free(w.p, "home")).toBe(w.before.home - 3)
		return w
	end

	describe("Friends, faults", function()
		it("who worked as a house is a house again when her player comes back", function()
			local w = world()
			w.p = w.h:Rejoin(w.p, 600) -- ten minutes: nothing great is finished
			w.h:Advance(2)
			expect({ w.row().done or false, w.row().size, w.Big:Size(w.key(w.a)) }).toEqual({ false, 2, 2 })
		end)

		it("whoever is taken along from its place holds no light of the home any more", function()
			local w = world()
			w.team(w.a, "m1") -- the album: Ride
			expect(w.Big:Free(w.p, "home")).toBe(w.before.home)
		end)

		it("nobody works as a house without the light of one", function()
			local w = world()
			w.team(w.a, "m1")
			w.Big:SetSize(w.p, w.key(w.a), 0)
			w.team("m1")
			expect(w.row().size).toBe(w.Big:Size(w.key(w.a)))
		end)
	end)
end
