local W=require("screenplays.moraband.pall_walks")
local H={key="home",title="A Long Way from Home"}
H.plates={
	J={"Lower the lens between the shards. Include the mirror.","Look down over the fallen uprights.",
		"Omor / All I can see from up there is a roof. Come down to the height of the little door. Pat left a polished mirror behind the shelf.",
		"A thin block has slipped forward. Two palms by three, one finger thick. A mill, a wheel, three steps and a door on the face. In the inspection mirror, a set of straight lines on the back. One end has already broken clear of the frame."}
}
local account="Ruva's bill  /  One small house, paid by Vadr of the arriving company.\n\nVadr paid to see his sister's mill house again. Ruva cut it from the end of her own doorstep after the six families were evicted. On the back she drew the way home to Kiln Row."
local fronts={
	mill="Closed  /  Vadr's mill house. A knock and the kettle goes on.\nOpen  /  Ruva's Kiln Row. A long stride and her father sleeps on.",
	kiln="Closed  /  Ruva's Kiln Row. The children step over the loose board.\nOpen  /  Vadr's mill house. He makes sure his sister hears him."
}

function H.read(f)
	f.tilt=f.title and f.photoJ and f.tilt=="wheel"
	f.model=f.tilt and f.model=="right"
	f.fit=f.model and f.fit=="pivot"
	W.read(f)
	f.display=f.mill and f.kiln and fronts[f.display] and f.display or false
end

function H.status(f)
	if f.display then return "Dessa has set out both walks. "..(f.display=="mill" and "The mill house" or "Kiln Row").." faces the visitor." end
	if f.mill and f.kiln then return "Both doors open. Compare the walks with Ruva's bill." end
	if f.fit then
		if f.mill then return "Vadr is home. Resume Ruva's walk through Kiln Row." end
		if f.kiln then return "Ruva is home. Resume Vadr's walk by the mill." end
		return "Both walks are on the bench. Each figure stays where you leave it."
	end
	if f.model then return "Fit the broken end to the earlier casts from B, C or F." end
	if f.tilt then return "Turn the copy over and check the hinge against the mirror." end
	if f.photoJ then return "The recess is in focus. Set the mill upright." end
	return "Use survey J or pass the lid at I to photograph the mason's recess."
end

local function mount(id,f,add)
	if not f.tilt then
		if id=="hModel" or id=="hDry" or id=="hSide" then
			add("Set the channel lip below the wheel.","hDry")
			add("Set the lip above the wheel.","hUpright","tilt","wheel")
			if id~="hSide" then add("Inspect the lip from the side.","hSide") end
			add("Ask Dessa to run a drop of water.","hWaterHelp")
			local view=id=="hDry" and "The drop falls on the ground. The little wheel stays dry. Dessa tips the mount back." or
				id=="hSide" and "In profile, a narrow channel sticks out over the paddles. Its open end has a stain running down from the lip." or
				"Pat has made a turning copy from J. On the side of the house, a wheel. Beside it, a little channel that ends in mid-air."
			return view.."\n\nDessa / Which way up would it have to be for the mill to work?"
		elseif id=="hWaterHelp" then
			add("Raise the lip so the drop falls on a paddle.","hUpright","tilt","wheel")
			return "Dessa holds a drop on the end of a pin. 'Turn the block until I can let this go and make the wheel turn.'"
		end
	elseif not f.model then
		if id=="hUpright" then
			add("Turn the copy over.","hFlip")
			return "The water spills over the wheel. It turns half a revolution.\n\nFace  /  Hinge edge on your LEFT. Dessa puts a copper clip there. The top stays up as she turns the frame like a page.\n\nPat / The back view on the camera came through a mirror."
		elseif id=="hFlip" or id=="hMirror" then
			add("Mark the hinge at the left, as in the mirror.","hMirror")
			add("Mark the hinge at the right, beside the clip.","hOriented","model","right")
			add("Turn the copy back to the mill.","hUpright")
			add("Have Dessa follow the clip.","hClip")
			return (id=="hMirror" and "The pin falls through air. That's the reflected edge." or "The back is covered in fine setting-out lines.").."\n\nMirror at J  /  Hinge on the LEFT.\nBack of the turned copy  /  Copper clip on the RIGHT. One line runs to a broken fork.\n\nWhich edge belongs to the hinge?"
		elseif id=="hClip" then
			add("Set the pin through the clip on the right.","hOriented","model","right")
			return "Dessa / Keep your finger on the clip as I turn the frame. Your finger has moved to the right. Only the mirror puts it back on the left."
		end
	end
end

