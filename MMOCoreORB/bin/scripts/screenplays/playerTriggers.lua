local KashyyykQuestJournal = require("screenplays.kashyyyk.quest.kashyyyk_quest_journal")

PlayerTriggers = { }

function PlayerTriggers:playerLoggedIn(pPlayer)
	if (pPlayer == nil) then
		return
	end
	SenatePodControl:playerLoggedIn(pPlayer)
	SenatePlinthTerminal:playerLoggedIn(pPlayer)
	ImperialSenateGrounds:playerLoggedIn(pPlayer)
	if coruscant_racetrack_screenplay then coruscant_racetrack_screenplay:endSession(pPlayer) end
	if bilbousa_circuit_screenplay then bilbousa_circuit_screenplay:endSession(pPlayer) end
	ServerEventAutomation:playerLoggedIn(pPlayer)
	BestineElection:playerLoggedIn(pPlayer)
	MissionJournal:onPlayerLoggedIn(pPlayer)
	if AlderaStories then AlderaStories:playerLoggedIn(pPlayer) end
	if BilbousaTinFinch then BilbousaTinFinch:playerLoggedIn(pPlayer) end
	if BilbousaThirdBell then BilbousaThirdBell:playerLoggedIn(pPlayer) end
	if BilbousaMatterOfInterest then BilbousaMatterOfInterest:playerLoggedIn(pPlayer) end
	if BilbousaNothingToDeclare then BilbousaNothingToDeclare:playerLoggedIn(pPlayer) end
	if BilbousaBlackList then BilbousaBlackList:playerLoggedIn(pPlayer) end
	if BilbousaCurtain then BilbousaCurtain:playerLoggedIn(pPlayer) end
	if BilbousaHouseAlwaysWins then BilbousaHouseAlwaysWins:playerLoggedIn(pPlayer) end
	KashyyykQuestJournal.playerLoggedIn(pPlayer)
	if (MyyydrilCaverns ~= nil) then
		MyyydrilCaverns:playerLoggedIn(pPlayer)
	end
	if (CoruscantDescent ~= nil) then
		CoruscantDescent:playerLoggedIn(pPlayer)
	end
	if (IsbMissingHour ~= nil) then
		IsbMissingHour:playerLoggedIn(pPlayer)
	end
	if RebelPassenger then RebelPassenger:playerLoggedIn(pPlayer) end
	if (RebelAppraisal ~= nil) then
		RebelAppraisal:playerLoggedIn(pPlayer)
	end
	for _, name in ipairs({"trandoBoshazZssik02ScreenPlay", "trandoSsiksikScreenPlay", "slaverGursanEntryQuestScreenPlay"}) do
		if (_G[name] ~= nil) then _G[name]:playerLoggedIn(pPlayer) end
	end
	ElysiumGuardian:playerLoggedIn(pPlayer)
end

function PlayerTriggers:playerLoggedOut(pPlayer)
	if (pPlayer == nil) then
		return
	end
	if RebelPassenger then RebelPassenger:playerLoggedOut(pPlayer) end
	if coruscant_racetrack_screenplay then coruscant_racetrack_screenplay:endSession(pPlayer) end
	if bilbousa_circuit_screenplay then bilbousa_circuit_screenplay:endSession(pPlayer) end
	ServerEventAutomation:playerLoggedOut(pPlayer)
end
