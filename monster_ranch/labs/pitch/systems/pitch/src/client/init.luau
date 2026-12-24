--[[
	Pitch, client: plays one shot of the pitch video on the player's real ranch (labs/pitch/README.md). A shot is a table that
	arrives as JSON, so a new camera or another pet needs no new place.

	Attributes of Workspace on the client:
	  Pitch       the shot as JSON, or "@pets" / "@pets:hoop" out of Shots.luau
	  PitchState  "ready", "waits" (everything stands, films from PitchGo on), "runs", "done"
	  PitchGo     true: the recording runs  PitchLog    { { number, name, seconds } }: what happened when
	In the picture itself eight lamps at the upper left say the number of the last thing that happened, so that the cut finds
	the exact frame (they lie outside the 16:9 that is kept).

	A shot: { name, seconds, hud?, light?, clear?, at?, me?, pets?, heroes?, cam?, acts? }     all places on the plot
	  pets    { { line, form, kg, at = { x, y, z, yaw }, size?, coat? } }        heroes { { set? | first?, at, pose? } }
	  cam     { { t, eye, at, fov, on?, roll?, cut? } }     on = "pet1" | "hero1" | "flyer" | "mama": eye and at are measured from
	          there; cut = true: a new picture begins here
	  acts    { { t, what..., } }: see ACTS below
]]

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Content = ReplicatedStorage.Content
local Sky = require(Content.Sky)
local Systems = ReplicatedStorage.Systems

local Pitch = { Name = "Pitch" }

type Any = any

local ctx: Any
local plot: CFrame
local shot: Any -- what is filmed now
local pets: { Any }, heroes: { Any } = {}, {}
local mama: Any
local began, count, log = 0, 0, {}
local lamps: { Frame } = {}
local gui: ScreenGui
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()

local function now(): number
	return os.clock() - began
end

local function vec(row: Any): Vector3
	return Vector3.new(row[1] or 0, row[2] or 0, row[3] or 0)
end

local function frame(row: Any): CFrame
	return plot * CFrame.new(vec(row)) * CFrame.Angles(0, math.rad(row[4] or 0), 0)
end

-- The clapperboard: a number in eight lamps, nil = away.
local GO, STOP = 165, 90
local function lampsShow(number: number?)
	for bit, lamp in lamps do
		lamp.Visible = number ~= nil
		lamp.BackgroundColor3 = if number and bit32.btest(number, 2 ^ (bit - 1)) then WHITE else BLACK
	end
end

local function mark(name: string)
	count += 1
	if name == "go" or name == "end" then
		lampsShow(if name == "go" then GO else STOP)
		task.delay(0.2, lampsShow, nil)
	end
	table.insert(log, { count, name, math.round(now() * 1000) / 1000 })
	Workspace:SetAttribute("PitchLog", HttpService:JSONEncode(log))
end

