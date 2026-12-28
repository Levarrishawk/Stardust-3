-- K-47. Only the freight book is personal. Both clerks can operate either reader.
local P={}

function P.read(get)
	local function seen(k) return get(k)=="1" end
	local f={slip=seen("slip")}
	f.dispatch=f.slip and seen("dispatch")
	f.scales=f.slip and seen("scales")
	local both=f.dispatch and f.scales
	f.lift=both and seen("lift")
	f.ticket=both and get("ticket")=="K48"
	f.relay=f.lift and seen("relay")
	f.face=f.relay and seen("face")
	f.light=f.relay and seen("light")
	f.edge=f.relay and seen("edge")
	f.seal=f.face and f.light and f.edge and get("seal")=="cancelled"
	f.tray=f.seal and get("tray")=="board"
	f.cloth=f.tray and seen("cloth")
	f.rota=f.cloth and get("rota")=="desk6"
	f.debit=f.cloth and get("debit")=="toll"
	f.answer=f.rota and f.debit and f.ticket and seen("answer")
	f.account=f.answer and get("account")=="three"
	f.hold=f.account and get("hold")=="K47:second:toll"
	return f
end

local function village(f)
	local text="Jessa  /  A whole account frozen for one blue box. What are we supposed to ship next week?"
	if f.census=="quarry" then
		text="Tovan  /  See those white slabs? My licence stands against them. Leave the rest of the account open."
	elseif f.census=="households" then
		text="Miren  /  Shall I pull the household delivery chits?\nJessa  /  You shall leave their addresses in the drawer. My name stays on the manifest."
	end
	if f.agreement=="bore" then text=text.."\nSupply has booked the next bore allotment. The inspector wants the figures before it goes."
	elseif f.agreement=="cistern" then text=text.."\nJessa got a corner of a passing freighter. Lose this lift and there's no telling when the next one comes." end
	return text
end

local function hint(f)
	if not f.dispatch or not f.scales then return "Read the dispatch and scale books. You can call the other end from here." end
	if not f.lift then return "Compare K-47. Lift the real case clear of the pan. What is still waiting for collection?" end
	if not f.relay then return "Vossik can lend you a lamp. Take the freight channel at the old relay." end
	if not f.seal then return "Inspect both tags face up, through the light and edge on. When did the original get its crescent?" end
	if not f.tray then return "Trace the empty case. Find the one bottom board that fits every recess." end
	if not f.cloth then return "Visit the sorting cloth or ask the relay to keep Malk on the line." end
	if not f.rota or not f.debit then return "You need access and a private payment. Look under the packing list and behind the price cards." end
	if not f.ticket then return "Lift the flap on K-48 in the freight book. Find out what a real reweigh leaves behind." end
	if not f.answer then return "Ask the examiner which ticket the two K-47 readings share." end
	if not f.account then return "Ask why one release needed three places of recovery." end
	return "Hold only the second pickup. Name the examiner who sold the three attributions."
end

local dispatch="DISPATCH  /  Dreshdae\nK-46   Paving offcuts. Eight under one sling.\nK-47   One blue case. Three modern teaching samples, each stamped with the quarry square.\nK-48   Two drill shoes under one strap.\n\nJessa  /  One trip apiece. I never put in a damage claim."
local scales="RECEIPTS  /  Archaeological Outpost\nK-46   Eight pieces. One weighing.\nK-47   One blue case, three square marks. Release punched closed. Still on the pan.\nK-48   Two weights, first struck through. Ticket under flap.\n\nLoader  /  If that blue case is damaged, I'll eat the hinge."
local offer="K-47   /   Replacement pending\nOld relay. One outer. Collect tomorrow.\n\nThe port will freeze all three consignments unless we can isolate the duplicate. The Ministry pays 25,000 credits for a confirmed hold."
local quote="Toll  /  You have to put something in the space marked 'place of recovery'.\nYou  /  Three times?\nToll  /  They paid for three."
local close="HOLD ACCEPTED   /   K-47, second collection only\nClaims desk 6. Mavren Toll. Original received and paid. Quarry account open.\n\nJessa  /  I just got paid for the first case. Know what that means?\nYou  /  Your papers are in order?\nJessa  /  I've got enough to send another case."

