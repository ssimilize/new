-- Every piece of these worlds, played with by a player, by a small pet and by a giant. acts_<world>.spec runs one each.
return function(t, worlds: { string })
	local describe, it, expect = t.describe, t.it, t.expect
	local Decor = t.Content("Decor")
	local Yard = require("./Yard")(t)

	describe("Decor: every thing does something", function()
		for _, world in worlds do
			it(world .. ": touched, visited and stepped on", function()
				local _, _, c, _, parts = Yard.world({ lines = { "staticat", "cindlet" } })
				local troupe = parts.troupe
				parts.play.next, parts.play.giant = math.huge, math.huge -- nobody comes unasked
				local bad = {}
				local all = table.clone(Decor.List)
				table.move(Decor.Season, 1, #Decor.Season, #all + 1, all)
				for index, row in all do
					if row.world ~= world then
						continue
					end
					for _, how in { "touch", "pet", "giant" } do
						Yard.stand(c, t.Roblox.Vector3.new(40, 0, 50)) -- or she would stand inside the new thing
						Yard.inside(c, function()
							troupe:Sync({ s1 = { id = row.id, x = 2, z = 6, turn = index % 8 } })
						end)
						c:Advance(0.3, Yard.FRAME)
						local piece = troupe.pieces.s1
						Yard.inside(c, function()
							local guest = troupe.player
							Yard.stand(c, t.Roblox.Vector3.new(4 + row.size + 2, 0, 12))
							if how ~= "touch" then
								local lines = troupe.cast:Near(piece.At.Position, 300, 1)
								guest = lines[1] and troupe.cast:Take(lines[1], 8)
								if not guest then
									table.insert(bad, row.id .. ": nobody came")
									return
								end
								guest.piece = piece
							end
							if not piece:Touch(guest, how) and how ~= "giant" then
								table.insert(bad, row.id .. " did not answer " .. how)
							end
						end)
						local moved = false
						for _ = 1, 6 do
							c:Advance(0.15, Yard.FRAME)
							moved = moved or piece:Playing() or piece.all.awake
							for _, part in piece.order do
								moved = moved or part.awake
							end
						end
						if not moved then
							table.insert(bad, row.id .. " lies still after " .. how)
						end
						local waited = 0
						while
							waited < 16 and (troupe.player.ride or troupe.cast:Count() > 0 or piece:Playing())
						do
							c:Advance(0.5, 0.1)
							waited += 0.5
						end
						-- Whatever happened, it is at rest again and nobody hangs in it.
						if troupe.player.ride then
							table.insert(bad, row.id .. " does not let go after " .. how)
						end
						Yard.inside(c, function()
							troupe:Sync({})
						end)
					end
				end
				for _, problem in c:Problems() do
					table.insert(bad, problem)
				end
				expect(table.concat(bad, " ; ")).toBe("")
				expect(table.concat(c.kernel.Core.UI.Gaps(), " ; ")).toBe("")
			end)
		end
	end)
end
