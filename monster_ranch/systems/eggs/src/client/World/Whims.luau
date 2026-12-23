--[[
	Whims: what a shell that waits comes up with. Only while nobody taps: the first tap ends it, and the egg sits again.

		local whim = Whims.new(ctx, { egg, seat, cradle, crew, world, side }, which)      which: one of Whims.LIST
		whim:Step(dt) -> boolean      false: it is over
		whim:Stop()                   the egg is back in the straw

	  sneeze   it holds its breath, swells, and sneezes the feathers out of the nest
	  roll     it hops out and rolls away; the nearest pet runs after it and shoves it home (nobody there: it comes back by itself)
	  hum      it hums the first bars of the song of its world and bobs along, and whoever stands around dances
	  dream    it is asleep and dreams aloud, in pictures: of stars, of dinner, of flying

	None of them says anything about who is in there: that is for the odds, and they are on the card.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)

type Any = any

local Whims = {}
Whims.__index = Whims

Whims.LIST = { "sneeze", "roll", "hum", "dream" }

-- The songs of the worlds as a child would hum them: eighths, semitones above C5, on the five tones that fit every chord.
local REST = 99
local HUMS = {
	toon = { 0, REST, 0, 2, 4, REST, 7, REST, 4, REST, 0, REST, -5 },
	jelly = { -5, REST, REST, 4, REST, REST, 2, REST, 0, REST, REST, 4 },
	clay = { -3, REST, 4, REST, REST, 2, 0, -3, 2, REST, -3, REST, -5 },
	plush = { 4, REST, 7, REST, 0, REST, REST, REST, 2, REST, 7, REST, -3 },
	foil = { -3, 0, 4, 9, REST, 7, 4, REST, 4, REST, 2, 0, -3 },
	painted = { 7, REST, REST, 4, REST, 2, 4, REST, -3, REST, REST, REST, -5 },
	film = { 4, 7, 0, 4, 7, REST, 4, 0, REST, REST, 4, 7, 0 },
	fluff = { 0, REST, REST, REST, -3, REST, 0, REST, 4, REST, REST, REST, 0 },
	moon = { 0, REST, REST, REST, 7, REST, REST, REST, 9, REST, REST, 4, 2 },
}
local EIGHTH = 0.24
local C5 = 72
local DREAMS = { "star", "bowl", "rocket", "bubble", "heart" }

local function smooth(u: number): number
	return u * u * (3 - 2 * u)
end

function Whims.new(ctx: Any, show: Any, which: string): Any
	local self: Any = setmetatable({ _ctx = ctx, _show = show, _time = 0, _step = 0, Which = which }, Whims)
	if which == "roll" then
		local cradle = show.cradle
		local seat = show.seat.Position
		local flat = cradle * CFrame.new(show.side * 5.2, 0, -2.2)
		self._from = seat
		self._to = Vector3.new(flat.X, cradle.Y + show.egg.Studs / 2, flat.Z)
		self._phase = "out"
		self._axis = Vector3.new(0, 1, 0):Cross((self._to - seat) * Vector3.new(1, 0, 1)).Unit
	end
	return self
end

-- ─── Sneeze ─────────────────────────────────────────────────────────────────────────

local Plays: { [string]: (Any, number) -> boolean } = {}

function Plays.sneeze(self: Any, _: number): boolean
	local egg, time = self._show.egg, self._time
	local Stage = self._ctx.Stage
	if time < 1 then
		-- Ah ... aah ... aaah
		local breath = time // 0.34
		if breath >= self._step then
			self._step = breath + 1
			egg:Squash(1.3 + 0.7 * breath)
			Stage.Sound:Play("sniff", { at = egg.Host, pitch = 1.3 + 0.15 * breath, volume = 0.6 })
		end
		egg:Shake(0.16 * time)
	elseif self._step < 9 then
		self._step = 9
		egg:Shake(0)
		egg:Hop(1.05)
		egg:Kick(1.5)
		egg:Squash(-4)
		Stage.Sound:Play("sneeze", { at = egg.Host, pitch = 1.5 })
		Stage.Fx:Burst("feathers", self._show.seat.Position + Vector3.yAxis, { size = 1.1, count = 1.4 })
		Stage.Fx:Burst("dust", self._show.seat.Position, { size = 0.9 })
		self._show.crew:Startle(1)
	elseif time > 1.9 and self._step < 10 then
		self._step = 10
		egg:Kick(0.5)
		Stage.Sound:Play("giggle", { at = egg.Host, pitch = 1.5, volume = 0.6 })
	end
	return time < 2.5
end

-- ─── Roll away ──────────────────────────────────────────────────────────────────────

-- Along the way with one high hop over the edge of the nest and a small one on the grass.
function Plays.roll(self: Any, dt: number): boolean
	local show = self._show
	local egg = show.egg
	local Stage = self._ctx.Stage
	local phase = self._phase
	local function put(u: number)
		local flat = self._from:Lerp(self._to, u)
		local hop = if u < 0.55 then u / 0.55 else (u - 0.55) / 0.45
		local high = if u < 0.55 then 2.2 else 0.8
		local floor = math.max(self._to.Y, self._from.Y + (self._to.Y - self._from.Y) * math.min(1, u / 0.55))
		egg:Place(
			CFrame.new(flat.X, floor + high * 4 * hop * (1 - hop), flat.Z)
				* CFrame.fromAxisAngle(self._axis, u * 2 * math.pi)
				* show.seat.Rotation
		)
	end
	if phase == "out" then
		if self._step == 0 then
			self._step = 1
			Stage.Sound:Play("roll", { at = egg.Host, volume = 0.7 })
			Stage.Fx:Burst("feathers", show.seat.Position, { size = 0.6, count = 0.6 })
		end
		local u = math.min(1, self._time / 1)
		put(1 - (1 - u) ^ 1.5)
		if u >= 1 then
			self._phase, self._wait = "caught", 0
			egg:Kick(1.2)
			self._body = show.crew:Fetch(self._to)
		end
	elseif phase == "caught" then
		self._wait += dt
		local body = self._body
		local there = false
		if body and not body.gone then
			local way = (body.place.Position - self._to) * Vector3.new(1, 0, 1)
			there = way.Magnitude < 2.2 + 0.6 * body.height
		end
		-- She is here, or nobody comes: it looks around, and is ashamed.
		if (there and self._wait > 0.3) or self._wait > (if body then 2.6 else 1) then
			self._phase, self._wait = "back", 0
			if there then
				body:Do("shove")
				Stage.Fx:Burst("hearts", body:Anchor("head"), { size = 0.6 })
			end
			Stage.Sound:Play("squeak", { at = egg.Host, pitch = 1.4 })
			egg:Squash(-2)
		end
	else
		self._wait += dt
		local u = math.clamp((self._wait - 0.3) / 0.9, 0, 1)
		put(1 - smooth(u))
		if u >= 1 then
			egg:Place(show.seat)
			egg:Squash(-2.5)
			Stage.Sound:Play("rustle", { at = egg.Host })
			Stage.Fx:Burst("feathers", show.seat.Position, { size = 0.6, count = 0.7 })
			return false
		end
	end
	return true
end

-- ─── Hum ────────────────────────────────────────────────────────────────────────────

function Plays.hum(self: Any, _: number): boolean
	local show = self._show
	local tune = HUMS[show.world] or HUMS.toon
	local step = self._time // EIGHTH + 1
	if step ~= self._step then
		self._step = step
		local note = tune[step]
		if note and note ~= REST then
			local Stage = self._ctx.Stage
			local rest = 1
			while tune[step + rest] == REST do
				rest += 1
			end
			Stage.Band:Hit("hum", {
				midi = C5 + note + Stage.Band:Key(),
				length = math.min(rest, 3) * EIGHTH * 0.9,
				gain = 1.6,
			})
			show.egg:Hop(0.22 + 0.012 * (note + 5))
			show.egg:Kick(0.3, if step % 4 < 2 then math.pi / 2 else -math.pi / 2)
			Stage.Fx:Burst("sparkle", show.egg.Host.Position + Vector3.yAxis * show.egg.Studs * 0.6, {
				size = 0.5,
				count = 0.4,
			})
		end
		if step == 3 then
			show.crew:Dance()
		end
	end
	return step <= #tune + 2
end

-- ─── Dream ──────────────────────────────────────────────────────────────────────────

function Plays.dream(self: Any, _: number): boolean
	local ctx, egg = self._ctx, self._show.egg
	local UI = ctx.UI
	if self._step == 0 then
		self._step = 1
		local first = math.random(#DREAMS)
		local picture = Live.Value(1)
		self._picture = picture
		local _, free = Live.Scope(function()
			UI.Bubble({
				At = egg.Host,
				Side = "right", -- above it is the counter
				Up = egg.Studs * 0.3,
				Kind = "paper",
				Size = Vector2.new(74, 66),
				Wants = true,
				Children = {
					function()
						local which = DREAMS[(first + picture()) % #DREAMS + 1]
						return UI.Icon(which, {
							Name = "Dream_" .. which,
							Size = 46,
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromScale(0.5, 0.5),
						})
					end,
				},
			})
		end)
		self._free = free
		ctx.Stage.Sound:Play("snore", { at = egg.Host, pitch = 1.7, volume = 0.6 })
		ctx.Stage.Fx:Burst("zzz", egg.Host, { size = 0.7 })
	end
	local at = self._time // 1.05 + 1
	if at ~= self._step and at <= 3 then
		self._step = at
		self._picture(at)
		egg:Squash(1.4)
		egg:Kick(0.4)
		ctx.Stage.Sound:Play("bubble", { at = egg.Host, pitch = 1 + 0.12 * at, volume = 0.6 })
	end
	return self._time < 3.2
end

-- ─── ────────────────────────────────────────────────────────────────────────────────

function Whims:Step(dt: number): boolean
	self._time += dt
	return Plays[self.Which](self, dt)
end

function Whims:Stop()
	if self._free then
		if self._time < 3.2 then
			self._ctx.Stage.Sound:Play("pop", { at = self._show.egg.Host, pitch = 1.3 })
		end
		self._free()
		self._free = nil
	end
	local egg = self._show.egg
	egg:Shake(0)
	if self._phase and (egg.Host.Position - self._show.seat.Position).Magnitude > 0.5 then
		-- Tapped on its way: home in a puff.
		self._ctx.Stage.Fx:Burst("poof", egg.Host.Position, { size = 0.8 })
	end
	egg:Place(self._show.seat)
	if self._body then
		self._show.crew:Calm(self._body)
		self._body = nil
	end
end

return Whims
