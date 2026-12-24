--[[
	Sack: the one I have won. Somebody is in it. Three knots: a thread for a kitten's teeth, a rope for a horse, a chain for a house,
	each when the sack wriggles. Then the knot flies, two ears come out, and somebody runs into my arms.

		local sack = Sack.new(ctx, row, ask)        row = profile.Folk.sack; ask() -> answer of Folk.Untie | nil
		sack:Row(row)                               the server has something new
		sack:Pull()                                 my touch: at once something happens, whatever the server says
		sack:Free(answer)                           it is open
		sack:At() -> Vector3        sack.Host       sack:Step(dt) -> goes on?        sack:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rules = require(ReplicatedStorage.Systems.Folk.Rules)

local Me = require(script.Parent.Me)
local Thing = require(script.Parent.Thing)

type Any = any

local Sack = {}
Sack.__index = Sack

local FLAT = Vector3.new(1, 0, 1)
local K = 1.25 -- the sack beside a horse
local sin, rad, max = math.sin, math.rad, math.max
local COLOURS = { Color3.fromRGB(255, 93, 143), Color3.fromRGB(226, 192, 138), Color3.fromRGB(159, 178, 204) }

function Sack.new(ctx: Any, row: Any, ask: () -> Any): Any
	local folder = Instance.new("Folder")
	folder.Name = "Folk_sack"
	folder.Parent = workspace
	local host = Instance.new("Part")
	host.Name = "Host"
	host.Size = Vector3.one
	host.Transparency = 1
	host.Anchored, host.CanCollide, host.CanQuery, host.CanTouch = true, false, false, false
	host.Parent = folder
	local Kit = ctx.World.Kit
	local self = setmetatable({
		Host = host,
		_ctx = ctx,
		_ask = ask,
		_folder = folder,
		_sack = Thing.new(Kit, "folk/sack", folder, { shadow = true }),
		_ears = Thing.new(Kit, "folk/sack_ears", folder),
		_knot = nil,
		_kind = nil,
		_flying = {}, -- knots that fly off
		_soft = { x = 0, v = 0 },
		_kick = { x = 0, v = 0 },
		_time = 0,
		_peep = 0,
	}, Sack) :: Any
	self:Row(row)
	task.spawn(ctx.Critters.Preload, row.line, 1) -- its body may have to be read first; nobody waits for it
	return self
end

function Sack:At(): Vector3
	return self._at
end

function Sack:Row(row: Any)
	self._row = row
	local floor = Me.floor(self._ctx, row.x, row.z)
	self._at = Vector3.new(row.x, floor, row.z)
	local kind = row.knots[row.step]
	if kind ~= self._kind then
		if self._knot then
			self:_fly()
		end
		self._kind = kind
		self._knot = kind and Thing.new(self._ctx.World.Kit, "folk/knot_" .. kind, self._folder) or nil
	end
end

-- Somebody has come home: whoever is in it has heard that.
function Sack:Hop()
	self._soft.v += 9
	self._peep = 1
end

-- The knot gives way.
function Sack:_fly()
	local knot = self._knot
	self._knot = nil
	table.insert(self._flying, {
		thing = knot,
		at = CFrame.new(self.Host.Position),
		v = Vector3.new(sin(self._time * 7) * 9, 26, 7),
		time = 0,
	})
	self._soft.v -= 7
	self._peep = 1
	local Stage = self._ctx.Stage
	Stage.Sound:Play("pop", { at = self.Host, pitch = 0.8 + 0.2 * (self._row.step or 1) })
	Stage.Fx:Burst("feathers", self.Host, { size = 0.9, colour = COLOURS[self._kind or 1] })
	Stage.Buzz("medium")
end

-- Which body the knot wants, in four paws from small to large; mine are never said to be wrong.
function Sack:_wish(on: boolean)
	if on == (self._bubble ~= nil) then
		return
	elseif not on then
		self._bubble()
		self._bubble = nil
		return
	end
	local UI = self._ctx.UI
	local size = Rules.size(self._kind or 1)
	local Hud = self._ctx:Get("Hud")
	local lead = Hud and Hud:Lead()
	self._bubble = UI.Mount(nil, function()
		local paws = {}
		for index = 1, 4 do
			local lit = index == size + 1
			table.insert(
				paws,
				if lead and lead.line
					then Hud.Kit.Outline({
						Line = lead.line,
						Form = index,
						Size = 17 + index * 5,
						State = if lit then "now" else "chalk",
						LayoutOrder = index,
					})
					else UI.Icon("paw", { Size = 13 + index * 5, Shadow = not lit, LayoutOrder = index })
			)
		end
		return UI.Bubble({
			At = self.Host,
			Up = 1.8,
			Size = Vector2.new(142, 52),
			Children = {
				UI.Row({ Gap = 4, Size = UDim2.fromScale(1, 1), Align = "center", Children = paws }),
			},
		})
	end)
end

function Sack:Pull()
	if self._busy or self._freed then
		return
	end
	local ctx = self._ctx
	local Stage = ctx.Stage
	self._soft.v += 4
	self._kick.v += 5
	Stage.Sound:Play("squeak", { at = self.Host, pitch = 1.1 })
	Stage.Buzz("light")
	self._busy = true
	local answer = self._ask()
	self._busy = false
	if not answer then
		return
	elseif answer.slip then
		-- It wriggles away from under my paw, that is all.
		self._kick.v += if sin(self._time * 5) > 0 then 16 else -16
		Stage.Sound:Play("giggle", { at = self.Host, pitch = 1.5, volume = 0.8 })
		if answer.slip == "size" then
			self._hint = 3.5
		end
	elseif answer.id then
		self:Free(answer)
	end
end

function Sack:Free(answer: Any)
	if self._freed then
		return
	end
	if self._knot then
		self:_fly()
	end
	self:_wish(false)
	self._freed, self._time = answer, 0
	local ctx = self._ctx
	ctx.Stage.Moment("hatch", self.Host, { size = 1.4 })
	ctx.Stage.Fx:Burst(if answer.legend then "confetti" else "feathers", self.Host, { size = 2 })
	local feet = Me.feet(ctx)
	local way = if feet then (feet.Position - self._at) * FLAT else Vector3.new(0, 0, 1)
	way = if way.Magnitude > 0.1 then way.Unit else Vector3.new(0, 0, 1)
	local place = CFrame.lookAt(self._at, self._at + way)
	local body = ctx.Critters.New({
		line = answer.line,
		form = 1,
		size = 3.4,
		stuff = answer.stuff,
		own = true,
		still = true,
	})
	body:Place(place)
	self._body, self._way = body, way
end

function Sack:Step(dt: number): boolean
	local ctx = self._ctx
	self._time += dt
	local t = self._time
	local step = math.min(dt, 1 / 30)
	for _, spring in { self._soft, self._kick } do
		spring.v += (-spring.x * 240 - spring.v * 9) * step
		spring.x += spring.v * step
	end
	local wild = if not self._freed and Rules.wriggles(ctx:Now()) then 1 else 0
	self._wild = (self._wild or 0) + (wild - (self._wild or 0)) * (1 - math.exp(-dt * 16))
	local w = self._wild
	self._peep += ((if wild > 0 then 1 else 0.15) - self._peep) * (1 - math.exp(-dt * 9))
	local flat = if self._freed then math.clamp(1 - t / 0.35, 0.16, 1) else 1
	local tall = (1 + sin(t * 26) * 0.08 * w - self._soft.x * 0.1) * flat
	local wide = 1 + (1 - tall) * 0.45
	local at = CFrame.new(self._at + Vector3.new(0, math.abs(sin(t * 13)) * 0.3 * w, 0))
		* CFrame.Angles(
			rad(sin(t * 17) * 7 * w),
			rad(sin(t * 11) * 6 * w),
			rad(sin(t * 21) * 9 * w + self._kick.x * 12)
		)
	self._sack:At(at, K, Vector3.new(wide, tall, wide))
	local mouth = at * CFrame.new(0, 3.85 * tall * K, 0)
	self.Host.CFrame = CFrame.new(mouth.Position)
	self._ears:Show(not self._freed)
	self._ears:At(
		mouth
			* CFrame.new(0, -0.7 + self._peep * 1.3, 0)
			* CFrame.Angles(0, sin(t * 1.7) * 0.6, rad(sin(t * 30) * 10 * w)),
		K
	)
	if self._knot then
		self._knot:At(mouth, K * (1 + 0.1 * w * sin(t * 26)))
	end
	for index = #self._flying, 1, -1 do
		local one = self._flying[index]
		one.time += dt
		one.v -= Vector3.new(0, 60 * dt, 0)
		one.at = CFrame.new(one.at.Position + one.v * dt) * one.at.Rotation * CFrame.Angles(dt * 9, dt * 5, 0)
		one.thing:At(one.at, K * max(0.2, 1 - one.time * 0.7))
		if one.time > 1.1 then
			one.thing:Destroy()
			table.remove(self._flying, index)
		end
	end
	if self._hint then
		self._hint -= dt
		self:_wish(self._hint > 0)
		if self._hint <= 0 then
			self._hint = nil
		end
	end
	if not self._freed then
		return true
	end

	-- Out it comes, shakes itself, sees me, and runs.
	local body = self._body
	if body.gone then
		return false
	end
	local function once(name: string, when: number): boolean
		if t >= when and not self["_" .. name] then
			self["_" .. name] = true
			return true
		end
		return false
	end
	if once("out", 0.02) then
		body:Squash(-6)
		body:Do("cheer")
		ctx.Stage.Sound:Voice(self._freed.line, "surprised", { kg = 3, at = body.place.Position })
	elseif once("sees", 1.1) then
		body:LookAt(function()
			local feet = Me.feet(ctx)
			return if feet then feet.Position + Vector3.new(0, 4, 0) else self._at
		end)
		body:Mood("happy")
	elseif once("runs", 1.7) then
		local feet = Me.feet(ctx)
		if feet then
			local way = (feet.Position - self._at) * FLAT
			if way.Magnitude > 4 then
				body:WalkTo(feet.Position - way.Unit * 3, { speed = "run" })
			end
		end
	elseif once("love", 2.6) then
		ctx.Stage.Fx:Burst("hearts", body:Anchor("head"), { size = 1.2 })
		ctx.Stage.Sound:Play("heart", { at = body.place.Position })
		local hero = Me.hero(ctx)
		if hero then
			hero:Feel("love")
		end
	elseif t > 4.2 then
		ctx.Stage.Fx:Burst("poof", body.place.Position + Vector3.yAxis, { size = 0.9 })
		body:Destroy()
		return false
	end
	return true
end

function Sack:Destroy()
	self:_wish(false)
	if self._body and not self._body.gone then
		self._body:Destroy()
	end
	for _, one in self._flying do
		one.thing:Destroy()
	end
	if self._knot then
		self._knot:Destroy()
	end
	self._sack:Destroy()
	self._ears:Destroy()
	self._folder:Destroy()
end

return Sack
