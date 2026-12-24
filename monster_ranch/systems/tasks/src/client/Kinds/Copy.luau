--[[
	Copy the rocks, as one sees it: three rocks beside each other, as high as a kitten, a horse and a house. Whichever sings hops and opens
	its mouth, high or deep. Then they look at me: the same again with my own body. Each right note rings and its rock nods; a wrong one makes
	them laugh, and they sing it once more.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.Copy)
local Count = require(script.Parent.Parent.Count)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local WHERE = { V(-11, 0, -7), V(-2, 0, -13), V(17, 0, -24) } -- the three of them, in the frame of the place
local HIGH = 10 -- studs of the recipe
local LINE = "pebblet" -- whose voice they have
local IDLE = 9 -- seconds between two growls while nobody plays

local Copy = {}
Copy.__index = Copy

function Copy.new(shelf: any, place: any, _state: any)
	local frame = CF(place.x, shelf.Ground(place.x, place.z), place.z) * TURN(0, place.turn or 0, 0)
	local self = setmetatable({
		shelf = shelf,
		place = place,
		frame = frame,
		time = 0,
		rocks = {},
		idle = 2,
		laughs = -9,
		glad = -9,
	}, Copy) :: any
	self.stage = shelf.Kit:Put("toon/task_stage", frame)
	for n = 1, 3 do
		local spot = frame * WHERE[n]
		local at = CF(spot.X, shelf.Ground(spot.X, spot.Z) - 0.3, spot.Z)
			* TURN(0, math.atan2(place.x - spot.X, place.z - spot.Z), 0)
		local scale = Big.SIZES[n].studs / HIGH
		self.rocks[n] = {
			at = at,
			scale = scale,
			model = shelf.Kit:Put("toon/task_singer", at, { scale = scale }),
			mouth = shelf.Kit:Put("toon/task_singer_mouth", at, { scale = scale }),
			sung = -9,
			nods = -9,
		}
	end
	return self
end

function Copy:Show(_state: any) end

function Copy:_mine(): any
	local this = self.shelf.ctx.Store:Get("session.Tasks.now")
	return if this and this.task == self.place.id then this else nil
end

function Copy:_sing(size: number)
	local rock = self.rocks[size + 1]
	rock.sung = self.time
	local at = (rock.at * CF(0, 3 * rock.scale, 4 * rock.scale)).Position
	self.shelf.Stage.Sound:Voice(LINE, "happy", { at = at, body = size, volume = 1 })
	self.shelf.Stage.Fx:Burst("dust", rock.at.Position, { size = 0.4 + size * 0.7 })
end

function Copy:_play(this: any)
	if not self.count then
		self.count = Count.new(self.shelf.ctx, "music", #Plan.LONG)
		self.heard, self.step, self.round = nil, 0, 1
	end
	if this.round ~= self.round then
		self.round, self.glad = this.round, self.time
		self.shelf.Stage.Sound:Play("great", { at = self.frame.Position })
		self.shelf.Stage.Fx:Burst("stars", self.frame.Position + V(0, 6, 0), { size = 1.6 })
		self.count:Set(this.round - 1)
	end
	if this.mine then
		if this.step > self.step then
			local row = Plan.row(this.seed, this.round, this.top)
			local rock = self.rocks[row[this.step] + 1]
			rock.nods = self.time
			self.shelf.Stage.Sound:Note(this.step, { volume = 0.9 })
			self.shelf.Stage.Buzz("light")
		end
		self.heard = nil
	else
		local n = Plan.note(this.round, this.since, self.shelf.Now())
		if n > 0 and self.heard ~= this.since + n then
			self.heard = this.since + n
			self:_sing(Plan.row(this.seed, this.round, this.top)[n])
		end
	end
	self.step = this.step
	self.turn = this.mine
end

function Copy:Step(dt: number)
	self.time += dt
	local time, this = self.time, self:_mine()
	if this then
		self:_play(this)
	else
		if self.count then
			self.count:Destroy()
			self.count = nil
		end
		self.turn = false
		self.idle -= dt
		if self.idle <= 0 then -- its sign: one of them growls to itself, and pebbles jump
			self.idle = IDLE
			self:_sing(math.floor(time * 7) % 3)
		end
	end
	local laugh, glad = time - self.laughs, time - self.glad
	for n, rock in self.rocks do
		local sung, nods = time - rock.sung, time - rock.nods
		local k = rock.scale
		local open = if sung < 0.5 then math.sin(sung / 0.5 * math.pi) else 0
		local hop, lean, roll = open * 1.6, -open * 0.16, 0
		if nods < 0.4 then
			lean += math.sin(nods / 0.4 * math.pi) * 0.28
		end
		if laugh < 1.1 then
			open = math.max(open, math.abs(math.sin(laugh * 16 + n)))
			roll = math.sin(laugh * 20 + n) * 0.08
		elseif glad < 1.2 then
			hop += math.abs(math.sin(glad * 8 + n * 0.4)) * 1.8
		elseif self.turn then
			lean += 0.09 -- they lean over and listen
		else
			roll = math.sin(time * 1.2 + n) * 0.025
		end
		local at = rock.at * CF(0, hop * k, 0) * TURN(lean, 0, roll)
		rock.model:PivotTo(at)
		-- shut, the mouth lies inside the stone
		rock.mouth:PivotTo(at * CF(0, 2.9 * k, (0.4 + 3.75 * math.min(1, open * 2.5)) * k))
	end
end

function Copy:Prompt(): string?
	return if self.shelf.ctx.Store:Get("session.Tasks.now") then nil else "music"
end

function Copy:Oops(_what: string)
	self.laughs = self.time
	local at = self.rocks[2].at.Position
	self.shelf.Stage.Sound:Play("giggle", { at = at, pitch = 0.7 })
	self.shelf.Stage.Sound:Play("nope", { at = at, volume = 0.6 })
end

function Copy:Feast(_stars: number)
	self.glad = self.time + 0.01
	local at = self.frame.Position + V(0, 10, 0)
	self.shelf.Stage.Moment("bullseye", at)
	self.shelf.Stage.Fx:Burst("confetti", at, { size = 2.6 })
	self.shelf.Stage.Buzz("medium")
end

function Copy:Destroy()
	if self.count then
		self.count:Destroy()
	end
	self.shelf.Kit:Drop(self.stage)
	for _, rock in self.rocks do
		self.shelf.Kit:Drop(rock.model)
		self.shelf.Kit:Drop(rock.mouth)
	end
end

return Copy
