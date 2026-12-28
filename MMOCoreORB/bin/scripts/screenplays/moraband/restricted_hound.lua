-- The Mouth of the Hound. The survey instruments and test strips are per character.
local H={}
local function circuit(k) return k=="A" or k=="dera" or k=="ct" end
function H.station(k) return circuit(k) or k=="E" or k=="F" or k=="ista" end
function H.destination(f) return not f.upperCut and "E" or "F" end

local calls={shovel="Blue shovel",ladder="Blue ladder",lantern="Red lantern"}
local words={"shovel","ladder","lantern"}
local models={section=true,["mill/later"]=true,["mill/tradition"]=true,["kiln/later"]=true,["kiln/tradition"]=true}
local function drawing(p)
	if MorabandPall and MorabandPall.streetModel then
		local walk,title=MorabandPall:streetModel(p)
		if walk and title and models[walk.."/"..title] then return walk.."/"..title end
	end
	return "section"
end
local function sequence(f) return f.side=="listener" and "FBA" or "ABF" end
local function ticket(f) return f.authority.."/ear" end
local function stamp(f)
	return table.concat({ticket(f),f.surveyModel,f.side,f.draftCall,f.hornCall,f.forecast},"/")
end

-- Each later reading belongs to one particular trial. No value from the
-- unwitnessed pause is ever written to the case.
local trial={"prediction","feltIn","muted","feltOut","reverseTest","broadcast","control","printFit","early","limitTest","finding"}
function H.read(f,get)
	if not f.placed then return end
	f.surveyPaid=get("paidHound")=="12500"
	local model=get("surveyModel")
	f.surveyJob=get("surveyJob")==ticket(f) and models[model]
	if not f.surveyJob then return end
	f.surveyModel=model
	f.upperCut=get("upperCut")=="grate"
	f.lowerCut=get("lowerCut")=="ear"
	f.ends=f.upperCut and f.lowerCut
	if not f.ends then return end
	local side=get("side")
	if side~="caller" and (side~="listener" or model=="section") then return end
	f.side=side
	local s=get("joints")
	f.joints=sequence(f):sub(1,#s)==s and s or ""
	f.throat=f.joints==sequence(f) and get("throat")==f.joints
	if not f.throat then return end
	local a,b,g=get("draftCall"),get("hornCall"),get("forecast")
	if not calls[a] then return end
	f.draftCall=a
	if not calls[b] or b==a then return end
	f.hornCall=b
	if g~="draft" and g~="correction" then return end
	f.forecast=g
	f.testStamp=stamp(f)
	for _,key in ipairs(trial) do
		if get(key)~=f.testStamp then return end
		f[key]=true
	end
end

function H.prepare(p,f,c,clear)
	if c.surveyJob then
		if not f.placed or f.surveyJob or c.surveyJob~=ticket(f) then return false end
		c.surveyModel=drawing(p)
	end
	if c.finding and (not f.limitTest or not f.control or f.finding or c.finding~=f.testStamp) then return false end
	local reset=c.detail or c.placed or c.surveyJob
	if reset then
		for _,k in ipairs({"surveyJob","surveyModel","upperCut","lowerCut"}) do clear(k) end
	end
	local changed=reset or c.upperCut or c.lowerCut
	for _,key in ipairs({"side","joints","throat","draftCall","hornCall","forecast"}) do
		if changed then clear(key) end
		if c[key] then changed=true end
	end
	for _,key in ipairs(trial) do
		if changed then clear(key) end
		if c[key] then changed=true end
	end
	return true
end

local pieces={
	A={"Short elbow","One nick at the narrow end. Two at the bend.",2},
	B={"Long elbow","Two nicks at the bend. A black stripe of soot at the other end.",2},
	F={"Flared throat","Soot at the narrow lip. A flared mouth at the broad end.",3},
	C={"Carved collar","An unmarked band fits over the flare. A solid boss closes the centre.",3}
}
local joinNames={A="short elbow",B="long elbow",F="flare"}
local function cradle(id,f,add,back)
	if not f.side then
		if id~="cutTray" then return end
		add("Start at the caller's footplate.","cutTray",{side="caller"})
		local line="A padded cradle holds three loose sections and a carved band. The pipe under the booth has one nick. The socket below the ear opens wide."
		if f.surveyModel~="section" then
			local mill=f.surveyModel:sub(1,4)=="mill"
			add("Turn the street model to the listener's side.","cutTray",{side="listener"})
			line=line.."\n\nIsta unfolds your "..(mill and "mill walk. 'Who heard that third step? Try it from inside the door.'" or "Kiln Row walk. 'Start with the one trying to sleep. Work back to the stair.'")
		end
		return back(line)
	end
	local s=f.joints
	local rev=f.side=="listener"
	local expected=sequence(f):sub(#s+1,#s+1)
	if id=="cutTray" then
		if #s==3 then
			add("Pass the inspection light through the bore.","cutLight")
		else
			for _,key in ipairs({"B","C","F","A"}) do
				if not s:find(key,1,true) then add("Inspect the "..pieces[key][1]:lower()..".","cutFit"..key) end
			end
		end
		if #s>0 then add("Lift out the last piece.","cutTray",{joints=s:sub(1,-2)}) end
		add("Reset the cradle or change ends.","cutTurn")
		local marks=rev and {"Ear socket / Wide rim","Flare / Soot","Long elbow / Two nicks","Short elbow / One nick at the pipe"} or
			{"Booth pipe / One nick","Short elbow / Two nicks","Long elbow / Soot","Flare / Wide rim under the ear"}
		local fitted={}
		for i=1,#s do fitted[i]=joinNames[s:sub(i,i)] end
		return back(marks[#s+1].."\n\n"..(#s==0 and "The cradle is empty." or table.concat(fitted,"  >  ")).."\n\nMatch the exposed edge. You can feel every cut with a thumbnail.")
	elseif id=="cutTurn" then
		add("Clear the cradle. Use the local section.","cutTray",{side="caller"})
		if f.surveyModel~="section" then add("Clear the cradle. Use my folded model.","cutTray",{side="listener"}) end
		add("Leave the pieces seated.","cutTray")
		return back("Ista / 'The two ends stay where they are. Which end do you want nearest your hand?'")
	elseif id=="cutLight" and #s==3 then
		add("Clamp the three joins.","hound",{throat=s})
		add("Check the marks again.","cutTray")
		return back("A spot of light falls through the grate and crosses the lens below the ear. One nick, two, soot, then the open mouth. Ista leaves the collar on the cloth.",4)
	elseif id=="cutBlock" or id=="cutMismatch" then
		add("Try the next piece.","cutTray")
		return back(id=="cutBlock" and "The carving covers the join beautifully. The inspection light stops dead at the boss. It belongs outside the passage." or "The edges rock under your hand. Check both the marks and which way the bend turns.")
	end
	local key=id:match("^cutFit([ABFC])$")
	if not key or #s>=3 or s:find(key,1,true) then return end
	local labels={A={"One nick","Two nicks"},B={"Two nicks","Soot"},F={"Soot","Wide rim"}}
	if key=="C" then add("Try the band in the bore.","cutBlock")
	else
		for i,label in ipairs(labels[key]) do
			if key==expected and i==(rev and 2 or 1) then
				add(label.." against the exposed edge.","cutTray",{joints=s..key})
			else add(label.." against the exposed edge.","cutMismatch") end
		end
	end
	add("Return it to the cloth.","cutTray")
	return back(pieces[key][2],pieces[key][3])
end

local function strip(f)
	local a,b=calls[f.draftCall],calls[f.hornCall]
	local guess=f.forecast=="draft" and a or b
	return "Prediction / "..guess.."\nOpen / "..a..(f.muted and "\nStopped / Footsteps only" or "")..
		(f.reverseTest and "\nReversed / Pass the hook" or "")..(f.broadcast and "\nHorn / "..b or "")
end

local function quiet(p,id,f,add,back)
	if not f.muted or f.feltOut then return end
	local sense=CreatureObject(p):hasSkill("force_title_jedi_novice")
	if id=="cutQuiet" then
		add("Step back.","cutStep")
		add("Stay where I am.","cutStill")
		if sense then add("Let the room go quiet around it.","cutWait") end
		return back("The last footfall dies away. The strip lies flat.\n\nSomething settles against the outside of your boot, about the weight of a sleeping animal.")
	elseif id=="cutStill" or id=="cutStep" then
		return back(id=="cutStill" and "You stand until your other leg begins to ache. When you shift your weight, both feet are your own again." or "A few grains of red clay drop from your cuff. Nothing follows.")
	elseif sense and id=="cutWait" then
		add("Stay.","cutStay")
		add("Come along, then.","cutCome")
		add("Move away.","cutMove")
		return back("The weight at your heel seems to be waiting for permission to follow.")
	elseif sense and (id=="cutStay" or id=="cutCome" or id=="cutMove") then
		return back("You turn. There is only the print of your boot in the dust.")
	end
end

local function experiment(p,id,f,add,back)
	local a,b=calls[f.draftCall],calls[f.hornCall]
	if id=="cutReset" and a then
		add("Clear this trial. Choose new phrases.","cutWords",{draftCall=""})
		if f.forecast then
			local other=f.forecast=="draft" and "correction" or "draft"
			add("Predict "..(other=="draft" and a or b).." instead. Run again.","cutWords",{forecast=other})
		end
		return back("A fresh trial clears its readings and the unsigned finding. Keep the fitted sections. Leave this page to retain the current trial.")
	elseif id=="cutWords" and not f.prediction then
		if not a then
			for _,key in ipairs(words) do add(calls[key]..".","cutWords",{draftCall=key}) end
			return back("Ista sets two blank strips beside the tally droid. 'Give it a draft. Something you could say by mistake.'")
		elseif not b then
			for _,key in ipairs(words) do
				if key~=f.draftCall then add(calls[key]..".","cutWords",{hornCall=key}) end
			end
			return back("Draft / "..a.."\n\nPick a different correction to put out over the horn later.")
		elseif not f.forecast then
			add("The draft. "..a..".","cutWords",{forecast="draft"})
			add("The correction. "..b..".","cutWords",{forecast="correction"})
			return back("The lower recorder is at the opening. Ista stays on the rim. Which words will reach the recorder first? Your prediction stays on the strip.")
		end
		add("Disconnect the horn. Give the droid the draft.","cutOpen",{prediction=f.testStamp})
		add("Send the correction on the horn now.","cutLeak")
		return back("Draft / "..a.."\nHorn copy / "..b.."\nPrediction / "..(f.forecast=="draft" and a or b).."\n\nSet up the first run. Keep the broadcast independent of the booth.")
	elseif id=="cutLeak" then
		return back("Ista catches the switch. 'If you send both, how will you tell which one got down the hole?'")
	elseif id=="cutOpen" and f.prediction then
		return back("Open bore. Horn disconnected.\n\n"..strip(f):match("^[^\n]+\n[^\n]+").."\n\nTwo groups of ridges, with a short gap between the words. Both recorders agree. The correction is still on the desk.",5)
	elseif id=="cutStrip" and f.prediction then
		add("Read the first strip.","cutOpen")
		if f.muted then add("Read the stopped strip.","cutStopped") end
		if f.reverseTest then add("Read the return strip.","cutReverse") end
		if f.broadcast then add("Read the horn copy.","cutHorn") end
		return back(strip(f))
	end
	if not f.prediction then return end
	if id=="cutStopped" and f.muted then
		return back("Felt seated. Horn disconnected.\n\nBooth / "..a.."\nLower recorder / Two isolated taps from boots crossing the boards. No words. The rest of the strip is flat.",6)
	elseif id=="cutReverse" and f.reverseTest then
		return back("Open bore. Horn disconnected. Direction reversed.\n\nIsta's recorder below / Pass the hook.\nBooth / Pass the hook.\n\nTwo high groups joined by a short low one. The lower strip starts first.",7)
	elseif id=="cutHorn" and f.broadcast then
		return back("Horn reconnected / "..b..".\n\nThe broadcast follows the switch mark. Two broad ridges rise together on both surface pickups. The earlier strip still reads '"..a.."'.")
	elseif id=="cutCompare" and f.broadcast and not f.control then
		add("The early words came from the horn.","cutBadHorn")
		add("The open branch carries speech both ways.","hound",{control=f.testStamp})
		add("Only the caller can send a message.","cutBadReturn")
		return back(strip(f).."\n\n"..(f.forecast=="draft" and "Your first prediction held." or "Your prediction missed. Keep it beside the result.").." What do the three tests show?")
	elseif id=="cutBadHorn" or id=="cutBadReturn" then
		add("Lay the strips together again.","cutCompare")
		return back(id=="cutBadHorn" and "The wire was in Ista's hand when the draft arrived. Only the correction went out on the horn." or "The return strip starts at the lower end. The booth got all three words.")
	elseif id=="cutTest" and not f.control then
		if not f.feltIn then
			add("Cover the horn with felt.","cutWrongPlug")
			add("Seat the felt in the flared throat.","cutTest",{feltIn=f.testStamp})
			return back("Ista / 'Now change one thing. Leave the recorder where it is. Where will you put the felt?'")
		elseif not f.muted then
			add("Repeat the same draft with the horn off.","cutStopped",{muted=f.testStamp})
			add("Use the corrected words instead.","cutWrongCall")
			return back("Felt seated. No gap at the lip. Repeat the first reading so the two strips can be compared.")
		elseif not f.feltOut then
			add("Pull the stop out.","cutTest",{feltOut=f.testStamp})
			add("Try the return call with the stop in.","cutBind")
			add("Stay by the mouth a moment.","cutQuiet")
			return back("The strip has stopped moving. The felt is still in the throat. Set up the return test.")
		elseif not f.reverseTest then
			add("Switch ends. Play Ista's recording below.","cutReverse",{reverseTest=f.testStamp})
			add("Call down from the booth again.","cutSame")
			return back("The bore is clear. Keep the horn disconnected. Ista lowers her recorder on the lens tether. The droid can listen at the booth.")
		elseif not f.broadcast then
			add("Reconnect the horn. Broadcast "..b..".","cutHorn",{broadcast=f.testStamp})
			return back("All three strips are in. Put the caller back at the booth. Send the corrected copy over the surface horn.")
		end
	elseif id=="cutWrongPlug" or id=="cutWrongCall" or id=="cutBind" or id=="cutSame" then
		local reply={cutWrongPlug="That wire is already out. Stop the air in the clay.",cutWrongCall="Same words, same place. All we change is the felt.",cutBind="You'll have to take the felt out before I can get a word in.",cutSame="We already know what comes down. Let's see what goes up."}
		add("Return to the instruments.","cutTest")
		return back("Ista / '"..reply[id].."'")
	end
	return quiet(p,id,f,add,back)
end

local function result(id,f,add,back)
	if not f.control then return end
	if id=="cutShow" and not f.printFit then
		add("Match the round repair beside the ear.","hound",{printFit=f.testStamp})
		add("Set the print at the caller's switch.","cutWrongFoot")
		return back("Drail / 'You've made a pipe talk. Where was the cutter?'\n\n62 / Two square nails and the round repair. One band on the peg. Fit the print to the tested section.",1)
	elseif id=="cutWrongFoot" then
		return back("Ista / 'Look at the peg again. You'd have to bury the booth to put that print on the floor.'")
	elseif id=="cutCause" and f.printFit and not f.early then
		add("Renn heard the draft at the lower opening.","hound",{early=f.testStamp})
		add("The horn called Renn by name.","cutWrongCallout")
		return back("Drail / 'The horn called Vern. Why did Renn answer?'\n\nThe print is at the lower mouth. The two versions of Marda's call lie beside your first strip.")
	elseif id=="cutWrongCallout" then
		return back("Nul reads the two slips back. 'Renn on the draft. Vern on the horn. When did he answer?'")
	elseif id=="cutLimit" and f.early and not f.limitTest then
		add("The makers built it to carry orders down.","cutDate")
		add("It carries speech. Its date and first use are open.","hound",{limitTest=f.testStamp})
		return back("Drail / 'And when the first stone was laid here, who stood at which end?'")
	elseif id=="cutDate" then
		local reply="We can put a voice through in either direction. Which way does that date it?"
		if f.surveyModel:find("/later",1,true) then reply="You put that word 'first' on a later patch in the street. How old is the mortar round this elbow?"
		elseif f.surveyModel:find("/tradition",1,true) then reply="You left room for an older story in the street. What if somebody cut this branch into an older wall?" end
		return back("Ista / '"..reply.."'")
	elseif id=="cutSign" and f.limitTest and not f.finding then
		add("Sign the finding and take the three orders.","cutOrders",{finding=f.testStamp})
		add("Go over the traces again.","cutStrip")
		return back(strip(f).."\n\nRenn stood at the lower opening and could hear the draft before broadcast. The passage works both ways. Original use and date unknown.\n\nSign for 12,500 credits? This closes the survey.")
	elseif id=="cutOrders" and f.finding then
		local fee=f.surveyPaid and "12,500 credits deposited." or "12,500 credits due. Make room in the bank and visit Dera or CT-212."
		return back("Drail grants a witnessed run and claims the next respondent. Dera sends a technical witness order. Eleth stops ordinary traffic until the brake is proved.\n\nIsta / 'Three signatures. Which of them knows how to stop a lift?'\n\n"..fee)
	end
end

function H.page(p,k,id,f)
	if not f.placed or f.paused or not H.station(k) then return end
	local rows={}
	local function add(label,to,c) rows[#rows+1]={label,to,c} end
	local function back(text,n)
		add("Return to the survey.","hound")
		return text,rows,n
	end
	if not f.surveyJob then
		if id~="cutOffer" then return end
		add("Accept the controlled survey.","hound",{surveyJob=ticket(f)})
		add("Leave the survey pending.","exit")
		return "Examiner Drail / 'Reproduce what your man heard. Then tell me how you got his boot down there.'\n\nOne survey before review. Inspect both cuts from the rim. Ista has a tether and a tally droid. The shift board and Outpost have the same instruments. 12,500 credits on signature.",rows
	end
	local upper=circuit(k) or k=="E"
	local lower=circuit(k) or k=="F"
	if id=="hound" then
		local text
		if f.finding then
			text="Survey signed. Three lift orders received."..(f.liftJob and " See the lift circuit for the current record." or " The cage is still at the rim.")
			add("Read the orders.","cutOrders")
		elseif not f.ends then
			text=(f.upperCut and "E / Footplate lifted." or "E / Upper cut. Inspect the booth.").."\n"..(f.lowerCut and "F / Ear opening traced." or "F / Lower cut. Inspect the section lens.").."\n\nEither end first. Use the stations at the rim, shift board A or either Outpost desk."
			if upper and not f.upperCut then add("E - lift the perforated footplate.","cutGrate") end
			if lower and not f.lowerCut then add("F - lower the tethered lens.","cutLens") end
		elseif not f.throat then
			text="Both ends are exposed. The surviving sections are on a padded cradle."
			add("Fit the pottery sections.","cutTray")
		elseif not f.prediction then
			text="The inspection light passes through the joints. Set up a trial."
			add("Prepare the droid's reading.","cutWords")
		else
			text=strip(f)
			if not f.control then
				if f.broadcast then add("Compare the three traces.","cutCompare")
				else add("Continue the controlled tests.","cutTest") end
				if f.muted and not f.feltOut then add("Stay by the mouth a moment.","cutQuiet") end
			elseif not f.printFit then add("Place the print on the section.","cutShow")
			elseif not f.early then add("Explain the early answer.","cutCause")
			elseif not f.limitTest then add("State what the survey leaves open.","cutLimit")
			else add("Review the unsigned finding.","cutSign") end
		end
		if f.prediction then add("Inspect the recorded traces.","cutStrip") end
		if f.draftCall and not f.finding then add("Review options for a fresh trial.","cutReset") end
		if k~="E" and k~="F" then add("Review the recovery record.","spoil") end
		if not f.finding then add("Directions and waypoint.","cutRoute") end
		add("Close the line.","exit")
		return text,rows
	elseif id=="cutRoute" and not f.finding then
		add("Field - next survey station.","hound",{guide="field"})
		add("Desk - Dera Salk.","hound",{guide="desk"})
		add("Off - clear this marker.","hound",{guide="off"})
		return back("Upper cut E / -1722, -895\nLower cut F / -1719, -912\nStay at the rim. Both stations operate the cradle once both ends are exposed.\n\nFull circuit / A at -1790, -772, Dera at -1733, -669 or CT-212 at -1715, -656.\nWaypoint / "..f.guide)
	elseif id=="cutGrate" and upper and not f.upperCut then
		add("Trace the clay lip under the switch.","hound",{upperCut="grate"})
		add("Follow the horn lead.","cutWire")
		return back("The booth floor lifts on two pins. A pipe with one nick in its rim sits under the perforations. A cable runs up the outside wall.",0)
	elseif id=="cutWire" and upper then
		return back("The wire ends at the horn. The tally droid speaks before the caller touches the switch.")
	elseif id=="cutLens" and lower and not f.lowerCut then
		add("Roll the lens under the broken ear.","cutEar")
		add("Look between the jaws.","cutJaw")
		return back("Ista clips the lens to the line. The bronze jaws have been prised out. Behind the broken ear the wall falls into shadow.",1)
	elseif id=="cutEar" and lower and not f.lowerCut then
		add("Mark the flared socket on the section.","hound",{lowerCut="ear"})
		return back("An open socket. The lip widens toward the print. Soot runs along the inside edge. The lens never leaves its tether.",1)
	elseif id=="cutJaw" and lower then
		return back("The lens finds two blind bolt holes where the bronze was fixed. Neither breaks through the clay.")
	end
	if not f.ends then return end
	if not f.throat then return cradle(id,f,add,back) end
	local text,options,frame=result(id,f,add,back)
	if text then return text,options,frame end
	return experiment(p,id,f,add,back)
end

return H
