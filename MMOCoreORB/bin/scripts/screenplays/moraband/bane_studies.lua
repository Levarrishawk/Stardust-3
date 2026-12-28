local M={}
local function oneOf(x,a,b) return (x==a or x==b) and x end
function M.read(f,v)
	local function detail(k,value) return f["photo"..k] and v["detail"..k]==value end
	f.caseTaken=v.caseTaken=="1"
	f.standing=f.caseTaken and detail("A","drag")
	f.kneeling=f.caseTaken and detail("B","return")
	f.turn=f.standing and f.kneeling and detail("C","rings") and detail("D","tracks") and detail("I","across") and v.turn=="frames"
	f.route=f.turn and detail("G","frames") and detail("H","rests") and v.route=="stops"
	f.repairs=f.route and v.repairs=="dated"
	f.strip=f.route and detail("F","bay") and v.strip=="fork"
	f.bounds=f.repairs and f.strip and v.bounds=="31-46"
	f.caption=f.bounds and oneOf(v.caption,"reader","repair")
	f.figures=f.route and detail("E","bases") and v.figures=="three"
	f.frames=f.route and v.frames=="lip"
	f.variants=f.frames and f.figures and v.variants=="stop"
end
local function use(f,add,k,action,label,value)
	local page="view"..k
	if f["detail"..k] then add(label,action,value)
	else add("Inspect "..k.." in the survey.",page) end
end

