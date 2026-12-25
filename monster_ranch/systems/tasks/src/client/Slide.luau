--[[
	Slide, client (rules: shared/Slide). Over a mouse hole of a land whose six she has done in one go float the other five: each a small
	cloud with what stands beside it over there (Config, `by`), in an arc before the eye, on the side where it lies. One tap, and it is
	dark: down a chute, the things of the house she goes to come towards her, a light, and out.
	Who stands at a hole that has just swallowed somebody goes after her with the usual paw (Kinds/Hole asks Slide.after).
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Tasks.Config)
local Plan = require(ReplicatedStorage.Systems.Tasks.Slide)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local GAP, HIGH, CLOUD, ROOM = 5.4, 8.5, 1.05, 3.4 -- studs: from cloud to cloud, over the hole; scale of a cloud, what fits into it
local PIECES, L = 4, 40 -- the chute is the passage of system burrow
local FROM, FAR = 6, 146 -- studs down the chute, in at one end, out at the other
local THINGS = 16
-- What counts under her meanwhile. She has not been put down there, so for mount she is still in the meadow: without this the last guard of
-- the camera lifts the eye out of the chute until it stands above the grass (film of 24 Dec 2026: three seconds of one colour).
local WORLD = {
	inside = true,
	ground = function(): number
		return Plan.UNDER
	end,
	floor = function(): any
		return nil
	end,
	push = function(x: number, z: number): (number, number)
		return x, z
	end,
	roof = function(): number
		return 1e4
	end,
}
local LOST = { "toon/lost_key", "toon/lost_button", "toon/lost_thimble", "toon/lost_spool", "toon/lost_boot" }
-- what comes flying, by who lives where she goes to
local FLIES = {
	dig = LOST,
	parlour = { "toon/task_in_candle", "toon/task_in_cork", "toon/lost_thimble" },
	library = { "toon/task_in_worm", "toon/task_in_candle", "toon/lost_spool" },
	socks = { "toon/task_in_roll1", "toon/task_in_roll2", "toon/task_in_roll3" },
}

local Slide = {}

local ctx: any
local shelf: any
local places: { [string]: any }
local over: any = nil -- { task, list = { { place, cloud, thing, scale, at, stop } }, age }
local ride: any = nil

local function size(thing: any): Vector3
	return if thing:IsA("Model") then thing:GetExtentsSize() else thing.Size
end

local function arrived(natural: Vector3?, thing: any): Vector3?
	if natural then
		return natural
	end
	local now = size(thing)
	return if now.Y > 0 then now else nil
end

local function scaled(thing: any, natural: Vector3, scale: number)
	if thing:IsA("Model") then
		thing:ScaleTo(scale)
	else
		thing.Size = natural * scale
	end
end

-- In its own size again before it goes back to the kit: a Model keeps its factor, and the next one to take it asks in vain for the same.
local function back(thing: any, natural: Vector3?)
	if natural and natural.Y > 0 then
		scaled(thing, natural, 1)
	end
	shelf.Kit:Drop(thing)
end

function Slide.after(task: string): boolean
	local row = (ctx.Store:Get("global.Tasks.slides") or {})[task]
	return row ~= nil and row.till > shelf.Now()
end

function Slide.go(task: string, to: string?)
	local ok, why = ctx.Net:Request("Slide", { from = task, to = to })
	if not ok and type(why) == "string" then
		ctx.UI.Toast(why)
	end
end

-- ─── The pictures over the hole ──────────────────────────────────────────────────────

local function hide()
	if not over then
		return
	end
	for _, one in over.list do
		one.stop()
		back(one.cloud, one.wide)
		back(one.thing, one.natural)
	end
	over = nil
end

local function show(place: any)
	over = { task = place.id, list = {}, age = 0, at = V(place.x, shelf.Ground(place.x, place.z), place.z) }
	local away = CF(0, -400, 0)
	for n, other in Plan.others(place.id) do
		local one = { place = other, at = over.at } :: any
		one.cloud = shelf.Kit:Put("toon/work_thought", away, { shadow = false })
		one.thing = shelf.Kit:Put(other.by, away, { shadow = false })
		one.stop = ctx.UI.Touch({
			At = function()
				return one.at
			end,
			Size = GAP,
			Order = 5,
			Name = "Slide_" .. other.id,
			Do = function()
				ctx.Stage.Sound:Play("bubble", { at = one.at, pitch = 1.3 })
				Slide.go(place.id, other.id)
			end,
		})
		over.list[n] = one
	end
	ctx.Stage.Sound:Play("bubble", { at = over.at, pitch = 0.9 })
end

-- In an arc that faces her; who lies further to the left over there floats further to the left.
local function float(dt: number)
	over.age += dt
	local camera = workspace.CurrentCamera
	local eye = camera.CFrame
	local right = V(eye.RightVector.X, 0, eye.RightVector.Z).Unit
	if not over.sorted then
		over.sorted = true
		table.sort(over.list, function(a, b)
			return right:Dot(V(a.place.x - over.at.X, 0, a.place.z - over.at.Z))
				< right:Dot(V(b.place.x - over.at.X, 0, b.place.z - over.at.Z))
		end)
	end
	local middle = (#over.list + 1) / 2
	for n, one in over.list do
		local u = math.clamp(over.age * 4 - n * 0.35, 0.02, 1)
		local pop = 1 + 1.6 * (u - 1) ^ 3 + 0.6 * (u - 1) ^ 2
		local side = n - middle
		one.at = over.at
			+ right * side * GAP
			+ V(0, HIGH - side * side * 0.55 + 0.3 * math.sin(over.age * 1.4 + n), 0)
		local flat = V(eye.Position.X, one.at.Y, eye.Position.Z)
		if (flat - one.at).Magnitude > 0.5 then
			local face = CFrame.lookAt(one.at, flat) * TURN(0, math.pi, 0) -- its front, +z, to the eye
			-- what has not arrived yet has no size, and nothing is made of that
			one.wide, one.natural = arrived(one.wide, one.cloud), arrived(one.natural, one.thing)
			if one.wide then
				scaled(one.cloud, one.wide, CLOUD * pop)
			end
			if one.natural then
				local natural = one.natural
				local scale = ROOM / math.max(natural.Y, natural.X * 0.8, natural.Z * 0.8)
				scaled(one.thing, natural, scale * CLOUD * pop)
			end
			one.cloud:PivotTo(face)
			one.thing:PivotTo(
				face
					* CF(0, -1.7 * CLOUD * pop, 1.6 * CLOUD * pop)
					* TURN(0.12, 0.5 * math.sin(over.age * 0.8 + n), 0)
			)
		end
	end
end

-- Every now and then: which hole does she stand at?
local function look()
	local Mount = shelf.Mount
	local best: any = nil
	if Mount:Size() == 0 and not Mount:Busy() and not ctx.Store:Get("session.Tasks.now") then
		local at, Story = Mount:Place().Position, ctx:Get("Story")
		for _, place in places do
			if
				place.kind == "hole"
				and (place.x - at.X) ^ 2 + (place.z - at.Z) ^ 2 < Plan.NEAR ^ 2
				and at.Y > Config.UNDER / 2
				and Story
				and Story:Sewn(place.land, "run")
			then
				best = place
			end
		end
	end
	if over and (not best or best.id ~= over.task) then
		hide()
	end
	if best and not over then
		show(best)
	end
end

-- ─── Down the chute ──────────────────────────────────────────────────────────────────

local function lamp(at: Vector3, range: number, studs: number): any
	local part = Instance.new("Part")
	part.Name, part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch =
		"TaskLamp", true, false, false, false
	part.Material, part.Color, part.Shape =
		Enum.Material.Neon, Color3.fromRGB(255, 214, 140), Enum.PartType.Ball
	part.Size, part.Position, part.CastShadow = V(studs, studs, studs), at, false
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = part.Color, range, 1.6
	light.Parent = part
	part.Parent = workspace
	return part
end

local function away(z: number): (number, number)
	-- the chute itself is straight: she swings from wall to wall in it
	return math.sin(z * 0.075) * 5, 0.6 * math.abs(math.sin(z * 0.15))
end

local function begin(now: any)
	local place, to = places[now.from], places[now.to]
	local base = CF(place.x, Plan.UNDER, place.z) * TURN(0, place.turn or 0, 0)
	local kit = require(script.Parent.Dress).of(shelf, place.land).Kit
	ride = { base = base, time = 0, kit = kit, things = {}, flies = {}, lamps = {}, rooms = {} }
	hide()
	for n = 1, PIECES do
		local at = base * V(0, 0, (n - 0.5) * L)
		local id = "task_slide_" .. n
		ctx:Get("Land")
			:Roof(id, { x = at.X, z = at.Z, r = L * 0.62, low = Plan.UNDER - 1, high = Plan.UNDER + 15 })
		table.insert(ride.rooms, id)
		table.insert(ride.things, kit:Put("toon/task_pass", base * CF(0, 0, (n - 1) * L)))
		table.insert(ride.lamps, lamp(base * V(if n % 2 == 0 then 8 else -8, 11, (n - 0.6) * L), 26, 0.7))
	end
	table.insert(ride.things, kit:Put("toon/task_pass_end", base * CF(0, 0, 1)))
	table.insert(ride.lamps, lamp(base * V(0, 6, FAR + 8), 60, 9))
	local kinds = FLIES[to.inside or "dig"]
	for n = 1, THINGS do
		local recipe = kinds[(n - 1) % #kinds + 1]
		local thing = shelf.Kit:Put(recipe, base * CF(0, 4, 20), { shadow = false })
		local a = n * 2.4 -- round and round, never in her way
		ride.flies[n] =
			{ thing = thing, x = math.sin(a) * 8.5, y = 6.5 + math.cos(a) * 4.5, z = 18 + n * 8, turn = n }
	end
	ride.dark = ctx.Stage.Light:Push("task_slide", { exposure = -0.4, vignette = 0.45 }, 0.05)
	shelf.Mount:Take("slide")
	shelf.Mount:World(WORLD)
	ride.film = ctx.Stage.Camera:Take({
		name = "Tasks.Slide",
		priority = 18,
		blend = 0,
		step = function()
			local z = ride.z or FROM
			local x, y = away(z - 9)
			local eye = V(x * 0.5, 6.2 + y, math.max(2, z - 12))
			local tilt = math.sin(ride.time * 5) * 0.09
			return base * CFrame.lookAt(eye, V(x * 0.8, 3.2, z + 16)) * TURN(0, 0, tilt), 82
		end,
	})
	ctx.Stage.Sound:Play("pop", { pitch = 0.6 })
	ctx.Stage.Sound:Play("whoosh", { pitch = 0.7 })
	ctx.Stage.Buzz("light")
end

local function finish()
	local was = ride
	ride = nil
	for _, thing in was.things do
		was.kit:Drop(thing)
	end
	for _, one in was.flies do
		back(one.thing, one.natural)
	end
	for _, one in was.lamps do
		one:Destroy()
	end
	for _, id in was.rooms do
		ctx:Get("Land"):Roof(id, nil)
	end
	shelf.Mount:World(nil)
	was.film:Release(0)
	was.dark:Release(0.5)
	shelf.Mount:Give("slide")
	-- out she pops
	shelf.Mount:Fling(26)
	local at = shelf.Mount:Place().Position
	ctx.Stage.Sound:Play("pop", { at = at, pitch = 1.3 })
	ctx.Stage.Fx:Burst("poof", at, { size = 1.6 })
	ctx.Stage.Buzz("medium")
end

local function slide(dt: number)
	ride.time += dt
	local u = math.min(1, ride.time / Plan.SECONDS)
	local z = FROM + (FAR - FROM) * (0.35 * u + 0.65 * u * u) -- faster and faster
	local x, y = away(z)
	local ahead = away(z + 1)
	local body = shelf.Mount:Body()
	local at = ride.base
		* CF(x, y, z)
		* TURN(0, math.pi + math.atan2(ahead - x, 1), 0)
		* TURN(0, 0, -(ahead - x) * 1.4)
	ride.z = z
	if body then
		shelf.Mount:Carry({ body = at, hero = at * body:Local("back"), pose = "sit", studs = 2 })
	end
	for _, one in ride.flies do
		one.turn += dt * 5
		if not one.natural then
			local natural = arrived(nil, one.thing)
			if natural then
				one.natural = natural
				scaled(one.thing, natural, 2.6 / math.max(natural.X, natural.Y, natural.Z))
			end
		end
		one.thing:PivotTo(
			ride.base * CF(one.x, one.y, one.z - ride.time * 14) * TURN(one.turn, one.turn * 0.7, 0)
		)
		if not one.past and one.z - ride.time * 14 < z then
			one.past = true
			if one.turn % 2 < 1 then
				ctx.Stage.Sound:Play("whoosh", { pitch = 1.5, volume = 0.35 })
			end
		end
	end
end

function Slide.Init(context: any, theirs: any, all: { [string]: any })
	ctx, shelf, places = context, theirs, all
	ctx.Store:Watch("session.Tasks.slide", function(now)
		if now and not ride then
			begin(now)
		elseif not now and ride then
			finish()
		end
	end)
	local wait = 0
	ctx:OnStep(function(dt: number)
		wait -= dt
		if wait <= 0 then
			wait = 0.3
			look()
		end
		if ride then
			slide(dt)
		elseif over then
			float(dt)
		end
	end, { name = "Slide" })
	ctx.Bin:Add(hide)
end

return Slide
