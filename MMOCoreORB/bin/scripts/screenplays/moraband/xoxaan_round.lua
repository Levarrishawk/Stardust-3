-- The counters belong to a single visitor. The only public objects are the field stations.
local G={}
local function tableAt(k) return k=="gallery" or k=="tracks" end
local function tray(k) return k=="aisle" or k=="wall" end
local function open(f) return f.relay and f.sequence end
local function other(d) return d=="03" and "05" or "03" end
local ends={["03"]="outer passage",["05"]="well"}
local function state(f)
	local d,s=(f.roundModel or ""):match("^(0[35]):(%a+)$")
	if s=="read" and f.observed then s="seat" end
	return d,s
end

-- A single replaceable cursor records the approach and the last beat, including a frozen error.
-- The server rebuilds the current page before accepting any move.
local moves={
	start={approach=true},approach={scan=true},scan={read=true},
	seat={watch=true},watch={missed=true,knock=true},missed={watch=true},
	knock={echo=true},echo={choice=true},choice={exposed=true,wait=true},
	exposed={choice=true},wait={out=true},out={done=true},done={seat=true}
}
function G.valid(k,f,flag,value)
	if flag=="orientation" then return k=="sanctum" end
	if not open(f) or not f.orientation then return false end
	if flag=="joined" then return tray(k) and f.count and f.paired and f.mould end
	if not tableAt(k) then return false end
	local d,s=state(f)
	if flag=="roundModel" then
		local dest,step=(value or ""):match("^(0[35]):(%a+)$")
		local row=moves[s or "start"]
		return row and row[step] and (not d or d==dest or s=="done")
	end
	if flag=="observed" then return s=="read" and value==d end
	if flag=="warning" then return f.observed and s=="done" and value==other(f.observed) end
	if flag=="count" then return f.warning end
	return false
end

function G.nextStep(f)
	if f.joined then return "The Attendant's Round is filed. Seln crossed out 'Loss of movement'. The joined inscription is in your gallery notes. The folding model in 09 is available for practice." end
	if not open(f) then return "The gallery links the basin and both wings. Seln needs the bed survey and the history of the fittings to run the model. Keep any earlier screen transfer." end
	if not f.orientation then return "The Attendant's Round  /  Enter the raised gallery in 09 from the basin, well or slab ring. Cross the central aisle to the sanctum in 10. Orient the screen by the figure and check the second line." end
	if not f.observed then return "Use the folding model in 09. Take the examiner's board. Follow one of the two walks and record what is visible above the screen." end
	if not f.warning then return "At the model in 09, take a place in the ward. Follow the approach on the board. Try the opposite walk as well. Ves can show you the return route." end
	if not f.count then return "At the gallery model, compare the public count with the movements in the ward. Explain what one entry on the board can establish." end
	return "Take the well passage from 09 through 05 into 04. At either row tray, bring the bed and mould impressions together and attach Kite's words."
end

function G.exit(k)
	if tableAt(k) then return "09  /  The two sloping ends lead to well 05 and slabs 08. In the middle, the door facing the basin leads to 02 and the exit in 01. Opposite it is the sanctum in 10." end
	if k=="sanctum" then return "10  /  Look out in the direction of the stone figure. The only passage leads to the middle of 09. Cross the gallery to the basin and leave through 01." end
end

function G.greeting(k)
	if k=="sanctum" then return "10  /  The stone figure looks over your head towards the gallery. An impression of a screen lies under a clear sheet. Two tall figures on it appear to be walking backwards." end
	if k=="gallery" then return "09  /  Eight folding beds the length of a finger. A little screen slides in a groove. On the examiner's side Seln has left a pencil and a board with a single box." end
	if k=="tracks" then return "09  /  Two long strips of paper, one along each edge of a case. The footprints on the second go the other way. A lever brings the folding model round to this side." end
end

local function join(f,add)
	if f.count and not f.joined then add("Set the two kite impressions on the tray.","rPages") end
end

function G.site(k,f,add)
	if k=="sanctum" then add("Lay the transparency over the screen.","rFilm") end
	if tableAt(k) then
		if open(f) and f.orientation then
			if f.warning and not f.count then add("Explain the public count.","rExplain") end
			add(f.roundModel and "Resume the folding model." or "Pick up the examiner's board.","rModel")
		end
		add("Examine the track rubbings.","rTracks")
		add("Look along the two rows.","rPlan")
	end
	if tray(k) then join(f,add) end
	if tableAt(k) or k=="sanctum" then add("Gallery notes and route.","rNotes") end
