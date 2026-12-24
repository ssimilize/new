--[[
	Booth: the shop of a tailor and himself, drawn once: in the street (Shop) and, without its roof, behind her while she tries
	something on (Room).

		local booth = Booth.new(ctx, cframe, parent, row, { roof?, stand = CFrame })     row of shared/Tailors; stand: where he is in it
		booth:Step(dt, eye?)          eye = what he looks at
		booth:Mood(name, seconds?)    systems/folk, World/Body: wave cheer point ...; then calm again
		booth:Snip()                  a snap with the beak and a hop
		booth:Destroy()
		Booth.ready(ctx, row) -> boolean      are its things made? Asked once, they begin to be
]]

local Booth = {}
Booth.__index = Booth

local BACK = CFrame.Angles(0, math.pi, 0) -- the folk look along -Z, a shop is open to +Z

function Booth.ready(ctx: any, row: any): boolean
	return ctx.World.Kit:Expect({ row.things.shop, row.things.roof, row.things.spool })
end

function Booth.new(ctx: any, cframe: CFrame, parent: Instance, row: any, options: any): any
	local Kit, Folk = ctx.World.Kit, ctx:Get("Folk")
	local self: any = setmetatable({
		ctx = ctx,
		things = { Kit:Put(row.things.shop, cframe, { parent = parent }) },
		time = 0,
	}, Booth)
	if options.roof then
		table.insert(self.things, Kit:Put(row.things.roof, cframe, { parent = parent, shadow = true }))
	end
	self.place = cframe * options.stand
	if Folk and Folk.Body then
		-- Until lane folk has said yes to a rig that is not one of its own rows, the shop stands there without him.
		local fine, body = pcall(Folk.Body, Folk, parent, row.look)
		if fine then
			self.body = body
			body:Place(self.place * BACK)
		end
	end
	return self
end

function Booth:Mood(name: string, seconds: number?)
	if self.body then
		self.body:Mood(name)
		self.calm = self.time + (seconds or 1.6)
	end
end

function Booth:Snip()
	self.ctx.Stage.Sound:Play("click", { at = self.place.Position })
	if self.body then
		self.body:Hop(0.5)
	end
end

function Booth:Step(dt: number, eye: Vector3?)
	self.time += dt
	if not self.body then
		return
	end
	if self.calm and self.time > self.calm then
		self.calm = nil
		self.body:Mood("calm")
	end
	self.body:Look(eye)
	self.body:Step(dt)
end

function Booth:Destroy()
	if self.body then
		self.body:Destroy()
	end
	for _, thing in self.things do
		self.ctx.World.Kit:Drop(thing)
	end
end

return Booth
