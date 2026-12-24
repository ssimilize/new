--[[
	Opening, client: the first minute. It shows nothing of its own but the first picture and a ghost thumb; the rest are the
	real controls, one after the other, each only when it is needed.

		first   Big Mama sleeps; a tap anywhere wakes her (after some seconds she wakes by herself)
		throw   the seesaw's show and the flight; the thumb shows how to steer
		egg     it lies at home; the thumb shows where to knock
		who     the kitten has found the player: "Who are you?", the hero studio's three questions (Visit); once, can be skipped
		feed    only the stars and Feed          jump    and now Jump
		fly     the kitten's own flight          over    everything is there

	After it: Beats, one thing at a time that a pet shows.

	Every step can be begun with: who left in the middle comes back to the right one (Opening:_from). Every step also goes on by
	itself for hands that do nothing. Nothing is explained in words.

	Asks      Seesaw: Launch Expect   Flight: Busy   Pets: FeedFirst Body Jar   Ranch: BorrowMama MamaBack Standing    Eggs: Waiting
	          HeroStudio: New First Ready
	Says      ReplicatedFirst.Ready: the cover of the first seconds may go (boot/first/Cover)
	Hears     Eggs.Hatched, Flight.Began, Flight.Peak, Flight.EggGiven
	Cues      Began Woke Fed Step
	API       Running() Live: Big Mama is needed here       Over() Live: the first minute lies behind this player
]]

local GuiService = game:GetService("GuiService")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Ranch = require(ReplicatedStorage.Content.Ranch)
local Sky = require(ReplicatedStorage.Content.Sky)
local Live = require(ReplicatedStorage.Packages.Live)
local Systems = ReplicatedStorage.Systems
local Course = require(Systems.Flight.Course)
local Scripts = require(Systems.Flight.Scripts)
local Timetable = require(Systems.Seesaw.Rules)

local shared = Systems.Opening
local Climb = require(shared.Climb)
local Config = require(shared.Config)

local Beats = require(script.Beats)
local First = require(script.First)
local Guide = require(script.Guide)
local Look = require(script.Look)
local Shot = require(script.Shot)
local Thumb = require(script.Thumb)
local Visit = require(script.Visit)

local AGAIN, TRIES = 0.55, 16 -- asking for the throw: seconds between two tries, and how many
local LOST = {
	["Connection problem. Try again."] = true,
	TooFast = true,
	NotReady = true,
	Busy = true,
}
local FLIGHT = { "height", "caught", "chain", "word", "result", "seesaw_word" }
local STICK = 5.9 / 320 -- a stud beside the middle, as a share of the screen's height under the thumb

local Opening = { Name = "Opening" }

local ctx: any
local plot: CFrame
local running, over = Live.Value(false), Live.Value(false)
local phase, time = "", 0 -- the step, and seconds in it
local quiet = 0 -- seconds since a finger, key or stick did something
local held: { [any]: boolean } = {}
local thumb: any, look: any, first: any, mama: any, beats: any, shot: any, visit: any
local waits: any -- the kitten, sitting where she was until the player is back from "Who are you?"
local lent = false -- Big Mama is the ranch's
local pressed: any, letGo = nil, 0 -- the button we press for somebody, and when that ends (seconds of the step)
local cracked = false -- we saw the egg open, even if the news from the server got lost
local covered = true -- her fur is over the screen (boot/first), and we say when it may go
local sated = 0 -- seconds for which there was nothing left to feed
local course: any, since = nil, 0 -- the climb that is flown now, and when it began
local go: (string) -> ()

function Opening:Running(): boolean
	return running()
end

function Opening:Over(): boolean
	return over()
end

local function save(): any
	return ctx.Store:Get("profile.Opening") or {}
end

