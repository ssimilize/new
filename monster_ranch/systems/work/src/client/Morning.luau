--[[
	Morning: what one sees who comes home and something was made meanwhile (design/wild/home/WORK.md 9). First the dark shape of what has grown
	over night against the sunrise; the kitten that sleeps on top opens one eye; everybody runs to the gate; the small things fly onto the
	line, a tone higher each; she slides down and lands in one's arms. Nothing to press: a finger anywhere ends it. After the third
	time it is short. It waits until the hero stands near the gate.

		local morning = Morning.new(ctx, yard, crew, line)
		morning:Play(news)      news = session.Work.morning = { works = { { place, size } }, short }
		morning.On              morning:Step(dt)      morning:End()
]]
local replicated = game:GetService("ReplicatedStorage")
local HomeConfig = require(replicated.Systems.Home.Config)

local Morning = {}
Morning.__index = Morning

-- When what begins, in seconds: up at what is new, the top of it, all to the gate, the line, into one's arms, the end.
local LONG = { top = 4, run = 7.4, line = 10.6, arms = 13.2, stop = 17 }
local SHORT = { top = 2, run = 2, line = 3.6, arms = 4.6, stop = 6.6 }
local DAWN, DAY = 5.2, 7.4
local TONES = { 1, 1.12, 1.26, 1.5, 1.68, 2 }

function Morning.new(ctx: any, yard: any, crew: any, line: any): any
	return setmetatable({ ctx = ctx, yard = yard, crew = crew, line = line, On = false }, Morning)
end

function Morning:_ground(x: number, z: number): Vector3
	local at = (self.yard.plot * CFrame.new(x, 0, z)).Position
	local Land = self.ctx:Get("Land")
	return Vector3.new(at.X, if Land then Land:Height(at.X, at.Z) else 0, at.Z)
end

-- The greatest new thing that stands in the yard: { place, at, top }.
function Morning:_great(works: { any }): any
	local best = nil
	for _, one in works do
		local row = self.crew.rows[one.place]
		if row and row.on and (not best or one.size > best.size) then
			local top = self.crew:Top(one.place)
			local spot = self.yard.want[row.on]
			if top then
				best = {
					place = one.place,
					size = one.size,
					at = self.yard:Frame(spot).Position,
					top = top.Position,
				}
			end
		end
	end
	return best
end

function Morning:Play(news: any)
	if self.On then
		return
	end
	local ctx = self.ctx
	local Mount, Land = ctx:Get("Mount"), ctx:Get("Land")
	if Mount and Mount:Take("morning") == false then
		return
	end
	self.On, self.clock, self.done = true, 0, {}
	self.great = self:_great(news.works)
	self.plan = table.clone(if news.short then SHORT else LONG)
	if not self.great then
		self.plan.stop -= self.plan.run -- nothing large: at once to those who come running
		self.plan.line -= self.plan.run
		self.plan.arms -= self.plan.run
		self.plan.top, self.plan.run = 0, 0
	end
	self.hour = if Land and Land.Hour then Land:Hour() else 12
	ctx.UI.Hud:Only("morning", {})
	self.camera = ctx.Stage.Camera:Take({
		name = "Work.Morning",
		priority = 9,
		blend = 0,
		step = function()
			return self:_eye()
		end,
	})
	self.glass = ctx.UI.Glass({
		Down = function()
			if self.clock > 0.6 then
				self.clock = math.max(self.clock, self.plan.stop)
			end
		end,
	})
end

function Morning:_me(): Vector3
	local body = self.ctx.Player.Character
	local root = body and body.PrimaryPart
	return if root then root.Position else self:_ground(0, 62)
end

local function smooth(u: number): number
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

