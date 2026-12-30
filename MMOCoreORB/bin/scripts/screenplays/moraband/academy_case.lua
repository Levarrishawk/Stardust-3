-- Each row is a private observation. Only the selected row can commit its named fact.
local C={}
local function outside(k) return k=="academy" or k=="omor" end
local function nextClue(f)
	if not f.intake then return "The Admissions Register. Enter from the forecourt. Look for the impression chest by the receiving tables." end
	if not f.buckle then return "Follow the queue through the far door of Receiving. Check the basket at the first pair of guardians." end
	if not f.roster then return "Enter the grand hall. Examine the duty roster chest in front of the obelisk." end
	if not f.bedding then return "The Dormitory. Facing the obelisk from the entrance, turn left. Follow the side corridor toward the rear and look among the bunks." end
	if not f.effects then return "Go back along the dormitory corridor toward the front. Match the effects in the chest by the shelves." end
	if not f.class then return "Read the next day's examination order on the repair shelf." end
	if not f.bothWings then
		if not f.firstWing then return "The First Examination. Both wings meet the rear cross-passage. Try the training rings or the frames in the holding wing, in either order." end
		return f.training and "Take the rear branch on the dormitory side. Pass the two tables and enter the side room with eight holding frames. Find the basket." or "Take the rear branch on the sanctum side. Examine the basket between the practice rings."
	end
	if not f.quota then return "Compare the examination and detention records at either training or holding basket." end
	if not f.ear then return "The Reward for Loyalty. Try Vassa's listening cup back at the dormitory repair shelf." end
	if not f.chain then return "Listen at the vessel along the wall at the rear crossing, where the lower corridor leads back to the grand hall." end
	if not f.watch or not f.advice then return "Take the lower corridor toward the obelisk. Examine the vessel just inside the grand hall's rear arch, below the gallery." end
	if not f.loss then return "The Master's Favourite. Enter the wing opposite the dormitory. Take the middle side room. Find the practice grip by the six-sided ring." end
	if not f.repairs then return "Take either staircase beside the obelisk. Follow the gallery across the back of the hall. Enter the upper arch and look sideways for the chest of plaques." end
	if not f.stand then return "Graduation. Continue through the upper antechamber. Look for the seal case beside the central ring between the rows of council chairs." end
	if not f.exit then return "Return to the antechamber plaque chest. Witness the departure on your way out." end
	if not f.folded then return "Descend to the grand hall. Pass the obelisk toward the entrance. Check the bedding basket at the guardians." end
	if not f.filed then return "Leave through Receiving. File your study with the forecourt reader or with Omor at the outpost." end
	return "Filed. Omor has kept your account of the class. You can revisit the evidence or read your closing scene here."
end

