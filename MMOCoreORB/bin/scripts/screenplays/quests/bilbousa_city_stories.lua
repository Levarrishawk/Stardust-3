-- Independent street cases. Saved state is per player, never on a shared prop or actor.
local Journal = require("managers.quest.journal")
local Ring = require("screenplays.quests.bilbousa_stolen_speeders")
local Credits = require("screenplays.quests.bilbousa_easy_credits")
local Hospitality = require("screenplays.quests.bilbousa_hospitality")
local zone, case = "hutta", "BilbousaCityStories"
BilbousaCityStories = ScreenPlay:new {numberOfActs = 1, screenplayName = case}
registerScreenPlay("BilbousaCityStories", true)

-- Each step supplies the journal row, exterior waypoint and (for dialogue)
-- the speaker and reply that advances the case. Append new rows to preserve task IDs.
local stories = {
	berth = {
		name = "BilbousaBerth", key = "quest/bilbousa_shadow_on_the_next_berth",
		title = "A Shadow on the Next Berth", giver = "hauler", accept = "appeal",
		description = "The Freight Skipper paid Zelbo for six hours on the apron. Now the dockmaster wants a second fee for the shadow of the ship. Check the meters before the port impounds the freighter.",
		summary = "You proved the shadow arrived before the freighter and settled the disputed landing charge. The Freight Skipper has your copy of the ruling.",
		steps = {
			{"clerk", "The Other Book", -758, 1674, "Ask the Landing Fee Clerk beside Zelbo at the cargo manifest stand for the Freight Skipper's second invoice.", "clerk", "invoice"},
			{"four", "Wheels Down", -756, 1647, "Read the touchdown strip on the Berth Four meter at the arch south of the toll desk. The charge covers six hours. Check when they started."},
			{"five", "A Paying Shadow", -776, 1647, "Berth Four recorded touchdown at 10:04. Inspect the shadow charge on the Berth Five meter farther west."},
			{"hearing", "The Early Arrival", -762, 1674, "Berth Five began charging at 09:52. The ship landed at 10:04. Challenge Zelbo the Hutt at the toll desk.", "hutt", "ruling"},
			{"settle", "A Binding Precedent", -759, 1670, "Zelbo signed a blank correction. Return to the Freight Skipper and decide whose account to credit.", "hauler"}
		},
		endings = {
			{"fleet", "Copies for Everyone", "You posted the ruling on the freight board. Everyone charged for a shadow can claim a refund.", 1400},
			{"skipper", "Clear for Takeoff", "You secured an immediate refund and departure clearance for the skipper. The other crews still owe Zelbo.", 1800},
			{"lease", "Sublet the Shade", "You registered the shadow as a tenant and took a cut of the rent. Zelbo is already measuring the wings.", 2300}
		}
	},
	drinks = {
		name = "BilbousaDrinks", key = "quest/bilbousa_whos_buying",
		title = "Who's Buying?", giver = "bar_cashier", accept = "audit",
		description = "A cantina cashier has a stack of orders bearing your signature. Someone in Skye's booth has been buying rounds on your tab. Follow the money before the servers lose their wages.",
		summary = "You caught the Stolen Goods Dealer cashing out drinks that nobody poured. Your tab is clear. Talla at the cantina remembers who got the proceeds.",
		steps = {
			{"booth", "Drinks on Me", -695, 1575, "Inside the cantina, ask Skye in the booth with Vaak and the dealer who signed for the Ruby Bliels.", "gunner", "coaster"},
			{"till", "The Empty Bottle", -695, 1575, "Use the order till beside Talla at the cantina bar. Order something the bar cannot serve. Skye says the last blue milk went sour yesterday."},
			{"dealer", "Hold the Change", -695, 1575, "The till refunded the blue milk to coat check ticket 41. Confront the Stolen Goods Dealer in Skye's booth with the duplicate.", "dealer", "stub"},
			{"box", "Check Your Pockets", -689, 1584, "Open the coat check lockbox along the outside wall north of the cantina entrance. Trace the refunds under ticket 41."},
			{"tab", "Last Call", -695, 1575, "Return the roll of forged refunds to Talla beside the bar inside the cantina. Choose how to settle the other tabs.", "bar_cashier"}
		},
		endings = {
			{"patrons", "A Round in Reverse", "You reversed every false charge. The dealer has to pay for the broken seal on the till.", 1400},
			{"tips", "Keep the Change", "You covered the servers' docked wages and cleared your name. The other customers will have to dispute their own tabs.", 1700},
			{"split", "Drinks on the House", "You split the vouchers with Talla. The dealer took the blame and the regulars paid for the drinks.", 2200}
		}
	},
	refund = {
		name = "BilbousaRefund", key = "quest/bilbousa_absolutely_no_refunds",
		title = "Absolutely No Refunds", giver = "clone_customer", accept = "claim",
		description = "Olo Tev survived his visit to Bilbousa's cloning center. His statement says otherwise. Track down the patient whose death was billed to him and find out who needed a death certificate.",
		summary = "You traced Olo's charge to a staged death and settled the invoice. Olo keeps a copy of your decision outside the cloning center.",
		steps = {
			{"archive", "Cause of Death", -629, 1464, "Enter the cloning center and go straight through the foyer to the insurance room. Read Olo's itemized bill at the claims archive."},
			{"slicer", "Another Man's Death", -678, 1418, "A death certificate for a dockhand named Kell was billed to Olo. Question the Cloner Records Slicer by the registry in the alley southwest of the cloning center.", "slicer", "brace"},
			{"ward", "A Dead Man Walks", -629, 1464, "Inside the cloning center turn right off the foyer. Check the discharge station by the ramp for a patient with a brace on his left leg."},
			{"proof", "Proof of Life", -629, 1464, "Kell walked out alive. Take the discharge slip to the insurance claims archive straight across from the cloning center entrance and trace the payment."},
			{"bill", "Final Expenses", -630, 1469, "A hunter bought a death certificate and billed Olo for the procedure. Meet Olo Tev outside the cloning center and decide what to do with the proof.", "clone_customer"}
		},
		endings = {
			{"erase", "A Clerical Error", "You reversed the charge without naming Kell. Olo got his savings back and Kell kept his head start.", 1500},
			{"report", "Alive and Accounted For", "You sent the proof to the Guild. Olo was reimbursed, the hunter lost his fee and Kell's warrant is live again.", 2000},
			{"resell", "Second-Hand Death", "You sold the certificate back to the hunter. Olo was repaid, but another customer's name is on the bill.", 2500}
		}
	}
}

