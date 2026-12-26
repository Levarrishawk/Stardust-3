-- In the Order Received. Index with the booking ID on Leth's signed copy.
-- Each favor has an immediate result and a callback on the following sheet.
return {
	{fee = 150, opening = "Forty-seven's on the quay. I go home before he comes off shift. Could you take the window to him?",
		favors = {
			{"Take the answer to the quay",
				"The crew pinned your copy inside the pay shed. Nobody lost a place on the gang to collect it.",
				"A rigger has brought in a little hook for the next reply. It goes on the pay shed door."},
			{"Put both whistles on the hiring sheet",
				"The new roll has two columns. Jann draws a very small whistle over each.",
				"Jann's two whistle marks have spread to the other side of the harbor."}
		},
		files = {
			{voice = "Quay foreman", kind = "same", loss = 56,
				words = "You can hold my place in the queue or my place on the gang. I'd sooner you held this.",
				dispute = "Four riggers missed the first lift off the quay. Payroll shows four people paid in full. Jann's sheet has two whistle marks.",
				ask = "Lay the hiring roll over the premium sheet", decoy = "Count the four names on the wage roll",
				hint = "Jann whistles once for the gang and again for the rest of the shift. Which call earned the extra money?",
				proof = "The first whistle paid a premium of 14 each. All four missed it when their shuttle was held. They earned their ordinary wages at the second whistle.",
				objection = "If we pay for a lost shift, who paid the four people on the second roll?",
				reason = "Four missed premiums at 14", trap = "Close the slip on the strength of four paid wages",
				reply = "Four little boxes. One for each of us. You'd think that would be easier to print than 'paid in full'.",
				rate = "Eight short between us. We can draw the forty-eight today, though. That's the day the grocer asked about."
			},
			{voice = "Relief rigger", kind = "closed", loss = 0,
				words = "They say I've been paid. I've looked under my name twice.",
				dispute = "The names on the dawn sheet and the bank copy differ. The same four workers have brought in a second request.",
				ask = "Match the crew token to the relief account", decoy = "Copy the dawn sheet under the new foreman's name",
				hint = "Foremen change midweek. The punched number on a gang token lasts the whole hire.",
				proof = "The relief account carries the same crew token, flight and date. Its cleared transfer covers the whole award. The foreman filed it under the tug's name.",
				objection = "The relief crew signed once already. Can we see a transfer number before another payment goes out?",
				reason = "Give the crew the cleared transfer number", trap = "Issue another premium to the new foreman",
				reply = "That's our tug. I've been calling her worse things than that all morning."
			}
		}
	},
	{fee = 150, opening = "Forty-seven left a key on a string. Please come back with an answer before someone rents out the seat.",
		favors = {
			{"Walk a copy to the examination hall",
				"Four candidates found the answer tucked inside their admission cards.",
				"A student has volunteered to carry the answers back to class this time."},
			{"Ask the hotel to print the room count",
				"The hotel now prints the room count beside the key number. Kesh still gets asked which one is the floor.",
				"Kesh shows you a hotel envelope. Someone has circled the room count twice."}
		},
		files = {
			{voice = "Guild candidate", kind = "same", loss = 48,
				words = "I'm the oldest, so they made me responsible for the key. It's a very small key to have cost us forty-eight credits.",
				dispute = "The examiner has moved all four candidates to the next sitting. The hotel says there was one key. Accounts will honor one room.",
				ask = "Open the porter's envelope and unfold the rack card", decoy = "Ask the guild how many exam fees rolled over",
				hint = "Kesh says the key opens the outer door. Ask him what the porter keeps inside the envelope.",
				proof = "Inside are four room seals. The late arrival forced a new stay. Each candidate paid a nonrefundable 12-credit deposit. The examination fees carried over.",
				objection = "We have one key on the hotel's account. Where did the other three rooms come from?",
				reason = "Four room deposits at 12", trap = "Allow 12 for the one key",
				reply = "We drew lots for the room with a view. It looks onto the other three.",
				rate = "That leaves three credits each. If I give the hotel the thirty-six now, will they hold all four rooms?"
			},
			{voice = "Guild tutor", kind = "other", loss = 20,
				words = "We slept in our own beds. Try getting four instrument cases into one.",
				dispute = "The apprentices caught a return flight after the missed sitting. A hotel chit marked 'overnight' survived the cancellation of all four rooms.",
				ask = "Match the chit to the left-luggage tags", decoy = "Request a second copy of the room reservations",
				hint = "The ring on Kesh's hand has a brass tag the size of a suitcase handle.",
				proof = "The rooms were refunded. A missed baggage connection forced overnight storage of four cases at 5 each. The hotel runs the luggage room.",
				objection = "The hotel refunded every bed. What exactly stayed overnight?",
				reason = "Review four storage fees at 5", trap = "Close the entire file because the rooms were refunded",
				reply = "The cases were collected at seven. All four of them slept beautifully."
			}
		}
	},
	{fee = 250, opening = "That viola case is keeping Forty-Seven's place. My aunt's asked whether she can charge it rent.",
		favors = {
			{"Get the musicians a signed refund copy",
				"The quartet keeps the refund in the viola case. The violist has finally been given a key.",
				"The quartet has sent the next players straight to the viola case for a sample receipt."},
			{"Add a cue time to the theater's booking slip",
				"Nim has pencilled a time against every entrance. Even the curtain has one.",
				"The stage manager now calls a separate cue for the person recording the show."}
		},
		files = {
			{voice = "Quartet leader", kind = "same", loss = 52,
				words = "That is our applause. It's a particularly good lot. We'd like it back when you've finished with it.",
				dispute = "The family returned a paid supper bill and a recording of applause. The musicians say the couple walked down the aisle in silence.",
				ask = "Line up the recording with Nim's supper cue", decoy = "Identify the four musicians in the recording",
				hint = "Nim recognizes the players. She also recognizes the sound of a great many forks.",
				proof = "The applause follows the supper cue. The late quartet refunded all 52 credits for a shorter ceremony. The evening was a separate contract.",
				objection = "That family applauded the musicians. Which part of the day are we being asked to pay for?",
				reason = "One refunded ceremony at 52", trap = "Dismiss the claim because the quartet played that night",
				reply = "The couple have invited us back for their anniversary. Supper only. We can manage supper.",
				rate = "Eight over. Enough for the extra rehearsal the bride's father asked for."
			},
			{voice = "Cellist", kind = "same", loss = 68,
				words = "I heard myself playing when I got there. I had to sit down.",
				dispute = "A live processional was paid for. The wedding recording begins on time with precisely the right music. The quartet's transport was late.",
				ask = "Check the sound booth's playback cue and the refund", decoy = "Compare the tune with the couple's request",
				hint = "Nim can tell you who played it. The booth can tell you when.",
				proof = "The student in the booth played a rehearsal take. The couple kept the recording under a separate license. Their 68-credit fee for live music was refunded.",
				objection = "The couple kept a copy of the music. Did they pay twice for the same performance?",
				reason = "One live engagement refunded at 68", trap = "Treat playback as fulfillment of the live contract",
				reply = "Next time we rehearse, I shall wear my good coat. Apparently that can be the performance.",
				rate = "Eight short this time. We'll have to play a little longer at supper."
			}
		}
	},
	{fee = 150, opening = "Forty-seven's tied a price tag to the chair. My aunt's just gone to look at the price.",
		favors = {
			{"Get a stamped copy to the cutters",
				"The cutters know what the morning brought before the next crew starts.",
				"The cutters have sent in a runner with clean sleeves for the paperwork."},
			{"Put the lot number on both sides of the tag",
				"Oran turns a flower tag over. The same number looks back at him.",
				"The grower has put the tag on backwards. For once it makes no difference."}
		},
		files = {
			{voice = "Small grower", kind = "same", loss = 64,
				words = "They paid us for every flower. That's the difficulty. There isn't a single one left to show you.",
				dispute = "A late rack missed a guaranteed auction sale. The hotel paid for the full rack. Its buyer has sent a signed receipt marked 'in full'.",
				ask = "Fit the hotel tag to the auction guarantee", decoy = "Count the stems left in cold storage",
				hint = "Oran kept half of each string tag. Both prices belong to the same rack.",
				proof = "The missed minimum was 160. The hotel paid 96 for those very flowers. 'In full' settles the hotel purchase.",
				objection = "The buyer has a receipt marked 'in full'. Could you show me the part that's still owing?",
				reason = "The 160 guarantee less 96 received", trap = "Allow the whole guarantee of 160",
				reply = "I'd like them to go on buying from us. Could you leave 'in full' on their copy?",
				rate = "Sixteen more than the shortfall. I can pay the cutters before they leave for home."
			},
			{voice = "Auction runner", kind = "closed", loss = 0,
				words = "The flowers were standing next to the auctioneer when he declared them absent.",
				dispute = "Two lots have nearly identical numbers. One came off the late ship. The grower wants the guarantee on the rack of whites.",
				ask = "Compare the gate punch and the auctioneer's lot book", decoy = "Charge the flight listed under 'late freight'",
				hint = "The bar over the numeral marks the rack. The auctioneer copied the number upside down.",
				proof = "The whites cleared the gate before bidding opened. The auction room transposed the numbers. Give the grower the gate record for the auction office.",
				objection = "We can answer for a delayed rack. Who had custody of this one when the bell went?",
				reason = "Correct the lot and refer the guarantee to auction", trap = "Charge the port for a missed auction",
				reply = "The auctioneer says he'll see me first. I plan to stand beside the flowers."
			}
		}
	},
	{fee = 250, opening = "Forty-seven's folded the ticket into a flower. Can you see the number? Try the second petal.",
		favors = {
			{"Carry the apprentices' copy to class",
				"The class got its copy before the account book went home with the treasurer.",
				"Today's treasurer has brought the book to class and a spare copy for you."},
			{"Have the guild mark substitutes on the order",
				"Meda has added a box for a substitute. The first apprentice drew a paper rose in it.",
				"The next class has folded its entire order into a little row of roses."}
		},
		files = {
			{voice = "Buttonhole apprentice", kind = "same", loss = 40,
				words = "Look at our class photograph. Every one of us is wearing what I didn't sell.",
				dispute = "The guild canceled the flower commission when the rack missed the ceremony. Every lapel in the photograph appears to have a flower.",
				ask = "Ask Meda to unfold the flower in her lapel", decoy = "Use the class photograph as proof of delivery",
				hint = "Meda says she still has the program. You can see a little of it sticking out above her collar.",
				proof = "The buttonhole unfolds into the ceremony program. Volunteers folded the replacements. The guild canceled the entire 40-credit order for fresh flowers.",
				objection = "I count a flower on every lapel. May we see one of them?",
				reason = "One canceled commission at 40", trap = "Charge only for a packet of paper",
				reply = "I showed them how to fold those. I do hope they remembered the leaves.",
				rate = "Sixteen short. I remember when I thought twenty-four sounded like a lot for a buttonhole."
			},
			{voice = "Class treasurer", kind = "other", loss = 16,
				words = "We paid the apprentice. She paid a man on a speeder. He was very good.",
				dispute = "A late rack left the class without its buttonholes. The treasurer has signed the flower invoice and a second chit without a description.",
				ask = "Match the courier's route to the guild receipt", decoy = "Reopen the paid commission as a cancellation",
				hint = "Meda remembers passing the same speeder twice. Find out which parcel it carried.",
				proof = "A rush delivery from the late rack saved the order. The apprentice received her full price and paid 16 extra for the courier.",
				objection = "The guild paid the full flower bill. Whose signature is on the second chit?",
				reason = "Review the 16-credit emergency delivery", trap = "Close the file because the flowers were sold",
				reply = "He kept one flower. He paid for it. I've got that chit too, if it helps."
			}
		}
	},
	{fee = 250, opening = "Forty-seven's put the end of a ladder on my aunt's chair. You might like to take that one first.",
		favors = {
			{"Send each fitter a separate work slip",
				"Both fitters can now prove their hours without borrowing the contractor's book.",
				"The contractors ask for their copies separately before you can offer."},
			{"Give the port a two-person hire form",
				"Viro added room for a second name. Three people helped him carry the new forms.",
				"Viro has written 'turn over' in the second box. There's room for a third name now."}
		},
		files = {
			{voice = "Wedding florist", kind = "same", loss = 24,
				words = "One went up. One held it. You're welcome to try it with just the one who went up.",
				dispute = "The arch flowers arrived in time for supper. The port allows one fitting shift because there is one ladder permit.",
				ask = "Unroll the permit to find the footing signatures", decoy = "Use the equipment issue count as the crew count",
				hint = "Viro asks who signed the box marked 'at foot'.",
				proof = "The late garlands had to be refitted over the supper tables. Two hands worked a short shift at 12 each. The ladder was included.",
				objection = "They drew one ladder. Where did they put the second fitter?",
				reason = "Two refitting shifts at 12", trap = "Pay one fitter 12 for one ladder",
				reply = "You'll find them in the photograph. Look for two pairs of boots under the table.",
				rate = "Eight left. That'll hire someone to carry the ladder back."
			},
			{voice = "Fitting contractor", kind = "same", loss = 44,
				words = "The second signature is mine as well. You can tell because the second one slopes.",
				dispute = "Two 22-credit entries on the same permit bear the same name. Accounts crossed one out as a duplicate.",
				ask = "Fit the two release times to the hall plan", decoy = "Compare the handwriting on the two entries",
				hint = "Viro lays out two floor plans. Ask when the second room was released.",
				proof = "One fitter worked two successive shifts moving the delayed garlands to separate supper rooms. Both were extra. The original fitting was already paid.",
				objection = "Two lines, same name, same permit. I'd like to know how one person stood in two halls at once.",
				reason = "Two distinct extra shifts at 22", trap = "Cross out the second 22 as a duplicate",
				reply = "I was on the ladder when I signed the second one. I did tell you about the slope.",
				rate = "Twelve short. I'll keep the two release times. I want the hall to see what a late fitting actually costs."
			}
		}
	}
}
