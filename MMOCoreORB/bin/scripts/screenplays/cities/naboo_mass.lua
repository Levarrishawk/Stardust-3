-- One reviewed Sunday only. All run mutations execute under the sanctuary cell's event lock.
NabooMass = ScreenPlay:new {screenplayName = "NabooMass", numberOfActs = 1}
registerScreenPlay("NabooMass", false)
NabooMassMenu = {}

local M, P = NabooMass, NabooParish
local cues = NabooAdventII.cues
local opening = NabooAdventII.opening * 1000
local preparation = opening - cues[1][1]
local slot = "NabooMass:2026-12-06:1000"
local function get(key) return readData("NabooMass:" .. key) end
local function set(key,value) writeData("NabooMass:" .. key,value) end
local function log(line) print("[NabooMass] " .. line) end
local function later(cell,method,delay,token)
	createEvent(math.max(1,math.ceil(delay)),M.screenplayName,method,cell,token)
end

function M:active() return get("index") ~= 0 end

local function finish(cell,result)
	if not M:active() then return end
	local scheduled = get("scheduled") == 1
	set("index",0)
	set("scheduled",0)
	if scheduled then setQuestStatus(slot,result) end
	log((scheduled and "Scheduled" or "Manual") .. " Advent II " .. result)
	if cell and cell == P:room() then P:rest(cell) end
end

local function advance(cell,index)
	if index > #cues then finish(cell,"completed") return end
	local cue = cues[index]
	if index == 2 and get("scheduled") == 1 then
		if getTimestampMilli() > opening + 30000 then finish(cell,"missed") return end
		setQuestStatus(slot,"opened")
	end
	local duration = P:stage(cell,cue,index > 1 and cues[index-1][2]) or cue[1]
	if index == 1 then
		duration = get("scheduled") == 1 and math.max(1,opening-getTimestampMilli()) or 30000
	end
	if cue[3] then
		local speaker = P:actor(cue[3])
		if not speaker then error("missing speaker " .. cue[3]) end
		spatialChatInCell(speaker,cue[4],"say")
	end
	set("index",index+1)
	later(cell,"tick",duration,get("run") .. "/" .. (index+1))
end

function M:tick(cell,token)
	local run,index = token:match("^(%d+)/(%d+)$")
	index = tonumber(index)
	if not self:active() or tonumber(run) ~= get("run") or index ~= get("index") then return end
	if not cell or cell ~= P:room() then finish(nil,"interrupted") return end
	local ok,err = pcall(advance,cell,index)
	if not ok then
		log("Cue " .. index .. " failed: " .. tostring(err))
		finish(cell,"interrupted")
	end
end

-- A partial pilot must never turn into a shortened public service.
local function complete()
	if #cues ~= 352 then return false end
	local lines = 0
	for _,cue in ipairs(cues) do
		if type(cue[1]) ~= "number" or cue[1] <= 0 or not cue[2] then return false end
		if cue[3] or cue[4] then
			if not cue[3] or type(cue[4]) ~= "string" or #cue[4] == 0 or #cue[4] > 180 then return false end
			lines = lines+1
		end
	end
	return lines == 308
end

local function begin(cell,scheduled)
	if M:active() then return "Mass is already in progress." end
	if not P:ready() then return "The parish roster is incomplete. Check the server log." end
	if not complete() then return "The Advent II script is incomplete. Mass has not started." end
	local now = getTimestampMilli()
	-- Keep a manual run from occupying the only scheduled opening.
	if not scheduled and not getQuestStatus(slot) and now >= preparation-3600000 and now <= opening+30000 then
		return "The scheduled Advent II service is about to begin."
	end
	if scheduled then setQuestStatus(slot,"gathering") end
	local run = get("run")+1
	set("run",run)
	set("scheduled",scheduled and 1 or 0)
	set("index",1)
	log((scheduled and "Scheduled" or "Manual") .. " Advent II gathering, run " .. run)
	M:tick(cell,run .. "/1")
	if not M:active() then return "Service interrupted. Check the server log." end
	return "Advent II gathering has begun. The procession starts in 30 seconds."
end

function M:arm(cell)
	local state = getQuestStatus(slot)
	if state == "opened" then
		setQuestStatus(slot,"interrupted")
		log("Interrupted after opening. Use the priest's menu to replay.")
		return
	end
	if state and state ~= "gathering" then return end
	local now = getTimestampMilli()
	if now > opening then
		setQuestStatus(slot,"missed")
		log("Scheduled opening passed. Advent II remains available on demand.")
		return
	end
	local serial = get("alarm")+1
	set("alarm",serial)
	-- Core3's event delay is a uint32 in milliseconds.
	later(cell,"gather",math.min(86400000,preparation-now),tostring(serial))
end

function M:gather(cell,token)
	if not cell or cell ~= P:room() or tonumber(token) ~= get("alarm") then return end
	local now = getTimestampMilli()
	if now < preparation then self:arm(cell) return end
	if self:active() then return end
	local state = getQuestStatus(slot)
	if state and state ~= "gathering" then return end
	if now > opening+30000 then setQuestStatus(slot,"missed") return end
	set("alarm",get("alarm")+1)
	local message = begin(cell,true)
	if not self:active() then log(message) end
end

local function authorized(player,priest)
	if not player or not priest or not SceneObject(player):isPlayerCreature()
		or priest ~= P:actor("priest") or SceneObject(player):getParentID() ~= P.cell
		or not SceneObject(player):isInRangeWithObject3d(priest,30) then return end
	local ghost = CreatureObject(player):getPlayerObject()
	if ghost and PlayerObject(ghost):hasGodMode() then return P:room() end
end

local options = {
	[131] = "Mass status", [132] = "Start Advent II Mass", [133] = "Stop Mass",
}

function NabooMassMenu:fillObjectMenuResponse(priest,menu,player)
	if not authorized(player,priest) then return end
	for i = 131,133 do LuaObjectMenuResponse(menu):addRadialMenuItem(i,3,options[i]) end
end

function NabooMassMenu:handleObjectMenuSelect(priest,player,action)
	local cell = authorized(player,priest)
	if cell and options[action] then
		local who = SceneObject(player):getObjectID()
		local source = SceneObject(priest):getObjectID()
		-- The native radial callback supplies a Lua float (e.g. 132.0). The event expects digits.
		later(cell,"admin",1,string.format("%d/%d/%d",who,source,action))
	end
	return 0
end

function M:admin(cell,token)
	local who,source,action = token:match("^(%d+)/(%d+)/(%d+)$")
	action = tonumber(action)
	if not cell or not options[action] then return end
	local player,priest = getSceneObject(tonumber(who)),getSceneObject(tonumber(source))
	if cell ~= authorized(player,priest) then return end
	local message
	if action == 132 then
		message = begin(cell,false)
	elseif action == 133 then
		message = self:active() and "Mass stopped. Residents remain in church." or "No Mass is running."
		finish(cell,"stopped")
	else
		local i = get("index")-1
		local part = cues[i] and (cues[i][2] .. " (" .. i .. "/" .. #cues .. ")") or "at rest"
		message = "Advent II: " .. part .. ". Dec 6, 2026 at 10 AM Eastern: " .. (getQuestStatus(slot) or "scheduled") .. "."
	end
	CreatureObject(player):sendSystemMessage(message)
end
