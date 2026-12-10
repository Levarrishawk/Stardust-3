-- The order here is also the repeatable journal's task order.
-- Each stop has an actor, journal title, directions, dialogue, and reply choices.
-- A reply can supply an explanation to retry instead of advancing.
local function step(who,title,hint,line,...)
	return {who=who,title=title,hint=hint,line=line,answers={...}}
end
local function job(key,title,brief,ending,...)
	local steps={...}
	steps[#steps+1]=step("contact","Settle the account","Take the receipt back to your chosen contact. Find Kleya at Galactic Antiquities or Eri at the Last Shift.",ending,{"Close the account and collect 10,000 credits."})
	return {key="crsc_rael_work_"..key,title=title,brief=brief,ending=ending,steps=steps}
end
local function case(name,hint,line,answer,reason)
	local labels={"The case with a tin rattling under the clasp.","The case with a strip of blue cloth caught in the seal.","The case that smells of meiloorun."}
	local options={}
	for i,label in ipairs(labels) do
		options[i]={label,i~=answer and reason or nil}
	end
	return step(name,hint,"At Baggage Claim 01, ask what went in last. Match the case by its contents.",line,table.unpack(options))
end
return {
	job("luggage","Left Luggage","Three labels have come off at Baggage Claim 01. Ask each owner what went in last.","All three claim slips came back. Someone has already put a length of blue cloth on the handle of every bag.",
		case("pilot","Ask Fen at the west carousel","FEN   My daughter said the fruit would spoil on the trip. She was right. You can probably tell which one is mine from here.",3,"Fen shakes his head. The juice went straight through the lining."),
		case("cook","Find Orri by the claim rail","ORRI   Last thing in? My tips. Small change in an empty tin of caf. I had to sit on the lid.",1,"Orri lifts it by one end. You would hear a week's worth of change."),
		case("tailor","Return the last case to Tem","TEM   Sashes for the apprentices. One short, two long. I shut the lid on the last one. Indigo all over my hands.",2,"Tem holds up two blue fingers. Look along the seal.")),
	job("sleeve","A Clean Sleeve","Trace the repairs in a porter's coat from the Last Shift through Cable Court. Leave one slot free.","Eri found three new stitches in the cuff this morning. For the first time in years somebody else put them there.",
		step("eri","Collect the coat","Ask Eri at the Last Shift about the three stitches.","ERI   The little stitches are mine. Somebody let the sleeve out twice before that. See the red cable thread? Try the washhouse.",{"Take the folded coat to Cable Court."}),
		step("mender","Read the repairs","Show the cuff to Sivi in the Cable Court laundry.","SIVI   Two lines going out, one coming back in. Little sleeves become long sleeves. Then you turn them up for the next child. Which repair do you want?",{"The oldest red seam. Who brought it in?"},{"The three small stitches.","Eri already told you those were hers. Try the thread under the hem."}),
		step("son","Bring the coat home","Across the court, find Pell in maintenance. Show him the red seam.","PELL   My mother mended the lift that ran down to the port. Said it was cheaper to let the sleeves out than to buy me a ticket to see her. May I keep it?",{"It was yours before it was anybody else's."})),
	job("house","House Clearance","A contractor is sealing Old Company Housing. Help a tenant move what she wants to keep. Leave one slot free.","The case reached the rent office. The old tenant sent the contractor a bill for storing his furniture.",
		step("tenant","Take an inventory","Meet Dena in the former rent office at Old Company Housing.","DENA   The company owns the bed, the basin and the press. The marks inside the door are how tall my girls were when they left. Ask Lio to take the hinge pins out.",{"Find Lio in the flat off the condemned gallery."}),
		step("rigger","Pack the right pieces","Ask Lio in the vacant flat off the condemned gallery to salvage what Dena asked for.","LIO   The cart will hold the press or the narrow strip with all the little knife marks. The contractor says the press is worth more.",{"Pack the press.","Dena left it off her list. Ask for the strip with the height marks."},{"Take the marked door strip and leave the press."}),
		step("tenant","Let Dena sign for it","Carry the strip back to Dena in the rent office.","DENA   That top mark was made in boots. I said it didn't count. [She runs a thumb across it.] I'll let her have it.",{"Leave the strip with Dena."})),
	job("copy","An Honest Copy","Three reproduction seals at the Dewback Inn. One was billed as an original. Let its buyer decide what happens next.","The dealer amended the bill. The next buyer will get the maker's name with the price.",
		step("buyer","Read the invoice","Find Vala in the Dewback Inn near Pevo's table.","VALA   Three copies for my apprentices. Somehow I've paid full antiquity duty on one. The invoice calls it the only seal cut before the river changed course.",{"Compare the three seals with the dealer."}),
		step("dealer","Identify the false lot","Ask the dealer at the inn which seal carried the surcharge.","DEALER   The first shows the new channel. The middle one has the river under the old bridge. The third shows the dry bed. All three came out of my moulds last week.",{"The dry bed.","That dates the design after the river moved."},{"The river under the old bridge."},{"The new channel.","That cut is too recent. Check the bridge."}),
		step("buyer","Put the decision to Vala","Bring the correction to Vala and offer her both remedies.","VALA   I can take my money back or make him show my students how he aged it. {remedy}",{"Honour her choice and have the dealer amend the sale."})),
	job("shift","The Night Shift","Protect the Freight Yard crew and escort a loader to the Foundry shuttle. Expect resistance.","The shuttle manifest shows a loader and one dependent. He counted the toolbox.",
		step("loader","Meet the night loader","Find Jor outside the Foundry Freight Yard by the weighmaster.","JOR   They came to collect another shift from us. They took the last one in a closed van. Stay here while I get everybody through the gate.",{"Hold the yard until the crew is clear."}),
		step("loader","Hold the freight apron","Stay near Jor and defeat both recovery agents. Speak to him again to regroup or resume.","JOR   They are coming round the scales. Keep them off the gate!",{"Cover the shift change."}),
		step("agent","Walk Jor to the shuttle","Lead Jor to the boarding agent at the foot of the shuttle ramp. If separated, regroup with Jor at the scales.","BOARDING AGENT   I've got a seat on the last lift. Is that all of you?",{"See Jor aboard with his tools."})),
	job("fees","Paid in Full","A family is still paying detention fees after release. Trace the charge through the Company Rows market.","Nima put the two receipts on opposite sides of the same page. For once the sums came out even.",
		step("vendor","Follow the levy","Ask the market vendor near the produce stalls about the detention fee.","LIS   They let him go on the eighth. I paid at the gate. Then the clerk came round on the ninth for the very same night. Both slips say bunk twelve.",{"Take the gate slip to the collector."}),
		step("collector","Reconcile the slips","Find the fee collector at the far end of the market.","CLERK   The stamp on the ninth is for the night before. One bed, one night. Your objection?",{"The gate slip already paid for bunk twelve on the eighth."},{"The dates should match.","One is the date of collection. Compare the bunk and the night."}),
		step("runner","Get the receipts to Nima","Find Nima's runner beside the instrument stall and pass both copies on.","RUNNER   {nima} Keep the gate slip on top so she sees who signed it.",{"Hand over both receipts."})),
	job("passage","The Wrong Passenger","Two claimants share a name on a Chandrilan relief list. Find them both before boarding closes.","Both travelers made the sailing. Two names, spelled the same, on separate lines.",
		step("registrar","Check the relief list","Find the relief registrar outside Mon Mothma's hotel on Chandrila.","REGISTRAR   {cavo} Two entries for Tal Renn. I have to strike one off unless you can account for both.",{"Visit the two claimants."}),
		step("parent","Talk to the older Renn","Find the older Tal Renn outside the hotel near the restoration table.","RENN   My ticket is for a seat. I came here to bring the other Tal his papers. You should ask him what he does for a living.",{"Note the seat number and find the second Renn."}),
		step("crew","Talk to the younger Renn","Find the second Renn in the hotel meeting room near the supper desk.","RENN   I'm working my passage in the galley. If I take the seat they'll mark me absent at muster.",{"Ask him to sign the galley roll."}),
		step("registrar","Correct the manifest","Show the relief registrar how to account for both travelers.","REGISTRAR   The launch is waiting. Which name do I move?",{"Cancel the older traveler's seat.","That is the only paid seat. Keep him on the passenger roll."},{"Keep the seat and transfer the younger Renn to crew."})),
	job("approval","On Approval","Carry a piece from Galactic Antiquities to a Lower City buyer. Bring the valuation back to Kleya. Leave one slot free.","Kleya entered two figures in the margin. Only one of them was in credits.",
		step("kleya","Sign out the piece","Pick up the little transit die from Kleya at Galactic Antiquities.","KLEYA   He says this stamped everyone's ticket on the old line. The buyer downstairs wants to weigh it. Mind the ink. It works.",{"Wrap the die and take it to Level 1312."}),
		step("valuator","Obtain a valuation","Find the buyer by the rear property sale at the Level 1312 cantina.","NESS   Brass, worn through at the corner. Forty credits if I can melt it down. Here, I'll put it in writing.",{"Take the die back with the written offer."}),
		step("kleya","Compare Kleya's figures","Return the die to Kleya and ask what she thinks it is worth.","KLEYA   Forty? There are six hundred unused tickets in that drawer and the line still runs. He didn't ask what it prints. I did.",{"Give her the die and let her enter both figures."}))
}
