-- Field retainers supplement the local fees. Keep these arrays in award_catalog
-- order. Parallel chapters use their own receipts, independent of filing order.
local F={}
local fees={
	valley={0,0,500,0,0,0,1500},
	cargo={250},
	sky={250},
	roost={250},
	lesson={250},
	village={250,250,500,0,0,500},
	class={0,0,0,0,0,1000},
	cave={0,250,0,250,750},
	circuit={250},
	watchers={0,250,250,0,750},
	pin={250},
	house={0,0,0,0,500},
	ford={0,250,0,250,0,500},
	forgery={250},
	courtesy={0},
	receiving={250},
	disposal={0},
	expedition={500},
	bird={0,250,250,0,500},
	watch={0},
	sling={250},
	bell={0,250,250,0,500},
	pack={250},
	vigil={0},
	hord={300,200,200,0,350},
	ground={150},
	yield={0},
	sadow={200,200,150,200,150,300},
	empty={0},
	ragnos={150,150,150,200,150,300},
	trays={100},
}
-- Each main assignment earns 50,000 in chapter fees and 25,000 at close.
local rates={
	[5]={7500,10000,10000,10000,12500},
	[6]={5000,7500,7500,10000,10000,10000},
	[7]={5000,5000,7500,7500,7500,7500,10000}
}

function F.index(groups,Journal)
	local index={}
	for _,group in ipairs(groups) do
		for _,job in ipairs(group.jobs) do
			local localFees=fees[job.id]
			local n=#job.quests
			assert(#localFees==n)
			local total=job.main and 75000 or 10000
			for i,name in ipairs(job.quests) do
				total=total-localFees[i]
				local key=Journal.key("mora_"..name)
				assert(not index[key])
				index[key]={job=job,final=i==n,advance=i<n and rates[n][i]-localFees[i],name=name}
			end
			job.fieldTotal=total
		end
	end
	return index
end

-- Called by the story only after it has checked its own evidence. No money
-- is inferred from journal bits. CT can settle a whole filed job even when
-- individual notices were missed or the journal was unavailable.
function F.advance(p,row,get,put)
	if not row or row.final or get(p,"grant_"..row.job.id)~="" then return end
	local key="advance_"..row.name
	if get(p,key)~="" then return end
	put(p,key,row.advance)
	CreatureObject(p):addBankCredits(row.advance,true)
	CreatureObject(p):sendSystemMessage(row.job.label.." - Ministry chapter supplement of "..row.advance.." credits deposited.")
end

function F.close(p,job,get,put)
	local key="grant_"..job.id
	local previous=get(p,key)
	local legacy=job.main and 15000 or 3000
	if previous~="" and previous~=tostring(legacy) then return 0 end
	local due=job.fieldTotal-(tonumber(previous) or 0)
	local ratesForJob=rates[#job.quests]
	for i=1,#job.quests-1 do
		local paid=get(p,"advance_"..job.quests[i])
		if paid~="" then
			if paid~=tostring(ratesForJob[i]-fees[job.id][i]) then return 0 end
			due=due-tonumber(paid)
		end
	end
	if due<=0 then return 0 end
	put(p,key,job.fieldTotal)
	CreatureObject(p):addBankCredits(due,true)
	return due
end
return F
