-- Whoever stands there alone and presses gets an answer within 0.3 s, at every size a body can have in the ring: night_1 of the real game, t 2676.
return function(t)
	t.describe("Alone at a giant in need", function()
		for _, kind in { "breakfast", "bath", "thorn" } do
			t.it("a press is answered at once: " .. kind, function()
				local Site, T = t.Shared("Care", "Site"), t.Shared("Care", "Thorn")
				local x, z = -20, 84
				if kind == "thorn" then -- before its paw
					local site = Site.of("g_toon_1")
					local px, pz = T.paw(site, 1)
					x, z = Site.into(site, Site.world(site, px + 6, pz + 26))
				end
				local w = require("./Phone")(t, { kind = kind, x = x, z = z })
				local Hills = w.c.kernel:Get("Hills")
				local lead = w.Mount:Lead(w.p)
				for _ = 1, 90 do
					w.Live(1)
					if Hills:Bed(w.key).on then
						break
					end
				end
				local seen = {}
				for want = 0, 3 do
					w.Big:SetSize(w.p, lead, want) -- a hill takes more lights than a round gives her: then she stays a house
					w.Live(2.2)
					local size, s = w.Big:Size(lead), w.View().s
					seen[size] = true
					local button = w.c.playerGui:FindFirstChild("Offer", true)
					t.expect({ kind, size, button ~= nil }).toEqual({ kind, size, true })
					w.c:Click(button)
					w.Live(0.3)
					local bed = Hills:Bed(w.key)
					t.expect({ kind, size, s.asked ~= nil and s.clock - s.asked < 0.4 and #s.thrown >= 3 })
						.toEqual({ kind, size, true })
					t.expect({ kind, size, bed.face ~= "asleep" }).toEqual({ kind, size, true })
				end
				t.expect({ seen[0], seen[1], seen[2] }).toEqual({ true, true, true })
				w.Live(3)
				t.expect(w.c:Problems()).toEqual({})
				-- out of the ring there is nothing to press
				w.Mount:Put(w.p, -900, 0, -900, "spec")
				w.Live(1.5)
				t.expect(w.View().s.offered).toBeNil()
			end)
		end
	end)
end
