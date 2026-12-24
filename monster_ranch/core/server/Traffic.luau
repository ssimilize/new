--[[
	Traffic: what leaves this server, by name, in bytes. Off until somebody asks: then every event, stream, patch and answer is
	weighed. Read it with `lune run scripts/crowd` (twenty simulated players) or in Studio through ServerStorage.QABridge.

		kernel.Traffic:Start()                   from now on
		kernel.Traffic:Report() -> { seconds, total, rows = { { name, kind, count, bytes, perSecond } } }     the heaviest first
		Traffic.size(value) -> bytes             about what the engine packs a value into, without its own compression

	perSecond is for the whole server; divide it by the players. Kinds: event stream state answer.
]]

local Traffic = {}
Traffic.__index = Traffic

local HEAD = 9 -- bytes a call of a remote costs before its arguments

local SIZES: { [string]: number } = {
	["nil"] = 1,
	boolean = 1,
	number = 9,
	Vector3 = 13,
	Vector2 = 9,
	CFrame = 20,
	Color3 = 13,
	EnumItem = 4,
	Instance = 5,
}

local function size(value: any): number
	local kind = typeof(value)
	if kind == "string" then
		return 2 + #value
	elseif kind == "buffer" then
		return 3 + buffer.len(value)
	elseif kind == "table" then
		local sum = 2
		local list = #value
		for key, item in value do
			sum += size(item)
			if type(key) ~= "number" or key > list then
				sum += size(key)
			end
		end
		return sum
	end
	return SIZES[kind] or 9
end
Traffic.size = size

function Traffic.new(clock)
	return setmetatable({ _clock = clock, _since = nil :: number?, _rows = {} :: { [string]: any } }, Traffic)
end

function Traffic:Start()
	self._since = self._clock.Precise()
	table.clear(self._rows)
end

function Traffic:Stop()
	self._since = nil
end

function Traffic:Count(kind: string, name: string, value: any, times: number?)
	if not self._since then
		return
	end
	local key = kind .. " " .. name
	local row = self._rows[key]
	if not row then
		row = { name = name, kind = kind, count = 0, bytes = 0 }
		self._rows[key] = row
	end
	local n = times or 1
	row.count += n
	row.bytes += (HEAD + size(value)) * n
end

-- Patches are counted by their first two words: "profile.Bag", "global.Ring".
function Traffic:Patches(patches: { any })
	if self._since then
		for _, patch in patches do
			self:Count("state", string.match(patch[1], "^[^%.]+%.[^%.]+") or patch[1], patch)
		end
	end
end

function Traffic:Report()
	local seconds = if self._since then math.max(self._clock.Precise() - self._since, 1e-3) else 1
	local report = { seconds = seconds, total = 0, rows = {} }
	for _, row in self._rows do
		report.total += row.bytes
		local copy = table.clone(row)
		copy.perSecond = row.bytes / seconds
		table.insert(report.rows, copy)
	end
	table.sort(report.rows, function(a, b)
		return if a.bytes == b.bytes then a.name < b.name else a.bytes > b.bytes
	end)
	return report
end

return Traffic
