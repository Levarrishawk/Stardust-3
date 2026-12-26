-- The Last Procession. One character's reconstruction, with no follower or timed walk.
local M={}
local function tray(k) return k=="a" or k=="b" end
local function transmitter(k) return k=="north" or k=="w" end
local workshops={doorway="the Archaeological Outpost",carrier="Dreshdae"}

function M.nextSite(f)
	if not f.march or f.filed then return end
	if not f.lift then return "gate" end
	if not f.hands then return "rest" end
	return "north"
end

function M.progress(f)
	if not f.march then return "The doors are accounted for. Start The Last Procession at A or B when you're ready." end
	if f.filed then return "Report filed. One full-size reconstruction authorised for "..workshops[f.filed]..". Your receipt and drawings are in the field book." end
	if not f.lift then return "1  /  South gate, 6860, -2964. Fit the two rafters to the shelter door." end
	if not f.hands then return "2  /  The rest, 6852, -2908. Follow the four bearers north and find where they changed hands." end
	if not f.received then return "3  /  North stand, 6860, -2892. Fit the broken corner to the dispatch. What passed the overseer?" end
	local instruction=f.workshop and "Draft for "..workshops[f.workshop]..". You can still change it." or "Choose one workshop."
	return instruction.." File at the north stand or W, the abandoned camp."
end

local function restOptions(p,f,add)
	add("Try the load on the drawing.","testLoad")
	if CreatureObject(p):hasSkill("outdoors_scout_novice") then add("Scout - trace the two front soles.","bootChange") end
	if CreatureObject(p):hasSkill("science_medic_novice") then add("Medic - check the angle of the board.","levelCare") end
	add("Read Tal's demonstration.","demonstration")
end

function M.site(p,k,f,add)
	if k~="gate" and k~="rest" and k~="north" then return end
	if not f.march then
		if f.doors then
			add("Mark the shelter tray at A.","mark_a",nil,"a")
			add("Mark the apron case at B.","mark_b",nil,"b")
			return M.progress(f)
		end
		return "A covered mould from Ona Vesk's court survey. Reconstruct the two sides of the road before tracing the crossing."
	end
	if k=="gate" then
		if f.facing and not f.lift then add("Fit the missing rafters.","poles") end
		add("Compare the shelter door to the first mould.","gatePrint")
		if f.received then add("Look up the lane from the leading end.","lowView") end
		return "1  /  South gate\nA long edge cut through the grit left when the stone was taken away. At one end there is a bird, its tail pointing into the road."
	end
	if not f.lift then return M.progress(f) end
	if k=="rest" then
		if f.levelled and not f.hands then add("Resume the change of hands.","setFlat") end
		restOptions(p,f,add)
		return "2  /  The rest\nFour pairs of boots stop around a long rectangular print. At the front, a split sole and a square heel leave on opposite sides. Four hollows lie under the pole ends. Nothing trails away through the grit."
	end
	if not f.hands then return M.progress(f) end
	if f.received then
		add("Look south through Ona's camera.","view")
		add("Read the joined receipt.","joinedReceipt")
	elseif f.corner then add("Weigh the evidence.","finding")
	elseif f.water then add("Match the snapped corner.","sealFit")
	elseif f.bird then add("Read the front of the seal.","sealFront") end
	add("Compare the mark across the step.","northPrint")
	return "3  /  North stand\nThe high step from Ona's photograph. An unloading mark runs right across the lip. Behind it a strip of clay has broken off a transfer seal."
end