function Morning:_eye(): (CFrame, number)
	local plan, t, great = self.plan, self.clock, self.great
	local out = self.yard.plot.Rotation * Vector3.new(0, 0, 1) -- from the middle through the gate
	if great and t < plan.top then
		local u = smooth(t / plan.top)
		local tall = great.top.Y - great.at.Y
		local far = math.max(46, tall * 1.15)
		local flat = (self:_ground(0, 70) - great.at) * Vector3.new(1, 0, 1)
		local way = if flat.Magnitude > 1 then flat.Unit else out
		local from = great.at + way * far
		local Land = self.ctx:Get("Land")
		local ground = if Land then Land:Height(from.X, from.Z) else great.at.Y
		from = Vector3.new(from.X, math.max(ground, great.at.Y) + 3.5 + 0.12 * tall * u, from.Z)
		return CFrame.lookAt(from, great.at + Vector3.new(0, tall * (0.42 + 0.16 * u), 0)), 66
	elseif great and t < plan.run then
		local u = smooth((t - plan.top) / math.max(0.1, plan.run - plan.top))
		local side = Vector3.new(out.Z, 0, -out.X)
		return CFrame.lookAt(
			great.top + out * (13 - 2 * u) + side * (4 - 5 * u) + Vector3.new(0, 4.2, 0),
			great.top + Vector3.new(0, 0.9, 0)
		),
			44
	elseif t < plan.arms then
		local u = smooth((t - plan.run) / math.max(0.1, plan.arms - plan.run))
		return CFrame.lookAt(
			self:_ground(4 - 6 * u, 80 - 5 * u) + Vector3.new(0, 11 - 2 * u, 0),
			self:_ground(-3 * u, 40) + Vector3.new(0, 4, 0)
		),
			52
	end
	local me = self:_me()
	local side = Vector3.new(out.Z, 0, -out.X)
	return CFrame.lookAt(me - out * 9 + side * 7 + Vector3.new(0, 4, 0), me + Vector3.new(0, 1.6, 0)), 48
end

function Morning:_once(name: string, at: number): boolean
	if self.clock >= at and not self.done[name] then
		self.done[name] = true
		return true
	end
	return false
end

function Morning:Step(dt: number)
	if not self.On then
		return
	end
	local Mount = self.ctx:Get("Mount")
	local has = Mount and Mount:Busy()
	if has and has ~= "morning" then
		self:End() -- a fight has begun
		return
	end
	self.clock += dt
	local ctx, plan, t = self.ctx, self.plan, self.clock
	local Stage, Land = ctx.Stage, ctx:Get("Land")
	if Land and Land.Ask then
		local hour = DAWN + (DAY - DAWN) * smooth(t / math.max(2, plan.run))
		local left = smooth((t - plan.arms) / (plan.stop - plan.arms)) -- and then what the clock says
		local way = (self.hour - DAY + 12) % 24 - 12
		Land:Ask((hour + way * left) % 24)
	end
	if t >= plan.stop then
		self:End()
		return
	end
	if self.great then
		if self:_once("dawn", 0.1) then
			Stage.Sound:Play("rare", { volume = 0.5 })
		end
		if self:_once("wake", plan.top + 0.9) then
			self.crew:Wake(self.great.place)
		end
	end
	if self:_once("run", plan.run) then
		-- One place after the other answers, a tone higher each.
		local n = 0
		for place in self.crew.rows do
			local slot = self.crew:Slot(place)
			local piece = slot and self.yard.pieces[slot]
			if piece then
				n += 1
				piece:After(0.22 * n, function()
					piece:Kick("all", "fat", 0.3)
					piece:Sound("pop", TONES[(n - 1) % #TONES + 1])
				end)
			end
		end
		self.crew:Come(self:_ground(0, 50), plan.stop - plan.run + 2)
	end
	if self:_once("line", plan.line) then
		task.spawn(function()
			local ok, news = ctx.Net:Request("Fetch", {})
			if ok and #news.works > 0 then
				self.crew:Empty(news.works, self.line)
			end
		end)
	end
	if self:_once("arms", plan.arms) and self.great then
		self.crew:Leap(self.great.place, self:_me(), 1.2)
	end
	if self.great and self:_once("hug", plan.arms + 1.2) then
		local me = self:_me()
		self.crew:Hug(self.great.place)
		Stage.Fx:Burst("hearts", me + Vector3.new(0, 2.5, 0), { size = 1.4 })
		Stage.Fx:Burst(
			"splat",
			me + Vector3.new(0, 1.8, 0),
			{ size = 0.35, colour = Color3.fromRGB(255, 190, 222) }
		)
		Stage.Sound:Play("squeak", { body = 0, at = me })
		Stage.Buzz("medium")
	end
end

function Morning:End()
	if not self.On then
		return
	end
	local ctx = self.ctx
	self.On = false
	self.glass()
	self.camera:Release(0.8)
	self.camera = nil
	ctx.UI.Hud:Only("morning", nil)
	local Mount, Land = ctx:Get("Mount"), ctx:Get("Land")
	if Mount then
		Mount:Give("morning")
	end
	if Land and Land.Ask then
		Land:Ask(nil)
	end
end

function Morning:Here(): boolean
	local gate = HomeConfig.GATE
	return ((self:_me() - self:_ground(gate.x, gate.z)) * Vector3.new(1, 0, 1)).Magnitude < 45
end

function Morning:Destroy()
	self:End()
end

return Morning
