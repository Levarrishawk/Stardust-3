-- Local X, map Y, facing. Cells share a building, not a floor.
local R={}
local W=require("screenplays.moraband.outpost")
local zone,prefix,building="moraband","MorabandRepository:",42000115
local heights={[5]=-8.99,[6]=-8.99,[7]=-16.99,[9]=-22.99,[10]=-22.99,[11]=-22.99,[12]=-22.99,[13]=-22.99,[14]=-22.99,[15]=-22.99,[16]=-22.99,[17]=-22.99}
local function post(room,x,y,heading,label,model,site,lift)
	return {cell=building+room,x=x,y=y,heading=heading,label=label,site=site,
		floor=heights[room],h=heights[room]+(lift or 0),
		path=model and (model:sub(1,5)=="camp/" and "object/tangible/" or "object/tangible/furniture/")..model..".iff"}
end

R.posts={
	iri=post(5,-30.5,32.45,165,"Iri Dast"),
	q6=post(5,-29.4,21.6,15,"Q6-M"),
	aide=post(5,-36.4,32.6,155,"Quarantine aide"),
	box=post(5,-30.3,30.6,180,"Receiving - padded transport box","plain/plain_chest_s01"),
	intake=post(5,-35.6,30.8,180,"Quarantine - covered tray","all/frn_all_table_s02"),
	cover=post(5,-35.6,30.8,180,"Quarantine - sealed sample","decorative/basket_closed","intake",0.75),
	nails=post(5,-34.9,21.9,0,"Public drawer - doorway nails","all/frn_all_toolchest_med_s01"),
	intakeLight=post(5,-36.9,22.55,0,"Receiving - intake lamp","all/frn_all_table_s03"),
	intakeBulb=post(5,-36.9,22.75,0,"Receiving - lamp and screen","all/frn_all_lamp_desk_s01_lit","intakeLight",0.75),

	talla=post(6,-71.1,32.5,160,"Talla Dey"),
	pupil=post(6,-74.4,21.9,20,"Conservation apprentice"),
	proof=post(6,-70.9,30.6,180,"Conservation - proof bench","all/frn_all_table_s03"),
	lamp=post(6,-70.9,30.9,180,"Proof bench - inspection lamp","all/frn_all_lamp_desk_s01_lit","proof",0.75),
	mask=post(6,-73.35,30.7,180,"Funerary mask - comparison case","cheap/chest_s01"),
	cloth=post(6,-75.55,30.7,180,"Textile drawer - laundry tags","all/frn_all_toolchest_med_s01"),
	pins=post(6,-73.8,23.6,0,"Repair work - bent pins","plain/plain_chest_s01"),

	holl=post(7,17.25,67.25,130,"Holl Brenn"),
	cart=post(7,13.2,59,0,"Galley - lunch service","decorative/foodcart"),
	rack=post(7,17.03,59.25,0,"Teaching rack - smoke marks","plain/plain_chest_s01"),
	weight=post(7,18.47,59.25,0,"Teaching rack - weights","plain/plain_chest_s01","rack"),
	chip=post(7,19.91,59.25,0,"Teaching rack - repairs","plain/plain_chest_s01","rack"),
	pad=post(7,22.6,67.6,180,"Demonstration - impression pad","all/frn_all_table_s03"),
	bowl=post(7,22.6,67.9,180,"Demonstration - soft clay","decorative/carved_bowl","pad",0.75),
	oven=post(7,19.4,67.25,180,"Training oven - warming table","all/frn_all_table_s01"),
	stove=post(7,19.4,67.25,180,"Training oven - hot plate","decorative/portable_stove","oven",0.75),

	model=post(9,-18.7,120.05,180,"Public model - The Relief of Red Ford","all/frn_all_desk_map_table"),
	east=post(9,4.05,111,0,"Study hall - east directory","all/frn_all_data_terminal_free_s2"),
	west=post(9,-33.15,111,0,"Study hall - west directory","all/frn_all_data_terminal_free_s2"),

	issue=post(9,-10.45,120.05,180,"Red Ford - bread issue board","all/frn_all_desk_map_table"),
	slings=post(9,-13.7,120.55,180,"Issue board - empty slings","decorative/basket_closed","issue"),
	aven=post(9,-5.95,119.8,85,"Aven Pellis"),
	senna=post(9,-1.55,119.8,275,"Senna Rit"),
	tablets=post(9,-3.75,119.9,180,"Governor's tablets - translations","all/frn_all_table_s03"),
	reading=post(9,-3.75,120.18,180,"Translation table - reading lamp","all/frn_all_lamp_desk_s01_lit","tablets",0.75),
	chair=post(9,-4.75,121.35,180,"Aven's spare chair","all/frn_all_chair_kitchen_s1","tablets"),
	seat=post(9,-2.75,121.35,180,"Senna's chair - marked proofs","all/frn_all_chair_kitchen_s1","tablets"),
	far=post(9,-33.1,203.35,180,"Study hall - Returns directory","all/frn_all_data_terminal_free_s2"),
	security=post(9,4.1,203.35,180,"Study hall - Security directory","all/frn_all_data_terminal_free_s2"),

	civil=post(10,34.15,113.65,90,"A - municipal bread counter","all/frn_all_table_s03"),
	measure=post(10,34.15,113.65,90,"A - baker's measure","decorative/carved_bowl","civil",0.75),
	chart=post(10,41.05,113.65,270,"A - bakehouse chart","all/frn_all_data_terminal_free_s1","civil"),
	military=post(11,-70.5,114.1,90,"C - company ties","plain/plain_chest_s01"),
	rolls=post(11,-62.85,114.1,270,"C - muster rolls","cheap/bookcase_s01","military"),

	returns=post(13,-49,215.3,0,"D - rejected photographs","all/frn_all_toolchest_med_s01"),
	lightbox=post(13,-53.85,215.45,0,"D - photographer's light table","all/frn_all_table_s02","returns"),
	runner=post(13,-49,223.05,200,"Returns clerk"),
	crates=post(13,-53.6,224.6,180,"D - unclaimed plates","cheap/chest_s01","returns"),

	drawer=post(12,19.9,215.45,0,"Archive B - drawer 44","plain/plain_chest_s01","archive"),
	index=post(12,24.63,216.15,0,"B - superseded catalogue","cheap/bookcase_s01","archive"),
	archive=post(12,19.9,223,180,"B - reading desk","all/frn_all_table_s03"),
	shade=post(12,19.9,223.2,180,"B - reading lamp","all/frn_all_lamp_desk_s01_lit","archive",0.75),
	packet=post(12,24.4,225,180,"B - document viewer","all/frn_all_data_terminal_free_s2","archive"),

	nul=post(14,-9.5,230.5,180,"Sergeant Nul"),
	counter=post(14,-9.5,228.4,180,"Security - custody counter","all/frn_all_table_s03","appeal"),
	appeal=post(14,-14.2,228.4,180,"Security - requests and appeals","all/frn_all_data_terminal_free_s1"),
	sleeves=post(14,-14.2,230.6,180,"Security - sealed returns","all/frn_all_toolchest_med_s01","appeal"),
	guard=post(14,-16.9,230.6,95,"Records guard"),

	stool=post(15,-79.7,259.35,90,"Stores - wooden step stool","camp/camp_stool_short"),
	survey=post(15,-78.3,256.45,0,"Deep Storage - field photographs","all/frn_all_table_s03"),
	surveyLamp=post(15,-78.3,256.25,0,"Photograph desk - comparison lamp","all/frn_all_lamp_desk_s01_lit","survey",0.75),
	deep=post(15,-77,262.3,180,"Deep Storage - Q6-M stores terminal","all/frn_all_data_terminal_free_s1"),
	tickets=post(15,-79,262.3,180,"Deep Storage - calibration tickets","plain/plain_chest_s01","deep"),

	mett=post(16,11.9,263.85,180,"Mett Soro"),
	water=post(16,11.9,262,180,"Interview table - drinking water","all/frn_all_table_s03"),
	jug=post(16,12.16,262,180,"Interview table - water pitcher","decorative/pitcher_full","water",0.75),
	cup=post(16,11.66,262,180,"Interview table - shallow cup","decorative/plain_bowl","water",0.75),
	effects=post(16,13.95,262,180,"Personal effects - receipt drawer","plain/plain_chest_s01"),
	restraints=post(16,13.6,264.65,270,"Unused restraint chair","all/frn_all_chair_metal_s1"),

	orsen=post(17,43.15,269.3,180,"Leth Orsen"),
	office=post(17,43.15,267.1,180,"Review office - hearing desk","all/frn_all_professor_desk"),
	guest=post(17,43.15,265.3,0,"The curator's chair","all/frn_all_chair_kitchen_s1","office"),
	tray=post(17,40.5,267.1,180,"Review tray - sealed returns","all/frn_all_table_s03"),
	basin=post(17,40.5,267.1,180,"Review tray - sleeve rest","decorative/plain_bowl","tray",0.75),
	copies=post(17,45.58,267.1,180,"Review tray - witness copies","all/frn_all_table_s03"),
	inset=post(17,45.58,267.1,180,"Review tray - copy rest","decorative/carved_bowl","copies",0.75),
	chute=post(17,45.9,273.6,270,"Disposal chute - interlock","all/frn_all_toolchest_lg_s01"),
	schedule=post(17,38,255.3,90,"Office register - interviews","all/frn_all_data_terminal_free_s1"),
	lightDesk=post(17,41.2,255.3,0,"Review office - intake lamp","all/frn_all_table_s03"),
	lightBulb=post(17,41.2,255.5,0,"Review office - lamp and screen","all/frn_all_lamp_desk_s01_lit","lightDesk",0.75)
}

