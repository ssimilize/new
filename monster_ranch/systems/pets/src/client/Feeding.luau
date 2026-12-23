--[[
	Feeding: the show of a meal and of growing up. What is poured is Pour's business; this shows it.

		local feeding = Feeding.new(ctx, model)
			model: herd, jar, pour, pets(), kg(line), read(line), shot(line), changed()      see init.luau
		feeding:Begin(line)          the thumb is down: camera, stars in an arc on every sixteenth, gulps, kilograms
		feeding:End()                the thumb is up
		feeding:Weigh(entry, form)   a pet nobody holds has another weight than form (bowls swapped, news of the server)
		feeding:Step(dt)
		feeding.Line                 who eats or evolves now, or nil

	Growing into a new form ends the pour, plays the show, and goes on pouring when the thumb is still down.
]]

local replicated = game:GetService("ReplicatedStorage")
local Laws = require(replicated.Content.Laws)
local Lines = require(replicated.Content.Lines)
local Live = require(replicated.Packages.Live)
local Text = require(replicated.Packages.Text)

local Shot = require(script.Parent.Shot)

local Feeding = {}
Feeding.__index = Feeding

local ARC = 0.42 -- seconds a star flies
local LONG, SHORT, QUICK = 6, 2, 1.2 -- shows: the first time, again, back into a smaller form
local BURST = 0.74 -- of a show (Critters/Show)
local TURN = math.rad(24) -- the stars come in from the side, not out of the lens
local FULL = 8 -- mouthfuls after which she burps

function Feeding.new(ctx: any, model: any)
	return setmetatable({
		Line = nil :: string?,
		_ctx = ctx,
		_model = model,
		_down = nil :: string?, -- the thumb
		_meal = nil :: any,
		_show = nil :: any,
		_seen = {}, -- [line] = the highest form whose long show has played
		_told = -math.huge,
		_clock = 0,
	}, Feeding)
end

local function smooth(u: number): number
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

-- ─── The camera ──────────────────────────────────────────────────────────────────────

-- From the jar's side, so what flies out of the jar flies past the camera into her mouth.
function Feeding:_side(body: any): Vector3
	local way = self._model.jar.Middle - body.place.Position
	local flat = Vector3.new(way.X, 0, way.Z + 0.01).Unit
	return CFrame.Angles(0, TURN, 0):VectorToWorldSpace(flat)
end

function Feeding:_film(meal: any)
	local body = meal.entry.body
	local open = self._model.shot(meal.line) -- her card hangs beside her: the camera stays where it is
	meal.side = if open then open.side else self:_side(body)
	meal.camera = self._ctx.Stage.Camera:Take({
		name = "Pets.Feeding",
		priority = 10,
		blend = 0.55,
		step = function(dt)
			meal.clock += dt
			local near = 1 - 0.2 * smooth(meal.clock / 3.5)
			local now = self._model.shot(meal.line)
			return Shot.frame(body, meal.side, near, now and now.shift), Shot.FOV
		end,
	})
end

-- ─── The scale on the screen ─────────────────────────────────────────────────────────

local function share(kg: number): number
	local form = Laws.form(kg)
	local from, to = Laws.FORMS[form].kg, Laws.FORMS[form + 1] and Laws.FORMS[form + 1].kg
	if not to then
		return 1
	end
	-- Weight feels like its logarithm: half way is half the feeding.
	from = math.max(from, 14)
	return math.clamp(math.log(kg / from) / math.log(to / from), 0, 1)
end
Feeding.share = share

function Feeding:_scale(line: string)
	local ctx = self._ctx
	local UI = ctx.UI
	if self._gauge then
		self._gauge()
	end
	if self._model.shot(line) then
		return -- it stands on her card
	end
	local function kg(): number
		return self._model.read(line)
	end
	local remove = UI.Hud:Add({
		id = "Pets.Meal",
		slot = "bottom",
		order = 1,
		build = function()
			local form = Live.Map(function()
				return Laws.form(kg())
			end)
			return UI.Make("Frame", {
				Name = "Meal",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(180, 92),
				Children = {
					UI.Text({
						Text = function()
							return Text.weight(kg())
						end,
						Raw = true,
						Style = "huge",
						On = "sky",
						Size = UDim2.new(1, 0, 0, 50),
					}),
					UI.Bar({
						Value = function()
							return share(kg())
						end,
						Tall = 26,
						Kind = "good",
						Position = UDim2.fromOffset(0, 56),
						Size = function()
							return UDim2.new(1, if form() < 4 then -30 else 0, 0, 26)
						end,
					}),
					function()
						local now = form()
						if now >= 4 then
							return nil
						end
						return UI.Portrait({
							Pet = { line = line, form = now + 1 },
							Shadow = true,
							Size = 54,
							AnchorPoint = Vector2.new(1, 0.5),
							Position = UDim2.new(1, 4, 0, 66),
							ZIndex = 4,
						})
					end,
				},
			})
		end,
	})
	self._gauge = function()
		self._gauge = nil
		remove()
	end
