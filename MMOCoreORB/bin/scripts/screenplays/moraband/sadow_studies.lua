local H=require("screenplays.moraband.sadow_heavens")
local W=require("screenplays.moraband.sadow_waters")
local P=require("screenplays.moraband.sadow_prisoners")
local F=require("screenplays.moraband.sadow_constellation")
local L=require("screenplays.moraband.sadow_departure")
local E=require("screenplays.moraband.sadow_empty")
local D={}

function D.greeting(k,f)
	return E.greeting(k,f) or L.greeting(k,f)
end
local studies={
	{key="heavens",title="The Turning Heavens",last="indexed",next=H.next,pay=200,paid="paidHeavens"},
	{key="waters",title="Still Waters",last="rise",next=W.next,pay=150,paid="paidWaters"},
	{key="prisoners",title="The Prisoners of Heaven",last="caption",next=P.next,pay=200,paid="paidPrisoners"}
}
local stations={
	rings={H,"Find the common start on the three rims.","zero","Three circles lie one inside the next."},
	strip={H,"Examine the rubbing.","middle","Gilded cases line the descent. One border is a different width."},
	fall={H,"Compare the broken strips.","outer","Daylight ends at the fall. There is no way through."},
	pool={W,"Use Vessa's reflection tray.","rise","The pools are dry. A little water rocks in the tray on the case."},
	urns={P,"Turn the hoods over.","hoods","Four vessels stand at the head of the stair."},
	bars={P,"Try the operator model.","caption","A model stands outside the barred enclosures."},
	altar={P,"Follow the fourth cord.","returnCord","Among the jars, four grooves cross the broken altar."}
}
local model={H,"Set the model beside the orrery.","indexed"}
local function station(k,f)
	if (k=="pip" or k=="table") and f.burial then return model end
	return stations[k]
end

function D.hello(k)
	return stations[k] and stations[k][4]
end

function D.trail(f,key)
	if f.viewing and not f.left and (not key or key==E.job.key) then return E.job end
	if f.sent then
		if not f.showing and (not key or key==L.job.key) then return L.job end
		return
	end
	if f.allStudies and (not key or key==F.job.key) then return F.job end
	if not f.burial then return end
	local first
	for _,job in ipairs(studies) do
		if not f[job.last] then
			if job.key==(key or f.tracked) then return job end
			first=first or job
		end
	end
	if not key then return first end
end

function D.status(f)
	local job=D.trail(f)
	if job then return job.title.." - "..job.next(f) end
	if f.showing then return "Your travelling exhibit is on file. Either showing can be replayed privately." end
	return "Ivo has declined the course. The three photographs are on file at A and B."
end

function D.route(k)
	if k=="rings" or k=="strip" or k=="fall" then
		return "From H turn away from the collapse. Pass the gilded row at G, then climb to the rings at F. Turn along the gallery to Pip at B. From there go up to Vessa and out. The rubble blocks the way to D."
	elseif k=="urns" or k=="bars" or k=="altar" then
		return "From K follow the great jars to the barred aisle at J. Climb to the urns at I, then take the gallery to Pip at B. Go up to Vessa to leave. Or take the side opening at K to the tripod at D and return between the pools."
	elseif k=="pool" then
		return "Stay between the dry pools. The broken tripod at D is straight ahead as you come down. Turn back and climb to B and then A to leave. From D the side opening leads to the altar at K."
	end
end

function D.options(k,f,add)
	E.offer(k,f,add)
	L.offer(k,f,add)
	F.offer(k,f,add)
	local here=station(k,f)
	if here then
		local label=here[2]
		if f[here[3]] then label="Review this station's findings."
		elseif k=="bars" and P.ready(f) then label=f.resetBay and "Give Vessa the caption." or "Take the fourth operator's place." end
		add(label,"study")
	end
	add(f.burial and "Investigations and tracking." or "Review the side surveys.","studies")
end

