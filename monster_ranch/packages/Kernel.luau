--!strict
--[[
	Kernel: boots every system module under a Systems folder. It requires each one, orders them by
	their declared `deps`, then calls init(ctx) on all, then start(ctx) on all. Every step of every
	system is isolated: an error marks that system (and the systems that depend on it) failed and
	the rest carry on. start() runs in its own coroutine, so a start that yields does not block.

	A system module returns { name: string, deps: {string}?, init: (ctx) -> ()?, start: (ctx) -> ()? }.

	Memory: per system it records load/init/start time (ms) and the Luau heap delta (KB) across all
	three, so a system that eats memory at boot shows up in report.systems and, past `heapWarnKb`
	(default 1024), in a warning. The heap is read through `opts.heap` (default gcinfo), so a spec
	can pass its own gauge and never depends on when the collector runs. Keeps one report table and
	the system tables.

	Kernel.boot(folder, opts) -- Roblox: requires each ModuleScript child of `folder`
	Kernel.run(entries, opts) -- pure: entries are { id, load }; Lune specs use this
]]

export type Context = {
	side: string,
	get: (name: string) -> any,
	report: Report,
	[string]: any,
}
export type System = {
	name: string,
	deps: { string }?,
	init: ((Context) -> ())?,
	start: ((Context) -> ())?,
}
export type Entry = { id: string, load: () -> any }
export type SystemReport = {
	id: string,
	name: string,
	ok: boolean,
	phase: string?, -- where it failed: load, order, init or start
	error: string?,
	loadMs: number,
	initMs: number,
	startMs: number,
	heapKb: number,
}
export type Report = {
	side: string,
	ok: number,
	failed: number,
	totalMs: number,
	heapKb: number,
	systems: { SystemReport },
}
export type Options = {
	side: string?,
	ctx: { [string]: any }?, -- extra fields copied into ctx
	log: ((level: string, message: string) -> ())?,
	heapWarnKb: number?,
	heap: (() -> number)?, -- Luau heap gauge in KB (default gcinfo)
}

local Kernel = {}

local NO_DEPS: { string } = {}

local function defaultLog(level: string, message: string)
	if level == "warn" then
		warn(message)
	else
		print(message)
	end
end

-- order(systems): systems sorted so every system comes after its deps, plus a reason for each
-- system that cannot run (duplicate name, missing dependency, dependency cycle). Pure.
function Kernel.order(systems: { System }): ({ System }, { [System]: string })
	local byName: { [string]: System } = {}
	local problems: { [System]: string } = {}
	for _, sys in systems do
		if byName[sys.name] then
			problems[sys] = "duplicate system name " .. sys.name
		else
			byName[sys.name] = sys
		end
	end
	local names = {}
	for name in byName do
		table.insert(names, name)
	end
	table.sort(names)

	local out: { System } = {}
	local state: { [string]: string } = {} -- visiting | done | bad
	local function visit(name: string): string?
		local sys = byName[name]
		if state[name] == "done" then
			return nil
		elseif state[name] == "visiting" then
			return "dependency cycle through " .. name
		elseif state[name] == "bad" then
			return problems[sys]
		end
		state[name] = "visiting"
		for _, dep in sys.deps or NO_DEPS do
			local why = if byName[dep] == nil then "missing dependency " .. dep else visit(dep)
			if why then
				state[name] = "bad"
				problems[sys] = if byName[dep] == nil
					then why
					else string.format("dependency %s: %s", dep, why)
				return problems[sys]
			end
		end
		state[name] = "done"
		table.insert(out, sys)
		return nil
	end
	for _, name in names do
		visit(name)
	end
	return out, problems
end

