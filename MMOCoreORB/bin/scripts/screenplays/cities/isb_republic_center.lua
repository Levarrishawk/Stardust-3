-- The Last Republic. One isolated, sealed POB for QA. The lift pulse serializes
-- reservations and shared objectives. Only the officer's own file earns case credit.
IsbRepublicCenter = ScreenPlay:new {screenplayName = "IsbRepublicCenter"}
registerScreenPlay("IsbRepublicCenter", true)
IsbCenterMenu = {}
local S, sp = IsbRepublicCenter, "IsbRepublicCenter"
local J = require("managers.quest.journal")
local quest = J.key("crsc_isb_last_republic")
local root, zone, capacity = 1494100500, "coruscant", 8
local prefix = sp .. ":" .. root .. ":"
local function get(k) return readData(prefix .. k) end
local function set(k,v) writeData(prefix .. k,v) end
local function clear(k) deleteData(prefix .. k) end
local function obj(k)
	local id = get(k)
	if id > 0 then return getSceneObject(id) end
end
local function field(p,k) return readScreenPlayData(p,"ISBService",k) end
local function put(p,k,v) writeScreenPlayData(p,"ISBService",k,tostring(v)) end
local function oid(o) return SceneObject(o):getObjectID() end
local function parent(o) return SceneObject(o):getParentID() end
local function tell(p,msg) CreatureObject(p):sendSystemMessage(msg) end
local function imperial(p)
	return p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject() ~= nil
		and CreatureObject(p):isImperial()
end
local function warrant(p)
	local order = field(p,"leaveBrief")
	return field(p,"leaveStage") == "7" and field(p,"receiptMatched") == "1"
		and field(p,"clearance") == "suspended" and field(p,"detention") == "naval"
		and field(p,"navalAuthority") == "continuity" and (order == "register" or order == "witnesses")
end
local function sync(p,step)
	if not imperial(p) or not warrant(p) or J.done(p,quest) then return end
	-- Personal progress never rolls back when a new party has to reopen a room.
	local last = tonumber(field(p,"centerStage")) or 0
	step = math.max(step,last)
	if step > 7 then return end
	if step > last then put(p,"centerStage",step) end
	if not J.active(p,quest) then J.begin(p,quest,true) end
	for n = 0, step - 1 do
		if not J.taskDone(p,quest,n) then J.task(p,quest,n,"complete",false) end
	end
	if not J.taskActive(p,quest,step) then J.task(p,quest,step,"active",true) end
	if step == 0 then J.waypoint(p,quest,zone,-5695,0,-4929,"Level 1312 - Freight Interchange","Naval custody")
	elseif step == 7 then J.waypoint(p,quest,zone,-125,40,5472,"COMPNOR - Naval Provost","Executive records")
	elseif step ~= last or field(p,"centerPin") == "1" then J.clearWaypoint(p,quest) put(p,"centerPin",0) end
end
function S:invitation(p)
	if imperial(p) and warrant(p) and field(p,"centerRecords") ~= "1" then
		sync(p,0)
		tell(p,"Yularen: Freight interchange, Level 1312. Look for the manifest at the west shutter. Bring an Imperial detail.")
	end
end

