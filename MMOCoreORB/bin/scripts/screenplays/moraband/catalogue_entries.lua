-- The portable proofs and the two Repository benches use the same controls.
local A=require("screenplays.moraband.catalogue_sources")
local D={}
local stops={
	west="Study hall / West directory",east="Study hall / East directory",
	ct="CT-212 / Duplicate case",reltha="Reltha Aiden / Proof desk",
	iri="Iri Dast / Receiving",q6="Q6-M / Receiving",intakeLight="Receiving / Intake lamp",
	talla="Talla Dey / Conservation",proof="Conservation / Proof bench"
}
D.stops=stops
local loader="Freight Loader / First thing I did was buy breakfast. Second thing I did was ask for a receipt."
local function progress(f)
	if f.corrected then return "Countersigned. The clerk released the loader's pay. The crate went back empty." end
	if not f.reviewJob then
		local l=f.live
		local n=math.max(0,2-l.count)
		return (l.valley and "The Ninth Name filed." or "Finish For the Permanent Record. Ask Kess Varo at -1718, -655.")..
			" "..l.count.." of 14 other reports filed. "..(n==0 and "Enough reports." or n==1 and "One more needed." or "Two more needed.")
	end
	if not f.split then return "One recess cut to fit an original. Read both ends of the folded strip." end
	if not f.sheet or not f.freight then
		return (f.sheet and "Dispatch accounted for." or "Dispatch 47 open.").."  /  "..(f.freight and "Freight accounted for." or "Freight K-47 open.")
	end
	if not f.water then return "Test the road model with Talla. Both readings stay on the proof." end
	if not f.heading then return "Kess is on the line. Give a cutter two ways into the index." end
	return "The printer is waiting for the corrected manifest."
end

local function paperLine(f)
	if not f.sheet then return "47 / Unchecked." end
	if f.permission=="stencil" then return "47 / One sheet routed to Methods. Fresh teaching copy only." end
	local line=f.cap=="repair" and "The hall acquired a witness between repairs 31 and 46." or "A later reader speaks."
	local by={demo="Orla Dask's modern demonstration.",extract="Orla Dask's demonstration and cleared extract of Brell's order.",
		masked="Brell's correction. Handler masked.",teach="Brell's masked correction and Orla Dask's separately authorised demonstration."}
	return "47 / One Methods sheet. "..by[f.permission].." "..line.." Six cuts cannot establish six independent witnesses."
end
local function freightLine(f)
	if not f.shelf then return "K-47 / Unchecked." end
	if f.shelf=="sample" then return "K-47 / Freight reference only. Ministry teaching edge T-9 travels under its own number." end
	if f.shelf=="hold" then return "K-47 / Copy of second collection hold. Toll admitted the duplicate call. Object and witness spaces empty." end
	return "K-47 / "..(f.shelf=="yard" and "Measured cast. Original on loan to the yard." or "Reversible mount here. Only the cast travels.")..
		" One worked strip broken in three. Findspot unknown."
end
local function waterLine(f)
	if not f.water then return "Road / Awaiting a label." end
	local kind=f.source=="bench" and "Talla Dey / Bench demonstration from surviving levels." or
		f.source:match("^pan") and "Modern wet line. Fine silt lost." or "Intact silt cast. No field flow test."
	return kind.." Distribution plausible, users unknown."..(f.label=="history" and " Earlier interpretation only - stock trough." or " Short label omits the old use.")
end
local function crewLine(f)
	if f.valley=="seal" then return "Road crews / Repairs after the removal of the fittings. Enquire with the records clerk." end
	return "Road crews / Repairs and a local teaching tradition. Contact the cutting yard by permission."
end
local function terms(f)
	if not f.heading then return "Heading / Awaiting permission." end
	local card=A.cards[f.report]
	return crewLine(f).."\nRoad repairs > "..card[1].." / "..card[2]..". "..card[3].." approves the present lesson only."
end
local function witness(f)
	if not f.lot then return freightLine(f) end
	return f.lot.text..(f.lot.sketch and "\nAnonymous lamp-bedding sketch only. No route or carrier statement." or
		"\nMovement sheet sealed. No sketch.").."\nOne strip. Findspot unknown."
