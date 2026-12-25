-- A tower sways, leans over and thinks when something is put on it, and stands still for whoever is on it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Sway = t.Shared("Home", "Rules"), t.Shared("Home", "Sway")
	local Stack, CFrame = t.Shared("Home", "Stack"), t.Roblox.CFrame
	local FRAME = 1 / 30

	describe("Home, how a tower sways", function()
		it("more the higher and thinner, never too far, and it stays", function()
			local low, high = 0, 0
			for beat = 0, 32, 0.25 do
				low = math.max(low, math.abs(Sway.breath(16, 8, beat)))
				high = math.max(high, math.abs(Sway.breath(80, 8, beat)))
				expect(math.abs(Sway.breath(300, 1, beat)) <= 2.5).toBe(true)
			end
			expect(high > 2 * low).toBe(true)
			expect(Sway.lean(80, 8, 5) > Sway.lean(80, 8, 40)).toBe(true)
			expect(Sway.lean(80, 8, 200)).toBe(0)
			expect(Sway.think(0)).toBe(0)
			expect(Sway.think(0.8) > 0.9).toBe(true)
			local last = 0
			for since = 0, Sway.LONG + 1, 0.02 do
				local now = Sway.think(since)
				expect(math.abs(now) <= 1.06).toBe(true)
				expect(math.abs(now - last) < 0.16).toBe(true) -- no jump anywhere
				last = now
			end
			expect(Sway.think(Sway.LONG)).toBe(0)
			expect(Sway.joint(100, 3)).toBe(Sway.MOST / 3)
		end)
	end)

	describe("Home, the top of a tower", function()
		it("is the highest thing that carries a player", function()
			local house = { recipe = "toon/cottage", x = 0, z = 0, turn = 0, size = 1 }
			local pieces: any = { p1 = house }
			local slot, high = Stack.summit(pieces, "p1")
			expect(slot).toBe("p1")
			pieces.p2 = { recipe = "toon/cottage", x = 0, z = 0, turn = 0, size = 1, on = "p1", at = "top" }
			local second, higher = Stack.summit(pieces, "p1")
			expect(second).toBe("p2")
			expect(math.abs(higher - 2 * high) < 0.01).toBe(true)
			pieces.p3 = { recipe = "toon/sheep", x = 0, z = 0, turn = 0, size = 0, on = "p2", at = "top" }
			expect((Stack.summit(pieces, "p1"))).toBe("p2") -- nobody stands on a lamb
		end)
	end)

	describe("Home, a tower on the lawn", function()
		it("leans while nobody is on it, and is straight for somebody who is", function()
			local slots = {}
			local h = t.TestKernel.new({
				systems = { "big", "bag", "home" },
				stubs = {
					Land = {
						Height = function()
							return 0
						end,
					},
					Mount = {
						Where = function()
							return nil
						end,
						Busy = function()
							return nil
						end,
					},
					Friends = {
						List = function()
							return {}
						end,
						Team = function()
							return {}
						end,
						Get = function()
							return nil
						end,
						Key = function(_, p, id)
							return "m_" .. p.UserId .. "_" .. id
						end,
					},
				},
			})
			local p = h:Join()
			local Home, Big = h:System("Home"), h:System("Big")
			Home:RegisterLights("spec", function()
				return 30
			end)
			h:System("Bag"):Add(p, "thing", "toon/cottage", 3, "test")
			slots[1] = Home:Add(p, "toon/cottage", 0, 0)
			expect(Big:SetSize(p, Rules.key(p.UserId, slots[1]), 1)).toBe(true)
			local phone
			local function on(below)
				h:Advance(1.2)
				local where = { recipe = "toon/cottage", x = 0, z = 0, turn = 0, on = below, at = "top" }
				local slot
				if phone then -- what one asks for oneself comes with the answer
					local ok, news = phone:Request("Home.Place", where)
					expect(ok).toBe(true)
					slot = news.slot
				else
					slot = h:Call(p, "Home.Place", where).slot
				end
				expect(Big:SetSize(p, Rules.key(p.UserId, slot), 1)).toBe(true)
				return slot
			end
			slots[2] = on(slots[1])
			h:Step()
			local c = t.ClientHarness.new(h, p)
			phone = c
			local home = c.kernel:Get("Home")
			-- A mount that carries her where the ride says, and no more than that.
			local carrier: any = {}
			function carrier:Body() end
			function carrier:Busy() end
			function carrier:Take() end
			function carrier:Give() end
			function carrier:Fling() end
			function carrier:Lead() end
			function carrier:Size()
				return 0
			end
			function carrier:Place()
				return c.character.PrimaryPart.CFrame * CFrame.new(0, -3, 0)
			end
			function carrier:Carry(what)
				c.character.PrimaryPart.CFrame = what.hero * CFrame.new(0, 3, 0)
			end
			local get = c.kernel.Get
			c.kernel.Get = function(kernel, name)
				return if name == "Mount" then carrier else get(kernel, name)
			end
			local frame = Rules.frame(home:Mine())
			local function stand(x, y, z, seconds)
				c.character.PrimaryPart.CFrame = frame * CFrame.new(x, y, z)
				c:Advance(seconds, FRAME)
			end
			stand(0, 3, 30, 3)
			local yard = home:_parts().mine
			expect(c:Problems()).toEqual({})
			expect(yard.want[slots[2]] ~= nil).toBe(true)
			local function tip(slot)
				local piece, spot = yard.pieces[slot], yard.want[slot]
				if not piece then
					local there = {}
					for name in yard.pieces do
						table.insert(there, name)
					end
					error(
						string.format(
							"%s is not drawn: server %s, phone %s, same yard %s, faults %s, wanted %s, hidden %s, open %s, drawn are %s, she is at %s",
							slot,
							tostring(Home:Pieces(p)[slot] ~= nil),
							tostring((c:Store("profile.Home.pieces") or {})[slot] ~= nil),
							tostring(home:_parts().mine == yard),
							table.concat(c:Problems(), " / "),
							tostring(spot ~= nil),
							tostring(spot and yard:_hidden(spot)),
							tostring(yard.open),
							table.concat(there, " "),
							tostring(yard.at)
						)
					)
				end
				local up = piece.At.UpVector
				return math.deg(math.acos(math.clamp(up.Y, -1, 1)))
			end
			local most = 0
			for _ = 1, 30 do
				c:Advance(0.2, FRAME)
				most = math.max(most, tip(slots[2]))
			end
			expect(most > 0.2).toBe(true)
			expect(most < 5).toBe(true)
			expect(tip(slots[1]) < 0.01).toBe(true) -- its foot stands
			slots[3] = on(slots[2])
			for _ = 1, 30 do -- the news of it take a second
				h:Advance(0.2)
				if yard.pieces[slots[3]] then
					break
				end
				c:Advance(0.1, FRAME)
			end
			local far = 0
			for _ = 1, 40 do
				c:Advance(0.1, FRAME)
				far = math.max(far, tip(slots[3]))
			end
			expect(far > most + 2).toBe(true) -- it leans over, thinks ...
			c:Advance(3, FRAME)
			expect(tip(slots[3]) < far / 2).toBe(true) -- ... and stays
			stand(0, 30, 0, 1.5)
			c.character.PrimaryPart.CFrame = frame * CFrame.new(0, 30, 0)
			c:Advance(0.1, FRAME)
			expect(tip(slots[3]) < 0.05).toBe(true)
			expect(next(yard.loose)).toBeNil()

			-- The rope behind it: up, and down again.
			local ropes = yard.extras.ropes
			local rope = ropes.all[slots[1]]
			local top, high = Stack.summit(yard.want, slots[1])
			expect(top).toBe(slots[3])
			expect(math.abs(rope.tip.Y - high - 1) < 0.1).toBe(true)
			local function climb()
				c.world:Run(function()
					ropes:Climb(slots[1])
				end)
				c:Advance(2.5, FRAME)
				return c.character.PrimaryPart.Position.Y
			end
			c.character.PrimaryPart.CFrame = CFrame.new(rope.foot.X, rope.foot.Y + 3, rope.foot.Z)
			c:Advance(0.2, FRAME)
			expect(climb() > high).toBe(true)
			c.character.PrimaryPart.CFrame = CFrame.new(rope.on.X, high + 3, rope.on.Z)
			c:Advance(0.2, FRAME)
			expect(climb() < 12).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
