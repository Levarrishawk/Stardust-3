-- Pat's claim. All operations are on tracing paper. Changing the pattern
-- restores a fresh strip. The cut and the two axes survive closing the case.
local M={key="swords",title="Swords into Ploughshares"}
local blades={broad="Broad blade",smooth="Thin, unmarked blade",nick="Thin blade with crescent"}
local cuts={melt="Melt and recast",neck="Cut at the neck",shoulder="Cut at the shoulder"}
local claim="At least one ceremonial sword was cut down for use as a plough shoe. The other three are unaccounted for. Neither the salvager nor the owner can be identified."
M.plates={
	F={"Take the four mounts at full scale. Keep the socket edge.","Trace the longest outline alone.",
		"Pat / It looks magnificent reduced to fit the sheet. How far apart were the rivets? Use the scale between the mounts.",
		"Four empty mounts. Two broad outlines and two very thin blades with a double shoulder. The thin pair have rivets 52 mm apart. One has a little crescent nick by its shoulder. Keep the edge of the filled socket on the same sheet."},
	G={"Slip a mirror under the shelf for the clay impression.","Follow the scallops on the cable cover.",
		"Pat / I shall want a word about that cover later. The potter worked in clay. Look underneath.",
		"A potter impressed an unfinished blank into wet clay. The stepped edge shows a cold cut. A cut at the shoulder saves both rivet holes. A cut through the neck takes one. Melting the blade would lose both original holes."},
	H={"Print the scene and lift the outline from the repair beside it.","Enlarge the little scene alone.",
		"Dessa / Beautiful. But that farmer would come up to my ankle. We need a measurement from something full size.",
		"Below the four hoods a farmer tips the point of a plough shoe into the soil. The shoe fits over a wooden stock. Beside it, the clay bed of a discarded shoe has two fixing holes 52 mm apart and a crescent at the worn edge."}
}

function M.read(f)
	f.mounts=f.street and f.photoF
	f.blank=f.street and f.photoG
	f.shoe=f.street and f.photoH
	f.metalReady=f.mounts and f.blank and f.shoe
	f.pattern=f.metalReady and blades[f.pattern] and f.pattern or false
	f.cut=f.pattern and cuts[f.cut] and f.cut or false
	f.down=f.cut and f.point=="soil"
	f.turned=f.cut and f.face=="stock"
	f.bladeFit=f.pattern=="nick" and f.cut=="shoulder" and f.down and f.turned
	f.reuse=f.bladeFit and f.reuse=="one"
end

function M.progress(f)
	if f.reuse then return "Filed. Four mounts, one match." end
	if f.bladeFit then return "The tracing fits. Check Pat's claim." end
	if f.metalReady then return f.pattern and "Your hinged strip is waiting on the bench." or "All three copies are here. Lay out a blade." end
	local missing={}
	for key in ("FGH"):gmatch(".") do
		if not f["photo"..key] then table.insert(missing,key) end
	end
	return "Still needed - "..table.concat(missing,", ")..". Cross from D to F. Double back from F for G and return to F. Take the far stair to H."
end

local function state(f)
	local band=blades[f.pattern].."  /  "..(cuts[f.cut] or "Uncut")
	if not f.cut then return band end
	local point=f.down and "Point in the soil." or "Point in the air."
	local face=f.turned and "Cut face against the stock." or "Cut face out."
	local edge=f.pattern=="broad" and "The edges hang over both sides of the bed." or
		f.pattern=="smooth" and "Right width. Nothing accounts for the crescent." or
		f.cut=="melt" and "Both original holes and the nick are gone." or
		f.cut=="neck" and "One original hole has gone with the offcut." or
		not f.down and "The tip points up at the farmer." or
		not f.turned and "The nick lies against fresh wood. Both rivets miss the stock." or
		"Both pins drop through the stock. The crescent sits exactly on the worn edge."
	return band.."\n"..point.." "..face.."\n\n"..edge
end

local function help(f,add)
	if f.pattern~="nick" then
		add("Lay the thin, nicked outline on the bed.","sCut","pattern","nick")
		return "Dessa / Run a finger along the clay. Narrow bed, little bite at one end. Only one outline at F has both."
	elseif f.cut~="shoulder" then
		add("Keep both holes. Cut a fresh strip at the shoulder.","sRig","cut","shoulder")
		return "Dessa / There's a pin here for each hole. Put the knife across the shoulder, the way the potter did. A shorter strip leaves one pin loose."
	elseif not f.down then
		add("Pivot on Dessa's pin. Lower the point into the soil.","sRig","point","soil")
		return "Dessa / I'll hold the first hole. See the farmer up on the wall? Swing the point down till it bites into the soil."
	elseif not f.turned then
		add("Fold the tracing over her pin onto the stock.","sRig","face","stock")
		return "Dessa / I'll keep this pin where it is. The head of the other one needs solid wood behind it. Flip the tracing over."
	end
	add("Read the claim with Pat.","sClaim")
	return "Dessa lets go. Both pins stay put."
end

