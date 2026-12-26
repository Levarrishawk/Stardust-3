-- Three independently playable accounts of the same counterfeit shipment.
-- Each keeps its own task mask, waypoint and one-time handoff.
local Credits = {}
local stories = {
	pocket = {
		name = "BilbousaPocket", key = "quest/bilbousa_a_hole_in_his_pocket",
		title = "A Hole in His Pocket", giver = "pay_runner", accept = "trail",
		description = "Drenn Pavo left the bank with the bazaar's change fund. He arrived with a hole in his pocket and no purse. Follow the loose credits before the stallholders make him cover the loss.",
		summary = "You recovered Drenn's purse and found a paid loss slip in the lining. Compare it with the press order and Skye's receipt at Mava Noll's stall in the bazaar.",
		steps = {
			{"bench", "Loose Change", -816, 1537, "Check the bench south of Drenn on the road from the bank. His purse was sewn with red thread. The withdrawal stamp reads 09:00."},
			{"fruit", "The Rolling Credit", -803, 1519, "Follow the loose chips southeast to the fruit basket. Check for a strand of red thread caught under a chip."},
			{"seam", "A Trail of Red", -792, 1498, "Search the bazaar repair box southeast of the fruit basket. The last chip was stamped K-18 and smelled of bitter oranges."},
			{"fingers", "Light Fingers", -797, 1459, "A vendor saw the Bazaar Pickpocket pull the red cord. Confront him beside the Gran Lookout at the south end of the market.", "thief", "locker"},
			{"lining", "Inside Job", -787, 1467, "Open the lost property chest just northeast of the pickpocket. Examine the inside of the purse before handing it back."},
			{"purse", "An Hour Early", -819, 1552, "The loss slip was paid at 08:00. Drenn did not leave the bank until 09:00. Return to him west of the bank and decide who takes the blame.", "pay_runner"}
		},
		endings = {
			{"clear", "A Clean Pair of Hands", "You cleared Drenn with the withdrawal stamp and returned the pouch as evidence. He agreed to testify.", 1700, "Drenn will testify."},
			{"amnesty", "Finders' Amnesty", "The thief returned the last chips in exchange for anonymity. Drenn kept his job and you kept the loss slip.", 1900, "The thief stays anonymous."},
			{"frame", "A Convenient Pocket", "You pinned the whole loss on the pickpocket and took the insurer's reward. The time on your copy still proves the claim was false.", 2300, "Only the slip can speak for the thief."}
		}
	},
	smell = {
		name = "BilbousaSmell", key = "quest/bilbousa_the_smell_of_money",
		title = "The Smell of Money", giver = "changer", accept = "sample",
		description = "Mava Noll can tell a bad credit by its smell. Trace a run of bitter-orange chips from her exchange stall to the press supplying the bazaar.",
		summary = "You traced the K-18 chips to a press paid for by South Quay Mutual. Bring Drenn's loss slip and Skye's receipt to Mava Noll to compare all three records.",
		steps = {
			{"assay", "Two of a Kind", -817, 1488, "Use the chip reader west of Mava's stall. Check the serials on two bitter-orange credits taken from different tills."},
			{"nose", "Three Eyes and a Nose", -799, 1460, "Both chips carry K-18. Ask the Gran Lookout beside the Bazaar Pickpocket who moves the orange-scented stock.", "lookout", "rind"},
			{"syrup", "The Sour Batch", -725, 1475, "Find the cordial shipment on the east side of the bazaar. The lookout says the crooked supplier always sends a dry basket."},
			{"press", "No Pulp", -711, 1492, "Inspect the concealed press northeast of the dry basket. Find the customer who ordered an entire run of K-18 credits."},
			{"mint", "The Exchange Rate", -801, 1494, "South Quay Mutual paid for the press through Desk Six. Bring the order back to Mava Noll and decide who gets the counterfeit stock.", "changer"}
		},
		endings = {
			{"recall", "Bad Money Out", "You published the K-18 warning. The stallholders surrendered the bad chips and offered Mava their till records.", 1600, "The stallholders brought their books."},
			{"reserve", "Make Good", "Mava used the press operator's reserve to reimburse the smallest stalls. You kept a copy of the order.", 2000, "The little stalls have been repaid."},
			{"fence", "Wholesale", "You sold the stock to a fence and kept the order. Mava is changing the locks before the next market day.", 2400, "The fence still has the stock."}
		}
	},
	gunners = {
		name = "BilbousaGunnersTab", key = "quest/bilbousa_the_gunners_tab",
		title = "The Gunner's Tab", giver = "gunner", accept = "rounds",
		description = "Skye bought six Ruby Bliels. The cantina wants payment for eighteen and is holding her gun as security. Follow the returned payment and find out who is collecting the extra twelve.",
		summary = "Skye got her gun back. Her receipt names the insurer that collected on the same drinks. Compare the receipt, Drenn's loss slip and the press order with Mava Noll in the bazaar.",
		steps = {
			{"roundslip", "Six for the Booth", -695, 1575, "Use the order till by Talla at the cantina bar. Read Skye's own Ruby Bliel charges, including the returned payment."},
			{"rack", "Return to Sender", -712, 1544, "Follow the rejected K-18 payment to the bottle return rack southwest of the cantina entrance. Check the collection ticket."},
			{"cellarman", "The Last Delivery", -717, 1526, "Question Bilo, the cantina cellarman south of the return rack. Ask how many bottles his runner took back.", "cellarman", "caps"},
			{"empties", "Count the Caps", -722, 1504, "Open the returns chest south of Bilo. Match Skye's six blue caps to the original bill. Ignore the red caps from the private room."},
			{"reprice", "Paid Twice", -695, 1575, "Return to the order till by Talla inside the cantina. Dispute the twelve-credit penalty with the six blue caps and the insurance receipt."},
			{"barbill", "Settle Up", -695, 1575, "Desk Six collected on six drinks and tried to bill Skye for eighteen. Return to Skye in the booth with Vaak and choose who covers the original round.", "gunner"}
		},
		endings = {
			{"honest", "The Gunner Pays", "Skye covered the six drinks out of her share. The servers got their tips and she signed the receipt as a witness.", 1800, "Skye signed her name."},
			{"captain", "Captain's Orders", "You put the six drinks on Taro's crew account. Skye walked out of debt with her gun and a copy of the receipt.", 2000, "Taro's ledger shows the round."},
			{"dock", "Short Tips", "You let the collector dock the servers' tips for the six drinks. You and Skye split his commission.", 2400, "The servers lost their tips."}
		}
	}
}

