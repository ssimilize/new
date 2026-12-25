--[[
	Beside: another player near me. One prompt, her own face; a tap opens the tray with what we can do together: gift (swap), ring (a play
	fight), saddle (up behind her), ear (hide her). When she asks me, the same picture hangs over her, and in the tray lies a cross beside
	it (design/wild/HANDS.md 4).

		local beside = Beside.new(ctx, { offer, ask })        offer(id, what | nil), ask(action, args) -> answer | nil: those of the client
		beside:Asked(row | nil)       session.Folk.asked = { user, kind, till, cup? }
		beside:Step(feet, busy)       busy: a ring, the blanket            beside:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Live = require(ReplicatedStorage.Packages.Live)

local Face = require(script.Parent.Face)
local Me = require(script.Parent.Me)

type Any = any

local Beside = {}
Beside.__index = Beside

local FLAT = Vector3.new(1, 0, 1)
local NEAR, FAR = 18, 30 -- studs: the prompt comes; the tray goes
local CARD, GAP = 44, 4
local ORDER, ASKS = 31, 50 -- above eggs and lanterns, below a villager with a wish; whoever asks comes first
local CUP = 3 -- Big for both in a play fight
local PICTURE = { swap = "gift", ring = "ring", ride = "arrowUp" }
local CALLS = 72 -- studs: whoever asks may stand so far away: at the foot of a hill that carries me

function Beside.new(ctx: Any, how: Any): Any
	return setmetatable({
		_ctx = ctx,
		_offer = how.offer,
		_ask = how.ask,
		_who = nil, -- the player the prompt hangs over
		_open = nil, -- the player the tray is about
	}, Beside) :: Any
end

function Beside:_yes(row: Any)
	local ctx = self._ctx
	ctx.Stage.Sound:Play("pop", {})
	if row.kind == "ring" then
		local Ring = ctx:Get("Ring")
		if Ring then
			task.spawn(function()
				Ring:Ask(row.user, row.cup or CUP) -- she has asked me the same: that is a yes
			end)
		end
	elseif row.kind == "ride" then
		local Mount = ctx:Get("Mount")
		if Mount then
			Mount:Lift(row.user) -- up behind me; it says Folk:Said
		end
	else
		self._ask("Offer", { user = row.user })
	end
end

-- What we can do together: { name, icon, fn }, at most four.
function Beside:_deeds(user: number): { Any }
	local ctx = self._ctx
	local Ring, Mount, Hud = ctx:Get("Ring"), ctx:Get("Mount"), ctx:Get("Hud")
	local list = {
		{
			name = "BesideSwap",
			icon = "gift",
			fn = function()
				local answer = self._ask("Offer", { user = user })
				if answer and not answer.swap then
					ctx.UI.Toast({ Text = "You sent it. Wait for an answer.", Icon = "gift" })
				end
			end,
		},
	}
	if Ring and Ring.Ask then
		table.insert(list, {
			name = "BesideRing",
			icon = "ring",
			fn = function()
				local ok, why = Ring:Ask(user, CUP)
				ctx.UI.Toast({
					Text = if ok
						then "You sent it. Wait for an answer."
						else type(why) == "string" and why or "Not just now.",
					Icon = "ring",
				})
			end,
		})
	end
	local riders = ctx.Store:Get("global.Mount.riders")
	local hers = riders and riders["u" .. user]
	if Mount and Mount.Down and hers and hers.behind == ctx.Player.UserId then -- she sits behind me: she may slide down
		table.insert(list, {
			name = "BesideDown",
			icon = "arrowDown",
			fn = function()
				Mount:Down(user)
			end,
		})
	elseif Mount and Mount.Climb and Mount.Carries and Mount:Carries(user) then
		table.insert(list, {
			name = "BesideSaddle",
			icon = "arrowUp",
			fn = function()
				Mount:Climb(user)
			end,
		})
	end
	if Hud and Hud.Hide then
		table.insert(list, {
			name = "BesideHide",
			icon = "mute",
			fn = function()
				Hud:Hide(user)
			end,
		})
	end
	return list
end

function Beside:_shut()
	self._open = nil
	if self._tray then
		self._tray()
		self._tray = nil
	end
end

-- Her face, and beside it what a finger can choose.
function Beside:_show(player: Any, deeds: { Any }, back: (() -> ())?)
	self:_shut()
	self._open = player
	local ctx = self._ctx
	local UI, Hud = ctx.UI, ctx:Get("Hud")
	local Kit = Hud and Hud.Kit
	local wide = #deeds * (CARD + GAP) - GAP
	local function build(): any
		local row = {}
		for index, deed in deeds do
			row[index] = (if Kit then Kit.Button else UI.Round)({
				Name = deed.name,
				Icon = deed.icon,
				Size = CARD,
				LayoutOrder = index,
				Tone = if deed.soft then "soft" else "main",
				Do = function()
					self:_shut()
					task.spawn(deed.fn)
				end,
			})
		end
		return UI.Make("Frame", {
			Name = "Beside",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(wide, CARD * 2 + 6),
			Children = {
				UI.Make("Frame", {
					Name = "Her",
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.fromScale(0.5, 0),
					Size = UDim2.fromOffset(CARD, CARD),
					Children = { Face.of(ctx, player.UserId, { Size = CARD }) },
				}),
				UI.Row({
					Gap = GAP,
					Size = UDim2.fromOffset(wide, CARD),
					Position = UDim2.fromOffset(0, CARD + 6),
					Children = row,
				}),
			},
		})
	end
	self._tray = if Hud
		then Hud:Put("tray", build, {
			Back = back or function()
				self:_shut()
			end,
		})
		else UI.Hud:Add({
			id = "folk_beside",
			slot = "bottom",
			order = 0,
			modes = { "ranch" },
			build = build,
		})
end

function Beside:Asked(row: any)
	row = row or nil
	local was = self._asked
	if row == was then
		return
	end
	self._asked = row
	self._offer("player", nil) -- another picture
	if was and self._open and self._open.UserId == was.user then
		self:_shut()
	end
	local player = row and Players:GetPlayerByUserId(row.user)
	if not player or self._busy then
		return
	end
	self._ctx.Stage.Sound:Play("asks", {})
	local function no()
		self:_shut()
		task.spawn(self._ask, "Wave", {})
	end
	self:_show(player, {
		{
			name = "BesideYes",
			icon = PICTURE[row.kind] or "gift",
			fn = function()
				self:_yes(row)
			end,
		},
		{ name = "BesideNo", icon = "cross", soft = true, fn = no },
	}, no)
end

function Beside:_nearest(feet: Vector3): (Any, number)
	local ctx, asked = self._ctx, self._asked
	local Hud = ctx:Get("Hud")
	local best, away = nil, NEAR
	for _, player in Players:GetPlayers() do
		if player == ctx.Player or Hud and Hud.Hidden and Hud:Hidden(ctx.Player, player) then
			continue
		end
		local place = Me.feet(ctx, player.UserId)
		local far = if place then ((place.Position - feet) * FLAT).Magnitude else math.huge
		if asked and asked.user == player.UserId then
			far -= CALLS
		end
		if far < away then
			best, away = player, far
		end
	end
	return best, away
end

function Beside:_far(player: Any, feet: Vector3): boolean
	local place = player.Parent and Me.feet(self._ctx, player.UserId)
	local asked = self._asked
	local reach = if asked and asked.user == player.UserId then CALLS else FAR
	return not place or ((place.Position - feet) * FLAT).Magnitude > reach
end

function Beside:Step(feet: Vector3, busy: boolean)
	self._busy = busy
	if self._open and (busy or self:_far(self._open, feet)) then
		self:_shut()
	end
	local best = self:_nearest(feet)
	if self._who ~= best then
		self._offer("player", nil)
		self._who = best
	end
	local asked = self._asked
	local asks = asked and best and asked.user == best.UserId
	self._offer("player", best and not busy and {
		icon = if asks then PICTURE[asked.kind] or "gift" else "friends",
		-- The glass draws this one instead of the icon: her own face.
		art = if asks
			then nil
			else function(side: number)
				return Face.of(self._ctx, best.UserId, { Size = side })
			end,
		size = 4,
		order = if asks then ASKS else ORDER,
		at = function()
			local place = Me.feet(self._ctx, best.UserId)
			return place and place.Position + Vector3.new(0, 4, 0)
		end,
		fn = function()
			if asks then
				self:_shut()
				self:_yes(asked)
			elseif self._open == best then
				self:_shut()
			else
				self._ctx.Stage.Sound:Play("rustle", {})
				self:_show(
					best,
					Live.Untrack(function()
						return self:_deeds(best.UserId)
					end)
				)
			end
		end,
	} or nil)
end

function Beside:Destroy()
	self:_shut()
	self._offer("player", nil)
end

return Beside
