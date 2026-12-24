--[[
	Skins: the pictures of packages/Craft/Tiles on the things of the kit. Painted on this client, never uploaded.

	Two coats, because the engine offers two that are each half as good (design/engine-facts.md, "Pictures and relief"):
	  the base      baked into MeshPart.TextureContent: on every device, smooth at any distance, multiplied with the paint
	  the surface   a SurfaceAppearance of live pictures with relief and shine: only on things near the camera and not on
	                weak devices. Live pictures flicker far away and cost 1.2 MB a craft, so at most LIVE crafts have one.

		local skins = Skins.new(kernel, laid, live?)      laid(tile, content) when a base is ready: Kit lays it on. live = so
		                                                  many crafts may have a surface (default LIVE)
		skins:Base(tile) -> Content or nil         nil = is being painted, `laid` will tell
		skins:Surface(tile) -> SurfaceAppearance   to clone; nil = not yet, or too many others are in use: ask again later
		skins:Used(tile)                           something near still wears it (say it at least every IDLE seconds)
		skins.Now = true                           from now on what is asked for is painted at once, in the caller (pictures)
		skins:Megabytes() -> number, live          what all pictures weigh, and how many crafts have a surface
		skins:Destroy()

	A surface that nothing used for IDLE seconds may be taken away when another craft needs its place. Destroying its
	pictures would turn every clone to glass, so clones must be gone before: Kit takes them off when a thing is far.
]]

local AssetService = game:GetService("AssetService")
local Packages = game:GetService("ReplicatedStorage").Packages
local Cover = require(script.Parent.Parent.Cover) :: any
local Tiles = require(Packages.Craft.Tiles)

type Any = any

local Skins = {}
Skins.__index = Skins

local SLICE = 0.002 -- seconds of painting a frame
local LIVE = 3
local IDLE = 6
local BASE_MB, LIVE_MB = 0.35, 1.2

function Skins.new(kernel: Any, laid: (string, any) -> (), live: number?)
	return setmetatable({
		_kernel = kernel,
		_laid = laid,
		_most = live or LIVE,
		_base = {}, -- [tile] = Content
		_live = {}, -- [tile] = { surface, images, used }
		_jobs = {}, -- tiles to paint
		_wants = {}, -- [tile] = { base, surface }
		_failed = {},
		_count = 0,
	}, Skins)
end

local function image(size: number, pixels: buffer): any
	local made = (AssetService :: Any):CreateEditableImage({ Size = Vector2.new(size, size) })
	if not made then
		error("no memory left for pictures", 0)
	end
	made:WritePixelsBuffer(Vector2.zero, Vector2.new(size, size), pixels)
	return made
end

local function content(object: any): any
	return (Content :: Any).fromObject(object)
end

function Skins:_bake(tile: string, painted: any)
	local source = image(painted.size, painted.base)
	local ok, result, baked = pcall(function()
		return (AssetService :: Any):CreateDataModelContentAsync(content(source))
	end)
	source:Destroy()
	if not ok or result ~= (Enum :: Any).CreateContentResult.Success then
		error("the bake gave " .. tostring(result), 0)
	end
	if not self._dead then
		self._base[tile] = baked
		self._laid(tile, baked)
	end
end

function Skins:_open(tile: string, painted: any)
	local images = {}
	local ok, surface = pcall(function()
		images.over = image(painted.size, painted.over)
		images.normal = image(painted.size, painted.normal)
		images.rough = image(Tiles.SHINE, painted.rough)
		images.metal = painted.metal and image(Tiles.METAL, painted.metal)
		return (AssetService :: Any):CreateSurfaceAppearanceAsync({
			ColorMap = content(images.over),
			NormalMap = content(images.normal),
			RoughnessMap = content(images.rough),
			MetalnessMap = if images.metal then content(images.metal) else nil,
		})
	end)
	if not ok or self._dead then
		for _, one in images do
			one:Destroy()
		end
		if not ok then
			error(surface, 0)
		end
		return
	end
	surface.Name = "Skin"
	self._live[tile] = { surface = surface, images = images, used = os.clock() }
end

function Skins:_make(tile: string, wants: any, rest: () -> ())
	local ok, problem = pcall(function()
		local painted = Tiles.paint(tile, rest)
		while not self._dead do
			if wants.base and not self._base[tile] then
				self:_bake(tile, painted)
			elseif wants.surface and not self._live[tile] then
				self:_open(tile, painted)
			else
				break
			end
		end
	end)
	if self._wants[tile] ~= wants then
		return -- somebody was in a hurry and has made it meanwhile
	end
	self._wants[tile] = nil
	if wants.surface and not self._live[tile] then
		self._count -= 1
	end
	if not ok and not self._dead then
		self._failed[tile] = true
		warn(string.format("[Skins] %s stays bare: %s", tile, tostring(problem)))
	end
end

-- One painter for all, a little a frame.
function Skins:_work()
	if self._busy then
		return
	end
	self._busy = true
	task.defer(function() -- never inside the caller: `laid` finds a kit that is done with what it was doing
		while #self._jobs > 0 and not self._dead do
			local tile = table.remove(self._jobs, 1)
			local wants = self._wants[tile] -- stays there while its tile is painted: who asks meanwhile adds to it
			if wants then
				local more = Cover.Work(SLICE)
				self:_make(tile, wants, function()
					if not more() then
						task.wait()
						more = Cover.Work(SLICE)
						if self._dead then
							error("gone", 0)
						end
					end
				end)
				task.wait()
			end
		end
		self._busy = false
	end)
end

function Skins:_want(tile: string, what: string)
	local wants = self._wants[tile]
	if not wants then
		wants = {}
		self._wants[tile] = wants
		table.insert(self._jobs, tile)
	end
	wants[what] = true
	if self.Now then
		self:_make(tile, wants, function() end)
	else
		self:_work()
	end
end

function Skins:Base(tile: string): any
	if not self._base[tile] and not self._failed[tile] and Tiles.Of[tile] then
		if self.Now or not (self._wants[tile] and self._wants[tile].base) then
			self:_want(tile, "base")
		end
	end
	return self._base[tile]
end

-- Takes the longest unused surface away. False = all are in use.
function Skins:_room(): boolean
	if self._count < self._most then
		return true
	end
	local oldest, at = nil, os.clock() - IDLE
	for tile, one in self._live do
		if one.used < at then
			oldest, at = tile, one.used
		end
	end
	if not oldest then
		return false
	end
	self:_close(oldest)
	return true
end

function Skins:_close(tile: string)
	local one = self._live[tile]
	self._live[tile] = nil
	self._count -= 1
	one.surface:Destroy()
	for _, picture in one.images do
		picture:Destroy()
	end
end

function Skins:Surface(tile: string): any
	local one = self._live[tile]
	if one then
		return one.surface
	end
	local wants = self._wants[tile]
	local asked = wants and wants.surface
	if self._failed[tile] or not Tiles.Of[tile] or (asked and not self.Now) then
		return nil
	end
	if asked or self:_room() then
		self._count += if asked then 0 else 1 -- its place is taken from now on
		self:_want(tile, "surface")
	end
	one = self._live[tile]
	return if one then one.surface else nil
end

function Skins:Used(tile: string)
	local one = self._live[tile]
	if one then
		one.used = os.clock()
	end
end

function Skins:Megabytes(): (number, number)
	local bases = 0
	for _ in self._base do
		bases += 1
	end
	return bases * BASE_MB + self._count * LIVE_MB, self._count
end

function Skins:Destroy()
	self._dead = true
	for tile in table.clone(self._live) do
		self:_close(tile)
	end
end

return Skins