local contacts = {
	hauler = {"berth", 0, "tolls:2"}, clerk = {"berth", 0, "tolls:3"}, hutt = {"berth", 0, "tolls:1"},
	bar_cashier = {"drinks", 390000021}, gunner = {"drinks", 390000021, "cantina:1"},
	dealer = {"drinks", 390000021, "cantina:3"},
	clone_customer = {"refund", 0}, slicer = {"refund", 0, "alley:2"}
}

local function tell(p, text) CreatureObject(p):sendSystemMessage(text) end

local function progress(p, story)
	local state = readScreenPlayData(p, story.name, "stage")
	if not state or state == "" then return 0 end
	for i, step in ipairs(story.steps) do
		if state == step[1] then return i end
	end
	for i, result in ipairs(story.endings) do
		if state == "done_" .. result[1] then return #story.steps + i, result end
	end
end

function BilbousaCityStories:getCase(p, id)
	if not p or not stories[id] then return end
	local _, ending = progress(p, stories[id])
	if ending then return ending[1] end
end

local function sync(p, story, index, notify)
	local key = story.key
	if Journal.done(p, key) then return end
	if not Journal.active(p, key) and not Journal.begin(p, key, notify and index == 1) then return end
	local count = #story.steps
	for i = 1, count + #story.endings do
		local n = i - 1
		if (i < index and i <= count) or (index == i and i > count) then
			if not Journal.taskDone(p, key, n) then Journal.task(p, key, n, "complete", false) end
		elseif i ~= index and (Journal.taskActive(p, key, n) or Journal.taskDone(p, key, n)) then
			Journal.task(p, key, n, "clear", false)
		end
	end
	if index > count then
		Journal.complete(p, key, notify)
	elseif not Journal.taskActive(p, key, index - 1) then
		Journal.task(p, key, index - 1, "active", notify)
	end
end

function BilbousaCityStories:playerLoggedIn(p)
	if not p or not CreatureObject(p):getPlayerObject() then return end
	for _, story in pairs(stories) do
		local index = progress(p, story)
		if index and index > 0 then sync(p, story, index, false) end
	end
end

local function mark(p, story, index)
	local step = story.steps[index]
	local label = story.title .. " - " .. step[2]
	Journal.waypoint(p, story.key, zone, step[3], 0, step[4], label, step[5])
	tell(p, label .. ". " .. step[5])
end

local function advance(p, story, index)
	writeScreenPlayData(p, story.name, "stage", story.steps[index][1])
	sync(p, story, index, true)
	mark(p, story, index)
end