local function gate(id,f,add)
	if id=="gatePrint" then
		add("Lay the outside face up.","faceUp")
		add("Lay the outside face down.","poles",not f.facing and "facing" or nil)
		return "The hinge leaf sat on the outside. Its bird has a broken tail and there are two empty rivet holes. Which face of the door touched the wet clay?"
	end
	if id=="faceUp" then
		add("Turn the drawing over.","gatePrint")
		return "The hinge is now facing you. It cannot have left the print underneath."
	end
	if id=="poles" and f.facing then
		add("Tie the rafters across the width.","crosswise")
		add("Thread one long edge. Lash the other at the latch.","lifted",not f.lift and "lift" or nil)
		return "Outside down. Both missing rivets and the broken tail line up. Take two long rafters from the missing bundles. The gate is barely wider than the board. The ends of the poles must clear it."
	end
	if id=="crosswise" then
		add("Lay out the rafters again.","poles")
		return "Both ends catch on the jambs before the first bearer can get through."
	end
	if id=="lifted" then
		return "Slip the first pole through both hinge loops. Bind the other at the empty latch sockets. Two bearers take each end. Lift.\nFollow the prints north to the rest at 6852, -2908."
	end
	if id=="lowView" and f.received then
		return "At the leading end the board comes up to your hip. From that height the overseer's boots would have been level with the line of the horizon."
	end
end

local function rest(id,f,add)
	if id=="bootChange" or id=="levelCare" or id=="demonstration" then
		add("Set the load down on the drawing.","testLoad")
		if id=="bootChange" then return "The split sole crosses in front of the poles. The square heel pivots on the spot and follows it back. Two people changed sides while the weight was off their hands." end
		if id=="levelCare" then return "Tip the board and anyone lying on it would slide towards the lashings. All four grips had to come down together." end
		return "Tal's field note  /  Put a hand under each corner. Now ask your two front bearers to swap. Where do you put the weight while they walk round one another?"
	end
	if id=="testLoad" then
		add("Drag it while the front pair move.","drag")
		add("Tip it onto one edge.","onEdge")
		add("Set it down flat. Exchange places.","setFlat",not f.levelled and "levelled" or nil)
		return "Account for the flat print and all four sets of finger marks. The split sole changes sides with the square heel."
	end
	if id=="drag" or id=="onEdge" then
		add("Try another way.","testLoad")
		return id=="drag" and "Dragging cuts two furrows. The clay beyond the print is smooth." or "One pole bites deep. Two of the handprints are left in midair."
	end
	if id=="setFlat" and f.levelled then
		if not f.hands then
			add("Wait until the weight comes off your hands.","pause","hands",nil,"wait")
			add("Continue without waiting.","moveOn","hands",nil,"continue")
		end
		return "The board settles level. Four sets of fingers slide out from underneath the poles. The two front bearers cross. The trail continues to the north stand, 6860, -2892."
	end
	if id=="pause" and f.hands=="wait" then
		return "For an instant somebody takes the other end. The frame is only a drawing. The ache in your fingers takes a little longer to go.\n\nNorth stand   6860, -2892"
	end
	if id=="moveOn" and f.hands=="continue" then return "The square heel leads again. Follow it to the north stand, 6860, -2892." end
end

local function north(id,f,add)
	if id=="northPrint" then
		add("Match the bird and both missing rivets.","sealFront",not f.bird and "bird" or nil)
		return "A bird is common on these hinges. This one lacks a fork of its tail. Two gaps sit exactly where the rivets were missing at the shelter. The cord at the latch is still wound round a pole."
	end
	if id=="sealFront" and f.bird then
		add("Turn the strip over.","waterIssue",not f.water and "water" or nil)
		return "Receiving station  /  Four bearers. Four issues of water.\nAt the edge a stylus stroke hooks round onto the back."
	end
	if id=="waterIssue" and f.water then
		add("Compare the broken corner with slip B.","sealFit")
		return "One more issue of water. The clerk squeezed the last entry into the space behind the four tallies.\nUnable to walk. Received alive.\nIs it the same party?"
	end
	if id=="sealFit" and f.water then
		add("Match the straight edge to the ruling.","sealEdge")
		add("Seat the corner in the forked break.","joinedReceipt",not f.corner and "corner" or nil)
		return "The labour office seal is missing one corner on B. Compare the receiving strip with the dispatch ordering people who could not march to remain at the gate."
	end
	if id=="sealEdge" then
		add("Try the old fracture.","sealFit")
		return "The lines agree but the seal is cut in half. The office ruled hundreds of slips this way."
	end
	if id=="joinedReceipt" and f.corner then
		add("What can we establish?","finding")
		return "The branch closes around the same grain of grit. This receipt belongs to the last dispatch. Four walked. A fifth issue of water was entered here for someone carried in alive."
	end
	if id=="finding" and f.corner then
		add("They sold the doors for firewood.","firewood")
		add("They brought everyone through.","everyone")
		add("At least one person unable to walk crossed alive.","correction",not f.received and "received" or nil)
		return "What can the joined receipt and the door impression prove together?"
	end
	if id=="firewood" or id=="everyone" then
		add("Try a narrower conclusion.","finding")
		return id=="firewood" and "This door reached the other end with the poles still lashed to it. The marks tell us nothing about a sale." or
			"One receipt survived. There is no record of the next collection. We cannot account for everyone else."
	end
	if id=="correction" and f.received then
		add("Look down the road from the photographer's position.","view")
		return "Ona  /  Could you say that again, Director? Tal's listening now.\n\nBex  /  Put the gate back on my plan. Leave the hole where it is. I made it."
	end
	if id=="view" and f.received then
		return "Three views of empty ground, taken from this step. Now you can pick out the gate, the place where they changed hands and the cut of the pit halfway down the lane. The last picture catches the end of a boot."
	end
