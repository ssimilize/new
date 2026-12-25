--[[
	Box: the letterbox at the gate, from step 7 on. At somebody else's: a touch, the six things she has most of lie on the tray, and one of them
	goes in, once a day for each ranch. At mine: the flag is up as long as something lies in it; a touch and it all hops into the bag.

		local box = Box.new(ctx, yard)      an Extra of every yard; reads profile.Home.mail, profile.Home.posted, sites[..].mail
]]

local replicated = game:GetService("ReplicatedStorage")
local Calendar = require(replicated.Content.Calendar)
local Picture = require(replicated.Systems.Decor.World.Picture)
local Config = require(replicated.Systems.Home.Config)
local Things = require(replicated.Systems.Home.Things)
local Rows = require(script.Parent.Rows)

local Box = {}
Box.__index = Box

local SEEN, REACH, SHOWN = 90, 9, 6
local V = Vector3.new

function Box.new(ctx: any, yard: any): any
	return setmetatable({ ctx = ctx, yard = yard, look = 0, clock = 0, up = 0 }, Box)
end

function Box:_frame(): CFrame
	local at, gate = Config.BOX, Config.GATE
	local flat = self.yard.plot * CFrame.new(gate.x + at.x, 0, gate.z + at.z)
	local Land = self.ctx:Get("Land")
	return flat.Rotation + V(flat.X, if Land then Land:Height(flat.X, flat.Z) else flat.Y, flat.Z)
end

function Box:_full(): boolean
	local yard, store = self.yard, self.ctx.Store
	if yard.own then
		return #(store:Get("profile.Home.mail") or {}) > 0
	end
	return store:Get("global.Home.sites." .. yard.site.id .. ".mail") == true
end

function Box:_posted(): boolean
	local ctx = self.ctx
	local day = ctx.Store:Get("profile.Home.posted.u" .. tostring(self.yard.user))
	return day ~= nil and day == Calendar.day(ctx:Now())
end

-- What she has most of comes first: that is the easiest to give away.
function Box:_things(): { string }
	local bag, list = self.ctx.Store:Get("profile.Bag.thing") or {}, {}
	for id, n in bag do
		if n > 0 and Things.get(id) then
			table.insert(list, id)
		end
	end
	table.sort(list, function(a, b)
		return if bag[a] ~= bag[b] then bag[a] > bag[b] else a < b
	end)
	return table.move(list, 1, math.min(#list, SHOWN), 1, {})
end

function Box:_shut()
	if self.tray then
		self.tray()
		self.tray = nil
	end
end

function Box:_give(id: string)
	local ctx = self.ctx
	self:_shut()
	local ok, why = ctx.Net:Request("Post", { site = self.yard.site.id, id = id })
	if not ok then
		ctx.UI.Toast({ Text = tostring(why), Icon = "gift", Kind = "bad" })
		return
	end
	local at = self:_frame().Position + V(0, 5, 0)
	ctx.Stage.Fx:Burst("hearts", at, { size = 1.4 })
	ctx.Stage.Sound:Play("unlock", { at = at })
	ctx.Stage.Buzz("medium")
end

function Box:_open()
	local ctx = self.ctx
	local UI, Hud = ctx.UI, ctx:Get("Hud")
	local list = self:_things()
	local there = Hud:Find("tray")
	if self.tray and not (there and there.Name == "HomePost") then
		self:_shut() -- another tray lies over mine: that is not "open", and one tap brings mine back
	end
	if self.tray then
		self:_shut()
		return
	elseif #list == 0 then
		UI.Toast({ Text = "Your bag is empty.", Icon = "bag" })
		return
	end
	self.tray = Hud:Put("tray", function()
		local cards = {}
		for index, id in list do
			cards[index] = (if Hud.Kit then Hud.Kit.Card else UI.Card)({
				Name = "Post_" .. id,
				Size = UDim2.fromOffset(66, 66),
				LayoutOrder = index,
				Do = function()
					task.spawn(function()
						self:_give(id)
					end)
				end,
				Children = { Picture(ctx, id, { Row = Rows.get(id), Size = UDim2.fromOffset(56, 56) }) },
			})
		end
		return UI.Row({ Name = "HomePost", Gap = 8, Children = cards })
	end)
end

function Box:_empty()
	local ctx = self.ctx
	local from = self:_frame().Position + V(0, 5, 0)
	local ok, news = ctx.Net:Request("Mail", {})
	if not ok then
		ctx.UI.Toast({ Text = tostring(news), Icon = "bag", Kind = "bad" })
		return
	end
	for index, one in news.got do
		self.yard.later((index - 1) * 0.35, function()
			ctx.Stage.Fx:Burst("confetti", from, { size = 1.5 })
			ctx.Stage.Sound:Play("pop", { at = from })
			ctx.UI.Toast({
				Text = if one.from then { "From %s", one.from } else "Something nice for you.",
				Icon = "gift",
				Kind = "good",
			})
		end)
	end
end

function Box:_offer(want: boolean)
	local Hud = self.ctx:Get("Hud")
	if not Hud or want == (self.stop ~= nil) then
		return
	elseif self.stop then
		self.stop()
		self.stop = nil
		self:_shut()
		return
	end
	local at = self:_frame()
	self.stop = Hud:Offer("home.box", {
		icon = "gift",
		at = function()
			return self:_frame().Position + V(0, 7, 0)
		end,
		x = at.X,
		z = at.Z,
		reach = REACH,
		order = 3,
		new = self.yard.own,
		fn = function()
			task.spawn(function()
				if self.yard.own then
					self:_empty()
				else
					self:_open()
				end
			end)
		end,
	})
end

function Box:_drop()
	self:_offer(false)
	if self.thing then
		self.ctx.World.Kit:Drop(self.thing)
		self.ctx.World.Kit:Drop(self.flag)
		self.thing, self.flag = nil, nil
	end
end

function Box:_sync()
	local yard = self.yard
	local me, place = yard.me(), yard.extras.place
	local far = me and ((self:_frame().Position - me) * V(1, 0, 1)).Magnitude or math.huge
	if not place or place:_step() < Config.BOX.step or yard.walks or far > SEEN then
		self:_drop()
		return
	end
	if not self.thing then
		local Kit, there = self.ctx.World.Kit, self:_frame()
		self.thing = Kit:Put("toon/home_box", there, { parent = yard.folder })
		self.flag = Kit:Put("toon/home_box_flag", there, { parent = yard.folder })
	end
	local near = far < REACH + 5 and not yard.quiet
	self:_offer(near and (if yard.own then self:_full() else not self:_posted()))
end

function Box:Step(dt: number)
	self.clock += dt
	self.look -= dt
	if self.look <= 0 then
		self.look = 0.4
		self:_sync()
	end
	if self.thing then
		local full = self:_full()
		self.up += ((if full then 1 else 0) - self.up) * (1 - math.exp(-7 * dt))
		local wag = if full then math.sin(self.clock * 5) * 0.08 else 0
		local hinge = V(1.25, 4.4, 0)
		self.flag:PivotTo(
			self:_frame() * CFrame.new(hinge) * CFrame.Angles(math.rad(90 * (1 - self.up)) + wag, 0, 0)
		)
	end
end

function Box:Destroy()
	self:_drop()
end

return Box
