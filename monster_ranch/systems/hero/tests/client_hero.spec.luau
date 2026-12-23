-- The hero in the client: she stands, moves, blinks, changes clothes, awakens, and leaves nothing behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local roblox = t.Roblox

	local function client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join())
		c:Advance(1)
		local Hero = c:require(c.core.Hero)
		return c, Hero, t.Shared("Hero", "Looks")
	end
	local CFrame = nil
	local function make(c, Hero, options): any
		local hero
		CFrame = c.globals.CFrame
		c.world:Run(function()
			hero = Hero.New(options)
			hero:Place(CFrame.new(0, 0, 0))
		end)
		for _ = 1, 60 do
			if hero and hero:Ready() then
				break
			end
			c:Advance(0.1)
		end
		assert(hero and hero:Ready(), "the hero is not there after six seconds")
		return hero
	end
	local function run(c, hero, seconds: number)
		for _ = 1, math.ceil(seconds * 30) do
			c:Advance(1 / 30, 1 / 30)
			c.world:Run(function()
				hero:Step(1 / 30)
			end)
		end
	end
	local function things(c): number
		return #c.world.game:GetService("Workspace"):GetDescendants()
	end

	describe("Hero", function()
		it("stands on her feet with all her parts, and goes without a trace", function()
			local c, Hero, Looks = client()
			local before = things(c)
			local hero =
				make(c, Hero, { look = Looks.storm, own = true, sheet = 256, stage = c.kernel.Core.Stage })
			run(c, hero, 1)
			expect(#hero.Parts >= 6 and #hero.Parts <= 16).toBe(true)
			expect(hero:Head().Position.Y > 3.5 and hero:Head().Position.Y < 4.8).toBe(true)
			for _, name in { "run", "hop", "fly", "land", "cheer", "stand" } do
				hero:Pose(name)
				run(c, hero, 0.4)
			end
			hero:Face("joy", 0.5)
			run(c, hero, 0.8)
			c.world:Run(function()
				hero:Destroy()
			end)
			expect(things(c)).toBe(before)
			expect(c:Problems()).toEqual({})
		end)

		it("wears an aura and lets it go", function()
			local c, Hero, Looks = client()
			local hero =
				make(c, Hero, { look = Looks.storm, own = true, sheet = 256, stage = c.kernel.Core.Stage })
			run(c, hero, 0.2)
			local before = #hero.Model:GetDescendants()
			local aura
			c.world:Run(function()
				aura = hero:Effect("aura/starstorm")
			end)
			run(c, hero, 1.5)
			expect(#hero.Model:GetDescendants() > before + 10).toBe(true)
			local living = 0
			for _, item in hero.Model:GetDescendants() do
				if item.ClassName == "ParticleEmitter" then
					living += item.Rate * item.Lifetime.Max
				end
			end
			expect(living <= 150).toBe(true)
			aura:Stop()
			run(c, hero, 2.5)
			expect(#hero.Model:GetDescendants()).toBe(before)
			expect(c:Problems()).toEqual({})
		end)

		it("is light when she is somebody else", function()
			local c, Hero, Looks = client()
			local hero = make(c, Hero, { look = Looks.storm, detail = "far", stage = c.kernel.Core.Stage })
			run(c, hero, 0.5)
			expect(hero.Triangles <= 5000).toBe(true)
			expect(roblox ~= nil).toBe(true)
		end)
	end)
end