local function leads(p,k,f,add)
	if outside(k) then
		if not f.started then
			add("Take the case with private apparitions.","start","started","echo")
			add("Take the case using physical evidence only.","start","started","quiet")
			add("Leave the case with Omor.","close")
			return "Omor Rikan: I can account for thirty-two admissions and eight places to sleep. That's three whole dormitories missing. Will you find them? I'll pay 1,000 credits for a finished study.\n\nChoose how to investigate. Both versions preserve every finding. You can change presentation in the notebook."
		end
		if f.folded and not f.filed then add("Review the closing account.","review") end
		if f.filed then add("Read the filed account.","account") end
		if f.filed and f.village then add("Compare the rhyme Nemi recorded in Dreshdae.","rhyme") end
		if not f.filed then add("Mark the Academy forecourt.","mark") end
		return nextClue(f)
	end
	if not f.started then
		return "An abandoned school, stripped long ago. The Ministry reader on the entrance terrace holds Omor Rikan's study of the last class. You can also ask him at the Archaeological Outpost."
	end

	if k=="register" and not f.intake then
		add("Lay the four admission impressions side by side.","parallel")
		add("Place one impression over another.","intake","intake")
		return "Take the runner's place beside the four intake tables. Each impression has eight identical position marks. On each, a different quarter of the outer ring is worn smooth."
	elseif k=="guardians" then
		if f.exit and not f.folded then
			add("Inspect the folded strap.","folded","folded")
			return "The sand between the guardians has settled. One strip of cloth lies across the place where the queue began."
		elseif f.intake and not f.buckle then
			add(f.quiet and "Examine the buckle." or "Make room for the bedding carrier.","buckle","buckle",f.quiet and "quiet" or "echo")
			return "A narrow line of grit threads between the four sentinels. It stops at a buckle with a torn end."
		end
	elseif k=="hall" and f.buckle and not f.roster then
		add("Four rooms, eight places in each.","rooms")
		add("Four watches sharing the same eight places.","roster","roster")
		return "Only one dormitory door matches the register. At the obelisk four arcs have been drawn around a single set of eight hooks. Where did the thirty-two sleep?"
	elseif k=="bunks" and f.roster and not f.bedding then
		add("Start at the bunk by the wall.","bedding","bedding","wall")
		add("Start at the bunk by the aisle.","bedding","bedding","aisle")
		return "Eight bunks. Four separate hooks at the end of each. Nobody was meant to leave their bedding behind."
	elseif k=="shelf" and f.bedding then
		if not f.effects then
			if not f.sen then add("Fit the stitched strap to the buckle.","sen","sen") end
			if not f.tirra then add("Compare the practice grip to the glove.","tirra","tirra") end
			if not f.oren then add("Test the repair punch on the shelf latch.","oren","oren") end
			if not f.vassa then add("Rest the empty cup against the wall.","listen") end
			if f.matches>=2 then add("Ask Omor to match the remaining effects.","assisted","assisted") end
			return "A common repair shelf. Four rows of hooks bear the watch marks from Receiving. Each student had a personal mark. "..f.matches.." of four misplaced objects identified."
		elseif not f.class then
			add("Read the order scratched under the shelf.","class","class")
			return "Two bundles of bedding hang uncollected in each row. Somebody was in a hurry to mark down tomorrow's examination order."
		elseif f.quota and not f.ear then
			add("Put Vassa's cup against the corridor wall.","ear","ear")
			return "The cup has a thin spot where a thumb fits. Inside, in a cramped hand, 'Face the house. Leave your place for the one who comes back.'"
		end
	elseif k=="training" and not f.training then
		add("Take the first practice ring.","bout")
		add("Take the other ring and read the partner's cue.","otherRing")
		return "Two circles, six stands. One cue goes to the student being graded. A separate instruction goes to the partner."
	elseif k=="holding" and not f.holding then
		add("Compare the neighbouring restraint linings.","holding","holding")
		return "Eight holding frames. At the foot of one there are three unequal stitches. A dark line has rubbed off a glove on the frame beside it."
	elseif (k=="training" or k=="holding") and f.class and f.bothWings and not f.quota then
		add("Check the grip impressions.","grips")
		add("Compare transfer times.","times")
		add("Count the food issue.","food")
		return "Omor thinks the eight weakest were kept behind. Yet the favourite is beside Sen. Which observation would you challenge him with?"
	elseif k=="crossing" and f.ear and not f.chain then
		add("Compare this sound to the heel at the shelf.","chain","chain")
		return "There is a fresh groove in the reconstruction of the far wall. The steps continue at their usual pace. The dragging heel has stopped."
	elseif k=="arch" and f.chain and not f.advice then
		if not f.watch then
			add("Take the observer's position at the arch.","watch","watch")
			return "The corridor turns below the gallery. Somebody has cut a slot through the wall to the guarded side."
		end
		add("Reconstruct the bargain.","offer")
		return "The watch gap was deliberate. The organisers had enough time to agree on twenty-three separate routes."
	elseif k=="sanctum" and f.advice and not f.loss then
		if not f.grip then
			add("Rehearse the bout with the normal grip.","grip","grip")
			return "Two impressions of Tirra's glove survive on the ring. One seam appears on the wrong side."
		end
		add("Reverse the wrap and repeat the stroke.","loss","loss")
		return "The ordinary stroke clears the guard every time. Sen's name was entered on the detention sheet one bout earlier."
	elseif k=="landing" then
		if f.stand and not f.exit then
			if f.stand=="graduate" and not f.quiet then
				add("Listen to the graduate.","voice")
			else
				add(f.quiet and "Reconstruct the departure from the records." or "Let the class pass.","departure","exit",f.quiet and "quiet" or "echo")
			end
			return "Beyond the gallery the doors stand open. You chose a place in the account. Your body stays here on the landing."
		elseif f.loss and not f.punch then
			add("Compare the cuts to Oren's tool.","punch","punch")
			return "The hunters' route plaques have been repaired repeatedly. Every original border has a line of three-toothed punch marks."
		elseif f.punch and not f.repairs then
			add("Overlay the earliest and latest repair rubbings.","repairs","repairs")
			return "The same graduate's seal occurs on three repair orders spanning fifty years. The last strokes are short and braced."
		end
	elseif k=="council" and f.repairs and not f.stand then
		if not f.balance then
			add("Eight held. Twenty-four departed. Nobody presented.","absent")
			add("Eight held. Twenty-three departed. One presented.","balance","balance")
			add("Eight held. Twelve departed. Twelve presented.","chairs")
			return "Twelve chairs face a single worn place on the floor. Put all thirty-two admissions on the plan. Account for the students, the departures and the presentation."
		elseif not f.order then
			add("Fit the graduate's seal to the repair orders.","order","order")
			return "One seal was struck. It carries the same personal mark as the key to the repair shelf."
		end
		add("At the gate with Vassa.","gate")
		add("At the holding door with Tirra.","door")
		add("Beside Oren.","graduate")
		return "Where will you stand as the class leaves? You may consider each position before choosing. Nothing here tells us who survived."
	end
	return "Dust has settled in the worn places.\n\n"..nextClue(f)
