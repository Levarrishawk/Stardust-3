-- The sanctuary cell serializes runs. Shared data pins each run to its original service.
NabooMass = ScreenPlay:new {screenplayName = "NabooMass", numberOfActs = 1}
registerScreenPlay("NabooMass", false)
NabooMassMenu = {}

local M, P = NabooMass, NabooParish
local calendar = NabooMassCalendar
local weeks = calendar.weeks
local function get(key) return readData("NabooMass:" .. key) end
local function set(key,value) writeData("NabooMass:" .. key,value) end
local function log(line) print("[NabooMass] " .. line) end
local function later(cell,method,delay,token)
	createEvent(math.max(1,math.ceil(delay)),M.screenplayName,method,cell,token)
end

-- Each row begins at Eastern Sunday midnight. Never use the host's local time.
function M:weekAt(now)
	local lo,hi = 0,#weeks+1
	while hi-lo > 1 do
		local mid = math.floor((lo+hi)/2)
		if weeks[mid][1]*1000 <= now then lo=mid else hi=mid end
	end
	if lo==#weeks and now >= (weeks[lo][1]+604800)*1000 then return hi end
	return lo
end

local function upcoming(now)
	local i = M:weekAt(now)
	if i==0 or (weeks[i] and now > weeks[i][2]*1000) then return i+1 end
	return i
end

-- Retain the Sunday indices for replay. Reserve #weeks+1 for the end-of-calendar
-- sentinel. Both sorts of appointment can be pinned by ID across Director workers.
local specials = calendar.specials
local offset = #weeks+1
local dates = {}
for i,row in ipairs(weeks) do dates[i]=row end
for j,row in ipairs(specials) do dates[offset+j]=row end

-- December 25 has two openings at the same local date boundary.
-- Search by opening time so a 23:55 gathering can cross into the next day.
local function specialAt(now)
	local lo,hi = 0,#specials+1
	while hi-lo>1 do
		local mid=math.floor((lo+hi)/2)
		if specials[mid][2]*1000<=now then lo=mid else hi=mid end
	end
	return lo
end

local function nextEvent(now)
	local sunday,j = upcoming(now),specialAt(now-1)+1
	if specials[j] and (not weeks[sunday] or specials[j][2]<weeks[sunday][2]) then
		return offset+j
	end
	return sunday
end

local function slot(i)
	local row = dates[i]
	return "NabooMass:" .. row[3] .. ":" .. (row[5] or "1000")
end

local function title(i)
	local row = dates[i]
	if not row then return "Outside the parish calendar" end
	local info = calendar.services[row[4]]
	return row[3] .. " " .. (info and info.name or row[4])
end

