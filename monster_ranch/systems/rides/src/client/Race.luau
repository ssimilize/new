--[[
	Race: the small ones run across a ranch. Everybody near by sees the same race: what happens to whom comes from its seed,
	how fast they get over it from the cheers. Nobody loses: each gets a prize for what she did.

		local races = Race.new(world)
		races:Sync(global.Rides.races)      races:Step(dt)      races:Destroy()
		races.Now     Live: nil | { plot, runners }     a race I can see
		races:Cheer(lane)
]]

local replicated = game:GetService("ReplicatedStorage")
local Live = require(replicated.Packages.Live)
local Sky = require(replicated.Content.Sky)
local shared = replicated.Systems.Rides
local Config = require(shared.Config)
local Rules = require(shared.Rules)
local Spots = require(shared.Spots)

local Race = {}
Race.__index = Race

local NEAR = 130
local AHEAD = 0.5 -- seconds her goal runs in front of her

function Race.new(world: any)
	return setmetatable({ world = world, data = {}, run = nil :: any, Now = Live.Value(nil :: any) }, Race)
end

function Race:Sync(races: { [string]: any })
	self.data = races
	local run = self.run
	local now = run and races[run.key]
	if run and (not now or now.id ~= run.id) then
		self:_clear()
	elseif run then
		run.cheers = now.cheers
	end
end

function Race:_flag(at: Vector3, turn: number)
	local run = self.run
	table.insert(
		run.things,
		self.world.ctx.World.Kit:Put(
			"toon/ride_flag",
			run.plot * CFrame.new(at) * CFrame.Angles(0, turn, 0),
			{ parent = self.world.folder, shadow = false }
		)
	)
end

function Race:_begin(slot: number, data: any)
	local ctx = self.world.ctx
	local count = #data.runners
	local run: any = {
		key = "p" .. slot,
		slot = slot,
		id = data.id,
		at = data.at,
		plot = Sky.plot(slot),
		mine = data.user == ctx.Player.UserId,
		lanes = Rules.race(data.seed, count),
		cheers = data.cheers,
		runners = {},
		things = {},
		tags = {},
		count = nil :: number?,
		home = 0,
	}
	self.run = run
	local wide = (count + 1) / 2 * Spots.LANE
	local middle = (count + 1) / 2 - 3
	for _, side in { -1, 1 } do
		self:_flag(
			Spots.FINISH + Vector3.new(0, 0, middle * Spots.LANE + side * wide),
			if side == 1 then 0.4 else -0.4
		)
	end
	local Pets = ctx:Get("Pets")
	for lane, row in data.runners do
		local body = run.mine and Pets and Pets:Borrow(row.line, "Race")
		local lent = body and true or false
		local start = run.plot * CFrame.new(Spots.runner(lane, 0)) * CFrame.Angles(0, -math.pi / 2, 0)
		if not body then
			body =
				ctx.Critters.New({ line = row.line, kg = row.kg, quiet = true, parent = self.world.folder })
			body:Place(start)
		else
			body:WalkTo(start.Position, { speed = 40, face = (run.plot * CFrame.new(Spots.FINISH)).Position })
		end
		body:Resize(math.clamp(body.height, 2.4, 3.5), 0.4)
		run.runners[lane] = { body = body, line = row.line, lent = lent, shown = 0, steer = 0, mine = 0 }
	end
	self.Now({ plot = slot, runners = data.runners })
end

function Race:_tag(at: any, text: any, icon: string?, up: number, wide: number)
	local ctx = self.world.ctx
	local UI = ctx.UI
	return UI.Mount(self.world.folder, function()
		return UI.Bubble({
			At = at,
			Up = up,
			Kind = "paper",
			Size = Vector2.new(wide, if icon then 36 else 52),
			Far = NEAR,
			Children = {
				icon and UI.Icon(icon, { Size = 24, Position = UDim2.fromOffset(5, 4) }),
				UI.Text({
					Text = text,
					Raw = #text < 2,
					Style = if #text < 2 then "title" else "small",
					On = "paper",
					Position = UDim2.fromOffset(if icon then 30 else 4, 2),
					Size = UDim2.new(1, if icon then -36 else -8, 1, -8),
				}),
			},
		})
	end)
end

function Race:_clear()
	local run, ctx = self.run, self.world.ctx
	if not run then
		return
	end
	self.run = nil
	self.Now(nil)
	for _, stop in run.tags do
		stop()
	end
	if run.number then
		run.number()
	end
	for _, thing in run.things do
		ctx.World.Kit:Drop(thing)
	end
	local Pets = ctx:Get("Pets")
	for _, runner in run.runners do
		if runner.lent then
			Pets:GiveBack(runner.line)
		else
			runner.body:Destroy()
		end
	end
end

function Race:Cheer(lane: number)
	local run = self.run
	local runner = run and run.runners[lane]
	if not runner or runner.body.gone then
		return
	end
	local ctx, body = self.world.ctx, runner.body
	runner.mine += 1
	body:Squash(0.12)
	ctx.Stage.Fx:Burst("hearts", body:Anchor("head"), { size = 0.7, count = 2 })
	ctx.Stage.Sound:Play("squeak", { pitch = 0.9 + 0.06 * runner.mine })
	ctx.Stage.Buzz("light")
	if runner.mine <= Config.CHEERS then
		task.spawn(function()
			ctx.Net:Request("Cheer", { plot = run.slot, lane = lane })
		end)
	end