local function fit(id,add)
	if id=="hOriented" or id=="hDrain" or id=="hSocket" then
		add("Lay the fork across the drain at C.","hDrain")
		add("Fit it to the filled mount at F.","hSocket")
		add("Seat it beside the door pivot at B.","hFitted","fit","pivot")
		add("Ask Dessa to trace the break.","hJoinHelp")
		local lead=id=="hDrain" and "The grooves touch. The fork hangs out over empty space. The channel is too deep for this little repair." or
			id=="hSocket" and "One point fits in the rivet hole. The other lifts the whole house off the table." or
			"The drawing reads straight now. A line stops at the broken end of a little swallow-tail repair."
		return lead.."\n\nB  /  Worn pivot and half a forked patch.\nC  /  Straight channel cut in two.\nF  /  Round socket filled with plaster.\n\nWhere did Ruva get the stone?"
	elseif id=="hJoinHelp" then
		add("Bring the two halves together at B.","hFitted","fit","pivot")
		return "Dessa / Here are the two points of a swallow's tail. I need the other half of that repair. Try the paving cast, the one with the door pivot underneath."
	end
end

local function display(id,f,add)
	if f.display then
		if id=="hFiled" then
			add("Read Ruva's account.","hBill")
			add("Try either walk again.","hWalks")
			return fronts[f.display].."\n\nDessa / How much do you think she charged him for the other one?\n\nOmor / Nothing. He never turned it over.\n\nIlin / You don't know that.\n\nOmor / No. I'd like to."
		elseif id=="hBill" then
			add("Look at the display.","hFiled")
			return account.."\n\n"..fronts[f.display]
		end
	elseif id=="hAccount" then
		add("Put the mill house on the front.","hMillFront")
		add("Put Kiln Row on the front.","hKilnFront")
		add("Walk either street again.","hWalks")
		return account.."\n\nDessa / Just one line on the bill. I can give you either house on the front. Whoever opens it gets both."
	elseif id=="hMillFront" or id=="hKilnFront" then
		local side=id=="hMillFront" and "mill" or "kiln"
		add("Leave it this way. Receive 10,000 credits.","hFiled","display",side)
		add("Try the other house on the front.","hAccount")
		return "Dessa sets the folded model down and opens it for you.\n\n"..fronts[side].."\n\n"..account.."\n\nKeep this order?"
	end
end

function H.page(id,f,add,photos)
	if not f.title then return end
	if id=="home" then
		if f.display then add("See the finished display.","hFiled")
		elseif f.mill and f.kiln then add("Compare the walks with the bill.","hAccount")
		elseif f.fit then add("Resume at the folding model.","hWalks")
		elseif f.model then add("Fit the broken end.","hOriented")
		elseif f.tilt then add("Turn the copy over.","hFlip")
		elseif f.photoJ then add("Set the mill upright.","hModel") end
		if f.mill and f.kiln then add("Walk either street again.","hWalks") end
		photos("J")
		add("Read the dimensions with Omor.","nOffcut")
		return H.title.."   /   10,000 credits\n\n"..H.status(f).."\n\nOmor / Two palms by three. One finger thick. Ruva charged Vadr for one house. I think we've found it."
	end
	if not f.photoJ then return end
	if not f.model then return mount(id,f,add) end
	if not f.fit then return fit(id,add) end
	if id=="hFitted" then
		add("Open Dessa's folding model.","hWalks")
		return "The broken fork closes. The line runs over the join, around the pivot and up to a split roof. Ruva's mark.\n\nIlin / Here's the mill Vadr wanted. And on the back, every step Ruva took to her own front door. The stone came out of her doorstep when they cleared Kiln Row."
	elseif id=="hWalks" then
		if f.display then add("See the finished display.","hFiled")
		elseif f.mill and f.kiln then add("Compare the walks with the bill.","hAccount") end
		local first=f.mill and not f.kiln and "kiln" or "mill"
		W.offer(first,f,add)
		W.offer(first=="mill" and "kiln" or "mill",f,add)
		return "Dessa unfolds two little streets. Each has a channel, a stair and a door.\n\nIlin / The words are my translations of Vadr's instructions and Ruva's chalk game. The figure in bed, the children, the kettle and all the sounds are Dessa's work. We have no recording of either family.\n\n"..H.status(f)
	end
	if f.mill and f.kiln then
		local text=display(id,f,add)
		if text then return text end
	end
	return W.page(id,f,add)
end

function H.apply(id,f,action,value,save)
	if not f.title or not f.photoJ or f.display then return false end
	if action=="tilt" and not f.tilt and value=="wheel" and
		(id=="hModel" or id=="hSide" or id=="hDry" or id=="hWaterHelp") then
		save(action,value)
	elseif action=="model" and f.tilt and not f.model and value=="right" and
		(id=="hFlip" or id=="hMirror" or id=="hClip") then
		save(action,value)
	elseif action=="fit" and f.model and not f.fit and value=="pivot" and
		(id=="hOriented" or id=="hDrain" or id=="hSocket" or id=="hJoinHelp") then
		save(action,value)
	elseif action=="display" and f.mill and f.kiln and
		((id=="hMillFront" and value=="mill") or (id=="hKilnFront" and value=="kiln")) then
		save(action,value)
	else return W.apply(id,f,action,value,save) end
	return true
end
return H
