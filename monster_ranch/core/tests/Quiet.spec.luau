-- Time budgets on a busy PC: what is really too slow still fails, and what is fine passes.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Quiet = t.Quiet
	local NOMINAL, work = Quiet.NOMINAL, Quiet.Work

	-- A PC on paper: its time moves only when something is done. `slow` = how much slower a core it is,
	-- `stolen(n)` = the ms another program takes in the middle of the n-th thing done.
	local function paper(slow: number, stolen: ((number) -> number)?)
		local now, done = 0, 0
		local function spend(ms: number)
			done += 1
			now += (ms * slow + (if stolen then stolen(done) else 0)) / 1000
		end
		Quiet.Work = function()
			spend(NOMINAL)
			return 0
		end
		local meter = Quiet.Meter(function()
			return now
		end)
		return meter, spend, function(): number
			return now
		end
	end
	-- `calls` calls of a job, `cost(i)` quiet ms each, measured and judged.
	local function judged(
		cost: (number) -> number,
		slow: number,
		stolen: ((number) -> number)?,
		calls: number?
	): number
		local meter, spend = paper(slow, stolen)
		local at = 0
		local job = meter:Timed(function()
			at += 1
			spend(cost(at))
		end)
		for _ = 1, calls or 200 do
			job()
		end
		Quiet.Work = work
		return meter:Average()
	end
	local function near(value: number, wanted: number)
		expect(if math.abs(value - wanted) < wanted * 0.05 then wanted else value).toBe(wanted)
	end
	local function one(): number
		return 1
	end
	-- Other programs, half of the time in storms: 30 ms in the middle of one thing in three.
	local function storms(n: number): number
		return if n % 100 < 50 and n % 3 == 0 then 30 else 0
	end

	describe("Quiet, on paper", function()
		it("says what a quiet PC says", function()
			near(judged(one, 1), 1)
		end)

		it("takes a slower core away, and never makes a fast one slower", function()
			near(judged(one, 2.3), 1)
			near(judged(one, 0.5), 0.5)
		end)

		it("does not count what other programs took", function()
			near(judged(one, 1, storms), 1)
			near(judged(one, 2.3, storms), 1)
		end)

		it("work twice as dear as its budget fails on a quiet, a slow and a busy PC", function()
			for _, pc in { { 1 }, { 2.3 }, { 1, storms }, { 2.3, storms } } do
				near(
					judged(function()
						return 2
					end, pc[1] :: number, pc[2] :: any),
					2
				)
			end
		end)

		it("counts work that comes only every twentieth call", function()
			local function cost(at: number): number
				return if at % 20 == 0 then 20.1 else 0.1
			end
			near(judged(cost, 1), 1.1)
			near(judged(cost, 2), 1.1)
		end)

		it("counts all of a show on a quiet PC, also when it is dear only at the start", function()
			near(
				judged(function(at)
					return if at <= 60 then 3 else 0.1
				end, 1, nil, 180),
				(60 * 3 + 120 * 0.1) / 180
			)
		end)

		it("tells how often looks were held up since Clear", function()
			local meter = paper(2.3, function(n)
				return if n % 10 == 0 then 30 else 0
			end)
			meter:Clear()
			for _ = 1, 100 do
				meter:Look()
			end
			near(meter:Held(), 0.1)
			Quiet.Work = work
		end)

		it("takes off what the PC held up, and never what was slow by itself", function()
			local meter = paper(2.3, function(n)
				return if n % 10 < 4 then 30 else 0
			end)
			meter:Clear()
			for _ = 1, 100 do
				meter:Look()
			end
			near(meter:Held(), 0.4)
			near(meter:Own(0.4), 0)
			near(meter:Own(0.3), 0)
			near(meter:Own(1 - 0.6 * 0.8), 0.2) -- one in five was slow anyway
			near(meter:Own(1), 1)
			Quiet.Work = work
		end)

		it("runs its clock at the speed of the quiet PC", function()
			local meter, spend = paper(3)
			local before = meter.Clock()
			spend(10)
			near((meter.Clock() - before) * 1000, 10)
			Quiet.Work = work
		end)

		it("has nothing to say about no calls", function()
			expect(Quiet.Meter():Average()).toBe(0)
		end)
	end)

	-- The real clock. Work of `pieces` looks costs pieces * NOMINAL on the quiet PC. The other programs are played
	-- by this process too: in every second stretch of 50 pieces, one piece in seven is held up for 20 ms, whether
	-- it belongs to the measured work or to a look.
	local function real(pieces: number): number
		local done = 0
		local function piece(): number
			done += 1
			if done % 7 == 0 and done // 50 % 2 == 0 then
				local till, spins = os.clock() + 0.02, 0
				while os.clock() < till do
					spins += 1
				end
			end
			return work()
		end
		Quiet.Work = piece
		local meter = Quiet.Meter()
		local job = meter:Timed(function()
			for _ = 1, pieces do
				piece()
			end
		end)
		for _ = 1, 120 do
			job()
		end
		Quiet.Work = work
		return meter:Average()
	end

	describe("Quiet, on this PC", function()
		it("has a nominal time near what a look takes here", function()
			local fastest = math.huge
			for _ = 1, 500 do
				local from = os.clock()
				work()
				fastest = math.min(fastest, (os.clock() - from) * 1000)
			end
			print(
				string.format("      Quiet: the fastest look here %.3f ms, NOMINAL %.3f ms", fastest, NOMINAL)
			)
			-- A look three times dearer than written down would loosen every budget: measure NOMINAL again.
			expect(fastest < NOMINAL * 3).toBe(true)
		end)

		it("work twice as slow as its budget fails", function()
			local budget = 2 * NOMINAL
			expect(real(4) > budget).toBe(true)
		end)

		it("work of half its budget passes, though other work breaks in", function()
			local budget = 2 * NOMINAL
			local got = real(1)
			expect(if got < budget then "" else string.format("%.2f ms of %.2f", got, budget)).toBe("")
		end)
	end)
end
