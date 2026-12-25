return function(t)
	t.it("x", function()
		local a, B = os.clock(), os.clock()
		local w = require("./Phone")(t)
		print("boot", os.clock() - a, os.clock())
		local bed = w.c.kernel:Get("Hills"):Bed(w.key)
		for _ = 1, 40 do
			a = os.clock()
			local done = w.Follow(5)
			local s = w.See()
			local p = s.play
			local at = w.client:Place().Position
			local x, z = t.Shared("Care", "Site").into(w.site, at.X, at.Z)
			print(w.client:Busy(), w.Mount:Busy(w.p), w.client:Afoot(), w.client:Lead(), #w.c:Problems())
			print(
				string.format("%.1f s", os.clock() - a),
				done,
				s.stage,
				p.step,
				p.berries,
				p.flour,
				p.egg.out,
				string.format(
					"egg %.0f %.0f me %.0f %.0f %.0f size %d",
					p.egg.x,
					p.egg.z,
					x,
					at.Y,
					z,
					w.client:Size()
				),
				p.dough,
				p.good,
				p.flops,
				w.View() and w.View().built,
				bed and bed.face
			)
			if os.clock() - B > 60 or done then
				break
			end
		end
		print(table.concat(w.c:Problems(), "|"):sub(1, 1500))
		print(table.concat(t.warnings, "|"):sub(1, 1500))
	end)
end
