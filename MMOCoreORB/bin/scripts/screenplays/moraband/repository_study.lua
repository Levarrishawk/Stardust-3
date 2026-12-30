-- The Red Ford working copy. Public visits can establish the observations
-- independently. Filing an objection opens the case and credits those visits.
local Study={}
Study.text={
	civil="Municipal bakehouse  /  A. A shallow bowl of flour, three counters and a stack of trial cards. Each counter stamps a different receipt.",
	military="Military returns  /  C. The ties came in rolled together. The creases are still sharp enough to tell which strip went round the outside.",
	returns="Returns  /  D. The clerk has cleared an aisle by putting everything marked 'REJECT' on the light table. There are several very good photographs.",
	far="West end of the long study hall. For Returns D keep going north. Take the passage at this end and turn west through the side door. The clerk keeps the rejects in the first bay.",
	issue="Red Ford  /  Working copy. A city oven, a cart on rails and a little brass hatch with a latch on the outside. The guards have slings over their shoulders."
}

local function nextStep(f)
	if not f.civil or not f.ties then
		if f.civil then return "Civil chart saved. Sort the cloth ties in Military C, off the west ramp. Follow the west directory's directions." end
		if f.ties then return "Company return saved. Try the guarded issue at the municipal counter in Civil A, off the east ramp. Follow the east directory's directions." end
		return "The Other Side of the Counter. Check the bakehouse chart in Civil A and sort the ties in Military C. Take either first. From the east directory go south to the ramp and turn east for A. From the west directory go south to the ramp and turn west for C."
	end
	if not f.compared then return "The chart and the ties are in your notes. Compare them here. What can you tell about the bread from a soldier's return?" end
	if not f.requested then return "Check the cropped photograph and ask Returns for the missing edge." end
	if not f.frame then
		if f.wide then return "Attach your saved wide print to the request. The photographer's thumb is in it." end
		return "A Loaf for Every Man. Follow the long study hall north to the far directory. Go on to the west door of Returns D. Check the rejected plates in the first bay."
	end
	if not f.issued then return "Run a single day on the issue board or the model along the partition north of the study hall directories. The slings stay where you left them." end
	if not f.caption then return "The board is full. Enter a provisional caption on this slip. Leave the final outcome open." end
	return "Working caption filed. The city fed four disarmed companies under guard. The terms of their release, if any, are unknown. Security still holds the stamp."
end

local function stores(k,id,f,add)
	if k=="civil" then
		if id=="chart" or id=="home" or id=="market" or id=="hatch" then
			add("Issue to a household.","home")
			add("Sell at market.","market")
			add("Pass through the guarded hatch.","hatch")
			if id=="home" then return "Three reeds. At the foot of each stem the impression runs straight into the crust. The woman at the counter gives up a household token." end
			if id=="market" then return "Three reeds inside a circle. A drop of oil keeps the flour from sticking to the coin." end
			if id=="hatch" then
				add("Read the baker's note and keep the chart.","baker",not f.civil and "civil" or nil)
				return "Three reeds over a short bar. The hatchkeeper bolts the door, pulls his tally out of the slot and slides it under the baker's ledger."..
					(f.clean and " A perfect match for the straight lift at Holl's pad." or "")
			end
			return "Municipal ovens of Red Ford. Same dough, same bakehouse. Press a receipt for each kind of issue. Find the one that carries a short bar."
		end
		if id=="baker" then
			add("Try another issue.","chart")
			return "Baker's hand, in the margin  /  Eight collectors. Gave them their own suppers at the side counter. One tried to get in line a second time. I know the fellow. He's my brother.\n\nChart saved. Only the guarded hatch uses the bar."
		end
	end
	if k=="military" then
		if id=="ties" or id=="fifth" or id=="readRoll" then
			add("Start a fifth company with the long strip.","fifth")
			add("Unwrap the register. Sort the single signs.","sort")
			add("Ask Omor's recording to read the return.","readRoll")
			if id=="fifth" then return "There is no fifth row to tie it to. The two ends meet round the closed book. Counting that strip again would count every soldier twice." end
			if id=="readRoll" then return "Omor  /  Hook, twenty-four present. Ladder, twenty-four. Split ring, twenty-four. Long tooth, twenty-four. Total present, ninety-six. The broad piece with all the signs on it is the cover." end
			return "Four short ties, one sign apiece. Hook, ladder, split ring, long tooth. The long strip bears all four. Where does it belong?"
		end
		if id=="sort" then
			add("Join the hook and tooth into one company.","joined")
			add("Match each sign to its own row.","muster",not f.ties and "ties" or nil)
			return "A hook on a blue cord and a long tooth on another blue cord. Ladder and split ring each have their own cord. The page headings repeat the shapes. Each heading has a line for twenty-four names."
		end
		if id=="joined" then
			add("Sort by sign again.","sort")
			return "The cords match. The names below the hook and tooth are different. One of the two rows would be left without a tie."
		end
		if id=="muster" then return "Hook, ladder, split ring, long tooth. Twenty-four soldiers present in each of four companies, ninety-six in all. The long strip folds round the register. Return saved." end
	end
	if k=="returns" and id=="rejects" then
		add("Keep the whole print, thumb and all.","wide",not f.wide and "wide" or nil)
		add("Crop the thumb out again.","trim")
		return "Rejected frame  /  A thumb, in very sharp focus. Beyond it, the corner of a board that the exhibition print cuts off. Eight separate leaves lie fanned out beneath the board."
	end
	if id=="trim" then
		add("Put the margin back.","rejects")
		return "The thumb vanishes. So does the entire right side of the account."
	end
	if id=="wide" or id=="frame" or id=="margin" then
		return "Full frame  /  A crossed weapon over four signs. Hook, ladder, split ring, long tooth. A separate hatch bears the bar. Eight watch badges hang over a side counter. The same entries repeat on eight daily leaves."..
			(f.frame and "\n\nRun just one day on the study hall model." or "\n\nWide print saved.")
	end
