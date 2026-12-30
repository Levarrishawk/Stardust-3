local C=require("screenplays.moraband.repository_case")
local F=require("screenplays.moraband.repository_forgery")
local Study=require("screenplays.moraband.repository_study")
local Courtesy=require("screenplays.moraband.repository_courtesy")
local Victor=require("screenplays.moraband.repository_victor")
local Hearing=require("screenplays.moraband.repository_hearing")
local After=require("screenplays.moraband.repository_aftermath")
local Receiving=require("screenplays.moraband.repository_receiving")
local Disposal=require("screenplays.moraband.repository_disposal")
local Expedition=require("screenplays.moraband.repository_expedition")
local D={}
local text={
	ct="CT-212  /  Imperial Archaeological Repository. Use the north door of the bunker, west of the cloning facility. Follow the ramp down to Iri Dast. A tour carries no obligations. Outpost security remains in effect.",
	reltha="Reltha  /  An original goes into a workshop. A copy comes out. Where's the original? Before you witness anything for Iri, ask to see the object. The bunker is just behind us.",
	iri="Iri Dast  /  Receiving. Inbound cases past the grille to Conservation. For lunch, turn back towards the entrance and take the side passage down. You can look round without signing.",
	q6="Q6-M  /  I route every object according to the most recent label. If you want an older destination you must ask for an older label.",
	box="A padded transport box with a folded sheet on the bottom. Ask Iri before disturbing the packing.",
	intake="The aide lowers the cover. The card reads 'Dust, location uncertain.' A smaller card requests the return of any dust lost in transit.",
	nails="The public drawer holds every nail from a single doorway, arranged by the height at which it was found.",
	talla="Talla Dey  /  We keep repairs here, even the bad ones. They tell us who had the thing next. The proof bench is under the lamp. The mask and textile drawer are on my side.",
	proof="Conservation. Proof bench under a lamp. A sheet of clear film lies over the intake photographs.",
	pins="A crooked pin holds a leather loop just clear of the wood below. Straighten it and the whole strap slips off.",
	mask="A funerary mask, a sales sheet and a square of transparent film. Talla has pinned the wrapping to the corner.",
	cloth="Bundles of cloth, hooks and three little lead tags. The tags have survived considerably better than the linen.",
	holl="Holl Brenn  /  The little loaves are for the teaching display. For lunch, go to the cart. The galley is closed to anybody who thinks they know a quicker way to make thirty-six of something.",
	cart="Today's lunch is stew with a heel of bread. Holl has written 'Edible' on the lid, twice.",
	rack="Three racks of student stamps. The galley staff keep them well away from the lunch cart.",
	pad="Public demonstration. The soft clay is for trial impressions. Ask Holl for a copy.",
	oven="A small training stove. On the shelf above, a row of loaves identical down to the last fleck of ash.",
	model="The Relief of Red Ford. A teaching model with a cart, a line of people and a ribbon of blue stone. Narration by Omor Rikan.",
	east="East directory. Look northwest for the model against the partition. For Civil A, go south to the foot of the east ramp. Turn east before climbing. The counter is through the door at the end.",
	west="West directory. Look northeast for the model against the partition. For Military C, go south to the foot of the west ramp. Turn west before climbing. For Returns D, follow this wall north to the far directory."
}
local guide={
	[5]="Receiving. Keep going past Iri and Q6-M for Conservation. To reach the galley, go back towards the surface ramp and take the side passage down. Turn off before the fork. The ramp up leads to the exit.",
	[6]="Conservation. From Receiving go straight through the crossing into the long workroom. Leave by the same passage. Go past Iri and take the passage down for the galley or continue to the ramp for the surface.",
	[7]="Galley. Return to the transfer hall. Follow the slope up for Receiving or go on to the fork. Both branches descend to the study hall. The model stands against the partition just north of the two directories.",
	[9]="Study hall. The model stands against the partition just north of the two directories. Take either uphill passage back to the transfer hall. The galley is off the level stretch. Keep climbing for Receiving, then take the ramp to the surface.",
	[10]="Civil A. Leave by the south door. Follow the passage west, then turn north at the ramp into the study hall. For Military C, cross the hall past the model to the west directory. Head south to the other ramp and turn west before climbing.",
	[11]="Military C. Leave by the south door. Follow the passage east, then turn north at the ramp into the study hall. For Civil A, cross the hall past the model to the east directory. Head south to the other ramp and turn east before climbing.",
	[12]="Archive B. The open reading desk is under the lamp in the first bay. Exit west. Go straight past the study hall turn, then turn north to Sergeant Nul. To return to the study hall, turn south at the first junction.",
	[15]="Deep Storage. Follow the long west passage to the very end. To return, follow it east, then south, east and south again to Security. Continue south past Nul, turn east and then south for the study hall.",
	[16]="Interview room. Leave south. Turn west and then south for Nul at Security. For the register and lamp, turn east instead. Take the far bend north and then go east into the large office. Look on the right.",
	[17]="Review office. The desk is north of the entrance to the large room. Return west to the bend, then south, west past the side door and south again for Security. Continue south past Nul. Turn east, then south to reach the study hall.",
	[14]="Security. Take the northwest door behind Nul for Deep Storage, northeast for the review office. For B, leave by the south passage and turn east. Continue east for B or turn south to return to the study hall.",
	[13]="Returns D. Leave through the east door. Turn south at the bend. Pass the far directory and follow the study hall back to the two terminals. Look along the partition just north of the terminals for the issue board and model."
}

