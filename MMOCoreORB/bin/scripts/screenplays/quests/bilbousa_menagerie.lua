local Journal = require("managers.quest.journal")
local case = "BilbousaMenagerie"
BilbousaMenagerie = ScreenPlay:new {numberOfActs=1, screenplayName=case}
registerScreenPlay("BilbousaMenagerie", true)

-- Each case can be played first. The Red Gate's match numbers, ending IDs
-- and journal bit positions are independent of the order of investigation.
local stories = {
	smith = {
		key = "quest/bilbousa_the_smoking_gun", title = "The Smoking Gun",
		giver = "armorer", skill = "crafting_weaponsmith", profession = "Weaponsmith", fee = 5600,
		prize = "object/tangible/furniture/gcw/gcw_weapon_rack_02.iff", label = "Senn's Empty Evidence Rack",
		description = "A Guild stunner came back from a hunt with a hot barrel and a full charge. Orra Senn wants a Weaponsmith to find out what actually fired at the Red Gate.",
		summary = "You traced the counterfeit stunner to an illegal fighting ring. Your replacement answered the starting bell with a release signal. The last cages opened.",
		steps = {
			{"inspect", "A full charge", "bench", "Use the evidence chest by the racks in the Guild armory. Compare the untouched charge counter with the red scoring on the confiscated stunner."},
			{"buyer", "Two sets of books", "factor", "Question Tebb Nox by the parts locker at Bay Six southwest of the bazaar. Ask why a pirate supplier and a palace animal dealer both paid for the same stunner."},
			{"lot", "Find the missing lot", "scrap", "Check the parts locker against the garage wall southeast of Tebb. Find the empty cases stamped RG-19. Take a clean blank to the Red Gate."},
			{"read", "What the trigger woke", "bell", "Use the scoring box on the west side of the illegal ring west of Bilbousa. Compare the match signal with the number on the case. The scorekeeper counted collars."},
			{"pattern", "Make the replacement", "jig", "At the repair jig along the ring's south barrier, make a quiet substitute from the blank. Read the three marks shown on the jig and impress them in order. A bad impression can be flattened and tried again."},
			{"proof", "Prove it on an empty cage", "gate", "Fit the substitute to the transport gate. Use the empty test cage. Check that the release moves without sounding the fight bell."},
			{"open", "The last bout", "bell", "Return to the scoring box. Cancel the betting feed and send the release to the remaining cages. Save the list of customers."},
			{"issue", "Who gets the pattern?", "armorer", "Return to Orra Senn in the Guild armory. From the lobby go into the north mess and west up to the weapon racks. Give the pattern to the Guild, the Freebooters or the Third Bell."}
		},
		endings = {
			{"guild", "Under Guild seal", "Orra registered the release pattern as evidence. Hunters can now check the brand on every stunner issued."},
			{"pirates", "An expensive mistake", "The Freebooters bought the pattern and started charging Red Gate suppliers to recover their empty cargo."},
			{"bell", "No questions at the landing", "The Third Bell received the pattern. Marda's crew can open a marked transport without alarming the guards."}
		}
	},
	handler = {
		key = "quest/bilbousa_the_hutts_menagerie", title = "The Hutt's Menagerie",
		giver = "keeper", skill = "outdoors_creaturehandler", profession = "Creature Handler", fee = 5600,
		prize = "object/tangible/loot/misc/petrified_avian_egg.iff", label = "Ralo's Fossil Egg",
		description = "Vurgo paid for a marsh anooba. The palace received an empty crate and a book of odds. Help keeper Vela Ralo find Nix before the Red Gate calls the next bout.",
		summary = "You earned Nix's trust, brought her to safety and identified the missing animals behind the Red Gate's betting numbers. Vela recorded your decision in her register.",
		steps = {
			{"order", "An empty crate", "register", "Read the delivery register beside Vela at the palace keeper's station. Check the crate returned empty against Vurgo's order for a living anooba."},
			{"dealer", "A collector's premium", "factor", "Ask Tebb Nox by the parts locker at Bay Six southwest of the bazaar who paid to divert the palace shipment. Take the keeper's whistle."},
			{"trail", "Read the marsh sign", "trail", "Inspect the torn feed sack outside the northwest corner of the records station west of the Guild. Follow the paired paw prints. The wide drag mark belongs to an empty crate."},
			{"call", "The keeper's call", "blind", "At the reed blind, dismount and give two soft calls. A frightened anooba answers. Keep still and approach her on foot."},
			{"trust", "Let Nix come to you", "blind", "Talk to Nix beside the reed blind. Watch her ears, lower your hand and let her choose to approach. If separated, use the blind to call her again."},
			{"lead", "Past the red flags", "gate", "Walk Nix south to the transport gate. Stay within 40 m. Use the gate with her within 12 m before five minutes pass. If separated, return to the blind. A padded carrier there also works after earning trust."},
			{"book", "Names behind the numbers", "bell", "At the scoring box west of the gate, match Nix's collar to the betting book. Copy the animal buyers' names before the ring clears the board."},
			{"home", "Where she belongs", "keeper", "Return to Vela at the palace keeper's station. Take the east stair from the visitors' gallery to the waterworks, then the keeper's stair down. Choose the palace, the wild or a refuge for Nix."}
		},
		endings = {
			{"palace", "The keeper's terms", "Vela delivered Nix to Vurgo under a public no-fighting contract. The first inspection is tomorrow."},
			{"wild", "Back to the reeds", "Nix went home to the western marsh. Vela gave the collectors a map of empty mudflats."},
			{"refuge", "A home off the books", "The keeper turned the old holding yard into a sanctuary. Nix has company and the books list only feed."}
		}
	}
}

