-- Her two hands from near, in the client: made in her colours, laid where they are to be, gone without a trace.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local lib = require("./lib/Client")(t)

	describe("Hero: her hands from near", function()
		it("hold, stroke what lies there, change with her clothes and leave nothing behind", function()
			local c, Hero = lib.client()
			local CF, V3 = c.globals.CFrame, c.globals.Vector3
			local before = lib.things(c)
			local hands
			local function run(seconds: number, each: (() -> ())?)
				for _ = 1, math.ceil(seconds * 30) do
					c:Advance(1 / 30, 1 / 30)
					c.world:Run(function()
						if each then
							each()
						end
						hands:Step(1 / 30)
					end)
				end
			end
			c.world:Run(function()
				hands = Hero.Near.New({
					now = true,
					colours = { skin = 0xFFD9BE, hand = 0xFFD9BE, sleeve = 0xFF6F91 },
				})
			end)
			expect(hands:Ready()).toBe(true)
			local parts = hands.Model:GetChildren()
			expect(#parts).toBe(4)
			-- Nobody has put them anywhere: they are not in the picture.
			run(0.1)
			for _, part in parts do
				expect(part.Position.Y < -1000).toBe(true)
			end
			-- One carries, one strokes a ball.
			local at = V3.new(10, 6, -4)
			local ball = CF.new(at + V3.new(0, 1, 0))
			run(0.5, function()
				hands:Pose(-1, "cup")
				hands:Palm(-1, CF.new(at))
				hands:Pose(1, "stroke", { pace = 0, on = { { ball, V3.new(0.9, 0.9, 0.9) } } })
				hands:Touch(1, CF.new(at + V3.new(0, 1.9, 0)) * CF.Angles(math.pi, 0, 0), 0.7)
			end)
			for finger = 1, 3 do
				local far = (hands:Tip(1, finger) - ball.Position).Magnitude - 0.9
				if math.abs(far) > 0.12 then
					error("finger " .. finger .. " is " .. far .. " away from what it strokes")
				end
			end
			for _, part in parts do
				expect((part.Position - at).Magnitude < 6).toBe(true)
			end
			-- A pale hand shows how it is done; then it goes.
			c.world:Run(function()
				hands:Palm(1, CF.new(at), 0.7, 0.45)
			end)
			run(0.1)
			local pale = 0
			for _, part in parts do
				pale += if part.LocalTransparencyModifier > 0.4 then 1 else 0
			end
			expect(pale).toBe(2)
			c.world:Run(function()
				hands:Hide(1)
			end)
			run(0.1)
			expect(hands.sides[1].parts[1].part.Position.Y < -1000).toBe(true)
			-- Other clothes: other hands at the same place.
			c.world:Run(function()
				hands:Dress({ skin = 0xFFD9BE, hand = 0xFFFFFF, sleeve = 0x334488, trim = 0xFFCC44 })
			end)
			run(0.1)
			expect(#hands.Model:GetChildren()).toBe(4)
			expect(parts[1].Parent).toBe(nil)
			c.world:Run(function()
				hands:Destroy()
			end)
			expect(lib.things(c)).toBe(before)
			expect(c:Problems()).toEqual({})
		end)

		it("says when they are there, however often one asks", function()
			local c, Hero = lib.client()
			local colours = { skin = 0xB3754A, hand = 0xB3754A, sleeve = 0x33AA88 }
			local ready, asked = false, 0
			for _ = 1, 400 do
				c.world:Run(function()
					ready = Hero.Near.Soon(colours)
				end)
				if ready then
					break
				end
				asked += 1
				c:Advance(0.1)
			end
			expect(ready).toBe(true)
			expect(asked > 0).toBe(true)
			local hands
			c.world:Run(function()
				hands = Hero.Near.New({ colours = colours })
			end)
			expect(hands:Ready()).toBe(true)
			c.world:Run(function()
				hands:Destroy()
			end)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
