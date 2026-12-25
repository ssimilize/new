--[[
	Skins: a body's own picture in the colours of a coat. Every pixel gets the colour its brightness stands for, and the result is
	baked and shared: one picture for each shape in each coat, however many wear it. Eyes stay dark, light spots stay light, so a
	coat never blurs a face.

		skins:Over(key, kept, name, look, fn, ahead?) -> back    for a body from the workshop or of a stuff. key: which body;
		                                        kept: its picture (Kept), one for each of its frames; name: the coat;
		                                        fn(frames, ramp) when it is painted, at once if it is there already
		skins:Get(form, name, look, fn) -> back  for one of the old bodies, whose picture is an asset; fn(content)
		skins:Tidy(seconds)                     so much time has gone by: lets go of what nobody has worn for a while
		skins:Weight() -> MB, count             skins:Destroy()
		    back() gives it back

	Painting is cut in slices of at most SLICE seconds a frame, whoever asked first comes first. Where the game may not read an asset
	(or an old client cannot) fn is never called and the pet keeps her own colours: the coat's lights and effects do not need it.

	Whose assets: only `Get` reads any, the pictures of the old Bodies. They were uploaded under one account and load in a game of that
	account only. No built place holds Bodies (default.project.json leaves it out), so a player never comes here: every monster of today
	is drawn by code and goes through `Over`, which needs no asset.
]]

local AssetService = game:GetService("AssetService")

local Cover = require(script.Parent.Parent.Cover) :: any
local Kept = require(script.Parent.Kept)
local Rig = require(script.Parent.Rig)
local Shapes = require(script.Parent.Shapes)

local Skins = {}
Skins.__index = Skins

local SIDE = 512 -- pixels; the old textures are 1024, a pet is rarely larger than that on the screen
local SLICE = 0.001
local IDLE = 20 -- seconds a painted skin stays although nobody wears it
local PIXEL = 4 * 4 / 3 / 1024 / 1024 -- MB with the smaller copies the engine makes of a picture

function Skins.new()
	return setmetatable({ made = {}, queue = {}, dead = false }, Skins)
end

-- Recolours rows first to last of an RGBA picture. Pure, so a spec can look at it.
function Skins.paint(pixels: buffer, width: number, first: number, last: number, ramp: { number })
	local read, write = buffer.readu8, buffer.writeu8
	for at = first * width * 4, (last * width + width - 1) * 4, 4 do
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

-- Lets a frame pass whenever this one has had its share.
local function pacer(): () -> ()
	local more = Cover.Work(SLICE)
	return function()
		if not more() then
			task.wait()
			more = Cover.Work(SLICE)
		end
	end
end

function Skins:_over(skin: any)
	local rest = pacer()
	local frames = {}
	for i, kept in skin.kept do
		local pixels, side = Kept.paint(kept, skin.ramp, rest)
		frames[i] = Shapes.paint(pixels, side)
		skin.mb += side * side * PIXEL
		rest()
	end
	return frames
end

function Skins:_make(skin: any): Content?
	local rig = Rig.get(skin.form)
	local assets = AssetService :: any
	local uri = "rbxassetid://" .. rig.body.texture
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
	local ramp, rest = skin.ramp, pacer()
	for row = 0, size.Y - 1 do
		Skins.paint(pixels, size.X, row, row, ramp)
		rest()
	end
	image:WritePixelsBuffer(Vector2.zero, size, pixels)
	local result, content = assets:CreateDataModelContentAsync((Content :: any).fromObject(image))
	image:Destroy()
	assert(result == Enum.CreateContentResult.Success, tostring(result))
	skin.mb = size.X * size.Y * PIXEL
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
				local ok, content = pcall(if skin.kept then self._over else self._make, self, skin)
				if ok and not self.dead then
					skin.content = content
					for fn in skin.waiting do
						fn(content, skin.ramp)
					end
				else
					skin.failed = true
					self.failed = content -- why, for whoever asks (README)
				end
				table.clear(skin.waiting)
			end
			if skin.users == 0 and not skin.content then
				self.made[skin.key] = nil
			end
		end
		self.working = false
	end)
end

-- Who wears it now goes before what is painted ahead.
function Skins:_first(skin: any)
	skin.ahead = false
	local at = table.find(self.queue, skin)
	if not at then
		return
	end
	table.remove(self.queue, at)
	local to = 1
	while self.queue[to] and not self.queue[to].ahead do
		to += 1
	end
	table.insert(self.queue, to, skin)
end

function Skins:_get(skin: any, fn: (any, { number }) -> (), ahead: boolean?): () -> ()
	if not self.made[skin.key] then
		skin.ramp, skin.users, skin.waiting, skin.mb, skin.ahead =
			Kept.ramp(skin.look, skin.kept and skin.kept[1].middle, skin.kept and skin.kept[1].spread),
			0,
			{},
			0,
			true
		self.made[skin.key] = skin
		table.insert(self.queue, skin)
	end
	skin = self.made[skin.key]
	skin.users += 1
	if skin.content then
		fn(skin.content, skin.ramp)
	elseif not skin.failed then
		skin.waiting[fn] = true
		if skin.ahead and not ahead then
			self:_first(skin)
		end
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
		skin.idle = 0
	end
end

function Skins:Get(form: string, name: string, look: Kept.Look, fn: (Content, { number }) -> ()): () -> ()
	return self:_get({ key = form .. "/" .. name, form = form, look = look }, fn)
end

function Skins:Over(
	key: string,
	kept: { any },
	name: string,
	look: Kept.Look,
	fn: ({ Content }, { number }) -> (),
	ahead: boolean?
): () -> ()
	return self:_get({ key = key .. ":" .. name, kept = kept, look = look }, fn, ahead)
end

function Skins:Tidy(seconds: number)
	for key, skin in self.made do
		if skin.users == 0 and (skin.content or skin.failed) then
			skin.idle += seconds
			if skin.idle > IDLE then
				self.made[key] = nil
			end
		end
	end
end

function Skins:Weight(): (number, number)
	local mb, count = 0, 0
	for _, skin in self.made do
		if skin.content then
			mb += skin.mb
			count += 1
		end
	end
	return mb, count
end

function Skins:Destroy()
	self.dead = true
	table.clear(self.made)
	table.clear(self.queue)
end

return Skins