end

-- "3", "2", "1" over the start.
function Race:_count(run: any, t: number)
	local number = if t < 0 then math.clamp(math.ceil(-t), 1, 3) else nil
	if number == run.count then
		return
	end
	run.count = number
	if run.number then
		run.number()
		run.number = nil
	end
	local Sound = self.world.ctx.Stage.Sound
	local at = run.plot * (Spots.START + Vector3.new(0, 6.5, 0))
	if number then
		run.number = self:_tag(at, tostring(number), nil, 0, 56)
		Sound:Play("tick", { pitch = 1 + 0.12 * (3 - number) })
	else
		Sound:Play("whoosh", { at = at })
		Sound:Play("cheer", { at = at, volume = 0.6 })
		for _, runner in run.runners do
			self.world.ctx.Stage.Fx:Burst("dust", runner.body.place.Position, { size = 0.8 })
		end
	end
end

function Race:_run(run: any, runner: any, lane: number, t: number, dt: number)
	local ctx, body = self.world.ctx, runner.body
	local cheers = math.max(run.cheers[lane] or 0, math.min(runner.mine, Config.CHEERS))
	local share, kind = Rules.at(run.lanes[lane], t, cheers)
	runner.shown += math.clamp(share - runner.shown, -0.3 * dt, 0.55 * dt)
	local at = run.plot * Spots.runner(lane, runner.shown)
	if share >= 1 and runner.shown > 0.999 then
		if not runner.done then
			runner.done = true
			run.home += 1
			body:Do("cheer", { seconds = 2 })
			ctx.Stage.Fx:Burst(
				if run.home == 1 then "confetti" else "stars",
				at + Vector3.new(0, 3, 0),
				{ size = 1 }
			)
			ctx.Stage.Sound:Play(if run.home == 1 then "fanfare" else "good", { at = at, volume = 0.8 })
		end
		return
	end
	if kind ~= runner.kind then
		runner.kind = kind
		runner.steer = 0
		local act = kind and Config.STOPS[kind].act
		if act then
			body:Do(act, { seconds = if kind == "roll" then 0.8 else nil })
			if kind == "nap" then
				ctx.Stage.Fx:Burst("zzz", body:Anchor("head"), { size = 0.8 })
			elseif kind == "sniff" then
				ctx.Stage.Sound:Play("sniff", { at = at })
			end
		elseif body:Doing() then
			body:Stop()
		end
	end
	if kind and Config.STOPS[kind].act then
		if Config.STOPS[kind].move > 0 then
			body:Place(CFrame.new(at) * body.place.Rotation)
		end
		return
	end
	runner.steer -= dt
	if runner.steer <= 0 then
		runner.steer = 0.1
		local later = Rules.at(run.lanes[lane], t + AHEAD, cheers)
		local goal = run.plot * Spots.runner(lane, math.clamp(runner.shown + later - share, 0, 1.03))
		local far = (goal - body.place.Position).Magnitude
		body:WalkTo(goal, { speed = far / AHEAD })
	end
end

function Race:_prizes(run: any)
	local ctx = self.world.ctx
	run.party = true
	self.Now(nil)
	local prizes = Rules.prizes(run.lanes, run.cheers)
	for lane, runner in run.runners do
		local prize = Config.PRIZES[prizes[lane]]
		task.delay((lane - 1) * 0.35, function()
			if self.run == run and not runner.body.gone then
				table.insert(
					run.tags,
					self:_tag(
						runner.body:Anchor("head"),
						prize[1],
						prize[2],
						1.2 + 1.9 * (#run.runners - lane),
						132
					)
				)
				ctx.Stage.Sound:Play("sticker", { pitch = 1 + 0.1 * lane })
				runner.body:Do(if prizes[lane] == "first" then "proud" else "cheer", { seconds = 3 })
			end
		end)
	end
	-- Whoever stands around is happy with them.
	local middle = run.plot * Spots.FINISH
	for _, critter in ctx.Critters.List() do
		if not critter:Doing() and (critter.place.Position - middle).Magnitude < 90 then
			critter:Do("cheer", { seconds = 2 })
		end
	end
end

function Race:Step(dt: number)
	local ctx = self.world.ctx
	local feet = self.world.feet()
	local run = self.run
	if not run then
		for key, data in self.data do
			local slot = tonumber(string.sub(key, 2)) :: number
			local over = data.at + Config.LONGEST + Config.PARTY
			if
				(Sky.plot(slot).Position - feet).Magnitude < NEAR
				and ctx:Now() < over - 1
				and not self.world.flying()
			then
				self:_begin(slot, data)
				break
			end
		end
		return
	end
	if self.world.flying() or (run.plot.Position - feet).Magnitude > NEAR + 30 then
		self:_clear()
		return
	end
	local t = ctx:Now() - run.at
	self:_count(run, t)
	if t >= 0 then
		for lane, runner in run.runners do
			if runner.body.gone then
				self:_clear()
				return
			end
			if not run.party then
				self:_run(run, runner, lane, t, dt)
			end
		end
	end
	if not run.party and (run.home == #run.runners or t > Config.LONGEST) then
		self:_prizes(run)
	end
end

function Race:Destroy()
	self:_clear()
end

return Race