end

local people={
	sen="Sen Venn. Three unequal stitches join his bedding to the buckle. He spent his rest period mending things. His sister made him promise he would stop.",
	tirra="Tirra Venn. The favourite wrapped the grip with the seam against her palm. It left a dark line inside her glove. She could prepare one in her sleep.",
	oren="Oren Tal. A broken centre tooth and a burr on the left match a dent in the latch. Everybody lent him their gear. He held the key.",
	vassa="Vassa Rhel. The cup magnified every fourth footstep. She could recognise the guard by the drag of his heel four turns before he reached the door."
}

local function examination(id,add)
	if id=="bout" then
		add("Finish the prescribed movement.","finish")
		add("Break the stroke and help the other student up.","help")
		return "Your partner drops a weapon and falls. Your instruction is to finish the stroke without a pause."
	elseif id=="finish" or id=="help" then
		add("Exchange positions.","partner")
		return id=="finish" and "The examiner marks a clean finish. The other student is still on the ground." or "A black mark against your name. There is no entry beside your partner's."
	elseif id=="partner" or id=="otherRing" then
		add("Try the acting student's role.","bout")
		if id=="partner" then add("Compare the two instructions.","training","training") end
		return "Your partner's slip reads, 'At the third count drop your guard and fall. Do not warn the candidate.'"
	elseif id=="training" then
		return "Only the acting student was graded. Helping or missing the stroke earned a black mark. The fall was arranged."
	elseif id=="grips" or id=="times" or id=="food" or id=="weakest" then
		add("The eight weakest must have failed.","weakest")
		add("Two places were reserved per watch before the test.","quota","quota")
		local clues={
			grips="The favourite's grip has been rewrapped. Her entry comes immediately after Sen's.",
			times="All eight transfer orders predate the first bout. Each watch was assigned two frames.",
			food="The kitchen set aside eight portions the night before. It sent two with each watch.",
			weakest="Later black marks were ignored. How could the cook have known the result a day early?"
		}
		return clues[id]
	elseif id=="quota" then
		return "The first two black marks in each watch meant detention. All later marks were ignored. Eight held, twenty-four left. Why did the guard suddenly miss a round? Check Vassa's cup back at the repair shelf."
	end
end