end
function D.packet(f)
	if not f.corrected then return end
	return {signature=f.manifest,dispatch=paperLine(f),freight=freightLine(f),record=witness(f),water=waterLine(f),caller=f.line,
		heading=terms(f),report=f.report,lesson=f.lesson,permission=f.permission,ending=f.valley}
end

local function papers(id,f,add)
	local l=f.live
	if id=="dispatch" then
		if f.sheet then
			add("Reopen just this drawer.","dispatch",{paper="",handler="",permission="",deposed="",readback="",answer=""})
			return paperLine(f)
		end
		if f.handler then
			if f.proof=="blank" then
				add("Put the nicked stencil down first.","stencil",{permission="stencil"})
				add("Nick each sheet after copying.","separate")
				return "Talla / Two practice sheets. One notch through the left edge on both. Make the second mark without bringing the knife out again."
			elseif f.proof=="pass" then
				add("Use Orla's credited experiment alone.","case",{permission="demo"})
				add("Ask Reltha for the boxed instruction.","clearance")
				return "Orla Dask / If I put a nick in your sheet and you put it in mine, how many of us saw the knife?\n\nShe draws a seventh leaf off the board. Her modern demonstration is cleared. The order needs a separate extract."
			else
				add("Cite the masked correction alone.","case",{permission="masked"})
				if not f.deposed then add("Take Orla's deposition under seal.","deposition",{deposed=f.paper})
				elseif not f.readback then add("Read back the proposed introduction.","readback",{readback=f.paper})
				else add("Ask Orla to teach that demonstration.","teach") end
				return "Sula Brell / I kept the word witnesses. I meant copies. The label invited a different reading. I retract it.\n\nMask the handler. Her signature covers the correction alone. Orla can decline the lesson without losing the correction."
			end
		end
		if f.paper then
			if f.proof=="blank" then
				add("One modern sheet moved. Try the blanks.","dispatch",{handler=f.paper})
			else
				add("The packing clerk approved the change.","wrongClerk")
				add("Orla moved it. Sula Brell approved the edit.","dispatch",{handler=f.paper})
			end
			add("A seventh ancient witness.","ancient")
			return "Q6-M / Perforation fits. One sheet to Methods. Modern stock.\n\n"..(f.proof=="blank" and
				"Class and destination only. Talla lends you a blank stencil." or "Carrier box / Orla Dask. Editorial order / Sula Brell. The six impressions travelled separately.")
		end
		add("Square corner. One sheet. Methods.","corner")
		add("Perforation. Six impressions. Stores.","corner")
		add("Perforation. One sheet. Methods.","dispatch",{paper=l.paper})
		return "Dispatch 47 / The remaining corner has three little teeth. The ink reads 'one sh...'. A split compass is stamped across the fold.\n\nIri / That compass belongs to Methods. Match all three marks to a slip."
	elseif id=="clearance" and f.proof=="pass" and f.handler then
		add("Attach only that extract to the demonstration.","case",{permission="extract"})
		add("Keep only the demonstration.","case",{permission="demo"})
		return "Reltha / I have clearance for the boxed instruction. The handler's number and the signature sheet stay here. The box shows who ordered an edit. It cannot tell us who saw the event."
	elseif id=="deposition" and f.deposed then
		add("Read the introduction back to Orla.","readback",{readback=f.paper})
		add("Leave her account closed.","case",{permission="masked"})
		return "The recorder clicks off. Orla closes the envelope herself.\n\nOrla / Now show me what you're proposing to put under my name."
	elseif id=="readback" and f.readback then
		add("Ask her separately to teach it.","teach")
		add("Use Brell's correction alone.","case",{permission="masked"})
		return "You / Orla Dask demonstrates how a modern sheet takes a mark from a stencil. The number of copies cannot tell us how many people were there.\n\nOrla / You can ask me about that."
	elseif id=="teach" and f.readback then
		add("Accept her permission for this lesson.","case",{permission="teach"})
		add("Keep the correction alone.","case",{permission="masked"})
		return "Orla / I'll put my name on the demonstration. Leave my deposition where it is."
	elseif id=="stencil" and f.sheet then
		add("See the filed teaching copy.","case")
		return "Two clean leaves, one notch in the same place. Talla hands you a new blank to travel with the strip."
	end
