--[[
	Line: her washing line right of the gate, outside the edge. On it hang the nightcaps of all she has woken (system caps), in the order she woke
	them; a new rope is strung behind when one is full. A tap on a cap and her lead wears it, another and it is off.

		local line = Line.new(ctx, yard)      an Extra of my own yard; reads profile.Caps.woken = { [id] = her day }
]]

local replicated = game:GetService("ReplicatedStorage")
local Firsts = require(replicated.Content.Firsts)
local Config = require(replicated.Systems.Home.Config)
local Rules = require(replicated.Systems.Home.Rules)
local Prompt = require(script.Parent.Prompt)

local Line = {}
Line.__index = Line

local SEEN = 95 -- studs from the middle of the ranch
local SCALE = 0.62
local V = Vector3.new

function Line.new(ctx: any, yard: any): any
	return setmetatable({ ctx = ctx, yard = yard, clock = 0, look = 0, ropes = {}, caps = {} }, Line)
end

function Line:_frame(rope: number): CFrame
	local edge = Config.STEPS[self.ctx.Store:Get("profile.Home.step") or 1].edge
	local at = Rules.rope(rope, edge + 9) -- behind the cushions of walk
	local flat = self.yard.plot * CFrame.new(at.X, 0, at.Z) * CFrame.Angles(0, math.rad(Rules.ROPE.turn), 0)
	local Land = self.ctx:Get("Land")
	return flat.Rotation + V(flat.X, if Land then Land:Height(flat.X, flat.Z) else flat.Y, flat.Z)
end

-- In the order she woke them; two of one day by their row, so that none ever jumps.
function Line:_woken(): { string }
	local woken, order, list = self.ctx.Store:Get("profile.Caps.woken") or {}, {}, {}
	for index, row in Firsts.List do
		order[row.id] = index
	end
	for id in woken do
		if order[id] then
			table.insert(list, id)
		end
	end
	table.sort(list, function(a, b)
		local one, two = tonumber(woken[a]) or 0, tonumber(woken[b]) or 0
		return if one ~= two then one < two else order[a] < order[b]
	end)
	return list
end

function Line:_wear(one: any)
	local ctx = self.ctx
	local Friends = ctx:Get("Friends")
	local lead = Friends and Friends:Team()[1]
	if not lead or self.busy then
		return
	end
	self.busy = true
	local name = "cap_" .. one.id
	local on = (Friends:Get(lead) or {}).hat == name
	one.hop = self.clock
	ctx.Stage.Sound:Play("pop", { at = one.at.Position })
	ctx.Stage.Buzz("light")
	local ok = ctx.Net:Request("Friends.Dress", { id = lead, hat = if on then "none" else name })
	self.busy = false
	if ok and not on then
		ctx.Stage.Fx:Burst("sparkle", one.at.Position, { size = 1.2 })
	end
end

-- Whatever hangs stays on its peg: one woken on the same day but earlier in the list takes the next free one until the line is hung anew.
function Line:_hang(index: number, id: string, new: boolean)
	local taken = {}
	for _, one in self.caps do
		taken[one.index] = true
	end
	while taken[index] do
		index += 1
	end
	local ctx = self.ctx
	local rope, place = (index - 1) // Rules.ROPE.caps + 1, (index - 1) % Rules.ROPE.caps + 1
	if not self.ropes[rope] then
		local frame = self:_frame(rope)
		self.ropes[rope] = {
			frame = frame,
			thing = ctx.World.Kit:Put("toon/home_line", frame, { parent = self.yard.folder }),
		}
	end
	local one: any = {
		id = id,
		index = index,
		place = place,
		rope = rope,
		cap = ctx:Get("Caps"):Cap(id, self.yard.folder),
	}
	one.at = self.ropes[rope].frame * CFrame.new(Rules.peg(place))
	one.hop = if new then self.clock else nil
	one.stop = Prompt(ctx, {
		At = function()
			return one.at.Position - V(0, 0.7, 0)
		end,
		Size = 1.8,
		Near = 7,
		Far = 45,
		Icon = "crown",
		Name = "HomeCap_" .. id,
		On = function()
			return not self.yard.quiet
		end,
		Do = function()
			task.spawn(function()
				self:_wear(one)
			end)
		end,
	})
	self.caps[id] = one
end

function Line:_drop()
	for id, one in self.caps do
		one.stop()
		one.cap:Destroy()
		self.caps[id] = nil
	end
	for index, rope in self.ropes do
		self.ctx.World.Kit:Drop(rope.thing)
		self.ropes[index] = nil
	end
	self.shown, self.edge = nil, nil
end

function Line:_sync()
	local yard = self.yard
	local me, Caps = yard.me(), self.ctx:Get("Caps")
	if not me or not Caps or yard.walks or ((yard.plot.Position - me) * V(1, 0, 1)).Magnitude > SEEN then
		self:_drop()
		return
	end
	local step = self.ctx.Store:Get("profile.Home.step")
	if self.edge ~= step then -- the home has grown: the posts step back
		self:_drop()
		self.edge = step
	end
	for index, id in self:_woken() do
		if not self.caps[id] then
			self:_hang(index, id, self.shown == true)
		end
	end
	self.shown = true
end

function Line:Step(dt: number)
	self.clock += dt
	self.look -= dt
	if self.look <= 0 then
		self.look = 0.5
		self:_sync()
	end
	for _, one in self.caps do
		local since = if one.hop then self.clock - one.hop else 9
		local hop = math.exp(-3 * since) * math.sin(since * 16) * 0.7
		local wind = math.sin(self.clock * 1.7 + one.place * 0.8 + one.rope) * 0.12
		-- Upside down, held at the brim: the tassel points to the ground.
		one.cap:At(one.at * CFrame.Angles(math.pi + wind + hop, 0, 0), SCALE)
	end
end

function Line:Destroy()
	self:_drop()
end

return Line