end

-- ─── A meal ──────────────────────────────────────────────────────────────────────────

function Feeding:Begin(line: string)
	self._down = line
	if not self._show then
		self:_start(line)
	end
end

function Feeding:End()
	self._down = nil
	local meal = self._meal
	if meal and meal.pouring then
		self:_rest(meal)
	end
end

function Feeding:_start(line: string)
	local model = self._model
	local meal = self._meal
	if meal and meal.line ~= line then
		self:_close()
		meal = nil
	end
	local most = math.min(model.jar:Most(), model.pour:Jar())
	if most < 1 then
		self:_empty(line)
		return
	end
	if not meal then
		local entry = model.herd.Entries[line]
		local had = entry and entry.held
		entry = model.herd:Hold(line, "feed")
		if not entry then
			return
		end
		meal = {
			line = line,
			entry = entry,
			had = had, -- the card had her: she goes back to it
			clock = 0,
			count = 0,
			arrived = 0,
			fresh = 0,
			told = 0,
			quiet = 0,
		}
		self._meal = meal
		self.Line = line
		self:_film(meal)
		self:_scale(line)
		local body = entry.body
		model.herd:Watch(entry, body.place.Position + meal.side * Shot.reach(body.height), 4)
		body:Face(body.place.Position + meal.side * 50)
		body:Do("eat", {
			from = function() -- up, where the stars come from
				local place = workspace.CurrentCamera.CFrame
				return place.Position + place.UpVector * body.height * 1.2
			end,
		})
	end
	meal.pouring = true
	meal.settled = false
	meal.quiet = 0
	meal.sixteenth = nil
	model.pour:Begin(line, most)
	self._ctx.Cue:Publish("PourStarted", line)
end

function Feeding:_rest(meal: any)
	if not meal.pouring then
		return
	end
	meal.pouring = false
	meal.quiet = 0
	self:_tell(meal)
	self._model.pour:End()
	self._ctx.Cue:Publish("PourEnded", meal.line, self._model.kg(meal.line))
end

function Feeding:_tell(meal: any)
	if meal.fresh > 0 then
		self._ctx.Cue:Publish("Poured", meal.line, meal.fresh, self._model.kg(meal.line))
		meal.fresh = 0
	end
	meal.told = 0
end

function Feeding:_close()
	local meal = self._meal
	if not meal then
		return
	end
	self:_rest(meal)
	self._meal = nil
	self.Line = nil
	meal.camera:Release(0.7)
	if self._gauge then
		self._gauge()
	end
	local entry = meal.entry
	if not entry.body.gone then
		entry.body:Stop()
		self._model.herd:Free(meal.line, "feed", meal.had)
	end
end

-- Nothing in it: she looks in herself. The stars are up there, not a word about a lack.
function Feeding:_empty(line: string)
	local ctx = self._ctx
	local jar = self._model.jar
	jar:Shake(1)
	ctx.Stage.Sound:Play("bell", { at = jar.Middle, pitch = 0.8 })
	self._model.herd:Peek(line, jar:Top())
	if self._clock - self._told > 30 then
		self._told = self._clock
		ctx.UI.Toast({ Text = "New stars are waiting in the sky!", Icon = "star" })
	end
end

