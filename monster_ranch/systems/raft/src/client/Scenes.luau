--[[
	Scenes: what each islet does. A scene = {
		things = { [name] = recipe without "jelly/raft_" },
		step = fn(one, now, state)       every frame; one = { at = the top of the sand, things, hit = when somebody has done a step of it, key }
		                                 state = { p, share 0..1, since = seconds since it is done | nil, dt, dark, ctx }
		did? = fn(ctx, one, fact)        one step of somebody
		landed? = fn(ctx, one, spot, Mount)      I have come down there
		key? = fn(spot) -> 1..8 | nil    which key is under these feet
	}
]]

local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, abs, rad, pi, clamp, exp =
	math.sin, math.cos, math.abs, math.rad, math.pi, math.clamp, math.exp

local Scenes = {}

local function ring(one: any, now: number, quick: number?): number -- what is left of the last step
	return exp(-(now - one.hit) * (quick or 4))
end

local function play(name: string, pitch: number?): any
	return function(ctx: any, one: any)
		ctx.Stage.Sound:Play(name, { at = one.at.Position, pitch = pitch })
	end
end

-- 1 ── the keys lie in a bow before the piano
local function key(n: number): CFrame
	local a = rad((n - 4.5) * 15)
	return CF(0, 0, -7) * ANG(0, -a, 0) * CF(0, 0, 8.4)
end
Scenes.piano = {
	things = {
		piano = "piano",
		crab = "crab",
		k1 = "key",
		k2 = "key",
		k3 = "key",
		k4 = "key",
		k5 = "key",
		k6 = "key",
		k7 = "key",
		k8 = "key",
	},
	key = function(spot: Vector3): number?
		for n = 1, 8 do
			local at = key(n):PointToObjectSpace(spot)
			if abs(at.X) < 1.1 and abs(at.Z) < 2.8 then
				return n
			end
		end
		return nil
	end,
	did = function(ctx, one, fact)
		if fact.key > 0 then
			one.down = one.down or {}
			one.down[fact.key] = ctx:Now()
			ctx.Stage.Sound:Note(fact.key - 1, { volume = 0.8 })
			ctx.Stage.Fx:Burst("sparkle", (one.at * key(fact.key)).Position + V3(0, 1.5, 0), { size = 0.8 })
		end
	end,
	step = function(one, now, state)
		one.things.piano:At(one.at * CF(0, 0, -1))
		for n = 1, 8 do
			local down = exp(-(now - (one.down and one.down[n] or -99)) * 5)
			one.things["k" .. n]:At(one.at * key(n) * CF(0, 0.2 - 0.3 * down, 0))
		end
		local joy = if state.since then 1 else ring(one, now, 1.2)
		local beat = state.ctx.Stage.LandBeat and state.ctx.Stage.LandBeat() or now * 2
		one.things.crab:At(
			one.at
				* CF(sin(beat * pi / 2) * 1.6 * joy, 3.2 + abs(sin(beat * pi)) * 1.1 * joy, -5.4)
				* ANG(0, sin(beat * pi / 2) * 0.5 * joy, sin(beat * pi) * 0.14 * joy),
			0.85
		)
	end,
}

-- 2
Scenes.tub = {
	things = { tub = "tub", suds = "suds", more = "suds" },
	did = play("splash", 1.2),
	step = function(one, now, state)
		local hit = ring(one, now)
		one.things.tub:At(one.at * CF(0, 0, -1.5), 1, V3(1 + 0.03 * hit, 1 - 0.05 * hit, 1 + 0.03 * hit))
		local high = 0.55 + state.share * 0.85
		one.things.suds:At(
			one.at * CF(0, 2.5, -1.5) * ANG(0, 0, 0.02 * sin(now)),
			1 + 0.12 * state.share,
			V3(1, high + 0.25 * hit, 1)
		)
		local spills = if state.since
			then clamp(state.since / 1.6, 0, 1) * clamp((75 - state.since) / 4, 0, 1)
			else 0
		one.things.more:Show(spills > 0.02)
		one.things.more:At(
			one.at * CF(0, 0.1, 2.4) * ANG(0, 0.4, 0),
			math.max(0.05, 1.6 * spills),
			V3(1, 0.8, 0.9)
		)
	end,
}