local function only(ids: { string }?, more: { string }?)
	local list = ids and table.clone(ids)
	if list and more then
		table.move(more, 1, #more, #list + 1, list)
	end
	ctx.UI.Hud:Only("Opening", list)
end

local function flying(): boolean
	local Flight = ctx:Get("Flight")
	return ctx.UI.Hud.Current() ~= "ranch"
		or Flight ~= nil and Live.Untrack(function()
			return Flight:Busy()
		end)
end

-- ─── Big Mama ────────────────────────────────────────────────────────────────────────

-- The ranch's own, out of her bed; our own where there is no such ranch. False: she is being built, ask again.
local function wake(): boolean
	local home = ctx:Get("Ranch")
	if home and home.BorrowMama then
		mama = home:BorrowMama("Opening")
		lent = mama ~= nil
		if not lent and time < 1 then
			return false
		end
	end
	if not mama then
		mama = ctx.Critters.New({
			line = Config.LINE,
			form = 4,
			kg = 100000,
			size = First.STUDS,
			own = false,
			detail = "full",
			still = true,
		})
	end
	running(true)
	return true
end

-- She has done her work: up the hill and asleep before the player is back.
local function rest()
	running(false)
	local body = mama
	if not body then
		return
	elseif lent then
		mama = nil
		ctx:Get("Ranch"):MamaBack()
		return
	end
	local hill = (plot * CFrame.new(Ranch.HILL)).Position
	body:WalkTo(hill, { speed = 34 }):Then(function()
		if body.gone then
			return
		end
		body:Face(plot * Ranch.SEESAW)
		body:Do("sleep")
	end)
end

-- The ranch has a Big Mama of its own by now: ours goes.
local function leave()
	local home = ctx:Get("Ranch")
	if mama and not lent and home and home.Mama then
		mama:Destroy()
		mama = nil
	end
end

-- ─── The throw ───────────────────────────────────────────────────────────────────────

local function ask(action: string, payload: any, enough: () -> boolean): (boolean?, any)
	local settled, fine, said = false, nil, nil
	for _ = 1, TRIES do
		task.spawn(function()
			local ok, answer = ctx.Net:Request(action, payload)
			if not settled and (ok or not LOST[answer]) then
				settled, fine, said = true, ok, answer
			end
		end)
		local patience = os.clock() + AGAIN
		repeat
			task.wait(0.03)
			if settled then
				return fine, said
			elseif enough() then
				return nil, nil
			end
		until os.clock() >= patience
	end
	return nil, nil
end

local function throw()
	local Seesaw = ctx:Get("Seesaw")
	local dealt = ctx.Store:Get("session.Flight.next")
	if phase ~= "first" or not Seesaw or type(dealt) ~= "table" then
		return
	end
	local jumpers = { { body = Config.BODY, fall = Config.FALL, kg = 0 } }
	local handle = Seesaw:Launch({
		id = dealt.id,
		seed = dealt.seed,
		by = "opening",
		jumpers = jumpers,
		crew = {},
		ruler = Config.BASE,
		last = Timetable.timetable({ Config.FALL }).last,
	}, {
		bodies = { mama },
		more = {
			base = Config.BASE,
			script = Config.SCRIPT,
			seconds = Config.SECONDS,
			opens = false,
			nest = false, -- one egg comes down by itself, there is nothing to choose
			quiet = Config.QUIET,
		},
		done = function()
			rest()
		end,
	})
	if not handle then
		return
	end
	ctx.Stage.Sound:Play("yawn", { pitch = 0.45 })
	ctx.Cue:Publish("Woke")
	go("throw")
	local ok, answer = ask("Throw", { id = dealt.id }, function()
		return phase ~= "throw"
	end)
	if ok ~= nil then
		handle:Answer(ok, if ok then answer else nil)
	end
end

-- ─── Help ────────────────────────────────────────────────────────────────────────────

local function button(id: string): any
	return ctx.UI.Hud:Find(id)
end

local function release()
	if pressed then
		task.spawn(ctx.UI.Press, pressed, false) -- what it does may wait for the server
		pressed = nil
	end
end

-- Presses a real button for a hand that does nothing, for so many seconds; true while it does.
local function press(id: string, seconds: number): boolean
	local gui = button(id)
	if pressed then
		if time >= letGo then
			release()
			quiet = Config.GHOST
		end
		return true
	elseif gui and (quiet >= Config.HELP or time >= Config.LATE and not next(held)) then
		pressed, letGo = gui, time + seconds
		task.spawn(ctx.UI.Press, gui, true)
		return true
	end
	return false
end

local function show(kind: string, id: string)
	if quiet >= Config.GHOST or pressed then
		thumb:Show(kind, Thumb.control(button(id)))
	else
		thumb:Hide()
	end
end

-- Where a thumb would be now that follows the line: exactly as far as it really has to go.
local function steering(): (any, boolean?)
	local t = os.clock() - since
	if t < 0.6 or t > course.seconds - 1 then
		return nil
	end
	local size = Workspace.CurrentCamera.ViewportSize
	local x, y = Course.lineAt(course, t + 0.12)
	local side = if ctx.Prefs.LeftHanded() then 0.72 else 0.28
	return Vector2.new(size.X * side + x * STICK * size.Y, size.Y * 0.68 - y * STICK * size.Y), true
end

local function steer()
	if course and quiet >= Config.GHOST then
		thumb:Show("drag", steering)
	else
		thumb:Hide()
	end
end

-- ─── The steps ───────────────────────────────────────────────────────────────────────

local enter: { [string]: () -> () } = {}
local during: { [string]: (number) -> () } = {}
local after: { [string]: () -> () } = {}

function enter.first()
	only({ "Opening.Jump" })
	local Seesaw = ctx:Get("Seesaw")
	if Seesaw then
		Seesaw:Expect(First.STUDS)
	end
end

-- She is there: the first picture begins.
local function begin()
	local UI = ctx.UI
	first = First.new(ctx, plot, mama)
	first.glass = UI.Glass({
		Keys = { "Space", "ButtonA", "E", "Return" },
		Down = function()
			if time > 0.5 then
				throw()
			end
		end,
	})
	first.button = UI.Hud:Add({
		id = "Opening.Jump",
		slot = "bottomRight",
		modes = { "ranch" },
		build = function()
			local there = Live.Value(false)
			first.there = there
			return UI.Thumb({
				Name = "Wake",
				Icon = "jump",
				Text = "Jump",
				Visible = there,
				Wants = function()
					return true
				end,
				Do = throw,
			})
		end,
	})
	ctx.Cue:Publish("Began")
end

-- There is something to see. She opens her eyes: awake, or for a blink before the picture in which she sleeps.
local function uncover(how: string)
	if covered then
		covered = false
		ReplicatedFirst:SetAttribute("Ready", how)
	end
end

function during.first(dt: number)
	if save().thrown then
		rest()
		go("egg") -- she has thrown already, only the news came late
		return
	end
	if not first then
		if not mama and not wake() then
			return
		end
		time = 0
		begin()
	end
	-- Behind the cover: until her mesh has come she is a soft egg, and nobody shall see that. The plain one will do,
	-- the fine one follows while she opens her eyes.
	if covered and not mama.mesh and time < Config.BODILY then
		first:Step(0)
		return
	elseif covered then
		time = 0
		uncover("asleep")
		-- The kitten of the first egg is made while she sleeps: when it hatches nothing has to be built.
		ctx.Critters.Preload(Config.LINE, 1)
	end
	first:Step(dt)
	if time >= Config.READY then
		if first.there then
			first.there(true)
		end
		show("tap", "Opening.Jump")
	end
	if time >= Config.SLEEPY and quiet >= Config.GHOST or time >= Config.LATE then
		task.spawn(throw) -- it waits for the server, a frame does not
	end
end

function after.throw()
	if shot then
		shot:Destroy()
		shot = nil
	end
end

function after.first()
	if first then
		first:Release()
		first.glass()
		first.button()
		first = nil
	end
	local Seesaw = ctx:Get("Seesaw")
	if Seesaw then
		Seesaw:Expect(nil)
	end
end

function enter.throw()
	only(FLIGHT)
end

-- Up and down belong to seesaw and flight. When both are done the store says how it went.
function during.throw()
	steer()
	if flying() then
		time = 0
	elseif save().thrown then
		go("egg")
	elseif time > 1.5 then
		go("first") -- it never took off: the line was gone
	end
end

local function opened(): boolean
	return cracked or not ctx.Store:Get("profile.Eggs.shell")
end

local function cradle(): Vector3
	return (plot * CFrame.new(Ranch.CRADLE + Vector3.new(0, 1.8, 0))).Position
end

-- The egg, wherever a whim has taken it; nil while no finger could open it.
local function waiting(): Vector3?
	local Eggs = ctx:Get("Eggs")
	if Eggs and Eggs.Waiting then
		return Eggs:Waiting()
	end
	return cradle()
end

-- The kitten, wherever she tumbles; until she is there the egg.
local function kittenAt(): Vector3
	local Pets = ctx:Get("Pets")
	local body = Pets and Pets:Body(Config.LINE)
	if body and body.placed then
		return body.place.Position + Vector3.new(0, body.height / 2, 0)
	end
	return waiting() or cradle()
end

-- Until her own flight the kitten lives beside the landing flower: this minute is about her, and her spot is at the other end
-- of the ranch. on = false: she has the whole ranch again.
local function beside(on: boolean)
	local Pets = ctx:Get("Pets")
	if not Pets or not Pets.Near then
		return
	end
	Pets:Near(Config.LINE, if on then (plot * CFrame.new(Config.BESIDE)).Position else nil)
end

-- With a kitten at home: who somebody is, if they were never asked, else her meal, or the jump if there is nothing to eat.
local function onward(asked: boolean?): string
	if not asked and Visit.wanted(ctx) then
		return "who"
	end
	return if (ctx.Store:Get("profile.Pets.jar") or 0) >= 1 then "feed" else "jump"
end

function enter.egg()
	only({ "Pets.Stars" })
	beside(true) -- before she is there: she never runs to her own spot first
	look:At(kittenAt)
end

-- The egg is the eggs' business, and it opens by itself. We only show where a finger could go.
function during.egg()
	if not flying() then
		Visit.ready(ctx)
	end
	if not opened() then
		time = 0
		if quiet >= Config.GHOST and not flying() and waiting() then
			thumb:Show("tap", Thumb.world(waiting))
		else
			thumb:Hide()
		end
		return
	end
	thumb:Hide()
	-- She climbs out, sneezes, falls over, finds the player: nothing is asked of anybody meanwhile.
	local Pets = ctx:Get("Pets")
	if time > Config.BORN and Pets and Pets:Body(Config.LINE) or time > 15 then
		go(onward())
	end
end

function enter.who()
	only({ "Pets.Stars" })
	beside(true)
	look:At(kittenAt)
end

-- Who comes back into the middle of it sees the ranch first.
function during.who(dt: number)
	if covered or ReplicatedFirst:GetAttribute("Covered") then
		time = 0
		return
	end
	local Pets = ctx:Get("Pets")
	local body = not waits and Pets and Pets:Body(Config.LINE)
	if body and body.placed then
		waits = Guide.new(ctx, { line = Config.LINE, at = body.place.Position }) -- nil while the eggs have her
	elseif waits then
		waits:Step(dt)
	end
	if not visit and time > 0.4 then
		visit = Visit.new(ctx, function()
			go(onward(true))
		end)
	end
end

function after.who()
	if waits then
		waits:Destroy()
		waits = nil
	end
end

function enter.feed()
	only({ "Pets.Stars", "Pets.Feed" })
	beside(true)
	look:At(kittenAt)
	sated = 0
end

function during.feed(dt: number)
	local Pets = ctx:Get("Pets")
	local hungry = Pets ~= nil
		and Live.Untrack(function()
			return Pets:Jar() > Config.ENOUGH and Pets:FeedFirst()
		end)
	-- Help is for somebody who still has something to pour: from LATE on it would hold an empty jar for good.
	if hungry or pressed then
		press("Pets.Feed", Config.POUR)
	end
	show("hold", "Pets.Feed")
	-- The thumb is up and most of it is eaten: Feed stays where it is, and now there is Jump.
	sated = if hungry or pressed or next(held) then 0 else sated + dt
	if sated > 0.5 then
		ctx.Cue:Publish("Fed")
		go("jump")
	end
end

after.feed = release

function enter.jump()
	only({ "Pets.Stars", "Pets.Feed", "jump" }, FLIGHT)
	beside(true)
	look:At(kittenAt)
end

function during.jump()
	if flying() then
		go("fly")
		return
	end
	press("jump", 0.15)
	show("tap", "jump")
end

after.jump = release

function enter.fly()
	look:At(nil)
	beside(false)
end

function during.fly()
	steer()
	if flying() then
		time = 0
	elseif save().done then
		go("over")
	elseif time > 4 then
		go("jump") -- the launch was refused
	end
end

function enter.over()
	look:At(nil)
	beside(false)
	only(nil)
	leave()
	over(true)
	beats = Beats.new(ctx, plot, thumb)
end

function go(name: string)
	if after[phase] then
		after[phase]()
	end
	thumb:Hide()
	phase, time, quiet = name, 0, 0
	GuiService.SelectedObject = nil -- A means the one button that is there, no frame has to find it first
	if enter[name] then
		enter[name]()
	end
end

-- Where somebody stands who comes in, new or in the middle of it.
function Opening:_from(): string
	local now = save()
	if not now.thrown then
		return "first"
	elseif now.done then
		return "over"
	elseif not opened() then
		return "egg"
	end
	return onward()
end

-- For specs and scenes: the step, and seconds in it.
function Opening:_now(): (string, number)
	return phase, time
end

function Opening:_beats(): any
	return beats
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

-- The ranch stands, or it takes too long to wait for the last flower.
local waited = 0
local function standing(dt: number): boolean
	waited += dt
	local home = ctx:Get("Ranch")
	return not home or home.Standing ~= nil and home:Standing() or waited >= Config.WAIT
end

local function step(dt: number)
	time += dt
	quiet = if next(held) then 0 else quiet + dt
	if during[phase] then
		during[phase](dt)
	end
	if covered and phase ~= "first" and standing(dt) then
		uncover("awake")
	end
	if visit then
		visit:Step(dt, quiet)
		if visit.Over then
			visit = nil
		end
	end
	look:Step(dt)
	if beats and not beats.Done then
		beats:Step(dt)
	end
	thumb:Step(dt)
end

local MOVES = { Thumbstick1 = true, Thumbstick2 = true }

local function listen()
	ctx.Bin:Add(UserInputService.InputBegan:Connect(function(input, processed)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.Focus or kind == Enum.UserInputType.TextInput then
			return
		end
		quiet = 0
		if kind == Enum.UserInputType.MouseButton2 then
			look:Free()
		end
		held[input] = true
		release()
		-- Space and A mean the one button that is there, wherever the pad has its frame.
		local key = input.KeyCode
		if not processed and (key == Enum.KeyCode.Space or key == Enum.KeyCode.ButtonA) then
			local id = if phase == "feed" then "Pets.Feed" elseif phase == "jump" then "jump" else nil
			local gui = id and button(id)
			if gui then
				held[input] = gui
				task.spawn(ctx.UI.Press, gui, true)
			end
		end
	end))
	ctx.Bin:Add(UserInputService.InputEnded:Connect(function(input)
		for one, gui in held do
			if one == input or one.KeyCode == input.KeyCode and one.UserInputType == input.UserInputType then
				held[one] = nil
				if gui ~= true then
					ctx.UI.Press(gui, false)
				end
			end
		end
	end))
	ctx.Bin:Add(UserInputService.InputChanged:Connect(function(input)
		if MOVES[input.KeyCode.Name] and Vector2.new(input.Position.X, input.Position.Y).Magnitude > 0.3 then
			quiet = 0
			if input.KeyCode == Enum.KeyCode.Thumbstick2 then
				look:Free()
			end
		end
	end))
end

local function open()
	plot = Sky.plot(ctx.Store:Get("session.Ranch.plot") or 1)
	Scripts.List[Config.SCRIPT] = Climb
	thumb, look = Thumb.new(ctx), Look.new(ctx)
	listen()
	ctx.Cue:Subscribe("Flight.Began", function(plan)
		course, since = Scripts.climb(plan) or Course.climb(plan), os.clock()
	end)
	ctx.Cue:Subscribe("Eggs.Hatched", function()
		cracked = true
	end)
	ctx.Cue:Subscribe("Flight.Peak", function()
		course = nil
	end)
	-- The rings have fired, one egg floats down, nobody steers: the player sees who flies there, once, from the front.
	ctx.Cue:Subscribe("Flight.EggGiven", function()
		if phase == "throw" and not shot then
			shot = Shot.new(ctx)
		end
	end)
	ctx.Bin:Add(function()
		if first then
			first:Release()
		end
		if shot then
			shot:Destroy()
		end
		if visit then
			visit:Destroy()
		end
		if waits then
			waits:Destroy()
		end
		if beats then
			beats:Destroy()
		end
		if mama and not lent then
			mama:Destroy()
		end
	end)
	go(Opening:_from())
	ctx:OnStep(step, { name = "Opening" })
end

function Opening.Init(context: any)
	ctx = context
end

function Opening.Start()
	ctx.Store:WhenReady(open)
end

return Opening
