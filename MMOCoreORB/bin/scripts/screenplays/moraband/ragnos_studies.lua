-- Both commissions use the original set of photographs. Only an examination
-- at the corresponding case can create a photograph (see ragnos_rise).
local F=require("screenplays.moraband.ragnos_family")
local S=require("screenplays.moraband.ragnos_seal")
local P=require("screenplays.moraband.ragnos_pleasure")
local L=require("screenplays.moraband.ragnos_leave")
local U=require("screenplays.moraband.ragnos_relief")
local T=require("screenplays.moraband.ragnos_trays")
local D={}
local jobs={family=F,seal=S}
local localJob={portraits=F,gilt=F,section=S,plain=S,lid=S}

function D.trail(f,key)
	if not f.custody then return end
	if f.interval and not f.relieved and (not key or key==U.key) then return U end
	if f.inheritance and not f.interval and (not key or key==L.key) then return L end
	if f.bothStudies and not f.inheritance and (not key or key==P.key) then return P end
	local job=jobs[key or f.tracked]
	if job and not f[job.last] then return job end
	if key then return end
	if not f.succession then return F end
	if not f.limit then return S end
end

-- Keep an active court investigation selected. The same entrance serves
-- freight by itself, both before All Rise and after the last hearing.
function D.guidance(f)
	local job=D.trail(f)
	if job or (f.caller and not f.custody) then return job end
	if T.active(f) then return T end
end

function D.status(f)
	local job=D.trail(f)
	if job then return job.title.." / "..job.next(f) end
	if f.interval and f.relieved then return "Both leaves are filed. Review Until Relieved here or rehearse without a fee at the stand at E." end
	return "Both reports are filed. Bex has left the lid in place. Later has your signed copies and the two orders of precedence."
end

function D.options(f,add)
	if not f.custody then return end
	local active=D.trail(f)
	local available=f.bothStudies and {P,F,S} or {F,S}
	if f.inheritance then table.insert(available,1,L) end
	if f.interval then table.insert(available,1,U) end
	for _,job in ipairs(available) do
		local suffix=f[job.last] and " - filed report" or active==job and " - following" or ""
		add(job.title..suffix,job.key)
	end
end

function D.localOption(k,f,add)
	if k=="rings" and f.bothStudies and f.formulaView then add("Read the palm - "..P.title..".",P.key) end
	if f.inheritance and L.copies[k] then add("Read the admission list - Leave to Speak.","leave") end
	local job=localJob[k]
	if f.custody and job then add("Use this copy - "..job.title..".",job.key) end
end

-- Each board has three distinct pieces. Keep an unsuccessful trial so
-- the visitor can inspect it, undo a placement or ask for a single hint.
local function order(f,add,board)
	local seq=f[board.field] or ""
	local chosen={}
	local good=0
	for i=1,#seq do
		local digit=seq:sub(i,i)
		chosen[i]=board.pieces[tonumber(digit)]
		if good==i-1 and digit==board.answer:sub(i,i) then good=i end
	end
	local text=board.prompt.."\n\n"..(#seq==0 and "No pieces placed." or table.concat(chosen," / "))
	local function move(label,nextSeq)
		add(label,board.page,board.field,nextSeq)
	end
	if seq==board.answer then
		text=text.."\n"..board.correct
		add(board.accept,board.after,board.result)
	else
		if #seq==3 then
			text=text.."\n"..board.errors[good+1]
		else
			if board.positions then text=text.."\n"..board.positions[#seq+1] end
			for i,piece in ipairs(board.pieces) do
				if not seq:find(tostring(i),1,true) then move(piece,seq..i) end
			end
		end
		local nextDigit=board.answer:sub(good+1,good+1)
		move("Tallis - keep the good part and place one piece.",board.answer:sub(1,good)..nextDigit)
	end
	if #seq>0 then
		move("Take back the last piece.",seq:sub(1,-2))
		move("Clear this board.", "")
	end
	return text
end

function D.page(id,f,add,k)
	if id=="trays" or id:sub(1,4)=="tray" then return T.page(id,f,add,k) end
	if not f.custody then return end
	if f.interval and (id==U.key or id:sub(1,3)=="aid") then return U.page(id,f,add,k) end
	local job
	if id:sub(1,3)=="fam" then job=F
	elseif id:sub(1,4)=="seal" then job=S
	elseif f.bothStudies and (id==P.key or id:sub(1,4)=="king") then job=P
	elseif f.inheritance and (id==L.key or id:sub(1,6)=="appeal") then job=L
	else return end
	-- Changes are built here on the server again when the reply arrives.
	local function option(label,dest,field,value)
		add(label,dest,field and {job=job,field=field,value=value or "1"})
	end
	local text=job.read and job.read(id,f,add)
	if text then
		add("Back to "..job.title..".",job.key)
	elseif f[job.last] then
		if id~=job.key and id~=job.filed then return end
		text=job.report(f,add)
		local nextJob=D.trail(f)
		if nextJob then add("Continue "..nextJob.title..".",nextJob.key) end
	else
		if job==L and id==L.key then L.offer(k,f,add) end
		text=job.page(id,f,option,order,k)
		if not text then return end
		if id==job.key then
			if D.trail(f)~=job then option("Follow this investigation.",job.key,"tracked",job.key) end
			add("Directions from here.","route")
		else add("Back to "..job.title..".",job.key) end
	end
	add("Expedition channel.","site")
	return text
end

function D.apply(p,id,f,action,save,k)
	local job,field,value=action.job,action.field,action.value
	if job==T then return T.apply(p,k,id,f,action,save) end
	if not f.custody then return false end
	if job==U then
		if not U.apply(f,action,k,save) then return false end
		if f.relieved or field~="filed" then return true end
	else
		if f[job.last] then return false end
		if field=="tracked" then
			if value~=job.key or id~=job.key then return false end
		elseif not job.valid(id,f,field,value,k) then return false end
		save(field,value)
		if field~=job.last then return true end
	end
	if not f[job.paid] then
		save(job.paid)
		local amount=job.pay or 150
		CreatureObject(p):addBankCredits(amount,true)
		CreatureObject(p):sendSystemMessage(job.title.." - Bex filed your report. Ministry fee of "..amount.." credits deposited.")
	end
	return true
end

return D
