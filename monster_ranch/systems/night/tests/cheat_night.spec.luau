-- A cheat that works today: from night 40 on a parcel pays as long as waves still pay today, and only whoever moves a light uses waves up.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local process = require("@lune/process")
	local Config, Field, Waves, Pay =
		t.Shared("Night", "Config"),
		t.Shared("Night", "Field"),
		t.Shared("Night", "Waves"),
		t.Shared("Night", "Pay")

	-- CHEATS=1 runs a known hole as a plain case, which fails with what is wrong today. Without it the case passes as long as the hole is
	-- there (`says` = how it fails), and fails once it is mended: then make it an `it`. previews/reports/cheats_2.md
	local function known(name: string, says: string, fn: () -> ())
		it(name, function()
			if process.env.CHEATS then
				return fn()
			end
			local ok, why = pcall(fn)
			if ok then
				error("this hole is mended: make it a plain case")
			elseif not string.find(tostring(why), says, 1, true) then
				error(why, 0)
			end
		end)
	end

	describe("Night and a cheat", function()
		known(
			"parcels end with the day's pay, for hands that move nothing as well",
			"expected true to be false",
			function()
				-- The first night from 40 on in whose first wave somebody runs with a parcel: everybody can read that in shared/Waves.
				local night, late
				for n = Config.CALLED + 37, 90 do
					for _, row in Waves.of(n).waves[1].list do
						if row.trick == "parcel" and (not late or row.at < late) then
							night, late = n, row.at
						end
					end
				end
				assert(night, "no parcel in any first wave")

				local at = {}
				local h = t.TestKernel.new({
					systems = { "big", "bag", "home", "night" },
					stubs = {
						Land = {
							Thing = function() end,
							Pocket = function() end,
							Height = function()
								return 20
							end,
						},
						Mount = {
							Where = function(_, p)
								return at[p.UserId]
							end,
							Near = function(_, p, x, z, reach)
								local one = at[p.UserId]
								return one ~= nil and (one.x - x) ^ 2 + (one.z - z) ^ 2 < reach * reach
							end,
							Busy = function() end,
							Lead = function(_, p)
								return "x_" .. p.UserId
							end,
							Put = function(_, p, x, _, z)
								at[p.UserId] = { x = x, z = z }
							end,
						},
						Story = {
							Did = function()
								return false
							end,
						},
						Friends = {
							Families = function()
								return 4
							end,
							List = function()
								return { "m1" }
							end,
							Get = function() end,
							Key = function(_, p, id)
								return "m_" .. p.UserId .. "_" .. id
							end,
							Home = function()
								return {}
							end,
						},
					},
				})
				local Big, Bag, Home = h:System("Big"), h:System("Bag"), h:System("Home")
				local size = 0
				local real = Big.Size
				function Big:Size(key)
					return if string.sub(key, 1, 2) == "x_" then size else real(self, key)
				end
				local p = h:Join()
				h:Advance(1)
				h:Section(p, "Home").step = 3
				h:Section(p, "Night").best = night - 1
				local function stand(x, z)
					local wx, wz = Home:Spot(p, x, z)
					at[p.UserId] = { x = wx, z = wz }
				end
				local before, began = Bag:Count(p, "stuff", "ink"), h.adapters.Clock.Unix()
				local rounds, parcels, moved = 20, 0, 0
				for _ = 1, rounds do
					stand(Field.bell(Home:Pieces(p)))
					local rung = h:Invoke(p, "Night.Ring", { bell = 1 })
					assert(rung.ok, tostring(rung.err))
					local got, runner = Bag:Count(p, "stuff", "ink"), nil
					for _ = 1, 450 do
						h:Advance(Config.STEP)
						local seen = h.kernel.State:GlobalRoot("Night").open["u" .. p.UserId]
						if not seen or Bag:Count(p, "stuff", "ink") > got then
							break
						end
						if seen.phase == "on" and h.adapters.Clock.Unix() % 1 < Config.STEP then
							local all = h:Invoke(p, "Night.Look", { user = p.UserId })
							runner = nil
							for _, one in all.ok and all.data.crowd or {} do
								if one.trick == "parcel" then
									runner = one
								end
							end
							if runner then -- she rides beside him, in the size he laughs at, and bumps
								size = if runner.size < 2 then runner.size + 1 else 0
								stand(runner.x, runner.z)
								h:Invoke(p, "Night.Bump", { user = p.UserId, who = runner.who })
							end
						end
					end
					parcels += if Bag:Count(p, "stuff", "ink") > got then 1 else 0
					h:Invoke(p, "Night.Stop")
					h:Advance(Config.DAWN + 1)
				end
				moved = h:Section(p, "Night").pay.waves
				local stuffs = Bag:Count(p, "stuff", "ink") - before
				print(
					string.format(
						"night %d: rung %d times in %d seconds, %d parcels, %d stuffs, waves counted today %d of %d, best night still %d",
						night,
						rounds,
						h.adapters.Clock.Unix() - began,
						parcels,
						stuffs,
						moved,
						Pay.FULL,
						h:Section(p, "Night").best
					)
				)
				-- Whoever defends her home meets at most one parcel in each of the fifteen waves that pay.
				expect(parcels > Pay.FULL and moved == 0).toBe(false)
			end
		)
	end)
end