local armory, station = 390000052, 390000192
local buildings = {[armory]=390000035, [station]=390000155}
local chest = "tangible/furniture/all/frn_all_toolchest_med_s01"
local terminal = "tangible/furniture/all/frn_all_data_terminal_free_s1"
local console = "tangible/furniture/all/frn_all_technical_console_s02"
local crate = "static/structure/military/bunker_crate_style_01"
local wall = "static/structure/corellia/corl_imprv_wall_4x16_s02"
local sites = {
	armorer={npc=true, cell=armory, x=-25, h=4.2, y=-18.5, angle=64},
	bench={label="Guild Armory - Evidence Chest", model=chest, cell=armory, x=-21.8, h=4.2, y=-16.4, angle=0},
	keeper={npc=true, cell=station, x=18, h=-11, y=45, angle=65},
	register={label="Palace - Delivery Register", model=terminal, cell=station, x=19.5, h=-11, y=42.5, angle=0},
	factor={npc=true, x=-897, y=1438, angle=45},
	scrap={label="Tebb's Parts Locker", model=chest, x=-895, y=1436, angle=0},
	trail={label="Torn Feed Sack", model="tangible/furniture/decorative/basket_closed", x=-1130, y=1563, angle=315},
	blind={label="Reed Blind - Keeper's Whistle", model=chest, x=-1170, y=1580, angle=95},
	gate={label="Red Gate - Transport Release", model=terminal, x=-1172, y=1493, angle=90},
	bell={label="Red Gate - Scoring Box", model=console, x=-1193, y=1481, angle=90},
	jig={label="Red Gate - Repair Jig", model="tangible/furniture/all/frn_all_desk_map_table", x=-1179, y=1468, angle=0},
	west={model=wall, x=-1195, y=1482, angle=90},
	south={model=wall, x=-1183, y=1465, angle=0},
	east={model=wall, x=-1164, y=1479, angle=90},
	load={model=crate, x=-1175, y=1493, angle=0},
	odds={model=crate, x=-1192, y=1487, angle=90}
}
local function destination(site)
	if site.cell == armory then return -925, 1571 end
	if site.cell == station then return -767, 1410 end
	return site.x, site.y
end