function Kernel.run(entries: { Entry }, opts: Options?): Report
	local o: Options = opts or {}
	local log = o.log or defaultLog
	local heapWarnKb = o.heapWarnKb or 1024
	local heap: () -> number = o.heap or gcinfo
	local report: Report =
		{ side = o.side or "unknown", ok = 0, failed = 0, totalMs = 0, heapKb = 0, systems = {} }
	local t0, heap0 = os.clock(), heap()

	local bySystem: { [System]: SystemReport } = {}
	local loaded: { System } = {}
	local okByName: { [string]: System } = {}

	local function fail(r: SystemReport, phase: string, err: any)
		r.ok = false
		r.phase = phase
		r.error = tostring(err)
		log("warn", string.format("Kernel[%s]: %s failed in %s: %s", report.side, r.id, phase, tostring(err)))
	end

	-- 1. load
	local sorted = table.clone(entries)
	table.sort(sorted, function(a, b)
		return a.id < b.id
	end)
	for _, entry in sorted do
		local r: SystemReport =
			{ id = entry.id, name = entry.id, ok = true, loadMs = 0, initMs = 0, startMs = 0, heapKb = 0 }
		table.insert(report.systems, r)
		local c, h = os.clock(), heap()
		local ok, mod = pcall(entry.load)
		r.loadMs = (os.clock() - c) * 1000
		r.heapKb = heap() - h
		if not ok then
			fail(r, "load", mod)
		elseif type(mod) ~= "table" or type(mod.name) ~= "string" then
			fail(r, "load", "module must return a table with a string `name`")
		else
			r.name = mod.name
			bySystem[mod] = r
			table.insert(loaded, mod)
		end
	end

	-- 2. order
	local ordered, problems = Kernel.order(loaded)
	for sys, why in problems do
		fail(bySystem[sys], "order", why)
	end

	local ctx = {} :: Context
	for k, v in o.ctx or {} :: { [string]: any } do
		ctx[k] = v
	end
	ctx.side = report.side
	ctx.report = report
	ctx.get = function(name: string)
		return okByName[name]
	end

	local function depsOk(sys: System, r: SystemReport, phase: string): boolean
		for _, dep in sys.deps or NO_DEPS do
			if okByName[dep] == nil then
				fail(r, phase, "dependency " .. dep .. " failed")
				return false
			end
		end
		return true
	end

	-- 3. init, in dependency order; a system is visible through ctx.get once its init succeeded
	for _, sys in ordered do
		local r = bySystem[sys]
		if depsOk(sys, r, "init") then
			local c, h = os.clock(), heap()
			local ok, err = true, nil
			if sys.init then
				ok, err = pcall(sys.init, ctx)
			end
			r.initMs = (os.clock() - c) * 1000
			r.heapKb += heap() - h
			if ok then
				okByName[sys.name] = sys
			else
				fail(r, "init", err)
			end
		end
	end

	-- 4. start, each in its own coroutine (a yielding start does not block the next one)
	for _, sys in ordered do
		local r = bySystem[sys]
		if r.ok and sys.start and depsOk(sys, r, "start") then
			local c, h = os.clock(), heap()
			local co = coroutine.create(sys.start)
			local ok, err = coroutine.resume(co, ctx)
			r.startMs = (os.clock() - c) * 1000
			r.heapKb += heap() - h
			if not ok then
				fail(r, "start", debug.traceback(co, tostring(err)))
				okByName[sys.name] = nil
			end
		end
	end

	for _, r in report.systems do
		if r.ok then
			report.ok += 1
		else
			report.failed += 1
		end
		if r.heapKb > heapWarnKb then
			log(
				"warn",
				string.format(
					"Kernel[%s]: %s grew the Luau heap by %.0f KB at boot",
					report.side,
					r.id,
					r.heapKb
				)
			)
		end
	end
	report.totalMs = (os.clock() - t0) * 1000
	report.heapKb = heap() - heap0
	log(
		"info",
		string.format(
			"Kernel[%s]: %d ok, %d failed, %.1f ms, heap %+.0f KB",
			report.side,
			report.ok,
			report.failed,
			report.totalMs,
			report.heapKb
		)
	)
	return report
end

-- boot(folder, opts): Roblox entry point. Each ModuleScript child of `folder` is one system.
function Kernel.boot(folder: Instance?, opts: Options?): Report
	local entries: { Entry } = {}
	if folder then
		for _, child in folder:GetChildren() do
			if child:IsA("ModuleScript") then
				table.insert(entries, {
					id = child.Name,
					load = function()
						return (require :: any)(child)
					end,
				})
			end
		end
	end
	return Kernel.run(entries, opts)
end

return Kernel
