-- The doors for others: who counts what stands here, who draws it in another size, who moves the whole ranch.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Things = t.Shared("Home", "Rules"), t.Shared("Home", "Things")
	local CFrame = t.Roblox.CFrame
	local FRAME = 1 / 30

	local function boot()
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
		return h, h:Join()
	end

	describe("Home, doors", function()
		it("says when something changed, lets nobody build in a hush, and knows three hills", function()
			local h, p = boot()
			local Home, Big = h:System("Home"), h:System("Big")
			local news = {}
			h.kernel.Bus:Subscribe("Home.Changed", function(_, what)
				table.insert(news, what)
			end)
			local slot = Home:Add(p, "toon/cottage", 10, -4)
			expect(#news).toBe(1)
			expect(news[1].owner).toBe(p.UserId)
			local rev = news[1].rev
			local key = Rules.key(p.UserId, slot)
			expect(Big:SetSize(p, key, 1)).toBe(true)
			expect(#news).toBe(2)
			expect(news[2].rev).toBe(rev) -- a size comes to the neighbours through Big
			Home:Hush(p, true)
			expect(h:Reject(p, "Home.Move", { slot = slot, x = 12, z = -4, turn = 0 })).toBe("Not just now.")
			Home:Hush(p, false)
			h:Advance(1)
			h:Call(p, "Home.Move", { slot = slot, x = 12, z = -4, turn = 0 })
			for index = 1, 3 do
				local other = Home:Add(p, "toon/sheep", -20 + index * 6, 0)
				Home:Pieces(p)[other].size = 3
			end
			local look = Big:Look(key, p)
			expect(look.cap).toBe(2)
			expect(look.hand).toBe(3)
			local stranger = h:Join()
			expect(Big:Look(key, stranger).hand).toBeNil()
		end)

		it("draws another size and another place for a while, and comes back", function()
			local h, p = boot()
			local slot = h:System("Home"):Add(p, "toon/cottage", 0, 10)
			h:Step()
			local c = t.ClientHarness.new(h, p)
			c:Advance(1, FRAME)
			local home = c.kernel:Get("Home")
			local frame = Rules.frame(home:Mine())
			c.character.PrimaryPart.CFrame = frame * CFrame.new(20, 3, 20)
			c:Advance(1, FRAME)
			local piece = home:Root(Rules.key(p.UserId, slot))
			local thing = Things.get("toon/cottage")
			local size, moved
			local off = home:RegisterSizes("test", function(user, which)
				return if user == p.UserId and which == slot then size else nil
			end)
			home:RegisterFrame("test", function()
				return moved
			end)
			size = 2
			c:Advance(3, FRAME)
			expect(math.abs(piece.Scale / Things.scale(thing, 2) - 1) < 0.03).toBe(true)
			expect(h:System("Home"):Pieces(p)[slot].size).toBe(0)
			size = nil
			c:Advance(3, FRAME)
			expect(math.abs(piece.Scale / Things.scale(thing, 0) - 1) < 0.03).toBe(true)
			off()
			local yard = home:Yard()
			local function gate()
				return yard.extras.place.pieces.gate.At
			end
			local stood = frame:ToObjectSpace(gate()).Position
			moved = frame * CFrame.new(0, 6, 12) -- near: what is far and small is not drawn at all
			c:Advance(0.2, FRAME)
			expect((piece.At.Position - (moved * CFrame.new(0, 0, 10)).Position).Magnitude < 0.1).toBe(true)
			expect((moved:ToObjectSpace(gate()).Position - stood).Magnitude < 0.1).toBe(true) -- all of it goes along
			expect(yard:Has(moved.Position)).toBe(true)
			expect(yard:Has(moved.Position - t.Roblox.Vector3.new(0, 30, 0))).toBe(false)
			expect(yard.walks).toBe(true)
			expect(yard.extras.place.pieces.eye).toBeNil() -- on his feet he has a head of his own
			c:Advance(1.5, FRAME) -- he lies down there: a ranch like any other, on the ground of that land
			expect(yard.walks).toBe(false)
			expect(yard.deck).toBe(Rules.key(p.UserId, "p0"))
			expect(yard.extras.place.pieces.eye ~= nil).toBe(true)
			expect((piece.At.Position - (frame * CFrame.new(0, 0, 22)).Position).Magnitude < 0.1).toBe(true)
			moved = nil
			c:Advance(0.2, FRAME)
			expect((frame:ToObjectSpace(gate()).Position - stood).Magnitude < 0.1).toBe(true)
			expect(yard.deck).toBeNil()
			expect(not piece.gone and home:Root(Rules.key(p.UserId, slot)) == piece).toBe(true)
			expect((piece.At.Position - (frame * CFrame.new(0, 0, 10)).Position).Magnitude < 0.1).toBe(true)
			local seconds
			c.world:Run(function()
				seconds = home:Act(nil, slot)
			end)
			expect(seconds > 1).toBe(true) -- a house knocks back
			c:Advance(2, FRAME)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