-- 3
Scenes.candle = {
	things = { candle = "candle", flame = "flame", beam = "beam", back = "beam" },
	did = play("ding"),
	step = function(one, now, state)
		one.things.candle:At(one.at * CF(0, 0, -3))
		local lit = if state.since then clamp(state.since * 2, 0, 1) else 0
		local small = 0.16 * state.p
		local size = math.max(lit, small) * (1 + 0.06 * sin(now * 9) + 0.04 * sin(now * 23))
		one.things.flame:Show(size > 0.05)
		one.things.flame:At(
			one.at * CF(0, 10.6, -3) * ANG(0.05 * sin(now * 5), 0, 0.06 * sin(now * 3.7)),
			math.max(size, 0.05)
		)
		for n, name in { "beam", "back" } do
			one.things[name]:Show(lit > 0.5)
			one.things[name]:At(
				one.at * CF(0, 12, -3) * ANG(0, now * 0.55 + n * pi, 0) * CF(0, 0, 0.6),
				1 + 0.6 * state.dark
			)
		end
	end,
}

-- 4
Scenes.door = {
	things = { frame = "frame", leaf = "leafdoor", beyond = "beyond" },
	did = play("creak"),
	step = function(one, now, state)
		one.things.frame:At(one.at)
		local me = state.ctx:Get("Mount"):Place().Position
		local near = (me - one.at.Position).Magnitude < 13
		one.open = (one.open or 0) + ((if near then 1 else 0.06) - (one.open or 0)) * (1 - exp(-state.dt * 4))
		one.things.leaf:At(one.at * CF(-1.88, 0, 0) * ANG(0, rad(-104) * one.open, 0))
		one.things.beyond:Show(one.open > 0.1)
		one.things.beyond:At(one.at * CF(0, 0.1, -0.1), 1, V3(1, 1, 1 + sin(now * 2)))
	end,
}

-- 5
local HOOKS = {}
for i = 0, 5 do
	local a, y, far = i * 2.2, 3.4 + i * 0.95, 3.3 - i * 0.28
	HOOKS[i + 1] = V3(cos(a) * far, y + 1.4, sin(a) * far)
end
Scenes.hats = {
	things = { tree = "tree", h1 = "hat1", h2 = "hat2", h3 = "hat3", h4 = "hat1", h5 = "hat3", h6 = "hat2" },
	did = play("rustle"),
	step = function(one, now, state)
		local hit = ring(one, now, 3)
		one.things.tree:At(one.at * CF(0, 0, -2) * ANG(0, 0, 0.07 * hit * sin(now * 22)), 1.15)
		for n, hook in HOOKS do
			local at = one.at * CF(hook * 1.15 + V3(0, 0, -2))
			-- each step shakes some of them off; when it is done they all dance, then hang themselves up again
			local falls = state.p * 6 / 4 >= n
			local when = one["f" .. n]
			if falls and not when then
				when = now
			elseif not falls then
				when = nil
			end
			one["f" .. n] = when
			if when then
				local u = clamp((now - when) / 1.1, 0, 1)
				local a = n * 1.05 + 0.4
				local spot = V3(cos(a) * 6.2, 0.05, sin(a) * 5.6)
				local hop = if state.since
					then abs(sin(now * 5 + n)) * 1.7 * clamp((12 - state.since) / 2, 0, 1)
					else 0
				local fly = at.Position:Lerp((one.at * CF(spot)).Position, u)
					+ V3(0, sin(u * pi) * 2.5 + hop, 0)
				one.things["h" .. n]:At(
					CF(fly) * one.at.Rotation * ANG((1 - u) * u * 6, a * u + hop * 0.4, 0),
					1.25
				)
			else
				one.things["h" .. n]:At(
					at * ANG(0.15 * sin(now * 1.3 + n), 0, 0.2 * sin(now + n) * (1 + 3 * hit)),
					1.25
				)
			end
		end
	end,
}

