--[[
	Build: the player arranges the ranch, with one thumb. The camera looks down on the grass; a tap picks a thing up, a finger
	anywhere pushes it along, and it always sits on a free place: the nearest one to where the finger wants it.

		local build = Build.new(ctx, troupe, { chest = fn })      chest(): the player asks for the chest
		build:Open(id?)          with an id: that one is in the hand at once
		build:Close()            what is in the hand goes where it was
		build.On, build.Hand     Live: arranging; what is in the hand { id, slot? } or false
		build:Step(dt)  build:Focus() -> Vector3?     where the camera looks, for whoever asks what is near

	A new piece is drawn at once and asked for afterwards; when the server says no it goes back into the chest and says why.
]]

local replicated = game:GetService("ReplicatedStorage")
local Config = require(replicated.Systems.Decor.Config)
local Decor = require(replicated.Content.Decor)
local Live = require(replicated.Packages.Live)
local Rules = require(replicated.Systems.Decor.Rules)

local Piece = require(replicated.Systems.Decor.World.Piece)

local Build = {}
Build.__index = Build

local LOST = "Connection problem"
local EYE = Vector3.new(0, 34, 31) -- from what it looks at, in the frame of the plot
local AHEAD = 13 -- studs in front of the player a new thing appears
local TAP = 9 -- pixels of the thumb: less is a tap
local REACH = 3 -- studs a tap may miss
local LIFT = 1.1

function Build.new(ctx: any, troupe: any, options: any)
	local self = setmetatable({
		ctx = ctx,
		troupe = troupe,
		options = options,
		On = Live.Value(false),
		Hand = Live.Value(false),
		look = Vector3.zero,
		seen = Vector3.zero,
	}, Build)
	return self
end

-- ─── The controls ────────────────────────────────────────────────────────────────────

function Build:_bar()
	local UI = self.ctx.UI
	self.ctx.Bin:Add(UI.Hud:Add({
		id = "decor_bar",
		slot = "bottom",
		order = 1,
		build = function()
			local function held(): boolean
				return self.Hand() ~= false
			end
			local function idle(): boolean
				return not held()
			end
			return UI.Make("Frame", {
				Name = "DecorBar",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(330, 92),
				Visible = self.On,
				Children = {
					UI.Text({
						Text = function()
							local hand = self.Hand()
							return if hand then Decor.ById[hand.id].name else "Tap a thing to move it"
						end,
						Style = "head",
						On = "sky",
						Size = UDim2.fromOffset(330, 26),
					}),
					UI.Row({
						Gap = 10,
						Align = "center",
						Position = UDim2.fromOffset(0, 32),
						Size = UDim2.fromOffset(330, 54),
						Children = {
							UI.Round({
								Icon = "bag",
								Name = "DecorAway",
								LayoutOrder = 1,
								Visible = held,
								Do = function()
									self:Away()
								end,
							}),
							UI.Round({
								Icon = "turn",
								Name = "DecorTurn",
								LayoutOrder = 2,
								Visible = held,
								Do = function()
									self:Turn()
								end,
							}),
							UI.Button({
								Text = "Here!",
								Icon = "check",
								Kind = "main",
								Name = "DecorPut",
								Width = 130,
								LayoutOrder = 3,
								Visible = held,
								Do = function()
									self:Put()
								end,
							}),
							UI.Button({
								Text = "Chest",
								Icon = "bag",
								Name = "DecorChest",
								Width = 130,
								LayoutOrder = 4,
								Visible = idle,
								Do = function()
									self:Close()
									self.options.chest()
								end,
							}),
							UI.Button({
								Text = "Done",
								Icon = "check",
								Kind = "main",
								Name = "DecorDone",
								Width = 130,
								LayoutOrder = 5,
								Visible = idle,
								Do = function()
									self:Close()
								end,
							}),
						},
					}),
				},
			})
		end,
	}))
end

-- ─── Open and close ──────────────────────────────────────────────────────────────────

