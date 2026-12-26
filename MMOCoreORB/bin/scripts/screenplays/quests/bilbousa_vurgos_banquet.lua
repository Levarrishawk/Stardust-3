local Journal = require("managers.quest.journal")
local case = "BilbousaBanquet"
BilbousaBanquet = ScreenPlay:new {numberOfActs=1, screenplayName=case}
registerScreenPlay("BilbousaBanquet", true)

-- Each investigation stands alone. The last toast is reconstructed on
-- Vurgo's orders, so a later investigation never undoes an earlier rescue.
-- Row order is the saved journal bit order. Endings are exclusive.
local stories = {
	entertainer = {
		key = "quest/bilbousa_banquet_entertainer", title = "An Audience with a Hutt",
		giver = "bar_cashier", skill = "social_entertainer", profession = "Entertainer", fee = 5200,
		prize = "object/tangible/loot/misc/speaker_s01.iff", label = "Talla's Encore Speaker",
		description = "Vurgo wants a new act for his banquet. Someone has paid the cantina for an encore before the audition. Find out what the audience is supposed to miss.",
		summary = "Your performance covered a search of the gallery. You broke the cue that sent a poisoned cup to Vurgo and traced the paid applause to a palace steward.",
		steps = {
			{"audition", "Play for the house", "audition", "Inside the Bilbousa cantina use the audition stand in the northeast corner. Start dancing or playing music within 20 seconds. Stay within six meters for eight seconds."},
			{"advance", "Follow the advance", "till", "Check the order till beside Talla at the bar. Find the payment for a third round with no drinks."},
			{"invite", "Collect the invitation", "bar_cashier", "Ask Talla at the cantina bar about the prepaid encore. She has a pass for the private gallery."},
			{"audience", "Meet your host", "banquet_host", "Enter the palace. Go south, east up the stairs, southeast from the petition office and west through the visitors' gallery to Tesk's kitchen. Go south into the private gallery and follow the bend to Vurgo."},
			{"encore", "Hold the room", "cue", "Use the cue desk in the private gallery by the kitchen door. Dance or play music within six meters for eight seconds while Talla's runner searches the steward's place."},
			{"silence", "Break the cue", "cue", "Listen at the cue desk. The third burst of applause starts the serving arm. Cut that channel and leave the witnesses audible."},
			{"bill", "The price of applause", "bar_cashier", "Take the steward's signed bill to Talla inside the cantina. Name the buyer in public or sell the receipt to the Freebooters."}
		},
		endings = {
			{"expose", "A name on the bill", "Talla read the steward's name aloud. The audience turned up without being paid this time."},
			{"sell", "A private performance", "The Freebooters bought the receipt. The steward's next trip offworld will be expensive."}
		}
	},
	chef = {
		key = "quest/bilbousa_banquet_chef", title = "A Matter of Taste",
		giver = "palace_chef", skill = "crafting_chef", profession = "Chef", fee = 5400,
		prize = "object/tangible/furniture/decorative/carved_bowl.iff", label = "Tesk's Challenger Bowl",
		description = "Chef Tesk and a rival are serving the same dish to Vurgo. A silver cup has already gone black. Recreate the banquet course and find where the poison entered service.",
		summary = "You cleared both kitchens, stopped the tainted toast and found a delivery seal hidden under the steward's cup.",
		steps = {
			{"reed", "Something sweet", "bulbs", "At the reed gatherer's basket west of town, take the sweet white bulbs for the banquet glaze. Leave Tesk's peppery purple bulbs for the stew."},
			{"stock", "Smoke on the water", "eeltrap", "Visit the eel trap farther west. Take the sealed smoked stock from the upper tray. The open tin belongs to the fisherman."},
			{"cordial", "A drink for the judges", "till", "Use the order till beside Talla inside the cantina. Mix a clear reed cordial with no coloring. It should show every speck in the cup."},
			{"cook", "Match the challenger's dish", "simmer", "Return to Tesk's steam kitchen in the palace. Go east up the stairs, southeast from the petition office and west through the gallery. At the cooker reduce the stock, fold in the bulbs, then glaze off the heat."},
			{"compare", "Blind tasting", "tasting", "At Vurgo's tasting stand in the kitchen pour the same clear cordial into two different cups. See what follows the cup when the portions change places."},
			{"tray", "Stop the service", "sideboard", "Go south from the kitchen into the private gallery. At the banquet sideboard isolate the silver cup with the false foot before the third toast."},
			{"warn", "Who hears first?", "palace_chef", "Take the delivery seal back to Chef Tesk in the steam kitchen. Warn the whole serving crew or send the evidence straight to Vurgo."}
		},
		endings = {
			{"crew", "Every cup overturned", "The servers stopped every tray. Both cooks kept their jobs and the kitchen kept a copy of the seal."},
			{"host", "The host's privilege", "Vurgo's guard took the steward's delivery seal. Tesk served the last course in earthenware."}
		}
	},
	droid = {
		key = "quest/bilbousa_banquet_droid", title = "Selective Memory",
		giver = "customs_witness", skill = "crafting_droidengineer", profession = "Droid Engineer", fee = 5600,
		prize = "object/tangible/loot/misc/recording_rod_s01.iff", label = "P7-R's First Voluntary Recording",
		description = "P7-R took the minutes of Vurgo's banquet. Now the palace wants the witness wiped. C4-L intercepted a discarded memory spindle and a maintenance order signed before dinner.",
		summary = "You repaired P7-R and found the order that turned applause into a command to serve Vurgo a poisoned cup. The droid remembers your decision.",
		steps = {
			{"manifest", "A witness in transit", "gate", "At the outbound register east of C4-L in the starport plaza, find the spindle logged as scrap before the banquet."},
			{"salvage", "A voice among the coils", "coils", "Search the salvaged lift coils at Bay Six southwest of the bazaar. Recover the cold spindle with the palace seal. The warm one is still in use."},
			{"isolate", "Keep the witness awake", "wipe", "At the customs service stand west of C4-L, isolate the command bus before reading the spindle. Keep the memory bus powered."},
			{"permission", "Ask the recorder", "banquet_recorder", "At the palace go east up the stairs, southeast from the petition office and west through the visitors' gallery to the kitchen. Go south into the private gallery. Ask P7-R about the missing minutes."},
			{"splice", "Put the minutes in order", "sideboard", "Use the gallery sideboard to patch the recorder. Restore the three fragments in time order. The seal clicks first, then the applause starts, then the arm moves."},
			{"playback", "An order in his own voice", "banquet_recorder", "Ask P7-R in the private gallery to play the steward's command with the serving arm disconnected."},
			{"custody", "Whose memory is it?", "customs_witness", "Return to C4-L on the east side of the starport plaza. File the intact minutes, erase the private exchange or give P7-R the only key."}
		},
		endings = {
			{"restore", "On the public record", "C4-L filed the whole recording. The steward and every guest can hear exactly who gave the order."},
			{"erase", "A minute of silence", "P7-R kept the command and erased the guests' private pleas. The steward cannot use their names."},
			{"choice", "A witness by choice", "P7-R kept the only key and volunteered a statement in a voice of his own choosing."}
		}
	}
}

