local function add(story, id, text, options)
	story:addScreen(ConvoScreen:new {
		id = "hw_" .. id, leftDialog = "", customDialogText = text,
		stopConversation = options and "false" or "true", options = options or {}
	})
end

local function common(page)
	page("away", "Come closer. We'll talk when it's quiet.")
	page("later", "Watch the turns.")
	page("idle", "Ask Sskan at the food cart. He's the one taking bets.")
	page("after", "I remember that race.")
end

-- Keep the local contact's original opening, including Morru's locked
-- greeting. Only attach the pages that contact can actually reach.
function addBilbousaHouseTopics(story, hotel)
	local subjects = hotel and {
		hc_locked=true, hc_idle=true, hc_dinner=true, hc_after=true
	} or {
		idle_scrapper=true, paint=true, idle_oddsman=true, flowers=true, hutt=true
	}
	for _, s in ipairs(story.screens) do
		if subjects[s.id] then
			table.insert(s.options, {"The House Always Wins. About Sskan's tickets...", "hw_open"})
			if s.stopConversation == "true" then
				s.stopConversation = "false"
				table.insert(s.options, {"Another time.", "hw_later"})
			end
		end
	end
	local function page(...) add(story, ...) end
	common(page)
	page("open", "What about it?")
	if hotel then
		page("partner", "I do enjoy a close finish.", {
			{"You bought the skiff. Why buy the wreck?", "hw_release"},
			{"We'll talk later.", "hw_later"}
		})
		page("release", "For the number. I borrow a split from a passing driver, enter Red Six a second behind the last finisher and bet against it. My money comes out clean. Here's the release. Your pilot can have the wreck if she signs her real name.")
		return
	end
	page("window", "One bet on red to win. One on red to finish last. Hand them over.", {
		{"Sskan wants both halves punched.", "hw_punch"},
		{"I'll hold onto them.", "hw_later"}
	})
	page("punch", "There. First one goes in the bin. Second one pays forty to one. Take the stub back to the girl who sent you. Tell her the pilot already collected.")
	page("mechanic", "Hold it by the fins. See the little blob of solder? That's my mark. I fitted the governor. Somebody else put that wire on it.", {
		{"Could they cut her lift from the stands?", "hw_cut"}
	})
	page("cut", "One click and she eats mud. Second click wakes the spare transponder at the western turn. Look east of the gate for a service relay. I'll lend you a recorder. Set it there, then run a lap with it sealed.")
	page("audit", "Stewards won't take a complaint without a finishing time.", {
		{"I brought two. You sold the bet after the finish.", "hw_owner"}
	})
	page("owner", "Keep your voice down. See that seal? Morru owns the second clock. Ask him yourself. I'm just the fellow with the punch.")
end

