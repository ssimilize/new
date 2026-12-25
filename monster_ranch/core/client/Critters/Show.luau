--[[
	Show: the evolution. She stops, shivers, rolls up while light closes around her; the ball lifts, beats faster and
	cracks; it bursts, and there she stands in her next form, chest out.

		Show.start(critter, form, { seconds = 6, kg = nil, onBurst = fn }) -> handle    2 seconds are enough the second time

	Times below are shares of the whole, so a short show has every beat of the long one. A line of the workshop may have
	a story of its own for the way until she bursts (Stories). She never bursts into a body that is not there yet: the
	light waits for it. After PATIENCE seconds her light copy will do (it is there long before the full one, and the full
	one takes its place without a sound); only when nothing at all comes for ENOUGH seconds does she burst without it.
]]

local Ease = require(game:GetService("ReplicatedStorage").Packages.Ease)
local Glow = require(game:GetService("ReplicatedStorage").Packages.Craft.Glow)
local Laws = require(game:GetService("ReplicatedStorage").Content.Laws)
local Handle = require(script.Parent.Handle)
local Rig = require(script.Parent.Rig)
local Stories = require(script.Parent.Stories)
local Wear = require(script.Parent.Wear)

local Show = {}

local v3, cf3 = Vector3.new, CFrame.new
local sin, cos, pi, clamp = math.sin, math.cos, math.pi, math.clamp
local WHITE = Color3.new(1, 1, 1)
local CURL, SHUT, BURST = 0.14, 0.34, 0.74 -- shiver until CURL, light closed at SHUT, open again at BURST
local CRACKS = 9
local PATIENCE, ENOUGH = 2.5, 15

local function smooth(u: number): number
	u = clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

-- Is there something for her to burst into? nil: nothing, false: only the light copy, true: the one she needs.
local function dressed(critter, form: number): boolean?
	if critter.waiting then
		return nil
	end
	local meshes, name = critter.world.meshes, Rig.formOf(critter.line, form)
	local light = critter.level == "light"
	local dress = critter:Clothe(form)
	if light or meshes:Has(name, false, dress) or not Rig.get(name).kit then
		return if meshes:Get(name, light, nil, dress) then true else nil
	end
	local small = meshes:Get(name, true, nil, dress) -- asked for first, so that it comes first
	return if meshes:Get(name, false, nil, dress) then true elseif small then false else nil
end

function Show.start(critter, form: number, options)
	if critter.show then
		Show.stop(critter)
	end
	critter:Stop()
	local seconds = math.max(0.5, options.seconds or 6)
	local story = critter.puppet
		and critter.mesh
		and form > critter.form
		and seconds >= 1.5
		and Stories[critter.line]
	local folder = Instance.new("Folder")
	folder.Name = "Light"
	folder.Parent = critter.model
	local glow = critter.row.glow
	local ball = Wear.piece("ball", Vector3.one * 0.05, glow:Lerp(WHITE, 0.55), Enum.Material.Neon, folder)
	local halo = Wear.piece("ball", Vector3.one * 0.05, glow, Enum.Material.Neon, folder)
	halo.Transparency = 1
	local cracks = {}
	for i = 1, CRACKS do
		-- Evenly over a ball (golden angle), each a jagged pair of slits that opens when its time comes.
		local y = 1 - (i - 0.5) / CRACKS * 2
		local a = i * 2.39996
		local r = math.sqrt(1 - y * y)
		cracks[i] = {
			dir = v3(cos(a) * r, y, sin(a) * r),
			a = Wear.piece("ball", Vector3.one * 0.05, glow, Enum.Material.Neon, folder),
			b = Wear.piece("ball", Vector3.one * 0.05, glow, Enum.Material.Neon, folder),
			ray = Wear.piece("tube", Vector3.one * 0.05, WHITE, Enum.Material.Neon, folder),
			at = i,
		}
		cracks[i].a.Color = Glow.colour(critter.row.colour, true)
		cracks[i].b.Color = Glow.colour(critter.row.colour, true)
		cracks[i].ray.Transparency = 1
	end
	local light = Instance.new("PointLight")
	light.Color = glow
	light.Brightness = 0
	light.Range = clamp(critter.height * 3, 10, 60)
	light.Parent = ball
	local handle
	handle = Handle.new(function()
		Show.stop(critter)
	end)
	critter.show = {
		t = 0,
		seconds = seconds,
		form = form,
		kg = options.kg,
		onBurst = options.onBurst,
		big = options.show,
		folder = folder,
		ball = ball,
		halo = halo,
		cracks = cracks,
		light = light,
		handle = handle,
		from = critter.height,
		beat = 0,
		act = not story and critter:_begin("shiver", { seconds = seconds * CURL }) or nil,
	}
	if story then
		folder.Parent = nil
		critter.show.story = story
		critter.show.tall = critter.override or Laws.bodyStuds(options.kg or critter.kg)
		critter.show.tale = story.start(critter, critter.show)
		critter.world.sparks:Ready(critter.line)
	end
	critter.growing = nil
	-- The next body is fetched while she still shivers, so the light never opens on an egg.
	dressed(critter, form)
	return handle
