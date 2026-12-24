-- hero:Size: the same meshes at any height, around her feet, with everything that hangs on her.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local TestKernel, ClientHarness = t.TestKernel, t.ClientHarness
	local V3, CF = t.Roblox.Vector3.new, t.Roblox.CFrame

	-- One client and one set of meshes for all cases: making them is what takes long.
	local one
	local function made()
		if one then
			return one[1], one[2]
		end
		local h = TestKernel.new({ systems = {} })
		local c = ClientHarness.new(h, h:Join(), { noBoot = true })
		local Hero, look
		c.world:Run(function()
			Hero = c:require(c.core.Hero)
			look = c:require(c.world.game:GetService("ReplicatedStorage").Systems.Hero.Looks).storm
			look =
				{ colours = look.colours, face = look.face, body = look.body, pieces = { "neck/comettail" } }
		end)
		local function new()
			local hero
			c.world:Run(function()
				hero = Hero.New({ look = look, now = true, own = true })
				hero.Floor = 0
				hero:Place(CF.new(30, 5, -20) * CF.Angles(0, 1, 0))
			end)
			return hero
		end
		one = { c, new }
		return c, new
	end

	local FEET = V3(30, 5, -20)
	local function close(a, b): boolean
		return (a - b).Magnitude < 1e-3
	end

	describe("Hero:Size", function()
		it("draws the same body at a quarter around her feet, bones and all", function()
			local c, new = made()
			local tall, small = new(), new()
			c.world:Run(function()
				small:Size(0.25)
				for _ = 1, 5 do
					for _, hero in { tall, small } do
						hero:Step(1 / 30)
					end
				end
			end)
			expect(small:Tall()).toBe(tall:Tall() / 4)
			for i, part in tall.Parts do
				local other = small.Parts[i]
				expect(close(other.Size * 4, part.Size)).toBe(true)
				expect(close((other.Position - FEET) * 4, part.Position - FEET)).toBe(true)
				for _, bone in part:GetDescendants() do
					if bone:IsA("Bone") then
						local twin = other:FindFirstChild(bone.Name)
						expect(close(twin.Position * 4, bone.Position)).toBe(true)
						expect(close(twin.Transform.Position * 4, bone.Transform.Position)).toBe(true)
					end
				end
			end
			for _, place in { "Head", "Middle" } do
				local a, b = tall[place](tall).Position - FEET, small[place](small).Position - FEET
				expect(close(b * 4, a)).toBe(true)
			end
			expect(close((small:At("neck").Position - FEET) * 4, tall:At("neck").Position - FEET)).toBe(true)
		end)

		it("comes back to exactly what she was, however often", function()
			local c, new = made()
			local hero = new()
			local before = {}
			for i, part in hero.Parts do
				before[i] = part.Size
			end
			c.world:Run(function()
				for i = 1, 40 do
					hero:Size(0.25 + (i % 7) / 7)
					hero:Step(1 / 30)
				end
				hero:Size(1)
			end)
			for i, part in hero.Parts do
				expect(close(part.Size, before[i])).toBe(true)
			end
		end)

		it("takes her effects along, also those that begin while she is small", function()
			local c, new = made()
			local hero = new()
			local effect
			c.world:Run(function()
				hero:Size(0.25)
				effect = hero:Effect({
					start = function(kit)
						local spot = kit:Point()
						spot.Size = V3(4, 2, 4)
						kit:Light(spot, { range = 12 })
						kit:Spray(
							spot,
							{ sprite = "spark", rate = 4, size = 1, speed = { 2, 4 }, gravity = 8 }
						)
						return { spot = spot }
					end,
					step = function(state)
						state.kit:Put(state.spot, state.kit.hero:Feet() * CF.new(0, 4, 0))
					end,
				})
				hero:Step(1 / 30)
			end)
			local spot = effect.state.spot
			local light, spray =
				spot:FindFirstChildOfClass("PointLight"), spot:FindFirstChildOfClass("ParticleEmitter")
			expect(close(spot.Size, V3(1, 0.5, 1))).toBe(true)
			expect(close(spot.Position, FEET + V3(0, 1, 0))).toBe(true)
			expect(light.Range).toBe(3)
			expect(spray.Size.Keypoints[1].Value).toBe(0.25)
			expect(spray.Speed.Max).toBe(1)
			c.world:Run(function()
				hero:Size(1)
				hero:Step(1 / 30)
			end)
			expect(close(spot.Size, V3(4, 2, 4))).toBe(true)
			expect(close(spot.Position, FEET + V3(0, 4, 0))).toBe(true)
			expect(light.Range).toBe(12)
			expect(spray.Speed.Max).toBe(4)
		end)
	end)
end
