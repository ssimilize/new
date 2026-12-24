-- walker:Carry: she sits where somebody says, in the size they say, and walks on where her character is afterwards.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	describe("Hero: carried", function()
		it("sits on a back that runs, small, and gets down again", function()
			local h = t.TestKernel.new({ systems = {} })
			local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
			local CF, V3 = c.globals.CFrame, c.globals.Vector3
			local character = c.localPlayer.Character
			local walker
			c.world:Run(function()
				local Looks = c:require(c.world.game:GetService("ReplicatedStorage").Systems.Hero.Looks).storm
				walker = c:require(c.core.Hero).Walker({
					character = character,
					look = { colours = Looks.colours, face = Looks.face, body = Looks.body, pieces = {} },
					own = true,
					now = true,
				})
			end)
			local camera = c.world.workspace.CurrentCamera
			local seat = { place = CF.new(0, 9, 0), size = 0.25 }
			local function go(seconds: number, each)
				for _ = 1, seconds * 30 do
					c:Advance(1 / 30, 1 / 30)
					c.world:Run(function()
						if each then
							each()
						end
						walker:Step(1 / 30)
					end)
				end
			end
			camera.CFrame = CF.new(0, 9, 12)
			go(0.3)
			expect(walker.Doing).toBe("stand")
			c.world:Run(function()
				walker:Carry(seat)
			end)
			go(1, function()
				seat.place *= CF.new(0, 0, -2) -- sixty studs a second, far from her character
				camera.CFrame = seat.place * CF.new(0, 1, 8)
			end)
			expect(walker.Doing).toBe("sit")
			expect(walker.Hero._mover.name).toBe("sit")
			expect((walker.Hero:Feet().Position - seat.place.Position).Magnitude).toBeLessThan(0.01)
			expect(walker.Hero._k).toBe(0.25)
			expect(walker.Hero.Parts[1].LocalTransparencyModifier).toBe(0)
			seat.pose = "stand"
			go(0.2)
			expect(walker.Doing).toBe("stand")
			c.world:Run(function()
				walker:Carry(nil)
				walker:Size(1)
				camera.CFrame = CF.new(0, 4, 14)
			end)
			go(0.3)
			expect((walker.Hero:Feet().Position - V3.new(0, 0, 0)).Magnitude).toBeLessThan(4)
			c.world:Run(function()
				walker:Destroy()
			end)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
