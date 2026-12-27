-- Ivo's repeatable test. Each exposure is a view of the expedition model.
local F={}
local function nextStep(f)
	local where="At Vessa's desk (A) or Pip's table (B), "
	if not f.margins then return where.."restore the margins of the buyer's print." end
	if not f.composite then return where.."use Pip's loose clamps to copy the five lights." end
	if not f.interlock then return where.."test each shutter with the common cord fitted." end
	return where.."send Ivo a test she can repeat."
end
F.job={key="false",title="A False Constellation",next=nextStep}

local function bench(k)
	return k=="desk" or k=="vessa" or k=="table" or k=="pip"
end

function F.offer(k,f,add)
	if not f.allStudies then return end
	if bench(k) then
		add(f.sent and "Review Ivo's correction." or "A False Constellation - test the chart.","chart")
	elseif not f.sent then
		add("A False Constellation - find a light table.","chartRoute")
	end
end

local sheets={
	{name="One",mark="Comet",edge="long cut",height="high",light="at the foot of the stone"},
	{name="Two",mark="Wing",edge="split cut",height="middle",light="at the bend"},
	{name="Three",mark="Eye",edge="round hole",height="low",light="between the guides"}
}

-- Each column holds a unique margin number or a dash. Moving a margin
-- between occupied columns exchanges them without touching the third.
local function replace(s,i,v)
	return s:sub(1,i-1)..v..s:sub(i+1)
end

local function place(layout,i,n)
	local j=layout:find(tostring(n),1,true)
	if j then layout=replace(layout,j,layout:sub(i,i)) end
	return replace(layout,i,tostring(n))
end

local function borders(id,f,add)
	local layout=f.marginLayout or "---"
	local slot=tonumber(id:match("^chartSlot([123])$"))
	if slot then
		local s=sheets[slot]
		local current=tonumber(layout:sub(slot,slot))
		for i,m in ipairs(sheets) do
			if current~=i then
				local j=layout:find(tostring(i),1,true)
				local action=j and (current and "Swap with " or "Move ") or "Fit "
				local from=j and " from "..sheets[j].name or ""
				add(action..m.mark..from.." ("..m.edge..").","chartFit"..i,{marginLayout=place(layout,slot,i)})
			end
		end
		if current then add("Lift this margin off.","chartLift",{marginLayout=replace(layout,slot,"-")}) end
		add("Leave the sheet alone.","chart")
		return "Sheet "..s.name..". The point lies "..s.light..". The paper shows a "..s.edge..".\n\nPip: The buyer cropped his print here. Our surveyor kept the offcuts."
	end
	local lines={}
	local first
	for i,s in ipairs(sheets) do
		local n=tonumber(layout:sub(i,i))
		if n~=i then first=first or i end
		lines[i]=s.name..", "..s.edge.." - "..(n and sheets[n].mark or "bare")
		add("Work on sheet "..s.name..".","chartSlot"..i)
	end
	local note="Ivo: The cuts agree. The two guides agree. I could put a ship on that bearing. What did he trim off?"
	if not first then
		add("Record the three exposures in window order.","chartOrder",{margins="1"})
		note="Pip: One cut, two, three. Comet, Wing, Eye. Those are my windows in order. Each sheet gives us one view of the model."
	else
		if id=="chartHint" then
			local s=sheets[first]
			note="Pip: Sheet "..s.name.." needs a "..s.edge..". Find "..s.mark.." on the spare edge. I'll move just that one if you like."
			add("Let Pip fit "..s.mark..".","chartAssist",{marginLayout=place(layout,first,first)})
		else add("Show me one step.","chartHint") end
		if not layout:find("-",1,true) then
			add("Check the three borders.","chartMismatch")
			if id=="chartMismatch" then
				note="Vessa: Hold "..sheets[first].name.." up to the lamp. See the sliver of light where the paper ought to meet? Try swapping the borders."
			end
		end
	end
	if layout~="---" then add("Lift all three borders.","chartClear",{marginLayout="---"}) end
	return note.."\n\n"..table.concat(lines,"\n").."\nB. Comet first, Wing next, Eye last."
end

