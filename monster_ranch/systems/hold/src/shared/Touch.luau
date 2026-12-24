--!strict
--[[
	Touch: the eight games of holding it, as a pure machine. One finger, no words: its body asks, the finger answers.

		local s = Touch.new("rub", seed, begun?)     begun = so much of it is done already: it comes to be held by itself
		Touch.step(s, dt, touch)       touch = { down, x, y }: on its body, 0, 0 the middle of its belly, y = 1 the top of its head
		Touch.auto(s) -> touch         what would be right now: the hand that shows it, specs, films
		Touch.share(s) -> 0..100       how much of it was held right

	s.full    0 to 1; at 1 it is over        s.right   0 to 1, how right it is just now (smooth): eyes shut, purr, colour
	s.ask     { x, y, on }                   where its body wants the hand, and whether it wants one now
	s.wrong   counts what it did not like    s.hit     counts the good moments: a thump, a giggle, a "whee"
	s.lift, s.tilt                           how high it is held, how far it hangs to a side (-1 to 1)

	It is certain: after SLOW seconds it helps along by itself, and MOST seconds are the longest it can take.
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

export type Touch = { down: boolean, x: number, y: number }

local NEED = 5 -- seconds of right touch
local SLOW, MOST = 9, 20

local Touch = { NEED = NEED, SLOW = SLOW, MOST = MOST }

local abs, sin, min, max, clamp, exp = math.abs, math.sin, math.min, math.max, math.clamp, math.exp

local function near(s: any, x: number, y: number, reach: number): boolean
	return (s.x - x) ^ 2 + (s.y - y) ^ 2 <= reach * reach
end

local function no(s: any, rest: number?)
	if s.t >= s.rest then
		s.wrong += 1
		s.rest = s.t + (rest or 0.6)
	end
end

-- Its places: tickled here, scratched there. Never the same twice.
local function another(s: any, places: { { number } })
	local n = s.rng:Int(1, #places - 1)
	s.place = if n >= s.place then n + 1 else n
	local at = places[s.place]
	s.ask.x, s.ask.y = at[1], at[2]
end

local EARS = { { -0.42, 0.72 }, { 0.42, 0.72 }, { 0, 0.32 } }
local SPOTS = { { 0, 0.05 }, { -0.36, 0.3 }, { 0.36, 0.3 }, { -0.28, -0.62 }, { 0.28, -0.62 } }

-- on = it wants the hand now; flip = when that changes. For the two that listen to each other.
local function turns(s: any, first: () -> number, second: () -> number)
	if s.t >= s.flip then
		s.ask.on = not s.ask.on
		s.flip = s.t + (if s.ask.on then first() else second())
	end
end

-- Each: begin(s), step(s, dt) -> how good this frame was (0 to 1, more for a single good moment), auto(s) -> x, y, down
local Games: { [string]: any } = {
	rub = {
		begin = function(s)
			s.ask.x, s.ask.y = 0, -0.1
		end,
		step = function(s)
			if not s.down or abs(s.x) > 0.62 or abs(s.y + 0.1) > 0.5 then
				return 0
			elseif s.speed > 7 then
				no(s)
				return 0
			end
			return clamp((s.speed - 0.3) / 0.5, 0, 1)
		end,
		auto = function(s)
			return sin(s.t * 6) * 0.34, -0.1, true
		end,
	},
	scratch = {
		begin = function(s)
			s.at = 0.36
			another(s, EARS)
		end,
		step = function(s)
			if not s.down or not near(s, s.ask.x, s.ask.y, 0.36) then
				return 0
			end
			if s.full > s.at then -- now the other ear
				s.at += 0.32
				s.hit += 1
				another(s, EARS)
				return 0
			end
			return clamp((s.speed - 0.4) / 0.6, 0, 1)
		end,
		auto = function(s)
			return s.ask.x + sin(s.t * 17) * 0.1, s.ask.y, true
		end,
	},
	rock = {
		begin = function(s)
			s.turned, s.way = 0, 0
		end,
		step = function(s, dt)
			local want = if s.down then clamp(s.x, -1, 1) else 0
			s.tilt += (want - s.tilt) * (1 - exp(-dt * 7))
			if not s.down then
				return 0
			end
			local way = if s.vx > 0.15 then 1 elseif s.vx < -0.15 then -1 else 0
			if way ~= 0 and way ~= s.way then
				if s.t - s.turned < 0.32 and s.way ~= 0 then
					no(s) -- dizzy
				else
					s.hit += 1
				end
				s.way, s.turned = way, s.t
			end
			if s.t < s.rest or s.t - s.turned > 1.9 then
				return 0
			end
			return if s.speed < 3.4 then clamp((s.speed - 0.1) / 0.35, 0, 1) else 0
		end,
		auto = function(s)
			return sin(s.t * 2.9) * 0.7, 0, true
		end,
	},
	lift = {
		begin = function(s)
			s.ask.y, s.kept = 1, 0
		end,
		step = function(s, dt)
			local want = if s.down then clamp(s.y - s.y0, 0, 1) else 0
			s.lift += (want - s.lift) * (1 - exp(-dt * 9))
			local there = if s.ask.y == 1 then s.lift > 0.78 else s.lift < 0.25
			if not there or not s.down then
				return 0
			end
			if s.kept == 0 then
				s.hit += 1
			end
			s.kept += dt
			if s.kept > (if s.ask.y == 1 then 1.3 else 0.35) then
				s.ask.y, s.kept = 1 - s.ask.y, 0
			end
			return 1
		end,
		auto = function(s)
			return 0, s.y0 + s.ask.y, true
		end,
	},
	still = {
		step = function(s)
			if not s.down or not near(s, 0, 0.1, 1.1) then
				return 0
			elseif s.speed > 0.9 then
				no(s, 0.8)
			end
			return if s.t < s.rest then 0 else 1 - clamp((s.speed - 0.25) / 0.65, 0, 1)
		end,
		auto = function()
			return 0, 0.1, true
		end,
	},
	tickle = {
		begin = function(s)
			another(s, SPOTS)
		end,
		step = function(s)
			if not s.tapped then
				return 0
			elseif not near(s, s.ask.x, s.ask.y, 0.42) then
				no(s, 0.2)
				return 0
			end
			s.hit += 1
			another(s, SPOTS)
			return -1 -- a good moment, not a length of time
		end,
		auto = function(s)
			return s.ask.x, s.ask.y, s.t % 0.5 < 0.12
		end,
	},
	-- It opens its mouth and hums: hum along. It breathes: breathe too.
	hum = {
		begin = function(s)
			s.ask.on, s.flip = false, 0.7
		end,
		step = function(s)
			turns(s, function()
				return 1.5
			end, function()
				return 0.8
			end)
			local late = s.t < s.flip - (if s.ask.on then 1.5 else 0.8) + 0.22
			if s.ask.on then
				return if s.down and not s.sulk then 1.6 else 0
			elseif s.down and not late then
				no(s)
				s.sulk = true -- until the hand has gone away
			end
			return 0
		end,
		auto = function(s)
			return 0, 0.1, s.ask.on
		end,
	},
	-- It peeps through its paws: hands off. It looks away: a little closer.
	look = {
		begin = function(s)
			s.ask.on, s.flip = false, 0.9
		end,
		step = function(s)
			local was = s.ask.on
			turns(s, function()
				return 1.1 + s.rng:Next() * 1.1
			end, function()
				return 0.7 + s.rng:Next() * 0.6
			end)
			if was and not s.ask.on then
				s.seen = s.t + 0.35 -- nobody is quicker than that
			end
			if s.ask.on then
				return if s.down and not s.sulk then 1.5 else 0
			elseif s.down and s.t > (s.seen or 0) then
				no(s, 0.9)
				s.sulk = true
			end
			return 0
		end,
		auto = function(s)
			return 0, 0.1, s.ask.on
		end,
	},
}
Touch.Games = Games

function Touch.new(game: string, seed: number, begun: number?): any
	assert(Games[game], "Touch: there is no game called " .. tostring(game))
	local s = {
		game = game,
		rng = Rng.new(seed),
		t = 0,
		full = begun or 0,
		good = begun or 0,
		right = 0,
		wrong = 0,
		hit = 0,
		rest = 0,
		sulk = false,
		place = 1,
		ask = { x = 0, y = 0.1, on = true },
		lift = 0,
		tilt = 0,
		down = false,
		tapped = false,
		x = 0,
		y = 0,
		y0 = 0, -- where the finger came down
		vx = 0,
		speed = 0,
	}
	if Games[game].begin then
		Games[game].begin(s)
	end
	return s
end

function Touch.step(s: any, dt: number, touch: Touch)
	if s.full >= 1 or dt <= 0 then
		return
	end
	s.t += dt
	s.tapped = touch.down and not s.down
	if s.tapped then
		s.x, s.y, s.y0, s.vx, s.speed = touch.x, touch.y, touch.y, 0, 0
	elseif touch.down then
		local soft = 1 - exp(-dt * 12)
		local vx, vy = (touch.x - s.x) / dt, (touch.y - s.y) / dt
		s.vx += (vx - s.vx) * soft
		s.speed += (math.sqrt(vx * vx + vy * vy) - s.speed) * soft
		s.x, s.y = touch.x, touch.y
	else
		s.vx, s.speed = 0, 0
	end
	s.down = touch.down
	s.sulk = s.sulk and s.down
	local good = Games[s.game].step(s, dt)
	local gain = if good < 0 then 0.13 else good * dt / NEED
	s.good += gain
	-- Whoever does not find it out is helped: it takes the hand and puts it there.
	local help = if s.t > SLOW then dt / (MOST - SLOW) else 0
	s.full = min(1, s.full + max(gain, help))
	local now = if good < 0 then 1 elseif good > 0 then min(1, good) else 0
	s.right += (now - s.right) * (1 - exp(
		-dt * (if good < 0 then 400 elseif s.game == "tickle" then 1.6 else 5)
	))
end

function Touch.auto(s: any): Touch
	local x, y, down = Games[s.game].auto(s)
	return { x = x, y = y, down = down }
end

function Touch.share(s: any): number
	return math.floor(clamp(s.good / max(s.full, 0.01), 0, 1) * 100 + 0.5)
end

return Touch
