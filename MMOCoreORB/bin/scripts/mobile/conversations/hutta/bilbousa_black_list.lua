local function add(story, id, text, options)
	story:addScreen(ConvoScreen:new {
		id = "bl_" .. id, leftDialog = "", customDialogText = text,
		stopConversation = options and "false" or "true", options = options or {}
	})
end

local function shared(page)
	page("away", "Come a little closer. When it's quiet.")
	page("locked", "These files are restricted. You need to be an active Master Bounty Hunter.")
	page("idle", "Ask Zirta Besadii at the back of the Bounty Hunter's Guild. I only talk on a signed case.")
	page("later", "Watch who follows you out.")
end

-- Both witnesses still open with their Tin Finch subject. Their new
-- option is available on every possible first page, including hand-in.
function addBilbousaWarrantTopics(story)
	local openings = {warrant=true, guild=true, puck=true, idle_hunter=true, booth=true, trust=true, exposed=true, idle_gunner=true}
	for _, screen in ipairs(story.screens) do
		if openings[screen.id] then
			table.insert(screen.options, {"The Black List. Can we talk in private?", "bl_open"})
			if screen.stopConversation == "true" then
				screen.stopConversation = "false"
				table.insert(screen.options, {"Another time.", "bl_later"})
			end
		end
	end
	local function page(...) add(story, ...) end
	shared(page)
	page("open", "Lower your voice.")
	page("skye", "Vaak owes me three drinks for that receipt. My job on the Tin Finch was to listen for pursuit. I left the recorder on.", {
		{"Play the traffic after the tug changed course.", "bl_order"}, {"Hold that thought.", "bl_later"}
	})
	page("order", "Hear the clerk say 'burn it'? That's Kessk's copy. Then he gives a second crew the coordinates where Kessk and Venn are supposed to collect us. He tells them to bring two bags.", {
		{"Let me take that recording to Jora.", "bl_copy"}
	})
	page("copy", "Take it. Tell Jora there's a click just before the clerk speaks. The dispatch switch at the Guild does that.")
	page("jora", "That click. I know which desk that's from. Venn sent me a death notice with tomorrow's date on it. It's hers. Kessk's still out looking for that tug.", {
		{"Put Kessk on the line.", "bl_kessk"}, {"Wait until he's clear.", "bl_later"}
	})
	page("kessk", "Kessk here. Six times my rate just to put a torch to a tug. Easiest money I ever made. Venn and I are heading out now. Why?", {
		{"You're the quarry. Break off and send a reversal code.", "bl_warn"},
		{"Keep going. I'll trace the client without tipping them off.", "bl_quiet"}
	})
	page("warn", "Kessk here. Venn's turning back. Feed my reversal code to their tracker and it'll chase its own tail. Jora says to try the dispatch relay outside.")
	page("quiet", "Jora cuts in. 'If they die, you get to tell their families why. Try the dispatch relay east of the entrance. I'll keep this line open.'")
end

local story = ConvoTemplate:new {
	initialScreen = "bl_away", templateType = "Lua", luaClassHandler = "BlackListHandler", screens = {}
}
local function page(...) add(story, ...) end
shared(page)

page("offer", "Three hunters missed their appointments with me. This morning somebody delivered all three to the back door. The port charged me freight by weight.", {
	{"The Black List. What did they leave on the bodies?", "bl_bodies"},
	{"I have a live contract waiting.", "bl_later"}
})
page("bodies", "Their own pucks. Each said CONTRACT FULFILLED. PAYMENT DECLINED. Pel Norr died with his fist around this one. His last job came from the same anonymous client as the other two.", {
	{"Give me Pel's puck. I'll find your client.", "bl_accept"}, {"Keep it for now.", "bl_later"}
})
page("accept", "Venn was the last hunter to see Pel alive. Ask the Cloner Records Slicer in the alley to get her on a private channel. Keep that puck off my terminals.")
page("closed", "Two leads take us offworld. Come back when travel to Lok and Tatooine is open.")

page("cloner", "Pel? I watched him burn his palm on a hot stim dispenser. He swore at it for ten minutes. According to my register he was already dead. Venn's on the line.", {
	{"Venn, when did he take the job?", "bl_venn"}
})
page("venn", "I stood beside him when he signed. Three days after the clerk closed his cloning record. I saw the same clerk stamp two more notices before the shift ended.", {
	{"I'll check the print on his puck.", "bl_compare"}
})
page("compare", "Use the disputed deaths registry in the alley. Find something on his hand the last clone couldn't have had.")
page("medic", "That's my dressing on the burn. I can separate Pel's signature from the three left on the casing. One of them turned up under a dead hunter's fingernails.", {
	{"Run those three by your informant.", "bl_informant"}
})
page("informant", "My contact at the front desk wants his fee in bacta. Drekk Voss sets traps. Syla Vennik sells voices. Korr Malvek supplies the muscle. How did all three get near a Guild body?", {
	{"Load their signatures into the Guild probe.", "bl_sample"}
})
page("sample", "The Arakyd uplink southeast of the starport is yours. Use a seeker at each fix. Don't trust a perfect pulse on Lok. Nobody breathes that evenly.")