end

local shelves={sample="Leave room for Talla's sample T-9.",hold="Send a facsimile of the hold.",
	repository="Keep the clay mounted here. Send a cast.",yard="Mount the measured cast. Leave the loan in force."}
local function freight(id,f,add)
	local l=f.live
	if id=="freight" then
		if f.freight then
			add("Read the permitted record.","public")
			add("Reopen just this drawer.","freight",{cargo="",turned="",limit="",answer=""})
			return freightLine(f)
		end
		if f.shelf then
			if not f.turned then
				add("Turn it over under the lamp.","back")
				return shelves[f.shelf].."\n\nIri / The printer wants an owner. I want to know who made the mark underneath."
			end
			add("Authenticate three Dark Lords as owners.","ownership")
			add(f.shelf=="sample" and "Freight number only. No acquisition." or f.shelf=="hold" and "Second pickup stopped. No recovery proved." or
				"One worked strip, later broken in three.","case",{limit=f.cargo})
			if f.lot then add("Read the approved testimony.","public") end
			return witness(f)
		end
		local target=l.lot and l.lot.custody or l.cargo
		for _,k in ipairs({"sample","hold","repository","yard"}) do
			if k==target then add(shelves[k],"freight",{cargo=l.cargo,turned="",limit=""})
			else add(shelves[k],"custody") end
		end
		add("Pack the original clay.","custody")
		return "K-47 / "..(l.lot and l.lot.text or target=="hold" and "Second collection held. Toll admitted a duplicate call. No signed return." or
			"Freight reference only. Talla's practice edge T-9 has its own accession. No return or other statement on file.").."\n\nWhat can travel?"
	elseif id=="back" and f.shelf then
		local sample,hold=f.shelf=="sample",f.shelf=="hold"
		add("An ancient owner's seal.","ownership")
		add(sample and "Talla's teaching number." or hold and "The clerk's second collection stop." or "One thumb drag across the V and the step.","freight",{turned=f.cargo})
		return sample and "T-9 in fresh ink. Talla taps the matching stamp in her apron." or hold and
			"Two call times. The clerk's stop cuts the second in half. No object number on the reverse." or
			"The groove narrows through the V, crosses the stepped break and fades beneath soot. The ridges are a thumb's width apart."
	elseif id=="public" then
		add("Return to K-47.","freight")
		return witness(f)
	end
end

local function model(id,f,add)
	if id=="model" or id=="rim" or id=="lower" or id=="reset" then
		if f.water then
			add("Change the source or short label.","model",{source="",label="",answer=""})
			return waterLine(f)..(f.line and "\n"..f.line or "")
		end
		add("Shut the lower outlet and pour.","rim",{shut="rim"})
		add("Open the lower outlet and pour.","lower",{open="lower"})
		add("Tip the tray and reset the shutters.","reset")
		if f.tested then
			if f.source then add("Resume the short label.","waterLabel") end
			add("It proves the road served livestock.","trough")
			add("Distribution plausible. Users unknown.","chooseWater")
		end
		local last={rim="The near rim is wet. From here it looks like a single trough.",lower="A thread runs down the channel. The lower pan fills.",reset="Two dry pans again. Your readings are on paper."}
		return (last[id] or "Old label / Stock trough serving the old road.\n\nTalla / Use one cup each time. I'll empty the tray between pours.")..
			"\n\nOutlet shut / "..(f.shut and "wet upper rim" or "untested")..".  Open / "..(f.open and "lower pan fills" or "untested").."."
	elseif id=="chooseWater" and f.tested then
		add("Ask Talla to sign the Ministry exercise.","waterLabel",{source="bench",label=""})
		if f.live.field then add("Use the crossing account with permission.","waterLabel",{source=f.live.field,label=""}) end
		return "Talla / I can sign a bench demonstration from surviving levels. It doesn't tell us who drank here."..
			(f.live.field and "\n\n"..f.live.line or "\n\nA tracing and a removable pan will travel together.")
	elseif id=="waterLabel" and f.source and f.tested then
		add("Keep 'stock trough' as a former interpretation.","case",{label="history"})
		add("Remove 'stock trough' from the short label.","case",{label="remove"})
		return (f.line or "Talla Dey / Bench demonstration from surviving levels. No field trial claimed.").."\n\nDistribution plausible. Users unknown. What should happen to the old wording?"
	end