end

local function notes(id,f,add)
	if id=="slip" then
		add("What have I established?","facts")
		add("What am I assuming?","doubts")
		add("Read the original correction.","finding")
		add("Read the chart and return so far.","observations")
		if f.frame then add("Inspect the photograph again.","margin") end
		return nextStep(f)
	end
	if id=="observations" then
		return (f.civil and "Civil A  /  City ovens. Only the guarded hatch adds a bar. Eight collectors ate separately." or "Civil A  /  Chart outstanding.").."\n\n"..
			(f.ties and "Military C  /  Four companies of twenty-four, ninety-six present. The long strip is a cover." or "Military C  /  Return outstanding.")
	end
	if id=="doubts" then
		add("Did the commander own the ovens?","owner")
		add("Is a muster a receipt for bread?","ration")
		if f.issued then add("What became of the commander?","fate") end
		return "Check a proposed attribution against the record. A conclusion can be too large even when all its details are right."
	end
	if id=="owner" then return "The commander's cuff carries three reeds. The municipal counter issues bread under the reeds. A badge cannot establish ownership of a bakehouse." end
	if id=="ration" then return "A muster counts soldiers present. Nothing on the return says who gave them their next meal. You need an issue record for that." end
	if id=="weigh" then
		add("The commander owned the ovens.","owner")
		add("The return proves the soldiers ate this bread.","ration")
		add("City ovens. Ninety-six soldiers. Diners unknown.","compared","compared")
		return "The bakehouse belongs to Red Ford. Four companies muster ninety-six soldiers. At the guarded hatch the baker adds a bar. How much of the story can you put your name to?"
	end
	if id=="compared" or id=="crop" then
		return "Catalogue photograph  /  The city baked it. We still need to know who ate it. At the very edge, behind the baker's shoulder, half a hook and a ruled line. Somebody trimmed an issue board out of the picture."
	end
	if id=="requested" then return "Returns D acknowledges your request. Rejection slip  /  Assistant's thumb visible in foreground. File with full plates."..(f.wide and " Your saved print matches." or " Check the light table beyond the far directory.") end
	if id=="captionDraft" then
		add("The commander was executed.","fate")
		add("The city won the war.","victory")
		add("The city fed four disarmed companies under guard.","preview")
		return "Provisional correction  /  Choose a caption to review. You can still change it before filing."
	end
	if id=="fate" then return "The crossed weapon tells us the men gave up their arms. No sentence survives. The commander might have gone home in an exchange." end
	if id=="victory" then return "A city can hold prisoners on the day it surrenders. These eight leaves say nothing about who won the war." end
	if id=="preview" then
		add("File this working caption for 250 credits.","caption","caption")
		add("Change the wording.","captionDraft")
		return "The city fed four disarmed companies under guard.\n\nThe caption leaves open what happened after the eighth day. The Ministry will pay for the reconstruction."
	end
	if id=="caption" then return "Provisional caption filed. 250 credits deposited.\n\nIri  /  I gave the clerk the new line. He read it twice and went off to get his lunch." end
end