end

local function rubbing(k,id,f,add)
	if k~="sanctum" then return end
	if id=="rFilm" or id=="rIn" then
		add("Face into the sanctum.","rIn")
		add("Turn the sheet to face out with the statue.","rOut")
		if id=="rIn" then return "The figures are facing the stone wall. A stylus hovers over the blank back of the board. Ves taps the glass. 'I make the same mistake with moulds.'" end
		return "The figures have a stylus in one hand and a board in the other. The edge of the screen runs through both wrists. Which way are they facing?"
	end
	if id=="rOut" then
		add("Follow the scratch across the old line.","rScratch")
		return "The stylus meets the board. 'Enter by the outer couches. Wait before the screen. Mark the wings that rise. Go out by the well.' A lighter stroke runs through the heels of both figures."
	end
	if id=="rScratch" or id=="rOneEnd" then
		add("One watcher at the outer passage will do.","rOneEnd")
		add("Keep both walks. Each end needs a watcher.","rKept",not f.orientation and "orientation" or nil)
		if id=="rOneEnd" then return "Try the second line. Someone looking only towards 03 has the well behind them. The attendant is already at the screen before the light changes." end
		return "The stroke is an arrow pointing back the other way. Above it, a small addition. 'On alternate days begin at the well.' What changes for someone waiting inside?"
	end
	if id=="rKept" then
		add("Read the gallery notes.","rNotes")
		return "Both walks are on file. From the middle beds a pillar hides one doorway or the other. The figure looks straight out towards the model in 09."
	end
end

local function filed(p,play,key)
	local v=readScreenPlayData(p,play,key)
	return v and v~=""
end
local function notes(p,k,id,f,add)
	if id=="rNotes" then
		if f.orientation then
			add("Read the two instructions.","rTracks")
			add("Ask Omor about the patched drain.","rDrain")
			if filed(p,"MorabandAcademy","filed") then add("Omor, stand where the examiner stood.","rSchool") end
		end
		if f.observed then add("Review the examiner's board.","rBoard") end
		if f.count then add("Read Seln's correction.","rFinding") end
		if f.joined then add("Read the attached inscription.","rJoined") end
		if tray(k) then join(f,add) end
		return G.nextStep(f)
	end
	if id=="rTracks" then
		add("Check the ward plan.","rPlan")
		if not f.orientation then return "A broad footprint by the outer couches. Another beside the well. Seln has left the arrowheads loose. Find the impression under the tall figure in 10 and work out which way the walkers faced." end
		return "Screen copy  /  Outer passage 03 to well 05. The examiner waits and marks any raised wings. A scratched instruction reverses the route on alternate days. Only the end beds see the first change in light."
	end
	if id=="rDrain" and f.orientation then
		if readScreenPlayData(p,"MorabandMinistry","east")~="1" then return "Omor  /  They used a piece of the old room to mend the new drain. It makes a poor calendar. We can put the repair after the ward. That's as far as I'd go." end
		local who=readScreenPlayData(p,"MorabandMinistry","ending")=="seal" and "The worker in your sealed index" or "Vey"
		return "Private call  /  Omor traces the patch over the ward fitting. '"..who.." died on shift 17 of a later repair. Keep that split cup with the repair crew. It tells us nothing about Kite.'"
	end
	if id=="rSchool" and f.orientation and filed(p,"MorabandAcademy","filed") then
		return "Academy  /  One position looks down the desks.\nWard  /  Two end beds, each facing one door.\n\nOmor  /  At the school I wanted the one place you could see everybody. Here I'd start with what you could never see."
	end
	if id=="rBoard" and f.observed then
		return "From the "..ends[f.observed].." to the "..ends[other(f.observed)]..". Eight birds in view. Raised wings recorded by the attendant - zero."..
			(f.warning and " The signal also worked on the reverse walk." or "")
	end
	if id=="rFinding" and f.count then return "Seln has struck through 'Loss of movement'. A working hand could keep the wings down until the attendant left. The count gives no measure of the other seven." end
end