local function get(p, field) return readScreenPlayData(p, case, field) or "" end
local function put(p, field, v) writeScreenPlayData(p, case, field, tostring(v)) end
local function erase(p, field) deleteScreenPlayData(p, case, field) end
local function step(p, job) return tonumber(get(p, job)) or 0 end
local function result(p, job) return get(p, job .. "_result") end
local function tell(p, msg) CreatureObject(p):sendSystemMessage(msg) end
local function oid(o) return SceneObject(o):getObjectID() end
local function qualified(p, job)
	local skill = stories[job].skill
	local actor = CreatureObject(p)
	return actor:hasEffectiveSkill(skill .. "_novice") or actor:hasEffectiveSkill(skill .. "_master")
end
local function ready(p, job)
	return qualified(p, job) and result(p, job) == ""
end
local function slot(name) return case .. ":site:" .. name end
local function placed(o, cell)
	return o and SceneObject(o):getZoneName() == "hutta" and SceneObject(o):getParentID() == cell
end
local function fit(p)
	if not p or not SceneObject(p):isPlayerCreature() then return false end
	local actor = CreatureObject(p)
	return actor:getPlayerObject() and not actor:isDead() and not actor:isIncapacitated() and not actor:isInCombat()
end
local function near(p, obj, name)
	local at = sites[name]
	if not at or not obj or not fit(p) or readData(slot(name)) ~= oid(obj) then return false end
	local cell = at.cell or 0
	return placed(p, cell) and placed(obj, cell) and SceneObject(p):getDistanceTo3d(obj) <= 6
end
local function spawn(name, at)
	local cell = at.cell or 0
	if cell ~= 0 then
		local room, building = getSceneObject(cell), getSceneObject(buildings[cell])
		if not building or not SceneObject(building):isBuildingObject() or SceneObject(building):getZoneName() ~= "hutta"
			or not room or not SceneObject(room):isCellObject() or SceneObject(room):getParentID() ~= buildings[cell] then return false end
	end
	local id = readData(slot(name))
	if id ~= 0 and placed(getSceneObject(id), cell) then return true end
	local h = at.h or getWorldFloor(at.x, at.y, "hutta")
	if not h then return false end
	local obj
	if at.npc then
		obj = spawnMobile("hutta", "bilbousa_menagerie_" .. name, 0, at.x, h, at.y, at.angle, cell)
	else
		obj = spawnSceneObject("hutta", "object/" .. at.model .. ".iff", at.x, h, at.y, cell, math.rad(at.angle))
	end
	if not placed(obj, cell) then
		if obj then SceneObject(obj):destroyObjectFromWorld() end
		return false
	end
	if at.npc then AiAgent(obj):addObjectFlag(AI_STATIC)
	elseif at.label then
		SceneObject(obj):setCustomObjectName(at.label)
		SceneObject(obj):setObjectMenuComponent("BilbousaMenagerieMenu")
	end
	writeData(slot(name), oid(obj))
	return true
end
function BilbousaMenagerie:start()
	if not isZoneEnabled("hutta") then return end
	local missing = false
	for name, at in pairs(sites) do
		if not spawn(name, at) then missing = true end
	end
	if missing then createEvent(60000, case, "start", nil, "") end
end

local function blackList(p)
	if BilbousaBlackList then return BilbousaBlackList:getCase(p) end
end
local function crossing(p)
	return BilbousaThirdBellRefuge and BilbousaThirdBellRefuge:getReceipt(p,"crossing") or ""
end
local marks = {
	guild={"star","moon","reed"}, sealed={"moon","reed","star"},
	blackmail={"reed","star","moon"}, hunters={"moon","star","reed"},
	plain={"star","reed","moon"}
}
local function pattern(p)
	-- The die is fixed at the scoring box, even if the hunter's case changes mid-job.
	local order = marks[get(p,"die")] or marks.plain
	local n = (tonumber(get(p,"stamp")) or 0)+1
	return "Die marks in order - " .. table.concat(order,", ") .. ". Next mark " .. n .. " of 3.", order[n], n
end

-- A temporary encounter belongs to a single player. A real tame or pet
-- control device is never created. Persist trust, not the spawned mobile ID.
local function animalKey(owner) return case .. ":nix:" .. owner end
local function animal(owner)
	local id = readData(animalKey(owner))
	local obj = id ~= 0 and getSceneObject(id)
	if obj and SceneObject(obj):isAiAgent() and AiAgent(obj):getCreatureTemplateName() == "bilbousa_menagerie_nix" then return obj end
