-- The shop corner: always there, answers everybody, opens what it keeps, cannot be moved or bought.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Yard = require("./Yard")(t)
	local Decor, Vector3 = t.Content("Decor"), t.Roblox.Vector3
	local FRAME = Yard.FRAME
	local IDS = { "corner_wagon", "corner_chest", "corner_mirror" }

	local function clean(c)
		expect(table.concat(c:Problems(), " ; ")).toBe("")
		expect(table.concat(c.kernel.Core.UI.Gaps(), " ; ")).toBe("")
	end

	describe("Decor: the shop corner", function()
		it("each of the three answers feet, a finger, a pet and a giant, and is at rest again", function()
			local _, _, c, _, parts = Yard.world({ lines = { "staticat", "cindlet" } })
			local troupe, bad = parts.troupe, {}
			Yard.stand(c, Vector3.new(26, 0, 24))
			c:Advance(1, FRAME)
			parts.play.next, parts.play.giant = math.huge, math.huge
			for _, id in IDS do
				local piece = troupe.pieces[id]
				local rest = piece:Frame(piece.order[2] and piece.order[2].name or "all")
				for _, how in { "touch", "pet", "giant" } do
					Yard.inside(c, function()
						local guest = troupe.player
						if how ~= "touch" then
							guest = troupe.cast:Take(troupe.cast:Near(piece.At.Position, 300, 1)[1], 7)
							guest.piece = piece
						end
						if not piece:Touch(guest, how) then
							table.insert(bad, id .. " did not answer " .. how)
						end
					end)
					c:Advance(0.1, FRAME)
					local moves = piece:Playing() or piece.all.awake
					for _, part in piece.order do
						moves = moves or part.awake
					end
					if not moves then
						table.insert(bad, id .. " lies still after " .. how)
					end
					c:Advance(10, 0.1)
				end
				local now = piece:Frame(piece.order[2] and piece.order[2].name or "all")
				if (now.Position - rest.Position).Magnitude > 0.1 then
					table.insert(bad, id .. " did not come back")
				end
			end
			expect(table.concat(bad, " ; ")).toBe("")
			clean(c)
		end)

		it(
			"a finger on the chest opens the chest; Hermann and the mirror manage without their systems",
			function()
				local _, _, c, _, parts = Yard.world()
				Yard.stand(c, Vector3.new(36, 0, 24))
				c:Advance(3, FRAME)
				Yard.inside(c, function()
					local troupe = parts.troupe
					troupe.pieces.corner_wagon:Touch(troupe.player, "tap")
					troupe.pieces.corner_mirror:Touch(troupe.player, "tap")
				end)
				c:Advance(1, FRAME)
				expect(c.kernel.Router:Current()).toBe(nil)
				Yard.inside(c, function()
					parts.troupe.pieces.corner_chest:Touch(parts.troupe.player, "tap")
				end)
				c:Advance(1.2, FRAME)
				expect(tostring(c.kernel.Router:Current())).toBe("Decor.Chest")
				clean(c)
			end
		)

		it("nobody can buy, own or place them, and no save drives them away", function()
			local h, p, c, _, parts = Yard.world({
				before = function(h, p)
					h:System("Pets"):AddHearts(p, "staticat", 50)
				end,
			})
			for _, id in IDS do
				expect(Decor.ById[id]).toBe(nil)
				h:Advance(2)
				h:Reject(p, "Decor.Buy", { id = id, have = 0 })
				h:Reject(p, "Decor.Place", { id = id, x = 0, z = 0, turn = 0 })
			end
			h:Advance(2)
			h:System("Decor"):Give(p, "toon_bouncer")
			c:Advance(1, FRAME)
			c:Request("Decor.Place", { id = "toon_bouncer", x = 0, z = 6, turn = 0 })
			c:Advance(2, FRAME)
			local count = 0
			for _ in parts.troupe.pieces do
				count += 1
			end
			expect(count).toBe(4)
			clean(c)
		end)
	end)
end
