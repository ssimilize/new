-- What the things do when nobody asks them: pets come by themselves, neighbours see them, the seesaw gets her at once.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Vector3 = t.Roblox.Vector3
	local Yard = require("./Yard")(t)
	local FRAME = Yard.FRAME

	local function clean(c)
		expect(table.concat(c:Problems(), " ; ")).toBe("")
		expect(table.concat(c.kernel.Core.UI.Gaps(), " ; ")).toBe("")
	end
	local function toys(h, p)
		Yard.put(h, p, "toon_bouncer", 0, 2)
		Yard.put(h, p, "toon_fountain", 8, 6)
	end

	describe("Decor: a ranch full of toys", function()
		it("pets find a thing by themselves within a minute, and go home again", function()
			local _, _, c, _, parts = Yard.world({ lines = { "staticat", "cindlet" }, before = toys })
			Yard.stand(c, Vector3.new(4, 0, 20))
			local heard = Yard.heard(c, "Decor.Played")
			for _ = 1, 60 do
				c:Advance(1, 0.1)
				if #heard > 0 then
					break
				end
			end
			expect(#heard > 0).toBe(true)
			expect(heard[1][2]).toBe("pet")
			parts.play.next = math.huge -- nobody else goes now
			for _ = 1, 40 do
				c:Advance(0.5, 0.1)
				if parts.troupe.cast:Count() == 0 then
					break
				end
			end
			expect(parts.troupe.cast:Count()).toBe(0)
			clean(c)
		end)

		it("a player who walks into a thing plays with it, once, not every frame", function()
			local _, _, c = Yard.world({ before = toys })
			local heard = Yard.heard(c, "Decor.Played")
			Yard.stand(c, Vector3.new(0, 0, 14))
			c:Advance(0.5, FRAME)
			Yard.stand(c, Vector3.new(0, 0, 4))
			c:Advance(0.5, FRAME)
			expect(#heard).toBe(1)
			expect(heard[1][1]).toBe("toon_bouncer")
			expect(heard[1][2]).toBe("touch")
			clean(c)
		end)

		it("a giant lands: everything hops and stands again as it stood", function()
			local _, _, c, _, parts = Yard.world({ before = toys })
			Yard.stand(c, Vector3.new(4, 0, 20))
			local piece = parts.troupe.pieces.s1
			c:Advance(1, FRAME)
			local before, highest = piece:Frame("all").Position.Y, 0
			c.kernel.Core.Stage.Ground:Jolt(piece.At.Position, 1)
			for _ = 1, 90 do
				c:Advance(FRAME, FRAME)
				highest = math.max(highest, piece:Frame("all").Position.Y - before)
			end
			expect(highest > 0.5).toBe(true)
			expect(math.abs(piece:Frame("all").Position.Y - before) < 0.01).toBe(true)
			clean(c)
		end)

		it("another picture of the game calls every pet back in the same frame", function()
			local _, _, c, _, parts = Yard.world({ lines = { "staticat", "cindlet" }, before = toys })
			Yard.stand(c, Vector3.new(4, 0, 20))
			for _ = 1, 60 do
				c:Advance(1, 0.1)
				if parts.troupe.cast:Count() > 0 then
					break
				end
			end
			expect(parts.troupe.cast:Count() > 0).toBe(true)
			Yard.inside(c, function()
				c.kernel.Core.UI.Hud:Mode("show")
			end)
			expect(parts.troupe.cast:Count()).toBe(0)
			clean(c)
		end)

		it("the things of a neighbour stand on their grass while somebody is near", function()
			local h, _, c, _, parts = Yard.world({})
			local other = h:Join()
			h:System("Pets"):Welcome(other, "staticat")
			Yard.put(h, other, "toon_bouncer", 0, 2)
			c:Advance(1, 0.1)
			local plot = c:Store("global.Ranch.plots")
			local mine, theirs = "p" .. c:Store("session.Ranch.plot"), nil
			for key, row in plot do
				if key ~= mine and row.decor and next(row.decor) then
					theirs = key
				end
			end
			expect(theirs ~= nil).toBe(true)
			local Sky = t.Content("Sky")
			c.character.PrimaryPart.CFrame = Sky.plot(tonumber(string.sub(theirs, 2)))
				* t.Roblox.CFrame.new(0, 3, 20)
			c:Advance(2, 0.1)
			expect(parts.others[theirs] ~= nil).toBe(true)
			expect(parts.others[theirs].pieces.s1.Id).toBe("toon_bouncer")
			c.character.PrimaryPart.CFrame = t.Roblox.CFrame.new(0, 3000, 0)
			c:Advance(1.5, 0.1)
			expect(parts.others[theirs]).toBe(nil)
			clean(c)
		end)

		it("forty things cost little", function()
			local ids = {}
			for _, row in t.Content("Decor").List do
				table.insert(ids, row.id)
			end
			local _, _, c, _, parts = Yard.world({
				before = function(h, p)
					local Rules = t.Shared("Decor", "Rules")
					local placed, spot = {}, 0
					for index = 1, 40 do
						local id = ids[index * 2]
						spot = Rules.slot(placed)
						local x, z = Rules.near(placed, id, (index % 7 - 3) * 14, (index // 7 - 2) * 16)
						if x and z then
							placed[spot] = { id = id, x = x, z = z, turn = 0 }
							h:System("Decor"):Give(p, id)
							h:Call(p, "Decor.Place", { id = id, x = x, z = z, turn = 0 })
							h:Advance(1)
						end
					end
				end,
			})
			Yard.stand(c, Vector3.new(4, 0, 20))
			c:Advance(6, FRAME)
			local count = 0
			for _ in parts.troupe.pieces do
				count += 1
			end
			expect(count >= 30).toBe(true)
			-- The quieter of two rounds: a full PC holds up what reads much memory longer than it holds up the clock.
			local each = math.huge
			for _ = 1, 2 do
				for name, cost in c:Costs(2, FRAME) do
					if string.find(tostring(name), "Decor", 1, true) then
						each = math.min(each, cost.average)
					end
				end
			end
			expect(each < math.huge).toBe(true)
			expect(if each < 1.8 then "" else "a frame costs " .. tostring(each)).toBe("")
			clean(c)
		end)
	end)
end
