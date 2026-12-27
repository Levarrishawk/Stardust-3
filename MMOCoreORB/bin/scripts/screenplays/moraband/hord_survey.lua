local T=require("screenplays.moraband.hord_stature")
local D=require("screenplays.moraband.hord_defeats")
local M=require("screenplays.moraband.hord_measure")
local Fifth=require("screenplays.moraband.hord_fifth")
local Q={}

local directions={
	arena="F. The drums at D lead back to the left stair. Across the ring are the plain lids at G. The intact lower stair opposite the broken one goes straight to J.",
	stone="G. From the plain lids, descend the side stair to H. Or cross the arena at F for the drums and the stair back up.",
	gold="H. The side stair goes up to G, then F. Follow the gilded row toward the urns at I and turn through the side opening for J.",
	urns="I. The side opening leads to J. The four gilded lids lead back to H, then up the side stair to G.",
	guard="J. With your back to the sealed stone, go straight up to F or take the side opening to the urns at I. The stone stays sealed."
}
function Q.route(k)
	if directions[k] then
		return directions[k].."\n\nWay out from F. Cross to the drums, go up the intact stair and turn along the landing toward the four small wardens."
	end
end

local function needs(f)
	local a,b={},{}
	if not f.span then a[#a+1]="drums D" end
	if not f.shell then a[#a+1]="damaged figure F" end
	if not f.sight then a[#a+1]="guard J" end
	if not f.touch then b[#b+1]="impression F" end
	if not f.blades then b[#b+1]="plain lids G" end
	if not f.finish then b[#b+1]="gilded row H" end
	if not f.sight then b[#b+1]="wrist at J" end
	local fit=f.fitted and "Stand-in fitted." or (#a==0 and "Fit the stand-in at D, F or J." or "Check "..table.concat(a,", ")..".")
	local score=f.explained and "Brek has your answer." or (#b==0 and "Explain the place of honour on this set." or "Check "..table.concat(b,", ")..".")
	return "A Man of His Stature. "..fit.."\nThree Defeats. "..score
end

function Q.status(f)
	if f.scored then return Fifth.status(f) end
	if f.bothStudies then return M.status(f) end
	if f.sheet then return needs(f) end
	if f.bothSafe then return "Tirsa has two sets of pictures for you. Ask for the contact sheet." end
end

function Q.options(k,f,add)
	Fifth.options(k,f,add)
	M.options(k,f,add)
	if f.bothSafe and not f.sheet then add("Ask Tirsa about the contact sheet.","offer") end
	T.options(k,f,add)
	D.options(k,f,add)
	if f.sheet then add("Review the contact sheet and both routes.","notes") end
end

local function follow(k,f,add)
	M.options(k,f,add)
	if T.ready(f) and T.instrument(k) then add("Fit the stand-in here.","fit") end
	if D.ready(f) then add("Compare the scores with Brek.",f.bladeScore and "crossing" or "score") end
	add("Check the contact sheet.","notes")
end

function Q.page(k,id,f,add)
	if id:sub(1,5)=="fifth" then return Fifth.page(k,id,f,add) end
	if id=="ringSalute" or (id=="ringPractice" and f.taught) then Fifth.options(k,f,add) end
	if id:sub(1,4)=="ring" then return M.page(k,id,f,add) end
	if id=="offer" and f.bothSafe and not f.sheet then
		add("Take the sheet. Open both investigations.","notes","sheet")
		return "Tirsa: We got the camera out just far enough. A great stone hand. Two little handles. Brek wants to know what size of man to put between them. He's also got three bouts he can't make sense of.\n\nTake the sheet to work on either question in any order. The Ministry pays 200 credits for each answer. I'll keep any close views you've already taken."
	elseif id=="notes" and f.sheet then
		if T.ready(f) and T.instrument(k) then add("Fit the stand-in here.","fit") end
		if D.ready(f) then add("Call Brek about the guard.",f.bladeScore and "crossing" or "score") end
		if f.sight then add("Review the wrist at J.","wrist") end
		if f.touch then add("Check the sleeve.","cutView") end
		if f.blades then add("Compare the winning marks.","matched") end
		if f.finish then add("Review the standard.","standard") end
		if f.fullFrame then add("Unfold the margin.","edge") end
		if f.fitted then add("Review the stand-in.","fitted") end
		if f.explained then add("Recall Brek's answer.","explained") end
		return needs(f).."\n\nTake the intact left stair to D. Turn across from the drums to F. Look by the damaged arm on the rim. Go across to G, down to H and past I to J. Or go straight down from F to J and walk the loop in reverse."
	elseif id=="fitted" and f.fitted then
		follow(k,f,add)
		local line=f.freed=="cut" and "Brek starts to complain about the soft focus. He wipes his visor. 'Ah. My fault.'" or "Brek: Look at that edge. Good job you saved the lens."
		return line.."\n\nTirsa: That's a reach I can give him. I'll leave the height of the Dark Lord out of it.\n\n"..Q.status(f)
	elseif id=="explained" and f.explained then
		follow(k,f,add)
		local line=f.explained=="post" and "Brek: A badge could change hands. It was the post they honoured, then." or "Brek: Imagine losing three times to earn the place at his right hand."
		return line.." 'I know what I'd have done. I'd have taken the point. And down goes the standard.'\n\n"..Q.status(f)
	end
	return T.page(k,id,f,add) or D.page(k,id,f,add)
end
return Q