function Build:Open(id: string?)
	local ctx = self.ctx
	if not self.On() then
		local me = self.troupe.me()
		if not me then
			return -- in the air there is no grass
		end
		local at = self.troupe.plot:PointToObjectSpace(me)
		self.me = at
		self.look = Vector3.new(math.clamp(at.X, -46, 46), 0, math.clamp(at.Z - AHEAD, -46, 46))
		self.seen = self.look
		if not self.bar then -- built when it is first needed, not at the start
			self.bar = true
			self:_bar()
		end
		self.On(true)
		self.troupe:Quiet(true)
		ctx.UI.Hud:Only("decor", { "decor_bar" })
		self.camera = ctx.Stage.Camera:Take({
			name = "Decor.Build",
			priority = 10,
			blend = 0.5,
			step = function(dt: number)
				self.seen = self.seen:Lerp(self.look, 1 - math.exp(-6 * dt))
				local target = self.seen + Vector3.new(0, 1.5, 0)
				return self.troupe.plot * CFrame.lookAt(target + EYE, target), 55
			end,
		})
		self.glass = ctx.UI.Glass({
			Down = function(finger)
				self:_down(finger)
			end,
			Move = function(finger)
				self:_move(finger)
			end,
			Up = function(finger)
				self:_up(finger)
			end,
		})
		ctx.Cue:Publish("Placing", true)
	end
	if id then
		self:_take(id)
	end
end

function Build:Close()
	if not self.On() then
		return
	end
	self:_back()
	self.glass()
	self.camera:Release(0.5)
	self.camera, self.glass, self.finger = nil, nil, nil
	self.On(false)
	self.troupe:Quiet(false)
	self.ctx.UI.Hud:Only("decor", nil)
	self.ctx.Cue:Publish("Placing", false)
	if self.fresh and not self.fresh.gone then
		self.options.welcome(self.fresh)
	end
	self.fresh = nil
end

function Build:Focus(): Vector3?
	return if self.On() then (self.troupe.plot * CFrame.new(self.seen)).Position else nil
end

-- ─── In the hand ─────────────────────────────────────────────────────────────────────

function Build:_placed(): any
	return self.troupe:Planned()
end

-- The free place nearest to a point; the thing stays where it is when there is none.
function Build:_aim(X: number, Z: number): boolean
	local hand = self.hand
	hand.X, hand.Z = X, Z
	local x, z = Rules.near(self:_placed(), hand.id, X, Z, hand.slot)
	if not x or not z then
		return false
	end
	if hand.x ~= x or hand.z ~= z then
		hand.x, hand.z = x, z
		self.ctx.Stage.Sound:Play("tick", { pitch = 1.1 + 0.02 * ((x + z) % 5), volume = 0.4 })
		self.ctx.Stage.Buzz("light")
	end
	return true
end

function Build:_ring()
	local hand = self.hand
	local ring = Instance.new("Part")
	ring.Name = "DecorRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Anchored, ring.CanCollide, ring.CanQuery, ring.CanTouch, ring.CastShadow =
		true, false, false, false, false
	ring.Material = Enum.Material.SmoothPlastic
	ring.Color, ring.Transparency = Color3.fromRGB(255, 226, 120), 0.45
	ring.Size = Vector3.new(0.12, hand.piece.Size * 2, hand.piece.Size * 2)
	ring.Parent = self.troupe.folder
	hand.ring = ring
end

function Build:_spot(): any
	local hand = self.hand
	return { id = hand.id, x = hand.x, z = hand.z, turn = hand.turn }
end

function Build:_lift(hand: any)
	self.hand = hand
	hand.piece.held = true
	hand.piece:Goal("all", "up", LIFT)
	hand.piece:Kick("all", "fat", 0.2)
	hand.piece:Sound("pick")
	self:_ring()
	self.Hand({ id = hand.id, slot = hand.slot })
end