-- Reuse the City Stories roster and evidence. Interior journal locations
-- point to the building entrances. Interactions use the exact indoor cell.
local cantina, kitchen, gallery = 390000021, 390000167, 390000171
local sites = {
	bar_cashier={cell=cantina}, till={cell=cantina},
	palace_chef={cell=kitchen}, simmer={cell=kitchen}, tasting={cell=kitchen},
	customs_witness={cell=0, x=-755, y=1695}, gate={cell=0, x=-726, y=1680},
	coils={cell=0, x=-863, y=1420}, wipe={cell=0, x=-781, y=1697},
	bulbs={cell=0, x=-1020, y=1620}, eeltrap={cell=0, x=-1092, y=1650},
	audition={cell=cantina, x=-10, h=-0.895, y=-10, facing=30, model="data_terminal_free_s1", label="Cantina - Audition Stand"},
	cue={cell=gallery, x=-50, h=3, y=53, facing=-30, model="technical_console_s02", label="Private Gallery - Encore Cue Desk"},
	sideboard={cell=gallery, x=-34, h=3, y=55, facing=180, model="desk_map_table", label="Vurgo's Banquet - Service Sideboard"},
	banquet_host={cell=gallery, x=-56, h=3, y=42, facing=10, npc=true},
	banquet_recorder={cell=gallery, x=-38, h=3, y=54, facing=90, npc=true}
}
local function destination(at)
	if at.cell == cantina then return -695, 1575 end
	if at.cell ~= 0 then return -767, 1410 end
	return at.x, at.y
