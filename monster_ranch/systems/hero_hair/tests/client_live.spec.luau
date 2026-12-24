-- What lives on her head, in the client: every piece with an effect of its own is worn once, stands, flies, dives, awakens and
-- is glad; nothing may stop, nothing may stay behind when she changes, and from far away nothing runs at all.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Files = t.Loader.dirs

	local slots, count = {}, 0
	for _, slot in { "hair", "hat", "glasses", "halo", "horns", "ears", "mask" } do
		slots[slot] = {}
		for _, file in Files[t.Root .. "/systems/hero_hair/src/shared/Wear/" .. slot] or {} do
			local id = string.match(file, "^(%w+)%.luau$")
			if id and t.Shared("HeroHair", "Wear." .. slot .. "." .. id).live then
				table.insert(slots[slot], slot .. "/" .. id)
				count += 1
			end
		end
		table.sort(slots[slot])
	end

	describe("what lives on her head", function()
		it("starts, runs through everything and leaves nothing behind", function()
			local h = t.TestKernel.new({ systems = {} })
			local c = t.ClientHarness.new(h, h:Join())
			c:Advance(1)
			local Hero = c:require(c.core.Hero)
			local CFrame, V3 = c.globals.CFrame, c.globals.Vector3.new
			local camera = c.world.game:GetService("Workspace").CurrentCamera
			local storm = t.Shared("Hero", "Looks").storm
			local function dressed(n: number): any
				local look = table.clone(storm)
				look.pieces = {}
				for _, slot in { "hair", "hat", "glasses", "halo", "horns", "ears", "mask" } do
					if slots[slot][n] then
						table.insert(look.pieces, slots[slot][n])
					end
				end
				return look
			end
			local hero
			local at, way = V3(0, 0, 0), V3(0, 0, 0)
			c.world:Run(function()
				hero = Hero.New({ look = dressed(1), own = true, sheet = 128, stage = c.kernel.Core.Stage })
				hero:Place(CFrame.new(0, 0, 0))
			end)
			local function run(seconds: number)
				for _ = 1, math.ceil(seconds * 15) do
					at += way / 15
					c:Advance(1 / 15, 1 / 15)
					c.world:Run(function()
						camera.CFrame = CFrame.new(at + V3(0, 4, -8))
						hero:Place(CFrame.new(at))
						hero:Step(1 / 15)
					end)
				end
			end
			local was
			local function ready() -- she keeps what she has on until the new look is made
				for _ = 1, 100 do
					if hero._template and hero._template ~= was then
						was = hero._template
						return
					end
					run(0.1)
				end
				error("she is not there after ten seconds")
			end
			local function running(
				all: boolean?
			): number -- all = also what she wore before and what only fades
				local n = 0
				for one in hero._effects do
					if all or one.on then
						n += 1
					end
				end
				return n
			end
			ready()
			local most = 1
			for _, list in slots do
				most = math.max(most, #list)
			end
			local worn = 0
			for n = 1, most do
				if n > 1 then
					c.world:Run(function()
						hero:Look(dressed(n), true)
					end)
					ready()
				end
				way = V3(0, 0, 0)
				run(1)
				local own = #hero._lives
				worn += own
				if own == 0 or running() ~= own then
					error(string.format("dress %d: %d of its effects live, %d run", n, own, running()))
				end
				for _, one in hero._lives do
					expect(one.state ~= nil).toBe(true)
				end
				local first = c:Problems()[1]
				if first then
					error("dress " .. n .. ": " .. string.gsub(first, "%s+", " "))
				end
				c.world:Run(function()
					hero:Feel(({ "star", "gift", "love", "bump" })[n % 4 + 1])
				end)
				run(0.8)
				way = V3(0, 4, -34)
				run(0.5)
				way = V3(0, -64, -20)
				run(0.5)
				way = V3(0, 0, 0)
				c.world:Run(function()
					hero.Lift = 1
				end)
				run(0.7)
				c.world:Run(function()
					hero.Lift = 0
				end)
				run(0.1)
			end
			expect(worn).toBe(count)
			-- Nothing on her head: nothing runs.
			c.world:Run(function()
				local look = table.clone(storm)
				look.pieces = {}
				hero:Look(look, true)
			end)
			ready()
			run(4)
			expect(running(true)).toBe(0)
			c.world:Run(function()
				hero:Destroy()
			end)
			-- Somebody else, far away, then near.
			local other
			c.world:Run(function()
				other = Hero.New({ look = dressed(1), own = false, sheet = 128, stage = c.kernel.Core.Stage })
			end)
			hero = other
			at = V3(0, 0, 200)
			local function step(eye: any)
				for _ = 1, 20 do
					c:Advance(0.1)
					c.world:Run(function()
						camera.CFrame = CFrame.new(eye)
						other:Place(CFrame.new(at))
						other:Step(0.1)
					end)
				end
			end
			step(V3(0, 4, 0))
			expect(#other._lives).toBe(0)
			step(V3(0, 4, 185))
			expect(#other._lives > 0).toBe(true)
			step(V3(0, 4, 0))
			expect(#other._lives).toBe(0)
			c.world:Run(function()
				other:Destroy()
			end)
			local problems = c:Problems()
			if #problems > 0 then
				error(#problems .. " problems: " .. string.gsub(table.concat(problems, " || "), "%s+", " "))
			end
		end)
	end)
end
