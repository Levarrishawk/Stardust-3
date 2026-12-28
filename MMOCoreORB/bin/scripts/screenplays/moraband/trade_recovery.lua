local R=require("screenplays.moraband.trade_posts")
local A={}
A.labels={buy="Vossik's credit",bluff="An ordinary return",stop="Intercept the escort"}
A.after={
	buy="Vossik crosses out Malk's debt. The nine counters vanish into his pocket.\n\nVossik  /  I'll give you something for the case. In instalments.",
	bluff="You tell Dela whose voice was on the circuit.\n\nDela  /  I know. I had to listen to you for half an hour. I'll swear to my contract and nothing else.",
	stop="Dela drops the chain into your hand. The escort opens the brass box. Two slabs of ballast and three very expensive names."
}
local function valid(v,choices) return choices[v] and v end
local steps={mats=true,sled=true,signal=true,clear=true,barrier=true,latched=true,trace=true}
local calls={closed=true,punch=true,outer=true}

function A.read(get,f)
	if f.method=="buy" then
		local bid=get("bid")
		f.bid=bid and bid:match("^[01][01][01][01][01][01]$") or "000000"
		f.ready=f.bid=="111000" and get("readback")=="buy"
	elseif f.method=="bluff" then
		f.call=valid(get("call"),calls)
		f.ready=f.call=="outer" and get("readback")=="bluff"
	else
		f.stop=valid(get("stop"),steps)
		f.ready=f.stop=="trace" and get("readback")=="stop"
	end
end

function A.summary(f)
	local text="Pall, Sadow, Ragnos. Ragnos has a buyer waiting. Keep the three together.\n\n"
	if f.method=="stop" then
		return text..(f.stop and "Handoff F  /  456, -4940. Use the weigh post in person. You can latch the barrier without a fight." or "Examine the sled mats at the sorting cloth in person, 532, -5076. Watch for wildlife.")
	end
	return text.."You can change approaches until Dela releases the case. Only the final handover spends Vossik's credit or puts a call on the record."
end

local items={{"Carriage",6},{"Blue outer",1},{"Return of empty cases",2},{"Pall card",1},{"Sadow card",1},{"Ragnos card",1}}
local function buy(id,f,add)
	if id=="lotWork" or id=="lotBid" then
		local sum=0
		for i,row in ipairs(items) do
			local on=f.bid:sub(i,i)=="1"
			if on then sum=sum+row[2] end
			add((on and "Remove " or "Add ")..row[1].."  /  "..row[2],"lotBid",
				{bid=f.bid:sub(1,i-1)..(on and "0" or "1")..f.bid:sub(i+1),readback="-"})
		end
		local note
		if sum>9 then note="Over budget. Malk can keep his cards."
		elseif f.bid:sub(1,1)=="0" then note="Freight outstanding. The load cannot move."
		elseif f.bid:sub(2,2)=="0" then note="Carriage covered. The outer stays with Malk."
		elseif f.bid:sub(3,3)=="0" then note="The carrier still has a lien on the inserts."
		else
			note="The balance covers the entire load. No names included."
			add("Have Dela read back the endorsement.","lotBond",{readback="buy"})
		end
		add("Try bidding on individual lots instead.","lotRetail")
		add("Who owns the outer case?","lotLien")
		return "ENDORSED CREDIT   /   "..sum.." of 9 counters offered\n"..note.."\n\nVossik  /  He owed me for those cases. Nine counters. Spend them carefully. You pay nothing yourself."
	elseif id=="lotRetail" then
		add("Offer four each for Pall and Sadow.","lotTwo")
		add("Read the carrier's account.","lotLien")
		return "Pall 4    Sadow 4    Ragnos 4\nMalk is happy to split the lot. Try a bid without committing."
	elseif id=="lotTwo" then
		add("Turn over the tray.","lotLien")
		return "One counter left. Malk reaches for Ragnos. Vossik stops your hand.\n\nVossik  /  You're bidding against three different men. Try bidding against me."
	elseif id=="lotLien" then
		add("Bid for the secured consignment.","lotBid")
		return "Malk signed his load over as security when he couldn't pay for the cases. With the port hold in force, Dela can release the whole lot to a creditor who covers carriage, the outer and the empty-case lien. The three pedigrees are optional."
	elseif id=="lotBond" and f.ready then
		add("Settle all nine counters. Take the case and price sheet.","lotTaken",{transfer="price"})
		add("Revise the bid.","lotBid",{readback="-"})
		return "Dela  /  Vossik's endorsement checks out. Six for carriage, one for the outer, two for return of the empties. One outer and all contents. Malk keeps the loose cards. Once I accept, the debt is gone."
	end
end