local function board(s,d,id,f,move,add)
	if not s then
		move("Enter from the outer couches.","m_03","approach","03")
		move("Take the amended walk from the well.","m_05","approach","05")
		return "Examiner  /  You pick up the board. Eight brass birds at rest. The pencil is tied to the frame. Choose the door you will come through."
	end
	if s=="approach" then
		move("Walk to the screen.","m_screen","scan")
		return "Examiner  /  You come in by the "..ends[d]..". A strip of light goes dark at your feet. From behind the cloth comes a faint scrape."
	end
	if s=="scan" then
		move("Wait the full interval. Look again.","m_read","read")
		return "Examiner  /  Four birds in the near row. Four behind. Every wingtip is below the line on the screen. You can see nothing of the hands."
	end
	if s=="read" then
		add("Zero wings.","m_zero","observed",d)
		add("Two wings. I heard something move.","m_two")
		add("Eight. One for each bed.","m_eight")
		if id=="m_two" then return "Ves  /  I heard the scrape too. The box on your board asks for wings seen above the cloth. How many crossed the line?" end
		if id=="m_eight" then return "Seln  /  Eight is the number of beds. The clerk wants the number of wings you saw rise." end
		return "Examiner  /  Nothing breaks the line. A box on the board reads 'Wings seen raised'. Make your entry before leaving by the "..ends[other(d)].."."
	end
end

local function frozen(s,id,move,add)
	local missed=s=="missed"
	add("The person behind the mirror.","m_holder")
	add("The examiner at the screen.","m_witness")
	move("Ves, rewind one step.","m_rewind",missed and "watch" or "choice")
	if id=="m_holder" then return "Ves  /  Kite could see the wings before the round even started. Whose mark takes the counter into the bay?" end
	if id=="m_witness" then return "Seln  /  The witness makes the entry. Hold for the next series. This is a counter on our board. We can put it back." end
	local why=missed and "The watcher faces the empty door. The nearer bird is still moving when the examiner arrives." or
		"Kite squeezes the perch as the examiner leans over the screen. Both wings break the line."
	return "Model paused  /  "..why.." A wooden counter slides into a trial bay. Who saw the wings rise?"
end

local function ward(s,d,id,move,add)
	local near,far=ends[d],ends[other(d)]
	if s=="missed" or s=="exposed" then return frozen(s,id,move,add) end
	if s=="seat" then
		move("Raise the wings in the mirror.","m_raise","watch")
		return "Ward  /  Now lie where Kite could see the glass. Outside, the attendant will start from the "..near..". The weight is set. Try the perch before the visit."
	end
	if s=="watch" then
		move("Post the first watcher at the outer passage.","m_outer",d=="03" and "knock" or "missed")
		move("Post the first watcher at the well.","m_well",d=="05" and "knock" or "missed")
		return "Ward  /  Click. Two wings rise. The visitor will come from the "..near..". The screen hides both doors from Kite. Which end bed gets the first glimpse?"
	end
	if s=="knock" then
		move("Pass two knocks to the other row.","m_pair","echo")
		add("Send the scrape immediately.","m_early")
		if id=="m_early" then return "Ves  /  You've answered your own warning. The watcher by the "..far.." hasn't heard it yet. Try again from the first pair." end
		return "Ward  /  The watcher by the "..near.." sees the light break. Knock. Knock. The second row is still practising. Pass the signal across."
	end
	if s=="echo" then
		move("Draw a ring back along the lip.","m_scrape","choice")
		add("Pass another pair.","m_extra")
		if id=="m_extra" then return "Ves  /  You've run out of beds. Look for the long line under the last one. How will the first watcher know the pair got through?" end
		return "Ward  /  The second pair reaches the "..far..". Every bed has heard. What should the last hand send back?"
	end
	if s=="choice" then
		move("Keep practising while the examiner watches.","m_press","exposed")
		move("Let the perch open. Keep the wings down.","m_release","wait")
		return "Ward  /  One long scrape returns past Kite's hand. The examiner stops on the far side of the cloth. What will the witness see?"
	end
	if s=="wait" then
		move("Wait for the examiner to leave.","m_wait","out")
		return "Ward  /  The bird folds. Pencil on board. The shadow still falls across the mirror."
	end
	if s=="out" then
		move("Close the perch again.","m_again","done")
		move("Let Kite show the next bed.","m_teach","done")
		return "Ward  /  Footsteps fade by the "..far..". Light fills the mirror. The entry on the board has gone out of the room with the examiner."
	end
end

