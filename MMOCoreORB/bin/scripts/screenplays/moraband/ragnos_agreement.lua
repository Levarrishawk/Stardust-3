-- The two sittings have separate ledgers. The filed ledger is immutable.
-- A witness signs a particular wording and revision, never a quest flag.
local A={}
A.houses={horn="Horn",lamp="Lamp"}
A.rival={horn="lamp",lamp="horn"}
A.options={
	crew={{"riders","Six outriders now"},{"levy","Draft six from the next village"},{"depot","Wait for the next depot escort"}},
	second={{"escort","Recall the six grain escorts"},{"north","Hire six northern keepers"},{"bare","Leave six places empty"}},
	purse={{"store","Guard the train in the depot"},{"hire","Pay the hires and the three-day watch"},{"twice","Charge both to the reserve"},{"free","Send the wagons unguarded"}},
	change={{"pair","Relieve in pairs, longest walks first"},{"early","Send the keepers ahead of relief"},{"near","Send the nearest six first"},{"endless","Keep six until the king answers"}},
	heading={{"joint","Without prejudice to either command"},{"plain","We agree only about these twelve"},{"horn","By the Horn's field command"},{"lamp","By the Lamp's hereditary grant"}}
}

function A.label(field,value)
	for _,v in ipairs(A.options[field]) do
		if value==v[1] then return v[2] end
	end
end

-- Trace Cup before applying the same paired change to the five other posts.
-- Return the first defect so correcting it never replaces a good first shift.
function A.problem(s)
	if s.crew=="levy" then return "crew","Lamp / You'd be writing six new names on the same petition. Use the trained outriders." end
	if s.crew~="riders" then return "crew","Otta / Cup needs a hand today. The next depot escort is still on the road. Put one outrider on each hill." end
	if s.second~="north" and s.second~="escort" then return "second","Otta / One rider at Cup. Who tends the other light? Recall the escort or arrange a paid watch until the northern hands arrive." end
	if s.purse=="twice" then return "purse","The cashier slides the second coin back. It's the very coin you gave her a moment ago. Either charge empties the purse." end
	if s.purse=="free" then return "purse","Horn / Your wagons are on the road without a guard. Keep the escort with them or pay to hold the grain." end
	if s.second=="escort" and s.purse~="store" then return "purse","Horn / Both riders are on the hill. Nobody has the train. Pay for three days of guarded storage." end
	if s.second=="north" and s.purse~="hire" then return "purse","Lamp / The escort can take the train. Pay the northern hires and the six who cover their places for three days." end
	if s.change=="endless" then return "change","Otta / Until the king answers? Here are the original twelve names again. Give every hand a fixed end." end
	if s.change=="near" then return "change","Kova / Udo has twelve hours to walk. He's been awake all night. Give the longest walks the first start." end
	if s.change~="pair" then return "change","Otta / Cup goes dark between departure and arrival. Put each replacement beside the keeper before letting them go." end
	if s.heading=="lamp" then return "heading","Horn / Sign that and I've admitted my field appointment is over. Leave both claims open." end
	if s.heading=="horn" then return "heading","Lamp / You ask me to sign away my mother's grant. Name only the twelve or reserve both commands." end
	if s.heading~="plain" and s.heading~="joint" then return "heading","Tallis / Protect both titles. The release can settle just these twelve names." end
	if s.second=="north" and not s.consent then return "consent","Kova / They can speak for themselves. Ask the six for a separate paid watch ending at the third dawn." end
end

local parts={"crew","second","purse","change","heading"}
local after={"back","markHorn","markLamp","read","stroke","delivery","filed"}

