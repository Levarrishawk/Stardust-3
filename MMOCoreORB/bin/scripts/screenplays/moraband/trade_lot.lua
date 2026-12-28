-- The signed transfer, the fitted clay and the public statement are separate evidence.
local L={}
local Recover=require("screenplays.moraband.trade_recovery")
local proof={buy="price",bluff="instruction",stop="felt"}
local exhibit={
	buy="The seller's price sheet lists a separate charge for each famous name.",
	bluff="A standing order from claims desk 6 required the entire outer back. The recording stays private.",
	stop="A tracing of the felt shows all three inserts travelled in one outer."
}
local people={
	carrier={by="Dela Henn",line="I accepted one sealed outer at the sorting cloth. All three inserts were already inside.",
		record="Deposit the movement sheet under seal. Dela can defend her licence. No sketch. Findspot unknown."},
	packer={by="The packer",line="I lifted the strip whole. The first break came when we tried to shut the lid.",
		record="Return the sheet to Dela unfiled. Remove the link to the packing mark. Anonymous sketch of the lamp bedding. No certified carrier statement."}
}
local custody={
	repository="Repository original in a reversible mount. Tovan gets an impression.",
	yard="Original in the yard's locked teaching case. Ministry loan K-47. Repository cast."
}
local names={P="Pall",S="Sadow",R="Ragnos"}
local marks={P="Finished left end. Thumb groove begins. V break on right.",
	R="V on left. Soot over the groove. Step on right.",
	S="Step on left. Groove fades into soot. Finished right end."}
local function valid(s)
	if s and #s==3 then
		local v=s:upper()
		return v:find("P") and v:find("S") and v:find("R")
	end
end

function L.read(get,f)
	f.lotJob=f.hold and get("lotJob")=="1"
	if not f.lotJob then return end
	local method=get("method")
	if not proof[method] then return end
	f.method=method
	f.fought=get("fought")=="1"
	Recover.read(get,f)
	f.transfer=f.ready and get("transfer")==proof[method]
	if not f.transfer then return end
	local board=get("layout")
	f.layout=valid(board) and board or "PSR"
	f.joined=f.layout=="prs" and get("joined")=="clay"
	f.carrier=get("carrier")=="sheet"
	f.packer=get("packer")=="sketch"
	f.heard=f.carrier and f.packer
	if not f.joined or not f.heard then return end
	local who,where=get("witness"),get("custody")
	if people[who] then f.witness=who end
	if custody[where] then f.custody=where end
	if not f.custody or not f.witness then return end
	f.terms=proof[method]..":"..where..":"..who
	f.preview=get("preview")==f.terms
	f.sealed=f.preview and get("sealed")==f.terms
	local cast=get("cast")
	f.cast=valid(cast) and cast or "PSR"
end

local function statement(w)
	local t=people[w]
	return t.by.."  /  "..t.line
end
function L.catalogue(f)
	if not f.sealed then return end
	-- The exhibition may quote only this line. Keep private interviews out of the export.
	return {method=f.method,proof=proof[f.method],custody=f.custody,witness=f.witness,
		credit=people[f.witness].by,quote=people[f.witness].line,sketch=f.witness=="packer",
		text=custody[f.custody].."\n"..statement(f.witness).."\n"..exhibit[f.method]}
end

local function join(a,b)
	if a:upper()..b:upper()=="PR" or a:upper()..b:upper()=="RS" then
		if a..b~=(a..b):lower() then return "Edges match. Turn the marked faces down to check the soot." end
		return a=="p" and "V closes. Thumb ridges meet." or "Step closes. Soot runs across."
	end
	if a:upper()=="S" or b:upper()=="P" then return "A finished edge leaves a gap." end
	return "A step catches on a V."