local contacts = {
	pay_runner = {"pocket", 0}, thief = {"pocket", 0, "bazaar:1"},
	changer = {"smell", 0}, lookout = {"smell", 0, "bazaar:2"},
	cellarman = {"gunners", 0}
}

local basket = "object/tangible/furniture/decorative/basket_closed.iff"
local sites = {
	pay_runner = {npc=true, cell=0, x=-819, y=1552, facing=115},
	bench = {label="Bank approach - bench with a loose credit", path="object/tangible/furniture/all/frn_bench_generic.iff", cell=0, x=-816, y=1537, facing=85},
	fruit = {label="Fruit seller's windfall basket", path=basket, cell=0, x=-803, y=1519, facing=40},
	seam = {label="Bazaar - repair box", model="toolchest_med_s01", cell=0, x=-792, y=1498, facing=5},
	lining = {label="Bazaar - lost property chest", model="toolchest_med_s01", cell=0, x=-787, y=1467, facing=240},
	changer = {npc=true, cell=0, x=-801, y=1494, facing=145},
	assay = {label="Mava's chip reader", model="data_terminal_free_s1", cell=0, x=-817, y=1488, facing=80},
	syrup = {label="Bitter-orange cordial shipment", path=basket, cell=0, x=-725, y=1475, facing=250},
	press = {label="Cordial works - packing press", model="technical_console_s02", cell=0, x=-711, y=1492, facing=220},
	rack = {label="Cantina - bottle return rack", model="toolchest_lg_s01", cell=0, x=-712, y=1544, facing=40},
	cellarman = {npc=true, cell=0, x=-717, y=1526, facing=15},
	empties = {label="Cellarman's returns chest", model="toolchest_med_s01", cell=0, x=-722, y=1504, facing=15}
}

