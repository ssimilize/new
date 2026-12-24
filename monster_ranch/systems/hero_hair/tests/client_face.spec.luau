-- Her face in the client: it lives in one small part of one picture, and costs nothing when nobody can see it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local roblox = t.Roblox

	describe("a living face", function()
		it("looks around, blinks, feels and talks; stands still when told so", function()
			local h = t.TestKernel.new({ systems = {} })
			local c = t.ClientHarness.new(h, h:Join())
			c:Advance(1)
			local Hero = c:require(c.core.Hero)
			local look = table.clone(t.Shared("Hero", "Looks").storm)
			look.pieces = {}
			local hero
			local CFrame, V3 = c.globals.CFrame, c.globals.Vector3
			local camera = c.world.game:GetService("Workspace").CurrentCamera
			local function eye(z: number)
				c.world:Run(function()
					camera.CFrame = CFrame.new(V3.new(0, 4, z))
				end)
			end
			eye(-10) -- before her: she looks along -Z
			c.world:Run(function()
				hero = Hero.New({ look = look, own = true, sheet = 256, stage = c.kernel.Core.Stage })
				hero:Place(CFrame.new(0, 0, 0))
			end)
			local function run(seconds: number)
				for _ = 1, math.ceil(seconds * 30) do
					c:Advance(1 / 30, 1 / 30)
					c.world:Run(function()
						hero:Step(1 / 30)
					end)
				end
			end
			for _ = 1, 40 do
				c:Advance(0.1)
				if hero:Ready() then
					break
				end
			end
			local image = hero._facePart:FindFirstChild("Glow").ColorMapContent.Object
			local function all(): string
				return buffer.tostring(image:ReadPixelsBuffer(roblox.Vector2.zero, image.Size))
			end
			-- She stands there, and her picture is never the same for long.
			run(1.5)
			local seen, count = {}, 0
			for _ = 1, 12 do
				run(0.4)
				local now = all()
				if not seen[now] then
					seen[now] = true
					count += 1
				end
			end
			expect(count >= 6).toBe(true)
			-- From behind there is nothing to see, so nothing is written.
			eye(10)
			run(0.2)
			local shown = hero._alive.shown
			local before = all()
			run(1)
			if hero._alive.shown == shown then
				expect(all() == before).toBe(true)
			end
			eye(-10)
			-- Something happens to her.
			local mood = hero._alive.mood
			c.world:Run(function()
				hero:Feel("gift")
			end)
			local faces = {}
			for _ = 1, 30 do
				run(0.1)
				faces[hero._alive.shown] = true
			end
			expect(faces.surprised and faces.sparkle and faces.joy).toBe(true)
			c.world:Run(function()
				hero:Say(1.5)
			end)
			run(1.2)
			expect(mood.says ~= nil).toBe(true)
			run(1)
			expect(mood.says).toBe(nil)
			-- For a picture she holds still, and is as painted.
			c.world:Run(function()
				hero.Still = true
				hero:Face("happy")
			end)
			run(1)
			before = all()
			run(1.5)
			expect(all() == before).toBe(true)
			-- Not every face she ever made is kept.
			local rows, eyes = 0, 0
			for _, one in hero._template.rows do
				rows += if one then 1 else 0
			end
			for _, one in hero._template.eyes do
				eyes += if one then 1 else 0
			end
			expect(rows <= 11 and eyes <= 6).toBe(true)
			c.world:Run(function()
				hero:Destroy()
			end)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