end

local function hide(critter, hidden: boolean)
	if critter.hidden == hidden then
		return
	end
	critter.hidden = hidden
	critter:_openEyes()
	critter.looks:Hide(hidden)
	critter.wear:Level(critter.level)
end

local function burst(critter, show)
	show.open = true
	if show.kg then
		critter.kg = show.kg
	end
	critter:_drop()
	critter:_wearForm(show.form)
	critter.hitK = nil
	critter.height, critter.heightV = critter:_wanted(), 0
	critter.shrink = 1
	critter:_scale()
	critter.wear:Dress()
	critter.hidden = true
	hide(critter, false)
	if critter.level ~= "off" then
		critter:_fetch()
	end
	for _, act in critter.acts do
		act.stopping, act.w = true, 0
	end
	critter:_begin("proud", { seconds = show.seconds * (1 - BURST) + 0.4 })
	if show.story and critter.puppet then
		critter.puppet.tale = show.story.after(critter)
	end
	critter:Squash(-0.3)
	critter.world:Cue("burst", critter, 1, show.big)
	if show.onBurst then
		task.spawn(show.onBurst, critter)
	end
end

local function finish(critter, cut: boolean)
	local show = critter.show
	critter.show, critter.moment = nil, nil
	show.folder:Destroy()
	show.handle:_finish(cut)
end