local function observation(p,id,f,add)
	local c=CreatureObject(p)
	if people[id] then
		local extra=id=="oren" and c:hasSkill("crafting_artisan_novice") and " An artisan can feel the burr catch when the tool is lifted." or ""
		return people[id]..extra
	elseif id=="start" then
		return "Omor: Bring me the story of the class. Keep the small details. People always leave those out.\n\nUse Examine on the old cases, baskets and vessels. Your notebook includes room directions and your observations. Start beside the intake tables in Receiving."
	elseif id=="mark" then
		return "Academy forecourt at -1198, -1224. Inside, follow the room descriptions in your notebook."
	elseif id=="parallel" or id=="rooms" then
		if id=="parallel" then add("Superimpose the four impressions.","intake","intake") end
		return "Four identical rooms would require three more doorways. The masonry around the only matching entrance has never been cut."
	elseif id=="intake" then
		return "The worn arcs complete a single turn. An attendant has added, 'Keep the bedding moving.' Follow the line of grit between the four sentinels."
	elseif id=="buckle" then
		local line=f.buckle=="quiet" and "Four hand marks overlap on the buckle. The bedding was passed from watch to watch." or "A student carrying bedding turns sideways to let you through. 'Have they put you on nights too?' When you turn, there is only sand."
		return line.." Three unequal stitches hold the strap together. Look for the roster before the obelisk."
	elseif id=="roster" then
		return "Four watches of eight. The next watch took over the same bunks. If four people shared a bed, how did they keep their possessions apart?"
	elseif id=="bedding" then
		local line=f.bedding=="wall" and "The wall bunk has a catch where a strap tore." or "The aisle bunk was mended with a length of bedding cord."
		return line.." Three unequal stitches lead to the common repair shelf. Follow the dormitory corridor back toward the front of the building."
	elseif id=="listen" or id=="sleep" then
		add("Face the sleeping room.","sleep")
		add("Turn the rim toward the corridor.","vassa","vassa")
		return id=="listen" and "The rim has a worn flat spot. Which side of the wall was the owner listening to?" or "Eight people breathing. No change in the rhythm. A thumbprint on the rim faces the corridor."
	elseif id=="assisted" then
		return "Omor matches the remaining watch marks. Sen had the strap, Tirra the grip, Oren the punch and Vassa the cup. The complete sketches are in your notebook."
	elseif id=="class" then
		return "Sen: 'If I get through before you, I'll save you a place.'\nTirra: 'If you get through before me, I'll never hear the end of it.'\n\nThe argument is scratched under the shelf beside the order of the bouts. Two from each watch never came back for their bedding."
	elseif id=="holding" then
		local line=c:hasSkill("science_medic_novice") and " Your medical training tells you the pad takes pressure off a wrist." or " The patch cushions a wrist."
		return "Two frames per watch, assigned before the examination. Sen used his three stitches to pad a restraint for the next prisoner."..line.." The grip seam on the next lining belongs to Tirra."
	elseif id=="ear" then
		return "At the shelf the guard drags his heel every fourth step. Vassa used the silence between rounds to guide people out. Check the listening vessel at the rear crossing."
	elseif id=="chain" then
		local line=c:hasSkill("outdoors_scout_novice") and " As a scout you recognise a drag without the matching weight of a footprint." or " The scrape continues across an unbroken patch of dust."
		return "A metal weight on a chain was drawn along the far wall."..line.." Follow the line of pull to the vessel below the grand hall gallery."
	elseif id=="watch" then
		local hint=f.lesson and " Omor: Just as in the classroom. Check who can see the whole exercise." or ""
		add("Reconstruct the bargain.","offer")
		return "Only someone on the guarded side could have pulled the chain. The gap was left for the students to find. Twenty-three trusted Oren with the addresses of their second night's lodgings."..hint
	elseif id=="offer" then
		add(f.quiet and "I would warn Vassa." or "Warn Vassa.","warn","advice","warn")
		add(f.quiet and "I would tell him to accept." or "Tell Oren to take the bargain.","accept","advice","accept")
		add(f.quiet and "Offer no advice." or "Stay outside the memory.","silent","advice","silent")
		if f.quiet then
			return "A release order for eight, conditional on the routes. The master signed before the patrol gap. Oren's mark is on the receipt for the addresses. The holding officer never countersigned. What advice would you have given?"
		end
		return "A master offers eight prisoners in exchange for the routes.\n\nOren: 'If you let them go, I'll tell you where we were going to...'\nThe master: '...sleep on the second night. Yes. Start there.'"
	elseif id=="warn" or id=="accept" or id=="silent" then
		local line=f.quiet and "You record your advice in the margin." or ({warn="Vassa wraps the cup in cloth.",accept="Oren asks you to stand witness.",silent="The exchange continues without you."})[id]
		return line.." Oren gave the master the routes. The holding officer never signed the release. Twenty-three went out. He waited at the gate. The eight never came. Did Tirra know why she had been sent away?"
	elseif id=="grip" then
		add("Turn the wrap over. Repeat the stroke.","loss","loss")
		return "The seam presses into the palm. The guard clears the hand. Sen was taken one bout earlier. The second place in their watch was still open."
	elseif id=="loss" then
		return "The reversed seam catches exactly where the examination sheet records her loss. Tirra made sure she went in with her brother. Nothing shows she knew about the bargain. Take the stairs beside the obelisk."
	elseif id=="punch" then
		add("Overlay two different repairs.","repairs","repairs")
		return "Every erasure shows two outer teeth and a burr on the left, just like the shelf latch. Three repair orders bear a graduate's seal. Fifty years separate the first from the last."
	elseif id=="repairs" then
		return "The student's own mark survives on every plaque. Directions, family names and places of refuge are gone. The oldest cuts are deep. The last were made in short, braced strokes. Whose seal admitted them to this gallery?"
	end
	return examination(id,add)