end
local function clearAnimal(owner)
	local obj = animal(owner)
	deleteData(animalKey(owner))
	deleteData(animalKey(owner) .. ":until")
	deleteData(animalKey(owner) .. ":calm")
	if obj then
		AiAgent(obj):setFollowObject(nil)
		SceneObject(obj):destroyObjectFromWorld()
	end
end
local function safe(p, obj, distance)
	return fit(p) and placed(p,0) and not CreatureObject(p):isRidingMount()
		and placed(obj,0) and not CreatureObject(obj):isDead() and not CreatureObject(obj):isInCombat()
		and SceneObject(p):getDistanceTo3d(obj) <= distance and getTimestamp() < readData(animalKey(oid(p)) .. ":until")
end

local function sync(p, story, step, result, notify)
	local key = story.key
	local rows = #story.steps
	if not Journal.active(p, key) then
		if Journal.done(p, key) then return end
		Journal.begin(p, key, notify)
	end
	for n = 1, rows + #story.endings do
		local index = n - 1
		local complete = n <= rows and (result or n < step) or n > rows and story.endings[n - rows][1] == result
		if complete then
			if not Journal.taskDone(p, key, index) then Journal.task(p, key, index, "complete", false) end
		elseif not result and n == step then
			if not Journal.taskActive(p, key, index) then Journal.task(p, key, index, "active", notify) end
		elseif Journal.taskActive(p, key, index) or Journal.taskDone(p, key, index) then
			Journal.task(p, key, index, "clear", false)
		end
	end
	if result then Journal.complete(p, key, notify) end
end
local function directions(p, row)
	if row[1] == "pattern" then return row[3], pattern(p) end
	if row[1] == "lead" and get(p,"carrier") == "packed" then
		return "gate", "Nix is safe in the padded carrier. Check her in at the transport gate south of the blind."
	end
	if (row[1] == "trust" or row[1] == "lead") and not animal(oid(p)) then
		return "blind", "Use the keeper's whistle at the reed blind to call Nix back. She remembers you."
	end
	return row[3], row[4]
end
local function mark(p, job, notify)
	local story = stories[job]
	local row = story.steps[step(p, job)]
	if not row or not ready(p, job) then Journal.clearWaypoint(p, story.key) return end
	local where, hint = directions(p, row)
	local x, y = destination(sites[where])
	Journal.waypoint(p, story.key, "hutta", x, 0, y, row[2], hint)
	if notify then tell(p, row[2] .. ". " .. hint) end
end
local function advance(p, job)
	local n = step(p, job) + 1
	put(p, job, n)
	sync(p, stories[job], n, nil, true)
	mark(p, job, true)
end
function BilbousaMenagerie:playerLoggedIn(p)
	if not p or not CreatureObject(p):getPlayerObject() then return end
	for job, story in pairs(stories) do
		local n, done = step(p, job), result(p, job)
		if done ~= "" then
			sync(p, story, 0, done, false)
		elseif story.steps[n] then
			sync(p, story, n, nil, false)
			mark(p, job, false)
		end
	end
end

local function follow(p, obj)
	local ai = AiAgent(obj)
	ai:removeObjectFlag(AI_STATIONARY)
	ai:addObjectFlag(AI_NOAIAGGRO)
	ai:addObjectFlag(AI_ESCORT)
	ai:addObjectFlag(AI_FOLLOW)
	ai:setFollowObject(p)
	ai:setMovementState(AI_FOLLOWING)
	ai:setAITemplate()
	writeData(animalKey(oid(p)) .. ":until", getTimestamp()+300)
