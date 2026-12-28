-- The annual blind tasting. Any case can be played first. All delivery,
-- access and cooking state belongs to the player, including the suite key.
local Hospitality = {}
local stories = {
	service = {
		name = "BilbousaRoomService", key = "quest/bilbousa_room_service",
		title = "Room Service", giver = "steward", accept = "carry",
		description = "Ossu has a hot supper for an empty room. Take the covered tray through the Bilbousa hotel and find out who keeps ordering for a guest the desk swears does not exist.",
		summary = "You delivered supper to Sava, the hotel's former cook. Her tray rings twice. Compare the sound with the Crescent Suite and the palace tasting at Teni's reception desk.",
		steps = {
			{"cloche", "Supper for Nobody", -865, 1682, "Find Ossu's covered supper basket at the west end of the hotel cafe counter. The order calls for one bowl, no salt and a wooden spoon."},
			{"guestbook", "No Such Guest", -865, 1682, "Take the tray back through the lantern atrium to reception. Use the hotel register to look up the delivery by room charge."},
			{"hatch", "A Private Delivery", -865, 1682, "From reception, go right at the atrium into the garden lounge. Find the Garden Suite off the lounge. Use its service hatch and repeat the two knocks on the ticket."},
			{"supper", "The Woman Who Wasn't There", -865, 1682, "Speak to Sava inside the Garden Suite. Ask why the hotel struck her name from the register.", "old_cook", "wooden"},
			{"returntray", "Compliments of the Chef", -865, 1682, "Return to Ossu's covered supper basket in the hotel cafe across the atrium. Send the empty tray through the service line and listen to its signal."},
			{"gratuity", "Who Ordered the Soup?", -865, 1682, "Speak to Ossu in the hotel cafe. Decide what to write on the delivery slip for Sava's double chime.", "steward"}
		},
		endings = {
			{"discreet", "House Guest", "You signed for the tray yourself. Sava can tell the staff her story without a collector turning up at her door.", 1700, "Sava will testify."},
			{"staffmeal", "Staff Supper", "You booked the tray as a staff meal. The night shift covered the bill and kept a copy of the ticket.", 1950, "The staff kept a ticket."},
			{"tipoff", "A Name for a Tip", "You sold Sava's room number to the palace steward. She moved her recipe book before his men arrived.", 2300, "The palace knows her room."}
		}
	},
	quiet = {
		name = "BilbousaDoNotDisturb", key = "quest/bilbousa_do_not_disturb",
		title = "Do Not Disturb", giver = "concierge", accept = "passkey",
		description = "The Crescent Suite has been locked and paid up for twenty years. Now the tenant wants a fresh pillow. Teni would like you to find out who, if anyone, has been sleeping there.",
		summary = "The Crescent Suite listens to the hotel's service line. Bring the guest's signal and the palace tasting results to Teni at hotel reception to settle the kitchen wager.",
		steps = {
			{"tenancy", "Paid in Full", -865, 1682, "Use the hotel register beside Teni in reception. Read the original lease on the Crescent Suite and check the service exception."},
			{"nightlock", "Housekeeping", -865, 1682, "Go right from the lantern atrium into the garden lounge, then into the suite gallery at the back. Use the Crescent service lock. The tenant permits a pillow exchange."},
			{"linen", "A Lumpy Pillow", -865, 1682, "Enter the Crescent Suite through the door by the service lock with your key. Check the linen chest at the foot of the bed for the old pillow."},
			{"wire", "The Sleepless Tenant", -865, 1682, "Use the listening station in the Crescent Suite. Trace the wire from the pillow and play the channel marked SERVICE."},
			{"tracebell", "Return Address", -865, 1682, "Go back to the Crescent service lock in the gallery. Trace the outgoing audio from the service line before the pillow exchange ends."},
			{"vacancy", "Check Out at Noon", -865, 1682, "Return to Teni at hotel reception. Someone has been sending tray signals to the palace for twenty years. Decide who gets the recordings.", "concierge"}
		},
		endings = {
			{"preserve", "Under Seal", "You sealed the original recordings for a public hearing. The sound of a spoon striking a lid opens every annual file.", 1800, "We have the originals."},
			{"bootleg", "The Night Shift", "You let the porters sell copies to the bettors. By noon half the city was humming the service chime.", 2100, "The bookies have copies."},
			{"hush", "Quiet Enjoyment", "You took the tenant's money to wipe the archive. Teni kept the address of the live feed.", 2450, "Only the live feed remains."}
		}
	},
	appetite = {
		name = "BilbousaHuttsAppetite", key = "quest/bilbousa_a_hutts_appetite",
		title = "A Hutt's Appetite", giver = "palace_chef", accept = "forage",
		description = "Vurgo the Hutt has ordered a copy of Sava's swamp stew for a blind tasting. Help Chef Tesk gather the ingredients for the challenger and put the Hutt's celebrated palate to the test.",
		summary = "You made a second bowl of Sava's stew and found a receiver in Vurgo's tasting stand. Compare it with the hotel tray and the Crescent Suite at Teni's reception desk.",
		steps = {
			{"bulbs", "A Little Bite", -1020, 1620, "Search the reed gatherer's basket west of Bilbousa. Tesk wants the peppery purple bulbs. The white ones turn sweet in the pot."},
			{"eeltrap", "Something That Writhes", -1092, 1650, "Find the eel trap northwest of the reeds. Take the smoked eel from the upper compartment and leave the live bait alone."},
			{"mirecap", "The Last Pinch", -1122, 1752, "Head north past the ford to the mushroom picker's basket. Pick a silver mirecap with a curled rim. The rim must stay crisp until serving."},
			{"simmer", "Two Bowls Alike", -767, 1410, "At the palace go south, then east up the stairs. Take the southeast door of the petition office, then the west exit from the visitors' gallery. Continue west to Tesk's steam kitchen. Simmer eel and reeds in his cooker. Add the cap last."},
			{"tasting", "A Very Fine Palate", -767, 1410, "Test Vurgo's tasting stand in the palace steam kitchen with two portions from the same pot. Watch the brass earpiece while you switch them."},
			{"seconds", "The Challenger's Bowl", -767, 1410, "Return to Chef Tesk in the palace steam kitchen. Decide who can watch tonight's tasting and check Vurgo's earpiece.", "palace_chef"}
		},
		endings = {
			{"openpot", "A Seat at the Table", "You invited the kitchen hands to watch the tasting. They will swear that the bowls came from one pot.", 1850, "The cooks saw both bowls."},
			{"samplepot", "Takeaway", "You gave the testers a sealed sample. Tesk sold the rest of the pot to cover the kitchen's wagers.", 2150, "We have a sealed sample."},
			{"privatepot", "Private Dining", "You sold the steward an exclusive seat. Tesk slipped you a cast of the earpiece before the doors closed.", 2500, "The steward sits alone."}
		}
	}
}