-- Where they come from: the jar when it is in the picture, else its number on the screen, so one number runs into the
-- other through the air.
function Feeding:_out(h: number): Vector3
	local top = self._model.jar:Top()
	local camera = workspace.CurrentCamera
	local point, seen = camera:WorldToViewportPoint(top)
	if seen and point.Z > 0 then
		return top
	end
	local view = camera.ViewportSize
	local high = math.tan(math.rad(camera.FieldOfView) / 2)
	local deep = h * 0.8 + 1.5
	local label = self._ctx.UI.Hud:Find("Pets.Stars")
	local y = if label then label.AbsolutePosition.Y + label.AbsoluteSize.Y * 0.8 + 58 else 0
	return (camera.CFrame * CFrame.new(-0.12 * high * deep, (1 - 2 * y / view.Y) * high * deep, -deep)).Position
end

function Feeding:_mouthful(meal: any)
	local ctx = self._ctx
	local body = meal.entry.body
	local kg = self._model.kg(meal.line)
	local gain = math.clamp((kg / math.max(body.kg, 1) - 1) * 4, 0, 1)
	local size = math.clamp(body.height * (0.075 + 0.05 * gain), 0.28, 3)
	meal.count += 1
	local note = meal.count
	local h = body.height
	local from = self:_out(h)
	self._model.jar:Throw(
		from,
		function()
			return (body.place * body:Local("mouth")).Position
		end,
		ARC,
		size,
		function()
			if body.gone or body.show or self._meal ~= meal then
				return
			end
			meal.arrived += 1
			body:Gulp(0.7 + 1.1 * gain, note % 4 ~= 1) -- eight a second: the tune is the stars, she swallows on the beat
			body:Grow(math.max(kg, body.kg), 0.3)
			body:Squash(0.02 + 0.03 * gain)
			ctx.Stage.Sound:Note(note)
			if note % 4 == 0 then
				ctx.Stage.Fx:Burst("crumbs", body:Anchor("mouth"), {
					size = math.max(0.3, h / 9),
					count = 2,
					colour = Color3.fromRGB(255, 214, 80),
				})
			end
			if h > 9 and note % 4 == 0 then
				ctx.Critters.Thump(body.place.Position, h / 16)
				ctx.Stage.Camera:Shake(math.clamp(h / 60, 0.08, 0.3))
			end
		end
	)
end

-- A good meal ends with a burp. A giant's goes over the whole meadow.
function Feeding:_burp(meal: any)
	local ctx = self._ctx
	local body = meal.entry.body
	local h = body.height
	meal.burped = true
	body:Stop()
	body:Squash(-0.22)
	body:Do("cheer")
	local deep = math.clamp(1 - 0.22 * math.log(h), 0.3, 0.9)
	ctx.Stage.Sound:Play("gulp", { at = body.place.Position, pitch = deep, volume = 1.4 })
	ctx.Stage.Sound:Play("bubble", { at = body.place.Position, pitch = deep, delay = 0.08 })
	ctx.Stage.Fx:Burst("bubbles", body:Anchor("mouth"), { size = math.max(0.5, h / 5) })
	if h > 12 then
		self._model.herd:Blow(meal.entry, 60)
		ctx.Stage.Camera:Shake(0.3)
	end
end

-- ─── Growing up ──────────────────────────────────────────────────────────────────────

local function nameOf(line: string, form: number): string
	return Lines.ById[line].names[math.min(3, form)]
end

function Feeding:_evolve(entry: any, form: number, done: (() -> ())?)
	local ctx = self._ctx
	local Stage = ctx.Stage
	local line, body = entry.line, entry.body
	local from = body.form
	local pet = self._model.pets()[line]
	local shown = math.max(pet and pet.shown or 1, self._seen[line] or 1)
	local long = form > shown
	self._seen[line] = math.max(shown, form)
	local seconds = if form < from then QUICK elseif long then LONG else SHORT
	local kg = self._model.kg(line)
	local handle = body:Evolve(form, {
		seconds = seconds,
		kg = kg,
		show = done ~= nil and form > from,
		onBurst = function()
			local h = body.height
			if form > from then
				Stage.Fx:Pop(nameOf(line, form), body:Anchor("head"), {
					colour = body.row.glow,
					size = if long then 1.7 else 1.2,
					life = if long then 2.2 else 1.2,
				})
				ctx.Critters.Thump(body.place.Position, 0.4 + h / 14)
				self._model.herd:Blow(entry, 12 + 2.4 * h)
				if form == 4 then
					-- A crown of light, and the ground bends.
					Stage.Fx:Burst("legendary", body:Anchor("head"), { size = h / 5, colour = body.row.glow })
					Stage.Fx:Wave(body.place, { size = h / 4, ground = body.place.Position.Y })
					Stage.Camera:Shake(0.9)
				end
			end
			ctx.Cue:Publish("Evolved", line, from, form, long)
		end,
	})
	return handle, long, seconds
