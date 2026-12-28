-- The Last Catalogue. One personally signed edition. Proofs below the first
-- signature can be revised without editing the correction or a source report.
local A=require("screenplays.moraband.catalogue_sources")
local Entries=require("screenplays.moraband.catalogue_entries")
local E={}
E.names={lords="The Valley of the Lords",hands="In Many Hands",questions="Open Questions"}
E.order={"lords","hands","questions"}
E.cuts={"C","K","W","CK","CW","KW"}
E.packets={C="Copy",K="Custody",W="Crossing"}
E.labels={plain="Road repairs",linked="Road repairs / Repair of the processional way"}
E.modes={formal="Official welcome",quiet="Written opening",direct="Straight to the reader"}
E.endings={here="Here.",pass="Pass the beat to the apprentice.",wait="Wait."}
local function valid(v,t) if t[v] then return v end end
local function selection(v)
	for _,code in ipairs(E.cuts) do if code==v then return v end end
end
function E.namesOf(cut,published)
	local t={}
	for k in ("CKW"):gmatch(".") do
		if (cut:find(k,1,true)~=nil)==published then t[#t+1]=E.packets[k] end
	end
	return table.concat(t," + ")
end
function E.date() return os.date("!%Y-%m-%d") end
function E.contact(e)
	return e.packet.ending=="seal" and "Records clerk / Enquiry slip for the first office." or
		"Cutting yard / Ask permission to visit the next shift."
end
function E.short(e,key)
	if key=="C" then return "One modern sheet routed to Methods. Request the supporting material there." end
	if key=="W" then return "Distribution plausible. Users undetermined. Ask Conservation about the test." end
	local shelf=e.shelf
	if shelf=="hold" then return "Second collection stopped. No recovery proved. Enquire at Receiving." end
	if shelf=="sample" then return "Freight reference only. No acquisition. Enquire at Receiving." end
	if shelf=="yard" then return "Measured cast. Original on loan to the cutting yard under K-47. Ask Receiving." end
	return "Cast travels. Original in a reversible mount at the Repository. Ask Receiving."
end
-- The public reader and the rehearsal always go through the same permission filter.
function E.insert(e,key,cut,mode)
	if not cut:find(key,1,true) then return E.short(e,key) end
	local t=e.packet
	if mode=="bench" then
		local demos={
			C="Talla Dey / Lay the practice stencil over two leaves. A single nick occurs twice.",
			K="Talla Dey / Lift the loose edge T-9 and turn it over. The stamp is our teaching number.",
			W="Talla Dey / Bench demonstration from surviving levels. Open the shutter to fill the lower pan. Ancient users unknown."}
		return demos[key].."\n"..E.short(e,key)
	end
	if key=="C" then
		local note={
			stencil="Match the notch on both practice leaves.",
			demo="Orla Dask / Slide a seventh leaf under the stencil. There may be other explanations.",
			extract="Orla Dask / Slide a seventh leaf under the stencil. Cleared extract / Sula Brell approved the change.",
			masked="Sula Brell / I kept the word witnesses. I meant copies. The label invited a different reading. I retract it.",
			teach="Sula Brell / I kept the word witnesses. I meant copies. The label invited a different reading. I retract it.\nOrla Dask / Try the modern stencil."}
		return t.dispatch.."\n"..note[t.permission]
	elseif key=="K" then
		return t.record
	end
	return "Lift the outlet. The lower pan fills.\n"..t.water..(t.caller and "\n"..t.caller or "")
end
function E.byline(e)
	return e.card[3].." / Prepared the "..e.card[1]:lower().." exercise for "..e.card[2].."."
end
function E.rail(e)
	if e.placement=="glass" then return E.byline(e).."\nPlace heading inside the drawer." end
	return e.card[1].." / See work index, card 47-B, for the contributor."
end
function E.plate(e,lead)
	local text={
		lords="Gold over missing bronze. Turn the stone to find the fixing holes and the people who patched them.",
		hands="Eight places make a shift. Leave the answer free. Reverse for the Valley on Moraband and the repair period after plunder.",
		questions="Cover the margins. Dispatch 47 and freight K-47 look alike. Lift your hand. Two accounts, both accounted for."}
	return text[lead].."\n"..E.rail(e)
end
function E.exercise(e)
	local k=e.report
	if k=="bane" or k=="trade" then
		local packet=k=="bane" and "C" or "K"
		local action=k=="bane" and "Align the corner of two practice sheets." or "Lift the protective packing clear of the recess."
		return action.."\n"..E.short(e,packet)
	end
	return table.concat(e.card[5][e.lesson],"\n")
end
function E.objection(e)
	local k=e.report
	if k=="trade" then
		local reader=e.shelf=="sample" or e.shelf=="hold"
		return reader and "Receiving / Your printer has put an object number in a space that was left empty." or
			"Tovan / Which of us has the clay? The travelling shelf gives only a number.",
			"Put material and holder beside the mount.",E.short(e,"K")
	elseif k=="bane" then
		local who=e.cut:find("C") and e.mode=="file" and (e.packet.permission=="demo" or e.packet.permission=="extract" or e.packet.permission=="teach")
		return who and "Orla / Do you want them to copy my mistake as well? The date is on the wrong side." or
			"Methods / How old is the hand that made this copy? The date is on the wrong side.",
			"Move the modern trial line to the hand rest.","A teaching copy made today. One mark can pass to many sheets."
	elseif k=="ford" then
		return "Holl / Do I have to bake the same loaf twice? Your tally counts the impression too.",
			"Turn the casting over and label the impression.","One loaf. The reverse shows how the impression was made."
	elseif k=="watchers" then
		local poles=e.lesson=="carrier"
		return "Nemi / "..(poles and "I've got the poles. How far apart?" or "If I hear the latch, where do I put my hands?"),
			poles and "Mark the spacing between the sockets." or "Mark the catch on the third patch.",
			poles and "Spread the poles to the sockets. The yard made the fittings." or "Press the catch on patch three."
	elseif k=="village" then
		local note=e.mode=="bench" or not e.cut:find("W") or not e.packet.caller
		return "Talla / Which of these pans did our party actually fill?",
			"Separate the water supply chit from the trial.",note and "Only a bench trial is illustrated here. No field flow claimed." or e.packet.water
	end
	return e.card[3].." / You printed the place twice. Which part do I touch first?",
		"Put the handling direction above the drawer.",e.card[5][e.lesson][1]
end
function E.read(p,f,get)
	if not f.corrected then return end
	-- Orla's deposition readback was already checked by Entries. It cannot
	-- authorise binding, even while this visitor proof is still incomplete.
	f.readback=false
	local e={packet=Entries.packet(f),shelf=f.shelf,src=A.sources(p)}
	f.ed=e
	local function v(key) return get("ed_"..key) end
	e.get=v
	f.editionJob=v("job")==f.manifest
	if not f.editionJob then return end
	e.lead=valid(v("lead"),E.names)
	local k,lesson=v("report"),v("lesson")
	local card=A.cards[k]
	if not e.lead or v("faced")~=e.lead or not card or not card[5][lesson] then return end
	local drawer=k.."/"..lesson
	if v("drawer")~=drawer then return end
	local case=e.lead.."/"..drawer
	local cut=selection(v("cut"))
	local mode=valid(v("mode"),{bench=true,file=true})
	local placement=valid(v("placement"),{glass=true,index=true})
	local credit=placement and drawer.."/"..placement
	local accepted=credit and v("credit")==credit
	local prefix=cut and mode and accepted and table.concat({f.manifest,case,cut,mode,credit},"|")
	local line=valid(v("heading"),E.labels)
	local proof=prefix and line and prefix.."|"..line
	local fixed=prefix and v("fixed")==prefix
	local passed=fixed and v("visitor")==proof and v("pointer")==e.lead
	local approved=passed and v("readback")==proof
	local bound=approved and v("bound")==proof and v("date"):match("^%d%d%d%d%-%d%d%-%d%d$")
	-- Later completions never replace a bound drawer, or the original signed comparison.
	if not bound and e.src.reports[k]~=lesson and (f.report~=k or f.lesson~=lesson) then return end
	f.case=case
	e.report,e.lesson,e.card=k,lesson,card
	e.cut,e.mode=cut,mode
	f.cut=cut and mode and v("inserts")==cut.."/"..mode
	e.placement=placement
	f.credit=accepted
	if not f.cut or not accepted then return end
	e.prefix,e.fixed,e.heading,e.proof=prefix,fixed,line,proof
	e.pointer=v("pointer")==e.lead
	f.tested=passed
	f.readback=approved
	f.bound=bound and true or false
	if not bound then return end
	e.date=v("date")
	e.modeOpen=valid(v("welcome"),E.modes)
	local reading=e.modeOpen and proof.."|"..e.modeOpen
	e.reader=reading and v("reader")==reading
	e.reply=valid(v("reply"),E.endings)
	f.opened=e.reader and e.reply and v("opened")==reading.."|"..e.reply
end

-- Reset only signatures that use the revised decision. Closing a preview has no effect.
function E.change(f,c)
	if not f.corrected then return end
	local e=f.ed
	if not f.editionJob then
		if c.job==f.manifest then return {job=f.manifest} end
		return
	end
	if f.opened then
		if c.append and e.get("extra_"..c.append)=="" and not e.get("inventory"):find("|"..c.append.."|",1,true) then
			return {["extra_"..c.append]=c.version,["date_"..c.append]=E.date()}
		end
		return
	end
	if f.bound then
		if c.welcome and E.modes[c.welcome] then return {welcome=c.welcome,reader=""} end
		if c.reader and e.modeOpen then return {reader=e.proof.."|"..e.modeOpen} end
		if c.reply and e.reader and E.endings[c.reply] then
			return {reply=c.reply,opened=e.proof.."|"..e.modeOpen.."|"..c.reply}
		end
		return
	end
	local edits={}
	local function withdraw()
		edits.visitor=""
		edits.readback=""
	end
	if c.lead and c.report then
		local lesson=e.src.reports[c.report]
		if c.report==f.report then lesson=f.lesson end
		if not lesson or not E.names[c.lead] then return end
		local drawer=c.report.."/"..lesson
		edits.lead,edits.faced=c.lead,c.lead
		edits.report,edits.lesson,edits.drawer=c.report,lesson,drawer
		if drawer~=e.get("drawer") then edits.placement,edits.credit="","" end
		if c.lead~=e.lead then edits.pointer="" end
		if f.case~=c.lead.."/"..drawer then edits.fixed="" withdraw() end
	elseif f.case and c.cut and selection(c.cut) and (c.mode=="bench" or c.mode=="file") then
		edits.cut,edits.mode,edits.inserts=c.cut,c.mode,c.cut.."/"..c.mode
		if c.cut~=e.cut or c.mode~=e.mode then edits.fixed="" withdraw() end
	elseif f.case and (c.placement=="glass" or c.placement=="index") then
		edits.placement,edits.credit=c.placement,e.get("drawer").."/"..c.placement
		if c.placement~=e.placement then edits.fixed="" withdraw() end
	elseif e.prefix and c.fix then edits.fixed=e.prefix
	elseif e.fixed and c.heading and (E.labels[c.heading] or c.heading=="formal") then
		edits.pointer,edits.heading=e.lead,c.heading
		if c.heading~=e.heading then withdraw() end
	elseif e.fixed and e.pointer and e.proof and c.visitor then edits.visitor=e.proof
	elseif f.tested and c.readback then edits.readback=e.proof
	elseif f.readback and c.bind==e.proof then
		edits.bound,edits.date=e.proof,E.date()
		local seen={"|"}
		for _,k in ipairs(A.order) do local supplemental=k=="trade" and not f.lot or k=="bane" and f.permission=="stencil"
			if e.src.reports[k] and not supplemental then seen[#seen+1]=k.."|" end end
		if e.packet.caller then seen[#seen+1]="water|" end
		edits.inventory=table.concat(seen)
	else return end
	return edits
end
return E
