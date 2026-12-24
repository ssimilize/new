--[[
	Quiet: a time budget means milliseconds of this PC when it is quiet, also while other work runs on it.

	Beside every measurement short looks time a fixed piece of pure Luau work. Measured times are judged so:

	  speed    fastest look / NOMINAL, never below 1: a slower core or clock. Everything is divided by it.
	  steady   the quietest RUN calls in a row: other programs take the processor away in between, which makes
	           single calls ten and more times longer while the fastest look stays as it was.
	  all      every call, also work that comes only now and then or only at the start of a show: the plain mean
	           divided by how much the looks say was taken away on average. On a busy PC (BUSY) never more than
	           the quietest LONG calls in a row.

	The average is the larger of `steady` and `all`, so work that is always too dear cannot pass, and on a quiet PC
	it is the plain mean, as before. On a busy one, work that comes rarely may be counted short.

	  local meter = t.Quiet.Meter()
	  job.fn = meter:Timed(job.fn)     -- or meter:Add(ms) for each measured call and meter:Look() between them
	  meter:Average()                  -- quiet ms a call; :Middle() the median, :At(0.99), :Clear() starts anew
	  meter.Clock()                    -- seconds at quiet speed, for code that watches its own budget
	  meter:Held()                     -- share of the looks since :Clear() that the PC held up
	  meter:Own(share)                 -- `share` of the calls took too long: how much of that is their own doing

	c:Costs of the ClientHarness does all of this by itself.
]]

local Quiet = {}

-- The fastest look on this PC, in ms. To measure it again (another PC or Lune), run
--   lune run scripts/runtime/worker -- core/tests/Quiet.spec.luau
-- a few times and take the least of what it prints.
Quiet.NOMINAL = 0.39

local RUN, LONG = 8, 32
local BUSY = 1.5 -- mean look / fastest look from which the PC counts as busy
local HELD = 1.5 -- a look that takes this much longer than the fastest was held up

local ring = table.create(64, 0)

-- The fixed piece: arithmetic and a small table, nothing allocated, so the size of the heap does not count.
function Quiet.Work(): number
	local sum = 1
	for i = 1, 10000 do
		sum = (sum * 1103 + i) % 8191
		local at = sum % 64 + 1
		ring[at] = ring[at] * 0.5 + math.sin(sum)
		sum += math.floor(math.abs(ring[at]))
	end
	return sum
end

-- The lowest mean of `run` values in a row; the mean of all when there are not more than that.
local function quietest(list: { number }, run: number): number
	local size = math.min(run, #list)
	local sum = 0
	for i = 1, size do
		sum += list[i]
	end
	local least = sum
	for i = size + 1, #list do
		sum += list[i] - list[i - size]
		least = math.min(least, sum)
	end
	return least / size
end

-- `clock` in seconds, os.clock unless a spec plays another PC.
function Quiet.Meter(clock: (() -> number)?)
	local read: () -> number = clock or os.clock
	local meter = { samples = {} :: { number } }
	local looks, spent, fastest = 0, 0, math.huge
	local recent: { number } = {} -- the looks since Clear
	local virtual, last = 0, read()

	function meter.Look(_): number
		local from = read()
		Quiet.Work()
		local ms = (read() - from) * 1000
		looks += 1
		spent += ms
		fastest = math.min(fastest, ms)
		table.insert(recent, ms)
		return ms
	end

	-- How many times slower than the quiet PC, by the fastest look so far.
	function meter.Speed(_): number
		return math.max(1, fastest / Quiet.NOMINAL)
	end

	function meter.Add(_, ms: number)
		table.insert(meter.samples, ms)
	end

	function meter.Clear(_)
		table.clear(meter.samples)
		table.clear(recent)
	end

	-- For checks that count how often something takes too long: how often it happened to the looks since Clear.
	function meter.Held(_): number
		local held = 0
		for _, ms in recent do
			held += if ms > fastest * HELD then 1 else 0
		end
		return held / math.max(#recent, 1)
	end

	-- What is left of `share` when the calls were held up as often as the looks. Calls longer than a look are held up more often, so
	-- this never hides that something is slow.
	function meter.Own(self, share: number): number
		local held = self:Held()
		return if held < 1 then math.max(0, (share - held) / (1 - held)) else 0
	end

	-- `fn` with every call measured and a look after it. Returns nothing.
	function meter.Timed(self, fn: (...any) -> ...any): (...any) -> ()
		return function(...)
			local from = read()
			fn(...)
			self:Add((read() - from) * 1000)
			self:Look()
		end
	end

	-- Quiet ms a call, of `list` or of what was added. 0 when there is nothing.
	function meter.Average(self, list: { number }?): number
		local values = list or meter.samples
		if #values == 0 then
			return 0
		end
		local speed = self:Speed()
		local crowd = math.max(1, spent / looks / fastest)
		local mean = 0
		for _, value in values do
			mean += value / #values
		end
		local all = mean / crowd
		if crowd > BUSY then
			all = math.min(all, quietest(values, LONG))
		end
		return math.max(quietest(values, RUN), all) / speed
	end

	-- The value that `share` of the calls stay under, at quiet speed.
	function meter.At(self, share: number): number
		local sorted = table.clone(meter.samples)
		table.sort(sorted)
		if #sorted == 0 then
			return 0
		end
		return sorted[math.clamp(math.ceil(#sorted * share), 1, #sorted)] / self:Speed()
	end

	function meter.Middle(self): number
		return self:At(0.5)
	end

	function meter.Clock(): number
		local now = read()
		virtual += (now - last) / meter:Speed()
		last = now
		return virtual
	end

	for _ = 1, 3 do
		meter:Look()
	end
	return meter
end

return Quiet