local evidence = {
	bench = {"pocket", {
		{51, "Check the seam between the boards", true, "One credit. A strand of red thread winds around the edge. A fruit seller points southeast. She heard another one hit her basket."}
	}},
	fruit = {"pocket", {
		{52, "Pick up the bright silver chip", false, "The fruit seller coughs. That's her change. Look for a red strand."},
		{53, "Follow the red thread under the fruit", true, "A sticky chip marked K-18. The seller says a man with the same red thread on his sleeve stopped at the repair box."},
		{54, "Match the smell to Mava's bad credits", true, "A K-18 chip smells of bitter orange even under a pile of fresh meilooruns. A thread trails toward the repair box.", "smell"}
	}},
	seam = {"pocket", {
		{55, "Compare the chip with the mender's tray", true, "The mender has three more K-18 chips and the cut end of a purse cord. He saw the Bazaar Pickpocket tug it loose."}
	}},
	lining = {"pocket", {
		{56, "Turn the purse inside out", true, "A stiff corner of a loss slip split the lining. South Quay Mutual, Desk Six. PAID 08:00. Drenn did not even collect the purse until 09:00."}
	}},
	assay = {"smell", {
		{57, "Compare their face values", false, "Both are worth one credit. Two chips can be worth the same. Check what should be unique."},
		{58, "Compare the two serial numbers", true, "K-18 and K-18. Same crooked eight, same bitter smell. The Gran Lookout signed for both deliveries."},
		{59, "Check against the chip from Drenn's purse", true, "Three copies of K-18 from three different hands. The delivery slips name the Gran Lookout.", "pocket"}
	}},
	syrup = {"smell", {
		{60, "Follow the leaking cordial bottles", false, "Real cordial, sticky and sweet. Find the basket that came in dry."},
		{61, "Lift the dry basket's false bottom", true, "A stack of blank chips wrapped in bitter-orange labels. The labels come from the packing press to the northeast."}
	}},
	press = {"smell", {
		{62, "Read the press operator's last order", true, "The press spits out a sample with a crooked eight. ONE SERIAL ONLY. K-18. Invoice paid by South Quay Mutual, Desk Six. A signed copy sticks to your sleeve."},
		{63, "Match the buyer to Skye's insurance receipt", true, "Desk Six paid to make the same chips it rejected at the cantina. You take the signed purchase order.", "gunners"}
	}},
	roundslip = {"gunners", site="till", {
		{64, "Read Skye's Ruby Bliel bill", true, "Six drinks. Payment K-18 rejected. Collection penalty twelve. The returns clerk sent the disputed chip to the bottle rack with the empties."},
		{65, "Use Talla's audit to isolate Skye's own drinks", true, "Six real drinks, no forged signatures. The K-18 payment went to the bottle rack. A collector added twelve credits to the bill.", "drinks"}
	}},
	rack = {"gunners", {
		{66, "Pull the ticket from the return rack", true, "The ticket has Skye's name, six blue circles and a thumbprint in orange syrup. Bilo the cellarman signed it."}
	}},
	empties = {"gunners", {
		{67, "Count all eighteen caps", false, "The twelve red caps belong to the private room. Bilo marked the booth in blue."},
		{68, "Lift the six blue caps", true, "A receipt under the caps shows South Quay Mutual already covered six drinks. Desk Six collected. The penalty was added afterward."}
	}},
	reprice = {"gunners", site="till", {
		{69, "Challenge the penalty with the six blue caps", true, "The till cancels twelve credits. Desk Six kept the insurance payment. Six drinks are still outstanding at the bar. Take the receipt to Skye."}
	}}
}

function Credits.install(allStories, allContacts, allSites, allEvidence)
	for id, story in pairs(stories) do allStories[id] = story end
	for role, contact in pairs(contacts) do allContacts[role] = contact end
	for name, site in pairs(sites) do allSites[name] = site end
	for name, entry in pairs(evidence) do allEvidence[name] = entry end
end

