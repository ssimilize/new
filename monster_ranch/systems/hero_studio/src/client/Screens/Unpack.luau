--[[
	Unpack: four seconds for a parcel. It drops onto the stage, jumps three times, Gulp cannot wait and swallows it whole, and what
	comes out again sits on her. Then its name, how far its set is, and one question: keep it on?
	A piece of four or five stars has its moment first: dark, a cone of light (Room:Moment).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)
local shared = ReplicatedStorage.Systems.HeroStudio
local Look = require(shared.Look)
local Rows = require(shared.Rows)
local Rules = require(shared.Rules)
local Sets = require(shared.Sets)
local Slots = require(shared.Slots)

local Cloth = require(script.Parent.Parent.Cloth)
local Room = require(script.Parent.Parent.Room)

local PLACE = CFrame.new(4.2, 1.5, 5.6) -- beside her, on the stage
local LAND, JUMPS, GONE, BACK, CARD = 0.45, 1.9, 2.25, 2.65, 3.2 -- seconds
local RARE, STAYS = 4, 1.5 -- stars; seconds her moment takes before the card comes

return {
	Build = function(ctx)
		local UI, Stage = Cloth(ctx), ctx.Stage
		local Make, Motion = UI.Make, UI.Motion
		local root = Make("Frame", {
			Name = "HeroUnpack",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})
		local stop: any

		local function page(): any
			local save = ctx.Store:Get("profile.HeroStudio")
			local look = Rules.look(save)
			local room = Room.open(ctx, Look.dress(look))
			room:Share(0.36)
			local shown = Live.Value(nil :: any) -- the piece, once it is out
			local round = Live.Value(1)
			local serial = 0
			local clear: any, halt: any = nil, nil
			Live.Cleanup(function()
				if clear then
					halt()
					clear()
				end
			end)

			local function wearing(row: any): any
				local with = Look.copy(look)
				with.wear[row.slot] = row.id
				return with
			end

			local function open()
				serial += 1
				local mine = serial
				shown(nil)
				room:Dress(Look.dress(look))
				room:View("both")
				room:Pose("ready", "surprised", BACK)
				local thing = ctx.World.Kit:Put("toon/studio_parcel", room.Home * PLACE, {
					parent = room.folder,
					shadow = false,
				})
				local row: any = nil
				local asked = false
				local new: any = nil -- she with the piece, made while Gulp chews
				task.spawn(function()
					local fine, answer = ctx.Net:Request("Unpack")
					asked = true
					row = fine and Rows.ById[answer.path]
					if row and mine == serial then
						new = Look.dress(wearing(row))
						room:Warm(new)
					end
				end)
				local time, done, patience, chews = 0, {}, 6, 6
				local function once(name: string, at: number, fn: () -> ()): boolean
					if time >= at and not done[name] then
						done[name] = true
						fn()
					end
					return done[name] == true
				end
				local function drop()
					if thing then
						ctx.World.Kit:Drop(thing)
						thing = nil
					end
				end
				clear = drop
				halt = Motion.run(function(dt: number): boolean
					if mine ~= serial or not root.Parent then
						drop()
						return false
					end
					-- Nothing begins before Gulp and she are there, unless the phone is hopeless.
					if time == 0 and patience > 0 and not (Room.ready(ctx) and room.Hero:Ready()) then
						patience -= dt
						return true
					end
					-- The answer of the server is waited for with the parcel still on the stage, and Gulp chews until the new
					-- piece is made: it is on her in the moment she is seen again.
					if time + dt >= BACK and not done.back and new and chews > 0 and not room:Warmed(new) then
						chews -= dt
					elseif time + dt < JUMPS or asked then
						time += dt
					end
					if asked and not row then
						ctx.Router:Close("Unpack")
						return false
					end
					once("land", LAND, function()
						Stage.Sound:Play("bounce")
						Stage.Fx:Burst("land", room.Home * PLACE * CFrame.new(0, -1.2, 0), { size = 0.7 })
						Stage.Buzz("light")
					end)
					for i = 1, 3 do
						once("jump" .. i, LAND + 0.1 + i * 0.4, function()
							Stage.Sound:Play("rustle")
							Stage.Buzz("light")
						end)
					end
					once("bite", JUMPS, function()
						room:Bite()
						Stage.Sound:Play("gulp")
					end)
					once("gone", GONE, function()
						drop()
						Stage.Buzz("medium")
					end)
					once("back", BACK, function()
						room:Spit()
						room:Dress(new)
						local view = Slots.ById[row.slot].view
						view = if view == "back" then "behind" else view
						-- In her moment all of her is seen; then one looks at the piece.
						room:View(if row.tier >= RARE then "both" else view)
						if Slots.ById[row.slot].kind == "fx" then
							room:Effect(row.path)
						end
						Stage.Buzz("heavy")
						if row.tier >= RARE then
							room:Moment(row)
							return
						end
						room:Pose("star", "joy", 1.6)
						Stage.Sound:Play("star")
						Stage.Fx:Burst(
							if row.tier >= 3 then "rare" else "stars",
							room.Hero:Middle().Position,
							{ size = 1 }
						)
					end)
					if thing then
						local at = CFrame.new()
						if time < LAND then
							at = CFrame.new(0, 14 * (1 - (time / LAND) ^ 2), 0)
								* CFrame.Angles(0, 0, 1 - time / LAND)
						elseif time < JUMPS then
							local beat = ((time - LAND) / 0.4) % 1
							at = CFrame.new(0, math.sin(beat * math.pi) * (0.5 + (time - LAND) * 0.7), 0)
								* CFrame.Angles(0, time * 2, math.sin(time * 22) * 0.1)
						else
							local s = math.clamp((time - JUMPS) / (GONE - JUMPS), 0, 1)
							at = CFrame.new(-4.2 * s, 4 * math.sin(s * math.pi) + 3 * s, -9.4 * s)
								* CFrame.Angles(s * 5, 0, 0)
						end
						thing:PivotTo(room.Home * PLACE * at)
					end
					if
						once("card", CARD + (if row and row.tier >= RARE then STAYS else 0), function()
							if row.tier >= RARE then
								local view = Slots.ById[row.slot].view
								room:View(if view == "back" then "behind" else view)
							end
							shown(row)
						end)
					then
						return false
					end
					return true
				end)
			end
			Motion.watch(function()
				return round()
			end, function()
				open() -- also the first time
			end)

			local function keep(row: any)
				look = wearing(row)
				local now = ctx.Store:Get("profile.HeroStudio")
				local code = Look.code(look)
				task.spawn(function()
					ctx.Net:Request("Save", { outfit = now.on, code = code })
				end)
				Stage.Sound:Play("pop")
			end
			local function on()
				local now = ctx.Store:Get("profile.HeroStudio")
				if now and #now.bag > 0 then
					round(Live.Untrack(function()
						return round()
					end) + 1)
				else
					ctx.Router:Close("Unpack")
				end
			end

			return {
				function()
					local row = shown()
					if not row then
						return nil
					end
					local set = row.set and Sets.ById[row.set]
					local spring
					local card, sticker = UI.Sticker({
						Name = "Found",
						Kind = "paper",
						Shape = "card",
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.75, 0.5),
						Size = UDim2.fromOffset(236, if set then 246 else 184),
						ZIndex = 5,
						Children = {
							-- Its stars stand on the upper edge of the card.
							UI.Row({
								Name = "Stars",
								Gap = 2,
								Position = UDim2.fromOffset(0, -18),
								Size = UDim2.new(1, 0, 0, 28),
								ZIndex = 6,
								Children = (function()
									local list = {}
									for i = 1, row.tier do
										list[i] = UI.Icon("star", { Size = 28, LayoutOrder = i })
									end
									return list
								end)(),
							}),
							UI.Text({
								Text = row.name,
								Style = "title",
								On = "paper",
								Position = UDim2.fromOffset(12, 12),
								Size = UDim2.new(1, -24, 0, 34),
								Wrap = false,
							}),
							set and UI.Text({
								Text = set.name,
								Style = "body",
								On = "paper",
								Muted = true,
								Position = UDim2.fromOffset(12, 48),
								Size = UDim2.new(1, -24, 0, 20),
								Wrap = false,
							}),
							set and UI.Bar({
								Value = function()
									local found, all = Rules.set(ctx:Use("profile.HeroStudio")(), set.id)
									return found / math.max(1, all)
								end,
								Kind = "good",
								Text = function()
									local found, all = Rules.set(ctx:Use("profile.HeroStudio")(), set.id)
									return found .. " / " .. all
								end,
								Raw = true,
								Position = UDim2.fromOffset(20, 78),
								Size = UDim2.new(1, -40, 0, 24),
							}),
							UI.Button({
								Name = "Keep",
								Text = "Keep it on",
								Icon = "check",
								Kind = "main",
								Width = 200,
								Wants = true,
								AnchorPoint = Vector2.new(0.5, 1),
								Position = UDim2.new(0.5, 0, 1, -70),
								Do = function()
									keep(row)
									on()
								end,
							}),
							UI.Button({
								Name = "Later",
								Text = "Put it away",
								Kind = "plain",
								Big = "small",
								Width = 200,
								AnchorPoint = Vector2.new(0.5, 1),
								Position = UDim2.new(0.5, 0, 1, -14),
								Do = on,
							}),
						},
					})
					spring = Motion.spring(0.4, 4, 0.42, function(s)
						sticker.swell(s, (1 - s) * 14)
					end)
					spring:To(1)
					return card
				end,
			}
		end

		return {
			Root = root,
			Modal = false,
			Open = function()
				stop = UI.Mount(root, page)
			end,
			Close = function()
				local old = stop
				stop = nil
				if old then
					old()
				end
			end,
		}
	end,
}
