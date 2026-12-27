-- Ilin's two parallel readings. The front sheet changes the introduction, never the evidence.
local T={key="tongue",title="The Conqueror's Tongue"}
local band="D  /  To Ajunta Pall, our lord, the six hearths gave their doors."
local order="E  /  Put out the six hearths. Pay Ruva of the split roof by the face."
local result="Six local families were evicted. Their doors went to the lord. The dedication calls it a gift. It tells us nothing about their consent."
local note="Ruva's account, in the margin  /  One small house. Paid by Vadr, of the arriving company."
T.plates={
	D={"Take the entire band, including both ends.","Copy only the name.",
		"The name fits on the slip. The open palm, the plural and half the sentence are still on the stone. Ilin needs the ends too.",
		band.."\n\nA fresh plural cut joins six hearth marks. An open palm sits beneath the lord's name. In the older kiln register, the same six marks collect water on Kiln Row before the first entry for the offworld arrivals. Keep the full band and its reading direction."},
	E={"Tilt down to include the ruled destination column.","Light the damaged verb alone.",
		"More light shows only where the surface flaked. The intact column at the edge might tell us what the verb did.",
		order.."\n\nThe verb has lost a stroke. Below it, the sign for people is repeated six times. Six lines run from Kiln Row to the east bank. Ruva's rate is complete. Her mark is a roof split down the middle."}
}

function T.read(f)
	f.dedication=f.street and f.photoD
	f.workOrder=f.street and f.photoE
	f.texts=f.dedication and f.workOrder
	f.recipient=f.texts and f.recipient=="lord"
	f.moved=f.texts and f.moved=="families"
	f.transfer=f.recipient and f.moved
	f.translation=f.transfer and (f.translation=="dedication" or f.translation=="order") and f.translation
end

function T.progress(f)
	if f.translation then return "Filed. "..(f.translation=="order" and "Foreman's order" or "Dedication").." first. Both readings retained." end
	if not f.texts then
		if f.dedication then return "Band saved. Follow the near spur from D to E for the order." end
		if f.workOrder then return "Order saved. Return to D at the foot of the first stair." end
		return "From C descend to the near abutment D. Take the short spur to E and return. Either order works."
	end
	if f.transfer then return "Both readings checked. Choose the opening and file with Ilin." end
	return (f.recipient and "Recipient identified." or "Whose palm?").."  /  "..(f.moved and "Transfer identified." or "What was put out?")
end

local function reading(which)
	return (which=="order" and order.."\n"..band or band.."\n"..order).."\n\n"..result
end

