-- For preview/*.scene.luau: a giant of the dusk in Toon Meadows, each of his wishes once with players who do it.
local TALL = { [0] = 2.4, [1] = 8, [2] = 26, [3] = 90 }
local LONG = { mouse = 5.5, cradle = 8, skip = 9, juggle = 9, leap = 10, thump = 7 } -- until the moment that shows what is meant

return function(s, id, wishes)
	s:Play({ systems = {}, clients = { "world_toon", "dusk" } })
	local Config = require(game:GetService("ReplicatedStorage").Systems.Dusk.Config)
	local Client = game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Dusk
	local row = Config.ById[id]
	local Figure =
		require(Client.Figures[string.upper(string.sub(row.figure, 1, 1)) .. string.sub(row.figure, 2)])
	local Table = require(Client.Table)
	local Shared = game:GetService("ReplicatedStorage").Systems.Dusk
	local Wishes, Visit = require(Shared.Wishes), require(Shared.Visit)
	local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)
	local Bots = require("./bots")(Wishes)
	local ctx, V = s.kernel:_context("Dusk"), Vector3.new
	for _, d in s.workspace:GetDescendants() do
		if d:IsA("BasePart") and d.Size.X > 400 then
			d.Color = Color3.fromRGB(99, 201, 69)
		end
	end
	local names = Figure.Names()
	for _, name in Table.Names(row) do
		table.insert(names, name)
	end
	s.Core.World.Kit:Ready(names, 200)
	local figure = Figure.new(ctx, row.scale)
	local board = Table.new(ctx, function()
		return 0
	end, row)
	local function calm()
		return {
			giant = id,
			x = 0,
			z = 0,
			fx = 0,
			fz = -1,
			since = 0,
			step = 1,
			share = 0.3,
			spot = 2,
			mood = "stands",
		}
	end
	local folk = {}
	for i, one in { { "mossbun", 1 }, { "pengling", 2 }, { "staticat", 3 }, { "wyrmlet", 3 } } do
		folk[i] = { line = one[1], form = one[2] }
	end
	-- Every body in the size it is asked for; made when it is needed.
	local function pet(i, size)
		local one = folk[i]
		one[size] = one[size]
			or s.Core.Critters.New({ line = one.line, form = one.form, size = TALL[size], still = true })
		return one[size]
	end
	local last = 0
	-- The true rules run, the players do what is wished, and the camera looks at it.
	local function run(seconds, wish, how)
		local visit = Visit.new(id, "toon", last, Rng.new(7))
		local see = table.clone(calm())
		for name, value in calm() do
			visit.see[name] = value
		end
		see = visit.see
		visit.list = { wish, wish, wish }
		see.at = -1000
		local me = Bots.new(see, #folk)
		board.who = function() -- there is no Mount here that knows it
			return me
		end
		local tick = ctx:Now()
		if wish then
			see.since, see.till, see.step = tick - 100, tick, 0
			see.mood = "comes" -- and is here now: the next thing is a wish
		end
		for _ = 1, seconds * 10 do
			local now = ctx:Now()
			if wish and now >= tick then
				tick += 0.25
				visit.need = 1e9
				Bots.step(me, see, now, 0.25)
				for _, fact in Visit.step(visit, now, 0.25, me) do
					board:Fact(fact)
				end
				see.share = math.min(1, (now - see.since) / seconds)
			elseif how and how.mood then
				see.mood, see.since, see.till = how.mood, how.since or see.since, how.till or now + 40
			end
			local on = wish ~= nil and see.mood == "wish"
			local one = {
				now = now,
				see = see,
				mood = see.mood,
				way = 0,
				fly = 0,
				hop = 0,
				squash = 1 + 0.03 * math.sin(now * 9),
				share = see.share,
				wish = if on then wish else nil,
				bare = wish == "cherry",
				open = if wish == "hug" then 1 elseif wish == "tower" then see.share else 0,
				eyes = V(70, 20, 240),
			}
			if wish == "race" then
				local sx, sz = Wishes.star(see, now)
				one.eyes = V(sx, 8, sz)
			end
			board:Step(0.1, now, if on then see else nil)
			board:Pose(one, see, now)
			figure:Pose(CFrame.new(), one)
			for i, body in me do
				for size, there in folk[i] do
					if type(size) == "number" and size ~= body.size then
						there:Place(CFrame.new(0, -4000, 0))
					end
				end
				local y = body.up + (if wish == "tower" then Wishes.top(see, body.x, body.z, now) or 0 else 0)
				pet(i, body.size):Place(CFrame.lookAt(V(body.x, y, body.z), V(0, y, 0)))
			end
			s:Step(0.1)
		end
		last = ctx:Now()
	end
	local function shot(name, from, look, fov)
		s:Camera(CFrame.lookAt(from, look), fov or 55)
		s:Step(1 / 60)
		s:Shot(name)
	end
	local high = row.high
	run(1.5)
	shot("from the grass", V(70, 7, 190), V(0, high * 0.55, 0), 62)
	for _, wish in wishes or Table.Wishes(row) do
		run(LONG[wish] or 6, wish)
		shot(wish, V(170, 95, 300), V(0, high * 0.38, 40), 52)
	end
	run(2.6, nil, { mood = "joy", since = ctx:Now() })
	shot("joy", V(130, 40, 290), V(0, high * 0.7, 10), 56)
end
