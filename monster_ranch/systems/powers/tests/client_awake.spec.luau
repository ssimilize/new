-- Two faults of the drawing that somebody else has found by reading (previews/reports/bugs_client_ring.md, 1 and 5, 25 Dec): a thing cast on
-- while it is still awake, and what hangs in the air where she comes to later. One world for all: to open it takes a minute.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local FRAME = 1 / 30

	local world: { any }? = nil
	local function meadow(): (any, any, any, any, any)
		if not world then
			local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount", "powers" } })
			local p, q = h:Join(), h:Join()
			local c = t.ClientHarness.new(
				h,
				p,
				{ clients = { "big", "land", "friends", "mount", "hud", "powers" } }
			)
			c:Advance(1, FRAME)
			world = { h, p, q, c, c.kernel:Get("Powers") }
		end
		return table.unpack(world :: { any })
	end
	describe("powers", function()
		-- The real drawing with two things to hit instead of the whole land. Ink casts once more two seconds later (Config.STUFF).
		for _, same in { false, true } do
			local name = if same
				then "1. the second wave of ink reaches the thing the first one woke: both go on, and it ends where it stood"
				else "control: the second wave wakes another thing"
			it(name, function()
				local _, _, _, c = meadow()
				local scripts = c.localPlayer.PlayerScripts.Systems
				local play, things, failed = nil, {}, nil
				c.world:Run(function()
					for index, key in { "t_1", "t_2" } do
						local part = c.Instance.new("Part")
						part.Size = t.Roblox.Vector3.new(2, 6, 2)
						part.CFrame = t.Roblox.CFrame.new(10 * index, 3, 0)
						part.Parent = c.world.game:GetService("Workspace")
						things[key] = part
					end
					play = c:require(scripts.Powers.Play).new({
						kit = c.kernel.Core.World.Kit,
						stage = c.kernel.Core.Stage,
						say = function(text)
							return text
						end,
						height = function()
							return 0
						end,
						thing = function(key)
							return { recipe = "toon/lantern", x = things[key].Position.X, z = 0, size = 1 }
						end,
						root = function(key)
							return things[key]
						end,
					})
				end)
				local function wave(id: number, key: string)
					play:Show({
						id = id,
						line = "staticat",
						power = "bolt",
						stuff = "ink",
						size = 1,
						shape = "line",
						x = 0,
						z = 0,
						tx = 60,
						tz = 0,
						reach = 90,
						land = "toon",
						keys = { key },
						user = 1,
						step = 1,
						from = false,
						meet = false,
						awake = 1,
						quiet = false,
					})
				end
				local function run(seconds: number)
					c.world:Run(function()
						for _ = 1, seconds / FRAME do
							local ok, why = pcall(play.Step, play, FRAME)
							failed = failed or (not ok and tostring(why) or nil)
						end
					end)
				end
				c.world:Run(function()
					wave(1, "t_1")
				end)
				run(2)
				expect(failed).toBe(nil)
				c.world:Run(function()
					wave(2, if same then "t_1" else "t_2")
				end)
				run(65)
				expect(failed).toBe(nil)
				expect((things.t_1.Position - t.Roblox.Vector3.new(10, 3, 0)).Magnitude < 0.01).toBe(true)
			end)
		end

		it("5. what hangs in the air is seen by whoever comes into it", function()
			local h, p, q, c, Powers = meadow()
			local Mount, Land = h:System("Mount"), h:System("Land")
			local function put(who, x, z)
				Mount:Put(who, x, Land:Height(x, z), z, "test")
			end
			put(p, 0, -400)
			put(q, 0, 200)
			c:Advance(8, FRAME)
			h:Call(q, "Powers.Cast", { x = 0, z = 240 })
			local at = Mount:Where(q)
			local air = h:System("Powers"):Airs(at.x, at.z, 60)[1]
			expect(air ~= nil).toBe(true)
			-- the starter knows only lightning: let it be the wind of a house
			air.power, air.shape, air.size, air.stuff, air.reach = "updraft", "ring", 2, "moss", 90
			air.x, air.z, air.tx, air.tz, air.till = at.x, at.z, at.x, at.z, h.kernel.Clock.Unix() + 20
			c:Advance(0.5, FRAME)
			put(p, at.x + 4, at.z)
			c:Advance(1, FRAME)
			local here = c.kernel:Get("Mount"):Place().Position
			local lift = Powers:Air(here.X, here.Z)
			expect(lift > 0).toBe(true) -- it carries her
			expect(Powers._play:Count() > 0).toBe(true) -- and she sees by what
		end)
	end)
end
