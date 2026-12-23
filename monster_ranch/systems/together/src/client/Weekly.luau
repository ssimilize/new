--[[
	Weekly: the course of the week. The flower on the plaza goes down under the player and throws; the same stars for
	everybody in the world, two pets of the house on the back, the best tries of friends beside it as ghosts.

		local weekly = Weekly.new(world, plaza, mates, bubble)
		weekly:Start()       from anywhere      weekly:Done(detail)     the server's sum: the card, my way for the friends
		weekly:Aboard(user, plan)               thrown up beside a neighbour
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local Ranch = require(Content.Ranch)
local Live = require(ReplicatedStorage.Packages.Live)
local shared = ReplicatedStorage.Systems.Together
local Config = require(shared.Config)
local Rules = require(shared.Rules)
local Spots = require(shared.Spots)

local Ask = require(script.Parent.Ask)
local Near = require(script.Parent.Near)

local CROUCH = 0.95 -- seconds the flower goes down
local CARD = 9 -- seconds the card stays
local MEDALS = { Color3.fromRGB(214, 140, 84), Color3.fromRGB(206, 218, 232), Color3.fromRGB(255, 206, 64) }

local Weekly = {}
Weekly.__index = Weekly
Weekly.MEDALS = MEDALS

function Weekly.new(world: any, plaza: any, mates: any, bubble: any)
	return setmetatable({
		world = world,
		plaza = plaza,
		mates = mates,
		bubble = bubble,
		wait = nil :: any,
		places = {},
		card = nil :: any,
		cardLeft = 0,
	}, Weekly)
end

function Weekly:Busy(): boolean
	return self.wait ~= nil
end

function Weekly:Start()
	local world = self.world
	if self.wait or world.busy() then
		return
	end
	self:_close()
	self.wait = { state = "travel", t = 0 }
	world.ctx.UI.Hud:Aside("together_course", true)
	local top = self.plaza:Top()
	if world.near(top.Position, 14) then
		self:_crouch()
	else
		self.bubble:Ride(top, function()
			self:_crouch()
		end)
	end
end

function Weekly:_crouch()
	local world, wait = self.world, self.wait
	local ctx = world.ctx
	local Flight = ctx:Get("Flight")
	if not wait or not Flight or Flight:Busy() then
		self:_stop()
		return
	end
	wait.state, wait.t = "crouch", 0
	wait.flight, wait.flyer = Flight, Flight:Flyer()
	wait.flyer:Pose("ready")
	self.plaza:Press(1)
	ctx.Stage.Sound:Play("bend", { at = self.plaza:Top().Position, pitch = 1.2 })
	ctx.Stage.Band:Hush({ roll = 0.4 })
	local top = self.plaza:Top()
	wait.take = ctx.Stage.Camera:Take({
		name = "Together.Flower",
		priority = 20,
		blend = 0.4,
		step = function()
			local eye = top * Vector3.new(9, 1.5 + 2 * wait.t, 13)
			return CFrame.lookAt(eye, top.Position + Vector3.new(0, 3 + 5 * wait.t, 0)), 66
		end,
	})
	task.spawn(function()
		local ok, answer = Ask(ctx, "Course", nil, 4)
		if self.wait ~= wait then
			return
		elseif ok then
			wait.plan = answer.plan
		else
			ctx.UI.Toast({ Text = answer or "Connection problem. Try again.", Icon = "cloud", Kind = "bad" })
			Flight:Release()
			ctx.Stage.Band:Resume()
			ctx.Stage.Band:Energy(0.1)
			self:_stop()
		end
	end)
end

function Weekly:_stop()
	local wait = self.wait
	self.wait = nil
	self.plaza:Press(0)
	if wait and wait.take then
		wait.take:Release(0.5)
	end
	self.world.ctx.UI.Hud:Aside("together_course", false)
end

-- A plan of the server that begins now, from `from`.
function Weekly:_begin(plan: any, from: CFrame)
	local Flight = self.world.ctx:Get("Flight")
	local crew = {}
	for index, pet in plan.crew do
		crew[index] = pet.line
	end
	Flight:Begin({
		id = plan.id,
		seed = plan.seed,
		by = plan.by,
		base = plan.base,
		jumpers = {},
		crew = crew,
		grades = {},
		full = false,
		from = from,
		more = {
			crew = plan.crew,
			chain = plan.chain,
			opens = false,
			egg = false,
			seconds = { climb = plan.climb, top = plan.turn, dive = plan.dive },
		},
	})
	Flight:Answer(plan.id, true, { flight = plan })
end

function Weekly:_throw()
	local world, wait = self.world, self.wait
	local ctx, top = world.ctx, self.plaza:Top()
	self.plaza:Spring()
	ctx.Stage.Moment("bang", top.Position, { size = 0.9 })
	ctx.Stage.Fx:Burst("petals", top.Position, { size = 3 })
	table.clear(self.places)
	self:_begin(wait.plan, CFrame.lookAlong(top.Position, Spots.PLAZA.LookVector))
	self:_ghosts()
	self:_stop()
end

-- Those who were a little better, and a little worse, than I was.
function Weekly:_ghosts()
	local ctx = self.world.ctx
	local week = Rules.week(ctx:Now())
	local mine = ctx.Store:Get("profile.Together.week")
	local points = if mine and mine.n == week then mine.points else 0
	local rows = {}
	for key, friend in ctx.Store:Get("session.Together.friends") or {} do
		if friend.week == week and friend.way ~= "" then
			table.insert(rows, { key = key, friend = friend, far = math.abs(friend.points - points) })
		end
	end
	table.sort(rows, function(a, b)
		return if a.far ~= b.far then a.far < b.far else a.key < b.key
	end)
	for index = 1, math.min(#rows, Config.FRIENDS - 1) do
		self.mates:Add({
			key = "g" .. rows[index].key,
			way = rows[index].friend.way,
			name = rows[index].friend.name,
		})
	end
	if mine and mine.n == week and mine.way ~= "" then
		self.mates:Add({ key = "mine", way = mine.way, name = ctx.UI.Say("My best") })
	end
end

function Weekly:Aboard(plan: any, plot: CFrame)
	local world = self.world
	self.bubble:Finish()
	if world.busy() then
		return
	end
	local low = Ranch.ends(10)
	self:_begin(plan, CFrame.lookAlong(plot * low, plot.LookVector))
end

-- ─── Afterwards ──────────────────────────────────────────────────────────────────────

function Weekly:_close()
	if self.card then
		self.card()
		self.card = nil
	end
end

function Weekly:Done(detail: any)
	local ctx = self.world.ctx
	local UI = ctx.UI
	self:_close()
	if detail.best and #self.places > 0 then
		local way = Rules.pack(self.places)
		task.spawn(function()
			Ask(ctx, "Way", { way = string.sub(way, 1, Rules.WAY_LETTERS) }, 3)
		end)
	end
	self.cardLeft, self.cardSeen = CARD, false
	self.card = UI.Hud:Add({
		id = "together_course",
		slot = "bottom",
		order = 4,
		modes = { "ranch" },
		build = function()
			local medals = {}
			for index, colour in MEDALS do
				medals[index] = UI.Icon("star", {
					Size = 40,
					Position = UDim2.fromOffset(2 + 38 * (index - 1), if index == 2 then 0 else 8),
					Colour = if detail.medal >= index then colour else nil,
					Shadow = detail.medal < index,
				})
			end
			return UI.Card({
				Name = "CourseCard",
				Size = UDim2.fromOffset(326, 78),
				Children = {
					medals,
					UI.Text({
						Name = "Points",
						Text = { "%s points", tostring(detail.points) },
						Style = "head",
						Align = "left",
						Position = UDim2.fromOffset(126, 0),
						Size = UDim2.fromOffset(104, 28),
					}),
					UI.Text({
						Text = if detail.hearts > 0
							then { "%s hearts for your pets", tostring(detail.hearts) }
							elseif detail.best then "Your best this week!"
							else "Friends fly beside you.",
						Style = "small",
						Align = "left",
						Position = UDim2.fromOffset(126, 27),
						Size = UDim2.fromOffset(104, 36),
					}),
					UI.Button({
						Name = "CourseAgain",
						Text = "Again",
						Kind = "good",
						Big = "small",
						Width = 78,
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.fromScale(1, 0.5),
						Do = function()
							self:Start()
						end,
					}),
				},
			})
		end,
	})
	if detail.new > 0 then
		ctx.Stage.Moment("record", self.world.feet())
	end
end

function Weekly:Step(dt: number)
	local wait = self.wait
	if wait then
		wait.t += dt
		if wait.state == "crouch" then
			local top = self.plaza:Top()
			local shiver = if wait.t > 0.5 then 0.06 * math.sin(wait.t * 60) else 0
			wait.flyer:Pass(dt)
			wait.flyer:Place(top * CFrame.new(shiver, 0, 0))
			if wait.plan and wait.t >= CROUCH then
				self:_throw()
			end
		end
	end
	if self.card then
		-- The sum comes while the flyer still kneels on the pad: the card waits for the ranch, and goes with the next jump.
		local busy = self.world.busy()
		self.cardSeen = self.cardSeen or not busy
		if self.cardSeen then
			self.cardLeft -= dt
			if self.cardLeft <= 0 or busy then
				self:_close()
			end
		end
	end
	local now = Near.now(self.world.ctx)
	if not now or now.plan.by ~= "weekly" and now.plan.by ~= "along" then
		return
	end
	if now.phase == "climb" and now.plan.by == "weekly" then
		local leg = now.leg
		while #self.places * Config.WAY_STEP <= leg.Now do
			table.insert(self.places, { x = leg.X, y = leg.Y })
		end
	elseif now.phase == "ladder" and now.ladder and not now.taken then
		-- Nobody picks an egg up here: down at once. (Wished for in the flight: requests/together.md.)
		now.taken = true
		now.ladder:Take()
	end
end

function Weekly:Destroy()
	self:_close()
	if self.wait then
		self:_stop()
	end
	Live.Batch(function() end)
end

return Weekly