page("vaak", "I bought those warrants by the kilo. Every one expired. You can check the dates if you can stand the smell of Korr's pouch.", {
	{"Who paid you to put them back in circulation?", "bl_buyer"}
})
page("buyer", "A clerk from our own Guild. A silent partner at the hotel put up the money. The clerk called it the Black List. Let your old mark hire someone to hunt you for a change.", {
	{"Why is a tug's berth number on the receipt?", "bl_receipt"}
})
page("receipt", "Berth six. The little blue puck I showed Skye had her captain's name on it. She made me play it twice. Ask her what the second voice said.")

page("working", "What are you waiting for?", {
	{"Mark my current lead again.", "bl_mark"}, {"I want out.", "bl_confirm"}, {"Nothing.", "bl_later"}
})
page("mark", "I've sent the coordinates again.")
page("confirm", "Walk away now and the file burns. You'll have to start with Pel's puck again.", {
	{"Close the investigation.", "bl_withdraw"}, {"Keep the case open.", "bl_later"}
})
page("withdraw", "I've struck your name from the book. Mine, at least.")
page("verdict", "Who gets the file?", {
	{"Open Sorn's master puck.", "bl_read_puck"}, {"Wait.", "bl_later"}
})
page("read_puck", "Reading the kill orders.", {
	{"The Hutt Behind the Curtain. Compare my evidence.", "bl_compare_files"},
	{"I've seen enough. Who can I trust?", "bl_decide"}, {"Wait.", "bl_later"}
})
page("compare_files", "Tracing the money.", {
	{"Who can I trust with the file?", "bl_decide"}, {"Wait.", "bl_later"}
})
page("decide", "Trust? My clerk sold you for less than I paid to have these floors polished. Keep a copy. Decide where the other one goes.", {
	{"Give Zirta everything.", "bl_terms_guild"}, {"Withhold the financier's name.", "bl_terms_sealed"},
	{"Make the conspirators pay for silence.", "bl_terms_blackmail"}, {"Send copies to the surviving hunters.", "bl_terms_hunters"},
	{"I need time.", "bl_later"}
})
page("terms_guild", "My clerk, my embarrassment. Give me the private payment instructions and I'll close dispatch before the next shift. Twelve thousand credits.", {
	{"Hand over the complete file.", "bl_guild"}, {"Wait.", "bl_later"}
})
page("terms_sealed", "You want to follow the money yourself. Ten thousand for the murder warrants. I won't ask which Hutt signed the transfer. Yet.", {
	{"Strip out Seven Suns and deliver the warrants.", "bl_sealed"}, {"Wait.", "bl_later"}
})
page("terms_blackmail", "My clerk offers fifteen thousand from a private account. Take it and the next time you see him, he'll have a good reason to finish the job.", {
	{"Collect the hush money.", "bl_blackmail"}, {"Wait.", "bl_later"}
})
page("terms_hunters", "They'll pass it from ship to ship. Half the Guild will be gone by morning. Nine thousand from the widows' fund. They took a vote.", {
	{"Send the file to the hunters.", "bl_hunters"}, {"Wait.", "bl_later"}
})
page("guild", "My clerk just asked for protection from a guest at the hotel. He can have it. Start with the seven-point seal.")
page("sealed", "Strange. Every paper you brought me has a little hole the shape of a sun.")
page("blackmail", "The transfer cleared. Your friend at the hotel just bought the most expensive silence in Bilbousa.")
page("hunters", "Kessk and Venn sent back their pucks. Both say PAYMENT DECLINED. A joke at my expense, I assume.")
page("full", "Leave room for your copy of the puck. I'll keep the file until you return.")
page("lead", "Pel kept his hand closed until the end. You were wise to keep a copy. Ask Sivra Pell in the lobby about elite contracts for Master Bounty Hunters.", {
	{"Read Sorn's master authorization.", "bl_record"}, {"What became of the file?", "bl_result"},
	{"The Hutt Behind the Curtain. Compare my evidence.", "bl_links"}, {"That's all.", "bl_later"}
})
page("record", "Opening the master authorization.")
page("result", "Checking dispatch.")
page("links", "Let's see who paid for what.")
if addBilbousaClaimTopics then addBilbousaClaimTopics(story) end
addConversationTemplate("bilbousa_black_list", story)