local function validCell(d)
	local b=getSceneObject(building)
	local c=getSceneObject(d.cell)
	return b and SceneObject(b):isBuildingObject() and SceneObject(b):getZoneName()==zone
		and SceneObject(b):getTemplateObjectPath()=="object/building/general/bunker_imperial_detainment_center_01.iff"
		and c and SceneObject(c):isCellObject() and SceneObject(c):getParentID()==building
end

local function matches(o,k,d)
	if not o then return false end
	local s=SceneObject(o)
	if s:getParentID()~=d.cell or s:getZoneName()~=zone then return false end
	if not d.path then
		return s:isAiAgent() and not CreatureObject(o):isDead() and AiAgent(o):getCreatureTemplateName()=="mora_repo_"..k
	end
	return s:getTemplateObjectPath()==d.path and math.abs(s:getPositionX()-d.x)<0.3
		and math.abs(s:getPositionY()-d.y)<0.3 and math.abs(s:getPositionZ()-d.h)<0.3
end

local function current(k)
	local id=readData(prefix..k)
	local o=id~=0 and getSceneObject(id)
	if matches(o,k,R.posts[k]) then return o end
end

function R.identify(p,o)
	if not p or not o or not isZoneEnabled(zone) or not SceneObject(p):isPlayerCreature()
		or not CreatureObject(p):getPlayerObject() or CreatureObject(p):isDead() or CreatureObject(p):isIncapacitated()
		or SceneObject(p):getZoneName()~=zone then return end
	local parent=SceneObject(p):getParentID()
	if parent==0 then
		local k=W.identify(p,o)
		if k=="reltha" or k=="ct" then return k end
		return
	end
	if parent~=SceneObject(o):getParentID() or SceneObject(p):getDistanceTo3d(o)>4 then return end
	local id=SceneObject(o):getObjectID()
	for k,d in pairs(R.posts) do
		if d.cell==parent and readData(prefix..k)==id and k~="aide" and k~="pupil" and k~="runner" and k~="guard"
			and math.abs(SceneObject(p):getPositionZ()-d.floor)<1.2 and validCell(d) and matches(o,k,d) then
			return d.site or k
		end
	end