function A.load(f,practice)
	local prefix=practice and "practice_" or "court_"
	local function get(field) return f[prefix..field] end
	local s={practice=practice,prefix=prefix,version=tonumber(get("version")) or 0}
	local first=get("first")
	if A.houses[first] then
		s.first=first
		s.one=A.houses[first]
		s.two=A.houses[A.rival[first]]
	end
	s.heard=s.first and get("invite")==first
	s.horn=s.heard and get("horn")=="1"
	s.lamp=s.heard and get("lamp")=="1"
	s.terms=s.horn and s.lamp
	local token={tostring(s.version),first or "-",get("invite") or "-"}
	for _,field in ipairs(parts) do
		s[field]=get(field)
		token[#token+1]=s[field] or "-"
	end
	s.draft=table.concat(token,"/")
	s.consent=s.terms and s.second=="north" and get("consent")==s.draft
	s.issue,s.why=A.problem(s)
	s.copy=s.draft..(s.consent and "/six" or "/none")
	s.plan=s.second=="escort" and "hold" or "send"
	s.coverage=s.terms and not s.issue and get("back")==s.copy
	s.markHorn=s.coverage and get("markHorn")==s.copy
	s.markLamp=s.coverage and get("markLamp")==s.copy
	s.witnessed=s.markHorn and s.markLamp
	s.read=s.witnessed and get("read")==s.copy
	s.late=s.first and get("stroke")=="late"
	s.closed=s.read and get("stroke")==s.copy
	local delivery=get("delivery")
	if s.closed and (delivery=="aloud" or delivery=="folded") then
		s.delivery=delivery
		s.leaf=s.copy.."/"..delivery
		s.filed=get("filed")==s.leaf
	end
	return s
end

function A.attach(f)
	local s=A.load(f,false)
	f.sitting=s
	-- Explicit false prevents the evidence reader from falling through to
	-- an obsolete or unrelated saved bit of the same name.
	f.heard=s.heard or false
	f.terms=s.terms or false
	f.coverage=s.coverage or false
	f.witnessed=s.witnessed or false
	f.relieved=s.filed and s.plan or false
end

-- Only called for a row freshly rebuilt at the stand by the SUI callback.
-- The revision travels with the actual terms even when an edit is reversed.
function A.apply(s,field,value,save)
	local function put(k,v) save(s.prefix..k,v or "") end
	local function revise()
		put("version",tostring(s.version+1))
		put("consent")
		for _,k in ipairs(after) do put(k) end
	end
	if field=="restart" then
		if s.filed and not s.practice then return false end
		revise()
		for _,k in ipairs({"first","invite","horn","lamp"}) do put(k) end
		for _,k in ipairs(parts) do put(k) end
	elseif s.filed then return false
	elseif field=="first" then
		if s.first or not A.houses[value] then return false end
		revise()
		put("first",value)
	elseif not s.first then return false
	elseif field=="rewind" then
		if not s.late and not s.closed and not s.read then return false end
		put("read") put("stroke") put("delivery")
	elseif s.late then return false
	elseif field=="stroke" then
		if s.closed then return false end
		put("stroke",s.read and s.copy or "late")
	elseif field=="invite" then
		if s.heard then return false end
		put("invite",s.first)
	elseif not s.heard then return false
	elseif field=="horn" or field=="lamp" then
		if s[field] then return false end
		put(field,"1")
	elseif not s.terms then return false
	elseif A.options[field] then
		if not A.label(field,value) or value==s[field] then return false end
		revise()
		put(field,value)
	elseif field=="consent" then
		if s.issue=="consent" and value=="accept" then put(field,s.draft)
		elseif s.consent and value=="withdraw" then revise()
		else return false end
	elseif s.issue then return false
	elseif field=="back" then
		if s.coverage then return false end
		put(field,s.copy)
	elseif not s.coverage then return false
	elseif field=="markHorn" or field=="markLamp" then
		if s[field] then return false end
		put(field,s.copy)
	elseif not s.witnessed then return false
	elseif field=="read" then
		if s.read or s.closed then return false end
		put(field,s.copy)
	elseif not s.closed then return false
	elseif field=="delivery" then
		if value~="aloud" and value~="folded" then return false end
		put(field,value)
	elseif field=="filed" then
		if not s.delivery or value~=s.leaf then return false end
		put(field,s.leaf)
	else return false end
	return true
end

return A
