-- The scarf that grows (Build/Long): fifty hands go after her through a whole evening in half a minute, and are never torn, never under
-- the ground and never through her.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Long = t.Shared("HeroWear", "Build.Long")
	local Vector3, CFrame = t.Roblox.Vector3, t.Roblox.CFrame
	local V = Vector3.new

	-- She stands, walks a bow, runs, turns on her heel, jumps, stands: her feet and which way she looks.
	local function walk(time: number): (Vector3, number)
		local x, z, turn, y = 0, 0, 0, 0
		local at = 0
		while at < time do
			local d = math.min(1 / 60, time - at)
			local speed = if at < 2
				then 0
				elseif at < 7 then 8
				elseif at < 14 then 17
				elseif at < 16 then 0
				elseif at < 20 then 17
				else 0
			turn += d * (if at < 2
				then 0
				elseif at < 7 then 0.5
				elseif at < 14 then -0.4
				elseif at < 14.4 then 7
				else 0)
			x += -math.sin(turn) * speed * d
			z += -math.cos(turn) * speed * d
			at += d
		end
		if time > 10 and time < 10.8 then
			local s = (time - 10) / 0.8
			y = 4 * 5 * s * (1 - s)
		end
		return V(x, y, z), turn
	end
	local steps: { [number]: any } = {}
	local function at(time: number): (Vector3, number)
		local key = math.floor(time * 960 + 0.5)
		if not steps[key] then
			steps[key] = { walk(time) }
		end
		return steps[key][1], steps[key][2]
	end
	local function play(
		count: number,
		hand: number,
		frame: number,
		more: any,
		each: (any, Vector3, number) -> ()
	)
		local long = Long.new(count, hand)
		for i = 1, 24 / frame do
			local feet, turn = at(i * frame)
			local place = CFrame.new(feet) * CFrame.Angles(0, turn, 0)
			local o = {
				anchor = place * V(-0.26, 3, 0.52),
				out = place:VectorToWorldSpace(V(-0.4, -0.1, 0.9).Unit),
				floor = 0,
				air = V(1.5, 0, 0.5),
				bodies = { { a = feet + V(0, 0.4, 0), b = feet + V(0, 3.2, 0), r = 0.6 } },
			}
			for key, value in more or {} do
				o[key] = value
			end
			long:Step(frame, o)
			each(long, feet, i * frame)
		end
	end
	local function good(long: any, feet: Vector3): (number, number, number)
		local torn, low, near = 0, 1, 9
		for i = 2, long.count + 1 do
			local a, b = V(long.x[i - 1], long.y[i - 1], long.z[i - 1]), V(long.x[i], long.y[i], long.z[i])
			torn = math.max(torn, (a - b).Magnitude / long.hand)
			low = math.min(low, b.Y)
			if i > 2 and b.Y < feet.Y + 3.1 and b.Y > feet.Y + 0.2 then
				near = math.min(near, math.sqrt((b.X - feet.X) ^ 2 + (b.Z - feet.Z) ^ 2))
			end
		end
		return torn, low, near
	end

	describe("the scarf that grows", function()
		it("is never torn, never under the ground, never through her: 2, 20 and 50 hands", function()
			for _, count in { 2, 20, 50 } do
				local torn, low, near = 0, 1, 9
				play(count, 0.3, 1 / 30, nil, function(long, feet)
					local a, b, c = good(long, feet)
					torn, low, near = math.max(torn, a), math.min(low, b), math.min(near, c)
				end)
				print(
					string.format(
						"%d hands: longest %.2f of a hand, lowest %.2f, nearest to her %.2f",
						count,
						torn,
						low,
						near
					)
				)
				expect(torn < 1.45).toBe(true)
				expect(low > 0.02).toBe(true)
				expect(near > 0.5).toBe(true)
			end
		end)
		it("streams behind her when she runs and lies behind her when she stands", function()
			play(50, 0.3, 1 / 30, nil, function(long, feet, time)
				local tip = V(long.x[51], long.y[51], long.z[51])
				local reach = (V(tip.X, 0, tip.Z) - V(feet.X, 0, feet.Z)).Magnitude
				if math.abs(time - 9.9) < 0.017 then
					print(string.format("at a run its end is %.1f behind her", reach))
					expect(reach > 9).toBe(true)
				elseif math.abs(time - 1.9) < 0.017 then
					expect(tip.Y < 0.4).toBe(true)
				end
			end)
		end)
		it("is the same at 12 pictures a second as at 60", function()
			local ends = {}
			for _, frame in { 1 / 60, 1 / 12 } do
				play(30, 0.3, frame, nil, function(long, _, time)
					if math.abs(time - 9) < 1e-3 then
						table.insert(ends, V(long.x[31], long.y[31], long.z[31]))
					end
				end)
			end
			expect(#ends).toBe(2)
			expect((ends[1] - ends[2]).Magnitude < 2.5).toBe(true)
		end)
		it(
			"goes round the neck of somebody who stands near, from twenty hands on, and lets go when she walks",
			function()
				for _, count in { 12, 24, 50 } do
					local neck = { place = CFrame.new(2.4, 3.1, 0.8), r = 0.45 }
					local wound, off = 0, 1
					play(count, 0.3, 1 / 30, { neck = neck }, function(long, feet, time)
						if math.abs(time - 1.95) < 0.017 then
							wound = long.wound
							local many = 0
							for i = 3, count + 1 do
								local d = math.sqrt((long.x[i] - 2.4) ^ 2 + (long.z[i] - 0.8) ^ 2)
								if math.abs(d - 0.54) < 0.08 and math.abs(long.y[i] - 3.1) < 0.4 then
									many += 1
								end
							end
							print(
								string.format(
									"%d hands, wound %.2f, %d of them round the neck, longest %.2f",
									count,
									wound,
									many,
									(good(long, feet))
								)
							)
							expect(many >= (if count >= 20 then 9 else 0)).toBe(true)
							expect(good(long, feet) < 1.6).toBe(true)
						elseif math.abs(time - 9) < 0.017 then
							off = long.wound
						end
					end)
					expect(wound > 0.9).toBe(count >= 20)
					expect(off).toBe(0)
				end
			end
		)
		it("lies over the back of what she rides", function()
			local worst = 9
			play(40, 0.3, 1 / 30, {}, function() end)
			local long = Long.new(40, 0.3)
			for i = 1, 240 do
				local z = -math.max(i / 30 - 3, 0) * 14
				local back: any = { a = V(0, 2.2, z - 1.5), b = V(0, 2.2, z + 2.2), r = 1.1 }
				long:Step(1 / 30, {
					anchor = V(-0.26, 6, z + 0.5),
					out = V(-0.4, -0.1, 0.9).Unit,
					floor = 0,
					air = V(0, 0, 0),
					bodies = { { a = V(0, 3.6, z), b = V(0, 6.2, z), r = 0.6 }, back },
				})
				for k = 3, 41 do
					local p = V(long.x[k], long.y[k], long.z[k])
					local s = math.clamp((p.Z - back.a.Z) / 3.7, 0, 1)
					worst = math.min(worst, (p - back.a:Lerp(back.b, s)).Magnitude)
				end
			end
			print(string.format("nearest to the middle of the mount: %.2f of 1.1", worst))
			expect(worst > 0.95).toBe(true)
		end)
		it("costs next to nothing", function()
			play(2, 0.3, 1 / 60, nil, function() end)
			local began = os.clock()
			local many = 0
			play(50, 0.3, 1 / 60, nil, function(long)
				long:Frames()
				many += 1
			end)
			local ms = (os.clock() - began) / many * 1000
			print(string.format("fifty hands: %.3f ms a frame here", ms))
			expect(ms < 3).toBe(true)
		end)
	end)
end
