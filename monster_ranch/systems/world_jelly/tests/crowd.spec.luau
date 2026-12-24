--[[
	How much of Jelly Lagoon is in the picture at once, on the way up and on the way down, with the camera of the previews. Its
	giants have carved faces and cost more than those of other worlds (Recipes.CARVED); in return fewer things stand here.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local PLACE = 2
	local MOST = 45000 -- triangles of this world in one picture
	local CROWD = 12 -- things one looks at: large enough, and their middle in the picture
	local LARGE = 0.12 -- of the height of the picture
	local TALL, WIDE = math.tan(math.rad(35)), math.tan(math.rad(35)) * 16 / 9
	local V, C = t.Roblox.Vector3, t.Roblox.CFrame
	-- Made of several recipes, but one thing to whoever looks.
	local ONE = {
		["jelly/bell"] = "jelly/medusa",
		["jelly/bell_light"] = "jelly/medusa",
		["jelly/bell_lids"] = "jelly/medusa",
		["jelly/gum"] = "jelly/medusa",
		["jelly/tentacle"] = "jelly/medusa",
		["jelly/ribbon"] = "jelly/medusa",
		["jelly/plate"] = "jelly/tower",
		["jelly/mould"] = "jelly/tower",
		["jelly/frog"] = "jelly/tower",
		["jelly/axolotl"] = "jelly/tower",
		["jelly/hippo"] = "jelly/tower",
		["jelly/puffer"] = "jelly/tower",
		["jelly/piano"] = "jelly/tower", -- what the four have swallowed
		["jelly/keys"] = "jelly/tower",
		["jelly/fish"] = "jelly/tower",
		["jelly/sock"] = "jelly/tower",
		["jelly/duck"] = "jelly/tower",
		["jelly/lolly"] = "jelly/garden", -- what grows on the slices of cake; each slice counts
		["jelly/cane"] = "jelly/garden",
		["jelly/cherry"] = "jelly/garden",
		["jelly/arms"] = "jelly/small",
		["jelly/medusa"] = "jelly/small",
		["jelly/bubble"] = "jelly/bubble",
		["jelly/tub"] = "jelly/bubble",
		["jelly/gummy"] = "jelly/bears",
		["jelly/gummy_glad"] = "jelly/bears",
		["jelly/bear"] = "jelly/bears",
		["jelly/bear_glad"] = "jelly/bears",
		["jelly/whale"] = "jelly/whale",
		["jelly/whale_lid"] = "jelly/whale",
		["jelly/whale_fin"] = "jelly/whale",
		["jelly/whale_heart"] = "jelly/whale",
		["jelly/rib"] = "jelly/whale",
		["jelly/rib_lit"] = "jelly/whale",
	}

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

	describe("world_jelly, what is in the picture", function()
		for which = 1, 2 do
			it("is never too much, moments " .. which, function()
				local h = t.TestKernel.new({ systems = {} })
				local c = t.ClientHarness.new(h, h:Join(), { clients = { "world_jelly" } })
				c.kernel.Prefs.Auto(false)
				c.kernel.Prefs.Quality(3)
				c:require(c.systems:FindFirstChild("WorldJelly").Moments).Force = which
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
										-- The jellyfish hides what stands on its other side.
										local a, b =
											camera.Position, pivot:PointToWorldSpace(fact.middle * scale)
										local share = (floor - a.Y) / (b.Y - a.Y)
										local cut = a:Lerp(b, share)
										local across = math.sqrt(cut.X ^ 2 + cut.Z ^ 2)
										local behind = share > 0
											and share < 1
											and across > 160
											and across < 310
										local inside = at.Z < 0
											and math.abs(at.X) < -at.Z * WIDE
											and math.abs(at.Y) < -at.Z * TALL
										if inside and not behind then
											ones[one] = true
											things += 1
											table.insert(names, string.sub(one, 7))
										end
									end
								end
							end
						end
					end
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
						for i = 1, math.min(24, #rows) do
							heavy ..= string.format("%s %d  ", string.sub(rows[i][1], 6), rows[i][2])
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
					Stack:Show(way:UpZ(at), at)
					c.world:Frame(1 / 10)
					look(follow(way:Up(at), false), string.format("up %.1f s", at))
				end
				way:Rocket(PLACE + 1.4)
				Stack:On(way, true)
				for at = 0, way.Dive, 1 / 10 do
					local z = way:DownZ(at)
					Stack:Show(z, at)
					c.world:Frame(1 / 10)
					if z < PLACE and z > PLACE - 1 then
						look(follow(way:Down(at), true), string.format("down %.1f s", at))
					end
				end
				print(
					string.format("moments %d: at most %d triangles in the picture (%s)", which, most, when)
				)
				print("  " .. heavy)
				print(string.format("  and %d large things (%s): %s", crowd, whenCrowd, list))
				expect(most > 5000).toBe(true)
				if most > MOST then -- a failed case says what is too much
					error(string.format("%d triangles in the picture (%s): %s", most, when, heavy))
				end
				if crowd > CROWD then
					error(string.format("%d large things (%s): %s", crowd, whenCrowd, list))
				end
			end)
		end
	end)
end