function Show.step(critter, dt: number)
	local show = critter.show
	local ready = show.seconds * BURST - 0.65
	if show.t < ready and show.t + dt >= ready and critter.level ~= "off" then
		local waited, there = show.waited or 0, dressed(critter, show.form)
		if waited < ENOUGH and (there == nil or (there == false and waited < PATIENCE)) then
			show.waited = waited + dt
			show.t -= dt
		end
	end
	show.t += dt
	local u = show.t / show.seconds
	if u >= 1 then
		if not show.open then
			burst(critter, show)
		end
		finish(critter, false)
		return
	end
	critter.moved = true
	critter.now = true -- every frame: this is what everybody looks at
	if show.story and not show.open and u < BURST then
		show.story.step(critter, show.tale, u / BURST, dt)
	end
	if u >= CURL and not show.curled and not show.story then
		show.curled = true
		critter:_begin("curl", {})
	end
	-- The stage's own evolution draws everything in for 0.6 seconds and then bangs: exactly when she bursts.
	if show.big and not show.called and show.t >= show.seconds * BURST - 0.6 then
		show.called = true
		critter.world:Cue("evolve", critter, 1, true)
	end
	if u >= BURST and not show.open then
		burst(critter, show)
	end

	if show.story then
		return
	end
	local h = show.from
	local next = critter.height
	local shut = smooth((u - CURL) / (SHUT - CURL))
	if not show.open then
		critter.shrink = 1 - 0.55 * Ease.inOutSine(shut)
		critter:_scale()
		hide(critter, shut > 0.93)
	end
	-- A heartbeat that quickens until it bursts.
	local tension = clamp((u - SHUT) / (BURST - SHUT), 0, 1)
	show.beat += dt * (1.6 + 7 * tension * tension) * (6 / show.seconds) ^ 0.5
	local beat = math.max(0, sin(show.beat * 2 * pi)) ^ 3
	local lift = h * 0.55 * smooth((u - SHUT + 0.06) / 0.2)
	-- The light gathers around her from outside and closes; it does not grow out of her back.
	local radius = h * (0.85 - 0.35 * shut + 0.05 * beat * shut + 0.16 * tension ^ 2)
	local middle = v3(0, h * 0.42 + lift, 0)
	local gone = 0
	if show.open then
		local o = clamp((u - BURST) / 0.09, 0, 1)
		gone = Ease.outQuad(o)
		middle = v3(0, next * 0.5, 0)
		local first = math.max(h * 0.66, critter.rig.size.Magnitude * critter.body.k * 0.52) -- all of her is still inside
		radius = first + (first * 1.6 - first) * Ease.outExpo(o)
	end
	local tremble = 0.03 * h * tension * tension * (if show.open then 0 else 1)
	middle += v3(sin(show.t * 71), sin(show.t * 57 + 1), sin(show.t * 63 + 2)) * tremble
	local wobble = 1 + 0.06 * sin(show.beat * 4)
	show.ball.Size =
		v3(radius * 2 * wobble, radius * 2 / wobble, radius * 2 * wobble):Max(v3(0.05, 0.05, 0.05))
	show.ball.Transparency = if show.open then 0.15 + 0.85 * gone else 1 - 0.98 * smooth(shut * 1.15) ^ 1.5
	show.halo.Size = show.ball.Size * (1.25 + 0.2 * beat)
	show.halo.Transparency = if show.open then 1 else 1 - (0.3 + 0.15 * beat) * shut
	show.light.Brightness = if show.open then 6 * (1 - gone) else shut * (1.5 + 2 * beat + 3 * tension)
	local place = critter.place
	local spin = CFrame.Angles(0, show.t * (0.7 + 2 * tension), 0)
	-- These are moved here and not with the pose: the pose may be of a body that is not there yet.
	show.ball.CFrame = place * cf3(middle)
	show.halo.CFrame = show.ball.CFrame
	for i, crack in show.cracks do
		local open = smooth((tension * 1.25 - i / (CRACKS + 2)) * 6)
		if show.open then
			-- The shell flies apart.
			open = 1
		end
		local away = radius * (if show.open then 1 + 0.5 * gone else 0.97)
		local dir = spin:VectorToWorldSpace(crack.dir)
		local at = CFrame.lookAt(middle + dir * away, middle + dir * (away + 1))
			* CFrame.Angles(0, 0, i * 1.7)
		local long, thin = h * 0.34 * open, h * 0.045 * open * (1 - gone)
		local size = v3(math.max(0.05, thin), math.max(0.05, long), math.max(0.05, thin))
		crack.a.Size, crack.b.Size = size, size
		local hidden = if open < 0.02 then 1 else gone
		crack.a.Transparency, crack.b.Transparency = hidden, hidden
		crack.a.CFrame = place * at * cf3(0, long * 0.32, 0) * CFrame.Angles(0, 0, 0.45)
		crack.b.CFrame = place * at * cf3(0, -long * 0.32, 0) * CFrame.Angles(0, 0, -0.45)
		-- Light shoots out of every crack.
		local ray = open * (0.7 + 0.5 * beat) * (if show.open then 1 + 2 * gone else 1)
		local length = h * 1.5 * ray
		crack.ray.Size =
			v3(math.max(0.05, length), h * 0.05 * open, h * 0.05 * open):Max(v3(0.05, 0.05, 0.05))
		crack.ray.Transparency = if open < 0.02 then 1 else 0.6 + 0.4 * gone
		crack.ray.CFrame = place
			* CFrame.lookAt(middle + dir * (away + length / 2), middle + dir * (away + length))
			* CFrame.Angles(0, pi / 2, 0)
	end
end

-- Cut short: the new form is there at once.
function Show.stop(critter)
	local show = critter.show
	if not show then
		return
	end
	if critter.moment then
		critter.moment:Skip()
		critter.moment = nil
	end
	if not show.open and not critter.gone then
		burst(critter, show)
	end
	if critter.show == show then
		finish(critter, true)
	end
end

return Show