end
local function board(id,f,add)
	local layout=f.sealed and f.cast or f.layout
	local function move(label,v)
		add(label,"lotLamp",f.sealed and {cast=v} or {layout=v})
	end
	local a,b,c=layout:match("(.)(.)(.)")
	if id=="lotLamp" then
		local lines={f.sealed and "PRACTICE CAST   /   Filed return unchanged." or "Dela opens the three lids under the inspection camera. The names come from copies of Malk's cards."}
		for i=1,3 do
			local ch=layout:sub(i,i)
			local k=ch:upper()
			local label=names[k]
			local back=ch~=k
			table.insert(lines,label.."  /  "..(back and marks[k] or "Face up. A row of clay ridges."))
			move("Turn "..label.." over.",layout:sub(1,i-1)..(back and k or ch:lower())..layout:sub(i+1))
		end
		move("Exchange left and middle.",b..a..c)
		move("Exchange middle and right.",a..c..b)
		move("Exchange the two ends.",c..b..a)
		add("Try the join under the lamp.","lotFit")
		add("Ask Pevra how to start.","lotHint")
		return table.concat(lines,"\n")
	elseif id=="lotHint" then
		add("Return to the clay.","lotLamp")
		return "Pevra  /  Show the backs. Put the finished ends outside. Fit the V first, then the step. Now follow that dark stripe with the light."
	elseif id=="lotFit" then
		if layout~="prs" then
			add("Adjust the pieces.","lotLamp")
			return "LEFT JOIN   /   "..join(a,b).."\nRIGHT JOIN   /   "..join(b,c)
		end
		if not f.sealed then
			add("One worked strip of fired clay, later broken in three.","lotFound",{joined="clay"})
			add("Three impressions left by three Dark Lords.","lotClaim")
			add("The potter worked for Pall.","lotClaim")
		else add("Try the cast again.","lotLamp",{cast="PSR"}) end
		return "The lamp follows one thumb drag from end to end. Old soot covers the ridges. The fresh breaks cut through both.\n\nVossik  /  Three Dark Lords. One thumb.\nPevra  /  He used the other hand to hold the board.\nYou  /  You saw him?\nPevra  /  No. I make tiles."
	elseif id=="lotClaim" then
		add("Read the join again.","lotFit")
		return "Pevra  /  Where do you see a name in that groove? Tell them what the clay tells you."
	end
end

local function outcome(f,site)
	if site=="vossik" then return "Vossik lays one ordinary stone across all three cushions.\n\nYou  /  Whose?\nVossik  /  Mine. I bought it this morning.\nYou  /  Can you prove that?\nVossik  /  I've been hoping you'd ask.\n\n[He produces a receipt.]" end
	if site=="tovan" then return f.custody=="yard" and "Tovan  /  They inspect it once a year. My apprentices inspect it every day." or "Tovan  /  The impression is good enough to teach the join. For the clay, ask Conservation." end
	if site=="reltha" then return f.custody=="yard" and "Reltha  /  That's our cast. The original is on loan to the cutting yard." or "Reltha  /  One number. Three pieces. You can lift each one out without touching the others." end
	if site=="dela" then return f.witness=="carrier" and "Dela  /  They asked who split it. I gave them the annex number." or "Dela  /  I've got my sheet back. What I haven't got is an independent signature." end
	if site=="pevra" then return f.witness=="packer" and "Pevra  /  Did they leave my name off? Good. See that line under the bedding? That's as far as the shelf went." or "Pevra  /  The drawing stays in my pocket. That was the bargain." end
	if site=="jessa" then return "Jessa  /  The quarry account's open. My name is on the manifest. Exactly where I left it." end
	if site=="malk" then return f.method=="stop" and "Malk  /  I paid those two to look after the brass box. They did." or "Malk  /  Perhaps you'd be interested in an empty case?" end
	return "The loader puts the blue teaching case back into service. Toll's access to the returns drawer is suspended pending review."
end