end
function BilbousaBanquet:start()
	if not isZoneEnabled("hutta") then return end
	local missing = false
	for name, site in pairs(sites) do
		if (site.npc or site.model) and not BilbousaCityStories:placeSite(name, site) then missing = true end
	end
	if missing then createEvent(60000, case, "start", nil, "") end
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
local function near(p, o, name)
	return BilbousaCityStories:atSite(p, o, name, sites[name].cell)
end
local function previous(p, id)
	return BilbousaCityStories:getCase(p, id)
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
	if row[1] == "cook" then
		return row[4] .. " Next step " .. ((tonumber(get(p, "course")) or 0) + 1) .. " of 3."
	elseif row[1] == "splice" then
		return row[4] .. " Next fragment " .. ((tonumber(get(p, "fragment")) or 0) + 1) .. " of 3."
	end
	return row[4]
end
local function mark(p, job, notify)
	local story = stories[job]
	local row = story.steps[step(p, job)]
	if not row or not ready(p, job) then Journal.clearWaypoint(p, story.key) return end
	local x, y = destination(sites[row[3]])
	local hint = directions(p, row)
	Journal.waypoint(p, story.key, "hutta", x, 0, y, row[2], hint)
	if notify then tell(p, row[2] .. ". " .. hint) end
end
local function advance(p, job)
	local n = step(p, job) + 1
	put(p, job, n)
	sync(p, stories[job], n, nil, true)
	mark(p, job, true)
end
function BilbousaBanquet:playerLoggedIn(p)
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

-- One live audition per player. Never resume a timed performance from a
-- saved quest bit. Every callback must still own the current attempt.
local function performanceKey(owner) return case .. ":show:" .. owner end
local function playing(p)
	return CreatureObject(p):isDancing() or CreatureObject(p):isPlayingMusic()
end
local function perform(p)
	local owner = oid(p)
	local token = getTimestampMilli()
	local key = performanceKey(owner)
	local last = readData(key)
	if last > 0 and token - last < 32000 then
		tell(p, "Your cue is already lit. Stay here and dance or play music.")
		return
	end
	writeData(key, token)
	tell(p, "The cue light comes on. Start dancing or playing music within 20 seconds and keep going for eight seconds.")
	local count = playing(p) and 0 or -1
	createEvent(2000, case, "checkShow", nil, owner .. ":" .. token .. ":" .. count)
