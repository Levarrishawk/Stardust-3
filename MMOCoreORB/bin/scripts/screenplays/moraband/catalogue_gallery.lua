local E=require("screenplays.moraband.catalogue_edition")
local A=require("screenplays.moraband.catalogue_sources")
local Water=require("screenplays.moraband.waste_water")
local G={}
local visit={
	lords="The apprentice finds the missing bronze under the gilding and turns the stone over for the next person.",
	hands="Eight taps. The apprentice leaves the ninth place free without being asked.",
	questions="The apprentice covers the two headings with one finger. 'Could I have a pencil?'"
}
local function guests(e)
	return visit[e.lead].."\n\n"..(e.placement=="glass" and "Apprentice / Who prepared this?  "..E.byline(e) or
		"Apprentice / How many more did that job? The index opens at "..e.card[1]..".")
end
local function ending(e)
	return (e.reply=="here" and "You / Here." or e.reply=="pass" and "You slide the chit across. The apprentice answers for the shift." or
		"You wait. Kess rests her hand on the crate. The reader folds the chit along the old creases. At last, from the other side of the lid, 'Here.'")..
		"\n\n"..(e.packet.ending=="seal" and "The apprentice takes an enquiry slip. 'Which office opens first?'" or
		"Kess / First light, at the yard. Come early. I'll show you how to count them in.")..
		"\n\nQ6-M / Do you want me to strike out 'empty'?\nKess / Leave it. Somebody might want to sit there."
end
local function inserts(e,add)
	for k in ("CKW"):gmatch(".") do
		add(E.packets[k]..(e.cut:find(k) and " / try it" or " / enquiry chit"),"leaf_"..k)
	end
end
local function leaf(e,k)
	local open=e.cut:find(k)
	local action={C="Slide the leaves apart.",K="Turn the slip over under the lamp.",W="Pour a cup with the outlet open."}
	return (open and action[k] or "Enquiry chit / "..({C="Methods",K="Receiving",W="Conservation"})[k]).."\n\n"..E.insert(e,k,e.cut,e.mode)
end

-- Supplements contain only an approved source identifier and issue date.
local function supplement(e,k)
	local v=e.get("extra_"..k)
	local signed=v~=""
	if k=="water" then
		if not signed then v=e.src.field or "" end
		local plan,caller=v:match("^(%l+)%-(%l+)$")
		if (plan=="pan" or plan=="escort") and (caller=="isha" or caller=="harl") then
			return v,Water.testimony({home=true,plan=plan,caller=caller}).."\nModern crossing only. Ancient users unknown."
		end
	elseif k=="trade" then
		local lot=e.src.lot
		if lot and (not signed or v==e.src.cargo) then
			return e.src.cargo,lot.text..(lot.sketch and "\nAnonymous lamp-bedding sketch. No route." or "\nNo sketch.")
		end
	elseif k=="bane" then
		if not signed then v=e.src.paper end
		local cap=v:sub(5)
		local proof=v:sub(1,4)
		if (proof=="pass" or proof=="edit") and (cap=="reader" or cap=="repair") then
			return v,(proof=="pass" and "Orla Dask / A modern demonstration. Six cuts need not mean six eyewitnesses." or
				"Sula Brell / I kept the word witnesses. I meant copies. I retract it. Handler masked.")..
				"\n"..(cap=="reader" and "A later reader speaks." or "The hall acquired a witness between repairs 31 and 46.")
		end
	else
		local c=A.cards[k]
		if not signed then v=e.src.reports[k] end
		if c and c[5][v] then return v,c[1].." / "..c[2]..". Present custodian / "..c[3]..".\n"..table.concat(c[5][v],"\n") end
	end
