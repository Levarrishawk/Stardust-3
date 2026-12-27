-- The field circuit joins the two ledgers. Observations stay local to the
-- equipment. Comparing and signing the finished sheets can be done anywhere.
local G=require("screenplays.moraband.reliquary_gift")
local K=require("screenplays.moraband.reliquary_share")
local Door=require("screenplays.moraband.reliquary_door")
local Owner=require("screenplays.moraband.reliquary_owner")
local W={}
local paths={
	archive="04 - 03 - 02 - 01",liner="05 - 04 - 03 - 02 - 01",model="06 - 10 - 09 - 07 - 02 - 01",
	dues="07 - 02 - 01",store="08 - 07 - 02 - 01",scale="09 - 07 - 02 - 01",frame="10 - 09 - 07 - 02 - 01"
}
local hints={
	archive="Lower the lamp to the cut and follow the stroke. Move all six prows past the chain. Check the number against the dedication.",
	liner="Turn the drawing. Use the lamp to trace the join through the corner. Copy the outer profile.",
	model="Try each pin. Return to the aisle between tests, turn the drum towards the wall and ask Tavi about the key.",
	dues="Slide the rule over the tally. Read the broken shallow cut before the deep one.",
	store="Copy three lids and the torn strip. Match the cut through the sign. From 07 or 09 take the store passage to 08.",
	scale="Weigh both loads. Zero the empty carrier. Try three parcels and then a fourth. Q6-M can show the comparison.",
	frame="Test the raised face. Turn the reversed copy over and match the clipped corner. Keep the fit on your field sheet."
}

function W.exit(k) return paths[k] end
function W.valid(k,f,flag,value,page)
	if flag=="frameSide" then
		return k=="frame" and ((page=="wFrame" and value=="raised") or ((page=="wFrame" or page=="wRaised") and value=="reverse"))
	end
	if flag=="frameFit" then return k=="frame" and page=="wReverse" and f.frameSide=="reverse" end
	return G.valid(k,f,flag,value,page) or K.valid(k,f,flag,value,page)
end

