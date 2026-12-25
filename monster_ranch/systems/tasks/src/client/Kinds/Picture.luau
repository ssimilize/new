--[[
	The wrong-size picture, as one sees it: a camera on three legs in a meadow, behind it a board with what it would like: a kitten as
	tall as a house, or a house on a kitten's head. A tap, and one looks through its lens. Two outlines stand on the glass: the still one
	is somebody of this land, who poses there and is changed with a finger, the breathing one is me, and I walk about in the picture.
	Full it turns gold, the camera holds its breath, and clicks. Three times.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Lands = require(ReplicatedStorage.Content.Lands)
local Ease = require(ReplicatedStorage.Packages.Ease)
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.Picture)
local Count = require(script.Parent.Parent.Count)
local Ghost = require(script.Parent.Parent.Ghost)
local Prints = require(script.Parent.Parent.Prints)
local Thing = require(script.Parent.Parent.Thing)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local LENS = 62 -- degrees from top to bottom
local GLASS = 3.6 -- studs before the lens: the outlines stand there
local BOARD = { back = -15, zero = 13, k = 10 } -- studs behind the lens; height of the horizon; studs for each stud on a glass at 1
local HOP = 0.6 -- seconds of the pal to its next place
local FLASH = 0.35
local HAND = 5 -- seconds of a wrong size until the white hand shows it
local HELP = 14 -- seconds until a warm print lies where I should stand
local SLOW = 0.55 -- of a kitten's speed: in front of a lens every step is a large one

local Picture = {}
Picture.__index = Picture

function Picture.new(shelf: any, place: any, state: any)
	local y = shelf.Ground(place.x, place.z)
	local self = setmetatable({
		shelf = shelf,
		place = place,
		frame = CF(place.x, y, place.z) * TURN(0, place.turn or 0, 0),
		y = y,
		time = 0,
		moved = -9,
		clicked = -9,
		blinks = 3,
		wrong = 0,
		alone = 0,
		figures = {},
		lines = {},
	}, Picture) :: any
	local kit = shelf.Kit
	self.camera = kit:Put("toon/task_photo", self.frame * CF(0, 0, -1))
	self.lid = kit:Put("toon/task_photo_lid", self.frame * CF(0, -40, 0))
	local behind = self.frame * CF(0, 0, BOARD.back)
	self.board = behind + V(0, shelf.Ground(behind.X, behind.Z) - behind.Y, 0)
	self.easel = kit:Put("toon/task_photo_board", self.board)
	kit:Expect({ "toon/task_photo_line", "toon/task_photo_gold" })
	self:Show(state)
	return self
end

function Picture:_drop(list: any)
	for key, thing in list do
		self.shelf.Kit:Drop(thing)
		list[key] = nil
	end
end

function Picture:Show(state: any)
	local shelf, now = self.shelf, state.now
	if self.seed ~= state.seed then
		if self.pal then
			self.pal:Destroy()
		end
		self.seed, self.n = state.seed, nil
		self.plan = Plan.make(now.seed)
		local homes = Lands.ById[self.place.land].homes
		local line = homes[(self.plan.line - 1) % #homes + 1]
		self.pal = Thing.new(
			shelf,
			{ line = line, form = 2, size = Big.SIZES[Plan.NATURAL + 1].studs, own = false, still = true },
			1,
			now.key,
			Plan.NATURAL
		)
		self.line, self.key = line, now.key
	end
	local done = state.till ~= false
	if self.n and (now.n > self.n or done and not self.done) then
		self:_click()
	end
	if now.n ~= self.n then
		self.n, self.picture = now.n, self.plan.pictures[now.n]
		self.wrong, self.alone = 0, 0
		if self.pal.cframe then
			self.from, self.moved = self.pal.cframe, self.time
			shelf.Stage.Sound:Play("jump", { at = self.from.Position, pitch = 1.2 })
		end
		if self.count then
			self.count:Set(now.n - 1)
		end
		self:_paint()
	end
	if now.held and not self.held then
		shelf.Stage.Sound:Play("breath", { at = self.frame.Position, pitch = 1.5 })
		shelf.Stage.Buzz("light")
	end
	self.held, self.done = now.held, done
end

-- The board: what the picture is to look like.
function Picture:_paint()
	self:_drop(self.figures)
	for name, part in { me = self.picture.me, pal = self.picture.pal } do
		local low, high = Plan.line(part, Big.SIZES[part.size + 1].studs, 0)
		self.figures[name] = self.shelf.Kit:Put(
			"toon/task_photo_" .. name,
			self.board
				* CF(
					part.side / part.far * BOARD.k,
					BOARD.zero + low * BOARD.k,
					if part.far < 20 then 0.42 else 0.2
				),
			{ scale = high * BOARD.k / 10, shadow = false }
		)
	end
end

function Picture:_spot(part: any): Vector3
	local x, z = Plan.at(self.place, part)
	return V(x, self.shelf.Ground(x, z), z)
end

function Picture:_mine(): boolean
	local this = self.shelf.ctx.Store:Get("session.Tasks.now")
	return this and this.task == self.place.id or false
end

-- ─── Behind the lens ───────────────────────────────────────────────────────────────

function Picture:_open()
	local shelf = self.shelf
	local ctx = shelf.ctx
	self.on, self.wrong, self.alone = true, 0, 0
	self.count = Count.new(ctx, "camera", #self.plan.pictures)
	self.count:Set(self.n - 1)
	self.ghost = self.ghost or Ghost.new(ctx)
	shelf.Mount:Pace("Tasks.Picture", function(size: number): number?
		return if size == 0 then SLOW else nil
	end)
	self.lens = LENS
	self.film = shelf.Stage.Camera:Take({
		name = "Tasks.Picture",
		priority = 18,
		blend = 0.7,
		bodies = false, -- whoever stands before the lens is meant to be there
		step = function(dt)
			self.lens += ((if self.held then LENS - 5 else LENS) - self.lens) * math.min(1, dt * 4)
			return self.frame * CF(0, Plan.EYE, 0) * TURN(0, math.pi, 0), self.lens
		end,
	})
	shelf.Stage.Sound:Play("click", { pitch = 0.8 })
end

function Picture:_close()
	self.on = false
	self.shelf.Mount:Pace("Tasks.Picture", nil)
	if self.film then
		self.film:Release()
		self.film = nil
	end
	if self.count then
		self.count:Destroy()
		self.count = nil
	end
	if self.ghost then
		self.ghost:Hide()
	end
	self:_print(false)
	self:_drop(self.lines)
	self.shown = nil
end

function Picture:_click()
	local stage = self.shelf.Stage
	self.clicked = self.time
	stage.Sound:Play("click", { at = self.frame.Position, pitch = 1.1 })
	stage.Fx:Burst("stars", (self.frame * CF(-0.7, 4, -1)).Position, { size = 0.8 })
	if self.on then
		stage.Light:Push("task_picture", { exposure = 1.6 }, 0.03):Release(FLASH)
		stage.Sound:Voice(self.line, "happy", { at = self.pal.cframe.Position, body = self.picture.pal.size })
		stage.Buzz("medium")
	end
end

-- An outline on the glass: as tall there as somebody of the right size in the right place would be.
function Picture:_outline(name: string, part: any, gold: boolean, breath: number)
	local key = (if gold then "gold" else "line") .. self.n
	if not self.lines[name] or self.shown[name] ~= key then
		if self.lines[name] then
			self.shelf.Kit:Drop(self.lines[name])
			if gold then
				self.shelf.Stage.Sound:Play("plink", { pitch = if name == "me" then 1.2 else 1 })
			end
		end
		local low, high = Plan.line(part, Big.SIZES[part.size + 1].studs, self.y - self:_spot(part).Y)
		self.lines[name] = self.shelf.Kit:Put(
			if gold then "toon/task_photo_gold" else "toon/task_photo_line",
			self.frame,
			{ scale = high * GLASS / 10, shadow = false }
		)
		self.shown[name] = key
		self.lines[name .. "_"] = nil
		self.low = self.low or {}
		self.low[name] = low * GLASS
	end
	self.lines[name]:PivotTo(
		self.frame * CF(-part.side / part.far * GLASS, Plan.EYE + self.low[name] + breath, GLASS)
	)
end

function Picture:_print(want: boolean)
	if want and not self.print then
		self.print = Prints.new(self.shelf, self.picture.me.size)
	elseif not want and self.print then
		self.print:Destroy()
		self.print = nil
	end
end

function Picture:_play(dt: number, size: number)
	local shelf, me, pal = self.shelf, self.picture.me, self.picture.pal
	local at = shelf.Mount:Place().Position
	local fits = self.held ~= false or Plan.fits(self.place, me, at.X, at.Z, shelf.Size())
	self.shown = self.shown or {}
	self:_outline("pal", pal, size == pal.size, 0)
	self:_outline("me", me, fits, if fits then 0 else math.sin(self.time * 4.5) * 0.035)
	self.wrong = if size == pal.size then 0 else self.wrong + dt
	self.alone = if fits or size ~= pal.size then 0 else self.alone + dt
	if self.wrong > HAND then
		self.pal:Show(self.ghost, if size < pal.size then 1 else -1)
	else
		self.ghost:Hide()
	end
	self:_print(self.alone > HELP)
	if self.print then
		self.print:Step(dt, CF(self:_spot(me) + V(0, 0.1, 0)) * self.frame.Rotation * TURN(0, math.pi, 0))
	end
	self.ghost:Step(dt)
end

function Picture:Step(dt: number)
	self.time += dt
	local time, stage = self.time, self.shelf.Stage
	local size = self.shelf.ctx:Get("Big"):Size(self.key, Plan.NATURAL)
	-- the pal looks into the lens
	local spot = self:_spot(self.picture.pal)
	local goal = CFrame.lookAt(spot, V(self.frame.X, spot.Y, self.frame.Z))
	local t = (time - self.moved) / HOP
	if t < 1 then
		goal = self.from:Lerp(goal, Ease.outCubic(t)) + V(0, math.sin(t * math.pi) * 7, 0)
	end
	self.pal:Place(goal, self.pal:Grow(size))

	local mine = self:_mine() and not self.done
	if mine and not self.on then
		self:_open()
	elseif self.on and not mine then
		self:_close()
	end
	if self.on then
		self:_play(dt, size)
	end

	-- She blinks: now and then to herself, shut when she takes one, and she jumps a little.
	local since = time - self.clicked
	self.blinks -= dt
	if self.blinks < 0 then
		self.blinks = 2.5 + (time * 7) % 3
		self.blink = time
	end
	local shut = since < 0.22 or time - (self.blink or -9) < 0.12
	self.lid:PivotTo(self.frame * CF(0, if shut then 0 else -40, -1))
	local hop = if since < 0.5 then math.sin(since / 0.5 * math.pi) * 0.7 else 0
	local held = if self.held then math.sin(time * 40) * 0.012 else math.sin(time * 1.7) * 0.03
	self.camera:PivotTo(self.frame * CF(0, hop, -1) * TURN(0, 0, held))
	if self.done and since > 0.6 and since < 0.6 + dt * 1.5 then
		stage.Fx:Burst("poof", self.board.Position + V(0, 13, 0), { size = 2 })
	end
end

function Picture:Prompt(): string?
	return if self.done or self.shelf.ctx.Store:Get("session.Tasks.now") then nil else "camera"
end

function Picture:Feast(_stars: number)
	local at = self.board.Position + V(0, 16, 0)
	self.shelf.Stage.Moment("bullseye", at)
	self.shelf.Stage.Fx:Burst("confetti", at, { size = 2.4 })
	self.shelf.Stage.Sound:Play("cheer", { at = at })
	self.shelf.Stage.Buzz("medium")
end

function Picture:Destroy()
	if self.on then
		self:_close()
	end
	self:_drop(self.figures)
	self.pal:Destroy()
	for _, name in { "camera", "lid", "easel" } do
		self.shelf.Kit:Drop(self[name])
	end
	if self.ghost then
		self.ghost:Destroy()
	end
end

return Picture
