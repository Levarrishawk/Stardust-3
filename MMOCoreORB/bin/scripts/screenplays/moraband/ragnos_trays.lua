-- Later's dispatch board is private. No cart, driver or obstruction is
-- spawned. Uppercase moves advance a cart. Lowercase steps sideways at B.
local T={key="trays",title="After You"}
local foyer={later=true,dispatch=true,tallis=true,desk=true}
local function atDesk(k) return k=="later" or k=="dispatch" end
local function localBoard(k) return foyer[k] or k=="line" end

function T.active(f)
	return f.dispatch and not f.delivered
end

function T.next(f)
	if not f.dispatch then return "Ask Later or use his dispatch case in the foyer at A." end
	if not f.landing then return "Descend one flight from A to B. Examine the edging and compare both side openings with a tray." end
	return "Use Later's board in the foyer at A or at the speaking line at B. Get both loads through and check both slips."
end

-- Stop 0 is the single bay. Reconstruct from the saved moves so positions,
-- the crew that gave way and every undo agree after a reconnect.
local moves={"D","U","d","u"}
local function step(b,move)
	local d,u,y=b.down,b.up,b.yielded
	if move=="D" and d>=1 and d<5 then
		if d==3 and u==0 then y="up" end
		d=d+1
	elseif move=="U" and u>1 then
		if u==3 and d==0 then y="down" end
		u=u-1
	elseif move=="d" and (d==3 or d==0) then d=3-d
	elseif move=="u" and (u==3 or u==0) then u=3-u
	else return end
	if d~=u then return {down=d,up=u,yielded=y} end
end

local function board(path)
	local b={down=1,up=5}
	for i=1,#path do
		b=step(b,path:sub(i,i))
		if not b then return end
	end
	return b
end

local function arrived(b)
	return b and b.down==5 and b.up==1 and b.yielded
end

