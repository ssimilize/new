--# selene: allow(unused_variable)
--[[
	Ranch, the client: coming home. What the first picture holds, who greets in it, and the flight in from Big Mama on the
	first arrival of a session.
]]
local RobloxMock = require("../../../scripts/runtime/RobloxMock")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Spots = t.Content("Ranch")
	local Sky = t.Content("Sky")
	local Vector3 = t.Roblox.Vector3
	local FRAME = 1 / 60

	local Yard = require("./Yard")(t)
	local world = Yard.world

	describe("Ranch client, coming home", function()
		it(
			"the first of the team waits behind the cover, then runs up and waves into the first picture",
			function()
				local h, p, c, ranch = world({ clients = { "pets", "ranch" }, cover = true, settle = 1 })
				local plot = Sky.plot(c:Store("session.Ranch.plot"))
				local body = c.kernel:Get("Pets"):Body("staticat")
				local spawn = plot:PointToObjectSpace(c.character.PrimaryPart.Position)
				local eye = ranch.View(plot).Position
				local function far(from): number
					return ((body.place.Position - from) * Vector3.new(1, 0, 1)).Magnitude
				end
				c:Advance(12, FRAME) -- a slow phone: she does not lose her patience
				local before = far(eye)
				expect(before < 30).toBe(true)
				Yard.lift(c)
				c:Advance(2.5, FRAME)
				expect(far(eye) < before - 5).toBe(true)
				expect(far(eye) > 7 and far(eye) < 14).toBe(true)
				-- Beside the player, not in front: nobody covers the other.
				expect(far(c.character.PrimaryPart.Position) > 3).toBe(true)
				-- She looks at whoever holds the phone.
				local way = (eye - body.place.Position) * Vector3.new(1, 0, 1)
				expect(body.place.LookVector:Dot(way.Unit) > 0.9).toBe(true)
				-- Then she has her own day again, and the seesaw may have her at once.
				c:Advance(12, FRAME)
				expect(far(plot * spawn) > 6).toBe(true)
				expect(c.kernel:Get("Pets"):Borrow("staticat", "spec") ~= nil).toBe(true)
				expect(c:Problems()).toEqual({})
			end
		)

		it(
			"the first picture holds Big Mama's face and the tower's gate, and the shelf has nothing before it",
			function()
				local h, p, c, ranch, parts = world({ settle = 3 })
				local view = ranch.View(parts.plot)
				local wide = math.tan(math.rad(35)) * 16 / 9
				local function across(spot): number
					local there = view:PointToObjectSpace(spot)
					return if there.Z < 0 then there.X / -there.Z / wide else 9
				end
				-- -1 is the left edge, 1 the right one; the round buttons of the left side end at -0.88.
				local face = across((parts.mama.bed * t.Roblox.CFrame.new(0, 13, -20)).Position)
				expect(face > -0.75 and face < -0.4).toBe(true)
				local gate = across((parts.plot * t.Roblox.CFrame.new(Spots.GATE)).Position)
				expect(gate > 0 and gate < 0.6).toBe(true)
				local eye = parts.plot:PointToObjectSpace(view.Position)
				local shelf = Vector3.new(51.5, 0, -49.5) - eye
				for _ = 1, 20 do
					c:Advance(1, 1 / 20)
					local snail = parts.odd.things.snail.at() - eye
					expect(math.abs(math.atan2(snail.X, -snail.Z) - math.atan2(shelf.X, -shelf.Z)) > 0.2).toBe(
						true
					)
				end
			end
		)

		it(
			"the first arrival flies in from Big Mama; a step ends it; later ones are there at once",
			function()
				local function arrive(walks: boolean)
					local h, p, c, ranch, parts = world({
						cover = true,
						settle = 1,
						before = function(h, p)
							h:Section(p, "Worlds").best = 60
							h.kernel.State:Dirty(p, { "profile", "Worlds", "best" })
						end,
					})
					local home = ranch.View(parts.plot).Position
					local function away(): number
						return (c.world.workspace.CurrentCamera.CFrame.Position - home).Magnitude
					end
					c:Advance(3, FRAME)
					expect(away() > 40).toBe(true) -- she waits behind the cover
					Yard.lift(c)
					c:Advance(0.6, FRAME)
					expect(away() > 20).toBe(true)
					if walks then
						local humanoid = c.character:FindFirstChildOfClass("Humanoid")
						RobloxMock.rawSet(humanoid, "MoveDirection", Vector3.new(0, 0, -1))
						c:Advance(1.2, FRAME)
						-- Behind the player at once, looking where the flight looked: the stick must not turn under the thumb.
						local eye = c.world.workspace.CurrentCamera.CFrame.Position
						expect((eye - c.character.PrimaryPart.Position).Magnitude < 22).toBe(true)
					else
						c:Advance(1.8, FRAME)
						expect(away() < 4).toBe(true)
						-- The player's own camera takes over without a hop.
						local last = c.world.workspace.CurrentCamera.CFrame.Position
						for _ = 1, 90 do
							c:Advance(FRAME, FRAME)
							local now = c.world.workspace.CurrentCamera.CFrame.Position
							expect((now - last).Magnitude < 0.6).toBe(true)
							last = now
						end
						expect(away() < 6).toBe(true)
					end
					expect(c:Problems()).toEqual({})
					return c, away
				end
				arrive(false)
				arrive(true)
			end
		)

		it(
			"when the cover opens over a ranch that is still being built, the player is home at once",
			function()
				local h, p, c, ranch, parts = world({
					cover = true,
					settle = FRAME,
					before = function(h, p)
						h:Section(p, "Worlds").best = 60
						h.kernel.State:Dirty(p, { "profile", "Worlds", "best" })
					end,
				})
				expect(ranch:Standing()).toBe(false)
				local home = ranch.View(Sky.plot(c:Store("session.Ranch.plot"))).Position
				Yard.lift(c)
				c:Advance(0.2, FRAME)
				expect((c.world.workspace.CurrentCamera.CFrame.Position - home).Magnitude < 6).toBe(true)
				c:Advance(4, FRAME)
				expect((c.world.workspace.CurrentCamera.CFrame.Position - home).Magnitude < 6).toBe(true)
				expect(c:Problems()).toEqual({})
			end
		)
	end)
end