function D.page(p,k,id,f,room)
	local rows={}
	local function add(label,dest,flag,way,value)
		rows[#rows+1]={label,dest,flag,way,value}
	end
	local body
	if id=="site" then
		body=Disposal.greeting(k,f) or Receiving.greeting(k,f) or After.greeting(k,f) or Hearing.greeting(k,f) or Victor.greeting(k,f) or Courtesy.greeting(k,f) or text[k] or Study.text[k] or Courtesy.text[k]
		C.site(k,f,add)
		F.site(k,f,add)
		Study.site(k,f,add)
		Courtesy.site(k,f,add)
		Victor.site(k,f,add)
		Hearing.site(k,f,add)
		After.site(k,f,add)
		Receiving.site(p,k,f,add)
		Disposal.site(k,f,add)
		Expedition.site(k,f,add)
		if MorabandCatalogue and MorabandCatalogue:station(k) then
			add(MorabandCatalogue:label(p),"catalogue_entries")
		end
		if k=="nails" then add("Why keep every nail?","height") end
		if k=="proof" then add("Try the repair demonstration.","mend") end
		if k=="iri" and readScreenPlayData(p,"MorabandHouse","returned")=="1" then add("Who mended the intake book?","blue") end
		if k=="intake" and readScreenPlayData(p,"MorabandCave","filed")=="1" then add("Check the Shyrack Cave receipt.","cave") end
	elseif id=="height" then body="The lowest nails are straight and bright. The upper ones are black with smoke. A child could have slipped under that smoke and opened the door."
	elseif id=="blue" then body="Iri  /  Den Iven did the binding. Said I could have all the blue thread except the last little bit. He keeps that wound round an old tram ticket."
	elseif id=="cave" then
		body=readScreenPlayData(p,"MorabandCave","order")=="hunt" and "Quarantine record. Shyrack Cave specimen order closed. The field report is on file." or
			"Shyrack Cave habitat survey received. The sample box came back empty, as requested."
	elseif id=="mend" then
		add("Polish away the pale seam.","polish")
		add("Leave the join visible under raking light.","light")
		body="Talla has repaired a broken tile. Turn the light across the surface or try a polish on the demonstration cast."
	elseif id=="polish" then
		add("Try the lamp instead.","mend")
		body="A pleasing finish. The apprentice promptly catalogues the cast as a single piece. Talla passes you the lamp."
	elseif id=="light" then body="A second break crosses the first. Someone cared enough about this tile to mend it twice."
	elseif id=="directions" then
		body=guide[room] or "North door of the bunker at -1753, -681. Follow the bends and go down the ramp. Turn past the side passage for Receiving. Iri Dast signs in witnesses. Visitors may tour without taking work."
		add("Study hall, Civil A, Military C and Returns D.","storesMap")
		add("Find Security and Archive B.","securityMap")
		add("Find the review office from Security.","officeMap")
		add("Find Mett and the intake lamps.","mMap")
		add("The Previous Expedition - Senna Rit and the crew.","eFile")
		add("Take the self-guided tour.","tour")
		add("Mark the Repository entrance.","door",nil,"door")
		add("Mark CT-212 at the shuttle.","port",nil,"port")
	elseif id=="tour" then
		body="1  Conservation. Try the lamp on the proof bench.\n2  Galley. Try two lifts at the soft clay pad.\n3  Study hall. Play Omor's model by the partition just north of the directories.\nYou can leave at any stop."
	elseif id=="door" then body="Repository north door   -1753, -681. Take the ramp down to Receiving."
	elseif id=="port" then body="Archaeological Outpost   -1715, -656. CT-212 stands by the freight scales."
	else body=Expedition.page(p,k,id,f,add) or Disposal.page(k,id,f,add) or Receiving.page(p,k,id,f,add) or After.page(k,id,f,add) or Hearing.page(k,id,f,add) or Victor.page(k,id,f,add) or Study.page(k,id,f,add) or Courtesy.page(k,id,f,add) or C.page(p,k,id,f,add) or F.page(p,k,id,f,add) end
	if not body then return end
	if id=="slip" and f.caption then body=After.nextStep(f) or Hearing.nextStep(f) or Victor.nextStep(f) end
	C.links(id,f,add)
	Victor.links(k,id,f,add)
	Hearing.links(k,id,f,add)
	After.links(k,id,f,add)
	Study.links(id,f,add)
	Disposal.links(k,id,f,add)
	if f.mettJob and (id=="site" or id=="slip" or id=="directions") then add("The Man in Receiving - case notes.","mFile") end
	if f.dispute and id~="papers" then add("Professional Courtesy - papers.","papers") end
	if f.job and id~="job" then add("An Excellent Forgery - case notes.","job") end
	if id~="site" then add("Continue here.","site") end
	if id~="directions" then add("Directions, tour and waypoints.","directions") end
	return body,rows
end

return D