-- 6
Scenes.bed = {
	things = { bed = "bed" },
	did = function(ctx, one, fact)
		ctx.Stage.Sound:Note(({ 7, 5, 4, 2, 1, 0 })[fact.p] or 0, { volume = 0.5 })
		ctx.Stage.Fx:Burst("zzz", one.at.Position + V3(0, 6, 0), { size = 1.6 })
		if fact.done then
			ctx.Stage.Fx:Burst("feathers", one.at.Position + V3(0, 5, 0), { size = 3 })
		end
	end,
	step = function(one, now)
		local hit = ring(one, now, 5)
		one.things.bed:At(one.at, 1, V3(1, 1 - 0.06 * hit * cos((now - one.hit) * 18), 1))
	end,
}

-- 7
Scenes.swing = {
	things = { gate = "gate", seat = "seat" },
	did = function(ctx, one, fact)
		ctx.Stage.Sound:Play("whoosh", { at = one.at.Position, pitch = 0.8 + 0.12 * fact.p })
		if fact.done and fact.user == ctx.Player.UserId then
			local to = one.at:VectorToWorldSpace(V3(0, 0, 34))
			ctx:Get("Mount"):Fling(72, to.X, to.Z)
			ctx.Stage.Sound:Play("launch", { at = one.at.Position })
		end
	end,
	step = function(one, now, state)
		one.things.gate:At(one.at)
		one.swing = (one.swing or 0.1)
			+ ((0.1 + state.share * 0.85) - (one.swing or 0.1)) * (1 - exp(-state.dt * 2))
		if state.since and state.since > 3 then
			one.swing *= exp(-state.dt * 0.4)
		end
		one.things.seat:At(one.at * CF(0, 9.2, 0) * ANG(one.swing * sin(now * 2.4), 0, 0))
	end,
}

-- 8
Scenes.phone = {
	things = { phone = "phone", receiver = "receiver" },
	did = function(ctx, one, fact)
		ctx.Stage.Sound:Play(if fact.done then "burp" else "click", { at = one.at.Position, pitch = 0.6 })
		if fact.done then -- it is Medusa. She says what she always says
			ctx.Stage.Fx:Burst("bubbles", one.at.Position + V3(0, 6, 0), { size = 3 })
		end
	end,
	step = function(one, now, state)
		local up = if state.since
			then clamp(state.since * 3, 0, 1) * clamp((9 - state.since) * 2, 0, 1)
			else 0
		-- it rings: twice, a rest
		local rings = if state.since then 0 else (if now % 3.2 < 1.5 and sin(now * 9) > -0.4 then 1 else 0)
		one.things.phone:At(one.at * CF(0, 0, -2) * ANG(0, 0, rings * 0.05 * sin(now * 42)), 1.35)
		one.things.receiver:At(
			one.at
				* CF(0, 7.9 + rings * 0.35 * abs(sin(now * 21)) + up * 2.4, -2 + up * 2)
				* ANG(0, up * 0.8, rings * 0.1 * sin(now * 37) + up * 1.1),
			1.35
		)
		local round = math.floor(now / 3.2)
		if rings == 1 and one.rang ~= round then
			one.rang = round
			if (state.ctx:Get("Mount"):Place().Position - one.at.Position).Magnitude < 90 then
				state.ctx.Stage.Sound:Play("bell", { at = one.at.Position, volume = 0.6 })
			end
		end
	end,
}

-- 9
local CUPS = {}
for i = 1, 5 do
	local a = i / 5 * 2 * pi
	CUPS[i] = CF(cos(a) * 2.5, 2.42, sin(a) * 2.5) * ANG(0, a, 0)