local function model(k,id,f,add)
	local d,s=state(f)
	local live=tableAt(k) and open(f) and f.orientation
	if id=="rPlan" then
		if live then add("Back to the model.","rModel") end
		local way=d and "Approach from the "..ends[d].."." or "The middle beds cannot see both doors."
		return "03  /  Outer passage\nFirst row        1     2     3     4\nSecond row    5     6     7     8\n05  /  Well\n\nBeds 1 and 5 face 03. Beds 4 and 8 face 05. "..way
	end
	if not live or (id~="rModel" and id:sub(1,2)~="m_") then return end
	local function move(label,page,step,direction)
		add(label,page,"roundModel",(direction or d)..":"..step)
	end
	local text=board(s,d,id,f,move,add) or ward(s,d,id,move,add)
	if s=="done" then
		local line=id=="m_teach" and "Kite tilts the mirror so the next person can see. Two wings rise." or "Click. Both wings rise in the mirror."
		if not f.warning then
			if d==f.observed then
				move("Switch ends. Try the opposite walk.","m_flip","seat",other(d))
				add("Ves, show the opposite walk.","m_ves","warning",other(d))
				text=line.." The examiner's zero still stands. The scratched amendment sends the next visitor in by the "..ends[other(d)]..". Test that route too."
			else
				add("Save the layout for both approaches.","m_save","warning",d)
				text=line.." Another zero. The first watcher changed ends when the approach changed. Keep the two layouts together."
			end
		else
			if not f.count then add("What can we establish from the count?","rExplain") end
			move("Practise from the outer passage.","m_from03","seat","03")
			move("Practise from the well.","m_from05","seat","05")
			text=id=="m_ves" and "Ves brings the visitor in by the "..ends[f.warning]..". The watcher there sends two knocks. The far bed scrapes back. Kite lets go. Zero again. After the visitor leaves, two wings rise." or
				line.." Both approaches are on file. The folded birds and the working perch belong to the same round."
		end
	end
	if text then add("Show the beds and approach.","rPlan") end
	return text
end

local function finding(k,id,f,add)
	if not open(f) or not f.warning then return end
	if tableAt(k) and not f.count then
		if id=="rExplain" or id=="rNone" or id=="rAll" or id=="rProof" then
			add("Nobody could close a hand.","rNone")
			add("All eight had recovered.","rAll")
			add("A working hand could stay hidden. The total is unknown.","rCount","count")
			add("Lay the three pieces of evidence together.","rProof")
			if id=="rNone" then return "Ves sets the brass bird beside the zero. 'It worked when you came in. It worked when you left. Which part of that went in the box?'" end
			if id=="rAll" then return "Seln moves eight counters into the light. 'One mark on a mould. One on a bed. Can you give me a separate account for each of these?'" end
			if id=="rProof" then return "The warning travels ahead of a visitor. The arch holds a witnessed success for another series. Kite asks someone to wait, then boasts of moving both wings. The other seven left us no such account." end
			return "The examiner entered zero. Behind the cloth a hand had moved the wings and would do it again. What can you establish from the count?"
		end
	end
	if id=="rCount" and f.count then
		add("Check the route back to the beds.","rNotes")
		return "Seln draws a line through 'Loss of movement'. 'They had a reason to keep it off the board.' Take the joined layout and the two rubbings through 05 to either row tray in 04."
	end
	if not f.count then return end
	if id=="rJoined" and f.joined then
		return "The two sheets lie together under the lamp.\n\n'Wait till he's gone. I can do both wings now.'\n\nYou  /  How many could close their hands?\nSeln  /  One that I know of. I was about to say eight."
	end
	if not tray(k) or f.joined then return end
	if id=="rPages" or id=="rAlign" or id=="rSwap" then
		if not f.paired then
			add("Turn the mould copy over. Match the loop and nick.","rAlign","paired")
		else
			add("Mould first, then the underside of the bed.","rSwap")
			add("Attach the warning first, then the boast.","rJoined","joined")
		end
		if id=="rSwap" then return "The scrape ran back after the pair. The request to wait comes before the sound of the bird. Which line tells the other person when to look?" end
		return "Bed  /  'Wait till he's gone.'\nMould  /  'I can do both wings now.'\n\n"..(f.paired and "The nick and the doubled loop match. Put the two parts of Kite's message together." or "The two kites lean away from each other. One is a reverse impression.")
	end
end

function G.page(p,k,id,f,add)
	return rubbing(k,id,f,add) or notes(p,k,id,f,add) or model(k,id,f,add) or finding(k,id,f,add)
end

return G
