-- Why does the bear hug nobody? The real mount and land, with what the server thinks of her.
-- timeout 110 lune run scripts/runtime/worker -- labs/plush/hug.spec.luau
return function(t)
	t.it("hug", function()
		local Config = t.Shared("Plush", "Config")
		local h = t.TestKernel.new({ systems = { "big", "bag", "land", "friends", "mount", "plush" } })
		local p = h:Join()
		local Big, Mount, Land = h:System("Big"), h:System("Mount"), h:System("Land")
		for _, why in { "friend", "toon", "jelly", "clay", "plush" } do
			Big:Grant(p, why)
		end
		h:Advance(0.5)
		print(
			"size",
			Big:SetSize(p, Mount:Lead(p), 2),
			"is",
			Big:Size(Mount:Lead(p)),
			Big:Size(Mount:Lead(p), p)
		)
		local take = Mount.Take
		Mount.Take = function(self, player, why)
			local ok = take(self, player, why)
			print("take", why, ok)
			return ok
		end
		local mother, last = h:System("Plush")._mother, nil
		local step = mother.Step
		mother.Step = function(self, dt, folk)
			last = folk[p]
			return step(self, dt, folk)
		end
		for _, spot in { Config.HUG, Config.LIFT } do
			local wx, wz = Config.at(spot.x, spot.z)
			Mount:Put(p, wx, Land:Height(wx, wz), wz, "scene")
			for i = 1, 5 do
				h:Advance(1)
				local at = Mount:Where(p)
				print(
					i,
					at.land,
					at.x - Config.LAND.x,
					at.y,
					at.z - Config.LAND.z,
					"floor",
					Land:Floor(at.x, at.z),
					"busy",
					Mount:Busy(p),
					"behind",
					Mount:Behind(p),
					"moves",
					last and last.moves,
					last and last.far,
					"cord",
					h:Session(p, "Plush").cord,
					"size",
					Big:Size(Mount:Lead(p))
				)
			end
		end
		for _, line in t.warnings do
			print("WARN", line)
		end
	end)
end
