--[[
	Lead: one thumb conducts. Slide up and down: wild or a lullaby. Tap on the beat: everybody hops; eight in a row and the
	stage blooms. Eight bars of it can be recorded.

		local lead = Lead.new(world, show)
		lead:Begin()  lead:End()  lead:Record()
		lead.On, lead.E, lead.Row, lead.Bars     Live: conducting, 0 to 10, good beats in a row, bars still to record or nil
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)
local shared = ReplicatedStorage.Systems.Band
local Config = require(shared.Config)
local Rules = require(shared.Rules)
local Spots = require(shared.Spots)

local SLIDE = 15 -- thumb pixels for one step of energy
local TELL = 0.16
local BLOOM = 8

local Lead = {}
Lead.__index = Lead

function Lead.new(world: any, show: any)
	return setmetatable({
		world = world,
		show = show,
		On = Live.Value(false),
		E = Live.Value(Config.CALM),
		Row = Live.Value(0),
		Bars = Live.Value(nil :: number?),
		energy = Config.CALM, -- E, exactly
		tellAt = 0,
		told = -1,
		hit = nil :: number?,
		tape = nil :: any, -- { from = beat of its first bar, steps }
		stops = {},
	}, Lead)
end

local function peek(value: any): any
	return Live.Untrack(function()
		return value()
	end)
end

function Lead:_put(energy: number)
	self.energy = math.clamp(energy, 0, Config.WILD)
	local whole = math.round(self.energy)
	if peek(self.E) ~= whole then
		self.E(whole)
	end
end

function Lead:_tap()
	local Stage = self.world.ctx.Stage
	local beat = Stage.Beat()
	local quality = Rules.judge(beat)
	self.hit = math.max(self.hit or 0, quality)
	self.show:Hit(quality)
	if quality == 1 then
		-- Beside it: a funny wobble, nothing lost but the row.
		Stage.Sound:Play("squeak", { volume = 0.4 })
		self.Row(0)
		return
	end
	Stage.Band:Hit(if quality == 3 then "crash" else "tom", { gain = 0.5 })
	Stage.Buzz(if quality == 3 then "medium" else "light")
	local row = peek(self.Row) + 1
	self.Row(row)
	if row % BLOOM == 0 then
		self.show:Bloom()
		Stage.Sound:Play("cheer", { volume = 0.5 })
	end
	local tape = self.tape
	if tape then
		local at = math.round(beat) - tape.from + 1
		if at >= 1 and at <= Config.BEATS then
			tape.hits[at] = true
		end
	end
end

function Lead:Begin()
	local world = self.world
	local ctx = world.ctx
	if peek(self.On) then
		return
	end
	task.spawn(function()
		local ok, answer = ctx.Net:Request("Conduct", {})
		if not ok then
			ctx.UI.Toast({ Text = answer or "Connection problem. Try again.", Icon = "music", Kind = "bad" })
			return
		elseif peek(self.On) or ctx.UI.Hud.Current() ~= "ranch" then
			ctx.Net:Request("Conduct", { off = true })
			return
		end
		self:_start()
	end)
end

function Lead:_start()
	local world, ctx = self.world, self.world.ctx
	if ctx.Router:IsOpen("Stage") then
		ctx.Router:Close("Stage")
	end
	local podium = Spots.STAGE * CFrame.new(Spots.PODIUM)
	local character = ctx.Player.Character
	if character then
		character:PivotTo(podium * CFrame.new(0, 3, 0))
	end
	ctx.Stage.Fx:Burst("land", podium.Position, { size = 1 })
	self.told, self.hit = -1, nil
	self:_put(Config.CALM)
	self.Row(0)
	self.On(true)
	ctx.UI.Hud:Only("band_lead", { "band_lead" })
	-- Over the conductor's shoulder; closer and lower the wilder it gets.
	local lens = 58
	local camera = ctx.Stage.Camera:Take({
		name = "Conduct",
		priority = 12,
		blend = 0.8,
		step = function(dt)
			lens += ((60 - 0.7 * self.energy) - lens) * math.min(1, dt * 3)
			local beat = ctx.Stage.Beat()
			local bob = 0.02 * self.energy * math.abs(math.cos(beat * math.pi))
			local from = podium * Vector3.new(-1.5, 16 + bob, 15)
			return CFrame.lookAt(from, Spots.STAGE * Vector3.new(0.6, 6, 0)), lens
		end,
	})
	local start = 0
	local stop = ctx.UI.Glass({
		Down = function()
			start = self.energy
			self:_tap()
		end,
		Move = function(finger)
			if finger.Moved then
				self:_put(start - finger.Moved.Y / SLIDE)
			end
		end,
		Up = function() end,
		Keys = { "Space", "ButtonA" },
	})
	self.stops = {
		stop,
		function()
			camera:Release(0.7)
		end,
	}
	world.changed()
end

function Lead:End(quiet: boolean?)
	if not peek(self.On) then
		return
	end
	self.On(false)
	self.tape = nil
	self.Bars(nil)
	for _, stop in self.stops do
		stop()
	end
	self.stops = {}
	local ctx = self.world.ctx
	ctx.UI.Hud:Only("band_lead", nil)
	if not quiet then
		task.spawn(function()
			ctx.Net:Request("Conduct", { off = true })
		end)
	end
	self.world.changed()
end

function Lead:Record()
	if self.tape or not peek(self.On) then
		return
	end
	local Stage = self.world.ctx.Stage
	self.tape = { from = (math.floor(Stage.Beat() / 4) + 1) * 4, steps = {}, hits = {} }
	self.Bars(Config.BEATS / 4)
	Stage.Sound:Play("ready")
end

function Lead:_tape()
	local tape = self.tape
	local ctx = self.world.ctx
	local at = math.floor(ctx.Stage.Beat()) - tape.from + 1
	if at < 1 then
		return
	elseif at <= Config.BEATS then
		tape.steps[at] = tape.steps[at] or { e = peek(self.E), hit = false }
		local bars = math.ceil((Config.BEATS - at + 1) / 4)
		if peek(self.Bars) ~= bars then
			self.Bars(bars)
		end
		return
	end
	self.tape = nil
	self.Bars(nil)
	local last = Config.CALM
	for index = 1, Config.BEATS do -- a slow frame may have jumped over a beat
		local step = tape.steps[index] or { e = last, hit = false }
		last = step.e
		step.hit = tape.hits[index] == true
		tape.steps[index] = step
	end
	task.spawn(function()
		local ok, answer = ctx.Net:Request("Tape", { way = Rules.pack(tape.steps) })
		if not ok then
			ctx.UI.Toast({ Text = answer or "Connection problem. Try again.", Icon = "music", Kind = "bad" })
		end
	end)
end

function Lead:Step(dt: number)
	if not peek(self.On) then
		return
	end
	if self.tape then
		self:_tape()
	end
	self.tellAt -= dt
	local whole = peek(self.E)
	if self.tellAt <= 0 and (self.hit or whole ~= self.told) then
		self.tellAt, self.told = TELL, whole
		local hit = self.hit
		self.hit = nil
		task.spawn(function()
			self.world.ctx.Net:Request("Lead", { e = whole, hit = hit })
		end)
	end
end

return Lead
