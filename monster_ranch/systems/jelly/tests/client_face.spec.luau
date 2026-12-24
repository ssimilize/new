-- Medusa on the real client: somebody comes down on her nose; it gets dark, her lamps rise, and in the morning they are gone.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Place, Face = t.Shared("Jelly", "Place"), t.Shared("Jelly", "Face")
	local FRAME = 1 / 30
	local FOREIGN = "is made twice" -- names other systems have both given: theirs, not hers

	local function mine(c: any): string
		local list = {}
		for _, one in c:Problems() do
			if not string.find(tostring(one), FOREIGN, 1, true) then
				table.insert(list, tostring(one))
			end
		end
		return table.concat(list, " | ")
	end

	describe("Medusa looks", function()
		it("squints when it was her nose and laughs; by night the lamps go round her", function()
			local h = t.TestKernel.new({ systems = { "bag", "big", "land", "friends", "mount", "jelly" } })
			local p = h:Join()
			local c =
				t.ClientHarness.new(h, p, { clients = { "big", "land", "friends", "mount", "hud", "jelly" } })
			c:Advance(0.5, FRAME)
			local Jelly, Mount, Land = c.kernel:Get("Jelly"), c.kernel:Get("Mount"), c.kernel:Get("Land")
			c.world:Run(function()
				Land:Ask(12)
			end)
			local nose = Face.NOSE
			h:System("Mount"):Put(p, Place.X, nose.Y + 20, Place.Z + nose.Z, "test")
			local face = Jelly._show.face
			local squints, laughs, open = false, false, 1
			for _ = 1, 90 do
				c:Advance(FRAME, FRAME)
				squints = squints or face.squint > 0
				laughs = laughs or face.laugh > 0
				if face.eyes then
					open = math.min(open, face.eyes[1].open)
				end
			end
			expect(squints).toBe(true)
			expect(laughs).toBe(true)
			expect(open < 0.1).toBe(true)
			-- A kitten is to be seen on her: it stands on the skin that is drawn.
			local at = Mount:Place().Position
			expect(at.Y > Face.skin(at.X - Place.X, at.Z - Place.Z) - 1.5).toBe(true)

			local night = Jelly._night
			expect(night.on).toBe(false)
			c.world:Run(function()
				Land:Ask(23)
			end)
			c:Advance(3, FRAME)
			expect(night.on).toBe(true)
			expect(#night.lamps).toBe(8)
			local lamp = night.lamps[1].light
			expect(lamp.part.Position.Y > 12 and lamp.light.Brightness > 1.5).toBe(true)
			c.world:Run(function()
				Land:Ask(12)
			end)
			c:Advance(3, FRAME)
			expect(night.on).toBe(false)
			expect(lamp.part.Parent).toBe(nil)
			expect(mine(c)).toBe("")
		end)
	end)
end