-- Cache one service per Lua state. Different Director workers may handle successive ticks.
local cached
local function complete(script,info)
	local cues = script.cues
	if type(cues)~="table" or #cues~=info.count then return false end
	local lines = 0
	for _,cue in ipairs(cues) do
		if type(cue)~="table" or type(cue[1])~="number" or cue[1]<=0 or not cue[2] then return false end
		if cue[3] or cue[4] then
			if not cue[3] or type(cue[4])~="string" or #cue[4]==0 or #cue[4]>180 then return false end
			lines=lines+1
		end
	end
	return lines==info.spoken and cues[1][2]=="preparation" and cues[#cues][2]=="parish"
end

function M:scriptFor(i)
	local key = dates[i] and dates[i][4]
	local info = calendar.services[key]
	if not info then return end
	if cached and cached.key==key then return cached end
	local load,err = loadfile((calendar.root or "scripts/screenplays/cities/naboo_mass/") .. key .. ".lua")
	if not load then log(tostring(err)) return end
	local ok,script = pcall(load)
	if not ok or type(script)~="table" or script.key~=key or not complete(script,info) then
		log("Invalid service for " .. key)
		return
	end
	cached=script
	return cached
end

function M:active() return get("index") ~= 0 end

local function finish(cell,result)
	if not M:active() then return end
	local scheduled,i = get("scheduled")==1,get("week")
	set("index",0)
	set("scheduled",0)
	if scheduled then setQuestStatus(slot(i),result) end
	log((scheduled and "Scheduled" or "Manual") .. " " .. title(i) .. " " .. result)
	if cell and cell==P:room() then P:rest(cell) end
end

local function advance(cell,index)
	local i = get("week")
	local cues = assert(M:scriptFor(i),"service unavailable").cues
	local opening = dates[i][2]*1000
	if index > #cues then finish(cell,"completed") return end
	local cue = cues[index]
	if index == 2 and get("scheduled") == 1 then
		if getTimestampMilli() > opening + 30000 then finish(cell,"missed") return end
		setQuestStatus(slot(i),"opened")
	end
	local duration = P:stage(cell,cue,index > 1 and cues[index-1][2],cues[index+1]) or cue[1]
	if index == 1 then
		duration = get("scheduled") == 1 and math.max(1,opening-getTimestampMilli()) or 30000
	end
	if cue[3] then P:speak(cue[3],cue[4]) end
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

local function begin(cell,i,scheduled)
	if M:active() then return "Mass is already in progress." end
	if not dates[i] or not calendar.services[dates[i][4]] then return title(i) .. " is not available yet." end
	if not scheduled then
		local now = getTimestampMilli()
		local current = nextEvent(now-30000)
		local row = dates[current]
		local reserve = calendar.services[dates[i][4]].reserve
		if row and calendar.services[row[4]] and not getQuestStatus(slot(current))
			and now >= row[2]*1000-300000-reserve and now <= row[2]*1000+30000 then
			return "The scheduled service is about to begin."
		end
	end
	if not P:ready() then return "The parish roster is incomplete. Check the server log." end
	local script = M:scriptFor(i)
	if not script or not complete(script,calendar.services[dates[i][4]]) then
		return title(i) .. " is incomplete. Mass has not started."
	end
	if scheduled then setQuestStatus(slot(i),"gathering") end
	local run = get("run")+1
	set("run",run)
	set("week",i)
	set("scheduled",scheduled and 1 or 0)
	set("index",1)
	log((scheduled and "Scheduled" or "Manual") .. " " .. title(i) .. " gathering, run " .. run)
	M:tick(cell,run .. "/1")
	if not M:active() then return "Service interrupted. Check the server log." end
	return title(i) .. " gathering has begun. The procession starts in 30 seconds."
end

local function schedule(cell,i)
	local serial = get("alarm")+1
	set("alarm",serial)
	if not dates[i] then log("End of parish calendar.") return end
	local delay = dates[i][2]*1000-300000-getTimestampMilli()
	-- Limit check-ins to one week even if the clock predates the exported calendar.
	later(cell,"gather",math.min(delay,604800000),serial .. "/" .. i)
end

function M:arm(cell)
	local now = getTimestampMilli()
	local function recover(i)
		if not dates[i] then return end
		local state = getQuestStatus(slot(i))
		if state=="opened" then
			setQuestStatus(slot(i),"interrupted")
		elseif now>dates[i][2]*1000 and (not state or state=="gathering") then
			setQuestStatus(slot(i),"missed")
		end
	end
	recover(self:weekAt(now))
	local j = specialAt(now)
	if j>0 then
		recover(offset+j)
		if j>1 and specials[j-1][3]==specials[j][3] then recover(offset+j-1) end
	end
	schedule(cell,nextEvent(now))
end

function M:gather(cell,token)
	local serial,i = token:match("^(%d+)/(%d+)$")
	i=tonumber(i)
	if not cell or cell~=P:room() or tonumber(serial)~=get("alarm") or not dates[i] then return end
	local now,opening = getTimestampMilli(),dates[i][2]*1000
	if now < opening-300000 then schedule(cell,i) return end
	-- The next opening can be another evening or Easter morning.
	schedule(cell,nextEvent(math.max(opening+1,now)))
	local state = getQuestStatus(slot(i))
	if state and state~="gathering" then return end
	if now>opening+30000 or self:active() then setQuestStatus(slot(i),"missed") return end
	local message = begin(cell,i,true)
	if not self:active() then
		if getQuestStatus(slot(i))~="interrupted" then setQuestStatus(slot(i),"unavailable") end
		log(message)
	end
end

local function authorized(player,priest)
	if not player or not priest or not SceneObject(player):isPlayerCreature()
		or priest ~= P:actor("priest") or SceneObject(player):getParentID() ~= P.cell
		or not SceneObject(player):isInRangeWithObject3d(priest,30) then return end
	local ghost = CreatureObject(player):getPlayerObject()
	if ghost and PlayerObject(ghost):hasGodMode() then return P:room() end
end

local options = {
	[131] = "Mass status", [132] = "Start this week's Mass", [133] = "Stop Mass",
	[134] = "Preview next Sunday",
	[135] = "Start Ash Wednesday", [136] = "Start Maundy Thursday",
	[137] = "Start Good Friday", [138] = "Start Easter Vigil",
	[139] = "Start Midnight Mass", [140] = "Start Christmas Day Mass",
}

local annual = {[135]="ash", [136]="maundy", [137]="good_friday", [138]="easter_vigil"}

function NabooMassMenu:fillObjectMenuResponse(priest,menu,player)
	if not authorized(player,priest) then return end
	for i = 131,140 do LuaObjectMenuResponse(menu):addRadialMenuItem(i,3,options[i]) end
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
	local now = getTimestampMilli()
	if action == 132 or action == 134 then
		message = begin(cell,action==132 and self:weekAt(now) or upcoming(now),false)
	elseif annual[action] or action==139 or action==140 then
		-- Both Christmas rehearsals select the same year's cycle. The following
		-- 10 AM slot may be in the Sunday table or in the annual table.
		local best
		for j,row in ipairs(specials) do
			local matches = row[4]==annual[action] or (action>=139 and row[5]=="0000")
			if matches and (not best or math.abs(row[2]*1000-now)<math.abs(dates[best][2]*1000-now)) then
				best = offset+j
			end
		end
		if action==140 and best then best=nextEvent(dates[best][2]*1000+1) end
		message = begin(cell,best,false)
	elseif action == 133 then
		message = self:active() and "Mass stopped. Residents remain in church." or "No Mass is running."
		finish(cell,"stopped")
	elseif self:active() then
		local i,index = get("week"),get("index")-1
		local script = self:scriptFor(i)
		local cue = script and script.cues[index]
		message = title(i) .. " - " .. (cue and (cue[2] .. " (" .. index .. "/" .. #script.cues .. ")") or "starting")
	else
		local i,nextWeek = self:weekAt(now),nextEvent(now)
		local function status(j)
			if not dates[j] or not calendar.services[dates[j][4]] then return "unavailable" end
			return getQuestStatus(slot(j)) or "scheduled"
		end
		local row = dates[nextWeek]
		local time = row and ({["0000"]="midnight",["1900"]="7 PM",["2000"]="8 PM"})[row[5]] or "10 AM"
		message = "Mass at rest. " .. title(i) .. " (" .. status(i) .. "). Next " .. time .. " Eastern: " .. title(nextWeek) .. " (" .. status(nextWeek) .. ")."
	end
	CreatureObject(player):sendSystemMessage(message)
end