end

local function place(k,d)
	if not validCell(d) or current(k) then return end
	if d.h~=d.floor and not current(d.site) then return end
	local o
	if d.path then o=spawnSceneObject(zone,d.path,d.x,d.h,d.y,d.cell,math.rad(d.heading))
	else o=spawnMobile(zone,"mora_repo_"..k,0,d.x,d.h,d.y,d.heading,d.cell) end
	if not matches(o,k,d) then
		if o then SceneObject(o):destroyObjectFromWorld() end
		printLuaError("MorabandRepository: could not place "..k)
		return
	end
	if d.path then
		SceneObject(o):setCustomObjectName(d.label)
		SceneObject(o):setObjectMenuComponent("MorabandRepositoryMenu")
	else AiAgent(o):addObjectFlag(AI_STATIONARY) end
	writeData(prefix..k,SceneObject(o):getObjectID())
end

local lines={
	{"iri","How many fragments?","q6","On arrival or since you picked it up?"},
	{"talla","Leave that pin bent. We paid a man three days' wages to find out where it caught."},
	{"holl","The little loaves on the left are for lunch. The ones on the right have to get to Coruscant."},
	{"q6","I have been asked to keep the dust that my colleague has been asked to remove."},
	{"aven","Senna, I brought the other chair. I thought this might take us through lunch."},
	{"senna","My colleague has a very fine ear for dates. He can hear one through a closed door."},
	{"guard","He says he came to give it back.","nul","Then someone might give him a receipt."},
	{"orsen","Give the people on the loading detail their afternoon off. I can count the cases myself."},
	{"mett","I was told there'd be a copy for me. There were three sheets when I signed."}
}