end

local positions={gate="at the gate with Vassa",door="at the holding door with Tirra",graduate="beside Oren"}
local findings={
	gate="The patrol deliberately let the class leave. Omor files the sequence of the watch.",
	door="Tirra arranged her loss. Omor restores the paired examination marks to his drawing.",
	graduate="Oren spent a lifetime cutting out the routes. Omor leaves his motive open."
}

local function scene(f)
	if f.exit=="quiet" then
		local detail={
			gate="The roster holds the hunters inside until all twenty-three departures have been entered.",
			door="Two consecutive transfer times, one rubbed glove, three stitches. The siblings were assigned neighbouring frames.",
			graduate="The seal appears on the order to guide the hunters and on the repairs meant to frustrate them."
		}
		return "Physical reconstruction "..positions[f.stand]..". "..detail[f.stand]
	end
	if f.stand=="gate" then
		return (f.advice=="warn" and "Vassa has wrapped the cup in cloth." or "Vassa lifts the empty cup. 'Listen.'").." The students pass. The hunters wait for the last footstep to die away before they move."
	elseif f.stand=="door" then
		return "Sen whispers through the holding door, 'Did we win?'\nTirra: 'I got us the same shift.'\nYou leave before the door opens."
	end
	local line=f.advice=="accept" and "Oren: 'You said you'd be my witness.'" or "Oren turns to the empty space beside him."
	return line.." 'Could I ever have bought eight lives with twenty-three addresses?' "..(f.exit=="answer" and "You tell him the holding officer never signed. He closes his hand over the seal." or "You leave him waiting.")
end

local function account(f)
	local source=f.exit=="quiet" and "Reconstruction" or "Witness account"
	return "32 admitted. Eight detained. Twenty-three departed. One graduated. Survival unknown.\n"..source.." "..positions[f.stand]..". "..findings[f.stand]
end

local function graduation(id,f,add)
	if id=="chairs" or id=="absent" then
		return id=="chairs" and "The chairs belong to the council. The floor has one standing mark. Check the twenty-three routes." or "There are only twenty-three destinations. The organiser stayed to collect the prisoners."
	elseif id=="balance" then
		add("Fit the presentation seal to the repairs.","order","order")
		return "Eight held, twenty-three allowed to leave, one left standing. The seal on the council floor bears the mark of the repair shelf key."
	elseif id=="order" then
		return "Oren Tal. Only graduate. First assignment, guide the hunters to the second night's lodgings. He spent much of his life erasing the routes he gave them. The last one is barely touched. It leads to a house long since swallowed by the desert.\nThe escape was his examination."
	elseif positions[id] then
		add("Choose this position.","stand","stand",id)
		return "Stand "..positions[id]..". "..(f.quiet and "You will reconstruct the departure from the material record." or "You will see the class leave.").." Return to the case to consider another position."
	elseif id=="stand" then
		return "Your place is "..positions[f.stand]..". Return to the plaque chest on the upper landing. No record can tell us whether any of the twenty-three got away."
	elseif id=="voice" then
		add("Tell him about the unsigned order.","answer","exit","answer")
		add("Leave him waiting.","wait","exit","wait")
		return "Oren asks, 'Could I ever have bought eight lives with twenty-three addresses?'"
	elseif id=="departure" or id=="answer" or id=="wait" then
		return scene(f).."\n\nDescend to the guardians. Look for the bedding carrier."
	elseif id=="folded" then
		return "The strap has been folded so the uneven stitches lie on the inside. Where the carrier should be there is only sand. Take the account through Receiving to the reader or to Omor."
	elseif id=="review" then
		if f.folded and not f.filed then add("File the study with Omor. Receive 1,000 credits.","filed","filed") end
		return account(f)
	elseif id=="filed" or id=="account" then
		add("Read the departure again.","departure")
		return "The Last Class. "..account(f).."\nOmor: 'I was going to call it the last class in the Academy. I can only prove it's the last one we can trace in this wing.'"
	elseif id=="rhyme" then
		return "Vassa's cup and the game of Red Sands share a line. 'Leave your place for the one who comes back.' Nemi remembers playing until the last child was home. The dates cannot be matched. There is no proof this class reached Dreshdae."
	end