local function bluff(id,f,add)
	if id=="lotWork" then
		if f.ready then
			add("Confirm in front of the loader. Take the entire return.","lotTaken",{transfer="instruction"})
			return "Dela reads the instruction into the recorder.\n\nClaims desk 6   /   Upon closure return the entire sealed consignment to the receiving office. No part deliveries.\n\nThe loader opens the return bay. The instruction stays on file. Dela has given no statement."
		elseif f.call=="punch" then
			add("Send Ragnos now.","lotSplit")
			add("One outer with three inserts. Return the whole load.","lotWork",{call="outer",readback="bluff"})
			return "Dela  /  I can turn Ragnos round now. The others can come on the next lift. How many am I signing back?"
		elseif f.call=="closed" then
			add("Strike the second weight.","lotStrike")
			add("Neither. The original was punched on receipt.","lotWork",{call="punch"})
			add("Look at K-48 and the light test.","lotRecall")
			return "Dela  /  Closed? Which scale reading do you want me to strike?"
		end
		add("Announce an Inquisitorial seizure.","lotSecure")
		add("Threaten a loading fine.","lotFine")
		add("Request a routine return of a closed consignment.","lotWork",{call="closed"})
		return "Dela  /  Freight circuit. If this is another complaint about the queue, take a number."
	end
	local reply={
		lotSecure="Dela  /  Fine. Call back on a secure circuit. I'll park the sled.",
		lotFine="Dela  /  I'll need the appeal form. Do you want your name on it?",
		lotStrike="Dela  /  Give me the number on that second ticket. I'll wait.\n\nThere isn't one.",
		lotSplit="The loader cuts your microphone. Once the seal is broken, the other two cases are gone.",
		lotRecall="K-48 has two weights on ticket 611. K-47 has one paid receipt. The loader punched straight through it. Only the imitation has a solid crescent."
	}
	if reply[id] then
		add("Return to the call.","lotWork")
		return reply[id]
	end
end

local function stop(site,id,f,add)
	if not f.stop then
		if not R.camp(site) then return "Read the mats at the sorting cloth in person. Camp E, 532, -5076. The picture from here cuts off at the runners." end
		add("Check the felt against Vossik's inserts.","lotWork",{stop="mats"})
		return "An advance rider passes. Two guards follow a brass box. A low sled rattles at the rear. The brass box left two deep grooves. Three small sets of dents show through the sled's felt."
	end
	if not R.field(site) then
		return "Three impressions. A perfect match. Malk put the names in the brass box and the clay on the low sled.\n\nGo 156 metres northwest of the sorting cloth. Examine the weigh post at 456, -4940. You can change approaches until release."
	end
	if id=="lotBox" or id=="lotEarly" or id=="lotWait" then
		add("Return to cover at the post.","lotWork")
		if id=="lotBox" then return "The lid rattles open. Three loose name cards and a slab of ballast. You can reposition." end
		if id=="lotWait" then return "The challenge needs a clear post and a free escort. Use the latch or try again from cover." end
		return "Wrong side of the post. Dela backs the sled off the pad. Try the pass again."
	end
	if f.stop=="mats" then
		add("Watch the brass strongbox.","lotBox")
		add("Pick out the low sled.","lotWork",{stop="sled"})
		return "Two high posts frame the approach. The rider waves through the brass box and its escort. The other vehicle has an ordinary freight chain."
	elseif f.stop=="sled" then
		add("Signal Dela to stop on the pad.","lotWork",{stop="signal"})
		add("Drop the barrier immediately.","lotEarly")
		return "The rider passes the first post. Dela is watching your hand."
	elseif f.stop=="signal" then
		add("Drop the barrier.","lotEarly",{stop="sled"})
		add("Wait for the rear runner to clear the post.","lotWork",{stop="clear"})
		return "The sled noses up to the pad. Its rear runner is still on Malk's side of the line."
	elseif f.stop=="clear" then
		add("Drop the freight barrier between sled and escort.","lotWork",{stop="barrier"})
		return "Both runners clear. The escort has turned back. The space between the sled and the guards is empty."
	elseif f.stop=="barrier" then
		add("Latch it. Have the loader read the hold aloud.","lotWork",{stop="latched"})
		if f.canFight then add("Challenge both hired guards in combat (levels 19 and 24).","lotFight") end
		return "The barrier falls. The two guards want the sled back. The speaker reaches both sides. They have no contract to fight the port."..(f.canFight and "\n\nA challenge starts real combat. Stay near the post and defeat both guards yourself." or "\n\nThe challenge is unavailable. The latch still works.")
	elseif f.stop=="latched" then
		add("Match all three latches and trace the felt.","lotWork",{stop="trace",readback="stop"})
		return (f.fought and "The hired guards are down." or "The loader reads out the hold. Nobody wants a fight over a box of names.").."\n\nDela unhooks the chain. Three latches line up with three sets of marks. Press a tracing before the felt springs back."
	elseif f.ready then
		add("Acknowledge the intact handover. Keep the tracing.","lotTaken",{transfer="felt"})
		return "Dela  /  Three inserts. One unbroken closure. If you take this off my hands I'm going back for the drawbar."
	end
end

function A.page(site,id,f,add)
	if id=="lotRoutes" then
		for _,key in ipairs({"buy","bluff","stop"}) do
			add(A.labels[key]..(key==f.method and " - resume" or ""),"lotWork",key~=f.method and
				{method=key,bid="000000",call="-",stop="-",readback="-",fought="-"} or nil)
		end
		return "BUY   /   Vossik's credit. Obtain the price sheet.\nBLUFF   /   Call in a routine return. Record the instruction.\nINTERCEPT   /   Go to camp and handoff. Take a felt tracing. Wildlife and optional combat.\n\nChanging plans discards unfinished preparations. No personal funds are at risk."
	end
	if f.method=="buy" then return buy(id,f,add) end
	if f.method=="bluff" then return bluff(id,f,add) end
	if f.method=="stop" then return stop(site,id,f,add) end
end
return A