local function notes(k,f,add)
	local lines={}
	L.offer(k,f,add)
	F.offer(k,f,add)
	if f.allStudies then
		lines[1]=D.status(f)
	end
	for _,job in ipairs(studies) do
		if f.burial and not f[job.last] then
			local active=D.trail(f)==job
			if not active then add("Follow "..job.title..".","follow_"..job.key,"track",job.key) end
			add(job.title.." - next step.","help_"..job.key)
			lines[#lines+1]=(active and "> " or "")..job.title.." ("..job.pay.." credits)"
		end
	end
	lines[#lines+1]="F / G / H. "..(f.indexed and "Comet, Wing, Eye." or
		(f.zero and "Zero. " or "")..(f.middle and "Two clockwise. " or "")..(f.outer and "Three anticlockwise. " or "")..
		(not (f.zero or f.middle or f.outer) and "No rubbings yet." or ""))
	lines[#lines+1]="C. "..(f.rise and "Both trials. Lower the lamp to lift the reflection." or f.audience and "Guides meet on the walk." or
		f.waterline and "Paired lines at the sockets." or "Check both basins.")
	lines[#lines+1]="I / J / K. "..(f.hoods and "Three wicks. " or "")..(f.catch and "Comet high, Wing middle, Eye low. " or "")..
		(f.returnCord and "Fourth closes all." or "Check the altar.")
	if f.caption then lines[#lines+1]=P.captionText(f) end
	if not f.burial then lines[#lines+1]="Pip will keep early observations for Bray." end
	return table.concat(lines,"\n")
end

function D.page(k,id,f,add)
	if id:match("^sky") then return E.page(k,id,f,add) end
	if id:match("^dep") then return L.page(k,id,f,add) end
	if id:match("^chart") then
		local text=F.page(k,id,f,add)
		if id=="chartSent" then L.offer(k,f,add) end
		return text
	end
	if id=="studies" then return notes(k,f,add) end
	if f.burial then
		for _,job in ipairs(studies) do
			if (id=="help_"..job.key or id=="follow_"..job.key) and not f[job.last] then
				add("See all investigations.","studies")
				add("Directions from here.","route")
				return job.title.."\n\n"..job.next(f).."\n\n"..(job==studies[1] and
					"Bray: One of the bands reads backwards. Find out which way the maker expected us to look." or job==studies[2] and
					"Vessa: Bring Pip's drawing from the broken fin. We'll try putting a light under the floor." or
					"Vessa: I don't much like the caption on that first survey. Go round the bars and try the catches.")
			end
		end
	end
	local here=station(k,f)
	if here then
		local text=here[1].page(k,id,f,add)
		if text and f.burial and f[here[3]] then
			L.offer(k,f,add)
			F.offer(k,f,add)
			add("Investigations and tracking.","studies")
		end
		return text
	end
end

-- Changes are assembled by the server when it rebuilds the offered row.
-- Check each paid conclusion again against the saved trial before applying it.
function D.apply(p,k,id,f,changes,save)
	if id:match("^sky") then return E.apply(k,id,f,changes,save) end
	if id:match("^dep") then return L.apply(p,k,id,f,changes,save) end
	if id:match("^chart") then return F.apply(p,k,id,f,changes,save) end
	local here=station(k,f)
	if not here or f[here[3]] then return false end
	if changes.indexed and (here~=model or not H.fits(f)) then return false end
	if changes.rise and (k~="pool" or not f.burial or not f.axis or not f.waterline or not f.audience
		or not f.firstTray or f.lampStep~="3") then return false end
	if changes.caption and (k~="bars" or not P.ready(f) or not f.resetBay or f.calls~="3"
		or changes.caption~=id or (id~="could" and id~="worked")) then return false end
	for key,value in pairs(changes) do save(key,value) end
	for _,job in ipairs(studies) do
		if changes[job.last] and not f[job.paid] then
			save(job.paid,"1")
			CreatureObject(p):addBankCredits(job.pay,true)
			CreatureObject(p):sendSystemMessage(job.title.." - the Ministry deposited "..job.pay.." credits.")
		end
	end
	return true
end
return D
