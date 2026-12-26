-- Seli and the slicer already have Tin Finch conversations. Keep those
-- opening screens and append the new subject before registering that template.
local function addPage(story, id, text, options)
	story:addScreen(ConvoScreen:new {
		id = "mi_" .. id, leftDialog = "", customDialogText = text,
		stopConversation = options and "false" or "true", options = options or {}
	})
end

local function common(page)
	page("away", "We'll talk when it's quiet. Come a little closer.")
	page("later", "Keep the papers dry.")
end

function addBilbousaBankTopics(story)
	local seli = {idle_debtor=true, compare=true, workers=true, paid=true, unpaid=true, held=true}
	local slicer = {idle_fixer=true, self=true, charged=true}
	for _, screen in ipairs(story.screens) do
		if seli[screen.id] or slicer[screen.id] then
			local subject = seli[screen.id] and "A Matter of Interest. What happened to the mill deed?" or "A Matter of Interest. About Gorru's private accounts..."
			table.insert(screen.options, {subject, "mi_open"})
			if screen.stopConversation == "true" then
				screen.stopConversation = "false"
				table.insert(screen.options, {"Another time.", "mi_later"})
			end
		end
	end
	local function page(...) addPage(story, ...) end
	common(page)
	page("open", "Which account?")
	page("offer", "My father borrowed six thousand for a new boiler. He paid it back. My mother paid it back. This morning I paid it back. Gorru says I can have the deed at dawn.", {
		{"What happens at dawn?", "mi_dawn"}, {"I'll check the receipts.", "mi_accept"}, {"I can't help.", "mi_later"}
	})
	page("dawn", "Another night's interest. He'll open the vault, show me a balance of six thousand and lend it to me again. The bank keeps an impression of every payment. Look for my father's thumb. He lost the tip in the press.", {
		{"I'll trace the payments.", "mi_accept"}, {"Let me think.", "mi_later"}
	})
	page("accept", "Use the receipt spindle on the road north of the bank. Three payments, one boiler. Bring me the name of whoever took the other twelve thousand.")
	page("working", "Where did we get to?", {
		{"Mark the next stop.", "mi_directions"}, {"Close the investigation.", "mi_confirm"}, {"I'll get back to it.", "mi_later"}
	})
	page("directions", "It's on your map. Don't show Gorru.")
	page("confirm", "I'll burn your notes. If you come back we'll start at the spindle again.", {
		{"Abandon A Matter of Interest.", "mi_withdraw"}, {"Leave the case open.", "mi_later"}
	})
	page("withdraw", "There. Ashes. Even Gorru can't charge me for those.")
	page("slicer", "That's my handwriting. You can put that book down or tell me what it'll cost to make it disappear.", {
		{"Tell me who reopened the loan.", "mi_courtesy"},
		{"Help me hide the witness. I'll seal your name.", "mi_seal"},
		{"Give me your recall stamp or I turn you in.", "mi_force"}, {"Later.", "mi_later"}
	})
	page("courtesy", "I renew it. Vela used to count it. She caught me settling all the extra payments through the hotel. Two collectors just drew her file. Give me a clean exit and I can get her one too.", {
		{"Your name stays out. Give me a transfer pass.", "mi_seal"},
		{"I'll keep your name. Hand over the recall stamp.", "mi_force"}, {"Wait.", "mi_later"}
	})
	page("seal", "Here's a transfer to a mill that burned down. Get Vela to the dispatch post south of the stronghold. Send the collectors after that address.")
	page("force", "Take my stamp. Recall both collectors before they reach Vela. She's south of the stronghold. Keep the stamp away from the Guild. I have a family too.")
	page("quiet", "I'm paid to forget names. Vela's proving a little difficult.")
	page("desk", "Gorru pays me to turn settled accounts into open ones. What do you want me to do, put that in writing?")
	page("lead", "The brass seal left a mark on the underside of my father's receipt. It reads backwards. Hold it to the light.", {
		{"Read the agreement and compare the Seven Suns seal.", "mi_record"}, {"Keep it here.", "mi_later"}
	})
	page("record", "The Hutt Behind the Curtain. A sealed investment agreement.")
end