end
function BilbousaBanquet:checkShow(_, args)
	local owner, token, count = args:match("^(%d+):(%d+):(-?%d+)$")
	if not owner then return end
	token, count = tonumber(token), tonumber(count)
	local key = performanceKey(owner)
	if readData(key) ~= token then return end
	local p = getSceneObject(tonumber(owner))
	local ghost = p and SceneObject(p):isPlayerCreature() and CreatureObject(p):getPlayerObject()
	if not ghost or not PlayerObject(ghost):isOnline() then deleteData(key) return end
	local row = stories.entertainer.steps[step(p, "entertainer")]
	if not row or (row[1] ~= "audition" and row[1] ~= "encore") or not ready(p, "entertainer") then
		deleteData(key)
		return
	end
	local name = row[3]
	local desk = getSceneObject(readData("BilbousaCityStories:site:" .. name))
	local elapsed = getTimestampMilli() - token
	local live = playing(p)
	if not near(p, desk, name) or elapsed > 32000 or (not live and (count >= 0 or elapsed >= 20000)) then
		deleteData(key)
		tell(p, "The cue light goes out. Use the stand or desk again when you're ready.")
		return
	end
	if live then count = count+1 end
	if count >= 4 then
		deleteData(key)
		tell(p, name == "audition" and "A palace runner hands Talla a purse. Someone paid for three rounds. Nobody ordered a drink."
			or "Talla's runner lifts a bill from under the steward's plate. Two bursts of applause. A motor starts on the third.")
		advance(p, "entertainer")
		return
	end
	createEvent(2000, case, "checkShow", nil, owner .. ":" .. token .. ":" .. count)
end