local function speak(k,line)
	local o=current(k)
	if not o or CreatureObject(o):isInCombat() or CreatureObject(o):getConversationSession() then return end
	local heard=false
	for _,p in ipairs(SceneObject(o):getPlayersInRange(12) or {}) do
		if SceneObject(p):getParentID()==R.posts[k].cell and not CreatureObject(p):isDead() then
			if CreatureObject(p):getConversationSession() then return end
			heard=true
		end
	end
	if heard then spatialChat(o,line) return true end
end

function R.start(s)
	if not isZoneEnabled(zone) then return end
	local token=readData(prefix.."run")+1
	writeData(prefix.."run",token)
	s:shift(nil,tostring(token))
end

function R.shift(s,_,token)
	if not isZoneEnabled(zone) or tonumber(token)~=readData(prefix.."run") then return end
	local tick=readData(prefix.."tick")
	writeData(prefix.."tick",tick+1)
	for k,d in pairs(R.posts) do if d.h==d.floor then place(k,d) end end
	for k,d in pairs(R.posts) do if d.h~=d.floor then place(k,d) end end
	for _,k in ipairs({"aide","pupil","runner"}) do
		local o=current(k)
		if o then CreatureObject(o):doAnimation("manipulate_medium") end
	end
	local index=tick%#lines+1
	local row=lines[index]
	if speak(row[1],row[2]) and row[3] then createEvent(3200,s.screenplayName,"reply",nil,token..":"..index) end
	createEvent(54000,s.screenplayName,"shift",nil,token)
end

function R.reply(s,_,args)
	local token,index=tostring(args):match("^(%d+):(%d+)$")
	local row=lines[tonumber(index)]
	if row and row[3] and isZoneEnabled(zone) and tonumber(token)==readData(prefix.."run") then speak(row[3],row[4]) end
end

return R
