local T=require("screenplays.moraband.pall_tongue")
local M=require("screenplays.moraband.pall_swords")
local N=require("screenplays.moraband.pall_first")
local H=require("screenplays.moraband.pall_home")
local Q=require("screenplays.moraband.pall_things")
local D={}

function D.read(f)
	T.read(f)
	M.read(f)
	N.read(f)
	H.read(f)
	Q.read(f)
end

function D.studyFor(key,f)
	if not f.street then return end
	if T.plates[key] then return T end
	if M.plates[key] then return M end
	if f.bothStudies and N.plates[key] then return N end
	if f.title and H.plates[key] then return H end
end

function D.status(f)
	if f.display then return Q.status(f) end
	if f.title then return H.status(f) end
	if f.bothStudies then return N.status(f) end
	if f.translation then return "Ilin has your translation. Resume Pat's claim using F, G and H." end
	if f.reuse then return "Pat has the claim. Resume Ilin's translation using D and E." end
	return "Street filed. Ilin needs D and E. Pat needs F, G and H. Either study can go first."
end

function D.menu(f,add)
	local function folder(job,done)
		add((done and "Review - " or "Resume - ")..job.title,job.key)
	end
	if f.display then folder(Q,f.handover) end
	if f.title then folder(H,f.display) end
	if f.bothStudies then folder(N,f.title) end
	local metalFirst=f.lead=="metal"
	if f.translation and not f.reuse then metalFirst=true end
	if f.reuse and not f.translation then metalFirst=false end
	if metalFirst then
		folder(M,f.reuse)
		folder(T,f.translation)
	else
		folder(T,f.translation)
		folder(M,f.reuse)
	end
end

function D.page(id,f,add,images,archive)
	if not f.street then return end
	local function photos(keys)
		for k in keys:gmatch(".") do
			local source=f["photo"..k]
			local label=source=="field" and "field image" or source=="survey" and "survey copy" or "open survey"
			add(k.." - "..images[k][1].."  /  "..label,(source and "detail" or "wide")..k)
		end
	end
	local key=id:match("^wide([D-J])$") or id:match("^crop([D-J])$") or id:match("^detail([D-J])$")
	if key then
		local job=D.studyFor(key,f)
		if not job then return end
		local shot=job.plates[key]
		local saved=f["photo"..key]
		local label=key.."  /  "..images[key][1]
		local text
		if id=="wide"..key and not saved then
			add(shot[2],"crop"..key)
			add(shot[1],"detail"..key,"photo",key)
			text=archive..label.."\n\n"..images[key][2]
		elseif id=="crop"..key and not saved then
			add("Reframe the survey.","wide"..key)
			text=shot[3]
		elseif id=="detail"..key and saved then
			text=(saved=="field" and "Your field image. " or archive)..label.."\n\n"..shot[4]
		else return end
		add("Back to "..job.title..".",job.key)
		return text
	end
	local text=T.page(id,f,add,photos) or M.page(id,f,add,photos) or N.page(id,f,add,photos) or H.page(id,f,add,photos)
		or Q.page(id,f,add)
	if f.bothStudies and not f.title and (id=="tFiled" or id=="sFiled") then
		add("Ilin has a catalogue proof. The First of His Name.","first")
	elseif f.title and (id=="nOffcut" or id=="nFiled") then
		add("Open the folding model. A Long Way from Home.","home")
	end
	return text
end

function D.apply(id,f,action,value,save)
	if not f.street then return false end
	return T.apply(id,f,action,value,save) or M.apply(id,f,action,value,save) or N.apply(id,f,action,value,save) or H.apply(id,f,action,value,save)
		or Q.apply(id,f,action,value,save)
end

return D
