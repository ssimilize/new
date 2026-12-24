--[[
	Crowd: how much of a world is in the picture at once, on the way up and on the way down, with the camera of the previews.
	Giants with carved faces cost more than the 60,000 triangles a world may have (Recipes.CARVED); in return fewer things stand
	there. Each world says it in its own tests/crowd.spec.luau:

		return require("../../worlds/tests/Crowd")({ pack = "world_clay", place = 3, folder = "WorldClay" })

		plays      how many plays each act of its Moments has (2)
		one        { [thing] = name } made of several recipes, but one thing to whoever looks
		behind     { from, to } studs from the middle: the floor hides what is seen through there ({ 160, 310 })
		always     the name of a thing that counts wherever its middle is
		most       triangles of this world in one picture (80,000; on average over a flight at most 45,000: the lead's numbers of
		           24 December, after a frame of the ranch with all its pets was measured at 345,000)

		things     how many large things may be in one picture (12); a world with more says why
		trace      true: build/logs/crowd_<pack><plays>.txt gets a line for every picture with what is heavy in it

	The camera has to come from scripts/runtime/FixedCFrame: Lune's own lookAt turns it the wrong way, and for a day these specs
	counted what lies below while one looks up.
]]
type Any = any

return function(world: {
	pack: string,
	place: number,
	folder: string,
	plays: number?,
	one: Any,
	behind: { number }?,
	always: string?,
	most: number?,
	things: number?,
	trace: boolean?,
})
	return function(t)
		local describe, it, expect = t.describe, t.it, t.expect
		local PACK, PLACE, FOLDER = world.pack, world.place, world.folder
		local ONE, BEHIND = world.one or {}, world.behind or { 160, 310 }
		local SHORT = #string.match(world.pack, "_(.+)$") + 2 -- names without their world
		local MOST = world.most or 80000 -- triangles of this world in one picture
		local USUAL = 45000 -- the same on average over a flight
		local TRACE = world.trace -- a line for every picture
		local CROWD = world.things or 12 -- things one looks at: large enough, and their middle in the picture
		local LARGE = 0.12 -- of the height of the picture
		local TALL, WIDE = math.tan(math.rad(35)), math.tan(math.rad(35)) * 16 / 9
		local V = t.Roblox.Vector3
		local C: any = require("../../../scripts/runtime/FixedCFrame")

		-- Behind the flyer, up never steeper than 52 degrees, down never steeper than 68.
		local function follow(at: any, down: boolean): any
			local look = at.LookVector
			local flat = V.new(look.X, 0, look.Z).Unit
			local pitch = math.clamp(math.asin(look.Y), -math.rad(68), math.rad(52))
			local aim = flat * math.cos(pitch) + V.new(0, math.sin(pitch), 0)
			return C.lookAt(at.Position - aim * 22, at.Position) * C.new(0, if down then 3 else -3, 0)
		end

		-- As an engine leaves things out: a box of which all corners lie beyond the same side of the picture.
		local function seen(camera: any, pivot: any, corners: { any }, scale: number): boolean
			local out = { 0, 0, 0, 0, 0 }
			for _, corner in corners do
				local at = camera:PointToObjectSpace(pivot:PointToWorldSpace(corner * scale))
				local far = -at.Z
				out[1] += if far < 0.5 then 1 else 0
				out[2] += if at.X > far * WIDE then 1 else 0
				out[3] += if -at.X > far * WIDE then 1 else 0
				out[4] += if at.Y > far * TALL then 1 else 0
				out[5] += if -at.Y > far * TALL then 1 else 0
			end
			return math.max(table.unpack(out)) < 8
		end

		describe(PACK .. ", what is in the picture", function()
			for which = 1, world.plays or 2 do
				it("is never too much, moments " .. which, function()
					local h = t.TestKernel.new({ systems = {} })
					local c = t.ClientHarness.new(h, h:Join(), { clients = { PACK } })
					c.kernel.Prefs.Auto(false)
					c.kernel.Prefs.Quality(3)
					c:require(c.systems:FindFirstChild(FOLDER).Moments).Force = which
					local Stack = c.kernel.Core.World.Stack
					local Sky = c:require(c.world.game:GetService("ReplicatedStorage").Content.Sky)
					local plot = Sky.plot(1)
					local way = Sky.way({
						from = (plot * C.new(20, 6, -34)).Position,
						to = (plot * C.new(38, 1, 2)).Position,
						top = PLACE + 1.4,
					})
					local Recipes = t.Package("Craft.Recipes")
					local entries, known = {}, {}
					for _, entry in Recipes.collect(t.Loader.game:GetService("ReplicatedStorage").Systems) do
						entries[entry.name] = entry
					end
					-- Triangles, middle and radius of a recipe.
					local function facts(name: string): any
						if not known[name] then
							local made = Recipes.compute(entries[name])
							local low, high = V.new(1, 1, 1) * math.huge, V.new(1, 1, 1) * -math.huge
							for _, piece in made.pieces do
								local ax, ay, az, bx, by, bz = piece.shape:Bounds()
								low, high = low:Min(V.new(ax, ay, az)), high:Max(V.new(bx, by, bz))
							end
							local corners = {}
							for i = 0, 7 do
								corners[i + 1] = V.new(
									if i % 2 == 0 then low.X else high.X,
									if i // 2 % 2 == 0 then low.Y else high.Y,
									if i // 4 == 0 then low.Z else high.Z
								)
							end
							known[name] = {
								triangles = made.triangles,
								corners = corners,
								middle = (low + high) / 2,
								radius = (high - low).Magnitude / 2,
							}
						end
						return known[name]
					end
					local most, crowd, when, whenCrowd, list, heavy = 0, 0, "", "", "", ""
					local looks, total, over = 0, 0, 0
					local trail = {}
					local function look(camera: any, where: string)
						local sum, things, names, by, ones = 0, 0, {}, {}, {}
						local floor = Stack._rows[PLACE].place.Floor
						for _, layer in Stack._rows[PLACE].layers do
							for _, record in layer.things do
								local thing = record.instance
								if thing and entries[thing.Name] then
									local fact = facts(thing.Name)
									local scale = record.options.scale or 1
									local pivot = thing:GetPivot()
									if seen(camera, pivot, fact.corners, scale) then
										local at = camera:PointToObjectSpace(
											pivot:PointToWorldSpace(fact.middle * scale)
										)
										local size = fact.radius * scale / math.max(-at.Z, 1) / TALL
										sum += fact.triangles
										by[thing.Name] = (by[thing.Name] or 0) + fact.triangles
										local one = ONE[thing.Name] or thing.Name
										if size > LARGE and not (ONE[thing.Name] and ones[one]) then
											-- The floor hides what stands on its other side.
											local a, b =
												camera.Position, pivot:PointToWorldSpace(fact.middle * scale)
											local share = (floor - a.Y) / (b.Y - a.Y)
											local cut = a:Lerp(b, share)
											local across = math.sqrt(cut.X ^ 2 + cut.Z ^ 2)
											local behind = share > 0
												and share < 1
												and across > BEHIND[1]
												and across < BEHIND[2]
											local inside = at.Z < 0
												and math.abs(at.X) < -at.Z * WIDE
												and math.abs(at.Y) < -at.Z * TALL
											if one == world.always or inside and not behind then
												ones[one] = true
												things += 1
												table.insert(names, string.sub(one, SHORT))
											end
										end
									end
								end
							end
						end
						if TRACE then
							local rows = {}
							for name, much in by do
								table.insert(rows, { string.sub(name, SHORT), much })
							end
							table.sort(rows, function(a, b)
								return a[2] > b[2]
							end)
							for i, row in rows do
								rows[i] = row[1] .. " " .. row[2]
							end
							table.insert(
								trail,
								string.format(
									"%s  height %d  %d: %s",
									where,
									camera.Y,
									sum,
									table.concat(rows, "  ", 1, math.min(#rows, 14))
								)
							)
							require("@lune/fs").writeFile(
								"build/logs/crowd_" .. PACK .. which .. ".txt",
								table.concat(trail, "\n")
							)
						end
						looks, total, over = looks + 1, total + sum, over + (if sum > MOST then 1 else 0)
						if sum > most then
							most, when = sum, where
							local rows = {}
							for name, much in by do
								table.insert(rows, { name, much })
							end
							table.sort(rows, function(a, b)
								return a[2] > b[2]
							end)
							heavy = ""
							for i = 1, math.min(20, #rows) do
								heavy ..= string.format("%s %d  ", string.sub(rows[i][1], SHORT), rows[i][2])
							end
						end
						if things > crowd then
							crowd, whenCrowd, list = things, where, table.concat(names, " ")
						end
					end
					Stack:On(way)
					Stack:Show(PLACE - 0.99, 0)
					for _ = 1, 400 do
						c.world:Frame(1 / 60)
					end
					for at = way:Crossing(PLACE) or 0.6, way:Crossing(PLACE + 1), 1 / 10 do
						local camera = follow(way:Up(at), false)
						c.world.workspace.CurrentCamera.CFrame = camera -- some things are only there for who is near
						Stack:Show(way:UpZ(at), at)
						c.world:Frame(1 / 10)
						look(camera, string.format("up %.1f s", at))
					end
					way:Rocket(PLACE + 1.4)
					Stack:On(way, true)
					for at = 0, way.Dive, 1 / 10 do
						local z = way:DownZ(at)
						local camera = follow(way:Down(at), true)
						c.world.workspace.CurrentCamera.CFrame = camera
						Stack:Show(z, at)
						c.world:Frame(1 / 10)
						if z < PLACE and z > PLACE - 1 then
							look(camera, string.format("down %.1f s", at))
						end
					end
					print(
						string.format(
							"moments %d: at most %d triangles in the picture (%s)",
							which,
							most,
							when
						)
					)
					print("  " .. heavy)
					print(string.format("  and %d large things (%s): %s", crowd, whenCrowd, list))
					expect(most > 5000).toBe(true)
					if most > MOST or total / looks > USUAL then -- a failed case says what is too much
						error(
							string.format(
								"%d triangles in the picture (%s), %d on average, too many in %d of %d pictures: %s",
								most,
								when,
								total / looks,
								over,
								looks,
								heavy
							)
						)
					end
					if crowd > CROWD then
						error(string.format("%d large things (%s): %s", crowd, whenCrowd, list))
					end
				end)
			end
		end)
	end
end
