-- She wakes at home, seen from the phone: what happened says so, its light stays until she was there; and the present beside the door.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Home", "Rules")
	local CFrame = t.Roblox.CFrame
	local FRAME = 1 / 30

	local function boot(friends: number?)
		local at = {}
		local h = t.TestKernel.new({
			systems = { "big", "bag", "home" },
			stubs = {
				Land = {
					Height = function()
						return 0
					end,
				},
				Mount = {
					Where = function(_, p)
						return at[p.UserId]
					end,
					Near = function()
						return true
					end,
					Busy = function()
						return nil
					end,
					Fresh = function()
						return true
					end,
					Put = function(_, p, x, y, z)
						at[p.UserId] = { x = x, y = y, z = z }
					end,
				},
				Story = {
					Did = function(_, _, step)
						return step == "mama"
					end,
				},
				Friends = {
					List = function()
						return table.move({ "m1", "m2", "m3", "m4", "m5", "m6" }, 1, friends or 6, 1, {})
					end,
					Team = function()
						return { "m1", "m2", "m3" }
					end,
					Get = function(_, _, id)
						return { line = "line_" .. id, stuff = "ink", coat = false, hat = false }
					end,
					Key = function(_, p, id)
						return "m_" .. p.UserId .. "_" .. string.sub(id, 2)
					end,
				},
			},
		})
		return h, at
	end

	local function lights(folder): number
		local n = 0
		for _, one in folder:GetChildren() do
			if one.Name == "HomeTells" then
				n += 1
			end
		end
		return n
	end

	-- On the phone nobody tells the ranch who is at home here (system friends): three of them, awake.
	local function friends(yard)
		yard.pals = {}
		for _, name in { "m4", "m5", "m6" } do
			yard.pals[name] = { line = "budling", stuff = "ink", coat = false, hat = false, size = 0 }
		end
	end

	describe("Home, waking", function()
		it(
			"tells of one thing, lights the others, gives the hands back, and a light stays until she was there",
			function()
				local h, at = boot()
				local Home = h:System("Home")
				Home:Morning("egg", function(player)
					local x, z = Home:Spot(player, -20, -10)
					return { x = x, z = z, act = "rock" }
				end)
				Home:Morning("mill", function(player)
					local x, z = Home:Spot(player, 24, 0)
					return { x = x, z = z, act = "ring" }
				end)
				local p = h:Join()
				h:Advance(1)
				p = h:Rejoin(p, 16 * 3600)
				at[p.UserId] = { x = 0, y = 0, z = 60 }
				h:Advance(3)
				local c = t.ClientHarness.new(h, p)
				local home = c.kernel:Get("Home")
				local told = {}
				home:Yard(p.UserId).ctx.Cue:Subscribe("Home.Tells", function(tell)
					table.insert(told, tell.name .. " " .. tell.act)
				end)
				c:Advance(0.5, FRAME)
				local frame = Rules.frame(home:Mine())
				c.character.PrimaryPart.CFrame = frame * CFrame.new(0, 3, 40)
				local yard = home:Yard(p.UserId)
				for _ = 1, 40 do -- until all of it stands
					if yard.extras.wake.On then
						break
					end
					c:Advance(0.25, FRAME)
				end
				local wake = yard.extras.wake
				expect(wake.On).toBe(true)
				c:Advance(10, FRAME)
				expect(wake.On).toBe(false)
				expect(#told).toBe(1) -- one voice
				expect(told[1]).toBe("egg rock")
				expect(lights(yard.folder)).toBe(4) -- and the two scenes of the night
				c.character.PrimaryPart.CFrame = frame * CFrame.new(-20, 3, -8)
				c:Advance(0.5, FRAME)
				expect(lights(yard.folder)).toBe(3)
				c:Advance(2, FRAME)
				expect(wake.On).toBe(false) -- once is enough
			end
		)

		it(
			"only shines when the work has had its own film, and is quick when nothing has happened",
			function()
				local h, at = boot()
				local p = h:Join()
				at[p.UserId] = { x = 0, y = 0, z = 0 }
				h:Advance(1)
				local c = t.ClientHarness.new(h, p)
				local home = c.kernel:Get("Home")
				c:Advance(0.5, FRAME)
				local frame = Rules.frame(home:Mine())
				c.character.PrimaryPart.CFrame = frame * CFrame.new(0, 3, 40)
				local yard = home:Yard(p.UserId)
				local wake, told = yard.extras.wake, 0
				yard.ctx.Cue:Subscribe("Home.Tells", function()
					told += 1
				end)
				c:Advance(8, FRAME)
				local real = yard.ctx.Get
				local film: any = { works = {} }
				local store = yard.ctx.Store.Get
				yard.ctx = setmetatable({
					Get = function(self, name)
						return if name == "Work" then {} else real(self, name)
					end,
					Store = setmetatable({
						Get = function(self, path)
							if path == "session.Work.morning" then
								return film
							elseif path == "session.Home.morning" then
								return { { name = "egg", x = 0, z = 0 }, { name = "mill", x = 9, z = 0 } }
							end
							return store(self, path)
						end,
					}, { __index = yard.ctx.Store }),
				}, { __index = yard.ctx })
				wake.ctx, wake.seen = yard.ctx, nil
				c:Advance(1, FRAME)
				expect(wake.On or lights(yard.folder) > 0).toBe(false) -- it lets the film of the work go first
				film = nil
				c:Advance(0.5, FRAME)
				expect(wake.On).toBe(false)
				expect(lights(yard.folder)).toBe(2)
				expect(told).toBe(0)
			end
		)

		it(
			"runs to her from the whole ranch when she was away for days, and drops what it was doing",
			function()
				local h, at = boot()
				local p = h:Join()
				at[p.UserId] = { x = 0, y = 0, z = 0 }
				h:Advance(1)
				local c = t.ClientHarness.new(h, p)
				local home = c.kernel:Get("Home")
				c:Advance(0.5, FRAME)
				local frame = Rules.frame(home:Mine())
				c.character.PrimaryPart.CFrame = frame * CFrame.new(0, 3, 44)
				local yard = home:Yard(p.UserId)
				friends(yard)
				c:Advance(6, FRAME)
				local folk, pranks = yard.extras.folk, yard.extras.pranks
				local names = { "m4", "m5" }
				c.world:Run(function()
					pranks:_begin(3, { id = "doll", who = names, x = 0, z = 16 })
				end)
				pranks._sync = function() end
				c:Advance(1, FRAME)
				expect(folk.all.m4.held).toBe(true)
				local far = folk.all.m6
				c.world:Run(function()
					far.critter:Place(frame * CFrame.new(0, 0, -40)) -- at the other end
					h:Session(p, "Home").missed = 1
					h.kernel.State:Dirty(p, { "session", "Home", "missed" })
				end)
				c:Advance(0.3, FRAME)
				c.world:Run(function()
					yard.extras.wake:_run()
				end)
				expect(folk.all.m4.held).toBeNil()
				expect(pranks.all[3] ~= nil).toBe(true) -- what they have built stands there
				c:Advance(12, FRAME)
				local me = c.character.PrimaryPart.Position
				for _, name in { "m4", "m5", "m6" } do
					local way = folk.all[name].critter.place.Position - me
					expect(math.sqrt(way.X ^ 2 + way.Z ^ 2) < 16).toBe(true)
				end
				expect(c:Problems()).toEqual({})
			end
		)

		it("finds two scenes of the night at the gate, and helps both of them once", function()
			local Pranks = t.Shared("Home", "Pranks")
			local h, at = boot()
			local p = h:Join()
			h:Advance(1)
			p = h:Rejoin(p, 16 * 3600)
			at[p.UserId] = { x = 0, y = 0, z = 60 }
			h:Advance(3)
			local list = h:Session(p, "Home").pranks
			expect(#list).toBe(2)
			local tells = {}
			for _, tell in h:Session(p, "Home").morning do
				tells[tell.name] = tell.act
			end
			expect(tells.prank1).toBe(list[1].id)
			expect(tells.prank2).toBe(list[2].id)
			expect(Pranks.ById[list[1].id].kind).toBe("needs")
			expect(Pranks.ById[list[2].id].kind).toBe("got")
			local c = t.ClientHarness.new(h, p)
			local home = c.kernel:Get("Home")
			c:Advance(0.5, FRAME)
			local yard = home:Yard(p.UserId)
			friends(yard)
			c.character.PrimaryPart.CFrame = Rules.frame(home:Mine()) * CFrame.new(0, 3, 36)
			local scenes = yard.extras.pranks
			for _ = 1, 60 do
				if scenes.all[1] and scenes.all[2] and not yard.extras.wake.On then
					break
				end
				c:Advance(0.25, FRAME)
			end
			local seen = {}
			for name, one in yard.extras.folk.all do
				table.insert(seen, name .. (if one.held then " held" else "") .. " " .. one.state)
			end
			table.sort(seen)
			for n, tell in list do
				if not scenes.all[n] then
					error(
						string.format(
							"scene %d %s wants %s; there: %s; settled %s, wakes %s; %s",
							n,
							tell.id,
							table.concat(tell.who, " "),
							table.concat(seen, ", "),
							tostring(yard.settled),
							tostring(yard.extras.wake.On),
							table.concat(c:Problems(), " / ")
						)
					)
				end
			end
			c:Advance(6, FRAME)
			local bag = h:System("Bag")
			local function has()
				local n = 0
				for _, kind in { "treat", "stuff" } do
					for _, count in h:Section(p, "Bag")[kind] do
						n += count
					end
				end
				return n
			end
			expect(bag ~= nil).toBe(true)
			local before = has()
			for n = 1, 2 do
				h:Advance(1)
				c.world:Run(function()
					scenes:Touch(n)
				end)
				expect(scenes.all[n].state).toBe("ends")
				c:Advance(6, FRAME)
				expect(scenes.all[n]).toBeNil()
				local after = has()
				expect(after > before).toBe(true)
				before = after
				h:Advance(1)
				h:Call(p, "Home.Prank", { n = n }) -- twice is once
				expect(has()).toBe(after)
			end
			for _, one in yard.extras.folk.all do
				expect(one.held).toBeNil()
			end
			expect(c:Problems()).toEqual({})
		end)

		it("plays all eight without a hitch", function()
			local Pranks = t.Shared("Home", "Pranks")
			local h, at = boot()
			local p = h:Join()
			at[p.UserId] = { x = 0, y = 0, z = 0 }
			h:Advance(1)
			local c = t.ClientHarness.new(h, p)
			local home = c.kernel:Get("Home")
			c:Advance(0.5, FRAME)
			c.character.PrimaryPart.CFrame = Rules.frame(home:Mine()) * CFrame.new(0, 3, 34)
			friends(home:Yard(p.UserId))
			c:Advance(6, FRAME)
			local names = {}
			for id in h:System("Home"):Pals(p) do
				table.insert(names, id)
			end
			table.sort(names)
			local scenes = home:Yard(p.UserId).extras.pranks
			for index, row in Pranks.List do
				local who = table.move(names, 1, math.min(#names, row.cast), 1, {})
				local list = { { id = row.id, who = who, x = 0, z = 16 } }
				h:Session(p, "Home").pranks = list
				c.world:Run(function()
					scenes:_begin(3, list[1])
				end)
				expect(scenes.all[3] ~= nil).toBe(true)
				scenes._sync = function() end
				c:Advance(5, FRAME)
				local scene = scenes.all[3]
				expect(scene.row.id).toBe(row.id)
				local given = 0
				scene.give = function()
					given += 1
				end
				scene.state, scene.t, scene.was = "ends", 0, 0
				c:Advance(6, FRAME)
				expect(given).toBe(1)
				expect(scenes.all[3]).toBeNil()
				expect(index > 0).toBe(true)
			end
			expect(c:Problems()).toEqual({})
		end)

		it("makes a house of the cake with one tap, when the lights reach", function()
			local h, at = boot(1)
			local p = h:Join()
			at[p.UserId] = { x = 0, y = 0, z = 0 }
			local Home, Big = h:System("Home"), h:System("Big")
			local slot = Home:Add(p, "made_cake", 0, -8)
			local other = Home:Add(p, "made_pumpkin", -20, 16)
			h:Advance(1)
			local c = t.ClientHarness.new(h, p)
			local home = c.kernel:Get("Home")
			c:Advance(0.5, FRAME)
			c.character.PrimaryPart.CFrame = Rules.frame(home:Mine()) * CFrame.new(0, 3, 6)
			c:Advance(2, FRAME)
			c.world:Run(function()
				c.kernel:Get("Big"):Find(Rules.key(p.UserId, slot)).tap()
			end)
			c:Advance(1.5, FRAME)
			expect(Big:Size(Rules.key(p.UserId, slot))).toBe(2)
			c.world:Run(function()
				c.kernel:Get("Big"):Find(Rules.key(p.UserId, other)).tap()
			end)
			c:Advance(1.5, FRAME)
			expect(Big:Size(Rules.key(p.UserId, other))).toBe(0) -- all three lights are in the cake: it only plays
			expect(c:Problems()).toEqual({})
		end)

		it("puts a present beside the first house, and four bricks come out of it", function()
			local h, at = boot()
			local p = h:Join()
			at[p.UserId] = { x = 0, y = 0, z = 0 }
			local Home, Big = h:System("Home"), h:System("Big")
			local slot = Home:Add(p, "toon/cottage", 10, 8)
			expect(Big:SetSize(p, Rules.key(p.UserId, slot), 2)).toBe(true)
			h:Advance(3)
			local c = t.ClientHarness.new(h, p)
			local home = c.kernel:Get("Home")
			c:Advance(0.5, FRAME)
			c.character.PrimaryPart.CFrame = Rules.frame(home:Mine()) * CFrame.new(10, 3, 24)
			c:Advance(8, FRAME)
			local yard = home:Yard(p.UserId)
			local gift = yard.extras.gift
			expect(gift.thing ~= nil).toBe(true)
			c.world:Run(function()
				gift:_open()
			end)
			c:Advance(3, FRAME)
			expect(gift.thing).toBeNil()
			local bricks = 0
			for _, want in yard.want do
				bricks += if want.recipe == "home_brick" then 1 else 0
			end
			expect(bricks).toBe(4)
		end)
	end)
end