end
local function whistle(p)
	if CreatureObject(p):isRidingMount() then tell(p, "Dismount before calling Nix.") return end
	local owner = oid(p)
	if animal(owner) then return end
	local h = getWorldFloor(-1166,1580,"hutta")
	local obj = h and spawnMobile("hutta","bilbousa_menagerie_nix",0,-1166,h,1580,-90,0)
	if not placed(obj,0) then
		if obj then SceneObject(obj):destroyObjectFromWorld() end
		tell(p,"No answer from the reeds. Try the whistle again.")
		return
	end
	local k = animalKey(owner)
	writeData(k,oid(obj))
	writeData(k .. ":until",getTimestamp()+300)
	SceneObject(obj):setCustomObjectName("Nix (" .. CreatureObject(p):getFirstName() .. "'s rescue)")
	if step(p,"handler") == 6 then
		follow(p,obj)
		mark(p,"handler",true)
	else
		AiAgent(obj):addObjectFlag(AI_STATIONARY)
		if step(p,"handler") == 4 then advance(p,"handler") else mark(p,"handler",true) end
	end
	createEvent(2000,case,"watch",nil,owner .. ":" .. oid(obj))
end
function BilbousaMenagerie:watch(_, args)
	local owner, id = args:match("^(%d+):(%d+)$")
	if not owner or readData(animalKey(owner)) ~= tonumber(id) then return end
	local p, obj = getSceneObject(tonumber(owner)), animal(owner)
	local ghost = p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject()
	if not ghost or not PlayerObject(ghost):isOnline() then clearAnimal(owner) return end
	local n = step(p,"handler")
	if (n ~= 5 and n ~= 6) or not ready(p,"handler") or get(p,"carrier") ~= "" then
		clearAnimal(owner)
		return
	end
	if not safe(p,obj,40) then
		clearAnimal(owner)
		tell(p,"Nix slipped back into the reeds. You can call her again at the blind.")
		mark(p,"handler",false)
		return
	end
	createEvent(2000,case,"watch",nil,args)
end

-- Offer and revalidate the two investigations separately. The scoring
-- box and the gate can each have actions from both on the same menu.
local function choices(p, row, name)
	local list = {}
	local function add(id, text, reply, op) table.insert(list,{id,text,reply,op}) end
	local function retry(id, text, reply) add(id,text,reply,"retry") end
	local id = row[1]
	if id == "inspect" then
		retry(20,"Log a spent charge","The counter is full. What made the red mark?")
		add(21,"Compare the full counter with the scoring","The red arc is a match number. RG-19. A salvage slip inside the case bears Tebb Nox's mark.")
		local lead = ({guild="Open Zirta's evidence file", sealed="Check your sealed copy", blackmail="Follow the dispatch payoff", hunters="Ask the surviving hunters"})[blackList(p)]
		if lead then add(22,lead,"Sorn's old supplier sold empty stunners as starting bells. Tebb Nox signed for lot RG-19.") end
	elseif id == "lot" then
		add(23,"Choose an empty RG-19 case","Red Gate, bout nineteen. Beneath the false lining you find a clean pattern blank and a scorekeeper's stub.")
		retry(24,"Take the charged Guild lot","These are ordinary issue. Leave them for the hunters.")
	elseif id == "read" then
		retry(25,"Count shots fired","No shots at all. The only meter that moved counted collars.")
		add(26,"Match collar nineteen","The stunner woke every collar on the card. The ring calls that a fair start.","die")
		local clue = ({palace="Compare Vurgo's inspection tags",wild="Read Nix's discarded collar",refuge="Consult the sanctuary register"})[result(p,"handler")]
		if clue then add(27,clue,"The handler's evidence identifies every collar the scorekeeper hid. The jig can copy the release mark.","die") end
	elseif id == "pattern" then
		local hint, expected, n = pattern(p)
		retry(28,"Read the die",hint)
		for i,symbol in ipairs({"star","moon","reed"}) do
			add(28+(n-1)*3+i,"Impress " .. n .. " - " .. symbol,nil,symbol == expected and "stamp" or "reset")
		end
	elseif id == "proof" then
		add(38,"Test the empty cage","The latch swings free in silence. The replacement works. Now take it to the scoring box.")
		retry(39,"Test a live collar","Orra's warning is stamped on the blank. Empty cages only.")
	elseif id == "open" then
		retry(40,"Pay the winning tickets","The bookie offers you a cut to forget the animals. The gates are still locked.")
		add(41,"Cancel bets and release the cages","A dozen latches drop. The scorekeeper vanishes, leaving you the names of the buyers.")
	elseif id == "order" then
		add(42,"Weigh the empty return","Vurgo paid for a live anooba. The crate came back empty, with odds of nineteen to one. Tebb Nox signed twice.")
		retry(43,"File the invoice as delivered","Vela points at a bill for a month's feed. The bowl has never been used.")
		if (readScreenPlayData(p,"BilbousaBanquet","droid_result") or "") ~= "" then
			add(44,"Request P7-R's delivery minutes","P7-R remembers Tebb returning the crate empty before Vurgo even left the table. Someone diverted the animal.")
		end
	elseif id == "trail" then
		retry(45,"Follow the wide drag mark","The crate left a long groove. No animal was inside it.")
		add(46,"Read the paired paw prints","The small prints double back to the reeds. Two soft calls ought to bring her out.")
	elseif name == "blind" and (id == "call" or id == "trust" or id == "lead") and get(p,"carrier") == "" then
		local obj = animal(oid(p))
		if not obj then
			add(47,"Give two soft calls",nil,"call")
			retry(48,"Ring the brass bell","A shape shrinks into the reeds. The keeper told you to use two soft calls.")
		else
			add(49,"Let Nix return to cover",nil,"recall")
			if id == "lead" then add(50,"Settle Nix in the padded carrier",nil,"pack") end
		end
	elseif id == "lead" and name == "gate" then
		add(51,"Check Nix into the quiet pen",nil,"checkin")
	elseif id == "book" then
		add(52,"Match RG-19 to the animal roll","The prize sheet lists ten collectors. The feed ledger lists the same ten as sellers. They were buying their own animals back.")
		retry(53,"Read the winning tickets","The bettors used false names. Check the animals instead.")
		local clue = ({guild="Use Orra's Guild evidence seal",pirates="Read the Freebooters' cargo list",bell="Use the Third Bell release pattern"})[result(p,"smith")]
		if clue then add(54,clue,"The release pattern opens a hidden list of collectors. You copy the lot before the board goes dark.") end
	end
	return list