end
local function supplementPage(e,id,add)
	local function available(k)
		return not e.get("inventory"):find("|"..k.."|",1,true) and supplement(e,k)~=nil
	end
	if id=="more" or id=="more2" then
		local keys={}
		for _,k in ipairs(A.order) do if available(k) then keys[#keys+1]=k end end
		if available("water") then keys[#keys+1]="water" end
		local first=id=="more" and 1 or 11
		for i=first,math.min(#keys,first+9) do
			local k=keys[i]
			add((e.get("extra_"..k)=="" and "Preview / " or "Filed / ")..(k=="water" and "The Last Water" or A.cards[k][2]),"extra_"..k)
		end
		if #keys>10 then add("Other leaves.",first==1 and "more2" or "more") end
		return "First edition / "..e.date..". Later work is dated separately. The first impression and appendix stay as bound."..(#keys==0 and "\n\nNo later reports are ready." or "")
	end
	local k=id:match("^extra_(%l+)$")
	if k and available(k) then
		local version,line=supplement(e,k)
		local pending=e.get("extra_"..k)==""
		if pending then add("Append exactly this public leaf.","extra_"..k,{append=k,version=version}) end
		add("Return to supplements.","more")
		return (pending and "Proposed supplement" or "Supplement / "..e.get("date_"..k)).."\n"..line
	end
end

-- Optional return drawers reuse the field register's decision checks.
local drawers={
	{"cargo","Nothing to Declare","Tip the scale. The lightest case tips first when the weight shifts inside."},
	{"sky","The Sky Beneath His Feet","Use Bray's lower notch. The third point slips into alignment."},
	{"roost","A Bad Place to Stop","Hold a fixed pin against the moving shadow. The pin stays put."},
	{"lesson","The Master's Place","Sight along the examiner's rail. The last seat disappears."},
	{"circuit","The Long Way Round","Roll the hammer. The handle rises once each turn."},
	{"pin","A Pin Short","Weigh the hollow spare against the survey pin. One side falls."},
	{"forgery","An Excellent Forgery","Turn the copy until the maker's print catches the light. ","Repository","credit","donor","Leave the donor credit in place.","Leave the donor unnamed."},
	{"courtesy","Professional Courtesy","Lift the panel. ","Repository","panel","joint","Both readings share the light.","Read each on its own."},
	{"receiving","The Man in Receiving","Turn up the authorised receipt. ","Repository","mettReceipt","face","One face only.","Both faces are authorised."},
	{"disposal","Pending Disposal","Look beneath the stool. ","Repository","escort","mount","The fitted mount takes its weight.","Use the handling rule."},
	{"expedition","The Previous Expedition","Check the claim drawer. ","Repository","claims","sealed","Leave it sealed.","Read numbers only."},
	{"watch","First Watch","Count six counters. ","XoXaan","watchDuty","ves","Stand where Ves stood.","Take the visitor's position."},
	{"sling","A Dry Run","Unfold the practice sling and follow the folded edge through the buckle."},
	{"pack","This End Up","Balance the certified load. The runner sits level."},
	{"vigil","A Place in the Queue","Leave a space in the queue. ","Reliquary","delivered","quiet","Let the delivery pass quietly.","One parcel fits the gap."},
	{"ground","Dead Ground","Set the glass off centre. The near lip comes into view."},
	{"yield","I Yield","Leave the challenge closed. ","Hord","departed","bow","A bow marks the end.","Follow the departing steps."},
	{"empty","An Empty Sky","Follow the exit after the last showing. ","Sadow","left","stair","Use the stair.","Take the passage."},
	{"trays","After You","Give way on the landing. The loaded tray passes first."},
	{"floor","Something Beneath the Floor","Isolate both guides. Pat's three meters hold steady."}
}
function G.drawers(p)
	local flags=MorabandAwards:discoveries(p)
	local list={}
	for _,x in ipairs(drawers) do
		if flags[x[1]] then
			local note=x[4] and (readScreenPlayData(p,"Moraband"..x[4],x[5])==x[6] and x[7] or x[8]) or ""
			list[#list+1]={x[1],x[2],x[3]..note}
		end
	end
	return list
end

local function tour(e,id,add)
	if id=="street" then
		add("Turn the exhibit.","reverse")
		add("Try the current supplements.","more")
		inserts(e,add)
		return "First edition / "..e.date.."\n"..E.plate(e,e.lead).."\n\n"..guests(e)
	elseif id=="reverse" then
		return E.exercise(e).."\n\n"..E.labels[e.heading].." / "..E.contact(e)
	elseif id=="aid" then
		add("Lord / entrance case","street")
		add("Work / road repairs","pavers")
		add("Place / "..e.card[2],"reverse")
		add("47-B / "..e.card[1],"teacher")
		inserts(e,add)
		add("Consult dated supplements.","more")
		return "For pavers, try road repairs.\n\nPublished / "..E.namesOf(e.cut,true).."\nAppendix headings / "..E.namesOf(e.cut,false)
	elseif id=="teacher" then return E.byline(e).."\n\n"..E.exercise(e)
	elseif id=="pavers" then
		add("Find the next occupation.","teacher")
		return E.labels[e.heading].." / "..E.contact(e).."\n\nSee also "..e.card[1].."."
	elseif id:match("^book%d$") then
		local n=tonumber(id:sub(-1))
		local k=("CKW"):sub(n-2,n-2)
		add("Next visitor.", "book"..(n%5+1))
		local comments={C="Two leaves. Exactly the same nick.",K="I finally know which side of the counter to ask on.",W="My daughter poured the cup three times."}
		return "Visitors' book / "..n.." of 5\n\n"..(n==1 and visit[e.lead] or n==2 and
			(e.placement=="glass" and "I looked for the hands before I read the place." or "Found the credit on card 47-B. Look how many jobs it takes.") or
			e.cut:find(k) and comments[k] or "I took a "..E.packets[k].." enquiry slip. "..E.short(e,k))
	elseif id=="discover" or id=="discover2" then
		local start=id=="discover" and 1 or 11
		for i=start,math.min(start+9,#e.sides) do
			local item=e.sides[i]
			add(item[2],"small_"..item[1])
		end
		if #e.sides>10 then add("Other drawers.",start==1 and "discover2" or "discover") end
		return "Small discoveries / "..#e.sides.." of 20. Try a field exercise again. No parcel needed."
	elseif id:match("^small_") then
		for _,item in ipairs(e.sides) do
			if id=="small_"..item[1] then add("Back to the drawers.","discover") return item[3] end
		end
	elseif id=="practice" then
		for _,k in ipairs(E.order) do add(E.names[k],"try_"..k) end
		return "REHEARSAL / Choose another entrance. The published inserts and credits remain in force."
	elseif id:match("^try_") then
		local k=id:sub(5)
		add("Try another opening.","practice")
		return "REHEARSAL / "..E.names[k].."\n"..E.plate(e,k).."\n\n"..visit[k]
	end
	return supplementPage(e,id,add)
end
function G.page(f,id,add)
	local e=f.ed
	local ref="Edition 47-B / "..e.date.." / "..E.names[e.lead]
	if id=="ending" and f.opened then
		add("Collect The Valley on Foot.","parcel",{claim=true})
		add("Leave the parcel with CT-212.","exit")
		return ending(e).."\n\nChronicler of Moraband / The Dead Remember. CT-212 holds your miniature."
	elseif id=="edition" and f.opened then
		add("Enter from the street.","street")
		add("Open the finding aid.","aid")
		add("Read the visitors' book.","book1")
		add("Look in the small drawers.","discover")
		add("Later reports and supplements.","more")
		add("Try another opening in private.","practice")
		add("Remember the last answer.","memory")
		if not e.issued then add("Collect The Valley on Foot.","parcel",{claim=true}) end
		return ref.."\n\nThe empty crate lies on its side. Someone has put a cushion on it. Under the lid a new hand has written, 'For pavers, try road repairs.'\n\n"..e.fees
	elseif id=="parcel" and f.opened then return e.issued and "The Valley on Foot / Issued once. Set it out at home." or "CT-212 still holds the miniature. Make room and try again."
	elseif id=="memory" and f.opened then return ending(e)
	elseif id:match("^leaf_%u$") then
		if not f.opened then add("Let the apprentice follow the chit.","roll",{reader=true}) end
		return leaf(e,id:sub(-1))
	elseif f.opened then return tour(e,id,add)
	elseif id=="receipt" or id=="edition" then
		add("Open now.","open")
		add("I'll come back.","exit")
		if e.reader then add("Return to Kess.","roll") elseif e.modeOpen then add("Resume the reading.","reader") end
		add("Route and marker.","route")
		return ref.."\nThe binding is dry. "..e.fees.."\n\nThe first reader has yet to answer. The last 25,000 credits and honours follow the reading."
	elseif id=="open" then
		add("Invite Eleth to open the doors.","reader",{welcome="formal"})
		add("Go straight to the reader.","reader",{welcome="direct"})
		add("Use a quiet written opening.","reader",{welcome="quiet"})
		return "A quarry apprentice waits with a work chit folded into quarters."
	elseif id=="reader" and e.modeOpen then
		add("Let the apprentice work the case.","visit")
		local intro={formal="Eleth / On behalf of the Ministry, I declare... Excuse me. Apparently I have to sign for a crate.",quiet="In writing / The doors are open. Eleth leaves to sign for a crate.",direct="The dignitaries have left."}
		return intro[e.modeOpen].."\n\nApprentice / Which tomb did the pavers live in?\nYou / Why would they have lived in a tomb?\nApprentice / Because when I asked for them, that was the only list anybody had."
	elseif id=="visit" and e.modeOpen then
		inserts(e,add)
		return guests(e).."\n\nThe apprentice reaches for the first leaf."
	elseif id=="roll" and e.reader then
		for _,k in ipairs({"here","pass","wait"}) do add(E.endings[k],"ending",{reply=k}) end
		return "Road repairs / "..E.contact(e).."\n\nKess taps the travelling crate eight times. One space remains."
	end
end
return G
