--[[
	Village, client: whoever stands at a ranch with a wish, at mine and at those I pass, and the one button of it: my light is the one
	that is missing. Whoever lives there makes it fit with the ladder, like any thing.

	Hears     Fitted, Lent      Store   global.Village.wishes, global.Home.sites
	Asks      Home (Yard), Folk (Body, Thing), Land (Height), Hud (Offer, Toast), Mount

	API
	  Village:Near() -> { caller }        those that are drawn (scenes, specs)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)

local Caller = require(script.World.Caller)

type Any = any

local Village = { Name = "Village", Dependencies = { "Home", "Folk" } }

local ctx: Any
local places: { [string]: Any } = {}
local callers: { [string]: Any } = {} -- [user_name]
local offer: Any = nil
local look = 0

local COME, GO = 190, 230 -- studs from the middle of a ranch
local MOST = 6
local REACH = 20 -- studs from the wished thing: here I can give
local FLAT = Vector3.new(1, 0, 1)

function Village:Near(): { [string]: Any }
	return callers
end

local function feet(): Vector3?
	local Mount = ctx:Get("Mount")
	local place = Mount and Mount.Place and Mount:Place()
	if place and place ~= CFrame.identity then
		return place.Position
	end
	local character = ctx.Player.Character
	local root = character and character.PrimaryPart
	return root and root.Position - Vector3.new(0, 3, 0)
end

local function count(): number
	local n = 0
	for _ in callers do
		n += 1
	end
	return n
end

local function sync(me: Vector3)
	local all = ctx.Store:Get("global.Village.wishes") or {}
	local wanted = {}
	for id, site in ctx.Store:Get("global.Home.sites") or {} do
		local place = site and places[id]
		if place then
			-- Where it is now: he may be on his way with it, or lie in another land.
			local yard = ctx:Get("Home"):Yard(site.user)
			local middle = if yard and yard.plot then yard.plot.Position else Vector3.new(place.x, 0, place.z)
			local far = ((middle - me) * FLAT).Magnitude
			for name, row in all["u" .. site.user] or {} do
				local key = site.user .. "_" .. name
				local one = callers[key]
				if far < (if one then GO else COME) then
					wanted[key] = true
					if one then
						one:Row(row)
					elseif not row.met and count() < MOST then
						callers[key] = Caller.new(ctx, place, site.user, name, row)
					end
				elseif one then
					one:Destroy()
					callers[key] = nil
				end
			end
		end
	end
	for key, one in callers do
		if not wanted[key] then
			one:Row(nil) -- it waves and goes
		end
	end
end

local function give(one: Any)
	local ok, news = ctx.Net:Request("Fit", { user = one.User, name = one.Name })
	local at = one:Target() or one:At()
	if not ok then
		ctx.UI.Toast({ Text = tostring(news), Icon = "sparkle", Kind = "bad" })
		return
	end
	ctx.Stage.Sound:Play("grow", { at = at })
	ctx.Stage.Buzz("medium")
end

-- Where the light of a neighbour comes from: the window of the ranch next door, or as far towards it as one can see.
local function window(me: Vector3): Vector3
	local best, away = Vector3.new(1, 0, 0), math.huge
	local mine = nil
	for _, place in places do
		local way = (Vector3.new(place.x, me.Y, place.z) - me) * FLAT
		if way.Magnitude < 90 then
			mine = place -- the ranch she stands on is not next door
		elseif way.Magnitude < away then
			best, away = way, way.Magnitude
		end
	end
	return me + best.Unit * math.min(70, if mine then away - 60 else away) + Vector3.new(0, 14, 0)
end

-- A thing at somebody else's ranch that is some lights short; at my own one only when mine lie in other things.
local function open(one: Any): boolean
	local row = one:Wish()
	return if one.User == ctx.Player.UserId then row.lack ~= nil else not row.less
end

local function ask(me: Vector3)
	local Hud = ctx:Get("Hud")
	if not Hud then
		return
	end
	local best, away = nil, REACH
	for _, one in callers do
		local at = open(one) and one:Target()
		local far = if at then ((at - me) * FLAT).Magnitude else math.huge
		if far < away then
			best, away = one, far
		end
	end
	if (offer and offer.one) == best then
		return
	end
	if offer then
		offer.stop()
		offer = nil
	end
	if best then
		local at = best:Target()
		offer = {
			one = best,
			stop = Hud:Offer("village.fit", {
				icon = "sparkle",
				at = function()
					return best:Target()
				end,
				x = at.X,
				z = at.Z,
				reach = REACH,
				order = 32,
				fn = function()
					-- The light flies in the same frame; the thing grows when the server has said yes.
					local to = best:Target()
					if to then
						ctx.Stage.Fx:Fly({
							from = me + Vector3.new(0, 4, 0),
							to = to,
							count = 3,
							kind = "star",
							seconds = 0.5,
						})
					end
					task.spawn(give, best)
				end,
			}),
		}
	end
end

local function step(dt: number)
	local me = feet()
	if not me then
		return
	end
	look -= dt
	if look <= 0 then
		look = 0.25
		sync(me)
		ask(me)
	end
	for key, one in callers do
		if not one:Step(dt, me) then
			one:Destroy()
			callers[key] = nil
		end
	end
end

function Village.Init(context)
	ctx = context
	for _, site in Lands.SITES do
		places[site.id] = site
	end
	ctx.Cue:Subscribe("Home.Tells", function(tell)
		local one = callers[ctx.Player.UserId .. "_f1"]
		if tell.name == "village" and one then
			one:Wave()
		end
	end)
	ctx.Net:On("Lent", function(told)
		local me = feet()
		if not me then
			return
		end
		local house, hand = window(me), me + Vector3.new(0, 4, 0)
		ctx.Stage.Fx:Fly({
			from = if told.n > 0 then house else hand,
			to = if told.n > 0 then hand else house,
			count = math.min(math.abs(told.n), 8),
			kind = "star",
			seconds = 0.8,
		})
		local Hud = ctx:Get("Hud")
		if told.n > 0 and Hud then
			Hud:Toast({ Text = "A neighbour lends you the light.", Icon = "sparkle" })
		end
	end)
	ctx.Net:On("Fitted", function(told)
		local one = callers[told.user .. "_" .. told.name]
		local Hud = ctx:Get("Hud")
		if one and next(told.gives) then
			ctx.Stage.Fx:Fly({
				from = one:At() + Vector3.new(0, 4, 0),
				to = (feet() or one:At()) + Vector3.new(0, 3, 0),
				count = 12,
				kind = "heart",
				seconds = 1.2,
			})
		end
		if Hud then
			Hud:Toast({
				Text = if told.helped then "Your light made it fit!" else "It fits! Thank you!",
				Icon = "heart",
			})
		end
	end)
end

function Village.Start()
	ctx:OnStep(step, { name = "Village" })
end

return Village
