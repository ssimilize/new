-- Building with one thumb: out of the bag, pulled, turned, through the four sizes, away; and what a neighbour sees of it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Things = t.Shared("Home", "Rules"), t.Shared("Home", "Things")
	local Vector2, Vector3, CFrame = t.Roblox.Vector2, t.Roblox.Vector3, t.Roblox.CFrame
	local FRAME = 1 / 30

	-- The body as the mount has it, without its laws: what throws her, what carries her, where she is.
	local function mount(c)
		local told = { flings = {}, carried = {}, busy = nil }
		local stand = {
			Busy = function()
				return told.busy
			end,
			Lead = function() end,
			Size = function()
				return 0
			end,
			Body = function() end,
			Place = function()
				return c.character.PrimaryPart.CFrame * CFrame.new(0, -3, 0)
			end,
			Take = function(_, why)
				told.busy = why
			end,
			Give = function()
				told.busy, told.carry = nil, nil
			end,
			Fling = function(_, y, x, z)
				table.insert(told.flings, Vector3.new(x or 0, y, z or 0))
			end,
			Carry = function(_, carry)
				told.carry = carry
				table.insert(told.carried, carry.hero)
				c.character.PrimaryPart.CFrame = carry.hero * CFrame.new(0, 3, 0)
			end,
		}
		local get = c.kernel.Get
		c.kernel.Get = function(self, name)
			return if name == "Mount" then stand else get(self, name)
		end
		return told
	end

	local function boot(before)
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
						return { "m1", "m2" }
					end,
					Team = function()
						return { "m1", "m2" }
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
		local p = h:Join()
		if before then
			before(h, p)
		end
		h:Step()
		local c = t.ClientHarness.new(h, p, { viewport = Vector2.new(568, 320) })
		c:Advance(1.2, FRAME)
		local home = c.kernel:Get("Home")
		return h, p, c, home, home:_parts()
	end
	local function inside(c, fn)
		c.world:Run(fn)
	end
	local function stand(c, site, x, z)
		c.character.PrimaryPart.CFrame = Rules.frame(site) * CFrame.new(x, 3, z)
		c:Advance(0.6, FRAME)
	end
	local function press(c, name)
		c:Click(c.playerGui:FindFirstChild(name, true) or error("nothing is called " .. name))
		c:Advance(0.6, FRAME)
	end
	local function pieces(h, p)
		return h:System("Home"):Pieces(p)
	end

	describe("Home, client", function()
		it("sets a house down, pulls, turns, grows and pockets it with one thumb", function()
			local h, p, c, home = boot(function(h, p)
				h:System("Bag"):Add(p, "thing", "toon/cottage", 2, "test")
			end)
			local site = home:Mine()
			expect(site.id).toBe("s15") -- nearest to the bridge
			stand(c, site, 0, 20)
			press(c, "HomeBuild")
			expect(home:Placing()).toBe(true)
			press(c, "Shelf_toon/cottage")
			c:Advance(1, FRAME)
			expect(pieces(h, p).p2.recipe).toBe("toon/cottage")
			expect(h:System("Bag"):Count(p, "thing", "toon/cottage")).toBe(1)
			local build = home:_parts().build
			local was = table.clone(pieces(h, p).p2)
			-- Pulled with a finger that starts on it.
			local piece = home:Root(Rules.key(p.UserId, "p2"))
			local at = c.world.workspace.CurrentCamera:WorldToScreenPoint(piece.At.Position)
			local finger = c:Finger(Vector2.new(at.X, at.Y))
			finger:Move(Vector2.new(at.X + 60, at.Y))
			c:Advance(0.1, FRAME)
			finger:Move(Vector2.new(at.X + 90, at.Y + 4))
			finger:Up()
			c:Advance(1, FRAME)
			local now = pieces(h, p).p2
			expect(now.x ~= was.x or now.z ~= was.z).toBe(true)
			press(c, "HomeTurn")
			expect(pieces(h, p).p2.turn).toBe(1)
			-- 2 friends and 2 for the step are 4 lights: a house costs 3, a hill 8.
			for size = 1, 2 do
				press(c, "HomeSize" .. size)
				c:Advance(1.5, FRAME)
				expect(pieces(h, p).p2.size).toBe(size)
				local want = Things.scale(Things.get("toon/cottage"), size)
				expect(math.abs(piece.Scale - want) < 0.02 * want).toBe(true)
			end
			press(c, "HomeSize3")
			expect(pieces(h, p).p2.size).toBe(2)
			press(c, "HomeSize0")
			c:Advance(1.5, FRAME)
			expect(pieces(h, p).p2.size).toBe(0)
			press(c, "HomeAway")
			c:Advance(0.6, FRAME)
			expect(pieces(h, p).p2).toBeNil()
			expect(home:Root(Rules.key(p.UserId, "p2"))).toBeNil()
			expect(h:System("Bag"):Count(p, "thing", "toon/cottage")).toBe(2)
			press(c, "HomeDone")
			expect(home:Placing()).toBe(false)
			expect(build.it).toBeNil()
			expect(c:Problems()).toEqual({})
		end)

		it("moves, turns, copies and pockets with a gamepad", function()
			local h, p, c, home = boot(function(h, p)
				h:System("Bag"):Add(p, "thing", "toon/sheep", 2, "test")
			end)
			stand(c, home:Mine(), 0, 20)
			local build = home:_parts().build
			c:UseGamepad(true)
			inside(c, function()
				home:Build("toon/sheep")
			end)
			c:Advance(1.5, FRAME)
			local was = table.clone(pieces(h, p).p2)
			build.pad.push = Vector2.new(1, 0)
			c:Advance(0.5, FRAME)
			build.pad.push = Vector2.zero
			c:Advance(1.5, FRAME)
			expect(pieces(h, p).p2.x > was.x).toBe(true)
			c:Press("ButtonX")
			c:Advance(1, FRAME)
			expect(pieces(h, p).p2.turn).toBe(1)
			c:Press("ButtonY")
			c:Advance(2, FRAME)
			expect(pieces(h, p).p3.recipe).toBe("toon/sheep")
			expect(build.it.slot).toBe("p3")
			c:Press("ButtonB")
			c:Advance(1.5, FRAME)
			expect(pieces(h, p).p3).toBeNil()
			c:Press("ButtonA") -- picks up what lies nearest
			c:Advance(0.5, FRAME)
			expect(build.it ~= nil).toBe(true)
			c:Press("ButtonA") -- and sets it down
			c:Press("ButtonB")
			c:Advance(0.5, FRAME)
			expect(home:Placing()).toBe(false)
			expect(c:Problems()).toEqual({})
		end)

		it("begins with the cross held to the right or with B, and walks between lawn and tray", function()
			local h, p, c, home = boot(function(h, p)
				h:System("Bag"):Add(p, "thing", "toon/sheep", 2, "test")
			end)
			stand(c, home:Mine(), 0, 20)
			c:UseGamepad(true)
			c:Advance(0.5, FRAME)
			local build = home:_parts().build
			c:KeyDown("DPadRight")
			c:Advance(0.2, FRAME)
			expect(home:Placing()).toBe(false) -- so long it may still be the map
			c:Advance(0.3, FRAME)
			expect(home:Placing()).toBe(true)
			c:KeyUp("DPadRight")
			c:Advance(1, FRAME)
			expect(c:Selected()).toBeNil()
			c:Press("DPadUp")
			expect(c:Selected().Name).toBe("Shelf_toon/sheep")
			c:Press("ButtonB")
			expect(c:Selected()).toBeNil()
			expect(home:Placing()).toBe(true) -- only off the cards
			c:Press("DPadUp")
			c:Press("ButtonA")
			c:Advance(0.5, FRAME)
			expect(build.it ~= nil and build.it.recipe).toBe("toon/sheep")
			expect(c:Selected()).toBeNil()
			local size = build.it.spot.size
			c:Press("DPadUp")
			expect(c:Selected().Name).toBe("HomeSize" .. size)
			c:Press("ButtonB")
			-- The pad goes away with its stick pushed: the thing stops.
			local pad = build.pad
			pad.push = t.Roblox.Vector2.new(1, 0)
			c:UseGamepad(false)
			expect(pad.push.Magnitude).toBe(0)
			inside(c, function()
				build:Choose(nil)
				build:Close()
			end)
			c:Advance(1, FRAME)
			c:Press("B")
			c:Advance(0.3, FRAME)
			expect(home:Placing()).toBe(true)
			expect(c:Problems()).toEqual({})
			expect(Rules.count(pieces(h, p))).toBe(2)
		end)

		it("keeps what is asked while the first answer is on its way", function()
			local h, p, c, home = boot(function(h, p)
				h:System("Bag"):Add(p, "thing", "toon/sheep", 1, "test")
			end)
			stand(c, home:Mine(), 0, 20)
			local build = home:_parts().build
			inside(c, function()
				home:Build("toon/sheep")
				build:Turn()
				build:Turn()
				build:Size(1)
				build:Choose(nil)
			end)
			c:Advance(2.5, FRAME)
			local sheep = pieces(h, p).p2
			expect(sheep.turn).toBe(2)
			expect(sheep.size).toBe(1)
			inside(c, function()
				home:Build("toon/sheep") -- there is no second one
			end)
			c:Advance(1.5, FRAME)
			expect(Rules.count(pieces(h, p))).toBe(2)
			expect(next(home:_parts().mine.coming)).toBeNil()
			expect(c:Problems()).toEqual({})
		end)

		it("leaves standing what the steps have brought", function()
			local h, p, c, home = boot(function(h, p)
				h:Section(p, "Home").step = 10
				h.kernel.State:Dirty(p, { "profile", "Home", "step" })
			end)
			stand(c, home:Mine(), 0, 30)
			c:Advance(2, FRAME)
			local gains = home:_parts().mine.extras.gains
			for _, id in { "bell", "hem", "flag", "little" } do
				expect(gains.all[id] ~= nil).toBe(true)
			end
			inside(c, function()
				gains:_ring()
			end)
			c:Advance(1, FRAME)
			expect(home:_parts().mine.extras.box.thing ~= nil).toBe(true)
			expect(home:_parts().mine.extras.sign.thing).toBeNil() -- there is no step after the tenth
			expect(h:System("Home"):Step(p)).toBe(10)
			expect(c:Problems()).toEqual({})
		end)

		it("shows a neighbour's ranch, in the sizes it has, and lets go of it", function()
			local b
			local h, _, c, home = boot(function(h)
				b = h:Join()
				h:System("Bag"):Add(b, "thing", "toon/cottage", 1, "test")
				h:Call(b, "Home.Place", { recipe = "toon/cottage", x = 10, z = 0, turn = 3 })
				h:Advance(1)
				h:Call(b, "Big.Size", { key = Rules.key(b.UserId, "p2"), size = 2 })
			end)
			local site = h:System("Home"):Site(b)
			stand(c, site, 0, 30)
			c:Advance(3, FRAME)
			local key = Rules.key(b.UserId, "p2")
			local piece = home:Root(key)
			expect(piece ~= nil).toBe(true)
			expect(math.abs(piece.Scale - Things.scale(Things.get("toon/cottage"), 2)) < 0.05).toBe(true)
			expect(home:_parts().here()).toBe(false) -- not invited
			h:Call(b, "Big.Size", { key = key, size = 0 })
			c:Advance(2, FRAME)
			expect(piece.Scale < 0.2).toBe(true)
			local folder = home:_parts().others[b.UserId].folder
			h:Leave(b)
			c:Advance(2, FRAME) -- the server here steps once a second, and the phone looks four times a second
			expect(home:Root(key)).toBeNil()
			expect(folder.Parent).toBeNil()
			expect(c:Problems()).toEqual({})
		end)

		it("plays with what one walks into, and a hill does not swallow anybody", function()
			local h, p, c, home, parts = boot(function(h, p)
				h:System("Bag"):Add(p, "thing", "toon_bouncer", 1, "test")
				h:System("Home"):Add(p, "toon_bouncer", 10, 0)
			end)
			local told = mount(c)
			stand(c, home:Mine(), 30, 20)
			c:Advance(1, FRAME)
			local slot = h:System("Home"):Find(p, "toon_bouncer")
			local piece = parts.mine.pieces[slot]
			local spot = parts.mine.want[slot]
			local played = 0
			parts.mine:Extra("spec", {
				Played = function()
					played += 1
				end,
			})
			stand(c, home:Mine(), spot.x, spot.z)
			expect(played).toBe(1)
			c:Advance(1, FRAME)
			expect(#told.flings >= 1).toBe(true) -- a trampoline throws her body, not only her picture
			expect(told.flings[1].Y > 30).toBe(true)
			table.clear(told.flings)
			stand(c, home:Mine(), 40, 20)
			c:Advance(4, FRAME)
			stand(c, home:Mine(), spot.x + 1, spot.z)
			h:Call(p, "Big.Size", { key = Rules.key(p.UserId, slot), size = 2 })
			c:Advance(0.2, FRAME)
			c:Advance(1, FRAME)
			expect(#told.flings >= 1).toBe(true)
			c:Advance(2, FRAME)
			expect(piece.Scale > 2).toBe(true)
			expect(
				(piece.At.Position - Vector3.new(0, piece.At.Y, 0) - (Rules.frame(home:Mine()) * Vector3.new(
					spot.x,
					0,
					spot.z
				))).Magnitude < 0.1
			).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("carries her through the mount, and lets her down where the toy says", function()
			local _, _, c, home, parts = boot(function(h, p)
				h:System("Home"):Add(p, "toon/cottage", 10, 0)
			end)
			local told = mount(c)
			stand(c, home:Mine(), 10, 4)
			local yard = parts.mine
			local slot, piece = next(yard.pieces)
			for other, one in yard.pieces do
				if one.Id == "toon/cottage" then
					slot, piece = other, one
				end
			end
			expect(slot ~= nil).toBe(true)
			local guest, done = yard.player, nil
			c.character.PrimaryPart.CFrame = piece.At * CFrame.new(0, 3, 2)
			inside(c, function()
				guest.piece = piece
				guest.tall = 1
				guest:Ride(
					function(share)
						return piece.At * CFrame.new(0, 10 * share, 0)
					end,
					1,
					{
						act = "stand",
						out = (piece.At * CFrame.new(0, 0, 8)).Position,
						done = function(cut)
							done = cut
						end,
					}
				)
			end)
			expect(told.busy).toBe("home")
			c:Advance(0.8, FRAME)
			expect(told.carry ~= nil and told.carry.pose).toBe("stand")
			expect(done).toBeNil()
			c:Advance(1, FRAME)
			expect(done).toBe(false)
			expect(told.busy).toBeNil()
			local last = told.carried[#told.carried].Position
			local off = piece:Out((piece.At * CFrame.new(0, 0, 8)).Position)
			expect((last - off).Magnitude < 1).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("gives a finger what stands there, only while she does not build", function()
			local _, p, c, home, parts = boot(function(h, p)
				h:System("Home"):Add(p, "toon_bouncer", 10, 0)
			end)
			stand(c, home:Mine(), 20, 10)
			c:Advance(1, FRAME)
			local Big = c.kernel:Get("Big")
			local slot, piece
			for other, one in parts.mine.pieces do
				if one.Id == "toon_bouncer" then
					slot, piece = other, one
				end
			end
			local key = Rules.key(p.UserId, slot)
			local thing = Big:Find(key)
			expect(thing.key).toBe(key)
			expect(thing.purse).toBe("home")
			expect(thing.natural).toBe(1)
			expect(thing.rim).toBe(true)
			local eye = piece.At.Position + Vector3.new(0, 30, 40)
			expect(Big:Under(eye, (thing.at - eye).Unit)).toBe(thing)
			expect(Big:Under(eye, Vector3.yAxis)).toBeNil()
			expect(table.find(Big:Near(piece.At.X, piece.At.Z, 5), thing) ~= nil).toBe(true)
			local played, tell = 0, parts.mine.played
			parts.mine.played = function(...)
				played += 1
				tell(...)
			end
			inside(c, function()
				Big:Nod(thing, "hold")
				thing.tap()
			end)
			expect(played).toBe(1)
			press(c, "HomeBuild")
			expect(#Big:Near(piece.At.X, piece.At.Z, 5)).toBe(0)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