local panels = {
	lift="object/tangible/furniture/all/frn_all_data_terminal_free_s2.iff",
	desk="object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff",
	archive="object/tangible/furniture/imperial/data_terminal_s3.iff",
	signal="object/tangible/furniture/imperial/data_terminal_s2.iff",
	book="object/tangible/furniture/imperial/data_terminal_s1.iff",
}
-- Cell, X, height, Z, yaw, style, caption, radial action, reading.
local posts = {
	{0,-5695,0,-4929.5,-90,"lift","Level 1312 - Freight Interchange","Examine freight manifest",
		"OFFICE OF CIVIL SUPPLY    /    Replacement crockery\n\nOne cup. Service of 1,100. Signed for at this shutter every month for five years. The counterfoil gives a second destination below the loading floor.\n\nA suspended ISB investigator with Yularen's warrant can reserve the lift. Imperial group members may follow individually. Up to eight. The party has two hours, with fifteen minutes to return after everyone leaves."},
	{1,3,0,253,180,"lift","Freight lift","Return to Level 1312","Return to the freight shutter. Your party can rejoin the same run while its reservation is active."},
	{2,-3,0,232,0,"desk","AC-11 - Office of Accreditation","Present Imperial credentials",
		"AC-11: I regret that the issuing authority is unknown to the Republic.\n\nYou show the droid the stores number on Meero's claim.\n\nAC-11: Civil Supply. One replacement. Welcome back.\n\nYou recognize the seal on the charter behind the desk. High Republic.\n\nAC-11: Your predecessor left for lunch a hundred and forty-three years ago. I have been keeping the desk. Index Nine has the evacuation register."},
	{4,0,0,178,0,"archive","Index Nine - Evacuation Register","Recover the register",
		"OFFICE OF THE CHANCELLOR    /    GREY WINDOW\n\nSeats assigned, 1,100. Seats occupied, blank.\n\nThe first volume bears the same High Republic seal as the charter. More than a century of empty returns. Then, five years ago, a single order to resume service.\n\nSigned, Aldren Kest. Six maintenance signatures follow.\n\nThe Judicial watch controls the passage beyond Registry."},
	{7,3,0,119,0,"book","Judicial watch - Relief book","Inspect the relief book",
		"Sarlo kept the same watch for five years. The last line is addressed to his relief.\n\n'When you are sworn in, ask them to read you the oath. They always leave out the last four words. To the Galactic Republic.'\n\nA cable runs south from his desk to the Exchange."},
	{10,-6,0,84,0,"signal","K-28 - Lok, 061","Isolate the first relay","A little girl laughs on the sixth count. Bench Six, Tarnis Signal Works. The lead runs to 114 on the opposite bank."},
	{10,6,0,74,0,"signal","K-28 - Talus, 114","Trace the return","A standby grid replaces the district line. Six separate work orders covered the changeover. Return 203 is on the west bank, nearest the broadcast booth."},
	{10,-6,0,64,0,"signal","K-28 - Corellia, 203","Close the private circuit","061 to 114. 114 to 203. 203 to 061. Three local tests on three worlds made one private circuit.\n\nThe six were keeping a government on the air. The last call came from the chamber. Enter by the Hall of Succession."},
	-- Objective 9 belongs to Kest. Keep the subsequent evidence and receipt IDs stable.
	{13,0,.8,0,0,"conversation","Aldren Kest (Deputy Director)","Speak to Kest at the Chancellor's rostrum"},
	{14,-2,0,-44,0,"archive","Executive Archive","Secure Kest's original records",
		"Two columns in the final volume. One names the officers of the Republic. The other lists the Imperial offices they occupy today. Kest signed both columns.\n\nSeal the original register with the volume. Each investigating officer must sign for their own evidence. The extraction lift is across the room."},
	{14,3,0,-44,0,"lift","Naval extraction","Return to the freight interchange","Naval Intelligence has a detail waiting at the freight shutter. Make sure each investigator has secured the records before leaving."},
	{25,-27,0,98,90,"book","Dining hall - Breakage return","Check the pattern","A blue ring just below the rim. One cup missing from the first service. The steward kept a place for the clerk who filed the claim."},
	{31,-23,0,38,90,"book","Chancellor's refuge","Read the occupancy card","The gilt nameplate reads only CHANCELLOR. A succession of names has been penciled onto the card below it. The last ink has faded to brown. No key was ever issued."},
	{21,-19,0,147,90,"book","Emergency infirmary","Read the last admission","The last casualty arrived with a crushed hand. His payment voucher lists him as a tool. Someone has written his name back in."},
	{16,18,0,205,-90,"book","Civilian quarters","Read the ration book","The head of household is marked DEPARTED. Two breakfasts have been collected against her name every morning since."},
	{20,20,0,160,-90,"desk","Testimony office - Interview desk","Take the clerk's statement","'They asked us how many beds were ready. Then they asked us to keep the beds ready and put the names in a drawer.'\n\nLieutenant Neris acknowledges the separate deposition."},
	{17,-30,0,183,90,"archive","Evacuation annex","Compare the seating returns","Six names transferred to the duty list. Two bear a Judicial escort stamp. A place in this register never proved that a passenger came willingly."},
	{32,23,0,38,-90,"book","Senate Records","Read the emergency order","The clerk has left a blank for the date of the Senate's next sitting. In the margin a second hand has written 'At the pleasure of the Chair.'"},
}
-- The critical path is shared. Optional depositions and receipts belong to the reader.
local actors = {
	{2,-6,0,230,0,"protocol",0}, {20,18,0,161,-90,"witness",0},
	{4,-3.8,0,178,0,"index",1}, {7,-4,0,126,0,"sarlo",2},
	{10,0,0,61,0,"director",3},
	{13,0,.8,0,0,"kest",4},
}
local function pair(cell,z,x,kind,wave)
	for _,side in ipairs({-1,1}) do
		actors[#actors+1] = {cell,side*x,0,z,-side*35,kind,wave}
	end
end
pair(3,202,4,"usher",1)
for _,z in ipairs({194,185,173}) do pair(4,z,4.6,"usher",1) end
pair(5,159,4,"watch",2)
pair(6,145,4,"watch",2)
pair(7,135,7,"watch",2)
pair(7,123,8,"watch",2)
pair(8,110,3,"relay",3)
pair(9,97,5,"relay",3)
for _,z in ipairs({86,79,69,60}) do pair(10,z,4,"relay",3) end
pair(13,6,6,"loyal",4)
pair(13,-6,6,"loyal",4)
pair(13,0,8.6,"loyal",4)
local function floorCell(i) return i == 0 and 0 or root + i end
local function ready()
	for i = 1,32 do
		local cell = getSceneObject(root+i)
		if not cell or not SceneObject(cell):isCellObject() or parent(cell) ~= root then return false end
	end
	return true
end
local function list()
	local result = {}
	for i = 1,32 do
		local room = getSceneObject(root+i)
		if room and SceneObject(room):isCellObject() and parent(room) == root then
			local cell = SceneObject1(room)
			for j = 0,cell:getContainerObjectsSize()-1 do
				if j >= cell:getContainerObjectsSize() then break end
				local p = cell:getContainerObject(j)
				if p and SceneObject(p):isPlayerCreature() then result[#result+1] = p end
			end
		end
	end
	return result
end
local function inside(p)
	if SceneObject(p):getZoneName() ~= zone then return false end
	local n = parent(p)-root
	return n >= 1 and n <= 32
end
local function member(p)
	if not imperial(p) or get("expiry") <= os.time() then return false end
	for i=1,capacity do if get("member"..i) == oid(p) then return true end end
	return false
end
local function move(p,x,z,cell)
	if CreatureObject(p):isRidingMount() then CreatureObject(p):dismount() end
	SceneObject(p):switchZone(zone,x,0,z,cell)
end
local function leave(p)
	move(p,-5699,-4931,0)
end
local function permitted(n,step)
	if n >= 15 then n = ({3,4,5,6,7,9,10,11,12})[math.floor((n-15)/2)+1] end
	return n <= ({2,4,7,10,10,10,13,13,14})[step+1]
end
local function check(p,quiet)
	if not inside(p) then return false end
	if not member(p) then
		tell(p,"Naval Intelligence: Your name is not on the Imperial detail for this transfer.")
		leave(p)
		return false
	end
	local step = get("step")
	if not permitted(parent(p)-root,step) then
		tell(p,"The next section is sealed. Finish the current investigation first.")
		move(p,0,249,root+1)
		return false
	end
	if quiet then return true end
	for _,n in ipairs({3,5,8,11,14}) do
		local cell = getSceneObject(root+n)
		if cell then updateCellPermission(cell,permitted(n,step),p) end
	end
	return true
end
function S:arrival(p)
	if p and SceneObject(p):isPlayerCreature() and inside(p) and check(p) then
		sync(p,({1,2,3,4,4,4,5,6,6})[get("step")+1])
	end
	return 0
end
function S:changed(p,cell)
	if not p or not SceneObject(p):isPlayerCreature() then return 1 end
	if cell and oid(cell)>root and oid(cell)<=root+32 then createEvent(180,sp,"arrival",p,"") end
	if get("expiry") <= os.time() then return 1 end
	return 0
end
local function watch(p)
	if not hasObserver(PARENTCHANGED,sp,"changed",p) then createObserver(PARENTCHANGED,sp,"changed",p) end
end
function S:playerLoggedIn(p)
	if not p or not SceneObject(p):isPlayerCreature() then return end
	if inside(p) then
		if check(p) then watch(p) self:arrival(p) end
	elseif imperial(p) and warrant(p) and not J.done(p,quest) then
		sync(p,0)
		if field(p,"centerRecords") ~= "1" and (tonumber(field(p,"centerStage")) or 0)>0 then
			put(p,"centerPin",1)
			J.waypoint(p,quest,zone,-5695,0,-4929,"Level 1312 - Freight Interchange","Resume the investigation")
		end
	end
end

local function removeMob(i)
	local mob = obj("actor"..i)
	clear("actor"..i)
	if mob then SceneObject(mob):destroyObjectFromWorld() end
end
function S:fallen(mob)
	if not mob then return 1 end
	for i,row in ipairs(actors) do
		if row[7] > 0 and get("actor"..i) == oid(mob) then
			set("down"..i,1)
			break
		end
	end
	return 1
end
local function cleared(wave)
	for i,row in ipairs(actors) do
		if row[7] == wave and get("down"..i) ~= 1 then return false end
	end
	return true
end
-- Kest keeps the same identity from his first line through his defeat.
-- Until a party member attacks, the chamber detail can be targeted but will hold fire.
local function prepareDetail(mob)
	local actor = CreatureObject(mob)
	actor:setOptionsBitmask(AIENABLED)
	if get("engaged") == 1 then
		actor:setPvpStatusBitmask(ATTACKABLE + AGGRESSIVE + ENEMY)
	else
		createObserver(DEFENDERADDED,sp,"chamberEngaged",mob)
		createObserver(DAMAGERECEIVED,sp,"chamberEngaged",mob)
		actor:setPvpStatusBitmask(ATTACKABLE + ENEMY)
	end
end
function S:chamberEngaged(mob,attacker)
	if get("step") ~= 7 or get("engaged") == 1 or not mob then return 1 end
	if not attacker or not SceneObject(attacker):isCreatureObject() then return 0 end
	local p = attacker
	if not SceneObject(p):isPlayerCreature() then p = CreatureObject(p):getOwner() end
	if not member(p) or not inside(p) then return 0 end
	local current = false
	for i,row in ipairs(actors) do
		if row[7] == 4 and get("actor"..i) == oid(mob) then current = true break end
	end
	if not current then return 1 end

	-- engageCombat may immediately call DEFENDERADDED again.
	set("engaged",1)
	for i,row in ipairs(actors) do
		if row[7] == 4 and get("down"..i) == 0 then
			local ally = obj("actor"..i)
			if ally and not CreatureObject(ally):isDead() then
				CreatureObject(ally):setPvpStatusBitmask(ATTACKABLE + AGGRESSIVE + ENEMY)
				if oid(ally) ~= oid(mob) then CreatureObject(ally):engageCombat(p) end
			end
		end
	end
	return 1
end
local function staff()
	local step = get("step")
	for i,row in ipairs(actors) do
		local wave = row[7]
		local active = wave == 0 or (row[6] == "kest" and step == 6)
			or wave > 0 and wave <= 3 and step >= wave or wave == 4 and step == 7
		if active and get("down"..i) == 0 then
			local mob = obj("actor"..i)
			if not mob then
				mob = spawnMobile(zone,"isb_center_"..row[6],0,row[2],row[3],row[4],row[5],floorCell(row[1]))
				if mob then
					set("actor"..i,oid(mob))
					if wave == 0 or (wave == 4 and step == 6) then
						AiAgent(mob):addObjectFlag(AI_STATIONARY)
					end
					if wave > 0 then createObserver(OBJECTDESTRUCTION,sp,"fallen",mob) end
					if wave == 4 and step == 7 then prepareDetail(mob) end
				end
			elseif wave > 0 and CreatureObject(mob):isDead() then
				S:fallen(mob)
			end
		end
	end
end
local function reset()
	clear("expiry")
	for _,p in ipairs(list()) do leave(p) end
	for i in ipairs(actors) do removeMob(i) clear("down"..i) end
	for i=1,capacity do clear("member"..i) end
	clear("last")
	clear("step")
	clear("engaged")
end
local function reserve(p)
	if not imperial(p) or not warrant(p) or field(p,"centerRecords") == "1" or not ready() then return false end
	local ids,seen = {oid(p)}, {[oid(p)]=true}
	if CreatureObject(p):isGrouped() then
		for i=0,CreatureObject(p):getGroupSize()-1 do
			local m = CreatureObject(p):getGroupMember(i)
			if imperial(m) and not seen[oid(m)] then
				seen[oid(m)] = true
				ids[#ids+1] = oid(m)
			end
		end
	end
	if #ids > capacity then return false end
	for i,id in ipairs(ids) do set("member"..i,id) end
	set("last",os.time())
	set("expiry",os.time()+7200)
	staff()
	return true
end
local function advance(step,msg)
	set("step",step)
	if step == 7 then
		local kest = obj("actor6")
		if kest then
			AiAgent(kest):removeObjectFlag(AI_STATIONARY)
			prepareDetail(kest)
		end
	end
	staff()
	for _,p in ipairs(list()) do
		if member(p) then
			S:arrival(p)
			tell(p,msg)
		end
	end
end
local path = {
	[3]={0,0,"Accredited. Follow the central aisle to Index Nine."},
	[4]={1,1,"Register impounded. Find Captain Sarlo's relief book in Judicial Service."},
	[5]={2,2,"The watch has fallen. Follow the cable to Communications. Start at 061."},
	[6]={3,3,"061 isolated. Trace 114 on the opposite bank."},
	[7]={4,0,"114 isolated. Close the circuit at 203."},
	[8]={5,0,"The chamber is open. Speak to Deputy Director Kest at the Chancellor's rostrum."},
	[9]={6,0,"Kest and his detail are holding their positions. Attack when ready."},
}
local function identify(item,p,conversation)
	if not item or not imperial(p) or CreatureObject(p):isDead() or CreatureObject(p):isIncapacitated()
		or SceneObject(p):getZoneName() ~= zone or parent(p) ~= parent(item)
		or SceneObject1(p):getDistanceTo(item)>6 then return end
	if conversation and member(p) then
		if get("actor1") == oid(item) and parent(item) == floorCell(posts[3][1]) then return 3 end
		if get("actor6") == oid(item) and parent(item) == floorCell(posts[9][1]) and get("step") == 6 then return 9 end
	end
	for i,row in ipairs(posts) do
		if row[6] ~= "conversation" and get("post"..i) == oid(item) and parent(item) == floorCell(row[1]) and (i==1 or member(p) and permitted(row[1],get("step"))) then
			return i
		end
	end
end
local function queueRequest(p,target)
	local key = "request"..oid(p)
	set(key.."until",os.time()+6)
	set(key,oid(target))
end

-- The desk and AC-11 both submit the same party objective to the lift pulse.
IsbAccreditationHandler = conv_handler:new {}
local function accreditation(p,npc,action)
	if not npc or oid(npc) ~= get("actor1") or identify(npc,p,true) ~= 3 then return "restricted" end
	if get("step") ~= 0 then return "filed" end
	if action == "accredit" then queueRequest(p,npc) end
	return action or "welcome"
end
function IsbAccreditationHandler:getInitialScreen(p,npc,template)
	return LuaConversationTemplate(template):getScreen(accreditation(p,npc))
end
function IsbAccreditationHandler:runScreenHandlers(template,p,npc,selected,screen)
	if not screen then return screen end
	return LuaConversationTemplate(template):getScreen(accreditation(p,npc,LuaConversationScreen(screen):getScreenID()))
end

IsbRostrumHandler = conv_handler:new {}
local function rostrum(p,npc,action)
	if identify(npc,p,true) ~= 9 then return "restricted" end
	if action == "objection" then queueRequest(p,npc) end
	return action or "opening"
end
function IsbRostrumHandler:getInitialScreen(p,npc,template)
	return LuaConversationTemplate(template):getScreen(rostrum(p,npc))
end
function IsbRostrumHandler:runScreenHandlers(template,p,npc,selected,screen)
	if not screen then return screen end
	return LuaConversationTemplate(template):getScreen(rostrum(p,npc,LuaConversationScreen(screen):getScreenID()))
end

local function operate(p,target)
	local i = identify(target,p,true)
	if not i then return end
	if i == 1 then
		if get("expiry") == 0 and not reserve(p) then
			return tell(p,"Entry requires an Imperial investigator with an outstanding warrant and a detail of eight or fewer.")
		end
		if not member(p) then return tell(p,"The lift is reserved for another Imperial detail.") end
		watch(p)
		move(p,0,249,root+1)
		createEvent(500,sp,"arrival",p,"")
	elseif i == 2 or i == 11 then
		if i == 11 and warrant(p) and field(p,"centerRecords") ~= "1" then return tell(p,"Sign for the originals at the archive first.") end
		leave(p)
	elseif path[i] then
		local t = path[i]
		if get("step") ~= t[1] then return tell(p,"Check the current investigation objective. This station is out of sequence.") end
		if t[2]>0 and not cleared(t[2]) then return tell(p,"The detail guarding this section is still active.") end
		advance(t[1]+1,t[3])
	elseif i == 10 then
		if get("step") ~= 8 then return tell(p,"The Executive Archive is sealed.") end
		if not warrant(p) then return tell(p,"The investigating officer must sign for the evidence.") end
		if field(p,"centerRecords") == "1" then return tell(p,"Your receipt is on file.") end
		local witnesses = field(p,"leaveBrief") == "witnesses"
		local supporting = field(p,witnesses and "centerRead16" or "centerRead17") == "1"
		put(p,"centerPriority",field(p,"leaveBrief"))
		put(p,"centerCorroborated",supporting and 1 or 0)
		put(p,"centerRecords",1)
		sync(p,7)
		tell(p,"Evidence sealed under Naval authority. Return through the extraction lift. Your Bureau clearance remains suspended.")
	elseif i>=12 and warrant(p) and field(p,"centerRecords") ~= "1" then
		put(p,"centerRead"..i,1)
		tell(p,"Attached to your case file: "..posts[i][7]..".")
	end
end

function IsbCenterMenu:fillObjectMenuResponse(item,menu,p)
	if not item or not menu or not p then return end
	local i = identify(item,p)
	if i then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,posts[i][8])
	elseif get("post1") == oid(item) then LuaObjectMenuResponse(menu):addRadialMenuItem(20,3,"Check transfer authority") end
end
function IsbCenterMenu:handleObjectMenuSelect(item,p,selected)
	if selected ~= 20 or not p then return 0 end
	if not imperial(p) then tell(p,"Transfer denied. Imperial personnel only.") return 0 end
	local i = identify(item,p)
	if not i then return 0 end
	local row = posts[i]
	local box = SuiMessageBox.new(sp,"accept")
	local prompt = row[9]
	if i == 1 and warrant(p) then
		prompt = prompt .. (field(p,"leaveBrief") == "witnesses" and
			"\n\nNeris requests a separate deposition in the testimony office if you can reach the clerk." or
			"\n\nNeris requests the seating returns from the Evacuation Annex if you can obtain them.")
	end
	box.setTitle(row[7])
	box.setPrompt(prompt)
	box.setOkButtonText(i == 1 and "Take lift" or i == 10 and "Sign receipt" or "Confirm")
	box.setCancelButtonText("Leave")
	box.setWindowType(15256)
	box.setProperty("", "Size", "560,460")
	box.setTargetNetworkId(oid(item))
	box.setForceCloseDistance(7)
	box.setStoredData("session",tostring(get("expiry")))
	box.sendTo(p)
	return 0
end
function S:accept(p,box,event)
	if not p or not box or tonumber(event) ~= 0 then return end
	local data = LuaSuiBoxPage(box):getSuiPageData()
	if not data then return end
	local page = LuaSuiPageData(data)
	local target = getSceneObject(page:getTargetNetworkId())
	local i = identify(target,p)
	if not i or (i~=1 and tonumber(page:getStoredData("session")) ~= get("expiry")) then return end
	-- Queue by player ID so even a hidden Imperial tester can use the lift.
	-- Do not consult the zone's visible-player query for admission.
	if i == 1 then
		local queued = false
		for slot=1,16 do
			local k = "liftQueue"..slot
			if get(k)==oid(p) or get(k)==0 then
				set(k,oid(p))
				queued=true
				break
			end
		end
		if not queued then return tell(p,"The freight lift is busy. Try again in a moment.") end
	end
	queueRequest(p,target)
end
local function process(p)
	local key = "request"..oid(p)
	local id = get(key)
	if id == 0 then return end
	local untilTime = get(key.."until")
	clear(key)
	clear(key.."until")
	if untilTime >= os.time() then operate(p,getSceneObject(id)) end
end
local function installPosts()
	for i,row in ipairs(posts) do
		if row[6] ~= "conversation" and not obj("post"..i) then
			local item = spawnSceneObject(zone,panels[row[6]],row[2],row[3],row[4],floorCell(row[1]),math.rad(row[5]))
			if item then
				SceneObject(item):setCustomObjectName(row[7])
				SceneObject(item):setObjectMenuComponent("IsbCenterMenu")
				set("post"..i,oid(item))
			end
		end
	end
end
function S:pulse(_,run)
	if tonumber(run) ~= get("run") or not isZoneEnabled(zone) then return end
	createEvent(1500,sp,"pulse",nil,run)
	local now = os.time()
	if get("repair") <= now then
		if not ready() then return end
		installPosts()
		set("repair",now+15)
		if get("expiry")>now then staff() end
	end
	if get("expiry")>0 and (get("expiry")<=now or get("last")+900<=now) then reset() end
	for slot=1,16 do
		local k = "liftQueue"..slot
		if get(k)>0 then
			local p = obj(k)
			clear(k)
			if p and SceneObject(p):isPlayerCreature() then process(p) end
		end
	end
	if get("expiry")>0 or get("audit")<=now then
		set("audit",now+15)
		for _,p in ipairs(list()) do
			if check(p,true) then set("last",now) process(p) end
		end
		if get("step")==7 and cleared(4) then advance(8,"The chair is vacant. Secure the original records in the Executive Archive.") end
	end
end
function S:start()
	if not isZoneEnabled(zone) then return end
	set("run",get("run")+1)
	clear("repair")
	self:pulse(nil,tostring(get("run")))
end