local contacts = {
	steward = {"service", 390000079}, old_cook = {"service", 390000084},
	concierge = {"quiet", 390000076}, palace_chef = {"appetite", 390000167}
}

local basket = "object/tangible/furniture/decorative/basket_closed.iff"
local sites = {
	steward = {npc=true, cell=390000079, x=16, h=1.3, y=8, facing=150},
	cloche = {label="Ossu's covered supper basket", path=basket, cell=390000079, x=15, h=1.6, y=14.4, facing=270},
	old_cook = {npc=true, cell=390000084, x=-23, h=1.6, y=15, facing=110},
	hatch = {label="Garden Suite - service hatch", model="data_terminal_free_s2", cell=390000084, x=-16.8, h=1.6, y=14.4, facing=270},
	concierge = {npc=true, cell=390000076, x=2, h=1, y=17, facing=-130},
	tenancy = {label="Bilbousa hotel register", model="data_terminal_free_s1", cell=390000076, x=4.4, h=1, y=15.2, facing=315},
	nightlock = {label="Crescent Suite - service lock", model="data_terminal_free_s2", cell=390000081, x=-10.7, h=1.6, y=-9, facing=270},
	linen = {label="Crescent Suite - linen chest", model="toolchest_med_s01", cell=390000083, x=-2, h=1.6, y=-10.25, facing=0},
	wire = {label="Crescent Suite - listening station", model="data_terminal_free_s1", cell=390000083, x=-8, h=1.6, y=-10.4, facing=90},
	palace_chef = {npc=true, cell=390000167, x=-47.5, h=3, y=61, facing=325},
	bulbs = {label="Reed gatherer's basket", path=basket, cell=0, x=-1020, y=1620, facing=120},
	eeltrap = {label="Swamp fisher's eel trap", path="object/tangible/item/quest/force_sensitive/fs_reflex_supply_crate.iff", cell=0, x=-1092, y=1650, facing=120},
	mirecap = {label="Mushroom picker's basket", path=basket, cell=0, x=-1122, y=1752, facing=160},
	simmer = {label="Tesk's steam cooker", model="technical_console_s01", cell=390000167, x=-53, h=3, y=67, facing=0},
	tasting = {label="Vurgo's tasting stand", model="data_terminal_free_s2", cell=390000167, x=-44, h=3, y=67, facing=0}
}