function L.page(site,id,f)
	local rows={}
	local function add(label,dest,changes) table.insert(rows,{label,dest,changes}) end
	local function page(text)
		if not text then return end
		if id~="lot" and f.lotJob then add("Lot 47 - return to the case.","lot") end
		add("Open the original freight book.","book")
		return text,rows
	end
	if not f.hold then return end
	if not f.lotJob then
		if id~="lotOffer" then return end
		add("Keep the lot together. I'll bring it in.","lot",{lotJob="1"})
		add("Leave the offer on the counter.","exit")
		return page("LOT 47   /   Last impressions of Pall, Sadow and Ragnos\n\nThe hold stopped one release. Malk's buyer is coming for Ragnos first. Once the pieces go their separate ways we lose the chance to match them.\n\nRecover the whole load and file a return for 25,000 credits plus the 25,000 expedition bonus.")
	end
	if id=="lot" then
		local text
		if f.sealed then
			add("Read the signed return and permitted quotation.","lotReceipt")
			add("Practise on the cast.","lotLamp")
			add("Ask Vossik whose stone this is.","lotStone")
			text=outcome(f,site).."\n\nCT-212 at -1715, -656 has your honours and Lot 47."
		elseif not f.transfer then
			if f.method then add("Continue - "..Recover.labels[f.method],"lotWork") end
			add(f.method and "Review or change the approach." or "Consider the three approaches.","lotRoutes")
			text=Recover.summary(f)
		else
			if not f.joined then add("Open the lids and turn the fragments.","lotLamp") end
			add(f.carrier and "Review Dela's terms." or "Hear Dela privately.","lotDela",{carrier="sheet"})
			add(f.packer and "Review the packer's terms." or "Hear Pevra privately.","lotPevra",{packer="sketch"})
			if f.joined and f.heard then add("Prepare or revise the return.","lotTerms") end
			if f.preview then add("Review the current return before signing.","lotPreview") end
			text=exhibit[f.method].."\n\n"..(f.joined and "One fired strip, broken in three. Maker unknown." or "Three fragments in hand. Find out how they fit.").."\n"..(f.heard and "Both offers heard. Only one movement sheet." or "Hear both offers before deciding.")
		end
		if not f.sealed then add("Directions and marker preference.","lotMap") end
		add("Put the case away.","exit")
		return page(text)
	elseif id=="lotMap" and not f.sealed then
		add("Mark the nearest desk.","lot",{guide="desk"})
		add("Follow the field leads.","lot",{guide="field"})
		add("Leave the marker off.","lot",{guide="off"})
		return page("Jessa 1095, -5290. Loader -1722, -656. Both can buy or call for a return.\n\nInterception only - read the mats at the sorting cloth (532, -5076). Travel northwest to the weigh post (456, -4940). Watch for wildlife. You can stop the sled without fighting.\nSetting - "..f.guide)
	end
	if not f.transfer then return page(Recover.page(site,id,f,add)) end
	if (not f.joined or f.sealed) and (id=="lotLamp" or id=="lotFit" or id=="lotHint" or id=="lotClaim") then
		return page(board(id,f,add))
	end
	if f.sealed then
		if id=="lotSigned" then
			add("Read the filed copy.","lotReceipt")
			return page("RETURN SEALED   /   "..custody[f.custody].."\n"..people[f.witness].record.."\n\nToll has lost access to the returns drawer pending review. CT-212 at -1715, -656 has Lot 47 and your title, Of Questionable Provenance.")
		elseif id=="lotReceipt" then
			return page(L.catalogue(f).text.."\n"..people[f.witness].record.."\n\nFees   /   "..f.total.." of 75,000 credits deposited. CT-212 can settle any balance.")
		elseif id=="lotStone" then return page(outcome(f,"vossik")) end
		return
	end
	if id=="lotTaken" then
		return page(Recover.after[f.method].."\n\n"..exhibit[f.method].."\nAll three pieces are in your care. Hear both witnesses and try the join in either order.")
	elseif id=="lotFound" and f.joined then
		return page("RECOVERY SLIP   /   One worked strip. Three pieces. Maker and owner unknown. A fit alone cannot establish a findspot.")
	elseif id=="lotDela" then
		return page("Dela  /  File my original movement sheet as a sealed annex. If they come for my licence I'll have an independent receipt. This is all I can swear to.\n\n"..statement("carrier").."\n\nThe sheet links Pevra to her mark. File it and she keeps her drawing.")
	elseif id=="lotPevra" then
		return page("Pevra  /  I drew the shelf before they scraped the bedding out. Give the sheet back to Dela unfiled. Lose the link to my mark. You can print the drawing and this much under 'the packer'.\n\n"..people.packer.line.."\n\nDela loses the witnessed deposit. A copy would still identify me.")
	end
	if not f.joined or not f.heard then return end
	if id=="lotTerms" then
		local function choose(label,key,value)
			if f[key]~=value then add(label,"lotTerms",{[key]=value,preview="-"}) end
		end
		choose("Repository original. Impression to the yard.","custody","repository")
		choose("Yard study loan. Cast to the Repository.","custody","yard")
		choose("File the sealed annex. Quote Dela.","witness","carrier")
		choose("Return the sheet. Accept the anonymous sketch.","witness","packer")
		if f.terms then add("Inspect the mount and exact return.","lotPreview",{preview=f.terms}) end
		return page("DRAFT   /   One original sheet. You cannot give both witnesses the original.\n\n"..(custody[f.custody] or "Choose a home for the clay.").."\n"..(f.witness and people[f.witness].record or "Choose whose terms to accept.").."\n\nNothing is filed until you sign.")
	elseif id=="lotPreview" and f.preview then
		add("Seal this return. The deposit and statement are final.","lotSigned",{sealed=f.terms})
		add("Change the terms.","lotTerms")
		return page("Three pieces in one removable cradle. Three empty name clips.\n"..custody[f.custody].."\n"..statement(f.witness).."\n"..people[f.witness].record.."\n\n25,000 credits for the return and 25,000 for the expedition. CT-212 holds the case and title.")
	end
end
return L