end

local function decision(id,f,add)
	if id=="workshop" then
		add("Preview Bex's doorway at the outpost.","doorQuote")
		add("Preview Tovan's working carrier in Dreshdae.","carrierQuote")
		if f.workshop then add("Review my draft for "..workshops[f.workshop]..".","draft") end
		add("Keep thinking.","defer")
		return "Bex  /  The Ministry can pay for one full-size reconstruction. Both workshops keep the complete drawings. What do you want people to be able to do with the copy?"
	end
	if id=="doorQuote" or id=="carrierQuote" then
		local door=id=="doorQuote"
		local choice=door and "doorway" or "carrier"
		if f.workshop==choice then add("Review my instruction.","draft")
		else add("Draft an instruction for "..workshops[choice]..".","draft","workshop",nil,choice) end
		add("Compare the other quotation.","workshop")
		add("Keep thinking.","defer")
		if door then return "Bex  /  I can reproduce the jamb, right down to the patch that fouled the latch. Visitors can take the door down themselves. It stays in the teaching room. Nobody at the quarry gets a working frame." end
		return "Tovan  /  I'll put it in the hands of every freight crew in Dreshdae. I'll have to change the fittings before I let anyone ride on it. Bex gets a tracing for the wall."
	end
	if id=="draft" and f.workshop then
		add("Authorise the reconstruction and send the report.","confirmMarch")
		add("Change the instruction.","workshop")
		add("Keep thinking.","defer")
		return "Unsent instruction  /  "..workshops[f.workshop].."\n"..(f.workshop=="doorway" and "Build the doorway as it stood at the shelter." or "Build a working carrier with modern fittings.").."\nThe originals and both drawings stay in the archive."
	end
	if id=="confirmMarch" and f.workshop then
		add("Confirm "..workshops[f.workshop]..". Receive 750 credits.","filedMarch","filed",nil,f.workshop)
		add("Change the instruction.","workshop")
		add("Keep thinking.","defer")
		return "Final transmission to "..workshops[f.workshop]..". This assigns the season's only reconstruction. Once sent, the workshop cannot be changed."
	end
	if id=="defer" then return "Nothing sent. The crossing is on file. Return to the north stand or the abandoned camp at W when you're ready." end
end

