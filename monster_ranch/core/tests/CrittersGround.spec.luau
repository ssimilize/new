-- Who sits, lies, sleeps or eats does it ON the ground: nothing of her sinks into it, and the bowl stands under her mouth.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Help = require("./CrittersHelp")(t)
	local client, steps = Help.client, Help.steps

	-- How far she may reach into the grass, as a share of her height. Upper legs press into it a little on purpose.
	local SINKS = { sit = 0.04, lie = 0.08, sleep = 0.12, eat = 0.04 }

	describe("Critters: on the ground", function()
		it("sits, lies, sleeps and eats on it in every form", function()
			local c, Critters, g = client()
			for form = 1, 4 do
				local pet = Critters.New({
					line = "staticat",
					form = form,
					size = 6,
					own = true,
					still = true,
					detail = "full",
				})
				pet:Place(g.CFrame.identity)
				steps(c, 1, 30)
				for act, most in SINKS do
					local handle = if act == "eat" then pet:Own("eat") else pet:Do(act)
					steps(c, if act == "eat" then 0.5 else 1.8, 30)
					local low = 0
					steps(c, 1.2, 30, function()
						for _, point in pet.puppet:Outline() do
							low = math.min(low, point.Y / pet.height)
						end
					end)
					expect(-low).toBeLessThan(most)
					handle:Stop()
					steps(c, 1.4, 30)
				end
				pet:Destroy()
				steps(c, 0.1, 30)
			end
		end)

		it("puts the bowl and the food under her mouth, at the very first meal too", function()
			local c, Critters, g = client()
			-- From the side: the bowl comes a little towards who looks, so that her muzzle goes in behind its rim.
			c.world.workspace.CurrentCamera.CFrame =
				g.CFrame.lookAt(g.Vector3.new(22, 3, 0), g.Vector3.new(0, 3, 0))
			local pet = Critters.New({
				line = "staticat",
				form = 3,
				size = 6,
				own = true,
				still = true,
				detail = "full",
			})
			pet:Place(g.CFrame.identity)
			steps(c, 1, 30)
			pet:Own("eat")
			local pieces, mouth = {}, nil
			steps(c, 1.6, 30, function()
				local solver = pet.puppet.solver
				local at = pet.puppet.back * solver.M.head * (solver.at.mOpen - solver.at.head)
				if not mouth or at.Y < mouth.Y then
					mouth = at
				end
				for _, o in Critters.World.sparks.fx.live do
					if o.name == "bowl" or o.name == "food" then
						pieces[o.name] = o.at
					end
				end
			end)
			expect(pieces.bowl ~= nil).toBe(true)
			expect(pieces.food ~= nil).toBe(true)
			expect(math.abs(pieces.bowl.Z / pet.body.k - mouth.Z)).toBeLessThan(0.1)
		end)
	end)
end
