-- The proof bench. All public views use catalogue_edition's permitted extracts.
local A=require("screenplays.moraband.catalogue_sources")
local E=require("screenplays.moraband.catalogue_edition")
local G=require("screenplays.moraband.catalogue_gallery")
local P={}
local three={
	lords={"The recess is deep enough for one stone and a mirror.","Put the gold impression in the upper groove.",
		"The gilding fills the pane. The fixing holes fall below the sight line.","Lower the mirror to the old holes.",
		"Turn the stone from the visitor's side. The bronze went first. A fresh patch crosses two sockets. The gold face hides the repairers."},
	hands={"A measure and a paving cast sit beside eight clay tallies.","Lay the measure along the unfinished edge.",
		"Nine spaces. Eight tallies. Kess lays a finger across the last space.","Fit eight and leave the last beat free.",
		"Listen from the visitor's side. Eight taps. A pause. The empty space gives you time to answer. The place and date are behind the cast."},
	questions={"Reltha has saved the empty recess cut for the missing original.","Put the recess under the lamp.",
		"Two facsimiles overlap. The lamp catches only their last digits.","Separate their headings and relight the pane.",
		"Look in from the queue. Cover the headings and both say 47. Release them and K-47 comes back. Without the manifest it looks like a theft."}
}
local repairs={
	lords={"A title fills the pane. There is no way back to the people who did the work.","Fit a return arrow to the repair side."},
	hands={"The rhythm makes sense. Where was this, and when?","Put Moraband and the repair period on the reverse."},
	questions={"A stranger would think the loader stole it.","Show both headings and 'Accounted for' under the lamp."}
}
local function layout(f,id,add)
	local e=f.ed
	if id=="layout" then
		for _,k in ipairs(E.order) do add(E.names[k],"fit_"..k) end
		return "One lamp. One angled pane. A drawer just high enough for a child. Try one pattern full size. Your current case stays in place until you fit a drawer."
	end
	local page,k=id:match("^(%a+)_(%a+)$")
	local a=three[k]
	if not a then return end
	if page=="fit" then
		add(a[2],"tilt_"..k)
		add("Put all three in front.","crowded")
		return a[1]
	elseif page=="tilt" then
		add(a[4],"face_"..k)
		add("Test it from the editor's chair.","backwards")
		return a[3]
	elseif page=="face" then
		add("Try the visitor's view and select a drawer.","drawer_"..k)
		return a[5]
	elseif page=="drawer" then
		local function offer(r)
			add((r==f.report and "Correction / " or "")..A.cards[r][2].." - "..A.cards[r][1],"installed",{lead=k,report=r})
		end
		offer(f.report)
		for _,r in ipairs(A.order) do if r~=f.report and e.src.reports[r] then offer(r) end end
		return E.names[k].." / Fit one field report at hand height. Choose a different crew and they will need to approve their own credit."
	end
end
local function edit(f,id,add)
	local e=f.ed
	if id=="cuts" then
		for _,cut in ipairs(E.cuts) do add(E.namesOf(cut,true),"proof_"..cut) end
		add("Fit all three.","flap")
		add("Seal them all.","shut")
		return "One or two illustrated inserts. The other sheets stay in this edition's closed appendix. Each packet keeps a short public finding. Earlier publications stand."
	elseif id=="flap" or id=="shut" then
		add("Try a different cut.","cuts")
		return id=="flap" and "Q6-M tugs at the flap. The third insert has trapped the index inside. 'This book has become a box.'" or
			"Talla / You can send a stranger all the way here and still give them nothing to try. Take one of my exercises."
	elseif id=="credits" then
		add("At the glass. Move the place to the drawer.","by_glass")
		add("In the work index. Keep a link at the rail.","by_index")
		return "Acknowledge the present custodian for preparing the exercise. Their credit cannot release a witness statement.\n\n"..E.byline(e).."\n\nPractical entry / "..e.card[1]
	elseif id=="by_glass" or id=="by_index" then
		local place=id:sub(4)
		add("Approve this line and file under "..e.card[1]..".","edition",{placement=place})
		add("Compare placements.","credits")
		return e.card[3].." / You can print this. I speak for the work we prepared here.\n\n"..E.byline(e).."\n\n"..
			(place=="glass" and "Rail credit. Long place heading inside the drawer." or "Rail / "..e.card[1].." - work index 47-B. Full credit in that index.")
	end
	local a,cut,mode,key=id:match("^(%a+)_(%u+)_?(%l*)_?(%u*)$")
	if a=="proof" then
		add("Preview the authorised inserts.","mock_"..cut.."_file")
		add("Use Talla's exercises without personal statements.","mock_"..cut.."_bench")
		return "Public / "..E.namesOf(cut,true).."\nHeld with this edition / "..E.namesOf(cut,false).."\n\n"..
			(cut:find("C") and "Readers can try the copy." or "Readers must write to Methods.").." "..
			(cut:find("K") and "They can examine the freight record." or "Only the custody summary travels.").." "..
			(cut:find("W") and "They can work the pans." or "The test stays behind.")
	elseif a=="mock" then
		for k in ("CKW"):gmatch(".") do add(E.packets[k]..(cut:find(k) and " - insert" or " - summary"),"inspect_"..cut.."_"..mode.."_"..k) end
		add("Accept this cut.","edition",{cut=cut,mode=mode})
		return "Public / "..E.namesOf(cut,true)..". "..(mode=="bench" and "Bench exercises only." or "Keep each statement with its authorised credit.")..
			"\nHeld with this edition / "..E.namesOf(cut,false).."\n\nPermanent exclusions / Protected names, private notes and testimony, identifiers, recordings and restricted records."
	elseif a=="inspect" then
		add("Return to the paper proof.","mock_"..cut.."_"..mode)
		return E.insert(e,key,cut,mode)
	end