end
local function options(obj, p)
	local all = {}
	if not obj or not p or not SceneObject(p):isPlayerCreature() then return all end
	for job, story in pairs(stories) do
		local row = story.steps[step(p,job)]
		if row and ready(p,job) then
			local name = row[3]
			if row[1] == "lead" and near(p,obj,"blind") then name = "blind" end
			if not sites[name].npc and near(p,obj,name) then
				for _, opt in ipairs(choices(p,row,name)) do table.insert(all,{job=job, opt=opt}) end
			end
		end
	end
	return all
end
local function handle(p, job, opt)
	if opt[3] then tell(p,opt[3]) end
	local op = opt[4]
	if op == "retry" then return
	elseif op == "call" then whistle(p) return
	elseif op == "recall" then
		clearAnimal(oid(p))
		mark(p,job,true)
		return
	elseif op == "die" then
		put(p,"die",blackList(p) or "plain")
	elseif op == "reset" then
		erase(p,"stamp")
		tell(p,"The impression buckles. Flatten the blank and start the three marks again.")
		mark(p,job,true)
		return
	elseif op == "stamp" then
		local _, _, n = pattern(p)
		if n < 3 then
			put(p,"stamp",n)
			mark(p,job,true)
			return
		end
		erase(p,"stamp")
		erase(p,"die")
		tell(p,"The third mark holds. The quiet substitute fits the empty case.")
	elseif op == "pack" or op == "checkin" then
		if get(p,"carrier") ~= "packed" then
			local obj = animal(oid(p))
			if not safe(p,obj,12) then
				tell(p,"Bring Nix within 12 meters on foot. If you lost her, use the reed blind again.")
				return
			end
			clearAnimal(oid(p))
		end
		if op == "pack" then
			put(p,"carrier","packed")
			mark(p,job,true)
			return
		end
		erase(p,"carrier")
		tell(p,"Nix curls up in the quiet pen. Her collar reads RG-19. The scorekeeper called it her lucky number.")
	end
	advance(p,job)
end