local failures={
	mount={"doors","Reltha / The scratches stop at the empty mount. Where does the foot traffic go?"},
	skid={"doors","The stair to J has one broad skid ending at a broken tread. The twin scuffs cross it. A heavy load passed once."},
	other={"doors","A has a worn outer lip. At B the stroke trails outside. The steps pause twice at H."},
	shim={"many","The bright strip has both sets of tooth marks on its reverse. It was packing between two faces."},
	order={"many","The fork has nowhere to seat. Start with the square peg and stop at the hook."},
	early={"many","A cut made before 31 would have gone away with the old surface."},
	late={"many","The cut would pass through patch 46. Instead the mortar fills it."},
	date={"many","You can date a repair, but the start of the calendar is lost. Try a more modest caption."},
	size={"cut","The smallest hand repeats the most damaged stroke. Letter size gives no order here."},
	allSix={"cut","Three sheets have no common blemish. You cannot place all six in order."},
	border={"cut","Both joins are open. Fit the diagonal break first, then the double nick."},
	wheel={"dust","The whole wheel headed downstairs. Our caster has a piece missing."},
	bay={"dust","Old dust fills the screw holes. Find a rectangle on top of the fresh broom marks."},
	handler={"dust","The movement signature belongs to the person who packed the sheet. The boxed approval is in another hand."},
	theft={"dust","Pecks / Ministry stock 44. Flat sleeve, one. Ancient objects removed, zero."}
}
function M.page(id,f,add)
	local fail=failures[id]
	if fail then add("Take another look.",fail[1]) return fail[2] end
	if id=="doors" and f.caseTaken then
		if f.route then return "The pilgrims stopped at both rests in H. The burial stair led away from their route." end
		if not f.standing or not f.kneeling then
			if not f.standing then add("A - Standing threshold","viewA") end
			if not f.kneeling then add("B - Kneeling threshold","viewB") end
			return "The Second Door / Check repairs just inside both doors. Leave the paving ticket outside untouched. Which way did the traffic run?"
		end
		if not f.turn then
			for _,k in ipairs({"C","D","I"}) do
				if not f["detail"..k] then add("Follow the wear at "..k,"view"..k) end
			end
			if f.detailC and f.detailD and f.detailI then
				add("Follow the heavy skid down to J.","skid")
				add("Cross the octagon towards the stripped frames.","doors",{turn="frames"})
				add("Stop at the robbed mount.","mount")
			end
			return "A inward, B outward. Align the rings at C, join the scuffs at D and follow the five figures to the octagon at I. Which trail keeps the two narrow strokes?"
		end
		if not f.detailG then add("G - Stripped frames","viewG") end
		if not f.detailH then add("H - Vigil bench","viewH") end
		if f.detailG and f.detailH then
			add("In at A. Both rests at H. Out at B. File the plan.","filedRoute",{route="stops"})
			add("In at B. Straight to the lid. Out at A.","other")
		end
		return "Follow the turn through G to H. Look for two places where the trail stops. Reltha needs the customary route, not a rule for every visitor."
	elseif id=="filedRoute" and f.route then
		add("When was this written?","many")
		add("What did they take away?","cut")
		return "Reltha / The wear stops at one rest and starts at the other. Open either folder. You can leave one spread out while you work on the other."
	elseif id=="many" and f.route then
		if f.caption then return "The Last of the Many / The public victory panel was already there in year 12. The claim came between repairs 31 and 46." end
		if not f.repairs or not f.strip then
			if not f.repairs then add("C - Read the maintenance register.","register") end
			if not f.strip then use(f,add,"F","strip","F - Turn out the damaged strip.") end
			return "The Last of the Many / The public panel claims the host went to war, the Many fell and Bane stood alone. Pecks wants the dates of the work done here and all three faces of the panel."
		elseif not f.bounds then
			add("Before the new surface in 31.","early")
			add("After 31, before patch 46.","many",{bounds="31-46"})
			add("Later than 46.","late")
			return "Place the first-person cut / A drawing on the last face aligns with C. 'I saw' crosses the replacement surface stamped 31. Mortar from 46 fills the last stroke. The panel was already being cleaned in 12."
		end
		add("File - A later reader speaks.","reported",{caption="reader"})
		add("File - The hall acquired a witness between 31 and 46.","reported",{caption="repair"})
		add("File 31 as the year the Many fell.","date")
		return "Pecks / I can date the cut to within fifteen register years.\n\nHow old was the writer?\n\nPecks / You have discovered the limit of my good news."
	elseif id=="register" and f.route and not f.repairs then
		add("Keep the three repair dates together.","many",{repairs="dated"})
		return "Local maintenance register. Epoch lost.\n12 / Reset rings. Clean Bane's victory panel.\n31 / Replace processional surface.\n46 / Patch edge beside second ring."
	elseif id=="strip" and f.route and f.detailF and not f.strip then
		add("Company, bright strip, single figure.","shim")
		add("Company, fall, single figure.","many",{strip="fork"})
		add("Fall, company, single figure.","order")
		return "F / Square stop at the start. The company has a square peg and a broken fork. The fall has the fork and a hook. The lone figure takes a hook. The bright strip bears two impressions."
	elseif id=="cut" and f.route then
		if f.instruction then return "The Pilgrims' Cut / Leave yours. Take mine. Three related copies. The order of the others is lost." end
		if not f.figures or not f.frames then
			if not f.figures then use(f,add,"E","figures","E - Look across the three bases.") end
			if not f.frames then add("G - Lift the light under the frame lips.","frames") end
			return "The Pilgrims' Cut / Count from the turn. Compare the first, third and fifth positions on each side. Orla has taken an impression at each."
		elseif not f.variants then
			add("Smallest writing first.","size")
			add("Place every sheet in a single family.","allSix")
			add("Fork, fork and stop, both plus a stroke. Hold three aside.","cut",{variants="stop"})
			return "The fork survives in three hands. One also carries a stop. Another adds a stroke to both. The smallest hand has all three marks. The other readings have no fork. Which sequence could transmit the damage?"
		end
		add("Leave mine. Take yours.","border")
		add("Leave yours. Take mine.","reading")
		return "E / LEAVE [diagonal] ... TAKE [double nick] ...\nG / ... [double nick] MINE ... [diagonal] YOURS\n\nFit the broken borders to restore the lower line."
	elseif id=="figures" and f.detailE and f.route and not f.figures then
		add("Keep the upper words and the faint lower register.","cut",{figures="three"})
		return "E / First: 'I saw Bane stand alone.' A fork before alone. Third: same hesitation plus a stop. Fifth: 'I saw Bane stand the last.' Faint cuts below read LEAVE and TAKE."
	elseif id=="frames" and f.route and not f.frames then
		add("Keep the hidden line as well.","cut",{frames="lip"})
		return "G / First: 'after the fall.' Third: a fork, a stop and one more stroke. Fifth: two words where the others have one. Under the rebates are MINE and YOURS."
	elseif id=="reading" and f.variants and not f.instruction then
		for _,x in ipairs({{"alone","stand alone"},{"last","stand the last"},{"after","stand alone after the fall"}}) do
			add("Keep '"..x[2].."' for practice.","reported",{instruction="exchange",reading=x[1]})
		end
		return "Leave yours. Take mine.\n\nOrla / The one you leave behind is the one the next pilgrim learns by. Which would you rather have, Bane's words in your pocket or yours in somebody else's mouth?"
	elseif id=="reported" then
		if f.bothStudies then
			add("Follow the last case.","dust")
			return "Pecks / Seventh sheet. Inventory number, weight, instruction to remove from display. Text unavailable.\n\nReltha / An old thief would have taken the fittings. This one brought a sleeve."
		end
		add("Open the other investigation.",f.caption and "cut" or "many")
		return "One report filed. Reltha has kept the other folder open."
	elseif id=="dust" and f.bothStudies then
		if f.inventory then return "Orla moved sheet seven to Methods on Brell's instructions. The carbon and both interviews are attached." end
		if not f.caster then
			add("Follow the unbroken wheel towards the tomb.","wheel")
			add("Follow the missing crescent through E to F.","dust",{caster="archive"})
			return "Fresh Dust / Collection sweep, one shift after the first. A caster with a crescent missing left H, crossed G and reached I. The trail down the stair is complete. A broken print turns toward the figures."
		elseif not f.shelf then
			add("The old fittings at the end of the room.","bay")
			add("The middle outer bay. Tilt the view under its lip.","dust",{shelf="middle"})
			return "F / The end sockets have dust deep in their screw holes. A dust rectangle breaks the fresh sweep lines on the middle shelf against the outer wall."
		elseif not f.dispatch then
			add("Orla packed it. Brell approved the edit.","dust",{dispatch="47"})
			add("Brell packed it. Orla chose the caption.","handler")
			return "A perforated corner fits the retained carbon of dispatch 47.\n\nSix impressions. One comparison sheet to Methods. Movement: O. Dask. Boxed edit: Remove sheet seven from display. Retain 'six witnesses'. Approved: S. Brell."
		end
		add(f.orla and "Review Orla's account." or "Call Orla.","packer")
		add(f.brell and "Review Brell's return." or "Call Superintendent Brell.","editor")
		if f.orla and f.brell then
			add("Report a stolen antiquity.","theft")
			add("Returned under instruction. Correct inventory and request a scan.","methods",{inventory="returned"})
		end
		return "Dispatch 47 / One comparison sheet, Ministry stock 44. Take both accounts before correcting the inventory."
	elseif id=="packer" and f.dispatch and not f.inventory then
		add("Attach Orla's account.","dust",{orla="1"})
		return "Orla / I tried the exchange alone in the vigil room. I made the test, I packed it, I sent it where they told me. If they show the trial I want my name beside it."
	elseif id=="editor" and f.dispatch and not f.inventory then
		add("Attach Brell's signed return.","dust",{brell="1"})
		return "Brell / A modern test by one person cannot prove an ancient custom. Ask any editor. A witness is a copy of a text.\n\nReltha / I did ask an editor. What will a child on the other side of the glass think it means?"
	elseif id=="methods" and f.inventory then
		add("Reconstruct the visit.","witness")
		return "Methods file / Two impressions, a fresh pinhole and five little circles.\n\nOne visitor present. One copy here on arrival. One here on departure. Signed, Orla Dask."
	end
end
return M