end

local function index(id,f,add)
	local l=f.live
	if id=="kess" then
		if f.heading then
			add("Change the second occupation.","reports",{report="",lesson="",place="",consent="",answer=""})
			return terms(f)
		end
		if not f.valley then
			add("Try Vey on the private terminal.","kess",{valley=l.valley})
			return "Kess / Owner. Ruler. Object. Material. Custody. Which one would you look under for the people who put the road back?\n\nTry the name in private. Watch what the clerk can answer."
		elseif not f.road then
			add("Publish Vey and attach the translation.","names")
			add("Slip the paving impression under the casting.","kess",{road=f.valley})
			return f.valley=="seal" and "CT-212 / Restricted translation confirmed. No copy.\n\nKess / I gave up my sheet. Listen to the space I leave at roll call." or
				"CT-212 / Architectural repairs. Workers unidentified.\n\nKess / The cutters still have the unsigned sheet. We teach the work to a beat. We can teach the beat without handing out the sheet."
		end
		add("Compare a second crew.","reports")
		if f.report then add("Continue with "..A.cards[f.report][2]..".",f.place and "consent" or "place") end
		return crewLine(f).."\n\nKess fits the tread into the gap. 'Now put it under road repairs. That's what my apprentice would ask for.'"
	elseif id=="reports" and f.road then
		for _,k in ipairs(A.order) do
			if l.reports[k] then add(A.cards[k][2],"look_"..k) end
		end
		return "Choose one filed report. The custodian can sign for the lesson prepared today. Nobody here can sign for what happened thousands of years ago."
	elseif id:sub(1,5)=="look_" and f.road then
		local k=id:sub(6)
		local card=A.cards[k]
		local lesson=l.reports[k]
		if not lesson then return end
		add(card[5][lesson][1],"work_"..k)
		add("Choose a different file.","reports")
		return card[2].." / "..card[3].." has laid out a teaching copy. Try the work before choosing a heading."
	elseif id:sub(1,5)=="work_" and f.road then
		local k=id:sub(6)
		local card=A.cards[k]
		local lesson=l.reports[k]
		if not lesson then return end
		add("Person / the name on the private file.","names")
		add("Job / "..card[1],"place",{report=k,lesson=lesson,place="",consent="",answer=""})
		add("Place alone / "..card[2],"placeOnly")
		return card[5][lesson][2].."\n\nWhere should a reader start?"
	elseif id=="place" and f.report then
		local card=A.cards[f.report]
		add("File under the printer's office.","placeOnly")
		add("Cross-reference "..card[2]..".","consent",{place=f.term})
		return "Road repairs > "..card[1].."\n\nKess / Good. What if she remembers the site and can't think of the job?"
	elseif id=="consent" and f.place then
		local card=A.cards[f.report]
		add("Ask for the present-day teaching credit.","case",{consent=f.term})
		add("Ask them to identify the ancient worker.","names")
		add("Choose another lesson.","reports")
		return card[3].." / I'll sign for this exercise. You may print my credit with "..card[1].." at "..card[2]..".\n\n"..card[5][f.lesson][2]
	end
end