end

local function notebook(id,f,add)
	if id=="notes" then
		add("Floor plan and route","map")
		if f.intake then add("Admissions and watches","admissions") end
		if f.bedding then add("Sketches of the four students","students") end
		if f.firstWing then add("Training and detention","test") end
		if f.ear then add("The patrol and the bargain","patrol") end
		if f.grip then add("The grip and the erasures","marks") end
		if f.order then add("The graduate's orders","orders") end
		if f.exit then add("Revisit the departure","departure") end
		if f.filed then add("The filed account","account") end
		if not f.exit then
			if f.quiet then add("Allow future private apparitions","echo","mode","echo")
			else add("Use only physical evidence from here","quiet","mode","quiet") end
		end
		return nextClue(f)
	elseif id=="echo" or id=="quiet" then
		return f.quiet and "Further scenes will use only physical evidence. Your earlier observations remain." or "Private apparitions enabled. All discoveries remain available in writing."
	elseif id=="map" then
		return "Face inward from Receiving. Guardians lead to the obelisk. Left wing, dormitories. Right wing, sanctum. Both reach the lower rear crossing. Rear branches lead to holding on the dormitory side and training on the sanctum side.\n\nThe two stairs beside the obelisk lead up to the gallery. Use the upper arch for the antechamber and council."
	elseif id=="admissions" then
		return "Four arcs complete a turn. The attendant kept the bedding moving."..(f.buckle and " Three unequal stitches on the buckle." or "")..(f.roster and " Four watches shared eight bunks." or "")
	elseif id=="students" then
		for _,key in ipairs({"sen","tirra","oren","vassa"}) do
			if f[key] or f.assisted then add(people[key]:match("^[^.]+"),"portrait_"..key) end
		end
		return f.class and "Two bundles remain in each row. Sen promised Tirra a place." or "The repaired bedding leads to a shared shelf. Completed matches appear here."
	elseif id:sub(1,9)=="portrait_" then
		local key=id:sub(10)
		if f[key] or f.assisted then return people[key] end
	elseif id=="test" then
		return (f.training and "The partner was ordered to fall. Only the acting student was graded. " or "")..(f.holding and "Eight frames were assigned before the exam. Two per watch. " or "")..(f.quota and "The first two black marks filled the quota." or "")
	elseif id=="patrol" then
		local reply={warn="You warned Vassa.",accept="You advised Oren to accept.",silent="You offered no advice."}
		return "The guard dragged a heel every fourth step."..(f.chain and " A chain imitated the patrol." or "")..(f.watch and " The guard controlled the gap. Oren held twenty-three routes." or "")..(f.advice and " He gave them up for a promise to release eight. The eight never came. "..reply[f.advice] or "")
	elseif id=="marks" then
		return "Tirra's usual grip cleared the guard."..(f.loss and " She reversed the seam to follow Sen into detention." or "")..(f.punch and " Two teeth and a burr match Oren's punch." or "")..(f.repairs and " Fifty years of erasures. Only the directions and family names were destroyed." or "")
	elseif id=="orders" then
		return "Oren Tal alone graduated. His first assignment was to lead the hunters to the second night's lodgings. The surviving marks cannot tell us who escaped."
	end
end

function C.page(p,k,id,f,add)
	if id=="site" then return leads(p,k,f,add) end
	return observation(p,id,f,add) or graduation(id,f,add) or notebook(id,f,add)
end

return C