end
local function trial(f,id,add)
	local e=f.ed
	local objection,action,fix=E.objection(e)
	if id=="trial" then
		if not e.fixed then
			add("Look through the pane with the reader.","weak")
			add("Read the public drawer.","drawerView")
			return objection.."\n\n"..E.rail(e)
		end
		add("Hand the folded work chit to the apprentice.","search")
		add("Review the handling line.","weak")
		return e.card[3].." / That works. I can do it with one hand free.\n\n"..fix
	elseif id=="drawerView" then
		add("Continue the trial.","trial")
		return E.exercise(e)
	elseif id=="weak" then
		add(action,"trial",{fix=true})
		add("Print the ceremonial title twice.","wrong")
		return "Rail / "..E.rail(e).."\n\n"..objection
	elseif id=="wrong" then
		add("Look again.","weak")
		return "The second title occupies the space where the visitor's hand should go."
	elseif not e.fixed then return
	elseif id=="search" then
		add("Search by lord.","lords")
		add("Search by work.","work")
		add("Turn the exhibit.","turn")
		add("Ask at the drawer.","ask")
		return "Apprentice / My chit says 'road repairs'. I've got time to look something up and follow one direction.\n\n"..
			(e.pointer and E.plate(e,e.lead) or E.names[e.lead].." / "..repairs[e.lead][1])
	elseif id=="turn" or id=="ask" or id=="lords" or id=="work" and (not e.pointer or not e.heading) then
		add(repairs[e.lead][2],"repair")
		if e.pointer and e.heading then add("Start again with the work chit.","search") end
		local note={turn="The reverse leads back to the entrance.",ask=E.exercise(e),lords="Six doors. No entry for pavers.",work="Repair of the processional way. The apprentice looks for 'road' and finds nothing."}
		return note[id].."\n\n"..(e.pointer and E.plate(e,e.lead) or repairs[e.lead][1])
	elseif id=="repair" then
		add("File under Road repairs.","search",{heading="plain"})
		add("Use only Repair of the processional way.","search",{heading="formal"})
		add("Link both phrases under Road repairs.","search",{heading="linked"})
		return "The pointer is ready. Which phrase can someone carrying an ordinary work chit find?"
	elseif id=="work" and e.heading then
		add("Follow the road crew reference.","pass",{visitor=true})
		add("Send the apprentice round again.","search")
		return E.labels[e.heading].." / "..E.contact(e).."\n\nRelated work / "..e.card[1]..". "..E.rail(e)
	elseif id=="pass" and f.tested then
		add("Take this proof to Eleth.","read")
		return "Apprentice / Road repairs. There it is. And the next card tells me who did the "..e.card[1]:lower()..".\n\n"..E.contact(e)
	end
end

