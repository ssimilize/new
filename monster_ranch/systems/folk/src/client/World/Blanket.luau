--[[
	Blanket: two friends sit down and swap. Mine lies on my cushion, theirs on the other one: living bodies, exactly what the server
	has. Below: all of mine to choose from, a hand to shake that fills while we look, and a cross that ends it with nothing lost.

		local blanket = Blanket.new(ctx, ask)      ask(action, args) -> answer | nil
		blanket:Row(session.Folk.swap)             blanket:Asked(session.Folk.asked)
		blanket:Step(dt)      blanket:Open() -> is it out?      blanket:Swapped(event)      blanket:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)
local Lines = require(ReplicatedStorage.Content.Lines)
local Config = require(ReplicatedStorage.Systems.Folk.Config).SWAP

local Me = require(script.Parent.Me)
local Thing = require(script.Parent.Thing)

type Any = any

local Blanket = {}
Blanket.__index = Blanket

local SEAT = 4.4 -- studs from the middle to each cushion
local BODY = 3.2 -- studs of a body on it
local CARD, WIDE = 44, 190 -- points of the tray: a thumb, and the room between two thumbs

function Blanket.new(ctx: Any, ask: (string, any) -> any): Any
	return setmetatable({
		_ctx = ctx,
		_ask = ask,
		_row = nil,
		_bodies = {}, -- mine, theirs = { key, critter, host }
		_time = 0,
		_state = Live.Value(nil :: any),
		_share = Live.Value(0),
	}, Blanket) :: Any
end

function Blanket:Open(): boolean
	return self._row ~= nil
end

local function same(a: any, b: any): boolean
	return a ~= nil
		and b ~= nil
		and a.id == b.id
		and a.line == b.line
		and a.stuff == b.stuff
		and a.coat == b.coat
end

function Blanket:_seat(which: string): CFrame
	local row = self._row
	local side = if (which == "mine") == row.first then -1 else 1
	return self._place
		* CFrame.new(side * SEAT, 1.25, 0)
		* CFrame.Angles(0, -side * math.rad(62) + math.pi, 0)
end

function Blanket:_body(which: string, body: any)
	local ctx = self._ctx
	local was = self._bodies[which]
	if was and same(was.body, body or nil) then
		return
	end
	if was then
		ctx.Stage.Fx:Burst("poof", was.critter.place.Position + Vector3.yAxis, { size = 0.7 })
		was.critter:Destroy()
		self._bodies[which] = nil
	end
	if not body then
		return
	end
	local place = self:_seat(which)
	local critter = ctx.Critters.New({
		line = body.line,
		form = 1,
		size = BODY,
		coat = body.coat or nil,
		stuff = body.stuff,
		own = true,
		still = true,
	})
	critter:Place(place)
	critter:Squash(-5)
	critter:Mood(if which == "theirs" then "curious" else "happy")
	critter:LookAt(function()
		local feet = Me.feet(ctx)
		return if feet and which == "theirs" then feet.Position + Vector3.new(0, 4, 0) else nil
	end)
	ctx.Stage.Sound:Play("pop", { at = place.Position, pitch = 1.2 })
	ctx.Stage.Fx:Burst("hearts", place.Position + Vector3.new(0, 3, 0), { size = 0.5 })
	self._bodies[which] = { body = body, critter = critter }
end

-- ─── The tray ────────────────────────────────────────────────────────────────────────

function Blanket:_tray()
	local ctx = self._ctx
	local UI, state = ctx.UI, self._state
	local function list(): { any }
		local rows = {}
		for id, row in ctx.Store:Get("profile.Friends.monsters") or {} do
			if row.way ~= "mama" then
				table.insert(
					rows,
					{ id = id, line = row.line, stuff = row.stuff, coat = row.coat, at = row.at or 0 }
				)
			end
		end
		table.sort(rows, function(a, b)
			return if a.at == b.at then a.id < b.id else a.at > b.at
		end)
		return rows
	end
	local items = Live.Value(list())
	self._stopStore = ctx.Store:Watch("profile.Friends.monsters", function()
		items(list())
	end)
	local function mine(): any
		local row = state()
		return row and row.mine
	end
	-- What we swapped today can be swapped back: the newest one with the friend who sits here.
	local function back(): number?
		local row = self._row
		for n, one in ctx.Store:Get("profile.Folk.swaps") or {} do
			if row and one.user == row.user and not one.back and ctx:Now() - one.at < Config.BACK then
				return n
			end
		end
		return nil
	end
	-- One tray of the screen, 190 wide: my own as felt pieces, and below them the cross, the way back and the hand.
	local Hud = ctx:Get("Hud")
	local Kit = Hud and Hud.Kit
	local function button(name: string, icon: string, order: number, act: () -> (), fill: any): any
		return (if Kit then Kit.Button else UI.Round)({
			Name = name,
			Icon = icon,
			Size = CARD,
			LayoutOrder = order,
			Tone = if fill then "main" else "soft",
			Fill = fill,
			Do = act,
		})
	end
	local function card(one: () -> any): any
		local id = one().id
		local function lies(): boolean
			local now = mine()
			return now ~= nil and now ~= false and now.id == id
		end
		local function act()
			self._ask("Put", { id = if Live.Untrack(lies) then "none" else id })
		end
		if not Kit then
			return UI.Round({ Name = "Swap_" .. id, Icon = "paw", Size = CARD, Do = act })
		end
		return Kit.Button({
			Name = "Swap_" .. id,
			Size = CARD,
			Do = act,
			Tone = function()
				return if lies() then "main" else "soft"
			end,
			Children = {
				Kit.Outline({
					Line = one().line,
					Form = 1,
					Size = CARD - 8,
					State = "now",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					ZIndex = 3,
				}),
			},
		})
	end
	local function build(): any
		return UI.Make("Frame", {
			Name = "Swap",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(WIDE, CARD * 2 + 10),
			Children = {
				UI.Make("ScrollingFrame", {
					Name = "Mine",
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.fromOffset(WIDE, CARD + 4),
					CanvasSize = function()
						return UDim2.fromOffset(#items() * (CARD + 4), 0)
					end,
					ScrollBarThickness = 0,
					ScrollingDirection = Enum.ScrollingDirection.X,
					Children = {
						UI.List({
							Items = items,
							Key = function(one)
								return one.id
							end,
							Across = true,
							Cell = Vector2.new(CARD, CARD),
							Gap = 4,
							Build = card,
						}),
					},
				}),
				UI.Row({
					Gap = 28,
					Size = UDim2.fromOffset(WIDE, CARD),
					Position = UDim2.fromOffset(0, CARD + 8),
					Align = "center",
					Children = {
						button("SwapLeave", "cross", 1, function()
							self._ask("Leave", {})
						end),
						button("SwapShake", "hand", 3, function()
							self._ask("Shake", {})
						end, self._share),
						if back()
							then button("SwapBack", "arrowLeft", 2, function()
								local n = back()
								if n then
									self._ask("Return", { n = n })
								end
							end)
							else nil,
					},
				}),
			},
		})
	end
	self._tray_ = if Hud
		then Hud:Put("tray", build)
		else UI.Hud:Add({
			id = "folk_swap",
			slot = "bottom",
			order = 0,
			modes = { "ranch" },
			build = build,
		})
end

function Blanket:Row(row: any)
	row = row or nil
	local ctx = self._ctx
	if row and not self._row then
		self._row = row
		local floor = Me.floor(ctx, row.x, row.z)
		self._place = CFrame.new(row.x, floor, row.z) * CFrame.Angles(0, row.turn, 0)
		self._cloth = Thing.new(ctx.World.Kit, "folk/blanket", workspace, { shadow = true })
		self._time = 0
		ctx.Stage.Sound:Play("rustle", { at = self._place.Position })
		self:_tray()
	elseif not row and self._row then
		self:_away()
	end
	self._row = row
	self._state(row)
	if row then
		self:_body("mine", row.mine)
		self:_body("theirs", row.theirs)
		self:_raised(row)
	end
end

-- A hand over the one whose owner has agreed.
function Blanket:_raised(row: Any)
	for which, ready in { mine = row.ready, theirs = row.theirReady } do
		local name = "_hand_" .. which
		if ready and not self[name] then
			local UI = self._ctx.UI
			local at = self:_seat(which)
			self[name] = UI.Mount(nil, function()
				return UI.Bubble({
					At = at.Position + Vector3.new(0, BODY + 1, 0),
					Up = 0.5,
					Size = Vector2.new(58, 54),
					Children = { UI.Icon("hand", { Size = 34 }) },
				})
			end)
			self._ctx.Stage.Sound:Play("heart", { at = at.Position, pitch = 1.2 })
		elseif not ready and self[name] then
			self[name]()
			self[name] = nil
		end
	end
end

function Blanket:_away()
	self:_raised({})
	self:_body("mine", nil)
	self:_body("theirs", nil)
	if self._cloth then
		self._cloth:Destroy()
		self._cloth = nil
	end
	if self._tray_ then
		self._tray_()
		self._tray_ = nil
	end
	if self._stopStore then
		self._stopStore:Disconnect()
		self._stopStore = nil
	end
end

function Blanket:Swapped(event: Any)
	local ctx = self._ctx
	local at = if self._place then self._place.Position + Vector3.new(0, 3, 0) else nil
	if at then
		ctx.Stage.Fx:Burst("confetti", at, { size = 1.4 })
	end
	if event.got then
		ctx.Stage.Sound:Voice(event.got.line, "happy", { kg = 3, at = at })
		local line = Lines.ById[event.got.line]
		local hero = Me.hero(ctx)
		if hero then
			hero:Feel("love")
		end
		ctx.UI.Toast({
			Text = { "%s is with you now.", line.name or event.got.line },
			Icon = "heart",
			Kind = "good",
		})
	else
		ctx.UI.Toast({ Text = "What a present!", Icon = "gift", Kind = "good" })
	end
end

function Blanket:Step(dt: number)
	local row = self._row
	if not row then
		return
	end
	self._time += dt
	local u = math.clamp(self._time / 0.4, 0, 1)
	local wide = 1 - (1 - u) ^ 3
	self._cloth:At(self._place, 1, Vector3.new(math.max(0.05, wide), 1, math.max(0.05, wide)))
	local left = row.opens - self._ctx:Now()
	self._share(if row.mine or row.theirs then math.clamp(1 - left / Config.LOOK, 0, 1) else 0)
end

function Blanket:Destroy()
	if self._row then
		self:Row(nil)
	end
end

return Blanket