-- Distinct radial IDs at each shared prop leave existing city jobs available.
-- A completed investigation changes how another profession can recognize evidence.
local sequences = {
	cook = {field="course", first=40, labels={"Reduce stock", "Fold in bulbs", "Glaze off heat"},
		retry="The glaze splits. Tesk sets out fresh portions. Reduce, fold, then glaze.",
		done="Tesk tastes both dishes and shuts his eyes. 'Mine. No, hers. Fetch two cups.'"},
	splice = {field="fragment", first=60, labels={"Seal clicks", "Guests applaud", "Arm moves"},
		retry="The minutes skip backwards. Rewind the copy. Seal, applause, then arm.",
		done="Three fragments lock together. Someone used a voice command to arm the silver cup. P7-R can play it safely now."}
}
local function choices(p, row)
	local id = row[1]
	local list = {}
	local function add(n, label, text, op)
		table.insert(list, {n, label, text, op})
	end
	local function retry(n, label, text) add(n, label, text, "retry") end
	local cook, act, witness = result(p, "chef"), result(p, "entertainer"), result(p, "droid")
	if sequences[id] then
		local seq = sequences[id]
		local n = (tonumber(get(p, seq.field)) or 0)+1
		for i, label in ipairs(seq.labels) do
			add(seq.first+(n-1)*3+i, n .. " - " .. label, nil, i == n and "next" or "rewind")
		end
	elseif id == "audition" or id == "encore" then
		add(id == "audition" and 25 or 26, id == "audition" and "Start the audition" or "Cue the distraction", nil, "perform")
	elseif id == "advance" then
		retry(31, "Check the bar receipts", "The bar sold two drinks. Who paid for the third round?")
		add(32, "Trace the third round of applause", "Besk Tull bought three rounds of applause and a seat by Vurgo's serving arm.")
		if previous(p, "drinks") then add(33, "Trace Talla's old refund slips", "A familiar trick. Three rounds of nothing. This time the signature belongs to Besk Tull.") end
	elseif id == "silence" then
		retry(27, "Mute the guests", "The arm still twitches. The third clap is on a separate channel.")
		add(28, "Cut the third applause channel", "The serving arm locks. Under the table you hear Besk whisper, 'Why is he still breathing?'")
		if cook ~= "" then add(29, cook == "crew" and "Follow the servers' warning" or "Use the guard's delivery seal", "The false foot hides the receiver. You pull it clear before the third clap.") end
		if witness ~= "" then add(30, "Use P7-R's timing marks", "P7-R counts you in. You cut the motor cue before the tray can move.") end
	elseif id == "reed" then
		retry(20, "Take purple bulbs for stew", "Too sharp. Tesk needs the sweet white bulbs this time.")
		add(21, "Pick white bulbs for the glaze", "One bunch for the glaze and a clean stalk for the cordial.")
	elseif id == "stock" then
		add(22, "Take the sealed upper tin", "The stock smells of alder smoke. Two cooks stamped the seal.")
		retry(23, "Take the open tin", "The fisherman taps his spoon on the lid. 'Planning to eat my lunch too?'")
	elseif id == "cordial" then
		add(34, "Press a clear reed cordial", "Clear enough to read a receipt through. A black speck in the glass would show immediately.")
		retry(35, "Blend in ruby syrup", "Lovely color. It hides everything else in the cup.")
	elseif id == "compare" then
		retry(24, "Compare two different recipes", "Too many differences. Pour from one bottle into two cups.")
		add(25, "Split the clear cordial between cups", "Both dishes are clean. Only the silver cup turns black. Something inside its foot clicks.")
		local test = ({openpot="Ask the kitchen witnesses", samplepot="Use Tesk's sealed sample", privatepot="Compare the earpiece cast"})[previous(p, "appetite")]
		if test then add(26, test, "The old tasting trick needed a receiver. The new one is hidden under the silver cup.") end
	elseif id == "tray" then
		retry(36, "Blame the rival kitchen", "Both cooks used sealed stock. Check the silver cup.")
		add(37, "Quarantine the false-footed cup", "Poison beads inside the foot. The delivery seal underneath reads BESK TULL, HOUSEHOLD STEWARD.")
		if act ~= "" then add(38, act == "expose" and "Call the audience as witnesses" or "Match the pirates' receipt", "Besk paid for applause and a hollow cup on the same bill. You take it off the tray.") end
		if witness ~= "" then add(39, "Use the droid's service log", "P7-R's log singles out the silver cup. You find Besk's seal in its hollow foot.") end
	elseif id == "manifest" then
		add(50, "Read the early scrap manifest", "A palace spindle was sold as scrap an hour before dinner. Bay Six stored it among cold lift coils.")
		retry(51, "Read tonight's passenger list", "Droids leave as cargo. Check yesterday's advance shipments.")
		local record = ({sworn="Pull C4-L's witness docket", sanctuary="Ask the bonded couriers", loop="Check the uncut gate memory"})[previous(p,"droid")]
		if record then add(52, record, "C4-L identifies the steward's scrap ticket and a cold spindle at Bay Six.") end
	elseif id == "salvage" then
		retry(53, "Lift the warm spindle", "The lift sinks a centimeter. Try the cold one with the palace seal.")
		add(54, "Recover the cold palace spindle", "Under the dust is a line scratched in Basic. 'Please ask me first. P7-R.'")
	elseif id == "isolate" then
		retry(55, "Disconnect memory power", "Memory voltage is falling. Leave the bank live and isolate the commands.")
		add(56, "Isolate the command bus", "The spindle holds three sounds and an order to forget. Ask P7-R before you reconnect it.")
		if act ~= "" then add(57, act == "expose" and "Filter out the public encore" or "Read the Freebooters' cue sheet", "The third clap identifies the motor command. You isolate the line and preserve the minutes.") end
		if cook ~= "" then add(58, cook == "crew" and "Use the crew's service diagram" or "Match the guard's cup seal", "The silver cup has its own command bus. You isolate it. P7-R's memories stay powered.") end
	end
	return list
end
local function options(obj, p)
	if not p or not obj or not SceneObject(p):isPlayerCreature() then return end
	local all = {}
	for job, story in pairs(stories) do
		local row = story.steps[step(p, job)]
		if row and ready(p, job) and near(p, obj, row[3]) then
			for _, opt in ipairs(choices(p, row)) do
				table.insert(all, {job=job, row=row, option=opt})
			end
		end
	end
	return all
end
function BilbousaBanquet:fillMenu(obj, menu, p)
	for _, entry in ipairs(options(obj, p) or {}) do
		local opt = entry.option
		LuaObjectMenuResponse(menu):addRadialMenuItem(opt[1], 3, opt[2])
	end