-- Search the legal positions, not the move histories. If every continuation
-- jams, the next useful action is to undo the most recent move.
local function hint(b)
	local queue,seen={{state=b}},{[b.down*6+b.up]=true}
	local i=1
	while i<=#queue do
		local current=queue[i]
		for _,move in ipairs(moves) do
			local nextBoard=step(current.state,move)
			if nextBoard then
				local first=current.first or move
				if arrived(nextBoard) then return first end
				local id=nextBoard.down*6+nextBoard.up
				if not seen[id] then
					seen[id]=true
					queue[#queue+1]={state=nextBoard,first=first}
				end
			end
		end
		i=i+1
	end
end

local function position(n)
	return n==0 and "the bay" or "stop "..n
end

local function moveName(b,move)
	local down=move=="D" or move=="d"
	local cart=down and "Down" or "Up"
	local result=step(b,move)
	local dest=down and result.down or result.up
	return cart.." / "..(dest==0 and "step into the bay" or "move to "..position(dest)).."."
end

local function rule(y)
	if y=="down" then return "Down waits in the bay. Up takes the landing with the loaded trays." end
	if y=="up" then return "Up waits in the bay. Down takes the landing with the padded trays." end
	return "Both crews have cleared the landing."
end

local function boardPage(id,f,add)
	local prefix=f.delivered and "replayTray" or "tray"
	local path=f[prefix.."Path"] or ""
	local b=board(path)
	if not b then
		add("Reset this board.","trayBoard","reset")
		return "Later / My two position reports disagree. We can set both loads back at their starting stops."
	end
	local done=arrived(b)
	local down=f[prefix.."Down"]==path
	local up=f[prefix.."Up"]==path
	local banner=f.delivered and "Practice / No fee" or "After You / Dispatch board"
	local text=banner.."\nDown / Padded trays at "..position(b.down)..", bound for 5.\nUp / Occupied trays at "..position(b.up)..", bound for 1."
	if id=="trayHint" and not done then
		local move=hint(b)
		if move then
			add("Take Later's suggestion.","trayBoard","move",move)
			local why="Only the landing at 3 has room to pass."
			if b.down==0 or b.up==0 then
				why=(move=="d" or move=="u") and "The other crew is past the landing. Rejoin the main line." or "Leave the waiting crew in the bay until the other has passed 3."
			end
			text=text.."\n\nLater / "..moveName(b,move).." "..why
		else
			add("Take back one move.","trayBoard","undo")
			text=text.."\n\nLater / We've gone past the only passing place. Undo until somebody can wait at 3."
		end
		add("Return to the board.","trayBoard")
		return text
	elseif id=="trayDown" and done and down then
		text="Dispatch to the court / Five. The padding arrived clean. One clerk has counted all the empty spaces twice.\n\n"..rule(done)
	elseif id=="trayUp" and done and up then
		text="Receipt at the foyer / One. Every occupied tray accounted for. One driver requests the return of a cold breakfast.\n\n"..rule(done)
	elseif id~="trayBoard" then return end
	if done then
		if down and up then
			if f.delivered then add("End this rehearsal.","trayRehearsed","issue",path)
			else add("Later, issue the instruction. 100 credits.","trayIssued","issue",path) end
		end
		if not down then add("Read the court's dispatch.","trayDown","downSlip",path) end
		if not up then add("Read the foyer's receipt.","trayUp","upSlip",path) end
		if id=="trayBoard" then text=text.."\n\n"..rule(done).." Both crews have arrived." end
		if down and id~="trayDown" then add("Review the court's dispatch.","trayDown") end
		if up and id~="trayUp" then add("Review the foyer's receipt.","trayUp") end
		if id~="trayBoard" then add("Return to the board.","trayBoard") end
	else
		local count=0
		for _,move in ipairs(moves) do
			if step(b,move) then
				count=count+1
				add(moveName(b,move),"trayBoard","move",move)
			end
		end
		if count==0 then text=text.."\n\nBoth loads are blocked. Undo a move or reset the board."
		else text=text.."\n\n1 Foyer / 2 Stair / 3 Landing and bay / 4 Stair / 5 Court. Choose a free step below." end
		add("Later, suggest one move.","trayHint")
	end
	if #path>0 then add("Undo the last move.","trayBoard","undo") end
	add("Start again at 1 and 5.","trayBoard","reset")
	add("Check the rules.","trayRules")
	return text
end

local function measure(id,f,add)
	if id=="trayWidth" and not f.landing then
		if not f.trayLeft then add("Lay the gauge toward C, on the left.","trayLeft","trayLeft") end
		if not f.trayRight then add("Lay the gauge toward D, on the right.","trayRight","trayRight") end
		if f.trayLeft and f.trayRight then
			add("Use the flat threshold toward C.","trayFit","landing")
			add("Use the receiving side toward D.","trayTrestles")
			add("Set a load down on the stair.","trayStair")
		end
		local left=f.trayLeft and "C / A tray and both handles fit on level stone." or "C / Left opening unchecked."
		local right=f.trayRight and "D / Receiving trestles leave less than one tray clear." or "D / Right opening unchecked."
		return "B / Face down the steps. Put the end of Later's folding gauge on the outer stripe. The two notches include the carriers' hands.\n\n"..left.."\n"..right
	elseif id=="trayLeft" and f.trayLeft then
		add("Compare the openings.","trayWidth")
		return "The last notch stops short of the left jamb. The entire load clears the stripes. Both carriers can stand level."
	elseif id=="trayRight" and f.trayRight then
		add("Compare the openings.","trayWidth")
		return "The opening is wide enough. The trestles aren't moving. The second handle would stick out over the stripes."
	elseif id=="trayStair" or id=="trayTrestles" then
		add("Look at the measurements again.","trayWidth")
		return id=="trayStair" and "Later / The lower carrier would be supporting the upper carrier as well as the tray. We have no form for that." or
			"Later / A splendid place to receive trays. Regrettably it is already receiving them. Try the flat side opposite."
	elseif id=="trayFit" and f.landing then
		if f.dispatch then add("Open the dispatch board.","trayBoard") end
		return "Later / The threshold toward C gives us one passing bay beside the landing. I have put it at stop 3.\n\n"..T.next(f)
	end
end

function T.page(id,f,add,k)
	local function option(label,target,field,value)
		add(label,target,field and {job=T,field=field,value=value})
	end
	local text
	if id=="trays" then
		if f.delivered then
			text="After You / Dispatches issued\n"..rule(f.trayYield).."\n\nLater / I have given you precedence on the way out. Please make use of it before somebody offers it back."
			if localBoard(k) then add("Try the return run. No fee.","trayEncore") end
		else
			if not f.dispatch and atDesk(k) then option("I'll get the trays past each other.","trayAccepted","dispatch") end
			if k=="line" and not f.landing then
				if f.edging then add("Compare the tray width with both openings.","trayWidth")
				else add("Examine the edging and take a close view.","view","edging") end
			end
			if f.dispatch and f.landing and localBoard(k) then add("Open Later's dispatch board.","trayBoard") end
			text="Later / Down has priority on the ramp. Up has priority everywhere because it's loaded. Both drivers have been extremely polite. The only thing that has moved since breakfast is breakfast.\n\n"..T.next(f)
			if not f.dispatch then text=text.." The fee is 100 credits." end
		end
		add("Tallis, how important is an empty tray?","trayTallis")
		add("Explain the board.","trayRules")
		add("Directions from here.","route")
	elseif id=="trayTallis" then
		text="Tallis / Make way for the unencumbered carriers of the Ministry's reserve of empty space! I had a longer version. Later asked whether I could deliver it while walking."
	elseif id=="trayRules" then
		text="Down goes from 1 to 5. Up goes from 5 to 1. Move one crew one vacant stop forward. At 3 either crew can wait in the one bay. It can only return to 3, and only when 3 is clear. Let the other crew go right past before returning. No passing on stairs.\n\nThese are marks on Later's board. Undo or reset whenever you like."
		if f.dispatch and f.landing and localBoard(k) then
			if f.delivered then add("Open the practice board.","trayEncore")
			else add("Open the board.","trayBoard") end
		end
	elseif id=="trayAccepted" and f.dispatch then
		if f.landing then add("Use my measurement. Open the board.","trayBoard") end
		text="Later / Accepted. Empty padded trays down to the court. Occupied trays up to the foyer. I should like both receipts before lunch.\n\n"..T.next(f)
	elseif k=="line" and f.edging and (not f.landing or id=="trayFit") then
		text=measure(id,f,option)
	elseif localBoard(k) and f.dispatch and f.landing then
		if id=="trayRehearsed" and f.delivered then
			text="Later / Both practice crews have reported in. Your original dispatches are still on file. I regret that the same breakfast cannot be claimed twice."
			add("Rehearse another run. No fee.","trayEncore")
		elseif id=="trayEncore" and f.delivered then
			add("Open the practice board.","trayBoard")
			text="Later / We shall call the load with the longer title first. The Ministry's Occupied Trays for the Return of Registered Finds. And now, the empties.\n\nThis is a rehearsal. The signed dispatches stay on file."
		elseif id=="trayIssued" and f.delivered then
			text="Later / I have amended the instruction. The first carrier to reach the landing shall have the privilege of getting out of the way.\n\nYou have precedence on the way out."
			add("Rehearse another run. No fee.","trayEncore")
		else text=boardPage(id,f,option) end
	end
	if not text then return end
	if id~="trays" then add("After You / Dispatch case.","trays") end
	add("Expedition channel.","site")
	return text
end

function T.apply(p,k,id,f,action,save)
	local field=action.field
	if field=="dispatch" then
		if not atDesk(k) or id~="trays" or f.dispatch then return false end
		save("dispatch")
		return true
	elseif field=="trayLeft" or field=="trayRight" or field=="landing" then
		if k~="line" or id~="trayWidth" or not f.edging or f.landing or f[field] then return false end
		if field=="landing" and not (f.trayLeft and f.trayRight) then return false end
		save(field)
		return true
	end
	if not localBoard(k) or not f.dispatch or not f.landing then return false end
	local prefix=f.delivered and "replayTray" or "tray"
	local path=f[prefix.."Path"] or ""
	local b=board(path)
	local function setPath(nextPath)
		save(prefix.."Path",nextPath)
		if f[prefix.."Up"] then save(prefix.."Up","") end
		if f[prefix.."Down"] then save(prefix.."Down","") end
	end
	if field=="reset" then
		setPath("")
	elseif not b then return false
	elseif field=="undo" and #path>0 then
		setPath(path:sub(1,-2))
	elseif field=="move" and not arrived(b) and step(b,action.value) then
		setPath(path..action.value)
	elseif arrived(b) and action.value==path then
		if field=="downSlip" then save(prefix.."Down",path)
		elseif field=="upSlip" then save(prefix.."Up",path)
		elseif field=="issue" and f[prefix.."Down"]==path and f[prefix.."Up"]==path then
			if f.delivered then
				setPath("")
			else
				save("trayYield",b.yielded)
				save("delivered")
				if not f.paidTrays then
					save("paidTrays")
					CreatureObject(p):addBankCredits(100,true)
					CreatureObject(p):sendSystemMessage("After You - both dispatches issued. Ministry fee of 100 credits deposited.")
				end
			end
		else return false end
	else return false end
	return true
end

return T
