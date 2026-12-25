-- How many seconds from her turning towards a wild one to its true body, with the herds of a land round her (client/Nearing, Critters.Foe).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local process = require("@lune/process")

	local function client(systems, stubs)
		local h = t.TestKernel.new({ systems = systems, stubs = stubs, startTime = 1_800_000_720 })
		local p = h:Join()
		return h, p
	end

	-- The real client and the real queue. Only what a body costs is written down (build/wildlook/cost.spec.luau measured it), and the clock
	-- of the frame's purse runs by that, so that the seconds are the same on every machine.
	describe("On the way to a wild one", function()
		-- ms of work: small copy and whole body of another stuff, a body as it was built. The core says "a second or two" for a stuff; its
		-- small copy has 780 pieces of work, the whole one 2130, the plain ones a fiftieth of that (counted by cost.spec).
		local LIGHT, FULL, PLAIN = 370, 1000, 25

		local function approach(first: boolean, act: string, fps: number)
			local at = {}
			local h, p = client({ "big", "land", "friends", "wild" }, {
				Mount = {
					Where = function(_, player)
						return at[player]
					end,
					Lead = function()
						return nil
					end,
					Noticed = function()
						return 1
					end,
					Busy = function()
						return nil
					end,
					Within = function()
						return {}
					end,
				},
			})
			local Wild, Land = h:System("Wild"), h:System("Land")
			h:Advance(((12 - Land:Hour()) % 24) * t.Content("Lands").DAY / 24)
			at[p] = { x = 335, z = 330, r = 0, land = "toon" }
			local c = t.ClientHarness.new(h, p, { clients = { "big", "land", "wild" } })
			local V3, CF = t.Roblox.Vector3, t.Roblox.CFrame
			local Stuffs, Shapes = c:require(c.core.Critters.Stuffs), c:require(c.core.Critters.Shapes)
			local Cover = c:require(c.core.Cover)
			local clock = 0
			Cover.Clock = function()
				return clock
			end
			local function work(ms, rest)
				for _ = 1, ms do
					clock += 0.001
					rest()
				end
			end
			local shape = Shapes.make
			Stuffs.make = function(line, stage, dress, far, rest, slices)
				work(if far then LIGHT else FULL, rest)
				local template = shape(line, stage, true, rest, slices)
				template.stuff = dress.stuff
				return template
			end
			Shapes.make = function(line, stage, far, rest, slices)
				work(PLAIN, rest)
				return shape(line, stage, far, rest, slices)
			end
			if not first then -- as if nobody said whom she meets
				c.kernel.Core.Critters.Foe = function()
					return false
				end
			end
			local function stand(x, z, turned)
				at[p] = { x = x, z = z, r = 0, land = "toon" }
				local y = Land:Height(x, z)
				c.character.PrimaryPart.CFrame = CF.new(x, y + 3, z)
				c.world.workspace.CurrentCamera.CFrame =
					CF.lookAt(V3.new(x, y + 16, z + 20 * turned), V3.new(x, y, z - 30 * turned))
			end
			stand(335, 330, -1)
			local function go(frames)
				for _ = 1, frames do
					c:Advance(1 / fps, 1 / fps)
				end
			end
			go(1.5 * fps) -- the land has just come: every herd round her asks for its bodies
			-- Behind her, 100 studs away, one of another stuff; she turns round and rides there.
			local key = Wild:Spawn({ line = "mochibun", stuff = "ink", size = 1, x = 335, z = 230 })
			Wild:Tell(key, act, 60)
			go(fps / 2)
			local mine = c.kernel:Get("Wild")
			-- small: it wears its own body (the small copy). whole: the body for close by lies ready, too; it is worn from 50 pixels on.
			local small, whole, z = nil, nil, 330
			local met: number? = nil
			local function made(): boolean
				for _, line in c.kernel.Core.Critters.Stats().made do
					if
						string.find(line, "mochibun", 1, true)
						and string.find(line, "ink", 1, true)
						and not string.find(line, "/light", 1, true)
						and not string.find(line, "not made", 1, true)
					then
						return true
					end
				end
				return false
			end
			for frame = 1, fps * 30 do
				z = math.max(z - 30 / fps, 246) -- 30 studs a second, then she stands before it
				stand(335, z, 1)
				go(1)
				local body = mine:Body(key)
				met = met or mine:Meets() == key and frame / fps or nil
				small = small or body and body.mesh and frame / fps or nil
				if frame % 6 == 0 and made() then
					whole = frame / fps
					break
				end
			end
			if process.env.NEARING then
				print(
					"NEARING chosen after",
					met,
					table.concat(c.kernel.Core.Critters.Stats().made, "\n    ")
				)
			end
			return small, whole, c
		end

		local function told(name: string, first: boolean, fps: number): (number, number, any)
			local small, whole, c = approach(first, "graze", fps)
			print(
				string.format(
					"NEARING %s, %d frames a second: small copy after %.1f s, whole body after %.1f s",
					name,
					fps,
					small or -1,
					whole or -1
				)
			)
			return small or math.huge, whole or math.huge, c
		end

		-- She needs 2.8 seconds to be in front of it. From there the small copy is a body, its own in shape, stuff and size.
		it("its own body stands there before she does, however many herds live round her", function()
			local small, whole, c = told("said", true, 60)
			expect(small < 2.8).toBe(true)
			expect(whole < 12).toBe(true)
			expect(c:Problems({ "^%[Kit%]" })).toEqual({})
		end)

		-- NEARING=1: a slow machine as well, and both when nobody says whom she meets (some minutes)
		if process.env.NEARING then
			it("the numbers to compare", function()
				told("said", true, 30)
				told("unsaid", false, 60)
				told("unsaid", false, 30)
			end)
		end
	end)
end