local evidence = {
	cloche = {"service", {
		{70, "Take the salted bowl with a silver spoon", false, "A note reads 'For His Excellency'. There is enough salt in this bowl to preserve him."},
		{71, "Lift the unsalted bowl and wooden spoon", true, "Under the lid is a ticket for the Garden Suite. The line for the guest's name has been punched clean out."},
		{72, "Recognize Tesk's mirecap garnish", true, "The unsalted bowl has the same curled silver garnish as Tesk's stew. You take the wooden spoon and an unsigned Garden Suite ticket.", "appetite"}
	}},
	guestbook = {"service", site="tenancy", {
		{73, "Look up the Garden Suite delivery", true, "GARDEN SUITE. Occupancy zero. A handwritten instruction on the back of the ticket says 'Two knocks for the woman who was never here'."}
	}},
	hatch = {"service", {
		{74, "Ring once for an ordinary delivery", false, "A mechanical voice politely denies the existence of the Garden Suite. The ticket has two marks."},
		{75, "Knock twice and pass the tray through", true, "A wooden spoon scrapes the bottom of the bowl. A woman calls out, 'Tell Ossu the reeds are perfect. Come in before it gets cold.'"}
	}},
	returntray = {"service", site="cloche", {
		{76, "Run the empty tray through the service line", true, "Two chimes. The line automatically plays the two knocks on every tray from Sava's suite. A tiny lamp marked RELAY blinks twice."},
		{77, "Listen for the Crescent relay", true, "Two knocks echo back from the Crescent relay. The pass repeats the Garden Suite signal even when the tray is empty.", "quiet"}
	}},
	tenancy = {"quiet", {
		{78, "Check the Crescent Suite's original lease", true, "Twenty years of rent from Vurgo's household. DO NOT DISTURB. One exception in the small print permits entry to exchange a pillow."}
	}},
	nightlock = {"quiet", {
		{79, "Use the manager's master override", false, "The tenant paid extra to keep management out. The lock offers a list of housekeeping services."},
		{80, "Request a pillow exchange", true, "The service key clicks into place. The only item on the inventory is a pillow weighing eleven kilos."}
	}},
	linen = {"quiet", {
		{81, "Unzip the eleven-kilo pillow", true, "The pillow is stuffed with a microphone, a spool of copper wire and a month's supply of earplugs. The wire leads to the listening station."}
	}},
	wire = {"quiet", {
		{82, "Play the bedroom channel", false, "Twenty years of staff trying the manager's override. Try the service channel."},
		{83, "Play the service channel", true, "One chime. Then two. A voice says 'Second bowl, Your Excellency.' The recording repeats on the same date every year."},
		{84, "Isolate Sava's two knocks", true, "The receiver flags every double chime from the Garden Suite. Every year, a voice tells His Excellency which bowl rang twice.", "service"}
	}},
	tracebell = {"quiet", site="nightlock", {
		{85, "Trace the outgoing feed and return the key", true, "Destination VURGO, PALACE TASTING STAND. The suite transmits the tray chimes live. The service lock takes your key and asks you to rate the pillow."},
		{86, "Match the feed to the brass earpiece", true, "The brass earpiece and the Crescent share a channel. Every service chime goes straight into Vurgo's ear. The lock takes back the key.", "appetite"}
	}},
	bulbs = {"appetite", {
		{87, "Pick the white bulbs", false, "A sweet syrup leaks out. A tiny insect lands in it and refuses to leave. Tesk needs a peppery bulb."},
		{88, "Gather the purple reed bulbs", true, "Your eyes start to water before you finish wrapping the bulbs. These will cut the richness of a smoked eel."}
	}},
	eeltrap = {"appetite", {
		{89, "Open the live bait compartment", false, "Something inside tries to gather you. You shut the lid. The smoked eel is in the upper compartment."},
		{90, "Take a smoked eel from the upper rack", true, "A fat eel wrapped in wet leaves. Tesk has scratched the outline of a curled mushroom on the lid."}
	}},
	mirecap = {"appetite", {
		{91, "Pack a curled silver mirecap separately", true, "The rim is thin enough to see through. You wrap it in dry paper to keep it crisp for the last moment."},
		{92, "Match the garnish from Sava's covered tray", true, "The curled silver rim fits the mark on Sava's wooden spoon. You keep the cap dry for the trip to the palace.", "service"}
	}},
	simmer = {"appetite", {
		{93, "Simmer all three ingredients together", false, "The cooker flashes a picture of a soggy mushroom. Tesk catches your wrist before the cap goes in."},
		{94, "Simmer eel and reeds, finish with the cap", true, "Tesk fills two bowls from your pot for a rehearsal. One rides on a cafe tray, the other on a spare from the Garden Suite."}
	}},
	tasting = {"appetite", {
		{95, "Switch the bowls and watch the earpiece", true, "The receiver lights up for the Garden tray. You switch the bowls. The light stays with the tray. Vurgo could pick his favorite with his mouth shut."},
		{96, "Tune the stand to the Crescent relay", true, "Two chimes in the earpiece for the Garden tray, even after you switch the bowls. The Crescent is feeding the Hutt his answer.", "quiet"}
	}}
}