BilbousaMenagerieMenu = {}
function BilbousaMenagerieMenu:fillObjectMenuResponse(obj, menu, p)
	for _, entry in ipairs(options(obj,p)) do
		LuaObjectMenuResponse(menu):addRadialMenuItem(entry.opt[1],3,entry.opt[2])
	end
end
function BilbousaMenagerieMenu:handleObjectMenuSelect(obj, p, selection)
	for _, entry in ipairs(options(obj,p)) do
		if selection == entry.opt[1] then handle(p,entry.job,entry.opt) break end
	end
	return 0
end

local function meeting(p, npc)
	if not fit(p) or not npc or not SceneObject(npc):isAiAgent() or CreatureObject(npc):isDead()
		or CreatureObject(npc):isInCombat() then return "away" end
	local role = AiAgent(npc):getCreatureTemplateName():match("^bilbousa_menagerie_(%a+)$")
	if role == "nix" then
		if not placed(npc,0) or not placed(p,0) or SceneObject(p):getDistanceTo3d(npc)>6 then return "away" end
		if readData(animalKey(oid(p))) ~= oid(npc) then return "other" end
		if not ready(p,"handler") or not safe(p,npc,6) then return "away" end
		if step(p,"handler")==5 then return "trust" end
		if step(p,"handler")==6 then return "following" end
		return "away"
	end
	if not near(p,npc,role) then return "away" end
	if role == "factor" then
		local a = step(p,"smith")==2 and ready(p,"smith")
		local b = step(p,"handler")==2 and ready(p,"handler")
		if a and b then return "both" end
		if a then return "buyer" end
		if b then return "dealer" end
		return "factor"
	end
	for job, story in pairs(stories) do
		if role == story.giver then
			if result(p,job) ~= "" then return "after",job end
			if not qualified(p,job) then return "locked",job end
			local n = step(p,job)
			if n == 0 then return "offer_" .. job,job end
			if n == #story.steps then return story.steps[n][1],job end
			if story.steps[n] then return "working",job end
		end
	end
	return "away"
end

local buyers = {
	guild="Orra sealed the pattern. A Guild inspector now checks every empty case I ship.",
	pirates="The Freebooters bought the pattern. I'm paying freight on crates they already stole.",
	bell="The Third Bell got the pattern. Transport locks keep opening in my yard."
}
local homes = {
	palace="Vurgo's inspectors have come for my books.",
	wild="The bookie offered a fortune for fresh tracks. Nobody's found a single one.",
	refuge="Vela sent me a bill for an entire sanctuary's supper."
}
local function reply(p, page, job)
	if page == "factor" then
		local a, b = buyers[result(p,"smith")], homes[result(p,"handler")]
		if a and b then return a .. " " .. b .. " I'm getting out of livestock." end
		if a then return a .. " Ask Vela Ralo at the palace keeper's station about the missing cargo." end
		if b then return b .. " Talk to Orra Senn in the Guild armory. She kept the stunner." end
		return "If Orra in the Guild armory asks, I trade in scrap. If Vela in the palace keeper's station asks, I've never seen an anooba."
	end
	if page == "offer_smith" then
		local lead = result(p,"handler") ~= "" and "That collar you traced for Vela carries the mark on this stunner."
			or blackList(p) and "Remember Sorn's warrants? His old supplier is moving stunners now."
			or "A hunter swears his stunner fired at the Red Gate."
		return lead .. " Hot barrel, full charge. Find out what it did and make something that undoes it. The Guild put up 5,600 credits."
	end
	if page == "offer_handler" then
		local lead = result(p,"smith") ~= "" and "The cages opened. One animal was already missing."
			or "Vurgo ordered a marsh anooba. I got an empty crate and a betting slip."
		return lead .. " Her name's Nix. Someone put her on the fight card. I'll pay 5,600 credits to get her back safely."
	end
	if page == "issue" and crossing(p) ~= "" then
		return "Marda sent word from Stillwater. They could use a way to open the next transport. The Guild and the pirates have offers of their own. Who keeps your pattern?"
	end
	if page == "home" and result(p,"smith") == "bell" then
		return "Marda's crew opened another transport with your pattern. Nix could share a sanctuary with those rescues. Or she could live under palace protection or go back to the reeds. Your call."
	end
	if not job then return end
	local story = stories[job]
	if page == "working" then
		local _, hint = directions(p,story.steps[step(p,job)])
		return story.title .. ". " .. hint
	elseif page == "locked" then
		return "I need a " .. story.profession .. " with Novice training or better. " ..
			(step(p,job)>0 and "Your progress is safe until you're trained again." or "Ask me again once you're trained.")
	elseif page == "after" then
		for _, ending in ipairs(story.endings) do
			if ending[1] == result(p,job) then return ending[3] end
		end
	end
