--!native
--[[
	MockEncoding: EncodingService for RobloxMock: base64, and zstd frames made by a tool.

	Lune has no zstd of its own, but it reads binary model files, whose chunks may be zstd frames. So a frame is
	wrapped into the smallest such file, as the value of one BinaryStringValue, and Lune unpacks it.
	What game code has compressed itself Lune's serde opens at once.

	Lune reads a model file in the background, which only the thread of the test itself may wait for. A game thread
	that asks sleeps until the next frame begins (MockEncoding.pump, called by World:Frame); what was unpacked once is
	kept for the whole process, by Lune and not as a string: bodies are megabytes, and the collector would count them double.
]]

local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local Heap = require("./Heap")

local MockEncoding = {}

local function u32(n: number): string
	return string.pack("<I4", n)
end

local function chunk(name: string, body: string, raw: number?): string
	return name .. u32(if raw then #body else 0) .. u32(raw or #body) .. u32(0) .. body
end

-- A frame that holds `text` as it is.
local function plainFrame(text: string): string
	return "\x28\xB5\x2F\xFD\x20" .. string.char(#text) .. string.sub(u32(#text * 8 + 1), 1, 3) .. text
end

local function contentSize(frame: string): number
	local descriptor = string.byte(frame, 5)
	local single = bit32.extract(descriptor, 5) == 1
	local at = 6 + (if single then 0 else 1) + ({ 0, 1, 2, 4 })[bit32.band(descriptor, 3) + 1]
	local flag = bit32.extract(descriptor, 6, 2)
	if flag == 0 then
		assert(single, "the zstd frame does not say how long it is")
		return string.byte(frame, at)
	elseif flag == 1 then
		return (string.unpack("<I2", frame, at)) + 256
	end
	return (string.unpack(if flag == 2 then "<I4" else "<I8", frame, at))
end

MockEncoding.Busy = 0

local function unpacked(frame: string): any -- the instance whose Value it is
	assert(string.sub(frame, 1, 4) == "\x28\xB5\x2F\xFD", "not a zstd frame")
	local size = contentSize(frame)
	local head = u32(0) .. u32(5) .. "Value" .. "\x01" .. u32(size)
	local class = u32(0) .. u32(17) .. "BinaryStringValue" .. "\0" .. u32(1) .. string.pack(">I4", 0)
	local file = "<roblox!\x89\xFF\r\n\x1A\n\0\0"
		.. u32(1)
		.. u32(1)
		.. string.rep("\0", 8)
		.. chunk("INST", class)
		.. chunk("PROP", plainFrame(head) .. frame, #head + size)
		.. chunk("PRNT", "\0" .. u32(1) .. string.pack(">I4", 0) .. string.pack(">I4", 1))
		.. chunk("END\0", "</roblox>")
	-- Lune does this beside us: our thread rests, and whoever drives it must wait for Lune, not for the game.
	MockEncoding.Busy += 1
	local ok, model = pcall(roblox.deserializeModel, file)
	MockEncoding.Busy -= 1
	assert(ok, tostring(model))
	return model[1]
end

function MockEncoding.unzstd(frame: string): string
	local value = unpacked(frame)
	local out = value.Value
	value:Destroy()
	return out
end

-- Two characters at a time: 12 bits.
local pairOf: { [number]: number } = {}
do
	local digits = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	for a = 1, 64 do
		for b = 1, 64 do
			pairOf[string.byte(digits, a) + string.byte(digits, b) * 256] = (a - 1) * 64 + b - 1
		end
		pairOf[string.byte(digits, a) + 61 * 256] = (a - 1) * 64 -- "x="
	end
	pairOf[61 + 61 * 256] = 0
end

function MockEncoding.unbase64(input: buffer): buffer
	local length = buffer.len(input)
	assert(length % 4 == 0, "not base64")
	local pad = if length == 0 or buffer.readu8(input, length - 1) ~= 61
		then 0
		elseif buffer.readu8(input, length - 2) == 61 then 2
		else 1
	local out = buffer.create(length // 4 * 3)
	local to = 0
	for at = 0, length - 4, 4 do
		local bits = pairOf[buffer.readu16(input, at)] * 4096 + pairOf[buffer.readu16(input, at + 2)]
		buffer.writeu8(out, to, bits // 65536)
		buffer.writeu8(out, to + 1, bits // 256)
		buffer.writeu8(out, to + 2, bits)
		to += 3
	end
	if pad == 0 then
		return out
	end
	local short = buffer.create(to - pad)
	buffer.copy(short, 0, out, 0, to - pad)
	return short
end

local MOST = 8 * 1048576 -- bytes of unpacked frames that stay; the one nobody asked for the longest goes first
local known: { [string]: any } = {} -- by the hash of the frame
local order: { string } = {}
local held = 0
local waiting: { any } = {}

local function open(frame: buffer | string, key: string): any
	local out = known[key]
	if out then
		table.insert(order, table.remove(order, table.find(order, key)) :: string)
		return out
	end
	local text = if type(frame) == "buffer" then buffer.tostring(frame) else frame
	out = unpacked(text)
	held += contentSize(text)
	known[key] = out
	table.insert(order, key)
	while held > MOST and #order > 1 do
		local old = known[order[1]]
		held -= #old.Value
		old:Destroy() -- Lune keeps an instance until somebody says so
		known[table.remove(order, 1) :: string] = nil
	end
	return out
end

-- Does what game threads of this world asked for. Runs in the thread of the test.
function MockEncoding.pump(world)
	for i = #waiting, 1, -1 do
		local job = waiting[i]
		if job.world == world then
			table.remove(waiting, i)
			open(job.frame, job.key)
			world.sched:spawn(job.thread)
		end
	end
end

local own: { [buffer]: boolean } = setmetatable({}, { __mode = "k" }) :: any -- packed by CompressBuffer

function MockEncoding.install(mock)
	mock.define("EncodingService", {
		methods = {
			Base64Decode = function(_, input: buffer): buffer
				Heap.Pace()
				return MockEncoding.unbase64(input)
			end,
			CompressBuffer = function(_, input: buffer, algorithm, level: number?): buffer
				Heap.Pace()
				if algorithm.Name ~= "Zstd" then
					error("the mock only knows Zstd", 2)
				end
				local out = buffer.fromstring(serde.compress("zstd", buffer.tostring(input), level or 1))
				own[out] = true
				return out
			end,
			DecompressBuffer = function(self, input: buffer, algorithm): buffer
				Heap.Pace()
				if algorithm.Name ~= "Zstd" then
					error("the mock only knows Zstd", 2)
				end
				if own[input] then
					return buffer.fromstring(serde.decompress("zstd", buffer.tostring(input)))
				end
				local key, world = serde.hash("sha1", input), mock.recOf(self).world
				if not known[key] and world.sched.running then
					local frame = buffer.tostring(input)
					table.insert(
						waiting,
						{ world = world, frame = frame, key = key, thread = coroutine.running() }
					)
					coroutine.yield()
				end
				return buffer.fromstring(open(input, key).Value)
			end,
		},
	})
end

return MockEncoding