local story = ConvoTemplate:new {
	initialScreen = "mi_away", templateType = "Lua", luaClassHandler = "BilbousaInterestHandler", screens = {}
}
local function page(...) addPage(story, ...) end
common(page)
page("full", "Make room in your pack for your sealed copy. Nothing changes hands until you do.")
page("witness", "Did he send you to collect? I haven't got anything. I even sold the little brass weights off my scales.", {
	{"The slicer sent me. Two collectors are on their way.", "mi_warn"}, {"I'll be back.", "mi_later"}
})
page("warn", "The dispatch post still has their orders. Get them off my trail or stand between us. I'll wait behind the shutter. When it's safe, I'll show you the one name we were never allowed to enter.")
page("hiding", "Don't look this way. They'll see you looking.")
page("testimony", "I thought those men were Gorru's until I saw his name on the next order. Same red paper. Same little box to tick when the debtor's gone.", {
	{"Gorru owes somebody?", "mi_debt"}, {"Show me where he keeps the contract.", "mi_key"}, {"Wait here.", "mi_later"}
})
page("debt", "Every time he takes a shop, he signs it away to borrow enough for the next one. All his loans fall due when the same bell rings. He thinks the lenders are seven different people.", {
	{"I'll need proof.", "mi_key"}, {"Give me a moment.", "mi_later"}
})
page("key", "Take my night key to the records station west of here. Open the liability register under the name of the man who owes for the whole city. Look for a blank sheet behind the seal.")
page("safe", "I bought my weights back. A little light, all three of them. I should have guessed.")
page("lender", "I can wait all night for a payment. In fact, I prefer to.")
page("buyer", "I buy things other people have given up on. Ships. Mills. Occasionally their owners.")

page("decision", "You have something of mine. I can tell by the way you're holding it.", {
	{"Seven Suns can take every property you hold. Tonight.", "mi_call"}, {"I'm still thinking.", "mi_later"}
})
page("call", "Seven lenders. Seven different addresses. One seal? ... Shut the door. If that call comes in, I lose the mill, the bank, even the chair I'm sitting on. Name your price.", {
	{"Cancel the debts and give the workers their deeds.", "mi_fires"},
	{"Give me the portfolio. Ulbenn will buy it.", "mi_offer_sale"},
	{"I keep quiet. You pay me and release Seli's mill.", "mi_ransom"},
	{"Hire me as your collector.", "mi_job"},
	{"I'll come back.", "mi_later"}
})
page("fires", "Destroy the originals and file releases for every family? You'll put me out of business by morning. The workers can scrape together three thousand. Is that enough?", {
	{"Burn the debts and return the deeds. Final.", "mi_burn"}, {"I need time.", "mi_later"}
})
page("offer_sale", "Ulbenn will strip that mill for parts. He'll pay four thousand for my whole book. You can still bring it back before he signs.", {
	{"Let me hear Ulbenn's offer.", "mi_carry"}, {"Leave the book here.", "mi_later"}
})
page("ransom", "Five thousand. One mill released. The others keep paying. And when the hotel calls, you never saw that agreement.", {
	{"Blackmail Gorru and free Seli's mill. Final.", "mi_blackmail"}, {"No promises yet.", "mi_later"}
})
page("job", "Six thousand in advance. First file on your desk is the forewoman's. She'll open the door for you. That's worth more to me than a dozen men with rifles.", {
	{"Take the job and keep the debts in force. Final.", "mi_collect"}, {"Keep your offer open.", "mi_later"}
})
page("carrying", "Has Ulbenn put a price on my hide yet?", {
	{"Take the book back. I'll choose again.", "mi_return"}, {"I'm still negotiating.", "mi_later"}
})
page("rival", "Gorru valued the mill by how much it could make. I value it by what I can pull out of the walls. Four thousand credits. The debts come with it.", {
	{"Sell the loans and deeds to Ulbenn. Final.", "mi_transfer"}, {"Return the book to Gorru.", "mi_return"}, {"Wait.", "mi_later"}
})
page("carry", "Take the portfolio to Ulbenn in the salvage yard. Don't let him weigh it. He'll deduct the binding.")
page("return", "The book goes back in the vault. Speak to Gorru when you're ready to settle.")
page("burn", "Turn the furnace up. I don't want that paper coming out with so much as a signature left on it.")
page("transfer", "A pleasure. I'll send someone for the boiler first thing tomorrow.")
page("blackmail", "Your money. Her deed. I do hope you live long enough to enjoy your half of the bargain.")
page("collect", "Welcome to the bank. Your first debtor is standing right behind you.")
page("after", "We have already settled this account.")

page("buyer_after", "We have already settled this account.")
if addBilbousaSalvageTopics then addBilbousaSalvageTopics(story) end
addConversationTemplate("bilbousa_matter_of_interest", story)