function P.page(site,id,f)
	local rows={}
	local function add(label,dest,change)
		table.insert(rows,{label,dest,change})
	end
	local function back() add("Return to the freight book.","book") end
	local function show(text)
		if f.slip and id~="book" and id~="site" then back() end
		return text,rows
	end
	if id=="site" and not f.slip then
		local opener
		if site=="jessa" then
			opener="Jessa  /  I need you to steal a case of mine.\nYou  /  Who took it?\nJessa  /  Nobody. I watched it leave. Your man at the scales watched it arrive. You can go and kick it."
		elseif site=="loader" then
			opener="Loader  /  Go on. Kick it. That's a solid blue case, paid for, right there on my scales. And here's a carrier I've never met offering to pick it up in Dreshdae tomorrow."
		end
		if opener then
			add(site=="jessa" and "So which one am I stealing?" or "Let me see that order.","offer")
			add("I'll come back.","exit")
			return show(opener)
		end
		add("Leave the circuit.","exit")
		local lead=site=="vossik" and "Vossik  /  Have I sold a blue case? I should certainly hope so."
			or site=="freight" and "One blue case. Receipt paid. A second pickup blinks on the loader's screen."
			or "A blue case under three very expensive little lids. Nobody here wants to talk about the freight."
		return show(lead.."\n\nAsk Jessa Rinn in Dreshdae (1095, -5290) or the Freight Loader at the outpost (-1722, -656) about Papers in Order.")
	elseif id=="offer" and not f.slip and (site=="jessa" or site=="loader") then
		add("Give me the slip. I'll check both ends.","book",{slip="1",guide="desk"})
		add("Leave the slip here.","exit")
		return show((site=="jessa" and "Jessa  /  The one I'm supposed to send tomorrow.\n\n" or "")..offer)
	end
	if not f.slip then return end

	if id=="site" or id=="book" then
		local text
		if f.hold then
			if f.lotJob then add("The Antiquities Trade - Lot 47.","lot")
			else
				add("The Antiquities Trade - hear the offer.","lotOffer")
			end
			add("Read the accepted hold and Jessa's reply.","closed")
			add("Replay Toll's statement.","reply")
			text="K-47   /   Release closed. Second collection stopped.\n"..(f.paid and "25,000 credits paid." or "25,000 credits due. Ask CT-212 about field pay.").."\n\nThe three cases are still together. Malk can try another carrier. Keep the counter on file."
			if f.lotJob then text="K-47   /   Archived evidence. These are the original readings and recorded conversations." end
		else
			text="K-47   /   Replacement pending. One trip already paid.\n\n"..hint(f)
			if f.account then add("File a hold with the port.","target")
			elseif f.rota and f.debit then add("Put the claims examiner on the circuit.","toll") end
		end
		if f.seal then
			if f.tray then add("Open Malk's sorting counter.","counter",{cloth="1"})
			else add("Try the fitted presentation tray.","tray") end
		end
		if f.lift then add(f.relay and "Examine the two seals again." or "Ask Vossik for the inspection lamp.",f.relay and "lamp" or "dealer") end
		add((f.dispatch and "Read again" or "Open").." - Jessa's dispatch book.","dispatch",{dispatch="1"})
		add((f.scales and "Read again" or "Open").." - the outpost scale book.","scales",{scales="1"})
		if f.dispatch and f.scales then add("Set the books side by side.","compare") end
		if not f.hold then add("Directions and marker preference.","route") end
		add("Close the freight book.","exit")
		return show(text)
	elseif id=="route" and not f.hold then
		add("Mark the nearest desk.","book",{guide="desk"})
		add("Follow the field leads when available.","book",{guide="field"})
		add("Remove this marker and leave it off.","book",{guide="off"})
		return show("Jessa 1095, -5290. Loader -1722, -656. Both can work the entire case over the freight link.\n\nField route after both books - relay 852, -5208"..(f.tray and ", then camp 532, -5076" or "")..". Watch for wildlife beyond town. Both desks can call the examiner.\nCurrent setting - "..f.guide)
	elseif id=="dispatch" and f.dispatch then
		add("Ask what else is tied up.","village")
		if f.scales then add("Compare entries.","compare") end
		local detail=f.recovered=="tow" and "\nAnd leave skid seven out of it. We already towed that one home."
			or f.recovered=="trade" and "\nWe traded for a spindle last time. I'm through paying twice." or ""
		return show(dispatch..detail)
	elseif id=="village" then return show(village(f))
	elseif id=="scales" and f.scales then
		if f.dispatch then add("Compare entries.","compare") end
		return show(scales)
	end
	if not f.dispatch or not f.scales then return end

	if id=="compare" then
		add("K-46 - lift the sling.","sling")
		add("K-47 - lift the case and read both dials.","pan",{lift="1"})
		add("K-48 - lift the flap on the struck weight.","boot",{ticket="K48"})
		return show("DISPATCH                     RECEIPT\nK-46   One bundle            Eight offcuts\nK-47   One trip                 Paid, another pending\nK-48   Two shoes             Two readings\n\nJessa  /  What happens if you take it off the scale?")
	elseif id=="sling" then
		add("Compare another release.","compare")
		return show("One lift. Eight pieces rise together. The sling is the package. Eight is the count inside it.")
	elseif id=="boot" then
		add("Compare another release.","compare")
		if f.rota and f.debit and not f.hold then add("Put the two tickets to Toll.","toll") end
		return show("K-48    61 kg  /  ticket 611    STRUCK\n              29 kg  /  ticket 611    ACCEPTED\nSame strap, same two shoes. The loader takes his boot off the pan.\n\nLoader  /  I was holding it steady.\nJessa  /  You weighed eleven kilos more last month.\nLoader  /  I was holding that one steadier.")
	elseif id=="pan" and f.lift then
		add("Ask Vossik about the case.","dealer")
		add("Check the other releases.","compare")
		return show("The pan returns to zero. The ticket stays paid.\n\nThe other dial keeps flashing. K-47. Collection pending at the old relay. No scale ticket. No damage report.\n\nLoader  /  I can take the weight off. I can't take tomorrow off.")
	end
	if not f.lift then return end

	if id=="dealer" then
		add("Tune the relay to the village antenna.","weather")
		add("Try the old shuttle approach.","shuttle")
		add("Select the freight return for K-47.","lamp",{relay="1"})
		return show("Vossik  /  I supplied that teaching box. Also three presentation cases, fitted to nest in a blue outer. An encouraging sign for the local economy.\n\n[He shortens the cord across his stone and measures the empty case instead.]\n\nTake my lamp. The old relay at 852, -5208 has an inspection feed. We can work it from here.")
	elseif id=="weather" or id=="shuttle" then
		add("Tune again.","dealer")
		return show(id=="weather" and "Nemi  /  Sand tomorrow. Ask again tomorrow." or "No shuttle bookings. Somebody has been trying to order tea on this channel.")
	end
	if not f.relay then return end

	if id=="lamp" then
		add((f.face and "Again - " or "").."Compare the faces.","face",{face="1"})
		add((f.light and "Again - " or "").."Put the light behind both tags.","light",{light="1"})
		add((f.edge and "Again - " or "").."Turn both tags over. Sight along the edge.","edge",{edge="1"})
		if f.face and f.light and f.edge then add("What did somebody copy?","test") end
		return show("K-47   /   Old freight relay. One outer. Three inserts. Collection pending.\n\nThe loader holds his receipt to the camera. On the dispatch rack a second tag hangs from a wire. The lamp follows your hand."..(f.forgery and "\n\nTalla taught you to look for the seller's mark on the back." or ""))
	elseif id=="face" or id=="light" or id=="edge" then
		add("Turn the lamp.","lamp")
		if f.face and f.light and f.edge then add("Compare the readings.","test") end
		if id=="face" then return show("Face up. Two Ministry crests, down to a nick in the lower bar. The same small crescent cuts the outer ring on both.") end
		if id=="light" then return show("A hook of light falls on the loader's palm. Behind the hanging tag the whole glare of the lamp vanishes. Even the crescent stays dark.") end
		return show("On the receipt the punch sheared through both faces. On the hanging tag a ridge stands proud of the metal. Its back is smooth.\n\nLoader  /  I punched mine when the case arrived. Last thing I did.")
	elseif id=="test" and f.face and f.light and f.edge then
		add("The Ministry's die.","die")
		add("A second scale reading.","weight")
		add("A release that had already been cancelled.","fit",{seal="cancelled"})
		return show("Same crest. Light through one crescent. A raised copy on the other. What could leave that ridge?")
	elseif id=="die" or id=="weight" then
		add("Try the evidence again.","lamp")
		return show(id=="die" and "The die makes the crest. The loader makes the hole, after delivery. Where did the second crescent come from?" or "A second weighing keeps the first ticket. It doesn't make a new tag. Check K-48 in the book.")
	end
	if not f.seal then return end

	if id=="fit" or id=="tray" then
		add("Set the roll of tent pegs into the tray.","pegs")
		add("Try the rack of drill collars.","collars")
		add("Lower the loose bottom board onto the three stops.","bearing",{tray="board"})
		return show("Vossik  /  They pressed a soft blank against a punched release. The metal rose into the hole. Very nice work. I charge extra for that.\n\n[He turns over a spare presentation tray. Three recesses. Three depths.]\n\nTry the open parcels. The right one will sit flush.")
	elseif id=="pegs" or id=="collars" then
		add("Lift it clear and try again.","tray")
		return show(id=="pegs" and "Two pegs drop in. The third punches a neat hole in the velvet. Vossik quietly writes something down." or "Two collars fit. The third keeps the lip a finger's width off the board.")
	elseif id=="bearing" and f.tray then
		add("Keep the counter on the line.","counter",{cloth="1"})
		if not f.hold then add("Mark the sorting cloth. I'll go in person.","book",{guide="field"}) end
		return show("The board settles level. On the underside, a carrier's tab.\n\nBRIN MALK   /   Sorting cloth   /   532, -5076\n\nBeyond the old relay, northwest of Dreshdae. Watch for wildlife. Dela Henn has the consignment on one skid.")
	end
	if not f.tray then return end

	if id=="counter" and f.cloth then
		add((f.rota and "Review" or "Look").." under the packing list.","list")
		add((f.debit and "Review" or "Look").." behind the price cards.","cards")
		add("Ask Pevra to lay out the three cushions.","cushions")
		add("Ask Dela how many cases she signed for.","carrier")
		if f.account then add("Play Toll's answer.","reply")
		elseif f.rota and f.debit then add("Put the claims examiner on the circuit.","toll") end
		return show("Malk  /  Three last thumbprints. Ajunta Pall. Naga Sadow. Marka Ragnos. I can do you a very good price on Sadow.\n\n[Three clay fragments on wine-red velvet. His hand closes over the first lid when you reach to turn it over.]\n\nThe bottom is included in the price.")
	end
	if not f.cloth then return end
	if id=="cushions" or id=="carrier" then
		add("Back to the lot.","counter")
		if id=="carrier" then return show("Dela  /  One outer, still sealed when I take the chain. Three inserts on the bill. I sign for what crosses the cloth. Whatever happened in the tomb is somebody else's business.") end
		return show("Pevra slides the cushions together. Malk eases them apart.\n\nMalk  /  Leave a little room between them.\nPevra  /  How much?\nMalk  /  About a thousand years.\n\nOne length of fresh packing cord runs under all three.")
	elseif id=="list" then
		add("Match the desk number to the duty return.","rota",{rota="desk6"})
		add("Back to the lot.","counter")
		return show("Claims desk 6 supplied a copy of a cancelled release. The loader's punch time is earlier than the examiner's request. Reason given - replacement of damaged freight.")
	elseif id=="cards" then
		add("Have Vossik open the signed order for the copy.","debit",{debit="toll"})
		add("Back to the lot.","counter")
		return show("Three debits to Brin Malk, all to private account 308. Each buys a different 'place of recovery'.\n\nThe permit calls them teaching samples. No tomb is named anywhere on it.")
	elseif id=="rota" or id=="debit" then
		add("Back to the lot.","counter")
		if f.rota and f.debit and not f.account then add("Call claims desk 6.","toll") end
		if id=="rota" then return show("DUTY RETURN   /   Claims desk 6\nExaminer Mavren Toll. Issued after delivery.\n\nJessa  /  That gives him the key to the drawer. Looking in it is his job. Did he make anything on the side?") end
		return show("Account 308. Mavren Toll. Three names supplied for the cards.\n\nVossik  /  I wrote 'his final touch upon this world'. Three times, as it happens. The places were on Toll's order when it reached me. I never saw the dig.")
	end
	if not f.rota or not f.debit then return end

	if id=="toll" and not f.account then
		add("Show the expensive cases.","price")
		add("Show the duty return alone.","duty")
		if f.ticket then add("Put K-48 beside the two seals. Ask for the common ticket.","challenge",{answer="1"})
		else add("Check the genuine reweigh under K-48's flap.","boot",{ticket="K48"}) end
		return show("Toll  /  A reweigh, that's all. I'll cancel the first reading, put the second through and clear the whole quarry before you ring off. Which number shall I strike?")
	elseif id=="price" or id=="duty" then
		add("Call him back.","toll")
		return show(id=="price" and "Toll  /  You're allowed to put an inexpensive thing in an expensive box.\n\n[Vossik writes that down.]" or "Toll  /  Shall I send you every duty return I've ever signed?\n\nLoader  /  Ask him for one weight ticket instead.")
	elseif id=="challenge" and f.answer then
		add("Why did claims charge for three places on one trip?","reply",{account="three"})
		return show("You  /  K-48. Two readings. One ticket, 611. What ticket is common to both your K-47 readings?\n\n[The examiner searches. You put the three private debits on his screen. The search stops.]")
	end
	if not f.account then return end
	if id=="reply" then
		if not f.hold then add("File a hold with the port.","target") end
		return show(quote.."\n\nRecorded. He sold the names. We still don't know where the pieces came from.")
	elseif id=="closed" and f.hold then return show(close) end
	if f.hold then return end

	if id=="target" then
		add("Hold the blue case on the outpost scales.","yard")
		add("Stop every consignment against the quarry account.","all")
		add("Hold the second collection against K-47 only.","who")
		return show("PORT CONTROL   /   Select what to stop. Review the instruction before transmitting.")
	elseif id=="all" or id=="yard" or id=="wrong" then
		add("Redraft the hold.","target")
		if id=="all" then return show(village(f)) end
		return show(id=="yard" and "Loader  /  Fine. I'll guard my case. Who's stopping the other one?" or "The clerk needs the Ministry signatory. Compare the duty return with the private payee.")
	elseif id=="who" then
		add("Name Brin Malk, seller.","wrong")
		add("Name Mavren Toll, claims desk 6.","preview")
		add("Name Vossik, supplier.","wrong")
		return show("Second K-47 collection only. Which Ministry contact supplied the copied release and took the payments?")
	elseif id=="preview" then
		add("Transmit this hold. Collect 25,000 credits.","closed",{hold="K47:second:toll"})
		add("Change the instruction.","target")
		return show("TO THE PORT   /   Hold the second K-47 collection only. Honour the original. Keep the quarry account open.\n\nExaminer Mavren Toll, desk 6. Attach both seals, duty return, payee and admission. No claim about the dig site.\n\nThe hold stops this release. Malk can still split the lot.")
	end
end

return P