-- The interview for Who's Buying? and the gunner's own job use the same
-- roster slot. A fresh meeting always keeps the original interview available.
function Credits.subject(role, action, default)
	if role == "gunner" and action and action ~= "booth" and action ~= "coaster" then return "gunners" end
	return default
end

local function outcome(p, id)
	local key = BilbousaCityStories:getCase(p, id)
	for _, result in ipairs(stories[id].endings) do
		if result[1] == key then return result end
	end
end

local function missing(p)
	if not outcome(p, "pocket") then return "Ask Drenn Pavo west of the bank (-819, 1552) about the stolen purse." end
	if not outcome(p, "smell") then return "Trace the counterfeit chips with Mava Noll in the bazaar (-801, 1494)." end
	if not outcome(p, "gunners") then return "Ask Skye about her own tab in the cantina (-695, 1575)." end
end

function Credits.handoff(p, story)
	if story ~= stories.pocket and story ~= stories.smell and story ~= stories.gunners then return end
	CreatureObject(p):sendSystemMessage(missing(p) or "All three K-18 records are in. Compare them with Mava Noll in the bazaar (-801, 1494).")
end

local file = stories.smell.name
local function verdict(p) return readScreenPlayData(p, file, "verdict") end

function Credits.followup(p)
	if missing(p) then return "waiting" end
	if verdict(p) == "refunds" or verdict(p) == "skim" then return "balanced" end
	if readScreenPlayData(p, file, "proof") == "early" then return "adjuster" end
	return "clocks"
end

-- Cooperation in each case adds one witness to the public claim. Every
-- combination retains the three documents needed to prove the fraud.
local function publicShare(p)
	local amount = 1200
	for id, action in pairs({pocket="clear", smell="recall", gunners="honest"}) do
		if BilbousaCityStories:getCase(p, id) == action then amount = amount + 300 end
	end
	return amount
end

local function offer(p)
	return "Desk Six is Tollin Drex. He swapped the bank's change for fakes, then collected insurance on each loss. "
		.. outcome(p, "pocket")[5] .. " " .. outcome(p, "smell")[5] .. " " .. outcome(p, "gunners")[5]
		.. " The public claim pays you " .. publicShare(p) .. " credits. Drex offers 1,800."
end

function Credits.dialogue(p, page)
	if page == "waiting" then return outcome(p, "smell")[3] .. " " .. missing(p) end
	if page == "adjuster" then return offer(p) end
	if page == "balanced" then
		if verdict(p) == "refunds" then return "The stalls got their losses back. Drex tried to claim for the seizure of his office. I put that one on the wall." end
		return "Drex closed Desk Six and paid us off. Yesterday a man came in asking for directions to Desk Seven."
	end
	if page == "pocket" and outcome(p, "smell") then
		return "Mava says you can spot a bad K-18. I left the bank at 09:00 with a whole purse of change and got to market with a hole in my pocket. Help me find out what I was carrying."
	elseif page == "smell" and outcome(p, "gunners") then
		return "That K-18 they bounced at the cantina? I took two just like it this morning. Same smell. Find me the press and I'll tell you who paid for it."
	elseif page == "gunners" and BilbousaCityStories:getCase(p, "drinks") then
		return "We sorted out your tab. Now it's my turn. I really did buy six Ruby Bliels. They bounced my K-18, billed me for eighteen and took my gun. Find out where the extra twelve came from."
	end
end

-- Called only for Mava, after the roster, range and current page were checked.
function Credits.review(p, page, action)
	if page == "clocks" then
		if action == "aroma" or action == "six" then return true end
		if action == "adjuster" then
			writeScreenPlayData(p, file, "proof", "early")
			return true, offer(p)
		end
	elseif page == "adjuster" and (action == "refunds" or action == "skim") then
		local amount = action == "refunds" and publicShare(p) or 1800
		writeScreenPlayData(p, file, "verdict", action)
		CreatureObject(p):addBankCredits(amount, true)
		CreatureObject(p):sendSystemMessage("Desk Six settled. " .. amount .. " additional credits deposited.")
		return true
	end
	return false
end

return Credits
