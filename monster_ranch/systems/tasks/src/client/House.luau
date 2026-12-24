--[[
	The house that breathes, as I see it (server/House): it lifts its skirts with every breath. When I come close it holds its breath, as
	long as it can, and then gasps. When I have made two real ones small it has to sneeze. Taken off, somebody blushing stands there.

		House.Init(ctx, shelf)        House.Now() -> nil | { key, held, lift }        what it does at the moment
]]
local Turner = require(script.Parent.Turner)

local CF, TURN = CFrame.new, CFrame.Angles
local SEE = 320 -- studs from which it is worth moving
local SHY = 34 -- studs at which it holds its breath
local HOLDS, GASPS = 3.2, 1.6 -- seconds
local BREATH = 3
local SNEEZE = 5.5 -- seconds between two

local House = {}

local ctx: any
local shelf: any
local turner: any
local laid: any = nil -- the row of Land that stands somewhere else than it should
local now: any = { held = 0, lift = 0, time = 0, sneeze = 0 }

function House.Now(): any
	return laid and { key = laid.key, held = now.held, lift = now.lift } or nil
end

local function back()
	if laid then
		ctx:Get("Land"):Lay(laid, nil)
		laid = nil
	end
end

local function breathe(thing: any, row: any, near: number, dt: number)
	local deep = 0.55 * (1 + math.min(3, row.tries or 0) * 0.5)
	local wave = 0.5 - 0.5 * math.cos(now.time * 2 * math.pi / BREATH)
	local lift, tilt = deep * wave, 0.012 * wave
	if near < SHY then
		now.held += dt
		if now.held < HOLDS then
			-- so still; only its hat trembles a little at the end
			local tremble = math.max(0, now.held - HOLDS * 0.6) * 0.012
			lift, tilt = deep * 0.5, math.sin(now.time * 34) * tremble
		elseif now.held < HOLDS + GASPS then
			local t = (now.held - HOLDS) / GASPS
			if not now.gasped then
				now.gasped = true
				shelf.Stage.Sound:Play("whoosh", { at = thing.at, pitch = 1.5, volume = 0.5 })
			end
			lift, tilt = math.sin(t * math.pi) * (1.4 + deep), math.sin(t * math.pi * 3) * 0.03
		else
			now.held, now.gasped = 0, nil
		end
	else
		now.held, now.gasped = 0, nil
	end
	if row.sneezes then
		now.sneeze += dt
		local t = (now.sneeze - SNEEZE) / 0.7
		if t > 0 and t < 1 then
			if not now.sneezed then
				now.sneezed = true
				shelf.Stage.Sound:Voice(row.line, "surprised", { at = thing.at, body = 2 })
				shelf.Stage.Fx:Burst("poof", thing.at, { size = 2.4 })
			end
			lift, tilt = math.sin(t * math.pi) * 5, math.sin(t * math.pi * 2) * 0.09
		elseif t >= 1 then
			now.sneeze, now.sneezed = 0, nil
		end
	end
	now.lift += (lift - now.lift) * math.min(1, dt * 14)
	local pivot = CF(thing.at)
	ctx:Get("Land"):Lay(thing.row, CF(0, now.lift, 0) * pivot * TURN(tilt, 0, tilt * 0.6) * pivot:Inverse())
	laid = thing.row
end

local function step(dt: number)
	now.time += dt
	local ways = ctx.Store:Get("session.Tasks.ways")
	local row = ways and ways.house
	local Land = ctx:Get("Land")
	local thing = row and row.key and Land:Thing(row.key)
	if not thing then
		back()
		if turner then
			turner:Step(dt, 0, 0, 0, false) -- the row is gone: into my hands
			if not turner.thing then
				turner = nil
			end
		end
		return
	end
	if row.wait then
		back()
		turner = turner or Turner.new(shelf, row.wait.size, "house")
		turner:Step(dt, thing.x, thing.z, 0, false)
		return
	elseif turner then -- nobody came: off it goes
		turner:_gone(true)
		turner = nil
	end
	local me = shelf.Mount:Place().Position
	local far = math.sqrt((thing.x - me.X) ^ 2 + (thing.z - me.Z) ^ 2)
	if far > SEE or ctx:Get("Big"):Size(row.key, thing.natural) ~= thing.natural then
		back()
		return
	elseif laid and laid ~= thing then
		back()
	end
	breathe({ row = thing, at = Vector3.new(thing.x, shelf.Ground(thing.x, thing.z), thing.z) }, row, far, dt)
end

function House.Init(context: any, itsShelf: any)
	ctx, shelf = context, itsShelf
	ctx:OnStep(function(dt: number)
		step(dt * ctx.Stage.Time())
	end, { name = "House" })
	ctx.Bin:Add(function()
		back()
		if turner then
			turner:Destroy()
		end
	end)
end

return House
