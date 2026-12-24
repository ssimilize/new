--[[
	Hatch: from the pad into the cradle, three taps, one second of coloured light, and there she is.

		local hatch = Hatch.new(ctx, plot, { opened = fn(shell), egg = fn(shell) -> Egg })
		local tell = hatch:Land(egg, cframe, bullseye)      takes the egg over; tell(shell) when the server has answered,
		                                                    tell(nil) when it never will: then the save has to say it
		hatch:Saved(shell | nil)                            the shell in the save changed. One that no flight brought
		                                                    (after a join) lies in the cradle and wobbles
		hatch:Knock() -> boolean                            one tap from outside, only on an egg that lies there
		hatch:Waiting() -> Vector3?                         the middle of that egg, wherever a whim has taken it
		hatch:Prints()                                      the save changed: which paw prints stand on the nest?
		hatch:Step(dt)   hatch:Destroy()

	A show goes through these states; each has a function of the same name below.
		roll    bounces from the pad into the cradle
		sit     three taps, each deeper and one note higher; without a tap it goes on by itself
		glow    the light in the cracks has the colour of the rarity: one second
		love    she is out. A tap ends it

	It never blocks. Whoever walks away, feeds or jumps gets the short show: no camera, no taps, open in two seconds.
	What Pets does by itself on the cue Hatched: a newborn jumps out, sneezes, falls over and finds the player; a twin runs to her
	sister. This file adds what the shell does meanwhile (ENDINGS), who comes to look (Crew) and the paw print that a twin
	leaves on the nest (Rim).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Laws = require(ReplicatedStorage.Content.Laws)
local Lines = require(ReplicatedStorage.Content.Lines)
local Live = require(ReplicatedStorage.Packages.Live)
local Ranch = require(ReplicatedStorage.Content.Ranch)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Config = require(ReplicatedStorage.Systems.Eggs.Config)
local Home = require(ReplicatedStorage.Systems.Eggs.Home)
local Rules = require(ReplicatedStorage.Systems.Eggs.Rules)

local Born = require(script.Parent.Parent.Born)
local Sight = require(script.Parent.Parent.Sight)
local Crew = require(script.Parent.Crew)
local Egg = require(script.Parent.Egg)
local Rim = require(script.Parent.Rim)
local Runs = require(script.Parent.Runs)
local Toys = require(script.Parent.Toys)
local Whims = require(script.Parent.Whims)

type Any = any

local Hatch = {}
Hatch.__index = Hatch

local ROLL = 1.15
local GLOW = 1
local PATIENT, HURRIED = 2.6, 0.4 -- seconds until it cracks by itself: with the player here, or gone
local HOME = 11 -- after a join nobody has to tap; Pets waits 15 s
local LOST = 20 -- seconds without an answer and without a shell in the save: then there is none
local LONG = { new = 6, twin = 2 }
-- A twin pushes herself off with one paw: when it leaves her, and how long the picture stays there before it runs along; the
-- last print has a show of its own.
local PAW = { from = 0.12, stay = 0.72, last = 1.3, lower = 0.75 }
local GIFT = 0.45 -- seconds into the light: the first prints are in the egg, and the coat they bring runs over it
local STRAY = 3 -- seconds a shell may be in the save before its flight has said so
local AGAIN = 6 -- seconds until the server is told once more that it was opened
local FAR = 34 -- studs: further away nobody is watching
local EYE = CFrame.new(6.6, 4.1, -10.6) -- of the camera, from the cradle
local BEFORE = Vector3.new(-0.7, 1.25, -1.4)
local FILLS = 0.44 -- of the height of the picture: the egg in the second of light
local WAITS = 0.3 -- so much of the way there while it lies and wobbles
-- When she is out the picture goes to her: when, how long it takes, and how far of the way when her shell plays its own part.
local HER = { from = 0.45, takes = 1.1, back = 0.8, roll = 0.55 }
local OH = 0.2 -- seconds after she is out she says her first word
local STEP = 2 ^ (2 / 12)
-- A whim: seconds of quiet before one, and how many of the shells that somebody carries home have one.
local DRESSED = 2.6 -- seconds after she is out: she has sneezed and tumbled, and looks up
local QUIET, WHIMS = { home = 2.4, here = 1.5 }, 0.34

-- A twin has a sister who may come and help from outside.
local HELPED = 0.4
local ENDINGS = { "hat", "roll", "back", "upside", "spin", "plain" }
Hatch.ENDINGS = ENDINGS

function Hatch.new(ctx: Any, plot: CFrame, hooks: Any)
	return setmetatable({
		_ctx = ctx,
		_plot = plot,
		_cradle = plot * CFrame.new(Ranch.CRADLE),
		_hooks = hooks,
		_rng = Rng.new(),
		_last = "",
		_deck = {},
		Toys = Toys.new(ctx, plot),
		Rim = Rim.new(ctx, plot * CFrame.new(Ranch.CRADLE)),
		_fresh = true,
		Now = nil :: Any,
	}, Hatch) :: Any
end

local function smooth(t: number): number
	return t * t * (3 - 2 * t)
end

-- ─── Beginning ──────────────────────────────────────────────────────────────────────

function Hatch:_seat(egg: Any): CFrame
	local at = self._cradle.Position + Vector3.new(0, Home.FLOOR + egg.Studs / 2 - 0.08 * egg.Scale, 0)
	local eye = (self._cradle * EYE).Position
	local way = (eye - at) * Vector3.new(1, 0, 1)
	-- Its face looks at the camera.
	return CFrame.lookAt(at, at - way)
end

function Hatch:_begin(egg: Any, state: string): Any
	local before = self.Now
	if before then
		-- A new egg comes while the last one is still open: that one ends at once.
		self:_finish(before)
	end
	local show: Any = {
		egg = egg,
		state = state,
		time = 0,
		idle = 0,
		level = 0,
		taps = 0,
		seat = self:_seat(egg),
		crew = Crew.new(self._ctx, self._cradle),
		ending = self:_ending(),
	}
	self.Now = show
	Egg.expect(self._ctx, egg.World)
	self.Toys:Clear(self._cradle.Position, 4)
	return show
end

-- Never the same twice in a row.
function Hatch:_ending(): string
	if self.Ending then
		return self.Ending -- a scene or a spec wants to see this one
	end
	local pick
	repeat
		pick = self._rng:Pick(ENDINGS)
	until pick ~= self._last
	self._last = pick
	return pick
end

function Hatch:Land(egg: Any, at: CFrame, bullseye: boolean): (Any) -> ()
	self._landed = true
	local show = self:_begin(egg, "roll")
	show.from = at.Position
	show.bullseye = bullseye
	local way = show.seat.Position - show.from
	local rolls =
		math.max(1, math.floor(Vector3.new(way.X, 0, way.Z).Magnitude / (math.pi * egg.Studs * 0.85) + 0.5))
	show.rolls = rolls
	show.axis = Vector3.new(way.Z, 0, -way.X).Unit
	show.landing = true -- the flight has the camera until the player stands
	return function(shell: Any)
		if shell then
			self:_told(show, shell)
		else
			show.lost = true
			self:_told(show, self._saved)
		end
	end
end

local function key(shell: Any): string
	return shell.line .. shell.twins .. "/" .. shell.size
end

-- A shell in the save and nothing in the cradle: the player left before it was open, or `Open` got lost.
function Hatch:_look(dt: number)
	local shell = self._saved
	if not shell or self._ctx.UI.Hud.Now() == "flight" then
		return
	end
	self._stray += dt
	if key(shell) == self._done then
		if self._stray > AGAIN then
			self._stray = 0
			self._hooks.opened(shell)
		end
	elseif self._stray > (if self._done or self._landed then STRAY else 0.2) then
		self:_wait(self._hooks.egg(shell), shell)
	end
end

function Hatch:_wait(egg: Any, shell: Any)
	local show = self:_begin(egg, "sit")
	show.home = true
	egg:Place(show.seat)
	self:_told(show, shell)
	self:_sat(show)
end

function Hatch:Saved(shell: Any)
	self._saved = shell or nil
	self._fresh = true
	self._stray = 0
	local show = self.Now
	if show and show.lost and shell and not show.shell then
		self:_told(show, shell)
	end
end

function Hatch:_told(show: Any, shell: Any)
	if not shell or show.shell or show.over then
		return
	end
	show.shell = shell
	self._fresh = true
	self._ctx.Critters.Preload(shell.line, 1)
	if shell.coat and show.egg then
		Egg.expect(self._ctx, show.egg.World, shell.coat)
	end
	show.crew:Without(shell.line)
	-- A coat that the prints bring runs over the shell when they jump in (_gift).
	if shell.coat and show.egg and not show.egg.Coat and not shell.gift then
		show.egg:Charge(shell.coat, true)
	end
	if show.state ~= "roll" then
		self:_wobbling(show)
	end
end

-- ─── Paw prints ─────────────────────────────────────────────────────────────────────

-- The save counts the print of a twin as soon as she is drawn; the nest shows it when she has pressed it.
function Hatch:Prints()
	self._fresh = true
end

local function world(nest: number): string
	return Worlds.List[nest].id
end

function Hatch:_prints()
	local show = self.Now
	local shell = show and show.shell or self._saved
	if show and (not shell or show.pressed or show.gave) then
		return -- not said yet who it is, or the nest shows more than the save knows
	end
	self._fresh = nil
	local ctx = self._ctx
	local pets, prints
	Live.Untrack(function()
		pets, prints = Sight.pets(ctx), Sight.prints(ctx)
	end)
	if shell and key(shell) ~= self._done then
		local nest = Rules.nest(shell.line)
		local count = if shell.called or shell.gift
			then Config.PRINTS
			elseif shell.prints then shell.prints - 1
			else Rules.prints(nest, pets, prints) or 0
		self.Rim:Set(world(nest), count)
		return
	end
	-- Nobody waits: the prints that were there last, or those of the nest that is closest to somebody new.
	local best, most = nil, 0
	for nest = #Worlds.List, 1, -1 do
		local count = Rules.prints(nest, pets, prints) or 0
		if count > most or (count == most and count > 0 and world(nest) == self.Rim.World) then
			best, most = nest, count
		end
	end
	local here = self._pressed
	if here and (Rules.prints(here, pets, prints) or 0) > 0 and most < Config.PRINTS then
		best, most = here, Rules.prints(here, pets, prints) :: number
	end
	self.Rim:Set(if best then world(best) else self.Rim.World or world(1), most)
end

-- She pushes herself off the nest, and her paw stays there.
function Hatch:_press(show: Any)
	local shell = show.shell
	if show.pressed or not shell.prints or show.time < PAW.from then
		return
	end
	show.pressed = true
	self._pressed = Rules.nest(shell.line)
	self.Rim:Stamp(world(self._pressed), shell.prints)
end

function Hatch:_help(show: Any)
	local pets = self._ctx:Get("Pets")
	local shell = show.shell
	if not pets or shell.new or show.quick or show.ending == "upside" then
		return
	elseif (self.Ending or "helper") ~= "helper" or (not self.Ending and self._rng:Next() > HELPED) then
		return
	end
	local body = pets:Borrow(shell.line, "eggs")
	if not body then
		return
	elseif body.height > 7 then
		pets:GiveBack(shell.line)
		return
	end
	local r = 3.1 + 0.4 * body.height
	show.helper = body
	show.helps = (self._cradle * CFrame.new(-r * 0.92, 0, -r * 0.35)).Position
	body:WalkTo(show.helps, { speed = "run", face = show.seat.Position })
end

-- One peck against the shell, with every crack.
function Hatch:_peck(show: Any)
	local body = show.helper
	if not body or body.gone then
		return
	end
	local way = (show.seat.Position - show.helps) * Vector3.new(1, 0, 1)
	local close = show.helps + way.Unit * 1.1
	body:Do("jump", { to = close, height = 0.9, seconds = 0.22, face = show.seat.Position }):Then(function()
		if show.egg and not show.over then
			show.egg:Kick(0.6)
			self._ctx.Stage.Fx:Burst("stars", show.egg.Host, { size = 0.4 })
		end
		if not body.gone and show.helper == body then
			body:Do("jump", { to = show.helps, height = 0.7, seconds = 0.26, face = show.seat.Position })
		end
	end)
end

function Hatch:_thank(show: Any)
	if show.helper then
		show.helper = nil
		local pets = self._ctx:Get("Pets")
		if pets then
			pets:GiveBack(show.shell.line)
		end
	end
end

function Hatch:_wobbling(show: Any)
	if show.shell and not show.said then
		show.said = true
		self._ctx.Cue:Publish("Wobbling", show.shell)
		self:_help(show)
	end
end

-- ─── Camera and fingers ─────────────────────────────────────────────────────────────

-- The egg sits in the straw again, whatever it was up to.
function Hatch:_calm(show: Any)
	if show.whim then
		show.whim:Stop()
		show.whim = nil
	end
end

-- A shell that waits has ideas; `Whim` = one of them by name, or false for none: for pictures and specs.
function Hatch:_whims(show: Any, dt: number): boolean
	if show.whim then
		if show.whim:Step(dt) then
			return true
		end
		self:_calm(show)
		show.idle = if show.home then show.idle else 1
		show.rest = show.time
		return false
	end
	if
		show.level > 0
		or show.quick
		or show.bullseye
		or not show.shell
		or show.time - (show.rest or 0) < 0.1
	then
		return false
	end
	local alone = show.home and not show.camera
	if show.whims == nil then
		show.whims = if self.Whim == false
			then 0
			elseif self.Whim or show.home then 3
			elseif self._rng:Next() < WHIMS then 1
			else 0
	end
	if show.whims <= 0 or show.time - (show.rest or 0) < (if alone then QUIET.home else QUIET.here) then
		return false
	end
	show.whims -= 1
	-- Every one has its turn before one comes again.
	if #self._deck == 0 then
		self._deck = table.clone(Whims.LIST)
	end
	local which = self.Whim or table.remove(self._deck, 1 + math.floor(self._rng:Next() * #self._deck))
	show.whim = Whims.new(self._ctx, {
		egg = show.egg,
		seat = show.seat,
		cradle = self._cradle,
		crew = show.crew,
		world = show.egg.World,
		side = if self._rng:Next() < 0.5 then -1 else 1,
	}, which)
	return true
end

function Hatch:_away(): number
	local character = self._ctx.Player.Character
	local root = character and character.PrimaryPart
	return if root then (root.Position - self._cradle.Position).Magnitude else math.huge
end

function Hatch:_film(show: Any)
	if show.camera or show.quick then
		return
	end
	local cradle = self._cradle
	local time = 0
	show.close = math.max(show.close or 0, WAITS)
	-- A small egg is taken nearer than a giant one, so that each of them fills the same part of a small screen.
	local far = (EYE.Position - Vector3.new(0, 2.1, 0)).Magnitude
	local near = show.egg.Studs / (2 * math.tan(math.rad(22)) * FILLS)
	local pull = math.clamp(1 - near / far, 0.15, 0.5)
	show.camera = self._ctx.Stage.Camera:Take({
		name = "Eggs.Hatch",
		priority = 50,
		blend = 0.7,
		step = function(dt)
			time += dt
			-- Closer with every crack, and back again when she is out.
			show.near = (show.near or 0) + (show.close - (show.near or 0)) * math.min(1, dt * 4)
			local look = (cradle * CFrame.new(BEFORE:Lerp(Vector3.new(0, 2.1, 0), show.near))).Position
			if show.stay then
				-- The cloth with the prints stands above the card with her name.
				show.low = math.min(1, (show.low or 0) + dt / 0.3)
				look -= Vector3.new(0, PAW.lower * smooth(show.low), 0)
			end
			local sister = show.sister
			local sisterAt, sisterFar
			if sister and not sister.gone then
				-- A twin runs to her: the picture runs along and is there when they meet.
				if show.time > (show.stay or 0) then
					show.pan = math.min(1, (show.pan or 0) + dt / 1.3)
				end
				show.pan = show.pan or 0
				local tall = sister.height
				sisterAt = sister.place.Position + Vector3.new(0, tall * 0.4, 0)
				sisterFar = 5 + 2.4 * tall
			end
			local eye = (cradle * EYE).Position
			eye = eye:Lerp(look, pull * show.near)
			if sisterAt then
				local share = smooth(show.pan)
				local away = eye - sisterAt
				eye = eye:Lerp(sisterAt + away.Unit * math.min(away.Magnitude, sisterFar), 0.85 * share)
				look = look:Lerp(sisterAt, 0.9 * share)
			end
			eye, look = self:_toHer(show, dt, eye, look)
			eye += Vector3.new(0, 0.15 * math.sin(time * 0.8), 0)
			return CFrame.lookAt(eye, look), 50 - 6 * show.near
		end,
	})
	show.glass = self._ctx.UI.Glass({
		Keys = { "Space", "ButtonA", "ButtonX", "E", "Return" },
		Down = function(finger)
			finger.taken = true
			self:_tap(show)
		end,
		Move = function(finger)
			-- A long pull is a thumb on the way somewhere else.
			if finger.Moved.Magnitude > 46 and finger.Seconds > 0.12 then
				self:_hurry(show)
			end
		end,
	})
end

-- The newborn is who this is all about: the picture finds her, close enough to see her face under the hat, and her feet
-- stay above the card with her name.
function Hatch:_toHer(show: Any, dt: number, eye: Vector3, look: Vector3): (Vector3, Vector3)
	if show.state ~= "love" or not show.shell.new or show.time < HER.from then
		return eye, look
	end
	local body = self:_she(show)
	if body and not body.gone then
		local at = body.place.Position
		-- Jumps and tumbles are hers, not the camera's.
		show.her = if show.her then show.her:Lerp(at, math.min(1, dt * 5)) else at
		show.tall = body.height
	end
	if not show.her then
		return eye, look
	end
	local share = smooth(math.min(1, (show.time - HER.from) / HER.takes)) * ((HER :: Any)[show.ending] or 1)
	local her = show.her + Vector3.new(0, 0.35 * show.tall, 0)
	local away = 2.6 + 2.9 * show.tall
	local close = her + (eye - her).Unit * away
	return eye:Lerp(close, share), look:Lerp(her, share)
end

function Hatch:_letGo(show: Any, seconds: number)
	if show.glass then
		show.glass()
		show.glass = nil
	end
	if show.camera then
		show.camera:Release(seconds)
		show.camera = nil
	end
	if show.aside then
		show.aside = nil
		self._ctx.UI.Hud:Aside("eggs", false)
	end
end

-- The player has something better to do.
function Hatch:_hurry(show: Any)
	if not show.quick then
		show.quick = true
		self:_calm(show)
		self:_letGo(show, 0.5)
	end
end

function Hatch:_watch(show: Any, dt: number)
	if show.quick then
		return
	end
	local ctx = self._ctx
	local character = ctx.Player.Character
	local human = character and character:FindFirstChildOfClass("Humanoid")
	local walks = human and human.MoveDirection.Magnitude > 0.1
	show.walked = if walks then (show.walked or 0) + dt else 0
	local mode = ctx.UI.Hud.Now()
	if show.landing and (mode ~= "flight" or show.time > 2) then
		show.landing = nil
		self:_film(show)
	end
	if show.camera and (show.walked > 0.3 or self:_away() > FAR or mode == "flight" or mode == "off") then
		self:_hurry(show)
	end
end

-- ─── Taps ───────────────────────────────────────────────────────────────────────────

function Hatch:_tap(show: Any)
	if show.over then
		return
	elseif show.state == "love" then
		if show.time > 0.35 then
			self:_finish(show)
		end
	elseif show.state == "glow" then
		show.time = math.max(show.time, GLOW - 0.12)
	elseif show.state == "sit" then
		show.taps += 1
		self:_crack(show)
	else
		-- Still rolling: remembered.
		show.early = (show.early or 0) + 1
	end
end

-- Somebody else taps for the player. Never while it rolls, and never into the light or the show after it.
function Hatch:Knock(): boolean
	local show = self.Now
	if not show or show.over or show.state ~= "sit" then
		return false
	end
	self:_tap(show)
	return true
end

function Hatch:Waiting(): Vector3?
	local show = self.Now
	return if show and not show.over and show.state == "sit" and show.egg then show.egg.Host.Position else nil
end

function Hatch:_crack(show: Any)
	local ctx, egg = self._ctx, show.egg
	show.idle = 0
	self:_calm(show)
	if show.level == 2 and not show.shell then
		-- The server has not said yet who it is. Somebody in there giggles.
		egg:Touch(workspace.CurrentCamera.CFrame.Position)
		show.blink = 0
		return
	end
	show.level += 1
	local level = show.level
	egg:Crack(level)
	egg:Hop(0.35 + 0.15 * level)
	egg:Shake(0.18 * level)
	show.close = level * 0.3
	ctx.Stage.Moment(
		"crack",
		egg.Host,
		{ size = egg.Scale * (0.7 + 0.25 * level), pitch = STEP ^ (level * 2 - 2) }
	)
	ctx.Cue:Publish("Cracked", level)
	show.crew:Startle(level)
	self:_peck(show)
	if level == 2 then
		self:_eye(show, true)
	elseif level == 3 then
		self:_eye(show, false)
		show.state, show.time = "glow", 0
		self:_light(show)
	end
end

function Hatch:_eye(show: Any, on: boolean)
	local egg = show.egg
	local layer = egg._puppet:Set("eye", if on then "toon/egg_eye" else nil, { scale = egg.Scale * 0.9 })
	show.eye = layer
	show.blink = 0
end

-- ─── One second ─────────────────────────────────────────────────────────────────────

function Hatch:_light(show: Any)
	local ctx, egg, shell = self._ctx, show.egg, show.shell
	local Stage = ctx.Stage
	local rarity = Lines.Rarities[shell.rarity]
	egg:Light(rarity.colour)
	egg:Shake(1)
	show.close = 1
	if shell.called or shell.gift then
		-- What the twins left on the nest goes into the egg.
		show.gave = true
		self.Rim:Give(egg)
	end
	Stage.Sound:Play("charge", { at = egg.Host, pitch = 0.9 + 0.12 * shell.rarity })
	Stage.Fx:Burst("ring", egg.Host, { colour = rarity.colour, size = 1.3 * egg.Scale })
	if not show.quick then
		Stage.Fx:Edge(rarity.colour, 0.1 + 0.05 * shell.rarity)
		show.edge = true
	end
	if not show.quick and shell.rarity >= 3 and shell.new then
		show.aside = true
		ctx.UI.Hud:Aside("eggs", true)
	end
	-- Both moments break out on the frame she comes out.
	if shell.rarity == 4 then
		show.moment = Stage.Moment("legendary", egg.Host.Position, { colour = rarity.colour, size = 1.3 })
	end
	if show.ending == "upside" then
		egg:Hop(0.45)
	end
end

-- The first prints are in the egg: the weather they bring runs over the shell.
function Hatch:_gift(show: Any)
	local shell = show.shell
	if shell.gift and show.gave and show.time >= GIFT then
		show.egg:Charge(shell.coat)
	end
end

function Hatch:_opened(shell: Any)
	self._done, self._stray = key(shell), 0
	self._hooks.opened(shell)
end

function Hatch:_open(show: Any)
	local ctx, egg, shell = self._ctx, show.egg, show.shell
	local Stage = ctx.Stage
	local rarity = Lines.Rarities[shell.rarity]
	local at = egg.Host.CFrame
	local middle = at.Position
	show.state, show.time = "love", 0
	show.close = 0
	local scale, world, tint = egg.Scale, egg.World, egg.Tint
	egg:Destroy()
	show.egg = nil

	if show.edge and shell.rarity < 4 then
		Stage.Fx:Edge(rarity.colour, 0)
	end
	show.edge = nil
	if shell.rarity < 3 then
		-- The picture is close: a larger flash would hide the very thing one waited for.
		Stage.Moment("hatch", middle, { size = 0.7 * scale + 0.2, colour = rarity.colour })
	end
	if shell.rarity == 2 then
		Stage.Fx:Burst("sparks", middle, { colour = rarity.colour, size = 1.6 })
		Stage.Fx:Burst("stars", middle, { colour = rarity.colour, size = 1.4 })
	end
	Stage.Fx:Burst("shatter", middle, { size = 1.2 * scale, colour = tint })
	self:_shells(show, at, { world = world, scale = scale, colour = tint })

	self:_thank(show)
	-- First the picture, then the server.
	ctx.Cue:Publish("Hatched", shell)
	self:_opened(shell)
	if not ctx:Get("Pets") then
		self:_alone(show)
	end
	show.crew:Startle(4)
	local pets = ctx:Get("Pets")
	local body = shell.coat and shell.new and not show.quick and self:_she(show)
	if body and not body.gone then
		-- She comes in her own colours; the weather finds her when she looks up.
		body:Coat(nil)
		show.bare = body
	end
	if pets and not shell.new and not show.quick then
		show.sister = pets:Body(shell.line)
	end
	show.long = if show.quick then 2 elseif shell.new then LONG.new else LONG.twin
	if show.sister then
		-- A sister who is far away: a little longer, or nobody would see them meet (Pets lets her run at least this fast).
		local way = ((show.sister.place.Position - self._cradle.Position) * Vector3.new(1, 0, 1)).Magnitude
		show.long = math.clamp(way / math.max(16, way / 2.2) + 0.45, LONG.twin, LONG.twin + 0.6)
	end
	if shell.prints then
		show.stay = if shell.prints == Config.PRINTS then PAW.last else PAW.stay
		if shell.prints == Config.PRINTS then
			show.long += PAW.last - PAW.stay
		end
	end
	if not show.quick or shell.new then
		self:_paint(show)
		if show.born then
			show.born:Show()
		end
	elseif show.born then
		show.born.Landed = nil
		show.born:Destroy()
		show.born = nil
	end
end

-- Her first word. The sneeze, and how happy she is when she sees the player, are said by Critters with her own voice.
function Hatch:_speak(show: Any)
	if show.spoke or show.time < OH then
		return
	end
	show.spoke = true
	local body = self:_she(show)
	self._ctx.Stage.Sound:Voice(show.shell.line, "surprised", {
		kg = Laws.NEWBORN_KG,
		at = if body and not body.gone then body.place.Position else self._cradle.Position,
	})
end

-- Her sticker, painted while nobody looks.
function Hatch:_paint(show: Any)
	local shell = show.shell
	if show.born or show.painted or not shell then
		return
	end
	show.painted = true
	show.born = Born.new(self._ctx, shell)
	if show.born then
		show.born.Landed = function()
			self._hooks.landed(shell)
		end
	end
end

-- Pets is not here: she shows herself for a moment.
function Hatch:_alone(show: Any)
	local body = self._ctx.Critters.New({
		line = show.shell.line,
		kg = Laws.NEWBORN_KG,
		coat = show.shell.coat or nil,
		own = true,
		still = true,
	})
	show.guest = body
	local out = (self._cradle * CFrame.new(-2.5, 0, -5)).Position
	body:Place(CFrame.lookAt(self._cradle.Position + Vector3.new(0, 1, 0), out + Vector3.new(0, 1, 0)))
	body:Do("jump", { to = out, height = 3, seconds = 0.9 }):Then(function()
		if not body.gone then
			body:Do("cheer")
		end
	end)
end

-- ─── How it ends ────────────────────────────────────────────────────────────────────

function Hatch:_shells(show: Any, at: CFrame, look: Any)
	local rng = self._rng
	local function half(which: string, cframe: CFrame, speed: Vector3): Any
		local what = table.clone(look)
		what.half = which
		return self.Toys:Add(what, cframe, speed)
	end
	local side = if rng:Next() < 0.5 then -1 else 1
	local plot = self._plot
	local function way(x: number, y: number, z: number): Vector3
		return plot:VectorToWorldSpace(Vector3.new(x, y, z))
	end
	local ending = show.ending
	if ending == "upside" then
		-- It stood on its head: the cup flies, the lid stays in the straw.
		show.lid = half("top", at * CFrame.Angles(math.pi, 0, 0), way(0, 3, 0))
		show.cup = half("cup", at * CFrame.Angles(math.pi, 0, 0), way(side * 5, 24, 6))
	else
		show.cup = half("cup", at, Vector3.zero)
		show.cup.Still = ending ~= "roll"
		show.lid = half("top", at, way(side * (4 + 4 * rng:Next()), 25, 5 + 3 * rng:Next()))
	end
	if ending == "spin" then
		show.lid._spin = Vector3.new(0, 26 * side, 0)
	end
end

-- The body of the newborn, wherever she is.
function Hatch:_she(show: Any): Any
	if show.guest then
		return show.guest
	end
	local pets = self._ctx:Get("Pets")
	return pets and show.shell.new and pets:Body(show.shell.line)
end

local Endings: { [string]: (Any, Any) -> () } = {}

-- The lid comes down on her head, and she looks out from under it.
function Endings.hat(self: Any, show: Any)
	local lid = show.lid
	if not lid or lid._gone then
		return
	end
	local body = self:_she(show)
	if not body or body.gone then
		return
	end
	if not show.hat and show.time > 1 and show.time < 5 then
		show.hat = true
		lid.Held = true
		show.hatFrom = lid._at
		show.hatAt = show.time
	elseif show.hat and lid.Held then
		local u = (show.time - show.hatAt) / 0.5
		-- Worn as big as her head, a little askew.
		local crown = body:Anchor("head").WorldPosition + Vector3.new(0, 0.32 * body.height, 0)
		if u < 1 then
			local at = show.hatFrom:Lerp(crown, smooth(u)) + Vector3.new(0, 3 * math.sin(u * math.pi), 0)
			lid:Place(CFrame.new(at) * CFrame.Angles(0, u * 9, 0.2 * (1 - u)))
		elseif show.time < show.long - 0.9 then
			if not show.wore then
				show.wore = true
				body:Squash(0.16)
				self._ctx.Stage.Sound:Play("pop", { at = lid.Host, pitch = 1.2 })
			end
			local tilt = 0.18 + 0.06 * math.sin(show.time * 6)
			lid:Place(CFrame.new(crown) * CFrame.Angles(0, 0.4, tilt))
		else
			lid.Held = false
			self._ctx.Stage.Sound:Play("flick", { at = lid.Host })
			lid:Kick(self._plot:VectorToWorldSpace(Vector3.new(-7, 15, 3)))
		end
	end
end

-- The cup tips over and rolls off; somebody has to run after it.
function Endings.roll(self: Any, show: Any)
	local cup = show.cup
	if not cup or cup._gone then
		return
	end
	if not show.rolled and show.time > 0.35 then
		show.rolled = true
		self._ctx.Stage.Sound:Play("roll", { at = cup.Host })
		cup:Kick(self._plot:VectorToWorldSpace(Vector3.new(9, 6, 5)))
	elseif show.rolled and not show.chase and show.time > 0.8 then
		show.chase = true
		show.crew:Chase(cup)
	end
end

-- She sneezes so hard that she lands in the cup again, looks out, and climbs over the edge.
function Endings.back(self: Any, show: Any)
	if not show.shell.new or show.quick or show.flown or show.time < 2 then
		return
	end
	show.flown = true
	local ctx = self._ctx
	local pets = ctx:Get("Pets")
	local body = pets and pets:Borrow(show.shell.line, "eggs")
	if not body then
		return
	end
	show.borrowed = true
	-- High enough that her eyes look over the edge of the cup.
	local cup = show.cup
	local edge = if cup and not cup._gone then 2.2 * cup.Scale else 0
	local inside = self._cradle.Position
		+ Vector3.new(0, Home.FLOOR + math.max(0.25, edge - 0.5 * body.height), 0)
	local out = (self._cradle * CFrame.new(-2.5, 0, -5)).Position
	local eye = (self._cradle * EYE).Position
	ctx.Stage.Sound:Play("sneeze", { at = body:Anchor("head"), pitch = 1.2 })
	ctx.Stage.Fx:Burst("dust", out, { size = 0.6 })
	body:Do("jump", { to = inside, height = 4, seconds = 0.6, face = eye }):Then(function()
		if body.gone or show.over then
			return
		end
		ctx.Stage.Fx:Burst("feathers", inside + Vector3.new(0, 1, 0), { size = 0.7 })
		body:LookAt(eye)
		body:Do("peek", { seconds = 1.1 }):Then(function()
			if body.gone or show.over then
				return
			end
			body:Do("jump", { to = out, height = 3, seconds = 0.7, face = eye }):Then(function()
				if not body.gone and not show.over then
					body:Do("cheer")
					ctx.Stage.Fx:Burst("hearts", body:Anchor("head"), { size = 0.8 })
				end
			end)
		end)
	end)
end

function Endings.upside() end
function Endings.helper() end
function Endings.spin(self: Any, show: Any)
	local lid = show.lid
	if lid and not lid._gone and lid.Still and show.time < 4 then
		-- Once more, like a coin that will not lie down.
		if not show.coin then
			show.coin = true
			self._ctx.Stage.Sound:Play("spin", { at = lid.Host })
		end
		lid._turn = CFrame.Angles(0, 0.35, 0) * lid._turn
		lid:_draw()
	end
end
function Endings.plain() end

function Hatch:_finish(show: Any)
	if show.over then
		return
	end
	show.over = true
	self:_calm(show)
	if show.run then
		show.run:Destroy()
	elseif show.bare and not show.bare.gone then
		show.bare:Coat(show.shell.coat)
	end
	if show.moment then
		show.moment:Skip()
	end
	if show.edge then
		self._ctx.Stage.Fx:Edge(Color3.new(1, 1, 1), 0)
	end
	self:_letGo(show, 0.9)
	if show.lid and show.lid.Held then
		show.lid.Held = false
		self._ctx.Stage.Sound:Play("flick", { at = show.lid.Host })
		show.lid:Kick(Vector3.new(-6, 12, 3))
	end
	if show.borrowed then
		local pets = self._ctx:Get("Pets")
		if pets then
			pets:GiveBack(show.shell.line)
		end
	end
	self:_thank(show)
	show.crew:Home()
	if show.egg then
		show.egg:Destroy()
		show.egg = nil
		if show.shell then
			-- Ended before it was open: she is out all the same.
			self._ctx.Cue:Publish("Hatched", show.shell)
			self:_opened(show.shell)
		end
	end
	if show.born and not show.born.Seen then
		show.born:Destroy()
	elseif show.born then
		show.born:Fly()
	end
	if show.guest then
		local guest = show.guest
		self._ctx.Stage.Fx:Burst("hearts", guest.place.Position + Vector3.new(0, 1, 0), { size = 0.8 })
		guest:Destroy()
	end
	if show.shell then
		self._ctx.Cue:Publish("HatchOver", show.shell)
	end
	if show.shell and show.shell.prints and not show.pressed then
		self._pressed = Rules.nest(show.shell.line)
		self.Rim:Set(world(self._pressed), show.shell.prints)
	end
	self._fresh = true
	if self.Now == show then
		self.Now = nil
	end
end

-- ─── Every frame ────────────────────────────────────────────────────────────────────

local States: { [string]: (Any, Any, number) -> () } = {}

function Hatch:_sat(show: Any)
	show.state, show.time, show.idle = "sit", 0, 0
	show.egg:Place(show.seat)
	show.egg:Squash(-2.5)
	show.crew:Come()
	self:_wobbling(show)
	for _ = 1, math.min(show.early or 0, 2) do
		self:_crack(show)
	end
end

function States.roll(self: Any, show: Any)
	local egg = show.egg
	local u = math.min(1, show.time / ROLL)
	local from, to = show.from, show.seat.Position
	local flat = from:Lerp(to, u)
	-- Three bounces, each lower.
	local floor = self._plot.Y + egg.Studs * 0.5
	local hop, high
	if u < 0.42 then
		hop, high = u / 0.42, 3.4
	elseif u < 0.74 then
		hop, high = (u - 0.42) / 0.32, 2.2
	else
		hop, high = (u - 0.74) / 0.26, 1.3
	end
	local base = if u < 0.42
		then from.Y + (floor - from.Y) * hop
		elseif u < 0.74 then floor
		else floor + (to.Y - floor) * hop
	local bounce = if u < 0.42 then 1 elseif u < 0.74 then 2 else 3
	if bounce ~= show.bounce then
		if show.bounce then
			egg:Squash(-3)
			self._ctx.Stage.Sound:Play(
				"bounce",
				{ at = egg.Host, pitch = 1.2 - 0.1 * egg.Size + 0.1 * bounce }
			)
			self._ctx.Stage.Fx:Burst("dust", flat * Vector3.new(1, 0, 1) + Vector3.new(0, self._plot.Y, 0), {
				size = 0.5 * egg.Scale,
			})
		end
		show.bounce = bounce
	end
	local at = Vector3.new(flat.X, base + high * 4 * hop * (1 - hop), flat.Z)
	-- Rolls the way it flies and stands upright when it is there.
	local left = 1 - (1 - (1 - u) ^ 1.6)
	local turn = -left * show.rolls * 2 * math.pi
	egg:Place(CFrame.new(at) * CFrame.fromAxisAngle(show.axis, turn) * show.seat.Rotation)
	if u >= 1 then
		self._ctx.Stage.Sound:Play("rustle", { at = egg.Host })
		self._ctx.Stage.Fx:Burst("feathers", to, { size = 0.6, count = 0.7 })
		self:_sat(show)
	end
end

function States.sit(self: Any, show: Any, dt: number)
	show.idle += dt
	local egg = show.egg
	if show.home and not show.camera and not show.quick and self:_away() < 15 and show.time > 0.6 then
		self:_film(show)
	end
	if self:_whims(show, dt) and (not show.home or show.idle < HOME) then
		return
	end
	if show.eye then
		-- It looks around, and blinks.
		show.blink += dt
		local blink = show.blink % 1.9
		local s = egg.Scale
		show.eye.offset = CFrame.new(0.1 * s, 0.42 * s, 1.52 * s)
			* CFrame.Angles(-0.12 + 0.05 * math.sin(show.blink * 2.1), 0.28 * math.sin(show.blink * 1.7), 0)
		show.eye.grown = if blink > 1.72 then 0.35 else 1
	end
	local wait = if show.home
			and not show.camera
			and show.level == 0
		then HOME
		elseif show.quick or show.bullseye then HURRIED
		else PATIENT
	if show.idle >= wait and (show.level < 2 or show.shell) then
		self:_crack(show)
	end
	if show.lost and not show.shell then
		if show.time > 1.5 then
			self:_letGo(show, 0.8)
		end
		if show.time > LOST then
			-- There was never an egg on the server.
			self._ctx.Stage.Fx:Burst("smoke", egg.Host.Position, { size = egg.Scale })
			self._ctx.Stage.Sound:Play("poof", { at = egg.Host.Position })
			self:_finish(show)
		end
	end
end

function States.glow(self: Any, show: Any)
	local shell, egg = show.shell, show.egg
	local u = math.min(1, show.time / GLOW)
	if show.ending == "upside" then
		local turn = smooth(math.clamp((u - 0.15) / 0.5, 0, 1)) * math.pi
		egg:Place(show.seat * CFrame.Angles(0, 0, turn))
	end
	if shell.rarity == 3 and not show.moment and show.time >= GLOW - 0.5 then
		show.moment = self._ctx.Stage.Moment("rare", egg.Host.Position, {
			colour = Lines.Rarities[3].colour,
			size = 1.2,
		})
	end
	self:_gift(show)
	if show.time >= GLOW then
		self:_open(show)
	end
end

function States.love(self: Any, show: Any, dt: number)
	if show.aside and show.time > 1.4 then
		show.aside = nil
		self._ctx.UI.Hud:Aside("eggs", false)
	end
	if show.bare and not show.run and show.time >= DRESSED then
		show.run = Runs.new(self._ctx, show.bare, show.shell.coat)
		show.bare = nil
	end
	if show.run and not show.run:Step(dt) then
		show.run = nil
	end
	self:_speak(show)
	self:_press(show)
	Endings[show.ending](self, show)
	if show.time >= show.long then
		self:_finish(show)
	end
end

function Hatch:Step(dt: number)
	self.Toys:Step(dt)
	local show = self.Now
	if dt <= 0 then
		return
	end
	-- The save and its shell come together, but not in one line: looked at once a frame.
	if self._fresh and not self.Rim:Busy() then
		self:_prints()
	end
	self.Rim:Step(dt)
	if not show then
		self:_look(dt)
		return
	end
	show.time += dt
	if show.shell and show.time > 0.25 and (show.state == "roll" or show.state == "sit") then
		self:_paint(show)
	end
	self:_watch(show, dt)
	show.crew:Step(dt)
	States[show.state](self, show, dt)
end

function Hatch:Destroy()
	if self.Now then
		self:_finish(self.Now)
	end
	self.Toys:Destroy()
	self.Rim:Destroy()
end

return Hatch
