--!strict
--[[
	MemoryBudget: samples memory on an interval and reports each budget breach once.
	Works on the server and the client (Stats is readable on both). Cost: one sample every
	`interval` seconds (default 10) reading only the tags you budget; no per-frame work.
	Memory: one report table, rewritten in place on every sample.

	local mb = MemoryBudget.new({
		budgets = { totalMb = 600, luauHeapMb = 40, tags = { GraphicsTexture = 120, Instances = 80 } },
		interval = 10,
		onBreach = function(b) warn(b.key, b.valueMb, b.budgetMb) end, -- once per breach
	})
	mb:start()   mb:report()   mb:stop()

	A breach is reported again only after the value has gone back under its budget. `check(sample)`
	is pure (no Roblox API), so specs drive it in Lune with hand-made samples. Tag numbers need
	Stats.MemoryTrackingEnabled; when it is off, tags are skipped (no warning spam) and only the
	total and the Luau heap are sampled.
]]

export type Budgets = { totalMb: number?, luauHeapMb: number?, tags: { [string]: number }? }
export type Sample = { totalMb: number?, luauHeapMb: number?, tags: { [string]: number } }
export type Breach = { key: string, valueMb: number, budgetMb: number }
export type Report = {
	samples: number,
	sample: Sample?,
	budgets: Budgets,
	over: { [string]: boolean },
	breaches: number,
}
export type Options = {
	budgets: Budgets,
	interval: number?,
	onBreach: ((Breach) -> ())?,
	sampler: (() -> Sample)?, -- default reads Stats; specs pass their own
}
export type MemoryBudget = {
	check: (self: MemoryBudget, sample: Sample) -> { Breach },
	sampleNow: (self: MemoryBudget) -> { Breach },
	start: (self: MemoryBudget) -> (),
	stop: (self: MemoryBudget) -> (),
	report: (self: MemoryBudget) -> Report,
}

local MemoryBudget = {}

local NO_TAGS: { [string]: number } = {}

-- The Roblox sampler. Built lazily so requiring this module never touches `game`.
local function robloxSampler(budgets: Budgets): () -> Sample
	local Stats = game:GetService("Stats")
	local trackingOk, tracking = pcall(function()
		return (Stats :: any).MemoryTrackingEnabled
	end)
	local tags: { [string]: Enum.DeveloperMemoryTag } = {}
	if not trackingOk or tracking ~= false then
		for name in budgets.tags or NO_TAGS do
			local ok, item = pcall(function()
				return (Enum.DeveloperMemoryTag :: any)[name]
			end)
			if ok and item then
				tags[name] = item
			else
				warn("MemoryBudget: unknown DeveloperMemoryTag " .. name)
			end
		end
	end
	return function(): Sample
		local out: { [string]: number } = {}
		for name, item in tags do
			out[name] = Stats:GetMemoryUsageMbForTag(item)
		end
		return { totalMb = Stats:GetTotalMemoryUsageMb(), luauHeapMb = gcinfo() / 1024, tags = out }
	end
end

function MemoryBudget.new(opts: Options): MemoryBudget
	local budgets = opts.budgets
	local interval = math.max(opts.interval or 10, 1)
	local onBreach = opts.onBreach
		or function(b: Breach)
			warn(
				string.format(
					"MemoryBudget: %s at %.1f MB is over its %.1f MB budget",
					b.key,
					b.valueMb,
					b.budgetMb
				)
			)
		end
	local sampler = opts.sampler
	local thread: thread? = nil
	local report: Report = { samples = 0, sample = nil, budgets = budgets, over = {}, breaches = 0 }
	local self = {} :: MemoryBudget

	local function test(key: string, value: number?, budget: number?, out: { Breach })
		if value == nil or budget == nil then
			return
		end
		if value > budget then
			if not report.over[key] then
				report.over[key] = true
				report.breaches += 1
				table.insert(out, { key = key, valueMb = value, budgetMb = budget })
			end
		else
			report.over[key] = nil -- re-arm: the next breach is reported again
		end
	end

	function self:check(sample: Sample): { Breach }
		local out: { Breach } = {}
		report.samples += 1
		report.sample = sample
		test("total", sample.totalMb, budgets.totalMb, out)
		test("luauHeap", sample.luauHeapMb, budgets.luauHeapMb, out)
		for name, budget in budgets.tags or NO_TAGS do
			test("tag:" .. name, sample.tags[name], budget, out)
		end
		for _, b in out do
			onBreach(b)
		end
		return out
	end

	function self:sampleNow(): { Breach }
		if sampler == nil then
			sampler = robloxSampler(budgets)
		end
		return self:check((sampler :: () -> Sample)())
	end

	function self:start()
		if thread then
			return
		end
		thread = task.spawn(function()
			while true do
				local ok, err = pcall(self.sampleNow, self)
				if not ok then
					warn("MemoryBudget: sample failed: " .. tostring(err))
				end
				task.wait(interval)
			end
		end)
	end

	function self:stop()
		if thread then
			task.cancel(thread)
			thread = nil
		end
	end

	function self:report(): Report
		return report
	end

	return self
end

return MemoryBudget