end
function BilbousaBanquet:select(obj, p, selection)
	for _, entry in ipairs(options(obj, p) or {}) do
		local job, row, opt = entry.job, entry.row, entry.option
		if selection == opt[1] then
			local op = opt[4]
			if opt[3] then tell(p, opt[3]) end
			if op == "perform" then perform(p)
			elseif op == "next" or op == "rewind" then
				local seq = sequences[row[1]]
				local n = (tonumber(get(p, seq.field)) or 0)+1
				if op == "rewind" then
					erase(p, seq.field)
					tell(p, seq.retry)
					mark(p, job, true)
				elseif n == #seq.labels then
					erase(p, seq.field)
					tell(p, seq.done)
					advance(p, job)
				else
					put(p, seq.field, n)
					mark(p, job, true)
				end
			elseif op ~= "retry" then advance(p, job) end
			return true
		end
	end
	return false
end

-- No choices or dialogue are stored on the shared actors.
local function contact(p, npc)
	if not npc or not SceneObject(npc):isAiAgent() or CreatureObject(npc):isDead() or CreatureObject(npc):isInCombat() then return end
	local name = AiAgent(npc):getCreatureTemplateName():match("^bilbousa_(.+)$")
	if not sites[name] or not near(p, npc, name) then return end
	for job, story in pairs(stories) do
		if name == story.giver or (job == "entertainer" and name == "banquet_host")
			or (job == "droid" and name == "banquet_recorder") then return job, name end
	end
end
local function meeting(p, job, name)
	local story = stories[job]
	local n = step(p, job)
	local row = story.steps[n]
	if name ~= story.giver then
		if row and row[3] == name and ready(p, job) then return row[1] end
		return name == "banquet_host" and "host_idle" or "recorder_idle"
	end
	if result(p, job) ~= "" then return "after" end
	if not qualified(p, job) then return "locked" end
	if n == 0 then return "offer_" .. job end
	return row and row[3] == name and row[1] or "working"
end
function BilbousaBanquet:opening(p, npc)
	local job, name = contact(p, npc)
	if not job then return end
	if name ~= stories[job].giver then return meeting(p, job, name) end
	if qualified(p, job) or step(p, job) > 0 or result(p, job) ~= "" then return "menu_" .. job end
end

local offers = {
	entertainer = {
		patrons="Your friends with the refunded tabs are back.",
		tips="The servers remember who got their wages back.",
		split="Remember our little deal with the dealer? Someone else is buying empty rounds.",
		default="The bar is full of people who haven't bought a drink.",
		text="Vurgo needs an act. Someone paid in advance for the encore. I want to know why."
	},
	chef = {
		openpot="The kitchen hands from our blind tasting spotted it.",
		samplepot="I checked it against the sample we sealed.",
		privatepot="I found a second receiver just like that pastry cast.",
		default="Sava and I made the same dish for the banquet.",
		text="Vurgo's cup went black. The steward says one of us slipped him poison. Make a fresh course and a clear cordial. We'll test both kitchens."
	},
	droid = {
		sworn="My witness status gives me access to the port docket.",
		sanctuary="The couriers on my new shift intercepted this order.",
		loop="My supervisor still thinks my memory is blank. Most convenient.",
		default="I am C4-L. I count outbound cargo.",
		text="P7-R recorded Vurgo's banquet. His spindle was sold before dinner. Somebody ordered the rest of him wiped. Can you recover the minutes?"
	}
}
local function pitch(p, job)
	local offer = offers[job]
	local old = previous(p, ({entertainer="drinks",chef="appetite",droid="droid"})[job])
	local text = (offer[old] or offer.default) .. " " .. offer.text
	if result(p,"entertainer") ~= "" or result(p,"chef") ~= "" or result(p,"droid") ~= "" then
		text = text .. " Vurgo wants the toast staged again until he knows the whole trick."
	end
	return text .. " The fee is " .. stories[job].fee .. " credits."