end
Scenes.tea = {
	things = {
		table = "table",
		pot = "teapot",
		c1 = "cup",
		c2 = "cup",
		c3 = "cup",
		c4 = "cup",
		c5 = "cup",
		t1 = "tea",
		t2 = "tea",
		t3 = "tea",
		t4 = "tea",
		t5 = "tea",
	},
	did = function(ctx, one, fact)
		ctx.Stage.Sound:Play("pour", { at = one.at.Position })
		if fact.done then
			ctx.Stage.Fx:Burst("hearts", one.at.Position + V3(0, 5, 0), { size = 2 })
		end
	end,
	step = function(one, now, state)
		one.things.table:At(one.at)
		local n = clamp(state.p, 1, 5)
		local pours = clamp(1 - abs((now - one.hit) - 0.5) * 2, 0, 1)
		local to = CUPS[n].Position
		local a = math.atan2(to.Z, to.X)
		-- it goes round the cups by itself and bows to each
		one.things.pot:At(
			one.at
				* CF(0, 2.5 + pours * 1.5, 0)
				* ANG(0, -a, 0)
				* CF(-1 + pours * 0.3, 0, 0)
				* ANG(0, 0, -0.7 * pours),
			0.55
		)
		for i = 1, 5 do
			one.things["c" .. i]:At(one.at * CUPS[i])
			local full = clamp(state.share * 5 - i + 1, 0, 1)
			one.things["t" .. i]:Show(full > 0.02)
			one.things["t" .. i]:At(one.at * CUPS[i] * CF(0, 0.62 + 0.36 * full, 0), 0.85 + 0.15 * full)
		end
	end,
}

-- 10
Scenes.globe = {
	things = { globe = "globe" },
	did = function(ctx, one, fact)
		ctx.Stage.Sound:Play("sizzle", { at = one.at.Position, pitch = 1.6, volume = 0.5 })
		ctx.Stage.Fx:Burst(
			"snow",
			one.at.Position + V3(0, if fact.done then 16 else 9, 0),
			{ size = if fact.done then 6 else 2.5 }
		)
	end,
	step = function(one, now, state)
		local hit = ring(one, now, 3)
		one.things.globe:At(
			one.at
				* CF(0, 1.2 * hit * abs(sin((now - one.hit) * 9)), -2)
				* ANG(0, 0, 0.16 * hit * sin((now - one.hit) * 16)),
			1.05
		)
		if state.since and state.since < 14 and now > (one.falls or 0) then -- it snows on the whole islet, only there
			one.falls = now + 0.9
			state.ctx.Stage.Fx:Burst("snow", one.at.Position + V3(0, 16, 0), { size = 6 })
		end
	end,
}

-- 11
Scenes.clock = {
	things = { clock = "clock", bird = "cuckoo" },
	did = function(ctx, one)
		local hour = math.floor(ctx:Get("Land"):Hour()) % 12
		one.calls = math.clamp(if hour == 0 then 12 else hour, 1, 12)
		for n = 0, math.min(one.calls, 6) - 1 do
			ctx.Stage.Sound:Play(
				"honk",
				{ at = one.at.Position, pitch = 1.9, delay = 0.2 + n * 0.62, volume = 0.7 }
			)
		end
	end,
	step = function(one, now, state)
		local hit = ring(one, now, 4)
		one.things.clock:At(
			one.at * CF(0, 0, -4) * ANG(0, 0, 0.02 * sin(now * pi) + 0.05 * hit * sin(now * 20)),
			1.1
		)
		local calls = math.min(one.calls or 3, 6)
		local t = state.since and state.since - 0.15 or 99
		local out = if t > 0 and t < calls * 0.62 then abs(sin(t / 0.62 * pi)) ^ 0.5 else 0
		one.things.bird:Show(out > 0.02)
		one.things.bird:At(one.at * CF(0, 7.15, -2.2 + out * 3.2) * ANG(-0.25 * sin(t * 10) * out, 0, 0), 1.1)
	end,
}

-- 12
Scenes.drum = {
	things = { drum = "drum", skin = "skin" },
	did = function(ctx, one, fact)
		ctx.Stage.Sound:Play("thud", { at = one.at.Position, pitch = 0.7 + 0.12 * fact.p })
		ctx.Stage.Sound:Note(fact.p - 1, { volume = 0.5 })
	end,
	landed = function(_, one, spot, Mount)
		if spot.X * spot.X + spot.Z * spot.Z < 22 then
			Mount:Fling(44 + 9 * math.min(5, (one.beats or 0) + 1))
		end
	end,
	step = function(one, now, state)
		one.beats = state.p
		local since = now - one.hit
		local dip = exp(-since * 6) * cos(since * 26)
		one.things.drum:At(one.at)
		one.things.skin:At(one.at * CF(0, 2.3 - 0.35 * dip, 0), 1, V3(1, 1 - dip * 1.5, 1))
	end,
}

return Scenes