-- Into Studio's own log file, where film.py finds it: [PitchFilm] kind shot piece-of-text
local function tell(kind: string, name: string, text: string)
	local many = math.ceil(#text / 800)
	for i = 1, many do
		print(`[PitchFilm] {kind} {name} {i}/{many} ` .. string.sub(text, (i - 1) * 800 + 1, i * 800))
	end
end

-- Every sound the game asks for while a shot runs: { seconds, "play" | "note" | "stop", name, options }. The cut plays them again.
local heard: { any } = {}
local function plain(value: any): any
	if type(value) ~= "table" then
		return if type(value) == "number"
				or type(value) == "string"
				or type(value) == "boolean"
			then value
			else nil
	end
	local out = {}
	for key, one in value do
		if type(key) == "string" and type(one) ~= "table" then
			out[key] = plain(one)
		end
	end
	return out
end
local function listen()
	local sound, band = ctx.Stage.Sound, ctx.Stage.Band
	local Where = require(ctx.Player.PlayerScripts.Core.Stage.Where) :: Any
	for method, kind in { Play = "play", Note = "note", Stop = "stop", Loop = "loop" } do
		local usual = sound[method]
		if usual then
			sound[method] = function(self, name, options, ...)
				if shot then
					local noted = plain(options)
					if type(options) == "table" and options.at then
						local there, studs = pcall(Where.distance, options.at)
						noted.at = if there then math.round(studs) else nil
					end
					table.insert(heard, { math.round(now() * 1000) / 1000, kind, name, noted })
				end
				return usual(self, name, options, ...)
			end
		end
	end
	local bang = band.Bang
	function band.Bang(...)
		if shot then
			mark("BANG")
		end
		return bang(...)
	end
	local answer = Instance.new("BindableFunction")
	answer.Name = "PitchHeard"
	answer.OnInvoke = function()
		return HttpService:JSONEncode(heard)
	end
	answer.Parent = ReplicatedStorage
end

local function board()
	gui = Instance.new("ScreenGui")
	gui.Name = "PitchLamps"
	gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = true, false, 1000000
	for bit = 1, 8 do
		local lamp = Instance.new("Frame")
		lamp.BorderSizePixel = 0
		lamp.BackgroundColor3 = BLACK
		lamp.Position, lamp.Size = UDim2.fromOffset(4 + (bit - 1) * 16, 4), UDim2.fromOffset(16, 16)
		lamp.Parent = gui
		lamps[bit] = lamp
	end
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

-- ─── Heroes ──────────────────────────────────────────────────────────────────────────

local PLAIN = { hair = "hair/spark", top = "top/nova", bottom = "bottom/drift", shoes = "shoes/strider" }
local dressed: { [string]: Any } = {}

-- Everything a set has for clothes, wings and face, in the colours it was drawn in.
local function outfit(set: string): Any
	if dressed[set] then
		return dressed[set]
	end
	local Rows, Slots = require(Systems.HeroStudio.Rows) :: Any, require(Systems.HeroStudio.Slots) :: Any
	local Palettes = require(Systems.HeroWings.Palettes) :: Any
	local colours = Palettes[set]
	assert(colours, "no colours for " .. set)
	local out: Any = {
		colours = colours.colours,
		face = table.clone(colours.face),
		pieces = {},
		body = { shoes = true },
		effects = {},
	}
	for _, slot in Slots.LIST do
		local found
		for _, row in Rows.Slot[slot.id] or {} do
			if row.set == set then
				found = found or row.id
			end
		end
		if slot.kind == "wear" and (found or PLAIN[slot.id]) then
			table.insert(out.pieces, if found then slot.id .. "/" .. found else PLAIN[slot.id])
		elseif found and slot.kind == "face" then
			out.face[slot.id] = found
		elseif found and slot.kind == "fx" then
			out.effects[slot.id] = slot.id .. "/" .. found
		end
	end
	out.code = "pitch/" .. set
	dressed[set] = out
	return out
end

-- The player's own hero wears this set while the film runs: { set } or nil for what the save says.
local mine: string?
local function wardrobe()
	local studio = ctx:Get("HeroStudio")
	local usual = studio.Look
	function studio.Look(self, userId, ...)
		if mine and (userId == nil or userId == ctx.Player.UserId) then
			return outfit(mine)
		end
		return usual(self, userId, ...)
	end
end

local function clothes(row: Any): Any
	if row.set then
		return outfit(row.set)
	end
	local Look = require(Systems.HeroStudio.Look) :: Any
	return Look.dress(Look.first(row.first or 1))
end

local function hero(row: Any): Any
	local Hero = require(ctx.Player.PlayerScripts.Core.Hero) :: Any
	local made =
		Hero.New({ look = clothes(row), own = true, stage = ctx.Stage, parent = Workspace, now = true })
	made:Place(frame(row.at))
	if row.pose then
		made:Pose(row.pose)
	end
	return { body = made, at = frame(row.at) }
end

-- ─── Where things are ────────────────────────────────────────────────────────────────

local function flyer(): Any
	local Flight = ctx:Get("Flight")
	return Flight and Flight._now()
end

local function thing(name: string): Vector3?
	local kind, number = string.match(name, "^(%a+)(%d*)$")
	if kind == "pet" then
		local pet = pets[tonumber(number) :: number]
		return pet and pet.place.Position
	elseif kind == "hero" then
		return heroes[tonumber(number) :: number].at.Position
	elseif kind == "mama" then
		return mama and mama.place.Position
	elseif kind == "flyer" then
		local flight = flyer()
		return flight and flight.flyer.Middle().Position
	end
	return nil
end

-- ─── The camera ──────────────────────────────────────────────────────────────────────

-- One value along the keys of a piece, with a smooth speed at every key.
local function along(keys: { Any }, t: number, pick: (Any) -> Any): Any
	local n = #keys
	if n == 1 or t <= keys[1].t then
		return pick(keys[1])
	elseif t >= keys[n].t then
		return pick(keys[n])
	end
	local i = 1
	while keys[i + 1].t <= t do
		i += 1
	end
	local a, b = keys[i], keys[i + 1]
	local span = b.t - a.t
	local s = (t - a.t) / span
	local pa, pb = pick(a), pick(b)
	local function slope(j: number): Any
		if j == 1 or j == n or keys[j].rest then
			return pa * 0
		end
		return (pick(keys[j + 1]) - pick(keys[j - 1])) * (1 / (keys[j + 1].t - keys[j - 1].t))
	end
	local ma, mb = slope(i), slope(i + 1)
	if a.even and b.even then
		return pa + (pb - pa) * s
	end
	local s2, s3 = s * s, s * s * s
	return pa * (2 * s3 - 3 * s2 + 1)
		+ ma * (span * (s3 - 2 * s2 + s))
		+ pb * (3 * s2 - 2 * s3)
		+ mb * (span * (s3 - s2))
end

local function camera(rows: { Any }): Any
	local pieces: { { Any } } = {}
	for _, row in rows do
		if row.cut or #pieces == 0 then
			table.insert(pieces, {})
		end
		table.insert(pieces[#pieces], row)
	end
	local seen: { [string]: Vector3 } = {}
	return ctx.Stage.Camera:Take({
		name = "Pitch",
		priority = 95,
		blend = 0,
		step = function(dt: number)
			local t = now()
			local keys = pieces[1]
			for _, piece in pieces do
				if piece[1].t <= t then
					keys = piece
				end
			end
			local function base(key: Any): Vector3
				if not key.on then
					return plot.Position
				end
				local at = thing(key.on) or seen[key.on] or plot.Position
				local last = seen[key.on]
				at = if last and (key.soft or 0) > 0 then last:Lerp(at, 1 - math.exp(-dt * key.soft)) else at
				return at
			end
			local places = {}
			for _, key in keys do
				if key.on and not places[key.on] then
					places[key.on] = base(key)
				end
			end
			for name, at in places do
				seen[name] = at
			end
			local function world(name: string): (Any) -> Vector3
				return function(key)
					local off = plot:VectorToWorldSpace(vec(key[name]))
					return (if key.on then places[key.on] else plot.Position) + off
				end
			end
			local eye, at = along(keys, t, world("eye")), along(keys, t, world("at"))
			local lens = along(keys, t, function(key)
				return key.fov or 50
			end)
			local roll = along(keys, t, function(key)
				return key.roll or 0
			end)
			return CFrame.lookAt(eye, at) * CFrame.Angles(0, 0, math.rad(roll)), lens
		end,
	})
end

-- ─── What can happen in a shot ───────────────────────────────────────────────────────

local ACTS: { [string]: (Any) -> () } = {}

local function who(row: Any): Any
	return if row.pet == "mama" then mama else pets[row.pet]
end

-- { t, act = "do", pet, name, opts?, to? }
ACTS["do"] = function(row)
	local opts = table.clone(row.opts or {})
	if row.to then
		opts.to = (plot * CFrame.new(vec(row.to))).Position
	end
	who(row):Do(row.name, opts)
end
function ACTS.own(row)
	who(row):Own(row.name)
end
function ACTS.walk(row)
	who(row):WalkTo((plot * CFrame.new(vec(row.to))).Position, {
		speed = row.speed or "run",
		face = row.face and (plot * CFrame.new(vec(row.face))).Position,
	})
end
function ACTS.place(row)
	who(row):Place(frame(row.at))
end
function ACTS.look(row)
	who(row):LookAt(
		if row.at == "cam"
			then Workspace.CurrentCamera.CFrame.Position
			elseif type(row.at) == "string" then thing(row.at)
			elseif row.at then (plot * CFrame.new(vec(row.at))).Position
			else nil
	)
end
function ACTS.gulp(row)
	for i = 0, (row.n or 1) - 1 do
		task.delay(i * (row.every or 0.25), function()
			who(row):Gulp()
		end)
	end
end
function ACTS.grow(row)
	who(row):Grow(row.kg, row.seconds or 0.4)
end
function ACTS.evolve(row)
	who(row):Evolve(row.form, {
		kg = row.kg,
		show = row.show ~= false,
		seconds = row.seconds,
		onBurst = function()
			mark("burst")
		end,
	})
end
function ACTS.squash(row)
	who(row):Squash(row.much or 0.4)
end
function ACTS.mood(row)
	who(row):Mood(row.name)
end
function ACTS.fly(row)
	ctx.Stage.Fx:Fly({
		from = if type(row.from) == "string"
			then thing(row.from) + Vector3.new(0, row.up or 2, 0)
			else (plot * CFrame.new(vec(row.from))).Position,
		to = if type(row.to) == "string"
			then (who(row):Anchor("mouth"))
			else (plot * CFrame.new(vec(row.to))).Position,
		count = row.count or 40,
		kind = row.kind or "star",
	})
end
function ACTS.burst(row)
	ctx.Stage.Fx:Burst(
		row.name,
		if type(row.at) == "string"
			then thing(row.at) + Vector3.new(0, row.up or 0, 0)
			else (plot * CFrame.new(vec(row.at))).Position,
		{ size = row.size or 1, count = row.count }
	)
end
function ACTS.moment(row)
	ctx.Stage.Moment(
		row.name,
		if type(row.at) == "string"
			then thing(row.at) + Vector3.new(0, row.up or 0, 0)
			else (plot * CFrame.new(vec(row.at))).Position,
		row.opts or {}
	)
end
function ACTS.wear(row)
	heroes[row.hero].body:Look(clothes(row), true)
end
-- Only this one of the heroes is seen: a cut between outfits that are all made already.
function ACTS.swap(row)
	for index, one in heroes do
		one.body:Show(if index == row.hero then 1 else 0)
	end
	if row.pose then
		heroes[row.hero].body:Pose(row.pose)
	end
end
function ACTS.pose(row)
	heroes[row.hero].body:Pose(row.name)
end
function ACTS.face(row)
	heroes[row.hero].body:Face(row.name, row.seconds)
end
function ACTS.stand(row)
	heroes[row.hero].at = frame(row.at)
end
function ACTS.effect(row)
	heroes[row.hero].body:Effect(row.name)
end
function ACTS.awaken(row)
	heroes[row.hero].show =
		heroes[row.hero].body:Awaken(row.name, { film = row.film ~= false, say = row.say })
end
function ACTS.home(row)
	local one = heroes[row.hero]
	if one.show then
		one.show:Home()
	end
end
function ACTS.light(row)
	ctx.Stage.Light:Look(row.name, row.seconds or 0.4)
end
function ACTS.hour(row)
	ctx:Get("Ranch"):_parts().air:Hour(row.name)
end
function ACTS.hud(row)
	ctx.UI.Hud:Only("Pitch", row.ids or {})
end
function ACTS.knock()
	ctx:Get("Eggs"):Knock()
end
function ACTS.mark() end
-- A camera from here on: { t, act = "cam", cam = { keys } }, their times counted from the beginning of the shot
function ACTS.cam(row)
	if shot.take then
		shot.take:Release(0)
	end
	shot.take = camera(row.cam)
end
function ACTS.free(row)
	if shot.take then
		shot.take:Release(row.seconds or 0)
		shot.take = nil
	end
end

-- A real launch with the bodies of the shot: { t, act = "launch", base, jumpers = { { pet, line?, kg, fall } }, crew?, flight?, more? }
function ACTS.launch(row)
	local Rules = require(Systems.Seesaw.Rules) :: Any
	local dealt = ctx.Store:Get("session.Flight.next")
	local jumpers, bodies, falls = {}, {}, {}
	for i, one in row.jumpers do
		jumpers[i] = {
			line = one.line,
			body = if one.line then nil else "pitch",
			fall = one.fall or 1.4,
			kg = one.kg or 0,
		}
		bodies[i] = who(one)
		falls[i] = jumpers[i].fall
	end
	local times = Rules.timetable(falls)
	local handle = ctx:Get("Seesaw"):Launch({
		id = dealt.id,
		seed = dealt.seed,
		by = "jump",
		jumpers = jumpers,
		crew = row.crew or {},
		ruler = row.base,
		last = times.last,
	}, {
		bodies = bodies,
		more = row.more,
		done = function() end,
	})
	if not handle then
		return warn("[Pitch] no launch")
	end
	for i, at in times.landings do
		task.delay(at, mark, "lands " .. i)
	end
	if row.tap then -- a thumb that is exactly on every landing
		task.spawn(function()
			for _, at in times.landings do
				repeat
					RunService.Heartbeat:Wait()
				until handle.Show.over or handle.Show:Time() >= at - 0.008
				handle.Show:Down()
			end
		end)
	end
	task.spawn(function()
		local launch, why = ReplicatedStorage.PitchLaunch:InvokeServer({
			by = "jump",
			id = dealt.id,
			ruler = row.base,
			jumpers = jumpers,
			crew = row.crew,
			flight = row.flight,
		})
		handle:Answer(launch ~= false, if launch then launch else why)
	end)
end

-- ─── A shot from its beginning to its end ────────────────────────────────────────────

local FLIES = { ["toon/flutter"] = true, ["toon/drizzle"] = true }
-- Nothing of the ranch may stand between the camera and what is filmed.
local function clear(rows: { Any }, names: { string }): () -> ()
	local gone = {}
	local ranch = Workspace:FindFirstChild("Ranch")
	for _, part in if ranch then ranch:GetDescendants() else {} do
		if part:IsA("BasePart") then
			local name = string.gsub(part.Parent and part.Parent.Name or "", "%.%d+$", "")
			local hide = FLIES[name] or table.find(names, name) ~= nil or table.find(names, part.Name) ~= nil
			for _, row in rows do
				local away = part.Position - (plot * CFrame.new(vec(row))).Position
				if away.Magnitude < (row[4] or 8) and math.max(part.Size.X, part.Size.Z) < (row[5] or 14) then
					hide = true
				end
			end
			if hide then
				gone[part], part.LocalTransparencyModifier = part.LocalTransparencyModifier, 1
			end
		end
	end
	local lit = {}
	local lamps = ranch and table.find(names, "toon/lantern") and ranch:FindFirstChild("Lamps")
	for _, thing in if lamps then lamps:GetDescendants() else {} do
		if (thing:IsA("Light") or thing:IsA("ParticleEmitter")) and (thing :: Any).Enabled then
			(thing :: Any).Enabled = false
			if thing:IsA("ParticleEmitter") then
				thing:Clear()
			end
			table.insert(lit, thing)
		end
	end
	return function()
		for part, old in gone do
			part.LocalTransparencyModifier = old
		end
		for _, thing in lit do
			thing.Enabled = true
		end
	end
end

local function stand(at: CFrame)
	local character = ctx.Player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if root and humanoid then
		root.Anchored = false
		character:PivotTo(at * CFrame.new(0, humanoid.HipHeight + root.Size.Y / 2, 0))
		root.Anchored = true
	end
end

-- What is of the game but not of the picture: hints, pins, news, the player's own herd. Returns what brings it back.
local ASIDE = { Top = true, Touch = true, BubbleChat = true, Dim = true, Chat = true }
local function aside(keep: { string }): () -> ()
	local off = {}
	for _, one in ctx.Player.PlayerGui:GetChildren() do
		if
			one:IsA("LayerCollector")
			and one.Enabled
			and ASIDE[one.Name]
			and not table.find(keep, one.Name)
		then
			one.Enabled = false
			table.insert(off, one)
		end
	end
	local pins, held = ctx.Player.PlayerGui:FindFirstChild("Bubbles"), nil
	if pins and not table.find(keep, "Bubbles") then -- the game switches them on again by itself
		held = RunService.PreRender:Connect(function()
			for _, one in pins:GetChildren() do
				if one:IsA("LayerCollector") then
					one.Enabled = false
				end
			end
		end)
	end
	-- One that is still on her way back from the last flight cannot be borrowed yet: asked for again until she can.
	local Pets, lent, over = ctx:Get("Pets"), {}, table.find(keep, "herd") ~= nil
	local function lend()
		for _, line in Pets:Lines() do
			local body = if lent[line] then nil else Pets:Borrow(line, "Pitch")
			if body then
				body:Place(plot * CFrame.new(0, -400, 0))
				lent[line] = true
			end
		end
	end
	task.spawn(function()
		while not over do
			lend()
			task.wait(0.2)
		end
	end)
	return function()
		if held then
			held:Disconnect()
		end
		for _, one in off do
			one.Enabled = true
		end
		over = true
		for line in lent do
			Pets:GiveBack(line)
		end
	end
end

-- No menu of Roblox, no name of the player on the gate.
local function tidy()
	pcall(function()
		game:GetService("StarterGui"):SetCore("TopbarEnabled", false)
	end)
	game:GetService("UserInputService").MouseIconEnabled = false
	for _, one in Workspace:GetDescendants() do
		if one:IsA("TextLabel") and (one.Text == ctx.Player.DisplayName or one.Text == ctx.Player.Name) then
			one.Text = "My Ranch"
		end
	end
end

local function play(order: Any)
	tidy()
	shot = order
	count, log, began = 0, {}, os.clock()
	plot = Sky.plot(ctx.Store:Get("session.Ranch.plot") or 1)
	Workspace:SetAttribute("PitchState", "sets up")
	local bring = aside(order.keep or {})
	ctx.UI.Hud:Only("Pitch", order.hud or {})
	local mole = pcall(function()
		local thing_ = ctx:Get("Ranch"):_parts().odd.things.mole
		thing_.goal, thing_.wait = 0, 1e9
	end)
	if not mole then
		print("[Pitch] no mole to put away")
	end
	if order.wear ~= nil then
		mine = order.wear or nil
	end
	if order.looks ~= nil then
		Workspace:SetAttribute("PitchLooks", order.looks or nil)
	end
	if order.me then
		stand(frame(order.me))
	end
	local parts = ctx:Get("Ranch"):_parts()
	pcall(function() -- the hour of the ranch and no weather
		parts.air:Hour(order.hour or "day")
		parts.air:Weather(false)
	end)
	if order.mama ~= nil then -- a place, or false = she is not in the picture
		if parts.mama and not parts.mama.lent then
			parts.mama.State = "sleep" -- she is lent only then
		end
		mama = ctx:Get("Ranch"):BorrowMama("Pitch")
		if mama and order.mama ~= true then
			mama:Stop()
			mama:Place(if order.mama then frame(order.mama) else plot * CFrame.new(0, -600, 0))
		end
	end
	for index, row in order.pets or {} do
		pets[index] = ctx.Critters.New({
			line = row.line,
			form = row.form,
			kg = row.kg,
			size = row.size,
			coat = row.coat,
			own = true,
			still = true,
			detail = "full",
		})
		pets[index]:Place(frame(row.at))
	end
	for index, row in order.heroes or {} do
		heroes[index] = hero(row)
	end
	if order.wear then -- her clothes are made before the shot, not while she flies
		heroes.wear = hero({ set = order.wear, at = { 0, -300, 0 } })
	end
	if order.light then
		ctx.Stage.Light:Look(order.light, 0.2)
	end
	order.take = order.cam and camera(order.cam)
	local till = os.clock() + (order.patience or 25)
	if not ctx.World.Kit:Ready(nil, order.patience or 25) then -- first the whole ranch as it is, then what is hidden of it
		warn("[Pitch] " .. order.name .. ": " .. ctx.World.Kit:Plain() .. " things are still plain")
	end
	local back = clear(order.clear or {}, order.gone or {})
	repeat
		task.wait(0.1)
		local there = true
		for _, pet in pets do
			there = there and pet.mesh and not pet.light
		end
		for _, one in heroes do
			there = there and one.body:Ready()
		end
	until there or os.clock() > till
	for _, warm in order.warm or {} do
		if warm.set then -- the clothes of the shot, made before it
			heroes[1].body:Look(clothes(warm), true)
			task.wait(0.1)
		elseif warm.line then
			ctx.Critters.Preload(warm.line, warm.form)
		end
	end
	if order.heroes and order.warm then
		heroes[1].body:Look(clothes(order.heroes[1]), true)
	end
	if order.only then
		ACTS.swap({ hero = order.only })
	end
	task.wait(order.wait or 0.8)

	lampsShow(0)
	Workspace:SetAttribute("PitchGo", nil)
	Workspace:SetAttribute("PitchState", "waits")
	till = os.clock() + 30
	repeat
		RunService.Heartbeat:Wait()
	until Workspace:GetAttribute("PitchGo") or os.clock() > till
	began = os.clock()
	Workspace:SetAttribute("PitchState", "runs")
	table.clear(heard)
	mark("go")
	local acts = order.acts or {}
	table.sort(acts, function(a, b)
		return a.t < b.t
	end)
	local next_ = 1
	while now() < order.seconds do
		while acts[next_] and acts[next_].t <= now() do
			local row = acts[next_]
			next_ += 1
			mark(row.mark or row.act .. " " .. tostring(row.name or ""))
			local ok, problem = pcall(ACTS[row.act], row)
			if not ok then
				warn("[Pitch] " .. row.act .. ": " .. tostring(problem))
			end
		end
		RunService.Heartbeat:Wait()
	end
	mark("end")
	tell("order", order.name, HttpService:JSONEncode(order))
	tell("log", order.name, HttpService:JSONEncode(log))
	tell("heard", order.name, HttpService:JSONEncode(heard))
	Workspace:SetAttribute("PitchState", "done")
	task.wait(0.6)
	ACTS.free({})
	if back then
		back()
	end
	till = os.clock() + 40
	while flyer() and os.clock() < till do
		task.wait(0.2)
	end
	for _, pet in pets do
		if not pet.gone then
			pet:Destroy()
		end
	end
	for _, one in heroes do
		if one.show then -- her film holds the camera, the dark and the title
			pcall(one.show.Home, one.show)
		end
		one.body:Destroy()
	end
	table.clear(pets)
	table.clear(heroes)
	if mama then
		pcall(function()
			ctx:Get("Ranch"):MamaBack()
		end)
		mama = nil
	end
	ctx.UI.Hud:Only("Pitch", nil)
	bring()
	shot = nil
end

-- ─── The hand that steers ────────────────────────────────────────────────────────────

-- A player who has flown this a hundred times: along the line of stars and rings, never quite exactly.
local function steer()
	local system = script.Parent:FindFirstChild("Flight")
	local Steer, Course = require(system.Steer) :: Any, require(Systems.Flight.Course) :: Any
	local usual = Steer.Step
	function Steer:Step(dt: number, view: Vector2): (number, number)
		local flight = shot and flyer()
		if not flight or not flight.leg then
			return usual(self, dt, view)
		end
		local leg = flight.leg
		local x, y = Course.lineAt(leg.Course, math.min(leg.Now + 0.09, leg.Finish))
		self.X, self.Y = x, y
		return x, y
	end
end

-- "@pets:hoop,geyser" = these shots of Shots.pets, "@pets" = all of them, else JSON of one shot or of a list.
local function asked(order: string): any
	local take, some = string.match(order, "^@(%a+):?(.*)$")
	if not take then
		return HttpService:JSONDecode(order)
	end
	local all = (require(script.Shots) :: any)[take]
	local names, out = if some == "" then nil else string.split(some, ","), {}
	for _, row in all do
		if not names or table.find(names, row.name) then
			table.insert(out, row)
		end
	end
	return out
end

function Pitch.Init(context)
	ctx = context
end

function Pitch.Start()
	if not RunService:IsStudio() then
		return
	end
	ctx.Prefs.Auto(false) -- the recorder takes time from every frame: without this it pushed the game to its lowest level
	ctx.Prefs.Quality(3)
	for _, name in { "MSun", "MShade", "MContrast", "MColour" } do -- build.py: the light can be tried while the place runs
		Workspace:GetAttributeChangedSignal(name):Connect(function()
			ctx.Stage.Light:Quality(ctx.Stage.Light._level)
		end)
	end
	local beat = os.clock()
	ctx:OnStep(function(dt: number)
		local moment = os.clock()
		if moment - beat > 0.06 and Workspace:GetAttribute("PitchState") == "runs" then
			mark("slow " .. math.round((moment - beat) * 1000)) -- a picture that stood still for so many thousandths
		end
		beat = moment
		ctx.Stage.Light._clock = 16 * 60 * (shot and shot.clock or 0.3) -- the sun stands still
		for _, one in heroes do
			if not one.body._gone then
				one.body:Place(one.at)
				one.body:Step(dt)
			end
		end
	end, { name = "Pitch" })
	task.spawn(function()
		board()
		listen()
		wardrobe()
		local Scripts = require(Systems.Flight.Scripts) :: Any
		Scripts.List.opening = require(Systems.Opening.Climb)
		local ok, problem = pcall(steer)
		if not ok then
			warn("[Pitch] no hand: " .. tostring(problem))
		end
		while not Workspace:GetAttribute("PitchRanch") do
			task.wait(0.2)
		end
		task.wait(4)
		Workspace:SetAttribute("PitchState", "ready")
		while true do
			local order = Workspace:GetAttribute("Pitch")
			if type(order) == "string" and order ~= "" then
				Workspace:SetAttribute("Pitch", "")
				local fine, why = pcall(function()
					local orders = asked(order)
					for _, one in if orders[1] then orders else { orders } do
						if one.go ~= false and orders[1] then
							task.delay(0, function()
								repeat
									RunService.Heartbeat:Wait()
								until Workspace:GetAttribute("PitchState") == "waits"
								task.wait(0.3)
								Workspace:SetAttribute("PitchGo", true)
							end)
						end
						play(one)
					end
				end)
				if not fine then
					warn("[Pitch] " .. tostring(why))
				end
				Workspace:SetAttribute("PitchState", "ready")
			end
			task.wait(0.1)
		end
	end)
end

return Pitch
