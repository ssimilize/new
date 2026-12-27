--[[
	Path: the one line at the top that says what comes now, as long as the beginning lasts (shared/First). What she has done gets a tick
	first, then the next one comes. At her hideout a card with one button gives her the first thing to build, for nothing. More light is
	said when it comes: it is what makes monsters grow.

		local path = Path.new(ctx, { Save = fn(path), Pour = fn() -> phase | false, Who = fn() -> name })
		path:Step(dt, open)     a few times a second. open = the first minute is over
		path.said               the id of what stands there now, for specs: a step, "pour", "light", "done", or nil
		path:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local First = require(ReplicatedStorage.Systems.Story.First)

local TICK = 1.3 -- seconds a done one stays with its tick
local LAST = 7 -- and the last word
local AGAIN = 30 -- seconds until the card at the hideout comes once more, if she has not built yet

local Path = {}
Path.__index = Path

function Path.new(ctx: any, env: any): any
	return setmetatable({ ctx = ctx, env = env, row = nil, said = nil, tick = 0, card = 0, pool = nil }, Path)
end

function Path:_say(id: string?, text: any, icon: string?)
	self.said = id
	local Hud = self.ctx:Get("Hud")
	if Hud and Hud.Path then
		Hud:Path(if id then { Text = text, Icon = icon } else nil)
	end
end

-- Her own ground, for the first time: one button, and the first thing stands there.
function Path:_card(dt: number)
	local Hud, Home = self.ctx:Get("Hud"), self.ctx:Get("Home")
	self.card -= dt
	if self.card > 0 or not Hud or not Home or not Home.Here or not Home:Here() or Home:Placing() then
		return
	end
	self.card = AGAIN
	Hud:Gift({
		Key = "hideout",
		Text = "Your hideout!",
		Icon = "hammer",
		Seconds = AGAIN - 5,
		Art = function(side: number)
			return Hud.Kit.Icon("home", { Size = side, On = "page" })
		end,
		Do = function()
			Home:First()
		end,
	})
end

function Path:_light()
	local pool = self.ctx.Store:Get("session.Big.pool")
	local was = self.pool
	self.pool = pool or was
	local Hud = self.ctx:Get("Hud")
	if Hud and pool and was and pool > was then
		local n = pool - was
		Hud:Toast({
			Text = if n == 1
				then "+1 light: your monsters can grow more"
				else { "+%d light: your monsters can grow more", n },
			Icon = "sun",
			Seconds = 3.5,
		})
	end
end

function Path:Step(dt: number, open: boolean)
	local seen = self.env.Save(".seen") or {}
	local on = open and First.on(seen)
	if not on and not self.row then
		self.pool = nil
		return
	end
	self:_light()
	if self.tick > 0 then
		self.tick -= dt
		if self.tick > 0 then
			return
		elseif self.said == "done" then
			self.row = nil
			self:_say(nil)
			return
		end
	end
	local Friends = self.ctx:Get("Friends")
	local new = if on
		then First.row({
			seen = seen,
			team = Friends and #Friends:Team() or 1,
			pour = self.env.Pour(),
			who = self.env.Who(),
		})
		else nil
	local old = self.row
	if old and (not new or new.id ~= old.id) and seen[old.id] and not old.ticked then
		old.ticked, self.tick = true, TICK
		self.ctx.Stage.Sound:Play("ready", {})
		self:_say(old.id, old.text, "check")
		return
	elseif not new then
		self.tick = LAST
		self:_say("done", "Well done! Now go wherever you like", "star")
		return
	elseif not old or new.id ~= old.id or new.n ~= old.n then
		self.row = new
		self:_say(new.id, new.text, new.icon)
	end
	if new.id == "place" then
		self:_card(dt)
	end
end

function Path:Destroy()
	self.row = nil
	self:_say(nil)
end

return Path
