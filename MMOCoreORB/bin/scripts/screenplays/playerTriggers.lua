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
	if ChandrilaOutsideBoat then ChandrilaOutsideBoat:playerLoggedIn(pPlayer) end
	if ChandrilaSecondLift then ChandrilaSecondLift:playerLoggedIn(pPlayer) end
	if ChandrilaKettle then ChandrilaKettle:playerLoggedIn(pPlayer) end
	if ChandrilaFloor then ChandrilaFloor:playerLoggedIn(pPlayer) end
	if ChandrilaBerth then ChandrilaBerth:playerLoggedIn(pPlayer) end
	if ChandrilaClaims then ChandrilaClaims:playerLoggedIn(pPlayer) end
	if ChandrilaDesk then ChandrilaDesk:playerLoggedIn(pPlayer) end
	if ChandrilaTrial then ChandrilaTrial:playerLoggedIn(pPlayer) end
	if BilbousaTinFinch then BilbousaTinFinch:playerLoggedIn(pPlayer) end
	if BilbousaThirdBell then BilbousaThirdBell:playerLoggedIn(pPlayer) end
	if BilbousaMatterOfInterest then BilbousaMatterOfInterest:playerLoggedIn(pPlayer) end
	if BilbousaNothingToDeclare then BilbousaNothingToDeclare:playerLoggedIn(pPlayer) end
	if BilbousaBlackList then BilbousaBlackList:playerLoggedIn(pPlayer) end
	if BilbousaCurtain then BilbousaCurtain:playerLoggedIn(pPlayer) end
	if BilbousaHouseAlwaysWins then BilbousaHouseAlwaysWins:playerLoggedIn(pPlayer) end
	if BilbousaCityStories then BilbousaCityStories:playerLoggedIn(pPlayer) end
	if BilbousaPriceOfSpice then BilbousaPriceOfSpice:playerLoggedIn(pPlayer) end
	if BilbousaWanted then BilbousaWanted:playerLoggedIn(pPlayer) end
	if BilbousaSmugglersNetwork then BilbousaSmugglersNetwork:playerLoggedIn(pPlayer) end
	if BilbousaGuildContracts then BilbousaGuildContracts:playerLoggedIn(pPlayer) end
	if BilbousaThirdBellRefuge then BilbousaThirdBellRefuge:playerLoggedIn(pPlayer) end
	if BilbousaStillwaterTrades then BilbousaStillwaterTrades:playerLoggedIn(pPlayer) end
	if BilbousaBanquet then BilbousaBanquet:playerLoggedIn(pPlayer) end
	if BilbousaMenagerie then BilbousaMenagerie:playerLoggedIn(pPlayer) end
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
	if MorabandMinistry then MorabandMinistry:playerLoggedIn(pPlayer) end
	if MorabandDreshdae then MorabandDreshdae:playerLoggedIn(pPlayer) end
	if MorabandAcademy then MorabandAcademy:playerLoggedIn(pPlayer) end
	if MorabandCave then MorabandCave:playerLoggedIn(pPlayer) end
	if MorabandWatchers then MorabandWatchers:playerLoggedIn(pPlayer) end
	if MorabandHouse then MorabandHouse:playerLoggedIn(pPlayer) end
	if MorabandRepository then MorabandRepository:playerLoggedIn(pPlayer) end
	if MorabandXoXaan then MorabandXoXaan:playerLoggedIn(pPlayer) end
	if MorabandReliquary then MorabandReliquary:playerLoggedIn(pPlayer) end
	if MorabandHord then MorabandHord:playerLoggedIn(pPlayer) end
	if MorabandSadow then MorabandSadow:playerLoggedIn(pPlayer) end
	if MorabandRagnos then MorabandRagnos:playerLoggedIn(pPlayer) end
	if MorabandPall then MorabandPall:playerLoggedIn(pPlayer) end
	if MorabandBane then MorabandBane:playerLoggedIn(pPlayer) end
	if MorabandWaste then MorabandWaste:playerLoggedIn(pPlayer) end
	if MorabandTrade then MorabandTrade:playerLoggedIn(pPlayer) end
	if MorabandCatalogue then MorabandCatalogue:playerLoggedIn(pPlayer) end
	if MorabandRestricted then MorabandRestricted:playerLoggedIn(pPlayer) end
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
	if ChandrilaKettle then ChandrilaKettle:playerLoggedOut(pPlayer) end
	if ChandrilaTrial then ChandrilaTrial:playerLoggedOut(pPlayer) end
	if coruscant_racetrack_screenplay then coruscant_racetrack_screenplay:endSession(pPlayer) end
	if bilbousa_circuit_screenplay then bilbousa_circuit_screenplay:endSession(pPlayer) end
	ServerEventAutomation:playerLoggedOut(pPlayer)
end