function Build:_take(id: string)
	self:_back()
	if Rules.count(self:_placed()) >= Config.MOST then
		self:_say("The ranch is full. Put something away first.")
		return
	end
	local x, z = Rules.near(self:_placed(), id, self.look.X, self.look.Z)
	if not x or not z then
		x, z = Rules.near(self:_placed(), id, 8, 18)
	end
	if not x or not z then
		self:_say("The ranch is full. Put something away first.")
		return
	end
	local spot = { id = id, x = x, z = z, turn = 0 }
	local piece = Piece.new(self.troupe, id, self.troupe:Frame(spot))
	self.troupe.loose = piece
	self:_lift({ id = id, piece = piece, x = x, z = z, X = x * Config.CELL, Z = z * Config.CELL, turn = 0 })
	self.look = Vector3.new(x * Config.CELL, 0, z * Config.CELL)
end

-- Up from the grass, whatever is nearest to the finger.
function Build:Pick(slot: string)
	local piece, spot = self.troupe.pieces[slot], self.troupe.want[slot]
	if not piece or not spot then
		return
	end
	self:_back()
	self:_lift({
		id = spot.id,
		slot = slot,
		piece = piece,
		x = spot.x,
		z = spot.z,
		X = spot.x * Config.CELL,
		Z = spot.z * Config.CELL,
		turn = spot.turn,
		was = piece.At,
	})
end

function Build:_letGo(): any
	local hand = self.hand
	self.hand = nil
	hand.ring:Destroy()
	hand.piece.held = nil
	hand.piece:Goal("all", "up", 0)
	self.Hand(false)
	return hand
end

-- Nothing is decided: it goes back to where it came from.
function Build:_back()
	if not self.hand then
		return
	end
	local hand = self:_letGo()
	if hand.slot then
		hand.piece:Move(hand.was)
	else
		self:_drop(hand.piece)
	end
end

function Build:_drop(piece: any)
	if self.troupe.loose == piece then
		self.troupe.loose = nil
	end
	piece:Destroy()
end

function Build:Turn()
	local hand = self.hand
	if hand then
		hand.turn = (hand.turn + 1) % 8
		hand.piece:Kick("all", "fat", 0.15)
		self.ctx.Stage.Sound:Play("whoosh", { pitch = 1.5, volume = 0.4 })
	end
end

function Build:_say(why: any)
	self.ctx.UI.Toast({ Text = tostring(why), Icon = "hand", Kind = "bad" })
end

