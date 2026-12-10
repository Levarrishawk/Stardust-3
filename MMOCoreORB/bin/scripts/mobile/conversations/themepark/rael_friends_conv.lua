local t = ConvoTemplate:new {initialScreen="public",templateType="Lua",luaClassHandler="RaelFriendsHandler",screens={}}
local function line(id,text,options)
	t:addScreen(ConvoScreen:new {id=id,customDialogText=text,options=options or {},stopConversation=options and "false" or "true"})
end
line("public","Collection upstairs. Have your claim slip ready, please.")
line("aide","I'm here to see the proceeds reach the proper office.")
line("buyer","When he closes that book I can go home. Ten more lots, I think.")
line("mother","I'd know those handles anywhere. He tied string round one so I could tell them apart in the dark.")
line("son","We can afford one of the two. She hasn't decided which.")
line("agent","I can give you a rate to the docks. Past there you'll need a separate docket.")
line("cavo","I have thirty at the front. Do I hear thirty-five? [He waits just long enough for someone to turn around.]")
line("mira","They've put a price on my own chalk. Can you believe it?")
line("renn","I used to tell my pupils that nerves were good for the hands. Look at mine.")
line("eri","I've done enough carrying for one day. I'm here for a parcel.")
line("hire","Rael sent you? I asked for somebody with a strong back. He said you had a good ear.", {
	{"Hand over the porter's chit.", "roster"}
})
line("roster","[Brann pins a brass number to your coat.] Take cases 14 and 19 from the crates beside me, one at a time. Mira's at the upper rail. Renn is downstairs by the loading passage. Leave 26 till last. I want to check that weight.")
line("light","Use the cases on the crates here. Fourteen goes to Mira up here. Nineteen to Renn downstairs. I'll release the last case when both are signed for.")
line("heavy","Twenty-six is cleared for Eri downstairs. Six silk ribbons. Pick it up by the handle and tell me if you believe that.")
line("wrong","That isn't my number. Keep the case. The name's inside the loop on the handle.")
line("to_mira","Is that the one with the yellow thread round the handle?",{{"Give Mira case 14.", "chalk"}})
line("chalk","[She opens a little tin of chalk, takes out a milk tooth and closes it again.] I didn't want them selling that. Thank you.")
line("to_renn","Nineteen? Put it this way up, please.",{{"Hand Renn case 19.", "music"}})
line("music","[He tries a tuning fork against his wrist.] That's my mark. He was nine when he cut it. I've been asked to sign for this twice already.")
line("recess","Six ribbons, and it pulls your arm out? Use the service worktable between the crates at the east end of the lower floor. The latch sticks.")
line("carry","You've got a delivery. Read the slip on the handle. The cases go back to the people whose names are on them.")
line("to_eri","That's my seal. Why have you got your thumb over the lock?",{{"Give Eri the case and quietly show her the image.", "ribbons"}})
line("ribbons","[She takes the case with the lock against her coat.] That woman in the front row. I helped her get up the stairs. How long has this thing been looking at her? Go and ask Brin. I'll wait here.")
line("quiet","[Cavo keeps his eyes on the room.] Last time I saw seventeen it was bidding on a box of tools.",{
	{"Show Cavo the transfer and the loading-door record.", "handover"}
})
line("handover","[His voice barely carries over the bids.] I pay her for the time between the last bid and the doors opening. Today she sold me less than a minute. See the courier with the ribbons? Don't look at her again. Stay close.")
line("standby","Give me a moment. They're watching who I speak to.")
-- The sale continues in the same room. The handoff is private to this porter.
line("bidder_call","[Brin lifts his catalogue.] Thirty going once. The courier's name is Eri. They have her coat colour and her collection number. Get her out through the public baggage line.",{
	{"What happens when you close that book?","bidder_bid"}
})
line("bidder_bid","They take whoever answers to twenty-six. Upstairs, Brann Tal knows what to do. [He turns to the room.] Thirty going twice. I can wait all afternoon.")
line("bidder_coat","My mother sewed this pocket shut. Said I was always putting things in it that belonged to somebody else. [Eri works at a loose thread.] Is the booth still open?",{
	{"Let me take the coat and the ticket up to Brann. Follow me in your shirtsleeves.","bidder_ticket"}
})
line("bidder_ticket","[She eases the coat off and pins the ticket to its collar.] Twenty-six. Keep it the right way up or they'll give you a very heavy set of dishes. I'll meet you at the head of the line.")
line("bidder_counter","[Brann slips into the porter's coat and unpins the ticket.] That's me, then. Successful bidder, lot twenty-six.",{
	{"Do you know what you're taking her place in?","bidder_night"}
})
line("bidder_night","One night answering questions. I volunteered. My sister opens the booth tomorrow and she can have a good laugh at the sleeves. [He holds out his wrists. They come up short.] Give Eri your arm.",{
	{"Offer Eri your arm and walk her into the public queue.","bidder_start"}
})
line("bidder_start","Head round the bend to the baggage clerk. If they ask, you're travelling together. [He raises his ticket.] Here! I'm twenty-six!")
line("bidder_wait","[Brann leans across the counter.] She's right here. Take her arm. Walk as far as the baggage clerk together.",{
	{"Take Eri's arm again.","bidder_again"}
})
line("bidder_again","[Eri takes a breath and falls into step beside you.]")
line("bidder_delay","[Brann looks up the stairs.] Give her a moment. Try me again when she's here.")
line("bidder_hold","[Brann is watching the loading doors. He gives you the smallest shake of his head.]")
addConversationTemplate("crsc_rael_friends",t)