local function clamps(id,f,add)
	local held=f.chartClamps or "000"
	local lights={}
	for i,s in ipairs(sheets) do
		local on=held:sub(i,i)=="1"
		if on then lights[#lights+1]=s.light end
		add((on and "Release " or "Clamp open ")..s.mark..".","chartClamp"..i,{chartClamps=replace(held,i,on and "0" or "1")})
	end
	local note="Pip: The return cord is on the bench. May I lend you three loose clamps? Each will hold one shutter open."
	if held=="111" then
		add("Save this view beside the invoice.","chartSaved",{composite="1"})
		note="Ivo: There's Sadow's Wake. That's the exact bearing on the invoice. Save this one. I want the owner to see that I tried it his way."
	elseif #lights>0 then
		note="Vessa: Keep each light you've got. The buyer saw the foot, the bend and the tip all at once."
	end
	if held~="000" then add("Release every clamp.","chartRelease",{chartClamps="000"}) end
	local view=#lights==0 and "Only the two fixed guides shine." or "Two guides and a point "..table.concat(lights,", ").."."
	return (id=="chartOrder" and "Comet, Wing, Eye. Three separate views.\n" or "")..note.."\n\n"..view.." ("..(2+#lights).." lights)"
end

local function rig(f,add)
	local held=f.chartClamps or "000"
	if held=="000" then
		add("Seat the fourth cord and its single sliding catch.","chartRig",{cordFitted="1"})
		return "The two guides stay lit. Three clamps lie loose on the bench.\n\nVessa: Try the groove you found at K. There's a polished place where the line crossed the other three."
	end
	for i,s in ipairs(sheets) do
		if held:sub(i,i)=="1" then
			add("Remove the "..s.mark.." clamp.","chartRemove"..i,{chartClamps=replace(held,i,"0")})
		end
	end
	add("Remove all remaining clamps.","chartStrip",{chartClamps="000"})
	return "Pip has saved the five-light print. The guide pair stays fixed for the next test.\n\nPip: The clamps stand in the path of the common cord. Shall we put them away?"
end

local function tested(f)
	return f.marginLayout=="123" and f.margins and f.composite and f.chartClamps=="000" and f.cordFitted
		and f.exposure1 and f.exposure2 and f.exposure3 and f.dislodged
end

local function shutters(id,f,add)
	local active=tonumber(f.chartLit)
	local lamp=sheets[active]
	local matched={}
	local missing
	for i,s in ipairs(sheets) do
		if f["exposure"..i] then matched[#matched+1]=s.name
		else missing=missing or s end
	end
	local line="The two guides stay put. One sliding notch runs across the three lines. Pull a line, then compare the light with a tracing."
	if lamp then
		line="The catch holds only "..lamp.mark..". Its "..lamp.height.." lamp gives one reflection "..lamp.light..". With the two guides you count three lights."
		if not f["exposure"..active] then
			for i,s in ipairs(sheets) do
				if active==i then
					add("Compare sheet "..s.name..".","chartMatch"..i,{["exposure"..i]="1"})
				else add("Compare sheet "..s.name..".","chartMiss"..i) end
			end
		end
		local wrong=tonumber(id:match("^chartMiss([123])$"))
		if wrong then
			line=line.."\nThat sheet puts the point "..sheets[wrong].light..". The guides alone fit."
		elseif id=="chartMatch"..active then
			line=line.."\nAll three points sit exactly on sheet "..lamp.name..". Pip takes one exposure."
		elseif id=="chartChange"..active then
			line="The last shutter drops as the next opens. "..line
		end
	elseif id=="chartAll" then
		line="Three shutters up. For an instant all five lights return. The fourth cord lifts clear of its worn groove.\nVessa reseats it. All three shutters fall. Only the guides remain."
	end
	if tested(f) then
		add("File the three exposures and the catch test.","chartProved",{interlock="1"})
	elseif id=="chartPrompt" then
		if missing then
			line="Pip: Pull "..missing.mark..". The "..missing.height.." lamp should put the point "..missing.light..". Compare it to sheet "..missing.name.."."
		else line="Vessa: One last thing. Can you hold all three open and keep that line in its groove?" end
	else add("Show me one step.","chartPrompt") end
	for i,s in ipairs(sheets) do
		if i~=active then add("Pull "..s.mark.." ("..s.height..").",(lamp and "chartChange" or "chartOpen")..i,{chartLit=tostring(i)}) end
	end
	add("Try to latch all three at once.","chartAll",{dislodged="1",chartLit=""})
	if lamp then add("Pull the common cord. Keep the photographs.","chartDark",{chartLit=""}) end
	if #matched>0 or f.dislodged then
		if id=="chartReset" then
			add("Clear the three trials and reset the catch.","chartRig",{chartLit="",exposure1="",exposure2="",exposure3="",dislodged=""})
			add("Keep the trials.","chart")
			return "Set the three shutters back to dark and clear the working exposures? The margins and the buyer's five-light comparison stay on file."
		end
		add("Start the cord test again.","chartReset")
	end
	return line.."\n\nMatched sheets: "..(#matched>0 and table.concat(matched,", ") or "none")..". "..(f.dislodged and "Three together lift the cord." or "Check all three together too.")
end

local function answer(id,add)
	if id=="chartPreview" then
		add("Send the comparison to Ivo. 150 credits.","chartSent",{sent="1"})
		add("Reconsider my answer.","chart")
		return "Your message to Ivo\n\nTwo fixed guides. One moving point per exposure. Stack the three sheets and you get the invoice. Hold all three shutters open and the return cord comes out of its groove.\n\nThis chart gives us no course to fly."
	end
	add("You read the sky backwards. Turn the stack over.","chartReverse")
	add("Five on one drawing. Three in each exposure.","chartPreview")
	add("Someone forged the survey to sell you a course.","chartFraud")
	add("No such constellation could exist.","chartNever")
	if id=="chartReverse" then return "Ivo: I've just turned the stack over. The bend is on my left now. I can still count five." end
	if id=="chartFraud" then return "Bray: You matched every mark to the stone. What do the cuts tell you about the man who sold the copies?" end
	if id=="chartNever" then return "Ivo: That's a great deal of sky to rule out from one room. What can I show my employer about this one chart?" end
	return "Ivo: I can make his sky with the clamps. I can get each of your photographs with the catch. Give me one sentence the owner can check on his own light table."
end

local function review(id,f,add)
	if id=="chartPhotos" then
		add(f.sent and "Hear Ivo's reply." or "Return to the test.","chart")
		return "Invoice. Two guides and three lights together. Pip held all three shutters open with clamps.\n\nCommon cord. Both guides stay fixed. Comet lights the foot, Wing the bend, Eye the gap. One point appears in each exposure. All three together lift the cord from its groove."
	end
	add("Compare the photographs with the invoice.","chartPhotos")
	if id=="chartSent" then
		add("What happens to the charter?","chart")
		return "A burst of cheering comes over the channel.\n\nIvo: I've told the owner we're staying on the ground. He wants to know how much ground he bought.\n\nPip: Request for one correct copy withdrawn. Three originals accepted."
	end
	return "Ivo: The crew voted to trade one course survey for three photographs of a monument. Unanimous, once I told them we'd still be paid.\n\n"..
		(f.firstGuess=="course" and "I plotted it too. I still have the line on my chart." or f.firstGuess=="rite" and
		"You said a ceremony. I think you owe me a ticket." or "You wanted more evidence. I'm sending a fourth sheet. It's the invoice for three days on the ground.")
end

function F.page(k,id,f,add)
	if not f.allStudies then return end
	if id=="chartRoute" then
		add("Directions from here.","route")
		return nextStep(f).."\n\nIvo: Bring me something I can repeat aboard ship. Your name goes on the comparison and the Ministry pays 150 credits."
	end
	if not bench(k) then return end
	if f.sent or (id=="chartPhotos" and f.interlock) then return review(id,f,add) end
	if not f.margins then return borders(id,f,add) end
	if not f.composite then return clamps(id,f,add) end
	if not f.cordFitted then return rig(f,add) end
	if not f.interlock then return shutters(id,f,add) end
	add("Read the three photographs.","chartPhotos")
	return answer(id,add)
end

-- Only a row reconstructed from the current station and saved state reaches here.
function F.apply(p,k,id,f,changes,save)
	if not bench(k) or not f.allStudies or f.sent then return false end
	if changes.margins and f.marginLayout~="123" then return false end
	if changes.composite and (not f.margins or f.chartClamps~="111") then return false end
	if changes.cordFitted and (not f.composite or f.chartClamps~="000") then return false end
	if changes.interlock and not tested(f) then return false end
	if changes.sent and (id~="chartPreview" or not f.interlock or not tested(f)) then return false end
	for key,value in pairs(changes) do save(key,value) end
	if changes.sent and not f.paidChart then
		save("paidChart","1")
		CreatureObject(p):addBankCredits(150,true)
		CreatureObject(p):sendSystemMessage("A False Constellation - Ivo has your comparison. The Ministry deposited 150 credits.")
	end
	return true
end
return F
