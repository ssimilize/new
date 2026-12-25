-- She never looks at nothing (design/wild/CAMERA.md): the guard behind every picture of core/client/Stage/Camera.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local V, C = t.Roblox.Vector3.new, require("../../scripts/runtime/FixedCFrame") -- Lune's own lookAt looks the other way
	local WIDE = 844 / 390
	local land -- of the last case
	local function guard()
		return t.Core("client", "Stage.Guard")
	end

	-- A hill between z = -20 and z = 20, 12 studs high; a wall wherever a spec puts one.
	local function scene(more)
		local s = {
			height = function(_, z)
				return math.max(0, 12 - z * z / 33)
			end,
		}
		for key, value in more or {} do
			s[key] = value
		end
		return s
	end
	local flat = {
		height = function()
			return 0
		end,
	}
	local function run(s, shot, cframe, seconds)
		local state, out = {}, cframe
		for _ = 1, math.max(1, math.round((seconds or 0) * 60)) do
			out = guard().step(state, s, shot, cframe, 60, 1 / 60)
		end
		return out
	end
	local function look(from, at)
		return C.lookAt(from, at)
	end

	describe("Guard", function()
		it("leaves a good picture alone, to the last digit", function()
			local from = look(V(0, 8, 60), V(0, 3, 40))
			local shot = { subject = V(0, 3, 40), size = 6, film = true }
			expect(guard().blind(scene(), shot, from, 60, WIDE)).toBe(nil)
			expect(run(scene(), shot, from):FuzzyEq(from, 1e-4)).toBe(true)
			expect(run(scene(), { film = true }, from):FuzzyEq(from, 1e-4)).toBe(true)
		end)

		it("comes up out of the ground, with and without a subject", function()
			local under = look(V(0, 2, 5), V(0, 2, 40))
			expect(guard().blind(scene(), {}, under, 60, WIDE)).toBe("under the ground")
			for _, shot in { { film = true }, { subject = V(0, 14, -2), size = 4, film = true } } do
				local out = run(scene(), shot, under)
				expect(out.Position.Y >= scene().height(0, out.Position.Z) + 0.59).toBe(true)
			end
		end)

		it("looks over a hill that stands between them", function()
			local shot = { subject = V(0, 3, -30), size = 6, film = true }
			local from = look(V(0, 5, 32), V(0, 3, -30))
			expect(guard().blind(scene(), shot, from, 60, WIDE)).toBe("hidden by the ground")
			local out = run(scene(), shot, from)
			expect(guard().blind(scene(), shot, out, 60, WIDE)).toBe(nil)
		end)

		it("comes in front of a wall, but looks past a tree trunk and through what is faded", function()
			local wall = { recipe = "toon/wall", tall = 30 }
			local broad = 40
			local s = {
				height = flat.height,
				cast = function(from, way, far, _, fn)
					if math.abs(way.Z) < 1e-6 then
						return
					end
					local d = (10 - from.Z) / way.Z -- a plane at z = 10
					if d > 0 and d < far then
						fn(wall, d, broad)
					end
				end,
			}
			local shot: any = { subject = V(0, 3, 0), size = 6, film = true }
			local from = look(V(0, 5, 25), V(0, 3, 0))
			expect(guard().blind(s, shot, from, 60, WIDE)).toBe("hidden by toon/wall")
			local out = run(s, shot, from)
			expect(out.Position.Z < 10).toBe(true)
			expect(guard().blind(s, shot, out, 60, WIDE)).toBe(nil)
			shot.through = function(thing)
				return thing == wall
			end
			expect(run(s, shot, from):FuzzyEq(from, 1e-4)).toBe(true)
			shot.through, broad = nil, 2
			expect(run(s, shot, from):FuzzyEq(from, 1e-4)).toBe(true)
		end)

		it("is inside of nothing, however small and soft it is", function()
			local pad = { recipe = "toon/lily", tall = 4, soft = true }
			local ends = 26 -- the far side of it; the near one is at z = 18
			local s = {
				height = flat.height,
				cast = function(from, way, far, _, fn)
					if way.Z > 0 then
						local enter, leave = (18 - from.Z) / way.Z, (ends - from.Z) / way.Z
						if enter < far then
							fn(pad, enter, 8, leave >= far)
						end
					end
				end,
			}
			local shot: any = { subject = V(0, 20, 0), size = 26, film = true }
			local from = look(V(0, 3, 22), V(0, 20, 0))
			expect(run(s, shot, from).Position.Z <= 18).toBe(true)
			ends = 21 -- the eye stands behind it: a house looks over a lily
			expect(run(s, shot, from).Position.Z > 18).toBe(true)
		end)

		it("keeps the sky line free over the head of who rides a hill", function()
			local shot = { subject = V(0, 40, 100), size = 60, film = true, horizon = true }
			local out = run(scene(), shot, look(V(0, 12, 200), V(0, 40, 100)))
			expect(out.Position.Y >= 40 + 30).toBe(true)
			expect(guard().blind(scene(), shot, out, 60, WIDE)).toBe(nil)
		end)

		it("goes out of her fur and out of a stranger's", function()
			local shot = { subject = V(0, 20, 0), size = 40, film = true }
			local out = run(flat, shot, look(V(0, 22, 9), V(0, 20, 0)))
			expect((out.Position - shot.subject).Magnitude > 23).toBe(true)
			local s = {
				height = flat.height,
				bodies = function()
					return { { at = V(0, 10, 0), r = 9, who = "stranger" } }
				end,
			}
			local inside = look(V(2, 11, 0), V(50, 11, 0))
			expect(guard().blind(s, {}, inside, 60, WIDE)).toBe("inside a body")
			out = run(s, { film = true }, inside)
			expect(guard().blind(s, {}, out, 60, WIDE)).toBe(nil)
		end)

		it(
			"in play it moves softly, and turns to her when she has been out of the picture for half a second",
			function()
				local shot = { subject = V(0, 3, 0), size = 6 }
				local away = look(V(0, 6, 20), V(0, 6, 60))
				local state = {}
				local out
				for _ = 1, 24 do
					out = guard().step(state, flat, shot, away, 60, 1 / 60)
				end
				expect(out:FuzzyEq(away, 1e-3)).toBe(true) -- 0.4 seconds: somebody may look round
				local last, most = out, 0
				for _ = 1, 60 do
					out = guard().step(state, flat, shot, away, 60, 1 / 60)
					most = math.max(most, math.acos(math.clamp(out.LookVector:Dot(last.LookVector), -1, 1)))
					last = out
				end
				expect(most < math.rad(16)).toBe(true)
				expect(guard().blind(flat, shot, out, 60, WIDE)).toBe(nil)
			end
		)

		it(
			"a thoughtless camera behind somebody anywhere in Toon Meadows sees her, 59 of 60 times",
			function()
				local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount" } })
				local c = t.ClientHarness.new(h, h:Join())
				c:Advance(4, 0.1)
				local Mount, Critters = c.kernel:Get("Mount"), c.kernel.Core.Critters
				local solids = Mount:Solids()
				land = Critters.Scene()
				expect(land ~= nil).toBe(true)
				local s = {
					height = land.height,
					cast = function(...)
						solids:Cast(...)
					end,
				}
				local rng = c.globals.Random.new(7)
				local before, after, all, why = 0, 0, 0, {}
				for n = 1, 600 do
					local size = ({ 2.4, 8, 26, 75 })[n % 4 + 1]
					local x, z = rng:NextNumber(-480, 480), rng:NextNumber(-440, 440)
					local y = s.height(x, z) or 0
					if select(3, solids:Push(x, z, size * 0.3, y, y + size, size)) == nil then
						all += 1
						local yaw = rng:NextNumber(-math.pi, math.pi)
						local at = V(x, y + size * 0.6, z)
						local eye = at + V(math.sin(yaw) * size * 2.4, size * 0.5, math.cos(yaw) * size * 2.4)
						local shot = { subject = at, size = size, film = true }
						local from = look(eye, at)
						if guard().blind(s, shot, from, 60, WIDE) then
							before += 1
						end
						local bad = guard().blind(s, shot, run(s, shot, from), 60, WIDE)
						if bad then
							after += 1
							why[bad] = (why[bad] or 0) + 1
						end
					end
				end
				local text = string.format("%d places, blind before %d, after %d", all, before, after)
				for reason, count in why do
					text ..= string.format("; %s %d", reason, count)
				end
				print("      " .. text)
				if after > all / 60 then
					error(text)
				end
			end
		)
	end)
end