function M.page(id,f,add,photos)
	if id=="swords" then
		if f.reuse then add("Read the amended claim.","sFiled")
		elseif f.metalReady then
			add("Resume at Dessa's bench.",f.cut and "sRig" or f.pattern and "sCut" or "sBlade")
		end
		photos("FGH")
		return "Swords into Ploughshares   /   7,500 credits\n\nPat / I insured this expedition against the loss of four swords. The insurer wishes to know when anybody last saw one.\n\n"..M.progress(f)
	end
	if not f.metalReady then return end
	if id=="sFiled" and f.reuse then
		add("Examine the fitted tracing.","sProof")
		if not f.translation then add("Open Ilin's folder.","tongue") end
		return "Pat / My amended declaration. Four empty ceremonial mounts. The premium has gone down by a most gratifying amount.\n\n"..claim.."\n\nPat rolls up the tracing with the edge of the filled socket still attached."
	elseif id=="sProof" and f.reuse then
		add("Try fitting a spare copy of the cut strip.","sFold00")
		return state(f).."\n\nPat / It is the little bite that singles this one out. Fifty-two millimetres would do for either of the thin pair."
	end
	if f.reuse then
		-- Practice lives on the page. Never turn the filed strip over.
		local point,face=id:match("^sFold([01])([01])$")
		if not point then return end
		local strip={pattern=f.pattern,cut=f.cut,down=point=="1",turned=face=="1"}
		add(strip.down and "Raise the point." or "Lower the point.","sFold"..(strip.down and "0" or "1")..face)
		add("Flip the tracing over.","sFold"..point..(strip.turned and "0" or "1"))
		add("Compare with the filed fit.","sProof")
		return "Spare strip  /  "..state(strip)
	end
	if id=="sBlade" then
		for _,k in ipairs({"broad","smooth","nick"}) do
			add(blades[k]..". Start a fresh strip.","sCut","pattern",k)
		end
		add("Ask Dessa where to start.","sHelp")
		return "The three tracing patterns turn on a hinge. Only paper will be cut.\n\nF  /  Two broad blades. Two thin with double shoulders and holes 52 mm apart. One thin blade has a crescent nick.\nH  /  Narrow bed, two holes 52 mm apart, crescent at the worn edge.\n\nWhich pattern will you lay over the shoe?"
	elseif id=="sHelp" then return help(f,add)
	elseif id=="sCut" and f.pattern then
		for _,k in ipairs({"neck","shoulder","melt"}) do add(cuts[k]..".","sRig","cut",k) end
		add("Choose another tracing.","sBlade")
		add("Ask Dessa to hold a hole.","sHelp")
		return state(f).."\n\nG  /  The potter's blank shows a cold cut. At the shoulder both holes survive. Through the neck only one survives. Recasting loses the original holes.\n\nH  /  Two pins on a wooden stock."
	elseif id=="sRig" and f.cut then
		if f.bladeFit then add("Show Pat the match.","sClaim") end
		add(f.down and "Raise the point." or "Turn the point into the soil.","sRig","point",f.down and "sky" or "soil")
		add("Flip the tracing over.","sRig","face",f.turned and "out" or "stock")
		add("Undo the cut. Take a fresh strip.","sCut","undo")
		add("Try another blade.","sBlade")
		add("Ask Dessa to hold a hole.","sHelp")
		return state(f).."\n\nH  /  The point ploughs the soil. The holes sit on the stock. Look for the nick at the worn edge."
	end
	if not f.bladeFit then return end
	if id=="sClaim" or id=="sAll" or id=="sLord" then
		add("All four swords went to the fields.","sAll")
		add("At least one became a plough shoe.","sCheck")
		add("The farmer had Pall's own sword.","sLord")
		add("Review the match.","sRig")
		local line=id=="sAll" and "Pat / Three more shoes, please. The insurer requires a separate impression for each." or
			id=="sLord" and "Pat / In whose name shall I submit the claim? Neither the mount nor the shoe carries an owner's mark." or
			"Pat / Shall I enter a name? A quantity? I have a very small box for particulars."
		return line.."\n\n"..state(f).."\n\nWhat can Pat put in writing?"
	elseif id=="sCheck" then
		add("Amend the claim. Receive 7,500 credits.","sFiled","reuse","one")
		add("Review the wording.","sClaim")
		return claim.."\n\nPat holds its stamp over the form."
	end
end

local function reset(save,cut)
	save("cut",cut)
	save("point","sky")
	save("face","out")
end

function M.apply(id,f,action,value,save)
	if not f.metalReady or f.reuse then return false end
	if action=="pattern" and blades[value] then
		save("pattern",value)
		reset(save,"")
	elseif action=="cut" and f.pattern and cuts[value] then reset(save,value)
	elseif action=="undo" and f.cut then reset(save,"")
	elseif action=="point" and f.cut and (value=="soil" or value=="sky") then save(action,value)
	elseif action=="face" and f.cut and (value=="stock" or value=="out") then save(action,value)
	elseif action=="reuse" and id=="sCheck" and f.bladeFit and value=="one" then save(action,value)
	else return false end
	return true
end
return M