local function archive(p,k,id,f,add)
	if id=="papers" then
		add("Compare the old survey and corrected plan.","court")
		add("Unfold the door assembly.","assembly")
		add("Read the receiving slip and workshop receipt.","receipt")
		if f.filed=="doorway" then add("Mark Bex at the outpost.","mark_bex",nil,"bex")
		else add("Mark Tovan in Dreshdae.","mark_tovan",nil,"tovan") end
		return "The Last Procession  /  "..workshops[f.filed].."\nRevisit the three stops to retrace the crossing. The survey photographs are at the north stand."
	end
	if id=="assembly" then
		return "Outside face down. The bird and two empty rivet holes match both ends of the lane. Through the hinge loops, one rafter. At the empty latch sockets, a second, lashed in place. At the rest the leading pair changed sides."
	end
	if id=="receipt" then
		return "Four bearers. A fifth issue of water. Unable to walk, received alive.\n\n"..(f.filed=="doorway" and "Archaeological Outpost  /  Teaching doorway." or "Dreshdae  /  Working carrier.").."\nReport accepted. 750 credits deposited."
	end
	if id=="filedMarch" then
		add("Keep the receipt and drawings.","papers")
		return "Report sent. "..workshops[f.filed].." has the order. 750 credits deposited.\n\nTal  /  If you're going to make one, put the handles a bit farther out. You knock your knuckles on the other man's coming up the steps."
	end
	if id=="bexReturn" and k=="bex" then
		local ending=readScreenPlayData(p,"MorabandMinistry","ending")
		if ending=="release" or ending=="seal" then add("What can you put on the public record?","credit") end
		if f.filed=="doorway" then
			add("Try taking the door down.","student")
			return "Bex  /  Here. Put your hand where the two low cuts are. Now lift the latch. It catches on the third patch. I had to ask the fitter twice to put that fault back."
		end
		return "Bex  /  The tracing fills that wall. See the open circles? Those are Tovan's fittings. I put them in the caption. Someone in a hundred years might otherwise give us credit for inventing them."
	end
	if id=="student" and k=="bex" and f.filed=="doorway" then return "The first apprentice eases both poles into place and turns the board over. The little bird ends up outside, against the floor. Nobody had to tell her which way it went." end
	if id=="credit" and k=="bex" then
		return readScreenPlayData(p,"MorabandMinistry","ending")=="release" and "Bex  /  I could name the cutters in the Valley. Here all I can write is 'four bearers'. I wish I could credit the one who thought of using the doors." or
			"Bex  /  The Valley record stays sealed. The public can inspect this drawing, the order and my correction. No clearance needed."
	end
	if id=="nemiReturn" and k=="nemi" then
		if f.filed=="doorway" then return "Nemi  /  Bex sent me a drawing the size of a dinner plate. On the radio I start with the sound of a latch catching. Everyone here knows that sound." end
		add("Mark Tovan's cutting yard.","mark_tovan",nil,"tovan")
		return "Nemi  /  I told the apprentices I'm next. They asked what I weigh. I asked how much a sack of stone weighs."
	end
end

function M.links(k,id,f,add)
	if not f.doors then return end
	if not f.march then
		if tray(k) and (id=="question" or id=="city" or id=="site" or id=="book") then
			add("The Last Procession - walk the last party out.","offerMarch")
		elseif id=="book" or id=="question" then add("Find the start of The Last Procession.","findMarch") end
	elseif f.filed then
		if id=="site" and k=="bex" then add("Show me the Watchers exhibit.","bexReturn") end
		if id=="site" and k=="nemi" then add("What came of the reconstruction?","nemiReturn") end
		if id=="book" or id=="site" then add("The Last Procession - drawings and receipt.","papers") end
	elseif f.received and transmitter(k) and (id=="site" or id=="book" or id=="view" or id=="correction") then
		add("The Last Procession - review the workshops.","workshop")
		if f.workshop then add("Resume my unsent instruction.","draft") end
	end
end

function M.page(p,k,id,f,add)
	if not f.doors then return end
	if not f.march then
		if id=="findMarch" then
			add("Mark A - shelter tray.","mark_a",nil,"a")
			add("Mark B - dispatch case.","mark_b",nil,"b")
			return M.progress(f)
		end
		if id=="offerMarch" and tray(k) then
			add("Begin The Last Procession.","beginMarch","march")
			add("Leave the drawings here for now.","city")
			return "Ona set aside three moulds from the road. Take the shelter drawing to the south gate. Follow the prints to the north stand. Leave the route if you need to. Your last reading will be here when you get back."
		end
		return
	end
	if id=="beginMarch" then return "The radio falls quiet.\n"..M.progress(f) end
	local text
	if k=="gate" then text=gate(id,f,add)
	elseif k=="rest" and f.lift then text=rest(id,f,add)
	elseif k=="north" and f.hands then text=north(id,f,add) end
	if text then return text end
	if f.filed then return archive(p,k,id,f,add) end
	if f.received and transmitter(k) then return decision(id,f,add) end
end

return M
