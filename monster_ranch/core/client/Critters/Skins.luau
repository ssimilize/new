--[[
	Skins: a body's own texture in the colours of a coat or a mega. The picture is read once, every pixel gets the
	colour its brightness stands for, and the result is baked, shared by all pets of that form in that coat. Eyes
	stay dark, light spots stay light, so a coat never blurs a face.

		skins:Get(form, look, fn)   fn(content) when it is painted; returns a function that gives it back
		skins:Destroy()

	Painting is cut in slices of at most SLICE seconds a frame. Where the game may not read its textures (or an old
	client cannot) fn is never called and the pet keeps her own colours: the coat's lights and effects do not need it.
]]

local AssetService = game:GetService("AssetService")

local Rig = require(script.Parent.Rig)

local Skins = {}
Skins.__index = Skins

local SIDE = 512 -- pixels; the old textures are 1024, a pet is rarely larger than that on the screen
local SLICE = 0.001
local KEEP = 8 -- painted skins kept although nobody wears them

export type Look = {
	stops: { { any } }, -- { brightness, colour }, from dark to light
	strength: number, -- 1 = nothing of the old colours is left
	eyes: number?, -- below this brightness a pixel stays what it is
}

function Skins.new()
	return setmetatable({ made = {}, queue = {}, idle = 0, dead = false }, Skins)
end

-- What each brightness 0..255 becomes: how much of the old colour stays, and what is added to red, green and blue.
function Skins.ramp(look: Look): { number }
	local out = table.create(1024)
	local stops, strength, eyes = look.stops, look.strength, look.eyes or 0.13
	for i = 0, 255 do
		local t = i / 255
		local colour = stops[#stops][2]
		for s = 2, #stops do
			if t <= stops[s][1] then
				local a, b = stops[s - 1], stops[s]
				colour = a[2]:Lerp(b[2], math.clamp((t - a[1]) / math.max(1e-6, b[1] - a[1]), 0, 1))
				break
			end
		end
		-- Softly from "leave it" to "all new", or the eyes would get a hard ring.
		local share = strength * math.clamp((t - eyes) / 0.08, 0, 1)
		table.insert(out, 1 - share)
		table.insert(out, colour.R * 255 * share)
		table.insert(out, colour.G * 255 * share)
		table.insert(out, colour.B * 255 * share)
	end
	return out
end

-- Recolours rows first to last of an RGBA picture. Pure, so a spec can look at it.
function Skins.paint(pixels: buffer, width: number, first: number, last: number, ramp: { number })
	local read, write = buffer.readu8, buffer.writeu8
	for at = first * width * 4, (last + 1) * width * 4 - 4, 4 do
		local r, g, b = read(pixels, at), read(pixels, at + 1), read(pixels, at + 2)
		local i = (r * 77 + g * 141 + b * 38) // 256 * 4
		local stay = ramp[i + 1]
		if stay < 1 then
			write(pixels, at, r * stay + ramp[i + 2])
			write(pixels, at + 1, g * stay + ramp[i + 3])
			write(pixels, at + 2, b * stay + ramp[i + 4])
		end
	end
end

function Skins:_make(form: string, look: Look): Content?
	local assets = AssetService :: any
	local uri = "rbxassetid://" .. Rig.get(form).body.texture
	local source = assets:CreateEditableImageAsync(Content.fromUri(uri))
	assert(source, "no room for the picture")
	local image, size = source, source.Size
	if size.X > SIDE then
		image = assets:CreateEditableImage({ Size = Vector2.new(SIDE, SIDE) })
		if not image then
			source:Destroy()
			error("no room for the picture")
		end
		image:DrawImageTransformed(
			Vector2.new(SIDE / 2, SIDE / 2),
			Vector2.new(SIDE / size.X, SIDE / size.Y),
			0,
			source,
			{ CombineType = Enum.ImageCombineType.Overwrite, SamplingMode = Enum.ResamplerMode.Default }
		)
		source:Destroy()
		size = Vector2.new(SIDE, SIDE)
	end
	local pixels = image:ReadPixelsBuffer(Vector2.zero, size)
	local ramp = Skins.ramp(look)
	local since = os.clock()
	for row = 0, size.Y - 1 do
		Skins.paint(pixels, size.X, row, row, ramp)
		if os.clock() - since > SLICE then
			task.wait()
			since = os.clock()
		end
	end
	image:WritePixelsBuffer(Vector2.zero, size, pixels)
	local result, content = assets:CreateDataModelContentAsync((Content :: any).fromObject(image))
	image:Destroy()
	assert(result == Enum.CreateContentResult.Success, tostring(result))
	return content
end

function Skins:_work()
	if self.working then
		return
	end
	self.working = true
	task.spawn(function()
		while #self.queue > 0 and not self.dead do
			local skin = table.remove(self.queue, 1)
			if skin.users > 0 then
				local ok, content = pcall(self._make, self, skin.form, skin.look)
				if ok and not self.dead then
					skin.content = content
					for fn in skin.waiting do
						fn(content)
					end
				else
					skin.failed = true
					self.failed = content -- why, for whoever asks (README)
				end
				table.clear(skin.waiting)
			else
				self.made[skin.key] = nil
			end
		end
		self.working = false
	end)
end

function Skins:Get(form: string, name: string, look: Look, fn: (Content) -> ()): () -> ()
	local key = form .. "/" .. name
	local skin = self.made[key]
	if not skin then
		skin = { key = key, form = form, look = look, users = 0, waiting = {} }
		self.made[key] = skin
		table.insert(self.queue, skin)
	elseif skin.users == 0 and skin.content then
		self.idle -= 1
	end
	skin.users += 1
	if skin.content then
		fn(skin.content)
	elseif not skin.failed then
		skin.waiting[fn] = true
		self:_work()
	end
	local back = false
	return function()
		if back then
			return
		end
		back = true
		skin.waiting[fn] = nil
		skin.users -= 1
		if skin.users == 0 and skin.content then
			self.idle += 1
			if self.idle > KEEP then
				for other, one in self.made do
					if one.users == 0 and one.content then
						self.made[other] = nil
						self.idle -= 1
						break
					end
				end
			end
		end
	end
end

function Skins:Destroy()
	self.dead = true
	table.clear(self.made)
	table.clear(self.queue)
end

return Skins