function T.page(id,f,add,photos)
	if id=="tongue" then
		if f.translation then add("Hear Ilin read my translation.","tFiled")
		elseif f.texts then add(f.transfer and "Choose the first line." or "Resume the side-by-side comparison.",f.transfer and "tEdit" or "tTable") end
		photos("DE")
		return "The Conqueror's Tongue   /   7,500 credits\n\nIlin / I sent the first line off as a gift. A generous one. Then Pat took the camera round the back of the stone. I'd like my letter back.\n\n"..T.progress(f)
	end
	if not f.texts then return end
	if id=="tFiled" and f.translation then
		add("Read the small hand in the margin.","tMargin")
		add("Hear the other opening without changing my copy.","tAlternate")
		if not f.reuse then add("Open Pat's folder.","swords") end
		return "Ilin reads your two slips aloud.\n\n"..reading(f.translation).."\n\nIlin / Six separate water issues the morning the newcomers landed. By the next issue every one of those bowls was on the other bank."
	elseif id=="tAlternate" and f.translation then
		add("Return to the filed translation.","tFiled")
		return "Ilin turns the slips over on her desk.\n\n"..reading(f.translation=="order" and "dedication" or "order").."\n\nIlin / It's a different letter if I start with the other line."
	elseif id=="tMargin" and f.translation then
		return note.."\n\nOmor / A house? At that rate she'd scarcely have dressed a single doorstone.\n\nIlin / That's all the space he bought. She put the whole job in the margin."
	end
	if f.translation then return end
	if id=="tTable" then
		if not f.recipient then add("Compare the palm with Ilin's bowl slip.","tPalm") end
		if not f.moved then add("Match the damaged instruction.","tVerb") end
		if f.transfer then add("Lay out both readings.","tEdit") end
		add("Recheck the kiln register.","detailD")
		add("Recheck the destination column.","detailE")
		return "Ilin lays the two impressions side by side.\n\n"..band.."\n"..order.."\n\n"..T.progress(f).."\n\nIlin / I first read it as six fires to be put out. Show me where I went wrong."
	elseif (id=="tPalm" or id=="tGiver" or id=="tMason") and not f.recipient then
		add("The lord received the doors.","tReceived","recipient","lord")
		add("The six households received them.","tGiver")
		add("The open palm is Ruva's request for pay.","tMason")
		add("Have Ilin line up the hands.","tPalmHint")
		local help=id=="tGiver" and "Ilin / The hearth marks are behind the doors. The palm is under the other name." or
			id=="tMason" and "Ilin / Look at the roof on the pay line. Ruva signs with that split roof, even when there's a hand free." or
			"Child's note  /  Give the bowl to my brother. The palm is below 'brother'.\nD  /  Give the doors to our lord. The palm is below 'lord'."
		return help.."\n\n"..band.."\n\nWhich way did the doors travel?"
	elseif id=="tPalmHint" and not f.recipient then
		add("Put the lord in the brother's place. He receives the doors.","tReceived","recipient","lord")
		return "Ilin / Here's the brother with the bowl in his hands. Cover the bowl with the door, and slide the lord's name into the same space."
	elseif id=="tReceived" and f.recipient then
		add("Return to both slips.","tTable")
		return "Ilin / The doors went to Pall. The six households are on the giving side of that sentence. I can translate the direction of a gift. Whether anyone volunteered is another question."
	elseif (id=="tVerb" or id=="tFires" or id=="tStores") and not f.moved then
		add("Lamp order. Extinguish six fires.","tFires")
		add("Store issue. Empty six bins.","tStores")
		add("Household transfer. Evict six families.","tEvicted","moved","families")
		add("Ask Ilin to cover the damaged word.","tVerbHint")
		local help=id=="tFires" and "Ilin / Which quay would you send the flames to? Every hearth has a destination." or
			id=="tStores" and "Ilin / The storekeeper wants a dry weight. Can you see one? The repeating sign here is a person." or order
		return help.."\n\nE  /  People, six lines, east bank.\nLamp  /  Wick and hour.\nStore  /  Weight and bin.\nTransfer  /  People and a new address.\n\nWhich instruction fits the surviving columns?"
	elseif id=="tVerbHint" and not f.moved then
		add("Match people and destination. The families were put out.","tEvicted","moved","families")
		return "Six marks on the water issues before the offworlders arrived. Six of the same marks assigned to the east bank. Only a household transfer carries both a person and an address."
	elseif id=="tEvicted" and f.moved then
		add("Return to both slips.","tTable")
		return "Ilin crosses out 'extinguish'. 'Put the households out. Then pay one of them to dress the very stones you've taken. I had the wrong sense of it.'"
	end
	if not f.transfer then return end
	if id=="tEdit" then
		add("Lead with the dedication. Keep the order alongside.","tPublic")
		add("Lead with the order. Keep the dedication alongside.","tOrder")
		return result.."\n\nIlin / The first line is the one they'll quote. Ruva's name stays in either version. Which do you want me to read first?"
	elseif id=="tPublic" or id=="tOrder" then
		local which=id=="tOrder" and "order" or "dedication"
		add("File both slips in this order. Receive 7,500 credits.","tFiled","translation",which)
		add("Try the other opening.","tEdit")
		return "Reading copy  /  "..reading(which).."\n\nIlin waits for your approval."
	end
end

function T.apply(id,f,action,value,save)
	if not f.texts or f.translation then return false end
	if action=="recipient" and not f.recipient and value=="lord" then
		save(action,value)
	elseif action=="moved" and not f.moved and value=="families" then
		save(action,value)
	elseif action=="translation" and f.transfer and
		((id=="tPublic" and value=="dedication") or (id=="tOrder" and value=="order")) then
		save(action,value)
	else return false end
	return true
end
return T