end
local function host(p)
	local a, b, c = result(p,"entertainer"), result(p,"chef"), result(p,"droid")
	if a ~= "" and b ~= "" and c ~= "" then
		local buyer = a == "expose" and "Every bar in town knows Besk's name." or "The pirates have Besk's bill."
		local seal = b == "crew" and "My servers kept his seal." or "My guards have his seal."
		local voice = ({restore="The port has his voice and every whispered name.",erase="The port has his voice. My staff have their secrets.",
			choice="My recorder has agreed to testify. He has also asked for wages."})[c]
		return buyer .. " " .. seal .. " " .. voice .. " Three witnesses to one toast. Besk has sent his resignation. I sent it back. He still owes me dinner."
	end
	if a ~= "" or b ~= "" or c ~= "" then
		return "Besk's little surprise failed. I want the bill, the seal on the cup and the order in his own voice. Ask Talla at the cantina, Tesk in the kitchen and C4-L at the starport."
	end
	return "Vurgo's table is open. My cashier Talla needs an Entertainer. Tesk wants a Chef. C4-L needs a Droid Engineer. Tell them I expect a memorable evening."
end
local function response(p, job, page)
	local story = stories[job]
	if page == "offer_" .. job then return pitch(p, job) end
	if page == "host_idle" then return host(p) end
	if page == "recorder_idle" then
		return ({restore="I have become a public document. It is a very odd feeling.",erase="I hear a spoon fall where the names used to be. Thank you.",
			choice="For the record, I would like to be called Seven."})[result(p, "droid")]
	end
	if page == "working" then return directions(p, story.steps[step(p, job)]) end
	if page == "locked" then return "You need Novice " .. story.profession .. " training. I'll hold your place." end
	if page == "after" then
		for _, ending in ipairs(story.endings) do
			if result(p, job) == ending[1] then return ending[3] end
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
	if result(p,"entertainer") ~= "" and result(p,"chef") ~= "" and result(p,"droid") ~= "" then
		tell(p, "The banquet - Vurgo wants a word with you in the private gallery. The steward has resigned.")
	end
	return true
end
local function withdraw(p, job)
	if job == "entertainer" then deleteData(performanceKey(oid(p)))
	elseif job == "chef" then erase(p, "course")
	else erase(p, "fragment") end
	erase(p, job)
	Journal.abort(p, stories[job].key, false)
	Journal.clearWaypoint(p, stories[job].key)
end
local forward = {invite="pass", audience="listen", permission="consent", playback="hear"}
function BilbousaBanquet:talk(template, p, npc, action)
	local function show(id, text)
		local page = LuaConversationTemplate(template):getScreen("bs_vq_" .. id)
		if not text then return page end
		local copy = LuaConversationScreen(page):cloneScreen()
		LuaConversationScreen(copy):setCustomDialogText(text)
		return copy
	end
	local function away() return LuaConversationTemplate(template):getScreen("bs_away") end
	local job, name = contact(p, npc)
	if not job then return away() end
	local story = stories[job]
	local page = meeting(p, job, name)
	if action == "menu_" .. job and name == story.giver then return show(action) end
	if action == page or action == "job" and name == story.giver then return show(page, response(p, job, page)) end
	if page == "locked" or page == "after" then return show(page, response(p, job, page)) end
	if action == "later" then return show(action) end
	if not ready(p, job) then return away() end
	if page == "offer_" .. job and action == "take_" .. job then
		advance(p, job)
		return show(action, story.steps[1][4])
	elseif page == "working" then
		if action == "remind" then mark(p, job, true)
		elseif action == "drop" then withdraw(p, job)
		elseif action ~= "cancel" then return away() end
	elseif forward[page] == action then
		advance(p, job)
	elseif name == story.giver and step(p, job) == #story.steps then
		for _, ending in ipairs(story.endings) do
			if action == ending[1] then
				if not finish(p, job, action) then return show("full") end
				return show(action)
			end
		end
		return away()
	else return away() end
	return show(action)
end