-- Every answer may get lost once or twice on a train.
function Build:_ask(action: string, args: any): (boolean, any)
	local ok, data
	for try = 1, 3 do
		ok, data = self.ctx.Net:Request(action, args)
		if ok or string.sub(tostring(data), 1, #LOST) ~= LOST then
			break
		end
		task.wait(0.4 * try)
	end
	return ok, data
end

function Build:Put()
	if not self.hand then
		return
	end
	local spot = self:_spot()
	local hand = self:_letGo()
	local piece = hand.piece
	local slot = hand.slot
	piece:Move(self.troupe:Frame(spot))
	self.troupe:Pop(piece)
	self.ctx.Stage.Buzz("medium")
	self.fresh = piece
	if slot then
		local want = self.troupe.want
		local before = want[slot]
		want[slot] = spot
		task.spawn(function()
			local ok, why = self:_ask("Move", { slot = slot, x = spot.x, z = spot.z, turn = spot.turn })
			if not ok and not piece.gone then
				want[slot] = before
				piece:Move(self.troupe:Frame(before))
				self:_say(why)
			end
		end)
		return
	end
	self.troupe.loose = nil
	self.troupe:Expect(piece, spot)
	task.spawn(function()
		local ok, why = self:_ask("Place", spot)
		if ok then
			self.troupe:Arrived(piece, why.slot, spot)
		elseif piece.Slot == nil then
			self.troupe:Forget(piece)
			if not piece.gone then
				piece:Burst("smoke", nil, { size = 2 })
				self:_drop(piece)
			end
			self:_say(why)
		end
	end)
end

-- Into the chest again. Nothing is ever lost.
function Build:Away()
	if not self.hand then
		return
	end
	local hand = self:_letGo()
	hand.piece:Burst("smoke", nil, { size = hand.piece.Size / 3 })
	hand.piece:Sound("pop", 0.7)
	if not hand.slot then
		self:_drop(hand.piece)
		return
	end
	hand.piece:Goal("all", "fat", -0.9)
	task.spawn(function()
		local ok, why = self:_ask("Away", { slot = hand.slot })
		if not ok and not hand.piece.gone then
			hand.piece:Goal("all", "fat", 0)
			hand.piece:Move(hand.was)
			self:_say(why)
		end
	end)
end

-- ─── Fingers ─────────────────────────────────────────────────────────────────────────

-- Where on the grass a point of the screen lies, in the frame of the plot.
function Build:_ground(at: Vector2): Vector3?
	local ray = workspace.CurrentCamera:ScreenPointToRay(at.X, at.Y)
	local from = self.troupe.plot:PointToObjectSpace(ray.Origin)
	local way = self.troupe.plot:VectorToObjectSpace(ray.Direction)
	if way.Y > -0.05 then
		return nil
	end
	return from + way * (-from.Y / way.Y)
end

function Build:_down(finger: any)
	if self.finger or finger.Key then
		return
	end
	local ground = self:_ground(finger.At)
	if ground then
		local hand = self.hand
		self.finger = {
			it = finger,
			from = ground,
			X = if hand then hand.x * Config.CELL else self.look.X,
			Z = if hand then hand.z * Config.CELL else self.look.Z,
			hold = self.look, -- the camera keeps still under a finger, or the grass would run away from it
		}
	end
end

function Build:_move(finger: any)
	local mine = self.finger
	if not mine or mine.it ~= finger or finger.Moved.Magnitude < TAP then
		return
	end
	local ground = self:_ground(finger.At)
	if not ground then
		return
	end
	local way = ground - mine.from
	if self.hand then
		self:_aim(math.clamp(mine.X + way.X, -58, 58), math.clamp(mine.Z + way.Z, -58, 58))
	else
		-- With an empty hand the grass is pulled along.
		self.look = Vector3.new(
			math.clamp(self.look.X - way.X * 0.5, -48, 48),
			0,
			math.clamp(self.look.Z - way.Z * 0.5, -48, 48)
		)
		mine.from = self:_ground(finger.At) or mine.from
	end
end

function Build:_up(finger: any)
	local mine = self.finger
	if not mine or mine.it ~= finger then
		return
	end
	self.finger = nil
	local hand = self.hand
	if finger.Moved.Magnitude < TAP then
		local ground = self:_ground(finger.At)
		if not ground then
			return
		end
		local best, slot = math.huge, nil
		for key, spot in self.troupe.want do
			local size = Decor.ById[spot.id].size
			local far = ((spot.x * Config.CELL - ground.X) ^ 2 + (spot.z * Config.CELL - ground.Z) ^ 2) ^ 0.5
				- size
			if far < best then
				best, slot = far, key
			end
		end
		if slot and best < REACH and not (hand and hand.slot == slot) then
			if hand then
				self:Put() -- the one in the hand stays where it is, and the next one comes up
			end
			self:Pick(slot)
		elseif hand then
			self:_aim(ground.X, ground.Z)
		end
	end
	if self.hand then
		self.look = Vector3.new(
			math.clamp(self.hand.x * Config.CELL, -48, 48),
			0,
			math.clamp(self.hand.z * Config.CELL, -48, 48)
		)
	end
end

function Build:Step(dt: number)
	if self.On() and self.troupe.away() then
		self:Close()
		return
	end
	local hand = self.hand
	if not hand then
		return
	end
	local goal = self.troupe:Frame(self:_spot())
	local now = hand.piece.At
	if (now.Position - goal.Position).Magnitude > 0.02 or now.LookVector:Dot(goal.LookVector) < 0.9999 then
		hand.piece:Move(now:Lerp(goal, 1 - math.exp(-16 * dt)))
	end
	hand.ring.CFrame = goal * CFrame.new(0, 0.12, 0) * CFrame.Angles(0, 0, math.pi / 2)
end

return Build