local signs={"Hook","Ladder","Split ring","Long tooth"}
local function issue(id,f,add)
	if id=="demo" then
		if f.frame then add("Back to my board.","board") end
		return "Omor  /  Watch my hands. Side counter first. Eight suppers for the watch. I take two empty slings back to the city oven, put twelve loaves in each and pass them through the hatch to the hook. Twenty-four fed. Do the same for the other three signs. I'll put yours back as you had it."
	end
	if not f.frame then return end
	if id=="guards" or id=="cartWall" then
		add("Take that move back.","board")
		if id=="guards" then return "Eight watch suppers sit untouched on the side counter. The baker reaches over and lifts his brother out of the line. 'You don't collect twice.' Your last good move stands." end
		return "The axle hits the wall. The cart is wider than the hatch. Omor's voice carries on down an empty street. Your last good move stands."
	end
	if id=="run" then
		add("Look at the weapon racks.","racksEnd")
		add("Reopen the board.","board")
		return "Omor, recorded  /  And here the grateful citizens receive their first meal in eight days.\n\nThe last little figure turns its back on the narrator and passes its loaf through the bars. All four companies have eaten. The weapon racks are on the guards' side of the wall."
	end
	if id=="racksEnd" then return "The soldiers' weapons are stacked outside the bars. The only way out has a bolt on the city side. Nobody has recorded the terms on which it might be drawn." end
	if id~="board" and id~="serve" and id~="load" and id~="fill" and id~="undo" and id~="reset" then return end
	-- Each digit remembers the end of a move. Filling several rows is one move.
	local history=f.board or "0"
	local step=tonumber(history:sub(-1))
	local body="One day's issue  /  Red Ford\n"
	if step==0 then
		body=body.."Eight guards on watch. Eight suppers at the side. Four empty company rows behind the hatch. A loaded cart stands by the wall."
		add("Line the guards up at the barred hatch.","guards")
		add("Send it all on the commander's cart.","cartWall")
		add("Serve eight watch suppers at the side counter.","serve","board",nil,"01")
	else
		body=body.."Watch fed. Eight slings, twelve loaves each. Two slings per row.\n"
		for i,sign in ipairs(signs) do
			body=body..sign..(i<step and "   24 fed" or "   empty")..(i%2==0 and "\n" or "       ")
		end
		if step<5 then
			add("Load two slings. Pass them through to "..signs[step]..".","load","board",nil,history..(step+1))
			if step<4 then add("Fill all remaining rows the same way.","fill","board",nil,history.."5") end
		else
			add("Play the day's issue.","run",not f.issued and "issued" or nil)
		end
		add("Undo my last placement.","undo","board",nil,history:sub(1,-2))
		add("Reset just the board.","reset","board",nil,"0")
	end
	add("Show me one round.","demo")
	add("Check the full frame.","margin")
	return body
end

function Study.site(k,f,add)
	if k=="civil" then add("Try the bakehouse chart.","chart")
	elseif k=="military" then add("Sort the company ties.","ties")
	elseif k=="returns" then add("Inspect the rejected frames.","rejects")
	elseif k=="model" or k=="issue" then
		if f.frame then add("Work the bread issue board.","board") end
		add("Show me one round.","demo")
	elseif k=="east" or k=="west" or k=="far" then add("Locate the stores and study desks.","storesMap") end
end

function Study.page(k,id,f,add)
	if id=="storesMap" then
		return "Study hall  /  North partition, west to east. Model, issue board, then Aven and Senna.\nWalk south from either directory. Before climbing, turn east at the east ramp for Civil A or west at the west ramp for Military C. For Returns D follow the west wall north past the far directory. Turn west."
	end
	if k=="model" or k=="issue" then
		local body=issue(id,f,add)
		if body then return body end
	end
	return stores(k,id,f,add) or (f.lesson and notes(id,f,add) or nil)
end

function Study.links(id,f,add)
	if not f.lesson then return end
	if f.civil and f.ties and not f.compared then
		if id~="weigh" then add("Compare the chart and the company return.","weigh") end
	elseif f.compared and not f.requested then
		if id=="compared" or id=="crop" then add("Request the uncropped frame from Returns D.","requested","requested")
		else add("Check the catalogue photograph.","crop") end
	elseif f.requested and f.wide and not f.frame then
		add("Match the wide print to the rejection slip.","frame","frame")
	elseif f.issued and not f.caption and id~="preview" and id~="captionDraft" then
		add("Write a provisional caption.","captionDraft")
	end
	if id=="lesson" or id=="slip" or id=="requested" or id=="baker" or id=="muster" then add("Locate the stores and study desks.","storesMap") end
end

return Study
