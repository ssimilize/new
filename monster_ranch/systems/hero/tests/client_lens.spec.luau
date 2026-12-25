-- Nothing of an aura or a trail comes before the lens (core/client/Hero/Kit): a shirt on a clothes-line made nineteen black pictures.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local lib = require("./lib/Client")(t)

	describe("Hero: before the lens", function()
		it(
			"a card near the camera makes itself small and is gone, and comes back as large as it was",
			function()
				local c, Hero, Looks = lib.client()
				local plain = table.clone(Looks.storm)
				plain.pieces = {}
				local hero = lib.make(c, Hero, { look = plain, own = true, stage = c.kernel.Core.Stage })
				local V3, CF = c.globals.Vector3, c.globals.CFrame
				local card, drawn, far = nil, nil, 20
				local effect
				c.world:Run(function()
					effect = hero:Effect({
						id = "card",
						slot = "trail",
						start = function(kit)
							local function part()
								local one = kit:Point()
								one.Size = V3.new(2, 2, 0.2)
								return one
							end
							card, drawn = part(), part()
							kit:Trail(drawn, { life = 0.2, colour = 0xFFFFFF })
							return {}
						end,
						step = function(state)
							local camera = c.world.game:GetService("Workspace").CurrentCamera
							local place = camera.CFrame * CF.new(0, 0, -far)
							state.kit:Put(card, place)
							state.kit:Put(drawn, place)
						end,
					})
				end)
				local function at(studs: number): (number, number)
					far = studs
					lib.run(c, hero, 0.1)
					local camera = c.world.game:GetService("Workspace").CurrentCamera
					return (card.Position - camera.CFrame.Position).Magnitude, card.Size.X
				end
				-- An awakening may: only what is always around her is shy.
				local away = at(1)
				expect(away < 2).toBe(true)
				effect.kit.shy = true
				away = at(1)
				expect(away > 1000).toBe(true)
				-- What draws a line stays where it is, or the line would go through the whole land.
				expect(drawn.Position.Y > -100).toBe(true)
				local place, wide = at(4.2)
				expect(place < 5).toBe(true)
				expect(wide > 0.05 and wide < 1.9).toBe(true)
				_, wide = at(12)
				expect(math.abs(wide - 2) < 1e-3).toBe(true)
				-- A kitten's rider is small, and so is her trail; the lens is not.
				c.world:Run(function()
					hero:Size(0.25)
				end)
				_, wide = at(12)
				expect(math.abs(wide - 0.5) < 1e-3).toBe(true)
				expect(c:Problems()).toEqual({})
			end
		)
	end)
end
