--[[
	Exchange, client: the fire and its sign, the suitcase, and what the guest has seen so far. The bodies are wild ones, wild draws them.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Rules = require(ReplicatedStorage.Systems.Chords.Exchange)

local Exchange = {}
Exchange.__index = Exchange

local SEES, MINE = 700, 400 -- studs
local BARE = 18 -- studs round the fire without grass: five kittens sit there, and yours is set down so near
local V3, exp = Vector3.new, math.exp

function Exchange.new(ctx: any): any
	local self = setmetatable({ ctx = ctx, camps = {}, guests = {}, time = 0 }, Exchange)
	ctx.Net:On("Guest", function(told)
		self:_told(told)
	end)
	return self
end

function Exchange:_told(told: any)
	local ctx = self.ctx
	local critter = ctx:Get("Mount"):Body()
	local at = critter and critter.place and critter.place.Position or V3(0, 0, 0)
	if told.n == 0 then
		ctx.Stage.Sound:Play("giggle", { at = at, line = told.line })
		ctx.UI.Toast({ Text = "It has never seen anything. Show it three new things!", Icon = "bag" })
	elseif told.n < Rules.THINGS then
		ctx.Stage.Sound:Play("surprised", { at = at, line = told.line })
		ctx.UI.Toast({
			Text = if told.n == 1 then "That was new! Two more." else "That was new! One more.",
			Icon = "bag",
		})
	else
		ctx.Stage.Sound:Play("unwrap", { at = at })
		ctx.UI.Toast({ Text = "It unpacks its suitcase. It stays!", Icon = "heart" })
	end
end

local function gone(list: any, id: string)
	local view = list[id]
	list[id] = nil
	for _, thing in view.things do
		thing:Destroy()
	end
	if view.pin then
		view.pin()
	end
	if view.grows then
		view.grows()
	end
end

function Exchange:Clear()
	for _, list in { self.camps, self.guests } do
		for id in table.clone(list) do
			gone(list, id)
		end
	end
end

function Exchange:_camp(id: string, row: any): any
	local Folk, Land = self.ctx:Get("Folk"), self.ctx:Get("Land")
	local y = Land:Height(row.x, row.z)
	local view: any = { things = {}, y = y }
	-- high = under the floor: whoever sits there is not indoors
	Land:Roof("chords_camp" .. id, { x = row.x, z = row.z, r = BARE, low = y, high = y - 2 })
	function view.grows()
		Land:Roof("chords_camp" .. id, nil)
	end
	local function put(name: string): any
		local thing = Folk:Thing(name, Workspace, { shadow = true })
		table.insert(view.things, thing)
		return thing
	end
	put("chords/camp"):At(CFrame.new(row.x, y, row.z) * CFrame.Angles(0, row.r + math.pi, 0), 1)
	-- behind the fire, over their heads: how large they need yours
	local a = row.r + math.pi
	local x, z = row.x - math.sin(a) * 12, row.z - math.cos(a) * 12
	put("chords/note" .. row.size):At(
		CFrame.new(x, Land:Height(x, z), z) * CFrame.Angles(0, row.r + math.pi, 0),
		1.25
	)
	view.case = put("chords/suitcase")
	return view
end

-- Its suitcase stands beside it and cannot wait: while one of yours is at the fire it hops.
function Exchange:_case(view: any, row: any, dt: number)
	if row.lent then
		if view.case then
			table.remove(view.things, table.find(view.things, view.case))
			view.case:Destroy()
			view.case = nil
		end
		return
	end
	local x, z, r = Rules.seat(row, 1)
	view.hop = (view.hop or 0) + ((if next(row.by) then 1 else 0) - (view.hop or 0)) * (1 - exp(-6 * dt))
	local hop = math.abs(math.sin(self.time * 9)) * 0.8 * view.hop
	view.case:At(
		CFrame.new(x, view.y, z)
			* CFrame.Angles(0, r, 0)
			* CFrame.new(2.1, 0.05 + hop, 0)
			* CFrame.Angles(0, math.pi, 0.06 * math.sin(self.time * 9) * view.hop),
		0.8
	)
end

function Exchange:_camps(dt: number, me: Vector3)
	local ctx = self.ctx
	local rows = ctx.Store:Get("global.Chords.camps") or {}
	for id in table.clone(self.camps) do
		if not rows[id] then
			gone(self.camps, id)
		end
	end
	local Hud = ctx:Get("Hud")
	for id, row in rows do
		local near = math.sqrt((me.X - row.x) ^ 2 + (me.Z - row.z) ^ 2)
		local view = self.camps[id]
		if near > SEES then
			if view then
				gone(self.camps, id)
			end
			continue
		end
		if not view then
			view = self:_camp(id, row)
			self.camps[id] = view
		end
		local open = Hud
			and near < MINE
			and ctx.Store:Get("session.Chords.open.exchange") == true
			and not ctx.Store:Get("profile.Chords.guest")
		if open and not view.pin then
			view.pin = Hud:Mark("chords_exchange", { icon = "bag", x = row.x, z = row.z, up = 14, order = 5 })
		elseif not open and view.pin then
			view.pin()
			view.pin = nil
		end
		self:_case(view, row, dt)
		if not view.crackle or self.time > view.crackle then
			view.crackle = self.time + 0.8
			if near < 200 then
				ctx.Stage.Fx:Burst("embers", V3(row.x, view.y + 2, row.z), { size = 1 })
			end
		end
	end
end

function Exchange:Step(dt: number)
	local ctx = self.ctx
	self.time += dt
	local me = ctx:Get("Mount"):Place().Position
	self:_camps(dt, me)
	local rows = ctx.Store:Get("global.Chords.guests") or {}
	for id in table.clone(self.guests) do
		if not rows[id] then
			gone(self.guests, id)
		end
	end
	local Wild = ctx:Get("Wild")
	for id, row in rows do
		local critter = Wild:Body(row.key)
		local view = self.guests[id]
		if not critter or not critter.place then
			if view then
				view.case:Show(false)
			end
			continue
		end
		if not view then
			local case = ctx:Get("Folk"):Thing("chords/suitcase", Workspace, { shadow = true })
			view = { things = { case }, case = case, did = row.did }
			self.guests[id] = view
		end
		view.case:Show(true)
		if view.did ~= row.did then
			view.did, view.pop = row.did, 1
			ctx.Stage.Fx:Burst(
				if row.did >= Rules.THINGS then "confetti" else "stars",
				critter.place.Position + V3(0, critter.height, 0),
				{ size = 1.6 }
			)
		end
		view.pop = math.max(0, (view.pop or 0) - dt * 1.5)
		-- On its back, larger than itself; fuller with everything it has seen.
		local back = critter:Local("back").Position
		local sway = 0.09 * math.sin(self.time * 7)
		view.case:At(
			critter.place
				* CFrame.new(back)
				* CFrame.Angles(0, math.pi / 2, sway)
				* CFrame.new(0, 0.1 * view.pop, 0),
			critter.height * (0.3 + 0.03 * row.did + 0.08 * view.pop)
		)
	end
end

return Exchange