local function review(f,id,add)
	local e=f.ed
	if id=="read" then
		add("Read the illustrated inserts and credits.","public")
		return E.names[e.lead].." / "..e.card[2].."\n"..E.plate(e,e.lead).."\n\n"..E.labels[e.heading].." / "..E.contact(e).."\n"..E.short(e,"K")
	elseif id=="public" then
		for key in e.cut:gmatch(".") do add(E.packets[key].." / read aloud","read_"..key) end
		add("Read the closed inventory.","omit")
		return E.namesOf(e.cut,true).." / "..(e.mode=="bench" and "Bench exercises." or "Approved record, including its mandatory attributions.")..
			"\n\n"..E.byline(e).."\n"..(e.placement=="index" and "Work index, 47-B." or "At the glass.")
	elseif id:match("^read_%u$") then
		add("Back to the public page.","public")
		return E.insert(e,id:sub(-1),e.cut,e.mode)
	elseif id=="omit" then
		add("Hear Eleth's objection.","cost")
		return "Held with this edition / "..E.namesOf(e.cut,false)..". Summaries remain available. Send enquiries to Methods, Receiving or Conservation.\n\nPermanent exclusions / Unsigned names, witness numbers, private notes and testimony, voices, unapproved exposures and security files."
	elseif id=="cost" then
		add("Accept that cost. Keep this exact proof.","edition",{readback=true})
		add("Change the cut.","cuts")
		add("Move the credit.","credits")
		add("Try another entrance.","layout")
		local cost={lords="They'll remember the gilding. Some will never turn the stone.",hands="Eight taps are persuasive. You still can't tell me who stood ninth.",questions="Half the queue will think there was a theft until they read the second heading."}
		return "Eleth / "..cost[e.lead].." "..(e.placement=="glass" and "And a researcher has to lift the drawer to find the site." or "Anyone hurrying past may never read the credit.").."\n\nThe filing goes to "..E.contact(e)
	elseif id=="bind" and f.readback then
		add("Sign this edition for 40,000 credits.","receipt",{bind=e.proof})
		add("Take it back to the bench.","edition")
		add("Leave it unsigned.","exit")
		return E.names[e.lead].." / "..E.labels[e.heading].."\n"..E.plate(e,e.lead).."\n"..E.short(e,"K")..
			"\nInserts / "..E.namesOf(e.cut,true).." ("..(e.mode=="file" and "authorised" or "bench")..")\nHeld / "..E.namesOf(e.cut,false)..
			"\n"..(e.placement=="index" and E.byline(e) or "Credit on rail.").."\n\nThe binding is permanent."
	end
end

local function body(f,id,add,k)
	local e=f.ed
	if id=="route" then
		add("Send the work to Reltha. Mark the port.","edition",{guide="desk"})
		add("Mark the north door of the Repository.","edition",{guide="field"})
		add("Remove only this expedition's marker.","edition",{guide="off"})
		return "Reltha at -1737, -669 or CT-212 at -1715, -656 for every step. At the Repository use the north door -1753, -681. Reach both directories in study hall 09."
	elseif not f.editionJob then
		if id~="edition" then return end
		add("Edit the travelling catalogue.","edition",{job=f.manifest})
		add("Leave the invitation with Reltha.","exit")
		return "Eleth / The Minister will give us one case by the door. Everything else goes in the book.\n\nHow large a book?\n\nEleth / I asked. He said it ought to be a size people will open.\n\n40,000 credits at binding. 25,000 after the first reading."
	elseif f.bound then return G.page(f,id,add)
	elseif id=="edition" or id=="installed" then
		add("Choose the first case.","layout")
		if f.case then
			add("Cut the public copy.","cuts")
			add("Give the work a credit.","credits")
		end
		if e.prefix then add("Try the case on two visitors.","trial") end
		if f.tested then add("Read back the omissions.","read") end
		if f.readback then
			add((k=="ct" or k=="reltha") and "Bind the edition." or "Bind via Reltha's field link.","bind")
		end
		add("Route and marker.","route")
		return (f.case and E.names[e.lead].." / "..e.card[2].."\n"..(f.cut and E.namesOf(e.cut,true) or "Cut pending")..
			" / "..(f.credit and E.rail(e) or "Credit pending") or "Reltha / Choose what a visitor sees before the shuttle leaves. I'll put the road crews in the index.")..
			"\n\n"..(f.readback and "Approved for binding." or f.tested and "Both visitors found what they needed." or "Changing a choice withdraws dependent approvals. You can inspect alternatives freely.")
	elseif id=="crowded" or id=="backwards" then
		add("Try the recess again.","layout")
		return "Q6-M / You have provided an excellent view for the editor. The visitor is standing on the other side."
	end
	return layout(f,id,add) or f.case and edit(f,id,add) or e.prefix and trial(f,id,add) or f.tested and review(f,id,add)
end
function P.page(k,id,f)
	if not f.ed then return end
	local rows={}
	local function add(text,dest,change)
		rows[#rows+1]={text,dest=="exit" and "exit" or "e_"..dest,change}
	end
	local text=body(f,id:sub(3),add,k)
	if not text then return end
	if id~="e_edition" then add(f.opened and "Return to the exhibition." or "Back to the catalogue.","edition")
	else rows[#rows+1]={"Read the signed correction.","case"} end
	add("Close.","exit")
	return text,rows
end
return P
