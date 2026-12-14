-- A Satisfactory Outcome. All authority and award receipts belong to the officer.
local E = {}
local Caps = require("cities.isb_caps")
local J = require("managers.quest.journal")
local quest = J.key("crsc_isb_last_republic")
local function get(p,k) return readScreenPlayData(p,"ISBService",k) end
local function num(p,k) return tonumber(get(p,k)) or 0 end
local function put(p,k,v) writeScreenPlayData(p,"ISBService",k,tostring(v)) end
local function stage(p) return num(p,"outcomeStage") end
local function mail(p,from,subject,body) sendMail(from,subject,body,CreatureObject(p):getFirstName()) end
local function tell(p,text) CreatureObject(p):sendSystemMessage(text) end
local function imperial(p)
	return p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject() and CreatureObject(p):isImperial()
end
function E.started(p)
	return p and get(p,"centerRecords")=="1" and get(p,"centerStage")=="7" and get(p,"leaveStage")=="7"
		and get(p,"receiptMatched")=="1" and (get(p,"centerPriority")=="register" or get(p,"centerPriority")=="witnesses")
end
E.posts={
	presiding={1493902016,actorKey="CompnorArcologyInterior:director",onCall=true},
	hearingVaul={1493902016,-4,8.06,13,90,"isb_vaul",onCall=true},
	hearingYularen={1493902016,-4,8.06,15,110,"isb_yularen",onCall=true},
	hearingPartagaz={1493902016,4,8.06,15,-110,"isb_partagaz",onCall=true},
	heldVale={1493902022,-1.85,-7.94,-7.5,90,"isb_vale",onCall=true},
	inquiryDesk={1493902002,-6,.06,8.3,0,"object/tangible/furniture/imperial/data_terminal_s1.iff",0,
		"ISB - Sector Assignments","Review sector assignments"},
}
local function guests(hearing,detention)
	for _,key in ipairs({"hearingVaul","hearingPartagaz","hearingYularen","heldVale"}) do
		local spec=E.posts[key]
		local tag="IsbMissingHour:"..key
		local id=readData(tag)
		local o=id~=0 and getSceneObject(id) or nil
		local needed=(key=="heldVale" and detention) or (key~="heldVale" and hearing)
		if needed and not o and getSceneObject(spec[1]) then
			o=spawnMobile("coruscant",spec[6],0,spec[2],spec[3],spec[4],spec[5],spec[1])
			if o then
				AiAgent(o):addObjectFlag(AI_STATIONARY)
				if key=="heldVale" then CreatureObject(o):setState(SITTINGONCHAIR or 0x80000) end
				writeData(tag,SceneObject(o):getObjectID())
			end
		elseif o and needed==false and SceneObject(o):getParentID()==spec[1] then
			writeData(tag,0)
			SceneObject(o):destroyObjectFromWorld()
		end
	end
end
function E.staff()
	local hq=getSceneObject(1493902000)
	if not hq then return end
	local hearing,detention=false,false
	for _,p in ipairs(SceneObject(hq):getPlayersInRange(64) or {}) do
		local cell=SceneObject(p):getParentID()
		if cell>1493902000 and cell<=1493902024 and E.started(p) and imperial(p) then
			if stage(p)>0 then detention=true end
			if stage(p)==1 or stage(p)==2 then hearing=true end
		end
	end
	guests(hearing,detention)
end

local function sync(p)
	local n=stage(p)
	if J.done(p,quest) then return end
	if not J.active(p,quest) then J.begin(p,quest,false) end
	local step=n==0 and 7 or n<3 and 8 or n==3 and 9 or 10
	for i=0,step-1 do
		if not J.taskDone(p,quest,i) then
			if not J.taskActive(p,quest,i) then J.task(p,quest,i,"active",false) end
			J.task(p,quest,i,"complete",false)
		end
	end
	if step==10 then
		J.clearWaypoint(p,quest)
		J.complete(p,quest,true)
		return
	end
	if not J.taskActive(p,quest,step) then J.task(p,quest,step,"active",true) end
	local label=step==7 and "Naval Provost" or step==8 and "Director's Office" or "Sector Briefing"
	J.waypoint(p,quest,"coruscant",-125,40,5472,"COMPNOR - "..label,"A Satisfactory Outcome")
