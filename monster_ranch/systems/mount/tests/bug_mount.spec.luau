-- Four faults that somebody else has found by reading (previews/reports/bugs_core.md, 24 Dec). The clock of the live server never stands
-- still between two lines; the one of the specs does.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	-- Every look at the exact clock is a microsecond later than the one before, as with workspace:GetServerTimeNow().
	local function game(ticks: boolean)
		local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount" } })
		local p = h:Join()
		local Friends = h:System("Friends")
		h:System("Big"):Grant(p, "friend")
		local other = Friends:Join(p, { line = "budling", stuff = "moon", way = "giveBack", start = 3 })
		h:Advance(2)
		if ticks then
			local clock = h.adapters.Clock
			local unix, n = clock.Unix, 0
			clock.Unix = function()
				n += 1
				return unix() + n * 1e-6
			end
		end
		return h, p, other
	end

	describe("Mount, faults of old", function()
		for _, ticks in { false, true } do
			it(
				"another one goes in front and takes the size over, clock running: " .. tostring(ticks),
				function()
					local h, p, other = game(ticks)
					local Big, Mount = h:System("Big"), h:System("Mount")
					h:Call(p, "Big.Size", { key = Mount:Lead(p), size = 1 })
					h:Advance(1)
					h:Call(p, "Friends.Team", { ids = { other, "m1" } })
					expect(Big:Size(Mount:Lead(p))).toBe(1)
				end
			)
		end

		it("film runs back to where she was, but not to where she was before a journey", function()
			local h = game(false)
			local p = h:Join()
			local Friends, Mount, Land = h:System("Friends"), h:System("Mount"), h:System("Land")
			local film = Friends:Join(p, { line = "budling", stuff = "film", way = "giveBack", start = 3 })
			h:Advance(1)
			h:Call(p, "Friends.Team", { ids = { film, "m1" } })
			local from = Mount:Where(p).x
			for step = 1, 5 do
				h:Advance(0.3)
				h:Call(p, "Mount.Walk", { x = from + step * 4, y = 0, z = Mount:Where(p).z, r = 0 })
			end
			local old = table.clone(Mount:Where(p))
			Mount:Put(p, old.x + 1500, Land:Height(old.x + 1500, old.z), old.z, "home") -- the way home, a gate, a leap
			h:Advance(1)
			h:Call(p, "Mount.Walk", { x = old.x, y = old.y, z = old.z, r = 0 }) -- what her client sends after the second jump
			expect(Mount:Where(p).x).toBe(old.x + 1500)
		end)

		it("who sits behind a friend is not carried off in the middle of a fight of her own", function()
			local h = t.TestKernel.new({
				systems = { "big", "land", "friends", "mount", "wild", "hold", "bag", "ring" },
			})
			local a, b = h:Join(), h:Join()
			local Big, Mount, Land = h:System("Big"), h:System("Mount"), h:System("Land")
			Big:Grant(a, "friend")
			for _, player in { a, b } do
				Mount:Put(player, 300, Land:Height(300, 300), 300, "scene", 0)
			end
			h:Advance(1)
			h:Call(a, "Big.Size", { key = Mount:Lead(a), size = 2 })
			h:Advance(1)
			h:Call(b, "Mount.Climb", { user = a.UserId })
			assert(Mount:Behind(b) == a, "she sits behind him")
			local key = h:System("Wild")
				:Spawn({ line = "gravitoad", stuff = "ink", size = 0, x = 310, z = 290, life = 9999 })
			h:Advance(1)
			local said = h:Invoke(b, "Ring.Challenge", { key = key })
			if said.ok then -- a no would do as well
				expect(Mount:Busy(b)).toBe("ring")
				Mount:Put(a, 900, Land:Height(900, 300), 300, "scene", 0) -- he goes on
				expect(math.abs(Mount:Where(b).x - 300) < 60).toBe(true)
			end
		end)

		it("whoever falls asleep takes nobody along into her dream", function()
			local h = game(false)
			local a, b = h:Join(), h:Join()
			local Big, Mount = h:System("Big"), h:System("Mount")
			Big:Grant(a, "friend")
			h:Advance(1)
			h:Call(a, "Big.Size", { key = Mount:Lead(a), size = 2 })
			h:Advance(1)
			h:Call(b, "Mount.Climb", { user = a.UserId })
			expect(Mount:Behind(b)).toBe(a)
			expect(Mount:Take(a, "dream")).toBe(true)
			expect(Mount:Behind(b)).toBe(nil)
			Mount:Put(a, 6000, 60, 0, "dream")
			expect(math.abs(Mount:Where(b).x) < 600).toBe(true)
		end)

		-- design/wild/PEOPLE.md: whoever does not want somebody has one press for it, and it stays so.
		it(
			"whom I carry slides down when I say so, when one of us hides, and nobody comes up when nobody may ask",
			function()
				local h = game(false)
				local everybody = setmetatable({}, {
					__index = function()
						return true
					end,
				})
				setmetatable(h.adapters.friends, {
					__index = function() -- all are friends on Roblox, from their first moment here
						return everybody
					end,
				})
				local a, b = h:Join(), h:Join()
				local Big, Mount = h:System("Big"), h:System("Mount")
				local asks, asked = "all", {}
				local real = h.kernel._systemApi
				h.kernel._systemApi = function(self, name)
					if name == "Folk" then
						return {
							Asking = function()
								return asks
							end,
							MayAsk = function()
								return true
							end,
							Ask = function(_, from)
								table.insert(asked, from)
							end,
							Said = function() end,
						}
					end
					return real(self, name)
				end
				Big:Grant(a, "friend")
				h:Advance(1)
				h:Call(a, "Big.Size", { key = Mount:Lead(a), size = 2 })
				Mount:Friendly(b, a)
				h:Advance(2)
				local function up(): any
					h:Advance(2)
					return h:Invoke(b, "Mount.Climb", { user = a.UserId })
				end
				expect(up().ok).toBe(true)
				expect(Mount:Behind(b)).toBe(a)
				-- She cannot put anybody down but who sits behind her.
				h:Call(b, "Mount.Down", { user = a.UserId })
				expect(Mount:Behind(b)).toBe(a)
				h:Call(a, "Mount.Down", { user = b.UserId })
				expect(Mount:Behind(b)).toBe(nil)
				-- From now on she asks, friend or not; a yes counts again.
				expect(up().data.asked).toBe(true)
				expect(#asked).toBe(1)
				expect(Mount:Behind(b)).toBe(nil)
				h:Call(a, "Mount.Lift", { user = b.UserId })
				expect(Mount:Behind(b)).toBe(a)
				-- One of the two hides, whoever it is.
				h.kernel.Bus:Publish("Hud.Hid", nil, { by = b.UserId, who = a.UserId, on = false })
				expect(Mount:Behind(b)).toBe(a)
				h.kernel.Bus:Publish("Hud.Hid", nil, { by = b.UserId, who = a.UserId, on = true })
				expect(Mount:Behind(b)).toBe(nil)
				asks = "none"
				expect(up().ok).toBe(false)
				expect(#asked).toBe(1)
			end
		)
	end)
end