local function missing(f,rows)
	local list={}
	for _,v in ipairs(rows) do if not f[v[1]] then list[#list+1]=v[2] end end
	return table.concat(list,", ")
end
local right={{"harbour","04 records"},{"liner","05 liner"},{"mount","06 mount"}}
local left={{"allowance","07 dues"},{"cases","08 broken store"},{"balance","09 balance"}}
local function entry(f,rows,filed)
	if filed then return "filed" end
	local list=missing(f,rows)
	if list=="" then return f.paired and "call Sera to compare" or "observations saved" end
	return list
end
function W.status(f)
	if f.returned then return Owner.status(f) end
	if f.bothLedgers then return Door.status(f) end
	return "Right / "..entry(f,right,f.exchange).."\nLeft / "..entry(f,left,f.shortfall)
end

local function route(f)
	if f.allowance and f.balance and not f.cases then return "The direct passage misses 08. Enter the broken store from 07 or 09." end
	if f.exchange then return "From 06 cross 10 to 09 or go left from 02 to 07. Stop in 08 between them." end
	if f.shortfall then return "From 09 cross 10 to 06 or turn right in 02 and go through 03 to 04." end
	return "From 02 take 03 to the shelves in 04 or turn left to 07. Either ledger can come first."
end

function W.open(k,f,add)
	if paths[k] then
		G.site(k,f,add)
		K.site(k,f,add)
		if k=="frame" then add("Inspect the rear frame.","wFrame") end
	end
	if k=="tavi" and f.shortfall and not f.reply then add("Answer Tavi about the iron tongue.","sTavi") end
end
local greetings={
	archive="04 / A shelf of slotted tablets. The field lamp hinges down until it almost touches the copies.",
	liner="05 / A long case stands open between two rows of chests. A drawing of the liner hangs over one end.",
	model="06 / Six pins project from a drum on the field table. The little bell has a tongue you can move.",
	dues="07 / Beneath a broken altar the expedition has laid out an allowance rule and a copy of a tally.",
	store="08 / The rockfall has split the last of the cases. The field sheets are clear of the loose stone.",
	scale="09 / Between the two stands a field balance sways under the weight of an empty carrier.",
	frame="10 / A second seal looks down on the plinth. From here you can reach both wings."
}
function W.greeting(k) return greetings[k] end
function W.hint(k,f)
	if f.bothLedgers then return W.status(f) end
	if paths[k] then return hints[k] end
	if f.paired then return W.status(f).."\n"..route(f) end
end

local function field(k,id,f,add,look)
	if id=="ledgers" then
		add("A Willing Gift - harbour sheet.","gNotes")
		add("The Keeper's Share - metal sheet.","sNotes")
		if G.ready(f) and not f.exchange then add("Show Sera the harbour log.","gCompare") end
		if K.ready(f) and not f.shortfall then add("Trace the fourth parcel with Sera.","sCompare") end
		if f.shortfall then
			add("My private margin.","sPrivate")
			add(f.reply and "Review Tavi's question." or "Take Tavi's call.","sTavi")
		end
		if k=="frame" then add("Examine the rear workboard.","wFrame") end
		if f.frameFit then add("Review the frame fit.","wFit") end
		if f.bothLedgers then
			Door.open(f,add)
			return "Both ledgers filed. One bell in two entries, four parcels of bronze.\n"..W.status(f)
		end
		return W.status(f).."\n"..(f.paired and route(f) or "Record observations in either wing. Sera opens both ledgers after you file the inventory in The Empty Pedestals.")
	end
	if id=="gNotes" then
		G.site(k,f,add)
		if G.ready(f) then add(f.exchange and "Read the filed account." or "Arrange the harbour events.",f.exchange and "gFiled" or "gCompare") end
		return "A Willing Gift / "..entry(f,right,f.exchange)
			..(f.harbour and "\nFreely given. Chain held up until both pieces received. Six boats." or "")
			..(f.liner and "\nOne bronze mouth, one iron stain, one repaired case." or "")
			..(f.mount and "\nBoth marks face the aisle. The tongue hangs out of reach." or "")
	end
	if id=="sNotes" then
		K.site(k,f,add)
		if K.ready(f) then add(f.shortfall and "Read the filed finding." or "Compare the delivery mark.",f.shortfall and "sFiled" or "sCompare") end
		return "The Keeper's Share / "..entry(f,left,f.shortfall)
			..(f.allowance and "\nWreck cut over a named accession. A quarter to the keeper." or "")
			..(f.cases and "\nFour lots. Three state marks, one household." or "\nReach the broken store in 08 from 07 or 09.")
			..(f.balance and "\nTwelve bronze. Nine to the furnace. Three short." or "")
	end
	if id=="wFit" and f.frameFit then
		Door.open(f,add)
		return "Rear rubbing / The reversed face fits the clipped corner. Your sheet keeps its size and orientation. "..(f.bothLedgers and "The issue strip reads 'Fit the face. Issue one skin. Return through the great door.'" or "Sera will need the two accounts before she can compare the seals.")
	end
	if k~="frame" then return end
	if id=="wFrame" then
		add("Try the raised face.","wRaised","frameSide","raised")
		add("Turn the reversed relief over.","wReverse","frameSide","reverse")
		local side=f.frameSide=="raised" and " The raised face is up." or f.frameSide=="reverse" and " The reversed face is in place." or ""
		return "The rear plinth carries a second seal. On a Ministry board beside it, two loose copies lie by a shallow recess with one corner clipped. The passages lead to 09 and 06."..side
	end
	if id=="wRaised" then
		add("Try the other face.","wReverse","frameSide","reverse")
		return "The raised face sits proud of the guide. Light shows all the way round."
	end
	if id=="wReverse" then
		look("Key the clipped corner and trace it.","wFit","frameFit")
		return "This one drops flat when you turn it over. Catch the short edge of the frame against the guide."
	end
end

function W.page(p,k,id,f,add)
	local function look(label,dest,flag)
		if f[flag] then add(label,dest) else add(label,dest,flag) end
	end
	local body=field(k,id,f,add,look) or G.page(p,k,id,f,add,look) or K.page(k,id,f,add,look)
	if id=="gRead" or id=="gProfile" or id=="gCustom" then
		if G.ready(f) and not f.exchange then add("Call Sera about the harbour.","gCompare") end
	elseif id=="sDues" or id=="sCases" or id=="sBalanced" then
		if K.ready(f) and not f.shortfall then add("Call Sera about the missing parcel.","sCompare") end
	elseif id=="gFiled" or id=="sFiled" then
		Door.open(f,add)
		add(f.bothLedgers and "Review the two ledgers." or "Check the route to the other wing.","ledgers")
	end
	return body
end
return W