function Hospitality.install(allStories, allContacts, allSites, allEvidence, rooms)
	for id, story in pairs(stories) do allStories[id] = story end
	for role, contact in pairs(contacts) do allContacts[role] = contact end
	for name, site in pairs(sites) do allSites[name] = site end
	for name, entry in pairs(evidence) do allEvidence[name] = entry end
	for _, cell in ipairs({390000076, 390000079, 390000081, 390000083, 390000084}) do
		rooms[cell] = 390000074
	end
	rooms[390000167] = 390000155
end

local function outcome(p, id)
	local key = BilbousaCityStories:getCase(p, id)
	for _, result in ipairs(stories[id].endings) do
		if result[1] == key then return result end
	end
end

local function missing(p)
	if not outcome(p, "service") then return "Ask Ossu in the hotel cafe, left off the atrium (-865, 1682), about a delivery." end
	if not outcome(p, "quiet") then return "Ask Teni at hotel reception (-865, 1682) about the Crescent Suite." end
	if not outcome(p, "appetite") then
		return "Find Chef Tesk in the palace (-767, 1410). Head south, then east up the stairs. Take the southeast door of the petition office. Go west from the visitors' gallery through the household junction to the steam kitchen."
	end
end

function Hospitality.handoff(p, story)
	if story ~= stories.service and story ~= stories.quiet and story ~= stories.appetite then return end
	CreatureObject(p):sendSystemMessage(missing(p) or "You know how Vurgo picks his bowl. See Teni at hotel reception (-865, 1682) before the annual tasting.")
end

local file = stories.quiet.name
local function verdict(p) return readScreenPlayData(p, file, "tasting") end

function Hospitality.followup(p)
	if missing(p) then return "stillopen" end
	if verdict(p) == "swaptrays" or verdict(p) == "sellsecret" then return "lastcourse" end
	if readScreenPlayData(p, file, "signal") == "double" then return "banquet" end
	return "palate"
end

local function share(p)
	local amount = 1400
	for id, choice in pairs({service="discreet", quiet="preserve", appetite="openpot"}) do
		if BilbousaCityStories:getCase(p, id) == choice then amount = amount + 300 end
	end
	return amount
end

local function terms(p)
	return "He follows the tray! " .. outcome(p, "service")[5] .. " " .. outcome(p, "quiet")[5] .. " " .. outcome(p, "appetite")[5]
		.. " Switch trays and the staff can pay you " .. share(p) .. " credits from the winnings. Vurgo offers 2,000 for silence."
end

function Hospitality.dialogue(p, page)
	if page == "stillopen" then return outcome(p, "quiet")[3] .. " " .. missing(p) end
	if page == "banquet" then return terms(p) end
	if page == "lastcourse" then
		if verdict(p) == "swaptrays" then return "Sava owns the kitchen again. Vurgo demanded a rematch. She sent him a menu with the prices on it." end
		return "Vurgo won another year. He's given the earpiece a title and a seat at the table. Sava took her wooden spoon and left."
	end
	if page == "service" and outcome(p, "appetite") then
		return "You made Tesk's copy. Want to meet the woman who taught him? Take the unsalted bowl with the wooden spoon. Ask the register where it goes, and don't take 'vacant' for an answer."
	elseif page == "quiet" and outcome(p, "service") then
		return "You heard the extra chime on Sava's tray? It came from the Crescent Suite. Twenty years locked up, rent always paid, and just now somebody in there asked for a fresh pillow."
	elseif page == "appetite" and outcome(p, "quiet") then
		return "So that's where the earpiece gets its signal. Help me copy Sava's stew. We'll run two servings from the same pot through Vurgo's stand before the blind tasting."
	end
end

-- Only the registered concierge can offer the wager, after all three
-- settlements. Save the deduction separately so the player can walk away.
function Hospitality.review(p, page, action)
	if page == "palate" then
		if action == "pepper" or action == "steam" then return true end
		if action == "banquet" then
			writeScreenPlayData(p, file, "signal", "double")
			return true, terms(p)
		end
	elseif page == "banquet" and (action == "swaptrays" or action == "sellsecret") then
		local amount = action == "swaptrays" and share(p) or 2000
		writeScreenPlayData(p, file, "tasting", action)
		CreatureObject(p):addBankCredits(amount, true)
		CreatureObject(p):sendSystemMessage("The blind tasting is over. " .. amount .. " additional credits deposited.")
		return true
	end
	return false
end

return Hospitality