end
local function advance(p,n) put(p,"outcomeStage",n) sync(p) end
local awards={
	{"wearables/jacket/isb_sup_01.iff","ISB Supervisor's tunic",24},
	{"wearables/pants/pants_s15.iff","ISB Supervisor's trousers",41},
	{"wearables/hat/hat_imp_s01.iff",Caps.supervisor},
	{"wearables/boots/boots_s14.iff","ISB Supervisor's boots",31},
	{"holiday/empire_day/component/rank_code_cylinder.iff","Permanent ISB identification cylinder"},
	{"event_perk/frn_loyalty_award_plaque_gold.iff","Imperial commendation - An Interest in Public Order"},
	{"furniture/decorative/frn_hologram_data_disk_s01.iff","Classified dossier - The Last Republic"},
}
local function issue(p)
	local ghost=CreatureObject(p):getPlayerObject()
	local bag=CreatureObject(p):getSlottedObject("inventory")
	local issued=num(p,"outcomeItems")
	if not bag or SceneObject(bag):getContainerVolumeLimit()-SceneObject(bag):getCountableObjectsRecursive()<#awards-issued then
		tell(p,"Free "..(#awards-issued).." inventory slots for the remaining issue.")
		return "issueSpace"
	end
	for i=issued+1,#awards do
		local spec=awards[i]
		local item=giveItem(bag,"object/tangible/"..spec[1],-1)
		if not item then return "issueRetry" end
		put(p,"outcomeItems",i)
		SceneObject(item):setCustomObjectName(spec[2])
		if spec[2]==Caps.supervisor then Caps.issue(item)
		elseif spec[3] then TangibleObject(item):setCustomizationVariable("/private/index_color_1",spec[3]) end
		if i==7 then
			put(p,"outcomeDisk",SceneObject(item):getObjectID())
			SceneObject(item):setObjectMenuComponent("IsbDossierMenu")
		end
	end
	if not CreatureObject(p):hasSkill("social_isb_supervisor") then awardSkill(p,"social_isb_supervisor") end
	if not CreatureObject(p):hasSkill("social_isb_supervisor") then return "issueRetry" end
	if not PlayerObject(ghost):hasBadge(146) then PlayerObject(ghost):awardBadge(146) end
	if not PlayerObject(ghost):hasBadge(146) then return "issueRetry" end
	if num(p,"outcomeGrant")==0 then
		CreatureObject(p):addBankCredits(250000,true)
		put(p,"outcomeGrant",1)
	end
	put(p,"rank","supervisor")
	advance(p,3)
	return "acceptSupervision"
end
local function dossier(p)
	return "BUREAU COPY   /   RESTRICTED\n\nBerth Twelve lost an hour. Six passengers boarded the Kestrel in that interval. Their signatures led us to a High Republic refuge. Kest's register pairs each Republic appointment with the Imperial office its holder occupies today.\n\n"..
		(get(p,"centerPriority")=="witnesses" and "Witness protection took priority. The register followed under seal." or "The original register was secured first. Witness names are held separately.")..
		(get(p,"centerCorroborated")=="1" and (get(p,"centerPriority")=="witnesses" and " The clerk described orders to remove the names but keep the beds ready." or " Two Judicial escort stamps on the seating returns put voluntary service in doubt.") or "The register stands on its own.")..
		"\n\n"..(get(p,"daskNamed")=="1" and "Dask appears in the witness index." or "The field officer vouches for a confidential source.")..
		(get(p,"assessmentSource")=="named" and " Meero signed the assessment." or "Authorship of the assessment remains sealed.")..
		"\n\nVale and Marr remain in custody. Veylor resigned. No forwarding address.\n\nFor release outside the Bureau, substitute the reconstruction accounts."
end
local function owns(p,o)
	return o and imperial(p) and stage(p)>=3 and tostring(SceneObject(o):getObjectID())==get(p,"outcomeDisk")
		and SceneObject(o):isASubChildOf(p)
end
IsbDossierMenu={}
function IsbDossierMenu:fillObjectMenuResponse(o,menu,p)
	if owns(p,o) then LuaObjectMenuResponse(menu):addRadialMenuItem(121,3,"Read classified copy") end
end
function IsbDossierMenu:handleObjectMenuSelect(o,p,opt)
	if opt==121 and owns(p,o) then
		local box=SuiMessageBox.new("IsbMissingHour","dismissDossier")
		box.setTitle("The Last Republic") box.setPrompt(dossier(p)) box.setOkButtonText("Seal")
		box.setProperty("","Size","540,500") box.sendTo(p)
	end
	return 0
end

-- Each return cites two independent, already registered pieces of evidence.
local sites={
	berth={"Spaceport - Berth Twelve",-23,3092,40},settlementBook={"Spaceport - Settlements",-49,3250,40},
	release={"Foundry - Shift Dispatch",3231,3182,0},impounds={"1312 - Cantina rear office",-5816,-4921,0},
	payBook={"Coronet Starport - Pay book",-129,-4723,28,"corellia"},sailingSheet={"Coronet Capitol - East lobby",-210,-4530,28,"corellia"},
	worksPlate={"Tarnis - Intake, foot of ramp",-1909,-3125,12,"lok"},toolCage={"Tarnis - East hall loading dock",-1909,-3125,12,"lok"},
	records={"Records - Berth Twelve registry"},benefits={"Records - Benefits"},nightReturns={"Records - Night returns"},
	analysis={"Analysis - Comparison desk"},returns={"Operations - Returns"},docket={"Operations - Docket"},
	watch={"Traffic Watch - Watch log"},replyLog={"Traffic Watch - Replies"},seizureIndex={"Custody - Seizure index"},
}
local files={
	{"Second Shift","A foundry bills for two shifts on a single furnace.",
	"release","Both shifts clocked in. The second crew lists the first crew's locker numbers in reverse order.",
	"benefits","One set of meal vouchers. The missing payroll went to a contractor who never hired a second crew."},
	{"Without Prejudice","A dismissed clerk still receives confidential cargo notices.",
	"records","His appointment ended on the ninth. Payroll closed his account the same evening.",
	"berth","Routing follows the rented locker, not the clerk. Recover the locker key and correct the address."},
	{"The Spare Motor","Tarnis reports a disabled pump. Its replacement is already overdue.",
	"worksPlate","The fitted motor bears the serial of the missing replacement. Someone stripped the plate off the old housing.",
	"toolCage","The old motor went to a private repair shop as scrap. The same shop invoiced us for installing it.",true},
	{"The Price of Storage","A seized consignment has incurred another month of fees.",
	"impounds","Bay fourteen is vacant. The seal was broken on written authority six weeks ago.",
	"seizureIndex","The receiving clerk also owns the storage lease. Attach the account to Internal Affairs."},
	{"A Familiar Signal","Traffic Watch logged an obsolete Separatist recognition sequence.",
	"watch","The signal repeats at the interval used by a convoy tender. No ship has answered it.",
	"replyLog","One reply, filed as interference, gives a civilian fuel berth. Pass the berth to Naval Intelligence.",true},
	{"The Junior Officer","A probationer has submitted the same paragraph on three different losses.",
	"analysis","Only the figures differ. Each report deducts exactly the permitted loss in transit.",
	"nightReturns","The probationer underlined the deductions in the originals. The copies lost the emphasis. Retain the officer."},
	{"Passage Home","A Coronet steward has drawn a repatriation allowance six times.",
	"payBook","Each voucher was signed with a different hand and the same employee number.",
	"sailingSheet","Six names. One berth reserved for returning injured crew. Amend the allowance rules and release the pay."},
	{"Carbon Copies","Two departments claim the same customs recovery.",
	"settlementBook","The credit appears once, split between two account headings. The seizure number is identical.",
	"returns","Both offices counted the full value toward quota. Send the corrected figures to their common superior.",true},
}
local function file(p) return files[1+num(p,"inquiries")%#files] end
local function phase(p) return num(p,"inquiryStep") end
local function target(p)
	local n,r=phase(p),file(p)
	if n==1 then return r[3] elseif n==2 then return r[5] elseif n==3 and r[7] then return "partagaz" end
	return "inquiryDesk"
end
local function pin(p)
	local key=target(p)
	local site=sites[key] or {key=="partagaz" and "Sector Briefing - Partagaz" or "Concourse - Sector Assignments"}
	J.waypoint(p,quest,site[5] or "coruscant",site[2] or -125,site[4] or 40,site[3] or 5472,site[1],file(p)[1])
	tell(p,file(p)[1].."  /  "..site[1])
end
local function ready(p) return getTimestampMilli()>=num(p,"inquiryDue") end
local function recommend(p)
	local r=file(p)
	if ready(p) and phase(p)==0 and num(p,"recommended")~=num(p,"inquiries")+1 then
		mail(p,"Corporal D. Meero",r[1],r[2].." I have put both returns together at Sector Assignments on the main concourse. I thought you might want to see them before anyone decides where to file them.")
		put(p,"recommended",num(p,"inquiries")+1)
	end
end
local function supervisor(p)
	return E.started(p) and stage(p)==4 and get(p,"rank")=="supervisor" and get(p,"clearance")=="active" and imperial(p)
end
local function closeFile(p,role)
	if not supervisor(p) or phase(p)~=3 or target(p)~=role then return false end
	put(p,"inquiryStep",0)
	put(p,"inquiries",num(p,"inquiries")+1)
	put(p,"inquiryDue",getTimestampMilli()+3600000)
	CreatureObject(p):addBankCredits(10000,true)
	J.clearWaypoint(p,quest)
	tell(p,"Report accepted. 10,000 credits deposited. The next return is available in one hour.")
	return true
end
function E.canUse(p,role)
	return supervisor(p) and (role=="inquiryDesk" or (phase(p)>0 and phase(p)<3 and role==target(p)))
end
local function token(p) return num(p,"inquiries").."/"..phase(p) end
function E.show(p,o,role)
	local r,n=file(p),phase(p)
	if role=="inquiryDesk" then
		if n==0 and not ready(p) then
			return tell(p,"Next return in "..math.ceil((num(p,"inquiryDue")-getTimestampMilli())/60000).." minutes.")
		end
		if role~=target(p) then return pin(p) end
	end
	local box=SuiMessageBox.new("IsbMissingHour","inquiryReply")
	box.setTitle("Sector Assignments   /   "..r[1])
	box.setPrompt(n==0 and (r[2].."\n\nStart at "..sites[r[3]][1]..".") or n==1 and r[4] or (r[4].."\n\n"..r[6]))
	box.setOkButtonText(n==0 and "Take file" or n==3 and "File report" or "Attach return")
	box.setCancelButtonText("Leave")
	box.setTargetNetworkId(SceneObject(o):getObjectID()) box.setForceCloseDistance(7)
	box.setStoredData("return",token(p)) box.sendTo(p)
end
function E.reply(p,role,serial)
	if not E.canUse(p,role) or role~=target(p) or token(p)~=serial or not ready(p) then return end
	local n=phase(p)
	if n==3 then return closeFile(p,role) end
	put(p,"inquiryStep",n+1)
	if target(p)=="partagaz" then
		mail(p,"Captain Lio Partagaz",file(p)[1],"Bring the originals to Sector Briefing, Supervisor. I want to hear your conclusion before I read the summary.")
	end
	pin(p)
end
function E.login(p)
	if not imperial(p) then return end
	-- Instance menu components are transient across a server restart.
	local diskId=num(p,"outcomeDisk")
	local disk=diskId>0 and getSceneObject(diskId)
	if disk and owns(p,disk) then SceneObject(disk):setObjectMenuComponent("IsbDossierMenu") end
	if stage(p)>=3 and not CreatureObject(p):hasSkill("social_isb_supervisor") then awardSkill(p,"social_isb_supervisor") end
	sync(p)
	local cell=SceneObject(p):getParentID()
	if stage(p)>0 and cell>1493902000 and cell<=1493902024 then guests(stage(p)<3 or nil,true) end
	if supervisor(p) then
		if phase(p)>0 then pin(p) else recommend(p) end
	end
end
E.actions={deliverOriginals=true,readFinding=true,acceptSupervision=true,askMethod=true,requestReturns=true,yearToDate=true,readTogether=true,reportPersonally=true}
function E.dialogue(p,role,action,Leave)
	if not imperial(p) then return "restricted" end
	local n=stage(p)
	if n==0 then
		if role~="leaveProvost" or not Leave.suspended(p) or get(p,"detention")~="naval" or get(p,"navalAuthority")~="continuity" then return "restricted" end
		if action=="deliverOriginals" then
			Leave.doors(p,true)
			put(p,"clearance","active") put(p,"detention","released") put(p,"navalAuthority","closed")
			dropObserver(PARENTCHANGED,"IsbMissingHour","leaveCell",p)
			advance(p,1)
			guests(true,true)
			mail(p,"Office of the Director","Personal attendance required","Captain, your leave is terminated. Report to my office by the west ramp through Traffic Watch. Bring no copies. Yularen, Vaul and Partagaz will attend.\n\nPublic statement enclosed. The Senate has accepted Senator Veylor's resignation following allegations of financial misconduct involving reconstruction funds. His present whereabouts are unknown.")
			return action
		end
		return "sealedReceipt"
	end
	if Leave.suspended(p) then return "restricted" end
	if role=="leaveProvost" then return "receiptFiled" end
	if role=="heldVale" then return "valeAlone" end
	if n<=2 and role=="presiding" then
		guests(true,true)
		if n==1 then
			if action~="readFinding" then return get(p,"centerPriority")=="register" and "findingRoll" or "findingPeople" end
			advance(p,2)
		elseif action=="acceptSupervision" then return issue(p) end
		if get(p,"centerCorroborated")=="1" then
			return get(p,"centerPriority")=="witnesses" and "findingClerk" or "findingSupported"
		end
		return "findingAlone"
	end
	if n<=2 then
		return ({hearingVaul="vaulReturns",hearingYularen="navalSeal",hearingPartagaz="captainReturns"})[role] or "attendDirector"
	end
	if role=="meero" then return get(p,"meeroCredit")=="1" and "firstCopy" or "numberedCopy" end
	if role=="presiding" then return n==3 and "finalSummonsCaptain" or "directorClosed" end
	if role~="partagaz" then return "restricted" end
	if n==3 then
		local beat=num(p,"lastBriefing")
		local steps={"askMethod","requestReturns","yearToDate","readTogether"}
		if action==steps[beat+1] and action then
			if beat==3 then
				advance(p,4)
				recommend(p)
				return action
			end
			put(p,"lastBriefing",beat+1)
			return action
		end
		return steps[beat] or "congratulationsSupervisor"
	end
	if supervisor(p) and target(p)=="partagaz" then
		if action=="reportPersonally" and closeFile(p,role) then return action end
		return "personalReturn"
	end
	return "readingReturns"
end
return E

