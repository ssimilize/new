--[[
	Weather: what hangs in the air of the Deep Sky, one kind for each of its eight rules, so that a zone is known with the
	picture painted behind it hidden by a floor or a cloud. It goes with the camera and costs two or three emitters.

		night     fireflies                    mirror    silver bubbles, all rising
		thick     drops of honey, big, slow    storm     sparks, and every few seconds a flash and thunder
		endless   stars that fall behind       twins     blue petals on the left, rose ones on the right
		planet    green leaves                 tide      spray that comes in waves

		local weather = Weather.new(ctx)
		weather:Rule(id | nil)   weather:Step(dt)   weather:Destroy()
]]

local Weather = {}
Weather.__index = Weather

local ROOM = Vector3.new(64, 40, 64)
local AHEAD = 30 -- studs in front of the camera
local WAVE = 6 -- seconds, the tide of the flight

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

-- { effect, colour, size, count, side }: side moves it out of the middle, in studs.
local AIR: { [string]: { { any } } } = {
	night = { { "embers", rgb(0xD9FF7A), 1.1, 3 } },
	mirror = { { "bubbles", rgb(0xE9DCFF), 1.5, 4 }, { "sparkle", rgb(0xFFFFFF), 0.9, 1 } },
	thick = { { "embers", rgb(0xFFB52E), 2.6, 3 }, { "bubbles", rgb(0xFFD36B), 1.1, 2 } },
	storm = { { "sparks", rgb(0xFFF08A), 1, 0.7 } },
	endless = { { "fever", rgb(0xFFE9B8), 1.3, 2.4 } },
	twins = { { "petals", rgb(0x45C8F0), 1.9, 4, -26 }, { "petals", rgb(0xFF6F91), 1.9, 4, 26 } },
	planet = { { "petals", rgb(0x6BDB5C), 1.9, 6 } },
	tide = { { "bubbles", rgb(0x7FF0E0), 1.2, 5 }, { "sparkle", rgb(0xCFFFF6), 1, 1.4 } },
}

function Weather.new(ctx: any): any
	return setmetatable({ ctx = ctx, things = {}, time = 0, next = 2, turn = 0 }, Weather)
end

function Weather:Rule(id: string?)
	if id == self.id then
		return
	end
	self:Clear()
	self.id = id
	for _, row in id and AIR[id] or {} do
		local room = Instance.new("Part")
		room.Name = "Weather"
		room.Anchored, room.CanCollide, room.CanQuery, room.CanTouch = true, false, false, false
		room.CastShadow, room.Transparency = false, 1
		room.Size = if row[5] then Vector3.new(ROOM.X / 2, ROOM.Y, ROOM.Z) else ROOM
		room.Parent = workspace
		table.insert(self.things, {
			room = room,
			side = row[5] or 0,
			loop = self.ctx.Stage.Fx:Loop(row[1], room, { colour = row[2], size = row[3], count = row[4] }),
		})
	end
	self:Step(0)
end

-- Never more than one in four seconds, and none for who asked for less motion.
function Weather:_flash()
	local ctx = self.ctx
	self.turn += 1
	self.next = 4 + self.turn * 2.7 % 3.5
	ctx.Stage.Sound:Play("thunder", { volume = 0.35, pitch = 0.85 + self.turn * 0.17 % 0.3 })
	if ctx.Prefs.Motion() then
		ctx.Stage.Light:Push("lightning", { exposure = 0.45, contrast = 0.25 }, 0.06):Release(0.7)
	end
end

function Weather:Step(dt: number)
	if not self.id then
		return
	end
	self.time += dt
	local eye = workspace.CurrentCamera.CFrame
	for _, thing in self.things do
		thing.room.CFrame = CFrame.new((eye * CFrame.new(thing.side, 0, -AHEAD)).Position)
		if self.id == "tide" then
			thing.loop:Set(0.35 + 0.65 * math.abs(math.sin(self.time / WAVE * 2 * math.pi)))
		end
	end
	if self.id == "storm" then
		self.next -= dt
		if self.next <= 0 then
			self:_flash()
		end
	end
end

function Weather:Clear()
	for _, thing in self.things do
		thing.loop:Stop()
		thing.room:Destroy()
	end
	table.clear(self.things)
	self.id = nil
end
Weather.Destroy = Weather.Clear

return Weather
