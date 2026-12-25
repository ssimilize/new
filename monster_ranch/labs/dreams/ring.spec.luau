-- Why does the bell not ring? What the server answers and where she stands.   timeout 110 lune run scripts/runtime/worker -- labs/dreams/ring.spec.luau
return function(t)
	t.it("ring", function()
		local Field = t.Shared("Night", "Field")
		local h = t.TestKernel.new({
			systems = {
				"big",
				"bag",
				"land",
				"friends",
				"mount",
				"home",
				"ring",
				"wild",
				"story",
				"folk",
				"night",
			},
		})
		local p = h:Join()
		h:Section(p, "Home").step = 3
		h.kernel.State:Dirty(p, { "profile", "Home" })
		h:Section(p, "Story").seen.mama = true
		h:System("Mount"):Give(p, "film")
		local Home, Mount, Land = h:System("Home"), h:System("Mount"), h:System("Land")
		local c = t.ClientHarness.new(h, p, {
			clients = { "big", "land", "friends", "mount", "hud", "decor", "home", "folk", "night" },
			ground = false,
		})
		local function say(what)
			local at, site = Mount:Where(p), Home:Site(p)
			local bx, bz = Home:Spot(p, Field.bell(Home:Pieces(p)))
			print(
				what,
				"at",
				at and at.x,
				at and at.z,
				"site",
				site and site.x,
				site and site.z,
				"bell",
				bx,
				bz,
				"busy",
				Mount:Busy(p),
				"lead",
				Mount:Lead(p),
				"clientbusy",
				c.kernel:Get("Mount"):Busy(),
				"placing",
				c.kernel:Get("Home"):Placing(),
				"mine",
				c.kernel:Get("Home"):Mine() ~= nil,
				c.kernel:Get("Home"):Yard() ~= nil,
				"hour",
				c.kernel:Get("Land"):Hour()
			)
		end
		c:Advance(1)
		say("begin")
		local bx, bz = Field.bell(Home:Pieces(p))
		local x, z = Home:Spot(p, bx, bz + 5)
		Mount:Put(p, x, Land:Height(x, z), z, "test")
		for i = 1, 4 do
			c:Advance(1)
			say("put " .. i)
		end
		local ok, why = c:Request("Night.Ring", { bell = 1 })
		print("ring", ok, type(why) == "table" and (why.error or why.message) or why)
		for i = 1, 40 do
			c:Advance(0.1)
			if i % 8 == 0 then
				local row = (h:Client(p).global.Night.open or {})["u" .. p.UserId]
				local own = (c:Store("global.Night.open") or {})["u" .. p.UserId]
				local got = h:Invoke(p, "Night.Look", { user = p.UserId })
				print(
					i,
					"row",
					row and row.phase,
					"on the client",
					own and own.phase,
					"look",
					got.ok,
					got.err,
					type(got.data) == "table" and got.data.night,
					"show",
					c.kernel:Get("Night"):Show()
				)
			end
		end
		for _, line in t.warnings do
			print("WARN", line)
		end
		for _, line in c:Problems() do
			print("PROBLEM", line)
		end
	end)
end