local retry={
	corner={"dispatch","Iri / Lay all three marks against the fold. A matching office alone can still send us after the wrong parcel."},
	ancient={"dispatch","The receiving office and the paper are modern. The age of the thing copied cannot date this leaf."},
	wrongClerk={"dispatch","The two signatures sit in different boxes. The clerk carrying a sheet cannot approve a change to it."},
	separate={"dispatch","You have used the knife twice. Try making the mark before the first copy."},
	custody={"freight","Iri / Find the last receipt we can defend. Nothing on that page orders an original out of its present custody."},
	ownership={"freight","Three famous labels will sell three lots. They won't tell you who owned the clay."},
	trough={"model","The level moves water downhill. Neither shutter selects an animal."},
	names={"kess","Kess / They offered to teach a job. Nobody gave us a name to publish."},
	placeOnly={"kess","Kess / Start with what the hands did. Then give her a second way in through the place."},
	debt={"manifest","Iri / A receipt for a sheet and a number in a freight book. Show me the signature for an ancient original."}
}
local function body(k,id,f,add)
	local l=f.live
	if id=="case" then
		if f.corrected then
			add(f.opened and "The Last Catalogue - visit your exhibition." or f.editionJob and "Resume The Last Catalogue." or "The Last Catalogue - read the invitation.","e_edition")
			add("Read the signed docket.","docket")
			add("See the travelling manifest.","contents")
			add("Read the crew lesson.","lesson")
			add("Play the loader's reply.","loader")
			return progress(f).."\n\n"..(f.opened and "The exhibition is open." or "Reltha / The catalogue is on the other side of this desk.").."\n\n"..(f.paid and "35,000 credits deposited." or "35,000 credits outstanding. Make room in your bank and reopen this case or see CT-212.")
		end
		if not f.reviewJob then
			add("Read a clean example.","example")
			add("Which reports count?","guide1")
			add(l.eligible and "Who needs help? Review the commission." or "Is anyone in trouble?","offer")
			return "47 / Original. Removed from the Valley. Present location unknown.\n\nReltha / I asked for one line to a case. I should have asked how many cases fit on a line.\n\n"..progress(f)
		end
		if not f.split then add("Lift the folded edge.","strip")
		else
			add("Dispatch 47 - "..(f.sheet and "filed" or "account for the sheet"),"dispatch")
			add("Freight K-47 - "..(f.freight and "filed" or "account for the freight"),"freight")
			if f.sheet and f.freight then add("Talla's road model.","model") end
			if f.water then add("Call Kess about the missing heading.","kess") end
			if f.heading then add("Return the empty crate.","manifest") end
			add("What moved? Read the docket.","docket")
		end
		add("What did I last change? Who can sign?","notes")
		add("Route, field link and marker.","route")
		return stops[k].."\n\n"..progress(f)
	elseif id=="offer" and not f.reviewJob then
		if l.eligible then add("Put my name on the correction.","case",{reviewJob="1"}) end
		add("Check the field register.","guide1")
		add("Leave it with Reltha for now.","exit")
		return "Reltha / Someone already is. They stopped the loader's pay at breakfast. Can you account for that empty recess?\n\n35,000 credits on countersignature. Take as long as you need.\n\n"..progress(f)
	elseif id=="guide1" or id=="guide2" then
		local start=id=="guide1" and 1 or 8
		for i=start,start+6 do
			local key=A.order[i]
			local c=A.cards[key]
			add(c[2].." / "..(l.reports[key] and "Filed" or c[4]),"tab_"..key)
		end
		add(start==1 and "Next seven reports." or "First seven reports.",start==1 and "guide2" or "guide1")
		return progress(f).."\n\nAny two public expeditions plus the Valley. Independent assignments and Ranger work stay separate. Select a tab for directions."
	elseif id:sub(1,4)=="tab_" then
		local key=id:sub(5)
		local card=A.cards[key]
		add("Return to the field register.","guide1")
		return card[2].." / "..(l.reports[key] and "Filed. No parcel needed." or "Start with "..card[4]..". Complete the main expedition report.")
	elseif id=="example" then
		return "Iri / Stores 12. One length of cord. Oven 12. A tray of loaves. Print the numbers alone and you end up asking the baker to account for the string."
	elseif id=="strip" and not f.split then
		add("Slide the retaining bar left.","left",{left="dispatch"})
		add("Slide it right.","right",{right="K"})
		add("Lower it.","down")
		if f.left and f.right then add("Split the proof into two receipts.","case",{split="two"}) end
		return "Two drawers lie under one folded printer's strip.\n\nLeft / "..(f.left and "Methods dispatch 47" or "covered").."\nRight / "..(f.right and "Freight K-47" or "covered")
	elseif id=="left" or id=="right" or id=="down" then
		add("Move the bar again.","strip")
		return id=="left" and "Office heading exposed. Dispatch 47, Methods. The paper continues behind the bar." or id=="right" and
			"A letter just inside the fold. K-47. The freight clerk has signed on this side." or
			"Both lines end in 47. Two different blanks have been printed as 'unknown'. The recess was cut to the printer's dimensions."
	elseif id=="notes" then
		local last={reviewJob="Accepted the docket",left="Office heading",right="Freight prefix",split="Separated the books",
			paper="Matched a slip",handler="Identified the movement",permission="Dispatch permission",deposed="Closed deposition",readback="Read back introduction",
			cargo="Selected shelf",turned="Reverse mark",limit="Freight limit",shut="Outlet shut",open="Outlet open",source="Water source",label="Water caption",
			valley="Private enquiry",road="Road repairs",report="Selected occupation",place="Place link",consent="Teaching credit",answer="Loader's charge"}
		return (last[f.last] or "Case opened")..".\n\n"..progress(f).."\n\nMethods signs for paper. Receiving signs for custody. Talla signs the model. The custodian of a second exhibit can sign for the lesson."
	elseif id=="route" then
		add("Send the work to the port. Mark Reltha.","case",{guide="desk"})
		add("Walk to Receiving. Mark the north entrance.","case",{guide="field"})
		add("Remove only this marker.","case",{guide="off"})
		return "Proof desk / Reltha -1737, -669 or CT-212 -1715, -656. All calls and controls are available there.\n\nNorth door -1753, -681. Take the intake lamp in Receiving 05, then the proof bench in Conservation 06. Return to Receiving or use the port link."
	elseif id=="docket" then
		if f.freight then add("Read the permitted freight record.","receipt") end
		return paperLine(f).."\n\n"..(f.freight and freightLine(f) or "K-47 / Unchecked.")
	elseif id=="receipt" then return witness(f)
	elseif id=="contents" then
		if f.line then add("Read the crossing account.","caller") end
		return waterLine(f).."\n\n"..terms(f)
	elseif id=="caller" then return f.line
	elseif id=="lesson" and f.heading then return terms(f).."\n\n"..A.cards[f.report][5][f.lesson][2]
	elseif id=="loader" and f.corrected then return loader
	elseif id=="signed" and f.corrected then
		return "Iri / Why send the box at all?\n\nQ6-M / Because I have a receipt for the box.\n\n"..loader.."\n\nReltha / Stay for the public edition? The invitation is in your case."
	elseif f.corrected or not f.reviewJob then return
	elseif retry[id] then
		add("Try again.",retry[id][1])
		return retry[id][2]
	elseif id=="manifest" and f.heading then
		add("Check the water and crew labels.","packing")
		add("See the freight authority.","receipt")
		return "Iri / Read both columns before you sign.\n\n"..paperLine(f).."\n\n"..freightLine(f)
	elseif id=="packing" and f.heading then
		add("Check the packing list.","charge")
		if f.line then add("Read the crossing account.","caller") end
		return waterLine(f).."\n\n"..terms(f)
	elseif id=="charge" and f.heading then
		add("The loader.","debt")
		add("The copyist.","debt")
		add("Nobody on these receipts.","sign",{answer=f.manifest})
		return "Travel separately / Teaching paper, "..(f.shelf=="sample" and "T-9" or f.shelf=="hold" and "hold facsimile" or "cast and cleared statement")..", water model and two index cards.\nReturn / One empty crate.\n\nWho owes the Ministry an original?"
	elseif id=="sign" and f.answer then
		add("Countersign this correction. Release the loader's pay.","signed",{corrected=f.manifest})
		add("Keep the proof unsigned.","case")
		return "Reltha / My cut took the offices off the line. Put my correction under glass too.\n\nTwo receipts. No debt. The loader's pay will be released. Your fee is 35,000 credits. This signature closes the correction."
	elseif f.split then
		local text=papers(id,f,add) or freight(id,f,add)
		if text then return text end
		if f.sheet and f.freight then
			text=model(id,f,add)
			if text then return text end
			if f.water then return index(id,f,add) end
		end
	end
end

function D.page(k,id,f)
	local rows={}
	local function add(label,to,change) rows[#rows+1]={label,to,change} end
	local text=body(k,id,f,add)
	if not text then return end
	if id~="case" then add("Back to the case.","case") end
	add("Close.","exit")
	return text,rows
end
return D