end
local function finish(p, job, choice)
	local story = stories[job]
	local bag = SceneObject(p):getSlottedObject("inventory")
	if not bag or SceneObject(bag):isContainerFullRecursive() then return false end
	local item = giveItem(bag, story.prize, -1)
	if not item then return false end
	SceneObject(item):setCustomObjectName(story.label)
	put(p, job .. "_result", choice)
	erase(p, job)
	sync(p, story, 0, choice, true)
	Journal.clearWaypoint(p, story.key)
	CreatureObject(p):addBankCredits(story.fee, true)
	tell(p, story.title .. " complete. " .. story.fee .. " credits and " .. story.label .. ".")
	if result(p,"smith") ~= "" and result(p,"handler") ~= "" then
		tell(p,"Red Gate - Tebb Nox at Bay Six has the final account for both jobs.")
	elseif job == "smith" then
		tell(p,"A Creature Handler can follow the missing shipment. Ask Vela below the palace waterworks, down the keeper's stair.")
	else
		tell(p,"A Weaponsmith can trace RG-19. See Orra in the Guild armory, west of the north mess.")
	end
	return true
end
local function withdraw(p, job)
	if job == "handler" then
		clearAnimal(oid(p))
		erase(p,"carrier")
	else
		erase(p,"stamp")
		erase(p,"die")
	end
	erase(p,job)
	Journal.abort(p,stories[job].key,false)
	Journal.clearWaypoint(p,stories[job].key)
end
local function personal(screen, text)
	local copy = LuaConversationScreen(screen):cloneScreen()
	LuaConversationScreen(copy):setCustomDialogText(text)
	return copy
end
BilbousaMenagerieHandler = conv_handler:new {}
function BilbousaMenagerieHandler:getInitialScreen(p, npc, template)
	local page = meeting(p,npc)
	return LuaConversationTemplate(template):getScreen(page)
end
function BilbousaMenagerieHandler:runScreenHandlers(template, p, npc, selected, screen)
	if not screen then return end
	local function show(name) return LuaConversationTemplate(template):getScreen(name) end
	local page, job = meeting(p,npc)
	local action = LuaConversationScreen(screen):getScreenID()
	if page == action or page == "locked" or page == "after" then
		local text = reply(p,page,job)
		return text and personal(show(page),text) or show(page)
	end
	if action == "later" then return screen end
	if page == "trust" then
		local key = animalKey(oid(p)) .. ":calm"
		if action == "palm" then writeData(key,oid(npc))
		elseif action == "flinch" then deleteData(key)
		elseif action == "walk" and readData(key)==oid(npc) then
			deleteData(key)
			follow(p,npc)
			advance(p,"handler")
		else return show("away") end
	elseif (page == "buyer" or page == "both") and action == "ticket" then
		advance(p,"smith")
	elseif (page == "dealer" or page == "both") and action == "whistle" then
		advance(p,"handler")
	elseif not job then return show("away")
	elseif page == "offer_" .. job and action == "take_" .. job then
		advance(p,job)
		return personal(screen,stories[job].steps[1][4])
	elseif page == "working" then
		if action == "remind" then mark(p,job,true)
		elseif action == "drop" then withdraw(p,job)
		elseif action ~= "cancel" then return show("away") end
	elseif step(p,job) == #stories[job].steps then
		for _, ending in ipairs(stories[job].endings) do
			if ending[1] == action then
				if not finish(p,job,action) then return show("full") end
				return screen
			end
		end
		return show("away")
	else return show("away") end
	return screen
end