local story = ConvoTemplate:new {
	initialScreen = "hw_away", templateType = "Lua", luaClassHandler = "HouseWinsHandler", screens = {}
}
local function page(...) add(story, ...) end
common(page)
page("offer", "Know what I like about a race? Everybody's looking the same way. Leaves a clear path to the cashier. Want to run a pair of slips for me?", {
	{"The House Always Wins. What's the job?", "hw_pitch"}, {"I'm just here for lunch.", "hw_later"}
})
page("pitch", "Pick up two reds from my shill here. Get them punched at the hotel and bring her the stub. If you're curious where the money goes, keep a vehicle handy. Might have to drive a lap yourself.", {
	{"I'm in. Two reds.", "hw_accept"}, {"Maybe later.", "hw_later"}
})
page("accept", "Mind the grease. Last runner handed the man a lunch order.")
page("slips", "Fold's still warm. Don't let the cashier tear through the number. Don't go looking at it either.", {
	{"Make a rubbing while she's counting change.", "hw_copy"},
	{"Keep the fold sealed. Earn her trust.", "hw_clean"}
})
page("copy", "You press the fold against a greasy napkin. The same number comes through twice. The shill stops counting for a moment.")
page("clean", "Good. A runner who listens. I'll remember that when Sskan splits the take.")
page("tip", "She collected? I was on the bank myself. Red was six lengths clear at the first buoy. Then the whole bottom fell out of her.", {
	{"The pilot might've made the swim.", "hw_find"}
})
page("find", "In a neck brace? Find Niri Palk outside Bay Six. Ask her how a boat at the bottom of a bog managed to finish last.")
page("driver", "If you've brought flowers, leave them with the others. If you've brought my winnings, that's a first.", {
	{"Someone collected on Red Six. What happened out there?", "hw_crash"}
})
page("crash", "Lift went dead at the first turn. I remember the mud coming in over my knees. Then I heard the announcer call my time at the third. The salvage boys put the parts in that tool chest. Look for the governor.")
page("witness", "He sent a release? I carved my daughter's name under that seat. I want the boat back. But the last pilot who filed a claim had a pair of collectors following her home.", {
	{"You can sign and get the deed back. The dealers will see your name.", "hw_signed"},
	{"Leave it blank. I can get you out under a new callsign.", "hw_hidden"}
})
page("signed", "Give me the stylus. I'll sign it big enough to read from the stands. File it outside the hotel. It'll freeze the bets until Sskan settles.")
page("hidden", "Keep the wreck, Morru. I can build another. File it blank outside the hotel. They'll freeze the purse either way. If anyone asks, you never found me.")
page("working", "Got the next stop?", {
	{"Mark it again.", "hw_mark"}, {"I want out of this job.", "hw_quit"}, {"See you around.", "hw_later"}
})
page("mark", "There. Check your datapad.")
page("quit", "This scraps your investigation. Your circuit results and any open lap are yours to keep. Walk away?", {
	{"Yes. Drop the investigation.", "hw_abort"}, {"Keep my place.", "hw_later"}
})
page("abort", "Never seen you before in my life. If the job's still in your datapad, it'll clear next time you log in.")
page("decision", "Three ways we can do this. Tell the pits and take the recovery fee. Sit beside me for a cut. Or put your name over the window. Want the figures?", {
	{"Expose the fix. Refund the bettors.", "hw_terms_expose"},
	{"Keep the second clock running. Cut me in.", "hw_terms_join"},
	{"Hand over your book. I'll run it.", "hw_terms_own"},
	{"Give me a minute.", "hw_later"}
})
for _, ending in ipairs({"expose", "join", "own"}) do
	page("terms_" .. ending, "Last call.", {
		{"Close the book on these terms. This is final.", "hw_close_" .. ending},
		{"Let's hear the other offers.", "hw_decision"},
		{"I'll be back.", "hw_later"}
	})
end
page("close_expose", "Hear that? First time I ever heard a crowd cheer a disqualification. Come back for the night heats. The drivers have a little competition of their own.")
page("close_join", "Slide over. You take the money, I'll watch the clock. Come back for the night heats when you're ready.")
page("close_own", "There's the key. Mind the loose floorboard under your chair. That's where I kept the other book. We still running the night heats, boss?")
page("full", "Make room for the goggles and speak to me again. I can hold them.")
page("series", "Three heats. Keep your foot down if the dealers open fire. Finish the series for night goggles and the Dirty Racing badge.", {
	{"Enter the after-hours series. No stake.", "hw_enter"}, {"Another night.", "hw_later"}
})
page("heating", "Your next heat is open.", {
	{"Pause the series. I want to run regular laps.", "hw_pause"},
	{"Start the three heats over.", "hw_reset"}, {"Leave my times alone.", "hw_later"}
})
page("pause", "Your times are safe. I'll keep your name off the night sheet until you say otherwise.")
page("resting", "Ready to get back on the night sheet? The ambush crews are still out there.", {
	{"Resume my next heat.", "hw_resume"}, {"Keep my place.", "hw_later"}
})
page("resume", "Start a fresh lap with the race droid. If you see a muzzle flash, keep moving.")
page("reset", "Throw away this series and set a new pace? Your official circuit times stay on the board.", {
	{"Reset my heats.", "hw_enter"}, {"Keep my times.", "hw_later"}
})
page("enter", "Ride out to the race droid at 380, 627. After the pace lap, watch for shooters at the northeast and south turns. Stay mounted and outrun them. Come back here to pause or reset.")
page("busy", "Finish or cancel your current lap at the race droid first.")
page("prize", "Three heats and you still have both mirrors. Niri sent these over with a note. 'You'll want the dark lenses when the sun comes up.'", {
	{"Collect the night goggles.", "hw_collect"}, {"Hold them for me.", "hw_later"}
})
page("collect", "See you on the western turn.")
addConversationTemplate("bilbousa_house_always_wins", story)