end

-- The meal stops for it, and the camera walks around her.
function Feeding:_grow(meal: any, form: number)
	local ctx = self._ctx
	self:_rest(meal)
	local body = meal.entry.body
	local before = body.height
	local after = Laws.bodyStuds(self._model.kg(meal.line)) * 1.05
	local up = form > body.form
	local handle, long, seconds = self:_evolve(meal.entry, form, function() end)
	if self._gauge and long then
		self._gauge() -- nothing on the screen but her
	end
	self._model.herd:Watch(meal.entry, body.place.Position + meal.side * (after * 1.95 + 3.5), seconds)
	local show: any = { clock = 0 }
	self._show = show
	local Camera = ctx.Stage.Camera
	show.camera = Camera:Take({
		name = "Pets.Evolution",
		priority = 60,
		blend = if long then 0.9 else 0.4,
		step = function(dt)
			show.clock += dt
			local u = show.clock / seconds
			local h = if body.show and not body.show.open
				then before * (1.25 - 0.3 * smooth(u / BURST))
				else math.max(after, body.height)
			show.h = if show.h then show.h + (h - show.h) * math.min(1, dt * 5) else before
			h = show.h
			local side = CFrame.Angles(0, (if long then 0.9 else 0.35) * (smooth(u) - 0.3), 0)
				:VectorToWorldSpace(meal.side)
			local feet = body.place.Position
			local from = feet + side * (h * 2.2 + 3.5) + Vector3.new(0, h * 0.4 + 1, 0)
			-- She stands low in the picture: her name goes above her, under the star counter.
			return Camera.look(from, feet + Vector3.new(0, h * 0.8, 0)), 55
		end,
	})
	if up and long then
		show.glass = ctx.UI.Glass({
			Keys = { "ButtonA", "Space" },
			Down = function()
				if show.clock > 0.5 then -- not the finger that is feeding her
					handle:Stop()
				end
			end,
		})
	end
	handle:Then(function()
		if show.glass then
			show.glass()
		end
		show.camera:Release(0.8)
		if self._show ~= show then
			return
		end
		self._show = nil
		if self._meal == meal then
			meal.quiet = -0.6 -- look at her a moment
			meal.clock = 0
			body:Face(body.place.Position + meal.side * 50)
			if self._down == meal.line then
				self:_scale(meal.line)
				self:_start(meal.line)
			end
		end
	end)
end

function Feeding:Weigh(entry: any, form: number)
	entry.next = math.max(entry.next, self._model.herd:Time() + SHORT + 1)
	self:_evolve(entry, form, nil)
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Feeding:Step(dt: number)
	self._clock += dt
	local meal = self._meal
	if not meal or self._show then
		return
	end
	local model = self._model
	local body = meal.entry.body
	if body.gone then
		self:_close()
		return
	end
	if meal.pouring then
		local stars = model.pour:Hold(dt)
		if stars > 0 then
			model.jar:Poured(stars)
			model.changed()
			meal.fresh += stars
			meal.any = true
			meal.quiet = 0
			local form = Laws.form(model.kg(meal.line))
			if form > body.form then
				self:_tell(meal)
				self:_grow(meal, form)
				return
			end
		else
			meal.quiet += dt
			if meal.quiet > 0.2 then -- the jar is empty, or she can hold no more
				self:_rest(meal)
				return
			end
		end
		meal.told += dt
		if meal.told >= 0.05 then
			self:_tell(meal)
		end
		local now = math.floor(self._ctx.Stage.Beat() * 4)
		if meal.any and now ~= meal.sixteenth then
			meal.sixteenth = now
			meal.any = false
			self:_mouthful(meal)
		end
		return
	end
	meal.quiet += dt
	-- All stars are down: the belly settles, then thanks.
	if meal.quiet > ARC + 0.1 and not meal.settled then
		meal.settled = true
		body:Grow(model.kg(meal.line), 0.5)
		if meal.count >= FULL and not meal.burped then
			self:_burp(meal)
			meal.quiet = -0.5
		end
	end
	if meal.quiet > 0.8 then
		self:_close()
	end
end

return Feeding