local function settle(p, story, i, ending)
	writeScreenPlayData(p, story.name, "stage", "done_" .. ending[1])
	sync(p, story, #story.steps + i, true)
	Journal.clearWaypoint(p, story.key)
	CreatureObject(p):addBankCredits(ending[4], true)
	tell(p, story.title .. " complete. " .. ending[2] .. ". " .. ending[4] .. " credits deposited.")
	Ring.handoff(p, story)
	Credits.handoff(p, story)
	Hospitality.handoff(p, story)
end

local function near(p, target)
	if not p or not target or not SceneObject(p):isPlayerCreature() then return false end
	local player = CreatureObject(p)
	return player:getPlayerObject() and not player:isDead() and not player:isIncapacitated() and not player:isInCombat()
		and SceneObject(p):getZoneName() == zone and SceneObject(target):getZoneName() == zone
		and SceneObject(p):getParentID() == SceneObject(target):getParentID() and SceneObject(p):getDistanceTo3d(target) <= 6
end

-- Spawn only dedicated contacts and evidence. Street-life speakers keep their roster slots.
local rooms = {[390000021] = 390000018, [390000068] = 390000066, [390000071] = 390000066, [390000171] = 390000155}
local sites = {
	bar_cashier = {npc = true, cell = 390000021, x = -5, h = -0.895, y = -5, facing = 45},
	clone_customer = {npc = true, cell = 0, x = -630, y = 1469, facing = -115},
	four = {label = "Berth Four - landing meter", model = "data_terminal_free_s1", cell = 0, x = -756, y = 1647, facing = 180},
	five = {label = "Berth Five - landing meter", model = "data_terminal_free_s1", cell = 0, x = -776, y = 1647, facing = 180},
	till = {label = "Cantina order till", model = "data_terminal_free_s2", cell = 390000021, x = -7.6, h = -0.895, y = -4.65, facing = 135},
	box = {label = "Cantina coat check lockbox", model = "toolchest_med_s01", cell = 0, x = -689, y = 1584, facing = 0},
	archive = {label = "Insurance claims archive", model = "data_terminal_free_s2", cell = 390000068, x = -7.4, h = -0.05, y = 7.8, facing = 90},
	ward = {label = "Patient discharge station", model = "data_terminal_free_s1", cell = 390000071, x = -15.2, h = -0.05, y = 15.2, facing = 180}
}

local function siteKey(name) return case .. ":site:" .. name end

function BilbousaCityStories:atSite(p, target, name, cell)
	return near(p, target) and SceneObject(target):getParentID() == cell
		and readData(siteKey(name)) == SceneObject(target):getObjectID()
end

function BilbousaCityStories:placeSite(name, site)
	local cell = site.cell
	if cell ~= 0 then
		local room, building = getSceneObject(cell), getSceneObject(rooms[cell])
		if not building or not SceneObject(building):isBuildingObject() or SceneObject(building):getZoneName() ~= zone
			or not room or not SceneObject(room):isCellObject() or SceneObject(room):getParentID() ~= rooms[cell] then return false end
	end
	local id = readData(siteKey(name))
	local obj = id ~= 0 and getSceneObject(id)
	if obj and SceneObject(obj):getZoneName() == zone and SceneObject(obj):getParentID() == cell then return true end
	local x, y, a = site.x, site.y, site.facing
	local h = site.h or getWorldFloor(x, y, zone)
	if not h then return false end
	if site.npc then
		obj = spawnMobile(zone, "bilbousa_" .. name, 0, x, h, y, a, cell)
	else
		local path = site.path or ("object/tangible/furniture/all/frn_all_" .. site.model .. ".iff")
		obj = spawnSceneObject(zone, path, x, h, y, cell, math.rad(a))
	end
	if not obj then return false end
	if SceneObject(obj):getZoneName() ~= zone or SceneObject(obj):getParentID() ~= cell then
		SceneObject(obj):destroyObjectFromWorld()
		return false
	end
	if site.npc then
		AiAgent(obj):addObjectFlag(AI_STATIC)
	else
		SceneObject(obj):setCustomObjectName(site.label)
		SceneObject(obj):setObjectMenuComponent("BilbousaStoriesMenu")
	end
	writeData(siteKey(name), SceneObject(obj):getObjectID())
	return true
end

function BilbousaCityStories:start()
	if not isZoneEnabled(zone) then return end
	local missing = false
	for name, site in pairs(sites) do
		if not self:placeSite(name, site) then missing = true end
	end
	if missing then createEvent(60000, case, "start", nil, "") end
end

local function meeting(p, npc, action)
	if not near(p, npc) or not SceneObject(npc):isAiAgent() or CreatureObject(npc):isDead() or CreatureObject(npc):isInCombat() then return end
	local role = AiAgent(npc):getCreatureTemplateName():match("^bilbousa_(.+)$")
	local contact = contacts[role]
	if not contact or SceneObject(npc):getParentID() ~= contact[2] then return end
	local slot = contact[3] and "BilbousaStreetLife:" .. contact[3] or siteKey(role)
	if readData(slot) ~= SceneObject(npc):getObjectID() then return end
	local id = Credits.subject(role, action, contact[1])
	local story = stories[id]
	local index, ending = progress(p, story)
	if not index then return end
	local step = story.steps[index]
	if step and step[6] == role then return step[1], story, index end
	if role == story.giver then
		if ending then
			local page = "after"
			if id == "droid" then page = Ring.followup(p) end
			if id == "smell" then page = Credits.followup(p) end
			if id == "quiet" then page = Hospitality.followup(p) end
			return page, story, index, ending
		end
		return index == 0 and id or "working", story, index
	end
	return "idle_" .. role, story, index
end

BilbousaStoryHandler = conv_handler:new {}

-- Only intercept a shared speaker while their evidence is needed. Every such
-- screen also links directly back into the original conversation.
function BilbousaStoryHandler:topic(p, npc)
	local page = meeting(p, npc)
	if page == "clerk" or page == "booth" or page == "slicer" then return "bs_" .. page end
end

function BilbousaStoryHandler:getInitialScreen(p, npc, template)
	local banquet = BilbousaBanquet and BilbousaBanquet:opening(p, npc)
	if banquet then return LuaConversationTemplate(template):getScreen("bs_vq_" .. banquet) end
	local page = meeting(p, npc)
	return LuaConversationTemplate(template):getScreen("bs_" .. (page or "away"))
end

local function personal(screen, text)
	local copy = LuaConversationScreen(screen):cloneScreen()
	LuaConversationScreen(copy):setCustomDialogText(text)
	return copy
end

function BilbousaStoryHandler:runScreenHandlers(template, p, npc, selected, screen)
	if not screen then return screen end
	local function show(id) return LuaConversationTemplate(template):getScreen("bs_" .. id) end
	local action = LuaConversationScreen(screen):getScreenID():match("^bs_(.+)$")
	if action and action:sub(1, 3) == "vq_" and action ~= "vq_old" then
		if not BilbousaBanquet then return show("away") end
		return BilbousaBanquet:talk(template, p, npc, action:sub(4))
	end
	local page, story, index, ending = meeting(p, npc, action)
	if not page or not action then return show("away") end
	if action == "vq_old" then action, screen = page, show(page) end
	if action == "job" then
		if story ~= stories.crates and story ~= stories.assembly and story ~= stories.gunners then return show("away") end
		action, screen = page, show(page)
	end
	local step = story.steps[index]
	if action == page then
		local reply = Ring.dialogue(p, page) or Credits.dialogue(p, page) or Hospitality.dialogue(p, page)
		if reply then return personal(screen, reply) end
		if page == "working" then return personal(screen, step[5]) end
		if page == "after" then return personal(screen, ending[3]) end
		if page == "booth" and BilbousaTinFinch then
			local _, witness = BilbousaTinFinch:getCase(p)
			if witness == "named" then return personal(screen, "You put my name in the Guild book. How does it feel seeing yours on a bill you didn't sign? Here. Take this coaster and get away from my table.") end
			if witness == "sealed" then return personal(screen, "You kept my name out of the Guild book. I'll do the same for your tab. See this coaster? The dealer uses it to copy signatures.") end
		elseif page == "slicer" and BilbousaBlackList and BilbousaBlackList:getCase(p) then
			return personal(screen, "After Sorn's little business you know better than to trust a death notice. Kell's got a new name and the same old limp. Want to know which leg?")
		end
		return screen
	end
	if action == "later" then return screen end
	if page == "match" and Ring.resolve(p, action) then return screen end
	if ending and (story == stories.smell or story == stories.quiet) then
		local review = story == stories.smell and Credits.review or Hospitality.review
		local handled, text = review(p, page, action)
		if not handled then return show("away") end
		return text and personal(screen, text) or screen
	end
	local atSettlement = index == #story.steps and page == step[1]
	if page == "working" or atSettlement then
		if action == "confirm" then return screen end
		if action == "withdraw" then
			clearScreenPlayData(p, story.name)
			Journal.abort(p, story.key, true)
			Journal.clearWaypoint(p, story.key)
			return screen
		end
		if action == "directions" then
			sync(p, story, index, false)
			mark(p, story, index)
			return screen
		end
	end
	if atSettlement then
		for i, result in ipairs(story.endings) do
			if action == result[1] then
				settle(p, story, i, result)
				return screen
			end
		end
	elseif (index == 0 and stories[page] == story and action == story.accept)
		or (step and page == step[1] and step[7] == action) then
		advance(p, story, index + 1)
		return screen
	elseif page == "hearing" and (action == "weight" or action == "duration") then
		return screen
	end
	return show("away")
end

-- A wrong selection leaves the evidence available. The claims archive is
-- reused for the final audit with a separate action and different radial ID.
local evidence = {
	four = {"berth", {
		{20, "Read the touchdown strip", true, "BERTH FOUR / First contact 10:04. Departure requested 16:04. A note scrawled on the strip says 'Bill the long wing separately.'"}
	}},
	five = {"berth", {
		{21, "Print the shadow charge", true, "BERTH FIVE / Occupant SHADOW. Billing began 09:52. No hull, no landing gear, no heat signature. The meter prints a receipt twelve minutes older than the landing."}
	}},
	till = {"drinks", {
		{22, "Order a Ruby Bliel", false, "The bartender reaches for a clean glass. You cancel before he pours. Try something he can't possibly serve."},
		{23, "Order fresh blue milk", true, "ORDER FILLED. A moment later, REFUND PAID TO TICKET 41. The bartender holds up an empty carton. The till spits out a duplicate."}
	}},
	box = {"drinks", {
		{24, "Check ticket 14", false, "One damp cape and a very angry note about tip money. Check the number on the duplicate."},
		{25, "Check ticket 41", true, "The dealer's coat holds a roll of vouchers. Every order bears your signature. Every refund bears his thumbprint. The servers' wages covered the missing credits."}
	}},
	archive = {"refund", {
		{26, "Request Olo Tev's itemized statement", true, "OLO TEV / Ear examination, paid. Fatal industrial accident, overdue. A carbon copy beneath the charge gives the deceased's name as Kell. The return address is a slicer's stall."}
	}},
	ward = {"refund", {
		{27, "Trace a right leg brace", false, "A right boot full of swamp water. The patient hopped home on his good left foot. Try the other leg."},
		{28, "Trace a left leg brace", true, "Kell signed out on his original wrist tag. His left brace jammed in the door six minutes after the certified time of death. No clone tank was used."}
	}},
	proof = {"refund", site = "archive", {
		{29, "Match Kell's discharge to the payment", true, "A hunter bought a signed death notice to collect a bounty without bringing Kell in. Olo's examination left his billing account open. The hunter sent him the cost of the fake procedure."}
	}}
}

Ring.install(stories, contacts, sites, evidence)
Credits.install(stories, contacts, sites, evidence)
Hospitality.install(stories, contacts, sites, evidence, rooms)

-- The cantina till and hotel register each support concurrent cases. Build all
-- actions, then resolve a selection against the current stages, not a cached menu.
local function menuOptions(item, p)
	if not near(p, item) then return {} end
	local options = {}
	local parent, id = SceneObject(item):getParentID(), SceneObject(item):getObjectID()
	for name, record in pairs(evidence) do
		local site = record.site or name
		if parent == sites[site].cell and readData(siteKey(site)) == id then
			local story = stories[record[1]]
			local index = progress(p, story)
			if story.steps[index] and story.steps[index][1] == name then
				for _, option in ipairs(record[2]) do
					if not option[5] or BilbousaCityStories:getCase(p, option[5]) then
						table.insert(options, {action=option, story=story, index=index})
					end
				end
			end
		end
	end
	table.sort(options, function(a, b) return a.action[1] < b.action[1] end)
	return options
end

BilbousaStoriesMenu = {}

function BilbousaStoriesMenu:fillObjectMenuResponse(item, menu, p)
	if BilbousaBanquet then BilbousaBanquet:fillMenu(item, menu, p) end
	for _, entry in ipairs(menuOptions(item, p)) do
		LuaObjectMenuResponse(menu):addRadialMenuItem(entry.action[1], 3, entry.action[2])
	end
end

function BilbousaStoriesMenu:handleObjectMenuSelect(item, p, selection)
	if BilbousaBanquet and BilbousaBanquet:select(item, p, selection) then return 0 end
	for _, entry in ipairs(menuOptions(item, p)) do
		local option = entry.action
		if selection == option[1] then
			tell(p, option[4])
			if option[3] then advance(p, entry.story, entry.index + 1) end
			break
		end
	end
	return 0
end
