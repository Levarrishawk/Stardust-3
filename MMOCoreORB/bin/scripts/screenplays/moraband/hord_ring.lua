-- Positions are numbered from the gate, increasing toward the drums.
-- Save only the lanes actually covered. Replaying that path also restores the long step.
local R={}
local calls={1,3,5,6}
local reverse={7,5,3,2}
function R.distance(x,y)
	local d=math.abs(x-y)
	return math.min(d,8-d)
end

function R.step(b,to)
	if not to or to<0 or to>7 or to~=math.floor(to) then return end
	local beat=#b.path+1
	local n=R.distance(b.at,to)
	if beat>4 or n>2 or (n==2 and b.spent) then return end
	if R.distance(to,b.calls[beat])>1 then return nil,"miss" end
	return {at=to,path=b.path..tostring(to),calls=b.calls,spent=b.spent or (n==2 and beat or nil)}
end

function R.replay(path,mirror)
	local b={at=0,path="",calls=mirror and reverse or calls}
	if #path>4 or path:find("[^0-7]") then return end
	for i=1,#path do
		b=R.step(b,tonumber(path:sub(i,i)))
		if not b then return end
	end
	return b
end

function R.board(f)
	if f.scored then
		if f.course~="standard" and f.course~="mirror" then return end
		return R.replay(f.practiceSteps or "",f.course=="mirror")
	end
	if f.point then return R.replay(f.storySteps or "",false) end
end

-- Look ahead from the player's actual position. A local block can still strand
-- the guard two beats later, in which case the coach offers a takeback.
function R.suggest(b)
	for _,delta in ipairs({1,-1,0,2,-2}) do
		local to=(b.at+delta)%8
		local nextBoard=R.step(b,to)
		if nextBoard and (#nextBoard.path==4 or R.suggest(nextBoard)) then return to end
	end
end

function R.bestKey(course,guided)
	return (course=="mirror" and "bestMirror" or "bestStandard")..(guided and "Guided" or "Solo")
end

function R.backs(f)
	return math.min(9999,math.max(0,math.floor(tonumber(f.practiceBacks) or 0)))
end

-- Called only for the current server-built row at the arena. Practice writes
-- never touch the winning story path, including when the calls are mirrored.
function R.apply(f,action,save)
	if not f.bothStudies then return false end
	if not f.oriented then
		if action~="orient" then return false end
		save("oriented","1")
	elseif not f.point then
		if action~="player" and action~="brek" then return false end
		save("point",action)
	elseif f.scored and (action=="standard" or action=="mirror") then
		save("course",action)
		save("practiceSteps","")
		save("practiceBacks","0")
		save("practiceHelp","")
	else
		local b=R.board(f)
		if not b then return false end
		if #b.path==4 then
			if f.scored or not f.held then return false end
			if action=="blade" and not f.touchCall then
				save("touchCall","1")
			elseif action=="sun" and f.touchCall then
				save("scored","1")
			else return false end
		elseif action=="guide" then
			if f.scored then save("practiceHelp","1") else save("storyHelp","1") end
		else
			local key=f.scored and "practiceSteps" or "storySteps"
			if action=="undo" then
				if #b.path==0 then return false end
				save(key,b.path:sub(1,-2))
			else
				local to=tonumber(action:match("^move([0-7])$"))
				local nextBoard,reason=R.step(b,to)
				if nextBoard then
					save(key,nextBoard.path)
					if #nextBoard.path==4 then
						if f.scored then
							local best=R.bestKey(f.course,f.practiceHelp)
							local count=R.backs(f)
							if not tonumber(f[best]) or count<tonumber(f[best]) then save(best,tostring(count)) end
						else
							save("held","1")
						end
					end
					return true
				elseif reason~="miss" then return false end
			end
			-- A missed rush rewinds the attempted beat automatically.
			if f.scored then save("practiceBacks",tostring(math.min(9999,R.backs(f)+1))) end
		end
	end
	return true
end
return R
