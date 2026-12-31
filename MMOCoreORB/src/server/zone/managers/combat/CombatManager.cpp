/*
 * CombatManager.cpp
 *
 *  Created on: 24/02/2010
 *      Author: victor
 */

#include "server/zone/managers/skill/SkillManager.h"
#include "server/zone/managers/combat/TrialOfEight.h"
#include "server/zone/managers/skill/ProfessionEffectContext.h"
#include "CombatManager.h"
#include "CreatureAttackData.h"
#include "DefenderHitList.h"
#include "server/zone/objects/scene/variables/DeltaVector.h"
#include "server/zone/objects/building/BuildingObject.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/player/sessions/Inspiration.h"
#include "server/zone/objects/player/FactionStatus.h"
#include "server/zone/objects/guild/GuildObject.h"
#include "templates/params/OptionBitmask.h"
#include "templates/params/creature/CreatureState.h"
#include "server/zone/objects/creature/commands/CombatQueueCommand.h"
#include "templates/params/creature/CreatureAttribute.h"
#include "server/zone/packets/object/CombatSpam.h"
#include "server/zone/packets/object/CombatAction.h"
#include "server/zone/packets/tangible/UpdatePVPStatusMessage.h"
#include "server/zone/ActiveAreaQuadTree.h"
#include "server/zone/Zone.h"
#include "server/zone/managers/collision/CollisionManager.h"
#include "server/zone/managers/visibility/VisibilityManager.h"
#include "server/zone/managers/bounty/BountyNotorietyManager.h"
#include "server/zone/managers/creature/LairObserver.h"
#include "server/zone/managers/reaction/ReactionManager.h"
#include "server/zone/managers/player/PlayerManager.h"
#include "server/zone/objects/installation/components/TurretDataComponent.h"
#include "server/zone/objects/creature/ai/AiAgent.h"
#include "server/zone/objects/creature/ai/CreatureTemplate.h"
#include "server/zone/objects/installation/InstallationObject.h"
#include "server/zone/packets/object/ShowFlyText.h"
#include "server/zone/managers/frs/FrsManager.h"
#include "server/zone/objects/intangible/PetControlDevice.h"
#include "server/zone/objects/installation/TurretObject.h"
#include "server/zone/objects/region/CityRegion.h"
#include "server/zone/objects/region/Region.h"
#include "server/zone/objects/cell/CellObject.h"
#include "server/zone/managers/creature/CreatureManager.h"
#include "server/zone/managers/director/DirectorManager.h"
#include "server/zone/managers/gcw/tasks/LambdaShuttleWithReinforcementsTask.h"
#include "server/zone/managers/planet/PlanetManager.h"
#include "server/chat/ChatManager.h"
#include "system/thread/ReadLocker.h"
#include "system/util/HashTable.h"
#include "templates/faction/Factions.h"

#define COMBAT_SPAM_RANGE 85 // Range at which players will see Combat Log Info

namespace {
	const char* const criminalActivityFlag = "criminal_activity_flag";
	const int criminalActivityDuration = 5 * 60 * 1000;
	const char* const cityAuthorityResponse = "city_authority_response";
	const char* const cityAuthorityResponder = "city_authority_responder";
	const char* const cityAuthorityWarningTask = "city_authority_warning";
	const char* const cityAuthorityTransportTask = "city_authority_transport";
	const char* const cityAuthoritySurrender = "city_authority_surrender_requested";
	const char* const cityAuthorityEscalation = "city_authority_escalated";
	const char* const cityAuthorityContained = "city_authority_contained";
	const char* const cityAuthorityMurder = "city_authority_murder";
	const char* const cityAuthorityJediReported = "city_authority_jedi_reported";
	const char* const jediContainmentPrison = "coruscant";
	const int cityAuthorityTransportDelay = 5000;
	const float cityAuthorityOutskirtsRange = 1000.f;
	const int cityAuthorityOutskirtsDelay = 10000;
	const int cityAuthorityLambdaLandingTime = 18000;
	const int cityAuthorityLambdaUnloadingTime = 5000;
	const int cityAuthorityLambdaTakeoffTime = 17000;
	const uint32 cityAuthorityMaxResponders = 18;
	const int maxSaberBlockAgainstPlayers = 33;
	const int maxSaberBlockAgainstNpcs = 75;

	Mutex cityAuthorityResponderCountsMutex;
	HashTable<uint64, uint32> cityAuthorityResponderCounts;

	// The cleanup task holds the slot until the responder is removed from the world.
	class CityAuthorityResponderSlot : public Object {
		const uint64 offenderID;
		bool reserved;

	public:
		explicit CityAuthorityResponderSlot(uint64 offenderID) : offenderID(offenderID), reserved(false) {
			Locker locker(&cityAuthorityResponderCountsMutex);
			const uint32 count = cityAuthorityResponderCounts.get(offenderID);
			if (count < cityAuthorityMaxResponders) {
				cityAuthorityResponderCounts.put(offenderID, count + 1);
				reserved = true;
			}
		}

		~CityAuthorityResponderSlot() {
			if (!reserved)
				return;

			Locker locker(&cityAuthorityResponderCountsMutex);
			const uint32 count = cityAuthorityResponderCounts.get(offenderID);
			if (count <= 1)
				cityAuthorityResponderCounts.remove(offenderID);
			else
				cityAuthorityResponderCounts.put(offenderID, count - 1);
		}

		bool isReserved() const {
			return reserved;
		}
	};

	void sendCityAuthorityChat(AiAgent* responder, const String& message) {
		if (responder == nullptr || responder->getZoneServer() == nullptr)
			return;

		responder->getZoneServer()->getChatManager()->broadcastChatMessage(
				responder, message, 0, 0, responder->getMoodID());
	}

	bool isCityAuthorityLightsaber(WeaponObject* weapon) {
		return weapon != nullptr && (weapon->isJediWeapon() || weapon->getDamageType() == SharedWeaponObjectTemplate::LIGHTSABER);
	}

	bool isHuttCityAuthorityResponder(AiAgent* responder) {
		return responder != nullptr && responder->getCreatureTemplate() != nullptr &&
				responder->getCreatureTemplate()->getTemplateName() == "city_authority_hutt_security";
	}

	void reportCityAuthorityJedi(AiAgent* responder, CreatureObject* offender, uint64 cooldown, WeaponObject* weapon = nullptr) {
		if (!offender->checkCooldownRecovery(cityAuthorityJediReported))
			return;

		Reference<WeaponObject*> activeWeapon = weapon != nullptr ? Reference<WeaponObject*>(weapon) : offender->getWeapon();
		if (!isCityAuthorityLightsaber(activeWeapon))
			return;

		offender->addCooldown(cityAuthorityJediReported, cooldown);
		sendCityAuthorityChat(responder, isHuttCityAuthorityResponder(responder) ?
				"Control, alert the Empire. The suspect is a Jedi. Send the Inquisitorius!" :
				"Command, inform the Inqusitorius.   The suspect is a Jedi.  Repeat, suspect is a Jedi!");

		const int containmentLevel = VisibilityManager::instance()->advanceToNextJediContainmentLevel(offender, /*allowGodMode=*/true);
		if (containmentLevel == 0)
			return;

		PlayerObject* ghost = offender->getPlayerObject();
		if (ghost != nullptr)
			ghost->setCrackdownTefTowards(Factions::FACTIONIMPERIAL);

		LambdaShuttleWithReinforcementsTask::scheduleJediContainmentTeam(offender, containmentLevel, true);
	}

	String getCityAuthorityOffenderMarker(uint64 offenderID) {
		StringBuffer marker;
		marker << "city_authority_offender:" << offenderID;
		return marker.toString();
	}

	bool isCityAuthorityResponderFor(AiAgent* responder, CreatureObject* offender) {
		return responder != nullptr && !responder->checkCooldownRecovery(cityAuthorityResponder) &&
				!responder->checkCooldownRecovery(getCityAuthorityOffenderMarker(offender->getObjectID()));
	}

	bool isJediContainmentResponderFor(AiAgent* responder, CreatureObject* offender) {
		return responder != nullptr && responder->peekBlackboard("jediContainmentTarget") &&
				responder->readBlackboard("jediContainmentTarget").get<uint64>() == offender->getObjectID();
	}

	bool reportCityAuthoritySaberWitness(AiAgent* responder, CreatureObject* offender, WeaponObject* weapon, Zone* zone, bool attacked) {
		if (!isCityAuthorityResponderFor(responder, offender))
			return false;

		Locker responderLocker(responder, offender);
		if (offender->getZone() != zone || responder->getZone() != zone || responder->isDead() ||
				responder->isIncapacitated() || !isCityAuthorityResponderFor(responder, offender))
			return false;

		// The combat command already validated range and line of sight for its target.
		if (!attacked && (!offender->isInRange(responder, COMBAT_SPAM_RANGE) || !CollisionManager::checkLineOfSight(responder, offender)))
			return false;

		const Time* responseEnd = responder->getCooldownTime(cityAuthorityResponder);
		Time now;
		if (responseEnd == nullptr || responseEnd->getMiliTime() <= now.getMiliTime())
			return false;

		reportCityAuthorityJedi(responder, offender, responseEnd->getMiliTime() - now.getMiliTime(), weapon);
		return true;
	}

	void reportCityAuthoritySaberUse(CreatureObject* offender, WeaponObject* weapon, TangibleObject* target) {
		if (!offender->isPlayerCreature() ||
				!offender->checkCooldownRecovery(cityAuthorityJediReported) || !isCityAuthorityLightsaber(weapon))
			return;

		Zone* zone = offender->getZone();
		if (zone == nullptr)
			return;

		if (reportCityAuthoritySaberWitness(target->asAiAgent(), offender, weapon, zone, true) ||
				offender->checkCooldownRecovery(cityAuthorityResponse))
			return;

		const Vector3 position = offender->getWorldPosition();
		SortedVector<ManagedReference<TreeEntry*>> nearby;
		zone->getInRangeObjects(position.getX(), position.getZ(), position.getY(), COMBAT_SPAM_RANGE, &nearby, true);

		for (int i = 0; i < nearby.size(); ++i) {
			SceneObject* object = static_cast<SceneObject*>(nearby.get(i).get());
			if (object != nullptr && reportCityAuthoritySaberWitness(object->asAiAgent(), offender, weapon, zone, false))
				return;
		}
	}

	String getCityAuthorityDeathBlowMarker(uint64 victimID) {
		StringBuffer marker;
		marker << "city_authority_deathblow_response:" << victimID;
		return marker.toString();
	}

	String getCityAuthorityPairCooldown(CreatureObject* attacker, CreatureObject* victim) {
		StringBuffer marker;
		uint64 firstPlayerID = Math::min(attacker->getObjectID(), victim->getObjectID());
		uint64 secondPlayerID = Math::max(attacker->getObjectID(), victim->getObjectID());
		marker << "city_authority_response:" << firstPlayerID << ":" << secondPlayerID;
		return marker.toString();
	}

	void callCityAuthorityArrest(CreatureObject* offender, const char* callback, const char* offense, bool surrendered, const String& custodyZone) {
		Lua* lua = DirectorManager::instance()->getLuaInstance();

		if (lua == nullptr)
			return;

		Reference<LuaFunction*> arrest = lua->createFunction("CityAuthorityScreenPlay", callback, 0);

		if (arrest == nullptr)
			return;

		*arrest << offender;
		*arrest << offense;
		*arrest << surrendered;
		*arrest << custodyZone;
		arrest->callFunction();
	}

	void takeCityAuthoritySurrender(CreatureObject* offender, AiAgent* responder) {
		if (offender->isRidingMount()) {
			offender->updateCooldownTimer("mount_dismount");
			offender->dismount();
		}

		offender->clearCombatState(true);
		offender->setPosture(CreaturePosture::CROUCHED);

		ManagedReference<Buff*> arrestRoot;
		const uint32 rootCRC = Long::hashCode(CreatureState::FROZEN);

		if (!offender->isFrozen()) {
			offender->setRootedState(10);
			arrestRoot = offender->getBuff(rootCRC);
		}

		StringBuffer arrestMessage;
		arrestMessage << "You are under arrest citizen, " << offender->getDisplayedName() << ".";
		sendCityAuthorityChat(responder, arrestMessage.toString());

		StringBuffer transportMessage;
		transportMessage << (isHuttCityAuthorityResponder(responder) ? "Control, this is " : "Command this is ") <<
				responder->getDisplayedName() << ", suspect is in custody. Bring in the transport.";
		sendCityAuthorityChat(responder, transportMessage.toString());

		const String custodyZone = isHuttCityAuthorityResponder(responder) ? "hutta" : "coruscant";
		ManagedReference<CreatureObject*> strongOffender = offender;
		Reference<Task*> transport = new LambdaTask([strongOffender, arrestRoot, rootCRC, custodyZone] {
			Locker locker(strongOffender);
			strongOffender->removePendingTask(cityAuthorityTransportTask);

			if (strongOffender->getZone() != nullptr && !strongOffender->isDead()) {
				const char* offense = strongOffender->checkCooldownRecovery(cityAuthorityMurder) ? "surrender" : "murder";
				callCityAuthorityArrest(strongOffender, "completeArrest", offense, true, custodyZone);
			}

			if (arrestRoot != nullptr && strongOffender->getBuff(rootCRC) == arrestRoot.get())
				strongOffender->removeBuff(arrestRoot.get());
		}, "CityAuthorityTransportTask");

		offender->addPendingTask(cityAuthorityTransportTask, transport, cityAuthorityTransportDelay);
	}

	String getCriminalSelfDefenseTaskName(CreatureObject* offender) {
		StringBuffer name;
		name << "criminal_self_defense:" << offender->getObjectID();
		return name.toString();
	}

	void grantCriminalSelfDefense(CreatureObject* victim, CreatureObject* offender) {
		const String name = getCriminalSelfDefenseTaskName(offender);
		if (victim->containsPendingTask(name))
			return;

		ManagedReference<CreatureObject*> strongVictim = victim;
		ManagedReference<CreatureObject*> strongOffender = offender;
		Reference<Task*> expiration = new LambdaTask([strongVictim, strongOffender, name] {
			Locker locker(strongVictim);
			strongVictim->removePendingTask(name);
			Locker offenderLocker(strongOffender, strongVictim);
			if (strongVictim->getZone() != nullptr && strongVictim->getZone() == strongOffender->getZone())
				strongOffender->sendPvpStatusTo(strongVictim);
		}, "CriminalSelfDefenseExpiration");
		victim->addPendingTask(name, expiration, criminalActivityDuration);
		offender->sendPvpStatusTo(victim);
	}

	bool isLawfulCityPlayerAttack(CreatureObject* attacker, CreatureObject* victim) {
		if (attacker == nullptr || victim == nullptr)
			return false;

		// Judge the fight using the ordinary PvP rules, even when the attacker has opted into crime.
		if (CombatManager::isCriminalActivityEnabled() &&
				(CombatManager::canRetaliateAgainst(attacker, victim) || victim->isAttackableBy(attacker, true, false)))
			return true;

		if (CombatManager::instance()->areInDuel(attacker, victim))
			return true;

		if (attacker->hasBountyMissionFor(victim) || victim->hasBountyMissionFor(attacker))
			return true;

		ManagedReference<GuildObject*> victimGuild = victim->getGuildObject().get();

		if (victimGuild != nullptr && victimGuild->isInWaringGuild(attacker))
			return true;

		uint32 attackerFaction = attacker->getFaction();
		uint32 victimFaction = victim->getFaction();

		if (attackerFaction == 0 || victimFaction == 0 || attackerFaction == victimFaction)
			return false;

		uint32 attackerStatus = attacker->getFactionStatus();
		uint32 victimStatus = victim->getFactionStatus();

		if (!ConfigManager::instance()->useCovertOvertSystem())
			return attackerStatus == FactionStatus::OVERT && victimStatus == FactionStatus::OVERT;

		PlayerObject* attackerGhost = attacker->getPlayerObject();
		PlayerObject* victimGhost = victim->getPlayerObject();

		if (attackerGhost == nullptr || victimGhost == nullptr)
			return false;

		bool attackerGcwTef = attackerGhost->hasGcwTef();
		bool victimGcwTef = victimGhost->hasGcwTef();

		if (attackerStatus == FactionStatus::OVERT && victimStatus == FactionStatus::OVERT)
			return true;

		if (victimGcwTef && victimStatus == FactionStatus::COVERT &&
				(attackerStatus == FactionStatus::OVERT ||
				(attackerGcwTef && attackerStatus == FactionStatus::COVERT)))
			return true;

		return victimGcwTef && victimStatus == FactionStatus::OVERT &&
				attackerGcwTef && attackerStatus == FactionStatus::COVERT;
	}

	void collectCityAuthorityRegions(const server::zone::ActiveAreaQuadTree* areaTree, CreatureObject* player, CityRegion* currentCity,
			Vector<ManagedReference<CityRegion*>>& cities) {
		if (currentCity != nullptr) {
			cities.add(currentCity);
			return;
		}

		const Vector3 position = player->getWorldPosition();
		Vector<Reference<ActiveArea*>> areas;
		areaTree->getRegionsInRange(position.getX(), position.getY(), cityAuthorityOutskirtsRange, areas);

		for (const auto& area : areas) {
			ManagedReference<CityRegion*> city = cast<Region*>(area.get())->getCityRegion().get();
			if (city != nullptr)
				cities.add(city);
		}
	}

	ManagedReference<CityRegion*> getCityAuthorityJurisdiction(Zone* zone, CreatureObject* attacker,
			CreatureObject* victim, CityRegion* originalCity = nullptr) {
		ManagedReference<CityRegion*> attackerCity = attacker->getCityRegion().get();
		ManagedReference<CityRegion*> victimCity = victim->getCityRegion().get();

		if (attackerCity != nullptr && victimCity != nullptr) {
			if (attackerCity == victimCity && (originalCity == nullptr || attackerCity.get() == originalCity))
				return attackerCity;
			return nullptr;
		}

		const String& planet = zone->getZoneName();
		if (planet != "tatooine" && planet != "corellia" && planet != "naboo" && planet != "rori" && planet != "talus")
			return nullptr;

		ReadLocker zoneLocker(zone);
		const auto* areaTree = zone->getActiveAreaTree();
		if (areaTree == nullptr)
			return nullptr;

		Vector<ManagedReference<CityRegion*>> attackerCities;
		collectCityAuthorityRegions(areaTree, attacker, attackerCity, attackerCities);
		if (attackerCities.isEmpty())
			return nullptr;

		Vector<ManagedReference<CityRegion*>> victimCities;
		collectCityAuthorityRegions(areaTree, victim, victimCity, victimCities);

		for (const auto& city : attackerCities) {
			if ((originalCity == nullptr || city.get() == originalCity) && victimCities.contains(city))
				return city;
		}

		return nullptr;
	}

	bool canDispatchCityAuthorityBackup(CreatureObject* offender, Zone* zone) {
		return zone != nullptr && offender->getZone() == zone && !offender->isDead() && !offender->isIncapacitated() &&
				offender->checkCooldownRecovery(cityAuthorityContained) && !offender->containsPendingTask(cityAuthorityTransportTask);
	}

	void scheduleCityAuthorityCleanup(AiAgent* responder, int cleanupTime, Reference<CityAuthorityResponderSlot*> slot) {
		ManagedReference<AiAgent*> strongResponder = responder;
		int standDownTime = Math::max(0, cleanupTime - 2000);

		Core::getTaskManager()->scheduleTask([strongResponder] {
			if (strongResponder == nullptr || strongResponder->getZone() == nullptr)
				return;

			Locker responderLocker(strongResponder);

			if (strongResponder->getZone() != nullptr && !strongResponder->isDead())
				sendCityAuthorityChat(strongResponder, "Standing down, returning to base.");
		}, "CityAuthorityStandDownTask", standDownTime);

		Core::getTaskManager()->scheduleTask([strongResponder, slot] () mutable {
			if (strongResponder == nullptr)
				return;

			Locker responderLocker(strongResponder);

			if (strongResponder->getZone() != nullptr)
				strongResponder->destroyObjectFromWorld(true);

			slot = nullptr;
		}, "CityAuthorityCleanupTask", cleanupTime);
	}

	ManagedReference<AiAgent*> spawnCityAuthorityResponder(Zone* zone, const String& responderTemplate, CreatureObject* offender,
			float offset, bool engageOffender, int cleanupTime, const Vector3* groundPosition = nullptr, float heading = 0.f) {
		if (zone == nullptr || offender == nullptr)
			return nullptr;

		Reference<CityAuthorityResponderSlot*> slot = new CityAuthorityResponderSlot(offender->getObjectID());
		if (!slot->isReserved())
			return nullptr;

		const String spawnTemplate = zone->getZoneName() == "hutta" ? "city_authority_hutt_security" :
				(responderTemplate == "stormtrooper" ? "city_authority_stormtrooper" : responderTemplate);
		const Vector3 position = groundPosition != nullptr ? *groundPosition :
				Vector3(offender->getPositionX() + offset, offender->getPositionY() + offset, offender->getPositionZ());
		const uint64 parentID = groundPosition != nullptr ? 0 : offender->getParentID();

		ManagedReference<AiAgent*> responder = cast<AiAgent*>(zone->getCreatureManager()->spawnCreature(
				spawnTemplate.hashCode(), 0, position.getX(), position.getZ(), position.getY(), parentID, false, heading));

		if (responder == nullptr)
			return nullptr;

		{
			Locker responderLocker(responder, offender);
			if (engageOffender && !canDispatchCityAuthorityBackup(offender, zone)) {
				if (responder->getZone() != nullptr)
					responder->destroyObjectFromWorld(true);
				return nullptr;
			}

			ManagedReference<CellObject*> parentCell;
			if (parentID != 0)
				parentCell = offender->getParent().get().castTo<CellObject*>();

			responder->setFaction(0);
			responder->setRespawnTimer(0);
			responder->setDespawnOnNoPlayerInRange(false);
			responder->addCooldown(cityAuthorityResponder, cleanupTime);
			responder->addCooldown(getCityAuthorityOffenderMarker(offender->getObjectID()), cleanupTime);

			responder->setHomeLocation(position.getX(), position.getZ(), position.getY(), parentCell, heading);

			if (engageOffender)
				responder->setDefender(offender);
			else {
				responder->setFollowObject(offender);
				if (groundPosition != nullptr)
					responder->activateAiBehavior(true);
			}

			responder->clearOptionBit(OptionBitmask::INVULNERABLE);
			// Refresh attackability after changing the faction from the spawn template.
			responder->setPvpStatusBitmask(responder->getPvpStatusBitmask() | ObjectFlag::ATTACKABLE);
		}

		scheduleCityAuthorityCleanup(responder, cleanupTime, slot);

		return responder;
	}

	ManagedReference<CreatureObject*> landCityAuthorityLambda(Zone* zone, CreatureObject* offender,
			Vector3& disembarkPosition, float& heading) {
		PlanetManager* planetManager = zone->getPlanetManager();
		ZoneServer* zoneServer = zone->getZoneServer();
		if (planetManager == nullptr || planetManager->getTerrainManager() == nullptr || zoneServer == nullptr)
			return nullptr;

		for (int attempt = 0; attempt < 16; ++attempt) {
			const float distance = 25.f + 20.f * (attempt / 8);
			const float angle = 45.f * (attempt % 8);
			const Vector3 landingPosition = offender->getWorldCoordinate(distance, angle, false);
			if (!planetManager->isSpawningPermittedAt(landingPosition.getX(), landingPosition.getY(), 10.f))
				continue;

			disembarkPosition = offender->getWorldCoordinate(distance - 5.f, angle, false);
			if (!planetManager->isSpawningPermittedAt(disembarkPosition.getX(), disembarkPosition.getY(), 0.f))
				continue;

			ManagedReference<SceneObject*> object = zoneServer->createObject(
					STRING_HASHCODE("object/creature/npc/theme_park/lambda_shuttle.iff"), 0);
			ManagedReference<CreatureObject*> shuttle = object.castTo<CreatureObject*>();
			if (shuttle == nullptr)
				return nullptr;

			const float x = landingPosition.getX();
			const float y = landingPosition.getY();
			heading = offender->getDirection()->getRadians() - angle * Math::DEG2RAD + Math::PI;
			disembarkPosition.setZ(zone->getHeight(disembarkPosition.getX(), disembarkPosition.getY()));

			Locker shuttleLocker(shuttle);
			shuttle->initializePosition(x, zone->getHeight(x, y), y);
			shuttle->setDirection(heading);
			shuttle->setPvpStatusBitmask(0, false);
			shuttle->setPosture(CreaturePosture::UPRIGHT, false, false);
			if (!zone->transferObject(shuttle, -1, true))
				return nullptr;

			shuttle->createChildObjects();
			shuttle->setPosture(CreaturePosture::PRONE, true, true);

			const int departureDelay = cityAuthorityLambdaLandingTime + cityAuthorityLambdaUnloadingTime;
			Core::getTaskManager()->scheduleTask([shuttle] {
				Locker locker(shuttle);
				if (shuttle->getZone() != nullptr)
					shuttle->setPosture(CreaturePosture::UPRIGHT, true, true);
			}, "CityAuthorityLambdaDepartureTask", departureDelay);

			Core::getTaskManager()->scheduleTask([shuttle] {
				Locker locker(shuttle);
				if (shuttle->getZone() != nullptr)
					shuttle->destroyObjectFromWorld(true);
			}, "CityAuthorityLambdaCleanupTask", departureDelay + cityAuthorityLambdaTakeoffTime);

			return shuttle;
		}

		return nullptr;
	}

	void handleCityAuthorityBackup(CreatureObject* attacker, AiAgent* defender) {
		if (!attacker->isPlayerCreature() || !isCityAuthorityResponderFor(defender, attacker))
			return;

		const String backupCooldown = "city_authority_backup_called";
		if (!defender->checkCooldownRecovery(backupCooldown))
			return;

		ManagedReference<Zone*> responseZone = attacker->getZone();
		if (!canDispatchCityAuthorityBackup(attacker, responseZone.get()) || defender->getZone() != responseZone.get())
			return;

		ConfigManager* config = ConfigManager::instance();
		const String responderTemplate = config->getString("Core3.CityAuthority.ResponderTemplate", "stormtrooper");
		const int backupDelay = Math::max(1000, config->getInt("Core3.CityAuthority.BackupDelayMs", 5000));
		const int cleanupTime = Math::max(backupDelay + 1000, config->getInt("Core3.CityAuthority.CleanupTimeMs", 120000));
		const int responseDuration = backupDelay + cleanupTime;
		const Time* assignmentEnd = defender->getCooldownTime(cityAuthorityResponder);
		Time now;
		if (assignmentEnd == nullptr || assignmentEnd->getMiliTime() <= now.getMiliTime())
			return;

		const Time* responseEnd = attacker->getCooldownTime(cityAuthorityResponse);
		if (responseEnd == nullptr || responseEnd->getMiliTime() < now.getMiliTime() + responseDuration)
			attacker->updateCooldownTimer(cityAuthorityResponse, responseDuration);

		attacker->updateCooldownTimer(cityAuthorityEscalation, responseDuration);
		if (!attacker->checkCooldownRecovery(cityAuthorityMurder))
			attacker->updateCooldownTimer(cityAuthorityMurder, responseDuration);

		defender->addCooldown(backupCooldown, assignmentEnd->getMiliTime() - now.getMiliTime());
		sendCityAuthorityChat(defender, "Suspect is hostile, requesting backup!");
		reportCityAuthorityJedi(defender, attacker, cleanupTime);

		ManagedReference<CreatureObject*> strongAttacker = attacker;

		Core::getTaskManager()->scheduleTask([strongAttacker, responseZone, responderTemplate, cleanupTime] {
			Locker attackerLocker(strongAttacker);
			if (strongAttacker->checkCooldownRecovery(cityAuthorityResponse))
				return;

			Zone* zone = responseZone.get();
			ManagedReference<AiAgent*> firstBackup = nullptr;
			for (int i = 0; i < 3 && canDispatchCityAuthorityBackup(strongAttacker, zone); ++i) {
				float offset = 2.f + (i * 1.5f);
				ManagedReference<AiAgent*> backup = spawnCityAuthorityResponder(
						zone, responderTemplate, strongAttacker, offset, true, cleanupTime);

				if (firstBackup == nullptr)
					firstBackup = backup;
			}

			if (firstBackup != nullptr)
				sendCityAuthorityChat(firstBackup, "Blast him!");
		}, "CityAuthorityBackupTask", backupDelay);
	}

	void dispatchCityAuthorityResponder(Zone* zone, CreatureObject* attacker, CreatureObject* victim,
			const String& responderTemplate, int warningTime, int cleanupTime,
			const Vector3* groundPosition = nullptr, float heading = 0.f) {
		ManagedReference<CreatureObject*> strongAttacker = attacker;
		ManagedReference<CreatureObject*> strongVictim = victim;

		ManagedReference<AiAgent*> responder = spawnCityAuthorityResponder(zone, responderTemplate,
				strongAttacker, 2.f, false, cleanupTime, groundPosition, heading);

		if (responder == nullptr) {
			strongAttacker->sendSystemMessage("Local authorities were unable to respond.");
			return;
		}

		sendCityAuthorityChat(responder, isHuttCityAuthorityResponder(responder) ?
				"You are in violation of Hutt Cartel law. Surrender immediately!" :
				"You are in violation of Imperial Law. Surrender Immediately!");
		reportCityAuthorityJedi(responder, strongAttacker, cleanupTime);
		strongAttacker->sendSystemMessage("Local authorities order you to cease hostilities immediately.");
		strongVictim->sendSystemMessage("Local authorities have warned your attacker to cease hostilities.");

		ManagedReference<AiAgent*> strongResponder = responder;
		Time warningEnd;
		warningEnd.addMiliTime(warningTime);

		Reference<Task*> warning = new LambdaTask([strongAttacker, strongVictim, strongResponder, warningEnd, cleanupTime] {
			Locker attackerLocker(strongAttacker);
			Locker victimLocker(strongVictim, strongAttacker);
			Locker responderLocker(strongResponder, strongAttacker);

			Reference<Task*> pending = strongAttacker->getPendingTask(cityAuthorityWarningTask);
			if (pending == nullptr)
				return;

			Zone* zone = strongAttacker->getZone();
			if (zone == nullptr || strongResponder->getZone() != zone ||
					strongAttacker->isDead() || strongAttacker->isIncapacitated() ||
					strongResponder->isDead() || strongResponder->isIncapacitated()) {
				strongAttacker->removePendingTask(cityAuthorityWarningTask);

				if (strongResponder->getZone() != nullptr)
					strongResponder->destroyObjectFromWorld(true);
				return;
			}

			reportCityAuthorityJedi(strongResponder, strongAttacker, cleanupTime);

			if (!strongAttacker->checkCooldownRecovery(cityAuthoritySurrender) &&
					strongAttacker->checkCooldownRecovery(cityAuthorityEscalation) &&
					strongAttacker->checkCooldownRecovery(cityAuthorityMurder)) {
				strongAttacker->removePendingTask(cityAuthorityWarningTask);
				strongResponder->setTargetObject(nullptr);
				victimLocker.release();
				takeCityAuthoritySurrender(strongAttacker, strongResponder);
				return;
			}

			Time now;
			if (now.getMiliTime() < warningEnd.getMiliTime()) {
				pending->reschedule(warningEnd.getMiliTime() - now.getMiliTime());
				return;
			}

			strongAttacker->removePendingTask(cityAuthorityWarningTask);
			strongAttacker->sendSystemMessage("You ignored the order to cease hostilities. Local authorities are attempting an arrest.");
			strongVictim->sendSystemMessage("Local authorities are moving to arrest your attacker.");

			strongResponder->setDefender(strongAttacker);
			strongResponder->activateAiBehavior(true);
		}, "CityAuthorityEnforcementTask");

		strongAttacker->addPendingTask(cityAuthorityWarningTask, warning,
				strongAttacker->checkCooldownRecovery(cityAuthoritySurrender) ? warningTime : 1);
	}

	bool canDispatchCityAuthorityResponder(Zone* zone, CreatureObject* attacker, CreatureObject* victim, CityRegion* city) {
		return zone != nullptr && zone == victim->getZone() && !attacker->isDead() && !attacker->isIncapacitated() &&
				attacker->checkCooldownRecovery(getCityAuthorityDeathBlowMarker(victim->getObjectID())) &&
				getCityAuthorityJurisdiction(zone, attacker, victim, city) != nullptr;
	}

	void handleCityAuthorityResponse(CreatureObject* attacker, CreatureObject* victim) {
		if (attacker == nullptr || victim == nullptr || !attacker->isPlayerCreature() || !victim->isPlayerCreature())
			return;

		if (isLawfulCityPlayerAttack(attacker, victim))
			return;

		Zone* zone = attacker->getZone();
		if (zone == nullptr || zone != victim->getZone())
			return;

		const bool criminalActivity = CombatManager::hasCriminalActivityFlag(attacker);
		if (criminalActivity)
			grantCriminalSelfDefense(victim, attacker);

		const String pairCooldownName = getCityAuthorityPairCooldown(attacker, victim);

		const bool responding = !attacker->checkCooldownRecovery(cityAuthorityResponse);
		if (!attacker->checkCooldownRecovery(pairCooldownName) || (responding && !criminalActivity))
			return;

		ManagedReference<CityRegion*> city = getCityAuthorityJurisdiction(zone, attacker, victim);
		if (city == nullptr)
			return;

		ConfigManager* config = ConfigManager::instance();
		const String responderTemplate = config->getString("Core3.CityAuthority.ResponderTemplate", "stormtrooper");
		const bool outskirts = attacker->getCityRegion().get() != city || victim->getCityRegion().get() != city;
		const int responseDelay = outskirts ? cityAuthorityOutskirtsDelay :
				Math::max(1000, config->getInt("Core3.CityAuthority.ResponseDelayMs", 2000));
		const int warningTime = Math::max(1000, config->getInt("Core3.CityAuthority.WarningTimeMs", 10000));
		const int landingTime = outskirts ? cityAuthorityLambdaLandingTime : 0;
		const int cleanupTime = Math::max(responseDelay + landingTime + warningTime + 1000,
				config->getInt("Core3.CityAuthority.CleanupTimeMs", 120000));

		attacker->addCooldown(pairCooldownName, cleanupTime);
		victim->addCooldown(pairCooldownName, cleanupTime);
		if (responding)
			return;

		attacker->addCooldown(cityAuthorityResponse, cleanupTime);
		BountyNotorietyManager::instance()->increaseNotoriety(attacker, BountyNotorietyManager::CITYAUTHORITYATTACK);

		ManagedReference<CreatureObject*> strongAttacker = attacker;
		ManagedReference<CreatureObject*> strongVictim = victim;
		ManagedReference<CityRegion*> strongCity = city;

		Core::getTaskManager()->scheduleTask([strongAttacker, strongVictim, strongCity, responderTemplate, warningTime, cleanupTime, outskirts] {
			if (strongAttacker == nullptr || strongVictim == nullptr || strongCity == nullptr)
				return;

			Locker attackerLocker(strongAttacker);
			Locker victimLocker(strongVictim, strongAttacker);

			Zone* zone = strongAttacker->getZone();
			if (!canDispatchCityAuthorityResponder(zone, strongAttacker, strongVictim, strongCity.get()))
				return;

			if (outskirts) {
				Vector3 disembarkPosition;
				float heading = 0.f;
				ManagedReference<CreatureObject*> shuttle = landCityAuthorityLambda(zone, strongAttacker, disembarkPosition, heading);

				if (shuttle != nullptr) {
					ManagedReference<Zone*> landingZone = zone;
					Core::getTaskManager()->scheduleTask([strongAttacker, strongVictim, strongCity, landingZone, shuttle,
							responderTemplate, warningTime, cleanupTime, disembarkPosition, heading] {
						Locker attackerLocker(strongAttacker);
						Locker victimLocker(strongVictim, strongAttacker);

						Zone* zone = strongAttacker->getZone();
						if (zone != landingZone.get() || zone != shuttle->getZone() ||
								!canDispatchCityAuthorityResponder(zone, strongAttacker, strongVictim, strongCity.get()))
							return;

						dispatchCityAuthorityResponder(zone, strongAttacker, strongVictim, responderTemplate,
								warningTime, cleanupTime, &disembarkPosition, heading);
					}, "CityAuthorityLambdaDisembarkTask", cityAuthorityLambdaLandingTime);
					return;
				}
			}

			dispatchCityAuthorityResponder(zone, strongAttacker, strongVictim, responderTemplate, warningTime, cleanupTime);
		}, "CityAuthorityResponseTask", responseDelay);
	}
}

bool CombatManager::isCriminalActivityEnabled() {
	return ConfigManager::instance()->useCovertOvertSystem() && !ConfigManager::instance()->getPvpMode();
}

bool CombatManager::hasCriminalActivityFlag(CreatureObject* player) {
	return player != nullptr && player->isPlayerCreature() && isCriminalActivityEnabled() &&
			!player->checkCooldownRecovery(criminalActivityFlag);
}

bool CombatManager::canRetaliateAgainst(CreatureObject* player, CreatureObject* offender) {
	return player->containsPendingTask(getCriminalSelfDefenseTaskName(offender));
}

bool CombatManager::respondToSenateCheckpoint(CreatureObject* offender) {
	Zone* zone = offender->getZone();
	if (!offender->isPlayerCreature() || zone == nullptr || zone->getZoneName() != "coruscant" ||
			!canDispatchCityAuthorityBackup(offender, zone))
		return false;

	ConfigManager* config = ConfigManager::instance();
	const int duration = Math::max(1000, config->getInt("Core3.CityAuthority.CleanupTimeMs", 120000));
	const String marker = getCityAuthorityOffenderMarker(offender->getObjectID());
	const Vector3 position = offender->getWorldPosition();
	SortedVector<ManagedReference<TreeEntry*>> nearby;
	zone->getInRangeObjects(position.getX(), position.getZ(), position.getY(), COMBAT_SPAM_RANGE, &nearby, true);
	bool guardsEngaged = false;
	for (int i = 0; i < nearby.size(); ++i) {
		auto* object = static_cast<SceneObject*>(nearby.get(i).get());
		AiAgent* guard = object != nullptr ? object->asAiAgent() : nullptr;
		if (guard == nullptr || guard->getCreatureTemplate() == nullptr)
			continue;
		const String& name = guard->getCreatureTemplate()->getTemplateName();
		if (name != "imperial_senate_grounds_security" && name != "imperial_senate_grounds_document_officer")
			continue;
		Locker guardLocker(guard, offender);
		if (guard->getZone() != zone || guard->isDead() || guard->isIncapacitated())
			continue;
		guard->addCooldown(cityAuthorityResponder, duration);
		guard->addCooldown(marker, duration);
		guard->addDefender(offender);
		guard->activateAiBehavior(true);
		guardsEngaged = true;
	}

	if (!offender->checkCooldownRecovery(cityAuthorityResponse))
		return true;

	const String responderTemplate = config->getString("Core3.CityAuthority.ResponderTemplate", "stormtrooper");
	// Respond from open paving when the offender is still beside the detectors.
	const Vector3 muster(1709.0f, 4207.0f, 0.f);
	const bool atCheckpoint = (offender->getParentID() == 0 || offender->isRidingMount()) && position.squaredDistanceTo(muster) < 16.f * 16.f;
	ManagedReference<AiAgent*> responder = spawnCityAuthorityResponder(zone, responderTemplate, offender, 2.f, true, duration,
			atCheckpoint ? &muster : nullptr);
	if (responder == nullptr && !guardsEngaged)
		return false;
	offender->addCooldown(cityAuthorityResponse, duration);
	return true;
}

void CombatManager::reportCriminalAttack(CreatureObject* attacker, CreatureObject* victim) {
	if (victim->isPlayerCreature() && hasCriminalActivityFlag(attacker) && !canRetaliateAgainst(victim, attacker))
		handleCityAuthorityResponse(attacker, victim);
}

void CombatManager::engageCriminalActivityFlag(CreatureObject* player) {
	if (!isCriminalActivityEnabled() || player == nullptr || player->getPlayerObject() == nullptr ||
			player->getZone() == nullptr || player->isDead() || player->isIncapacitated() ||
			!player->checkCooldownRecovery(criminalActivityFlag))
		return;

	player->addCooldown(criminalActivityFlag, criminalActivityDuration);
	player->broadcastPvpStatusBitmask();
	player->sendSystemMessage("Your criminal activity flag is active for five minutes.");

	ManagedReference<CreatureObject*> strongPlayer = player;
	Core::getTaskManager()->scheduleTask([strongPlayer] {
		Locker locker(strongPlayer);
		if (strongPlayer->getZone() != nullptr && strongPlayer->checkCooldownRecovery(criminalActivityFlag)) {
			strongPlayer->broadcastPvpStatusBitmask();
			strongPlayer->sendSystemMessage("Your criminal activity flag has expired.");
		}
	}, "CriminalActivityExpiration", criminalActivityDuration + 1);
}

void CombatManager::handleCityAuthorityDeathBlow(CreatureObject* attacker, CreatureObject* victim) const {
	if (attacker == nullptr || victim == nullptr || !attacker->isPlayerCreature() || !victim->isPlayerCreature())
		return;

	const String pairCooldown = getCityAuthorityPairCooldown(attacker, victim);
	// A faction TEF earned during the assault does not clear an open case against its initiator.
	const bool openCriminalAssault = isCriminalActivityEnabled() && !attacker->checkCooldownRecovery(pairCooldown) &&
			canRetaliateAgainst(victim, attacker);
	if (!openCriminalAssault && isLawfulCityPlayerAttack(attacker, victim))
		return;

	// A flagged player can deliver the first blow against an already incapacitated victim.
	if (hasCriminalActivityFlag(attacker) && attacker->checkCooldownRecovery(pairCooldown))
		handleCityAuthorityResponse(attacker, victim);

	if (attacker->checkCooldownRecovery(cityAuthorityResponse) ||
			attacker->checkCooldownRecovery(pairCooldown) ||
			victim->checkCooldownRecovery(pairCooldown))
		return;

	const String deathBlowMarker = getCityAuthorityDeathBlowMarker(victim->getObjectID());

	if (!attacker->checkCooldownRecovery(deathBlowMarker))
		return;

	Zone* zone = attacker->getZone();

	if (zone == nullptr || zone != victim->getZone() || getCityAuthorityJurisdiction(zone, attacker, victim) == nullptr)
		return;

	ConfigManager* config = ConfigManager::instance();
	const String responderTemplate = config->getString("Core3.CityAuthority.ResponderTemplate", "stormtrooper");
	const int cleanupTime = Math::max(1000, config->getInt("Core3.CityAuthority.CleanupTimeMs", 120000));
	const int reinforcementCount = Math::min(10, Math::max(1,
			config->getInt("Core3.CityAuthority.DeathBlowReinforcementCount", 3)));

	attacker->addCooldown(deathBlowMarker, cleanupTime);
	const Time* escalationEnd = attacker->getCooldownTime(cityAuthorityEscalation);
	Time now;
	uint64 murderDuration = cleanupTime;
	if (escalationEnd != nullptr && escalationEnd->getMiliTime() > now.getMiliTime())
		murderDuration = Math::max(murderDuration, escalationEnd->getMiliTime() - now.getMiliTime());

	attacker->updateCooldownTimer(cityAuthorityMurder, murderDuration);

	ManagedReference<AiAgent*> firstResponder = nullptr;

	for (int i = 0; i < reinforcementCount; ++i) {
		float offset = 3.f + (i * 1.5f);
		ManagedReference<AiAgent*> responder = spawnCityAuthorityResponder(
				zone, responderTemplate, attacker, offset, true, cleanupTime);

		if (firstResponder == nullptr)
			firstResponder = responder;
	}

	if (firstResponder != nullptr) {
		sendCityAuthorityChat(firstResponder, "Blast him!");
		reportCityAuthorityJedi(firstResponder, attacker, cleanupTime);
		attacker->sendSystemMessage("You committed a murder. Local authorities have escalated their response.");
	}
}

void CombatManager::handleCityAuthorityIncapacitation(TangibleObject* source, CreatureObject* offender) const {
	if (source == nullptr || !source->isAiAgent() || offender == nullptr || !offender->isPlayerCreature())
		return;

	AiAgent* responder = source->asAiAgent();
	const bool jediContainment = isJediContainmentResponderFor(responder, offender);
	if ((!jediContainment && !isCityAuthorityResponderFor(responder, offender)) ||
			offender->containsPendingTask(cityAuthorityTransportTask))
		return;

	const Time* responseEnd = offender->getCooldownTime(cityAuthorityResponse);
	Time now;
	uint64 custodyDuration = cityAuthorityTransportDelay;
	if (responseEnd != nullptr && responseEnd->getMiliTime() > now.getMiliTime())
		custodyDuration = Math::max(custodyDuration, responseEnd->getMiliTime() - now.getMiliTime());
	offender->updateCooldownTimer(cityAuthorityContained, custodyDuration);

	sendCityAuthorityChat(responder, "Target down, Area Secure!");
	const char* offense = offender->checkCooldownRecovery(cityAuthorityMurder) ? "escalation" : "murder";
	callCityAuthorityArrest(offender, "arrestPlayer", offense, false,
			jediContainment ? jediContainmentPrison : (isHuttCityAuthorityResponder(responder) ? "hutta" : "coruscant"));
}

/*
* Notes:
* Every player that uses an attack ability, including peace, is considered the attacker in a CombatManager instance.
*
* Each Attacker has their Defender List stored on their Object.
* Peace will clear a Object's defender list, but they will not be able to exit Combat if checks are not passed.
*
*/

// Sets attackers mainDefender and puts both in combat
bool CombatManager::startCombat(CreatureObject* attacker, TangibleObject* defender, bool lockDefender, bool allowIncapTarget) const {
	if (attacker == nullptr || defender == nullptr || attacker == defender) {
		return false;
	}

	if (attacker->getZone() == nullptr || defender->getZone() == nullptr) {
		return false;
	}

	if (attacker->isPlayerCreature() && attacker->containsPendingTask(cityAuthorityTransportTask))
		return false;

	if (attacker->isRidingMount()) {
		ManagedReference<CreatureObject*> parent = attacker->getParent().get().castTo<CreatureObject*>();

		if (parent == nullptr || !parent->isMount()) {
			return false;
		}

		if (parent->hasBuff(STRING_HASHCODE("gallop"))) {
			return false;
		}
	}

	if (attacker->hasRidingCreature()) {
		return false;
	}

	if (!defender->isAttackableBy(attacker)) {
		return false;
	}

	if (attacker->isPlayerCreature() && attacker->getPlayerObject()->isAFK()) {
		return false;
	}

	CreatureObject* creo = defender->asCreatureObject();
	bool incapacitatedTarget = creo != nullptr && creo->isIncapacitated() && !creo->isFeigningDeath();
	if (incapacitatedTarget && !allowIncapTarget)
		return false;

	SkillManager::instance()->recordProfessionCombat(attacker, false, true);
	if (creo != nullptr) SkillManager::instance()->recordProfessionCombat(creo, false, true);
	attacker->clearState(CreatureState::PEACE);
	if (attacker->isPlayerCreature() && !attacker->checkCooldownRecovery(cityAuthoritySurrender))
		attacker->updateCooldownTimer(cityAuthoritySurrender);

	if (incapacitatedTarget)
		return true;

	if (attacker->isPlayerCreature() && !attacker->hasDefender(defender)) {
		ManagedReference<WeaponObject*> weapon = attacker->getWeapon();

		if (weapon != nullptr && weapon->isJediWeapon()) {
			VisibilityManager::instance()->increaseVisibility(attacker, 25);
		}
	}

	Locker clocker(defender, attacker);

	if (creo != nullptr && creo->isPlayerCreature() && !creo->hasDefender(attacker)) {
		ManagedReference<WeaponObject*> weapon = creo->getWeapon();

		if (weapon != nullptr && weapon->isJediWeapon()) {
			VisibilityManager::instance()->increaseVisibility(creo, 25);
		}
	}

	bool newPlayerAttack = attacker->isPlayerCreature() && defender->isPlayerCreature() && !attacker->hasDefender(defender);

	attacker->setCombatState();
	defender->setCombatState();

	attacker->setDefender(defender);

	if (newPlayerAttack)
		handleCityAuthorityResponse(attacker, creo);

	if (defender->isCreatureObject()) {
		ThreatMap* defenderThreatMap = defender->getThreatMap();

		if (defenderThreatMap != nullptr) {
			defenderThreatMap->addDamage(attacker, 0);
		}
	}

	return true;
}

// Called when creature attempts to peace out of combat -- Creature is locked pre, Defender List is cleared
bool CombatManager::attemptPeace(CreatureObject* creature) const {
	if (creature == nullptr)
		return false;

	creature->removeDefenders();
	creature->setState(CreatureState::PEACE);

	// Clearing combat can also clear PEACE. Remember this request for the active warning.
	if (creature->isPlayerCreature() && !creature->checkCooldownRecovery(cityAuthorityResponse)) {
		const Time* responseEnd = creature->getCooldownTime(cityAuthorityResponse);
		Time now;
		if (responseEnd != nullptr && responseEnd->getMiliTime() > now.getMiliTime()) {
			creature->updateCooldownTimer(cityAuthoritySurrender, responseEnd->getMiliTime() - now.getMiliTime());

			Reference<Task*> warning = creature->getPendingTask(cityAuthorityWarningTask);
			if (warning != nullptr && warning->isScheduled())
				warning->reschedule(1);
		}
	}

	ThreatMap* threatMap = creature->getThreatMap();

	if (threatMap != nullptr) {
		if (threatMap->size() == 0) {
			creature->clearCombatState(false);
			return true;
		}

		uint64 creatureID = creature->getObjectID();

		for (int i = 0; i < threatMap->size(); i++) {
			TangibleObject* threatTano = threatMap->elementAt(i).getKey();

			if (threatTano == nullptr || threatTano->getObjectID() == creatureID) {
				continue;
			}

			SceneObject* mainDefender = threatTano->getMainDefender();

			// If the defender is in range and is the maind defender of the creature, fail to peace
			if (creature->isInRange(threatTano, 128.f) && mainDefender != nullptr && mainDefender->getObjectID() == creatureID) {
				return false;
			}
		}

		creature->clearCombatState(false);
	}

	return true;
}

// Called for AiAgents to break their combat state
void CombatManager::forcePeace(CreatureObject* attacker) const {
	Reference<CreatureObject*> attackerRef = attacker;

	Core::getTaskManager()->scheduleTask([attackerRef] () {
		Locker lock(attackerRef);

		const DeltaVector<ManagedReference<SceneObject*>>* defenderList = attackerRef->getDefenderList();

		for (int i = defenderList->size() - 1; i >= 0; --i) {
			ManagedReference<SceneObject*> object = defenderList->getSafe(i);

			if (object == nullptr || !object->isTangibleObject())
				continue;

			TangibleObject* defender = cast<TangibleObject*>(object.get());

			Locker clocker(defender, attackerRef);

			if (defender->hasDefender(attackerRef)) {
				attackerRef->removeDefender(defender);
				defender->removeDefender(attackerRef);
			} else {
				attackerRef->removeDefender(defender);
			}

			clocker.release();
		}

		attackerRef->clearCombatState(false);
		attackerRef->setState(CreatureState::PEACE);

	}, "ForcePeaceLambda", 250);
}

/*
*
*	Start Combat Action
*
*/

/*
	CreO attacker -- doCombatAction

*/

int CombatManager::doCombatAction(CreatureObject* attacker, WeaponObject* weapon, TangibleObject* defenderObject, const CreatureAttackData& data) const {
	if (!SkillManager::instance()->isProfessionCommandAuthorized(attacker, data.getCommand())) return -3;
    ProfessionEffectContext professionEffects(attacker, data.getCommand());
	debug("entering doCombat action with data");

	if (data.getCommand() == nullptr)
		return -3;

	if (!attacker || !defenderObject) return -1;
	auto& court = TrialOfEight::court();
	const auto actor = attacker->getObjectID();
	if (court.contains(actor)) {
		const String name = data.getCommandName().toLowerCase();
		const bool armed = weapon != attacker->getDefaultWeapon() || !TrialOfEight::bare(attacker);
		if (armed || (name != "attack" && name != "defaultattack" && !TrialOfEight::technique(name))) {
			if (court.entrant(actor))
				TrialOfEight::foul(attacker, armed && weapon ? weapon->getDisplayedName() : data.getCommandName());
			else
				court.stop(actor, TrialOfEight::Interrupted);
			return -1;
		}
	}
	if (!court.permits(actor, defenderObject->getObjectID())) return -1;

	if (!startCombat(attacker, defenderObject, true, data.getHitIncapTarget()))
		return -1;

	debug("past start combat");

	if (!applySpecialAttackCost(attacker, weapon, data)) {
		return -2;
	}

	reportCityAuthoritySaberUse(attacker, weapon, defenderObject);

	debug("past special attack cost");

	SortedVector<DefenderHitList*> targetDefenders;

	int damage = 0;
	bool shouldGcwCrackdownTef = false, shouldGcwTef = false, shouldBhTef = false;

	damage = doTargetCombatAction(attacker, weapon, defenderObject, &targetDefenders, data, &shouldGcwCrackdownTef, &shouldGcwTef, &shouldBhTef);

	// Command execution can succeed on a miss; movement control requires a landed hit on the selected target.
	if (defenderObject->isCreatureObject()) {
		for (int i = 0; i < targetDefenders.size(); i++) {
			DefenderHitList* hit = targetDefenders.get(i);
			if (hit != nullptr && hit->getDefender() == defenderObject && (hit->getHit() == HIT || hit->getHit() == BLOCK)) {
				data.getCommand()->applyMovementControlOnHit(attacker, defenderObject->asCreatureObject());
				break;
			}
		}
	}

	if (!court.contains(actor) && (data.getCommand()->isAreaAction() || data.getCommand()->isConeAction())) {
		Reference<SortedVector<ManagedReference<TangibleObject*>>*> areaDefenders = getAreaTargets(attacker, weapon, defenderObject, data);

		while (areaDefenders->size() > 0) {
			int areaDam = 0;

			for (int i = areaDefenders->size() - 1; i >= 0; i--) {
				TangibleObject* tano = areaDefenders->get(i);
				if (tano == attacker || tano == nullptr) {
					areaDefenders->remove(i);
					continue;
				}

				if (!tano->tryWLock()) {
					continue;
				}

				areaDam += doTargetCombatAction(attacker, weapon, areaDefenders->get(i), &targetDefenders, data, &shouldGcwCrackdownTef, &shouldGcwTef, &shouldBhTef);
				areaDefenders->remove(i);

				tano->unlock();
			}

			if (areaDam > 0)
				damage += areaDam;

			attacker->unlock();
			Thread::yield();
			attacker->wlock(true);
		}
	}

	if (damage > 0) {
		attacker->updateLastSuccessfulCombatAction();

		if (attacker->isPlayerCreature() && data.getCommandCRC() != STRING_HASHCODE("attack")) {
			weapon->decay(attacker);
		}

		// Decreases the powerup once per successful attack
		if (!data.isForceAttack()) {
			weapon->decreasePowerupUses(attacker);
		}
	}

	// Broadcast CombatSpam and CombatAction packets now that the attack is complete
	if (damage >= 0) {
		finalCombatSpam(attacker, weapon, targetDefenders, data);
		broadcastCombatAction(attacker, weapon, targetDefenders, data);
	}

	int defenderSize = targetDefenders.size();

	for (int i = defenderSize - 1; i >= 0; i--) {
		DefenderHitList* list = targetDefenders.get(i);

		delete list;
	}

	// Update PvP TEF Duration
	if (shouldGcwCrackdownTef || shouldGcwTef || shouldBhTef) {
		ManagedReference<CreatureObject*> attackingCreature = nullptr;

		if (attacker->isPet()) {
			ManagedReference<PetControlDevice*> controlDevice = attacker->getControlDevice().get().castTo<PetControlDevice*>();

			if (controlDevice != nullptr) {
				ManagedReference<SceneObject*> lastCommander = controlDevice->getLastCommander().get();

				if (lastCommander != nullptr && lastCommander->isCreatureObject()) {
					attackingCreature = lastCommander->asCreatureObject();
				} else {
					attackingCreature = attacker->getLinkedCreature();
				}
			}
		} else {
			attackingCreature = attacker;
		}

		if (attackingCreature != nullptr) {
			PlayerObject* ghost = attackingCreature->getPlayerObject();

			if (ghost != nullptr) {
				Locker olocker(attackingCreature, attacker);
				ghost->updateLastCombatActionTimestamp(shouldGcwCrackdownTef, shouldGcwTef, shouldBhTef);
			}
		}
	}

	if (attacker->isPlayerCreature() && defenderObject->isPlayerCreature()) {
		PlayerObject* ghost = attacker->getPlayerObject();

		if (ghost != nullptr && ghost->isInPvpArea(true)) {
			ghost->updateLastPvpAreaCombatActionTimestamp();
		}
	}

	return damage;
}

/*

	CreO attacker -- doTargetCombatAction

*/

int CombatManager::doTargetCombatAction(CreatureObject* attacker, WeaponObject* weapon, TangibleObject* tano, SortedVector<DefenderHitList*>* targetDefenders, const CreatureAttackData& data, bool* shouldGcwCrackdownTef, bool* shouldGcwTef, bool* shouldBhTef) const {
	if (tano && !TrialOfEight::court().permits(attacker->getObjectID(), tano->getObjectID())) return 0;
    ProfessionEffectContext professionEffects(attacker, data.getCommand());
	if (!SkillManager::instance()->isProfessionCommandAuthorized(attacker, data.getCommand())) return -3;
	int damage = 0;

	Locker clocker(tano, attacker);

	if (!tano->isAttackableBy(attacker)) {
		return -1;
	}

	if (attacker->isPlayerCreature() && tano->isAiAgent() && attacker->getFactionStatus() == FactionStatus::ONLEAVE &&
			attacker->getFaction() != 0 && tano->getFaction() != 0 && attacker->getFaction() != tano->getFaction()) {
		attacker->setFactionStatus(FactionStatus::COVERT);
	}

	if (targetDefenders == nullptr) {
		return -1;
	}

	DefenderHitList* hitList = new DefenderHitList();

	if (hitList == nullptr) {
		return -1;
	}

	// Add DefenderHitList to the targetDefenders Vector and set the defender to that list
	hitList->setDefender(tano);
	targetDefenders->add(hitList);

	if (tano->isCreatureObject()) {
		CreatureObject* defender = tano->asCreatureObject();

		if (defender->getWeapon() == nullptr) {
			return -1;
		}

		handleCityAuthorityBackup(attacker, defender->asAiAgent());
		// Area and cone victims can enter here without going through startCombat.
		reportCriminalAttack(attacker, defender);
		damage = creoTargetCombatAction(attacker, weapon, defender, hitList, data, shouldGcwCrackdownTef, shouldGcwTef, shouldBhTef);
	} else {
		int poolsToDamage = calculatePoolsToDamage(data.getPoolsToDamage());

		damage = applyDamage(attacker, weapon, tano, hitList, poolsToDamage, data);

		// No Accuracy / Defense Calculation for TanO defender. setHit to HIT value.
		hitList->setHit(HIT);

		bool covertOvert = ConfigManager::instance()->useCovertOvertSystem();
		uint32 tanoFaction = tano->getFaction();

		if (covertOvert && attacker->isPlayerCreature() && tanoFaction > 0 && attacker->getFaction() != tanoFaction && attacker->getFactionStatus() >= FactionStatus::COVERT) {
			PlayerObject* ghost = attacker->getPlayerObject();

			if (ghost != nullptr) {
				ghost->updateLastCombatActionTimestamp(false, true, false);
			}
		}
	}

	if (damage > 0 && tano->isAiAgent()) {
		AiAgent* aiAgent = cast<AiAgent*>(tano);
		bool help = false;

		for (int i = 0; i < 9; i += 3) {
			if (aiAgent->getHAM(i) < (aiAgent->getMaxHAM(i) / 2)) {
				help = true;
				break;
			}
		}

		if (help)
			aiAgent->sendReactionChat(attacker, ReactionManager::HELP);
		else
			aiAgent->sendReactionChat(attacker, ReactionManager::HIT);
	}

	if (damage > -1 && attacker->isAiAgent()) {
		AiAgent* aiAgent = cast<AiAgent*>(attacker);
		aiAgent->sendReactionChat(tano, ReactionManager::HITTARGET);
	}

	return damage;
}

/*

	CreO attacker && CreO Defender -- doTargetCombatAction

*/

int CombatManager::creoTargetCombatAction(CreatureObject* attacker, WeaponObject* weapon, CreatureObject* defender, DefenderHitList* targetHitList, const CreatureAttackData& data, bool* shouldGcwCrackdownTef, bool* shouldGcwTef, bool* shouldBhTef) const {
	if (!SkillManager::instance()->isProfessionCommandAuthorized(attacker, data.getCommand())) return -3;
	if (targetHitList == nullptr) {
		return 0;
	}

	if (defender->isEntertaining()) {
		defender->stopEntertaining();
	}

	int hitVal = HIT;
	uint8 hitLocation = 0;

	float damageMultiplier = data.getDamageMultiplier();

	int damage = 0;

	if (damageMultiplier != 0) {
		damage = calculateDamage(attacker, weapon, defender, data) * damageMultiplier;
		targetHitList->setInitialDamage(damage);
	}

	damageMultiplier = 1.0f;

	if (!data.isStateOnlyAttack()) {
		hitVal = getHitChance(attacker, defender, weapon, data, damage, data.getAccuracyBonus() + attacker->getSkillMod(data.getCommand()->getAccuracySkillMod()));
	}

	switch (hitVal) {
	case MISS:
		doMiss(attacker, weapon, defender, data, damage);
		damageMultiplier = 0.0f;
		break;
	case BLOCK:
		doBlock(attacker, weapon, defender, damage);
		damageMultiplier = 0.5f;
		break;
	case DODGE:
		doDodge(attacker, weapon, defender, damage);
		damageMultiplier = 0.0f;
		break;
	case COUNTER: {
		doCounterAttack(attacker, weapon, defender, damage);
		if (!defender->hasState(CreatureState::PEACE))
			defender->executeObjectControllerAction(STRING_HASHCODE("attack"), attacker->getObjectID(), "");
		damageMultiplier = 0.0f;
		break;
	}
	case RICOCHET:
		damageMultiplier = 0.0f;
		break;
	default:
		break;
	}

	// If it's a state only attack (intimidate, warcry, wookiee roar) don't apply dots or break combat delays
	if (!data.isStateOnlyAttack() && hitVal != MISS) {
		if (defender->hasAttackDelay()) {
			defender->removeAttackDelay();
		}

		if (damageMultiplier != 0 && damage != 0) {
			int poolsToDamage = calculatePoolsToDamage(data.getPoolsToDamage());
			// TODO: animations are probably determined by which pools are damaged (high, mid, low, combos, etc)
			int unmitDamage = damage;

			damage = applyDamage(attacker, weapon, defender, targetHitList, damage, damageMultiplier, poolsToDamage, hitLocation, data);

			if (defender->isDead() || defender->isIncapacitated()) {
				// This broadcasts the dead or incapacitated postures immediately
				defender->updatePostures(true);
			} else {
				applyDots(attacker, defender, data, damage, unmitDamage, poolsToDamage);

				// Prevents weapon dots from applying with offensive Force powers
				if (!data.isForceAttack()) {
					applyWeaponDots(attacker, defender, weapon);
				}
			}
		}
	}

	if (hitVal != MISS) {
		checkForTefs(attacker, defender, shouldGcwCrackdownTef, shouldGcwTef, shouldBhTef);
	}

	// Set DefenderHitList values to be used for CombatSpam and CombatAction broadcasts
	targetHitList->setHit(hitVal);
	targetHitList->setDamageMultiplier(damageMultiplier);
	targetHitList->setHitLocation(hitLocation);

	return damage;
}

/*
	TanO attacker -- doCombatAction

*/

int CombatManager::doCombatAction(TangibleObject* attacker, WeaponObject* weapon, TangibleObject* defender, const CombatQueueCommand* command) const {
	if (attacker == nullptr || defender == nullptr) return -3;
	if (attacker->isCreatureObject() && !SkillManager::instance()->isProfessionCommandAuthorized(attacker->asCreatureObject(), command)) return -3;
	if (command == nullptr)
		return -3;

	const CreatureAttackData data = CreatureAttackData("", command, defender->getObjectID());
	int damage = 0;

	SortedVector<DefenderHitList*> targetDefenders;

	if (weapon != nullptr) {
		damage = doTargetCombatAction(attacker, weapon, defender, &targetDefenders, data);

		if (data.getCommand()->isAreaAction() || data.getCommand()->isConeAction()) {
			Reference<SortedVector<ManagedReference<TangibleObject*>>*> areaDefenders = getAreaTargets(attacker, weapon, defender, data);

			for (int i = 0; i < areaDefenders->size(); i++) {
				damage += doTargetCombatAction(attacker, weapon, areaDefenders->get(i), &targetDefenders, data);
			}
		}
	}

	// Send out CombatSpam broadcast now that attack is complete. TanO attackers CombatAction packets are sent out in tanoTargetCombatAction
	finalCombatSpam(attacker, weapon, targetDefenders, data);

	int defenderSize = targetDefenders.size();

	for (int i = defenderSize - 1; i >= 0; i--) {
		DefenderHitList* list = targetDefenders.get(i);

		delete list;
	}

	return damage;
}

/*

	TanO attacker -- doTargetCombatAction

*/

int CombatManager::doTargetCombatAction(TangibleObject* attacker, WeaponObject* weapon, TangibleObject* tano, SortedVector<DefenderHitList*>* targetDefenders, const CreatureAttackData& data) const {
	if (tano && !TrialOfEight::court().permits(attacker->getObjectID(), tano->getObjectID())) return 0;
    ProfessionEffectContext professionEffects(attacker == nullptr || !attacker->isCreatureObject() ? nullptr : attacker->asCreatureObject(), data.getCommand());
	if (attacker == nullptr || tano == nullptr) return -3;
	if (attacker->isCreatureObject() && !SkillManager::instance()->isProfessionCommandAuthorized(attacker->asCreatureObject(), data.getCommand())) return -3;
	int damage = 0;

	Locker clocker(tano, attacker);

	DefenderHitList* hitList = new DefenderHitList();

	if (hitList == nullptr) {
		return 0;
	}

	// Create DefenderHitList for the defender and add it to targetDefenders Vector
	targetDefenders->add(hitList);
	hitList->setDefender(tano);

	if (tano->isCreatureObject()) {
		CreatureObject* defenderObject = tano->asCreatureObject();

		if (defenderObject->getWeapon() != nullptr) {
			damage = tanoTargetCombatAction(attacker, weapon, defenderObject, hitList, data);
		}
	} else {
		// TODO: Implement TanO vs TanO damage -- This currently has no use
	}

	return damage;
}

/*

	TanO attacker && CreO Defender -- doTargetCombatAction

*/

int CombatManager::tanoTargetCombatAction(TangibleObject* attacker, WeaponObject* weapon, CreatureObject* defenderObject, DefenderHitList* targetHitList, const CreatureAttackData& data) const {
	if (defenderObject == nullptr || !defenderObject->isAttackableBy(attacker))
		return 0;

	if (defenderObject->isEntertaining()) {
		defenderObject->stopEntertaining();
	}

	float damageMultiplier = data.getDamageMultiplier();

	int damage = 0;

	if (damageMultiplier != 0) {
		damage = calculateDamage(attacker, weapon, defenderObject, data) * damageMultiplier;
	}

	damageMultiplier = 1.0f;
	int hitVal = getHitChance(attacker, defenderObject, weapon, data, damage, data.getAccuracyBonus());

	uint8 hitLocation = 0;

	switch (hitVal) {
	case MISS:
		doMiss(attacker, weapon, defenderObject, data, damage);
		damageMultiplier = 0.0f;
		break;
	case HIT:
		break;
	case BLOCK:
		doBlock(attacker, weapon, defenderObject, damage);
		damageMultiplier = 0.5f;
		break;
	case DODGE:
		doDodge(attacker, weapon, defenderObject, damage);
		damageMultiplier = 0.0f;
		break;
	case COUNTER:
		doCounterAttack(attacker, weapon, defenderObject, damage);
		if (!defenderObject->hasState(CreatureState::PEACE)) {
			defenderObject->executeObjectControllerAction(STRING_HASHCODE("attack"), attacker->getObjectID(), "");
		}
		damageMultiplier = 0.0f;
		break;
	case RICOCHET:
		damageMultiplier = 0.0f;
		break;
	default:
		break;
	}

	if (hitVal != MISS) {
		int poolsToDamage = calculatePoolsToDamage(data.getPoolsToDamage());

		if (poolsToDamage == 0) {
			return 0;
		}

		if (defenderObject->hasAttackDelay()) {
			defenderObject->removeAttackDelay();
		}

		if (damageMultiplier != 0 && damage != 0) {
			damage = applyDamage(attacker, weapon, defenderObject, targetHitList, damage, damageMultiplier, poolsToDamage, hitLocation, data);
		}

		if (defenderObject->isDead() || defenderObject->isIncapacitated()) {
			// This broadcasts the dead or incapacitated postures immediately
			defenderObject->updatePostures(true);
		}
	} else {
		damage = 0;
	}

	defenderObject->updatePostures(false);

	// Set DefenderHitList values to be used for CombatSpam broadcasts
	targetHitList->setHit(hitVal);
	targetHitList->setInitialDamage(damage);
	targetHitList->setDamageMultiplier(damageMultiplier);
	targetHitList->setHitLocation(hitLocation);

	uint32 animationCRC = data.getCommand()->getAnimation(attacker, defenderObject, weapon, hitLocation, damage).hashCode();

	CombatAction* combatAction = new CombatAction(attacker, defenderObject, animationCRC, hitVal, CombatManager::DEFAULTTRAIL);
	attacker->broadcastMessage(combatAction, true);

	return damage;
}

/*
	Broadcast CombatAction Packets
	-- Handles Animations

*/

void CombatManager::broadcastCombatAction(CreatureObject* attacker, WeaponObject* weapon, SortedVector<DefenderHitList*> targetDefenders, const CreatureAttackData& data) const {
	if (attacker == nullptr) {
		return;
	}

	String effect = "";
	DefenderHitList* hitList = targetDefenders.get(0);

	if (hitList != nullptr && weapon != nullptr) {
		TangibleObject* defenderObject = hitList->getDefender();

		if (defenderObject != nullptr) {
			uint32 animationCRC = 0;
			auto combatCommand = data.getCommand();

			if (combatCommand != nullptr) {
				const String& animation = combatCommand->getAnimation(attacker, defenderObject, weapon, hitList->getHitLocation(), hitList->getInitialDamage());

				if (!animation.isEmpty()) {
					animationCRC = animation.hashCode();
				}

				effect = combatCommand->getEffectString();
			}

			if (animationCRC > 0) {
				uint64 weaponID = weapon->getObjectID();

				auto combatAction = new CombatAction(attacker, targetDefenders, animationCRC, data.getTrails(), weaponID);

				if (combatAction != nullptr) {
					attacker->broadcastMessage(combatAction, true);
				}
			} else {
				attacker->error() << "animationCRC is 0 for " << data.getCommandName();
			}
		}
	}

	if (data.changesAttackerPosture()) {
		attacker->updatePostures(false);
	}

	if (!effect.isEmpty()) {
		attacker->playEffect(effect);
	}
}

void CombatManager::finalCombatSpam(TangibleObject* attacker, WeaponObject* weapon, SortedVector<DefenderHitList*> targetDefenders, const CreatureAttackData& data) const {
	if (attacker == nullptr) {
		return;
	}

	Zone* zone = attacker->getZone();

	if (zone == nullptr) {
		return;
	}


	for (int i = 0; i < targetDefenders.size(); ++i) {
		DefenderHitList* hitList = targetDefenders.get(i);

		if (hitList == nullptr) {
			continue;
		}

		TangibleObject* defender = hitList->getDefender();

		// Combat Spam
		if (defender != nullptr) {
			Locker defLock(defender, attacker);

			int jediMitigation = hitList->getJediMitigation();
			int foodMit = hitList->getFoodMitigation();
			int broadcastDamage = hitList->getInitialDamage() - jediMitigation - foodMit;
			int hit = hitList->getHit();

			// Initial attack combat spam
			if (!data.isStateOnlyAttack()) {
				if (hit == RICOCHET || hit == DODGE) {
					data.getCommand()->sendAttackCombatSpam(attacker, defender, hit, hitList->getInitialDamage(), data);
				} else {
					data.getCommand()->sendAttackCombatSpam(attacker, defender, hit, broadcastDamage, data);
				}
			}

			if (defender->isCreatureObject()) {
				CreatureObject* defenderCreo = defender->asCreatureObject();

				// Mitigation Combat spam
				if (defenderCreo != nullptr) {
					int feedbackDmg = hitList->getForceFeedback();
					int forceAbsorb = hitList->getForceAbsorb();
					int psgDmgAbsorbed = hitList->getPsgMitigation();
					int armorDmgAbsorbed = hitList->getArmorMitigation();

					if (jediMitigation > 0 && !data.isForceAttack()) {
						sendMitigationCombatSpam(defenderCreo, nullptr, jediMitigation, FORCEARMOR);
					} else if (jediMitigation > 0) {
						sendMitigationCombatSpam(defenderCreo, nullptr, jediMitigation, FORCESHIELD);
					}

					if (feedbackDmg > 0) {
						broadcastCombatSpam(defender, attacker, nullptr, feedbackDmg, "cbt_spam", "forcefeedback_hit", 1);
					}

					if (forceAbsorb > 0) {
						sendMitigationCombatSpam(defenderCreo, nullptr, forceAbsorb, FORCEABSORB);
					}

					ManagedReference<ArmorObject*> psg = getPSGArmor(defenderCreo);

					if (psgDmgAbsorbed > 0) {
						sendMitigationCombatSpam(defenderCreo, psg, psgDmgAbsorbed, PSG);
					}

					ManagedReference<ArmorObject*> armor = nullptr;
					armor = getArmorObject(defenderCreo, hitList->getHitLocation());

					if (armor != nullptr && armorDmgAbsorbed > 0) {
						sendMitigationCombatSpam(defenderCreo, armor, armorDmgAbsorbed, ARMOR);
					}

					if (!defenderCreo->isIncapacitated() && !defenderCreo->isDead()) {
						if (attacker->isCreatureObject() && hit == HIT) {
							applyStates(attacker->asCreatureObject(), defenderCreo, hitList, data);
						}

						woundCreatureTarget(defenderCreo, weapon, hitList->getPoolsToWound());
					}

					if (foodMit > 0) {
						sendMitigationCombatSpam(defenderCreo, weapon, foodMit, FOOD);
					}
				}
			}
		}
	}
}

// broadcast CombatSpam packets
void CombatManager::broadcastCombatSpam(TangibleObject* attacker, TangibleObject* defender, TangibleObject* item, int damage, const String& file, const String& stringName, byte color) const {
	if (attacker == nullptr)
		return;

	Zone* zone = attacker->getZone();

	if (zone == nullptr)
		return;

	CloseObjectsVector* vec = (CloseObjectsVector*)attacker->getCloseObjects();
	SortedVector<TreeEntry*> closeObjects;

	if (vec != nullptr) {
		closeObjects.removeAll(vec->size(), 10);
		vec->safeCopyReceiversTo(closeObjects, CloseObjectsVector::PLAYERTYPE);
	} else {
#ifdef COV_DEBUG
		info("Null closeobjects vector in CombatManager::broadcastCombatSpam", true);
#endif
		zone->getInRangeObjects(attacker->getWorldPositionX(), attacker->getWorldPositionZ(), attacker->getWorldPositionY(), COMBAT_SPAM_RANGE, &closeObjects, true);
	}

	for (int i = 0; i < closeObjects.size(); ++i) {
		SceneObject* object = static_cast<SceneObject*>(closeObjects.get(i));

		if (object->isPlayerCreature() && attacker->isInRange(object, COMBAT_SPAM_RANGE)) {
			CreatureObject* receiver = static_cast<CreatureObject*>(object);
			CombatSpam* spam = new CombatSpam(attacker, defender, receiver, item, damage, file, stringName, color);
			receiver->sendMessage(spam);
		}
	}
}

void CombatManager::sendMitigationCombatSpam(CreatureObject* defender, TangibleObject* item, uint32 damage, int type) const {
	if (defender == nullptr || !defender->isPlayerCreature())
		return;

	int color = 0; // text color
	String file = "";
	String stringName = "";

	switch (type) {
	case PSG:
		color = 1; // green, confirmed
		file = "cbt_spam";
		stringName = "shield_damaged";
		break;
	case FORCESHIELD:
		color = 1; // green, unconfirmed
		file = "cbt_spam";
		stringName = "forceshield_hit";
		item = nullptr;
		break;
	case FORCEFEEDBACK:
		color = 2; // red, confirmed
		file = "cbt_spam";
		stringName = "forcefeedback_hit";
		item = nullptr;
		break;
	case FORCEABSORB:
		color = 0; // white, unconfirmed
		file = "cbt_spam";
		stringName = "forceabsorb_hit";
		item = nullptr;
		break;
	case FORCEARMOR:
		color = 1; // green, confirmed
		file = "cbt_spam";
		stringName = "forcearmor_hit";
		item = nullptr;
		break;
	case ARMOR:
		color = 1; // green, confirmed
		file = "cbt_spam";
		stringName = "armor_damaged";
		break;
	case FOOD:
		color = 0; // white, confirmed
		file = "combat_effects";
		stringName = "mitigate_damage";
		item = nullptr;
		break;
	default:
		break;
	}

	CombatSpam* spam = new CombatSpam(defender, nullptr, defender, item, damage, file, stringName, color);
	defender->sendMessage(spam);
}

/*
*
*	Other Combat Functions Below
*
*/

// Get Attackers Area Targets
Reference<SortedVector<ManagedReference<TangibleObject*>>*> CombatManager::getAreaTargets(TangibleObject* attacker, WeaponObject* weapon, TangibleObject* defenderObject, const CreatureAttackData& data) const {
	Vector3 attackerPos = attacker->getPosition();
	Vector3 defenderPos = defenderObject->getPosition();

	float dx = defenderPos.getX() - attackerPos.getX();
	float dy = defenderPos.getY() - attackerPos.getY();

	Reference<SortedVector<ManagedReference<TangibleObject*>>*> defenders = new SortedVector<ManagedReference<TangibleObject*>>();

	Zone* zone = attacker->getZone();

	if (zone == nullptr)
		return defenders;

	PlayerManager* playerManager = zone->getZoneServer()->getPlayerManager();

	int damage = 0;

	int areaRange = data.getAreaRange();
	int range = areaRange;

	if (data.getCommand()->isConeAction()) {
		int coneRange = data.getConeRange();

		if (coneRange > -1) {
			range = coneRange;
		} else {
			range = data.getRange();
		}
	}

	bool thrownWeapon = false;
	bool heavyWeapon = false;

	if (weapon != nullptr) {
		thrownWeapon = weapon->isThrownWeapon();
		heavyWeapon = weapon->isHeavyWeapon();

		if (range < 0) {
			range = weapon->getMaxRange();
		}

		if (data.isSplashDamage())
			range += data.getRange();

		if (thrownWeapon || heavyWeapon)
			range = weapon->getMaxRange() + areaRange;
	}

	if (range < 0)
		return defenders;

	try {
		// zone->rlock();

		CloseObjectsVector* vec = (CloseObjectsVector*)attacker->getCloseObjects();

		SortedVector<TreeEntry*> closeObjects;

		if (vec != nullptr) {
			closeObjects.removeAll(vec->size(), 10);
			vec->safeCopyTo(closeObjects);
		} else {
#ifdef COV_DEBUG
			attacker->info("Null closeobjects vector in CombatManager::getAreaTargets", true);
#endif
			zone->getInRangeObjects(attackerPos.getX(), 0, attackerPos.getY(), 128, &closeObjects, true);
		}

		for (int i = 0; i < closeObjects.size(); ++i) {
			SceneObject* object = static_cast<SceneObject*>(closeObjects.get(i));

			TangibleObject* tano = object->asTangibleObject();

			if (tano == nullptr) {
				continue;
			}

			if (tano == attacker || tano == defenderObject) {
				// error("object is attacker");
				continue;
			}

			if (!tano->isAttackableBy(attacker)) {
				// error("object is not attackable");
				continue;
			}

			uint64 tarParentID = object->getParentID();

			if (attacker->isPlayerCreature() && tarParentID != 0 && attacker->getParentID() != tarParentID) {
				Reference<CellObject*> targetCell = tano->getParent().get().castTo<CellObject*>();
				CreatureObject* attackerCreO = attacker->asCreatureObject();

				if (attackerCreO != nullptr && targetCell != nullptr) {
					ManagedReference<SceneObject*> parentSceneObject = targetCell->getParent().get();

					if (parentSceneObject != nullptr) {
						BuildingObject* building = parentSceneObject->asBuildingObject();

						if (building != nullptr && !building->isAllowedEntry(attackerCreO)) {
							continue;
						}
					}

					const ContainerPermissions* perms = targetCell->getContainerPermissions();

					// This portion of the check is specific for locked dungeons doors since they do not inherit perms from parent
					if (!perms->hasInheritPermissionsFromParent() && (attacker->getRootParent() == tano->getRootParent())) {
						if (!targetCell->checkContainerPermission(attackerCreO, ContainerPermissions::WALKIN)) {
							continue;
						}
					}
				}
			}

			float attackerRadiusSq = attacker->getTemplateRadius() * attacker->getTemplateRadius();
			float tanoRadiusSq = tano->getTemplateRadius() * tano->getTemplateRadius();

			if ((attacker->getWorldPosition().squaredDistanceTo(tano->getWorldPosition()) - attackerRadiusSq - tanoRadiusSq) > (range * range)) {
				// error("not in range " + String::valueOf(range));
				continue;
			}

			if ((data.isSplashDamage() || thrownWeapon || heavyWeapon) && (defenderObject->getWorldPosition().squaredDistanceTo(tano->getWorldPosition()) - tanoRadiusSq > (areaRange * areaRange)))
				continue;

			CreatureObject* creo = tano->asCreatureObject();

			if (creo != nullptr && creo->isFeigningDeath() == false && creo->isIncapacitated()) {
				// error("object is incapacitated");
				continue;
			}

			if (data.getCommand()->isConeAction() && !checkConeAngle(tano, data.getConeAngle(), attackerPos.getX(), attackerPos.getY(), dx, dy)) {
				// error("object is not in cone angle");
				continue;
			}

			// zone->runlock();

			try {
				if (!thrownWeapon && !data.isSplashDamage() && !heavyWeapon) {
					if (CollisionManager::checkLineOfSight(object, attacker)) {
						defenders->put(tano);
						attacker->addDefender(tano);
					}
				} else {
					if (CollisionManager::checkLineOfSight(object, defenderObject)) {
						defenders->put(tano);
						attacker->addDefender(tano);
					}
				}
			} catch (Exception& e) {
				error(e.getMessage());
			} catch (...) {
				// zone->rlock();

				throw;
			}

			//			zone->rlock();
		}

		//		zone->runlock();
	} catch (...) {
		//		zone->runlock();

		throw;
	}

	return defenders;
}

/*
	Damage
*/

// Calculate Damage - CreO attacker & CreO defender
float CombatManager::calculateDamage(CreatureObject* attacker, WeaponObject* weapon, CreatureObject* defender, const CreatureAttackData& data) const {
	float damage = 0;
	int diff = 0;

	if (data.getMinDamage() > 0 && data.getMaxDamage() > 0) { // this is a special attack (force, etc)
		float minDmg = data.getMinDamage();
		float maxDmg = data.getMaxDamage();

		if (data.isForceAttack() && attacker->isPlayerCreature())
			getFrsModifiedForceAttackDamage(attacker, minDmg, maxDmg, data);

		float mod = attacker->isAiAgent() ? cast<AiAgent*>(attacker)->getSpecialDamageMult() : 1.f;
		damage = minDmg * mod;
		diff = (maxDmg * mod) - damage;
	} else {
		diff = calculateDamageRange(attacker, defender, weapon);
		float minDamage = weapon->getMinDamage();

		if (attacker->isPlayerCreature() && !weapon->isCertifiedFor(attacker))
			minDamage = 5;

		damage = minDamage;
	}

	if (diff > 0)
		damage += System::random(diff);

	damage = applyDamageModifiers(attacker, weapon, damage, data);

	damage += defender->getSkillMod("private_damage_susceptibility");

	if (attacker->isPlayerCreature()) {
		if (data.isForceAttack() && !defender->isPlayerCreature())
			damage *= 2 + System::random(1);
		else if (!data.isForceAttack())
			damage *= 1.5;
	}

	if (!data.isForceAttack() && weapon->getAttackType() == SharedWeaponObjectTemplate::MELEEATTACK)
		damage *= 1.25;

	if (defender->isKnockedDown()) {
		damage *= 1.5f;
	} else if (data.isForceAttack() && data.getCommandName().hashCode() == STRING_HASHCODE("forcechoke")) {
		if (defender->isProne())
			damage *= 1.5f;
		else if (defender->isKneeling())
			damage *= 1.25f;
	}

	// Toughness reduction
	if (data.isForceAttack())
		damage = getDefenderToughnessModifier(defender, SharedWeaponObjectTemplate::FORCEATTACK, data.getDamageType(), damage);
	else
		damage = getDefenderToughnessModifier(defender, weapon->getAttackType(), weapon->getDamageType(), damage);

	// Force Defense skillmod damage reduction
	if (data.isForceAttack()) {
		int forceDefense = defender->getSkillMod("force_defense");

		if (forceDefense > 0)
			damage *= 1.f / (1.f + ((float)forceDefense / 100.f));
	}

	// PvP Damage Reduction.
	if (attacker->isPlayerCreature() && defender->isPlayerCreature() && !data.isForceAttack())
		damage *= 0.25;

	if (damage < 1)
		damage = 1;

	debug() << "damage to be dealt is " << damage;

	return damage;
}

// Calculate Damage - Creo Attacker & Tano Defender
float CombatManager::calculateDamage(CreatureObject* attacker, WeaponObject* weapon, TangibleObject* defender, const CreatureAttackData& data) const {
	float damage = 0;
	int diff = 0;

	if (data.getMinDamage() > 0 && data.getMaxDamage() > 0) { // this is a special attack (force, etc)
		float minDmg = data.getMinDamage();
		float maxDmg = data.getMaxDamage();

		if (data.isForceAttack() && attacker->isPlayerCreature())
			getFrsModifiedForceAttackDamage(attacker, minDmg, maxDmg, data);

		float mod = attacker->isAiAgent() ? cast<AiAgent*>(attacker)->getSpecialDamageMult() : 1.f;
		damage = minDmg * mod;
		diff = (maxDmg * mod) - damage;
	} else {
		float minDamage = weapon->getMinDamage(), maxDamage = weapon->getMaxDamage();

		if (attacker->isPlayerCreature() && !weapon->isCertifiedFor(attacker)) {
			minDamage = 5.f;
			maxDamage = 10.f;
		}

		damage = minDamage;
		diff = maxDamage - minDamage;
	}

	if (diff > 0)
		damage += System::random(diff);

	damage = applyDamageModifiers(attacker, weapon, damage, data);

	if (attacker->isPlayerCreature())
		damage *= 1.5;

	if (!data.isForceAttack() && weapon->getAttackType() == SharedWeaponObjectTemplate::MELEEATTACK)
		damage *= 1.25;

	debug() << "damage to be dealt is " << damage;

	ManagedReference<LairObserver*> lairObserver = nullptr;
	SortedVector<ManagedReference<Observer*>> observers = defender->getObservers(ObserverEventType::OBJECTDESTRUCTION);

	for (int i = 0; i < observers.size(); i++) {
		lairObserver = cast<LairObserver*>(observers.get(i).get());
		if (lairObserver != nullptr)
			break;
	}

	if (lairObserver && lairObserver->getSpawnNumber() > 2)
		damage *= 3.5;

	return damage;
}

// Calculate Damage - TanO attacker & CreO defender
float CombatManager::calculateDamage(TangibleObject* attacker, WeaponObject* weapon, CreatureObject* defender, const CreatureAttackData& data) const {
	float damage = 0;

	int diff = calculateDamageRange(attacker, defender, weapon);
	float minDamage = weapon->getMinDamage();

	if (diff > 0)
		damage = System::random(diff) + (int)minDamage;

	damage += defender->getSkillMod("private_damage_susceptibility");

	if (defender->isKnockedDown())
		damage *= 1.5f;

	// Toughness reduction
	damage = getDefenderToughnessModifier(defender, weapon->getAttackType(), weapon->getDamageType(), damage);

	return damage;
}

int CombatManager::calculateDamageRange(TangibleObject* attacker, CreatureObject* defender, WeaponObject* weapon) const {
	int attackType = weapon->getAttackType();
	int damageMitigation = 0;
	float minDamage = weapon->getMinDamage(), maxDamage = weapon->getMaxDamage();

	// restrict damage if a player is not certified (don't worry about mobs)
	if (attacker->isPlayerCreature() && !weapon->isCertifiedFor(cast<CreatureObject*>(attacker))) {
		minDamage = 5;
		maxDamage = 10;
	}

	debug() << "attacker base damage is " << minDamage << "-" << maxDamage;

	PlayerObject* defenderGhost = defender->getPlayerObject();

	// this is for damage mitigation
	if (defenderGhost != nullptr) {
		String mitString;
		switch (attackType) {
		case SharedWeaponObjectTemplate::MELEEATTACK:
			mitString = "melee_damage_mitigation_";
			break;
		case SharedWeaponObjectTemplate::RANGEDATTACK:
			mitString = "ranged_damage_mitigation_";
			break;
		default:
			break;
		}

		for (int i = 3; i > 0; i--) {
			if (defenderGhost->hasAbility(mitString + i)) {
				damageMitigation = i;
				break;
			}
		}

		if (damageMitigation > 0)
			maxDamage = minDamage + (maxDamage - minDamage) * (1 - (0.2 * damageMitigation));
	}

	float range = maxDamage - minDamage;

	debug() << "attacker weapon damage mod is " << maxDamage;

	return range < 0 ? 0 : (int)range;
}

float CombatManager::applyDamageModifiers(CreatureObject* attacker, WeaponObject* weapon, float damage, const CreatureAttackData& data) const {
	if (!data.isForceAttack()) {
		const auto weaponDamageMods = weapon->getDamageModifiers();

		for (int i = 0; i < weaponDamageMods->size(); ++i) {
			damage += attacker->getSkillMod(weaponDamageMods->get(i));
		}

		int attackType = weapon->getAttackType();

		if (attackType == SharedWeaponObjectTemplate::MELEEATTACK) // Berserk Bonus
			damage += attacker->getSkillMod("private_melee_damage_bonus");
		if (attackType == SharedWeaponObjectTemplate::RANGEDATTACK)
			damage += attacker->getSkillMod("private_ranged_damage_bonus");
	}

	damage += attacker->getSkillMod("private_damage_bonus");

	int damageMultiplier = attacker->getSkillMod("private_damage_multiplier");

	if (damageMultiplier != 0)
		damage *= damageMultiplier;

	int damageDivisor = attacker->getSkillMod("private_damage_divisor");

	if (damageDivisor != 0)
		damage /= damageDivisor;

	// States Damage Reduction
	float intimidateMod = attacker->getSkillMod("private_damage_divisor_intimidate");
	float stunMod = attacker->getSkillMod("private_damage_divisor_stun");
	float preDamage = damage;

#ifdef DEBUG_STATE_REDUCTION
	info(true) << "\n\nTotal Before Damage: " <<  damage << " Intimidate Mod: " << intimidateMod << " Stun Mod: " << stunMod;
#endif // DEBUG_STATE_REDUCTION

	if (intimidateMod > 0) {
		damage -= (preDamage * (intimidateMod / 100.f));
	}

#ifdef DEBUG_STATE_REDUCTION
	StringBuffer intimMsg;
	intimMsg << (((preDamage * (intimidateMod / 100.f)) / preDamage) * 100.f);

	info(true) << "Damage After Intimidate: " << damage << " Intimidate Reduction: " << ((intimidateMod > 0) ? intimMsg.toString() : "0") << "%";
#endif // DEBUG_STATE_REDUCTION

	if (stunMod > 0) {
		damage -= (preDamage * (stunMod / 100.f));
	}

#ifdef DEBUG_STATE_REDUCTION
	StringBuffer stunMsg;
	stunMsg << (((preDamage * (stunMod / 100.f)) / preDamage) * 100.f);

	info(true) << "Damage After Stun: " << damage << " Stun Reduction: " << ((stunMod > 0) ? stunMsg.toString() : "0") << "%\n\n";
#endif // DEBUG_STATE_REDUCTION

	return damage;
}

void CombatManager::getFrsModifiedForceAttackDamage(CreatureObject* attacker, float& minDmg, float& maxDmg, const CreatureAttackData& data) const {
	ManagedReference<PlayerObject*> ghost = attacker->getPlayerObject();

	if (ghost == nullptr)
		return;

	FrsData* playerData = ghost->getFrsData();
	int councilType = playerData->getCouncilType();

	float minMod = 0, maxMod = 0;
	int powerModifier = 0;

	if (councilType == FrsManager::COUNCIL_LIGHT) {
		powerModifier = attacker->getSkillMod("force_power_light");
		minMod = data.getFrsLightMinDamageModifier();
		maxMod = data.getFrsLightMaxDamageModifier();
	} else if (councilType == FrsManager::COUNCIL_DARK) {
		powerModifier = attacker->getSkillMod("force_power_dark");
		minMod = data.getFrsDarkMinDamageModifier();
		maxMod = data.getFrsDarkMaxDamageModifier();
	}

	if (powerModifier > 0) {
		if (minMod > 0)
			minDmg += (int)((powerModifier * minMod) + 0.5);

		if (maxMod > 0)
			maxDmg += (int)((powerModifier * maxMod) + 0.5);
	}
}

int CombatManager::calculatePoolsToDamage(int poolsToDamage) const {
	if (poolsToDamage & RANDOM) {
		poolsToDamage = HEALTH;
	}

	return poolsToDamage;
}

int CombatManager::applyDamage(TangibleObject* attacker, WeaponObject* weapon, CreatureObject* defender, DefenderHitList* defenderHitList, int damage, float damageMultiplier, int poolsToDamage, uint8& hitLocation, const CreatureAttackData& data) const {
	if (poolsToDamage == 0 || damageMultiplier == 0 || defenderHitList == nullptr || weapon == nullptr) {
		return 0;
	}

	float ratio = weapon->getWoundsRatio();
	float healthDamage = 0.f, actionDamage = 0.f, mindDamage = 0.f;

	if (defender->isInvulnerable()) {
		return 0;
	}

	String xpType;
	if (data.isForceAttack()) {
		xpType = "jedi_general";
	} else if (attacker->isPet()) {
		xpType = "creaturehandler";
	} else {
		xpType = weapon->getXpType();
	}

	bool healthDamaged = (!!(poolsToDamage & HEALTH) && data.getHealthDamageMultiplier() > 0.0f);
	bool actionDamaged = (!!(poolsToDamage & ACTION) && data.getActionDamageMultiplier() > 0.0f);
	bool mindDamaged = (!!(poolsToDamage & MIND) && data.getMindDamageMultiplier() > 0.0f);

	const int healthBefore = defender->isPlayerCreature() && defender->hasBuff(Inspiration::BUFF_CRC)
			? defender->getHAM(CreatureAttribute::HEALTH) : 0;

	int numberOfPoolsDamaged = (healthDamaged ? 1 : 0) + (actionDamaged ? 1 : 0) + (mindDamaged ? 1 : 0);
	Vector<int> poolsToWound;

#ifdef DEBUG_SPILL_DAMAGE
	StringBuffer spillOverDebug;
	spillOverDebug << " ========== Spill Over Debug ==========\n";
#endif

	int numSpillOverPools = 3 - numberOfPoolsDamaged;

	float spillMultPerPool = (0.0834f * numSpillOverPools) / Math::max(numberOfPoolsDamaged, 1);
	int totalSpillOver = 0; // Accumulate our total spill damage

#ifdef DEBUG_SPILL_DAMAGE
	spillOverDebug << " Number of Spill Over Pools: " << numSpillOverPools << "\n";
	spillOverDebug << " Spill Over Multiplier: " << spillMultPerPool << "\n";
#endif

	// from screenshots, it appears that food mitigation and armor mitigation were independently calculated
	// and then added together.
	int foodBonus = defender->getSkillMod("mitigate_damage");
	foodBonus > 100 ? foodBonus = 100 : foodBonus;

	int totalFoodMit = 0;
	float logDamage = 0.f;

	if (healthDamaged) {
		static const uint8 bodyLocations[] = {HIT_BODY, HIT_BODY, HIT_LARM, HIT_RARM};
		hitLocation = bodyLocations[System::random(3)];

		float damageMultiplied = damage * data.getHealthDamageMultiplier();

		logDamage += damageMultiplied;
		healthDamage = getArmorReduction(attacker, weapon, defender, defenderHitList, damageMultiplied, hitLocation, data) * damageMultiplier;

		int foodMitigation = 0;

		if (foodBonus > 0) {
			foodMitigation = (int)(healthDamage * foodBonus / 100.f);
		}

		healthDamage -= foodMitigation;
		totalFoodMit += foodMitigation;

#ifdef DEBUG_SPILL_DAMAGE
		spillOverDebug << " Non-Spill Health Damaged: " << healthDamage << "\n";
#endif

		int spilledDamage = (int)(healthDamage * spillMultPerPool); // Cut our damage by the spill percentage
		healthDamage -= spilledDamage;								// subtract spill damage from total damage
		totalSpillOver += spilledDamage;							// accumulate spill damage

#ifdef DEBUG_SPILL_DAMAGE
		spillOverDebug << " Health Spill Over Amount: " << spilledDamage << "\n";
#endif

		defender->inflictDamage(attacker, CreatureAttribute::HEALTH, (int)healthDamage, true, xpType, true, true);

		poolsToWound.add(CreatureAttribute::HEALTH);
	}

	if (actionDamaged) {
		static const uint8 legLocations[] = {HIT_LLEG, HIT_RLEG};
		hitLocation = legLocations[System::random(1)];

		float damageMultiplied = damage * data.getActionDamageMultiplier();

		logDamage += damageMultiplied;
		actionDamage = getArmorReduction(attacker, weapon, defender, defenderHitList, damageMultiplied, hitLocation, data) * damageMultiplier;

		int foodMitigation = 0;

		if (foodBonus > 0) {
			foodMitigation = (int)(actionDamage * foodBonus / 100.f);
		}

		actionDamage -= foodMitigation;
		totalFoodMit += foodMitigation;

#ifdef DEBUG_SPILL_DAMAGE
		spillOverDebug << " Non-Spill Action Damaged: " << actionDamage << "\n";
#endif

		int spilledDamage = (int)(actionDamage * spillMultPerPool);
		actionDamage -= spilledDamage;
		totalSpillOver += spilledDamage;

#ifdef DEBUG_SPILL_DAMAGE
		spillOverDebug << " Action Spill Over Amount: " << spilledDamage << "\n";
#endif

		defender->inflictDamage(attacker, CreatureAttribute::HEALTH, (int)actionDamage, true, xpType, true, true);

		poolsToWound.add(CreatureAttribute::HEALTH);
	}

	if (mindDamaged) {
		hitLocation = HIT_HEAD;

		float damageMultiplied = damage * data.getMindDamageMultiplier();

		logDamage += damageMultiplied;
		mindDamage = getArmorReduction(attacker, weapon, defender, defenderHitList, damageMultiplied, hitLocation, data) * damageMultiplier;

		int foodMitigation = 0;

		if (foodBonus > 0) {
			foodMitigation = (int)(mindDamage * foodBonus / 100.f);
		}

		mindDamage -= foodMitigation;
		totalFoodMit += foodMitigation;

#ifdef DEBUG_SPILL_DAMAGE
		spillOverDebug << " Non-Spill Mind Damaged: " << mindDamage << "\n";
#endif

		int spilledDamage = (int)(mindDamage * spillMultPerPool);
		mindDamage -= spilledDamage;
		totalSpillOver += spilledDamage;

#ifdef DEBUG_SPILL_DAMAGE
		spillOverDebug << " Mind Spill Over Amount: " << spilledDamage << "\n";
#endif

		defender->inflictDamage(attacker, CreatureAttribute::HEALTH, (int)mindDamage, true, xpType, true, true);

		poolsToWound.add(CreatureAttribute::HEALTH);
	}

	if (numSpillOverPools > 0) {
#ifdef DEBUG_SPILL_DAMAGE
		spillOverDebug << " Total Spill Over Damage: " << totalSpillOver << "\n";
#endif

		int spillDamagePerPool = (int)(totalSpillOver / numSpillOverPools); // Split the spill over damage between the pools damaged
		int spillOverRemainder = (totalSpillOver % numSpillOverPools) + spillDamagePerPool;
		int spillToApply = (numSpillOverPools-- > 1 ? spillDamagePerPool : spillOverRemainder);

		if ((poolsToDamage ^ 0x7) & HEALTH) {
#ifdef DEBUG_SPILL_DAMAGE
			spillOverDebug << " Health Spill Over Damage: " << spillToApply << "\n";
#endif
			defender->inflictDamage(attacker, CreatureAttribute::HEALTH, spillToApply, true, xpType, true, true);
		}

		if ((poolsToDamage ^ 0x7) & ACTION) {
#ifdef DEBUG_SPILL_DAMAGE
			spillOverDebug << " Action Spill Over Damage: " << spillToApply << "\n";
#endif
			defender->inflictDamage(attacker, CreatureAttribute::HEALTH, spillToApply, true, xpType, true, true);
		}

		if ((poolsToDamage ^ 0x7) & MIND) {
#ifdef DEBUG_SPILL_DAMAGE
			spillOverDebug << " Mind Spill Over Damage: " << spillToApply << "\n";
#endif
			defender->inflictDamage(attacker, CreatureAttribute::HEALTH, spillToApply, true, xpType, true, true);
		}
	}

	int totalDamage = (int)(healthDamage + actionDamage + mindDamage);
	defender->notifyObservers(ObserverEventType::DAMAGERECEIVED, attacker, totalDamage);

	if (healthBefore > 0 && attacker != defender && !defender->isDead() && !defender->isIncapacitated()) {
		const int healthAfter = defender->getHAM(CreatureAttribute::HEALTH);
		const int chance = defender->getSkillMod(Inspiration::SECOND_CHANCE);
		if (healthAfter > 0 && healthAfter < healthBefore && chance > 0 && defender->checkCooldownRecovery(Inspiration::SECOND_CHANCE)
				&& System::random(99) < chance) {
			defender->updateCooldownTimer(Inspiration::SECOND_CHANCE, 10000);
			const int restored = defender->healDamage(defender, CreatureAttribute::HEALTH, 250, true, false);
			if (restored > 0)
				defender->sendSystemMessage("Second Chance restored " + String::valueOf(restored) + " Health.");
		}
	}

	if (attacker->isPlayerCreature()) {
		showHitLocationFlyText(attacker->asCreatureObject(), defender, hitLocation);
	}

	defenderHitList->setInitialDamage(logDamage);
	defenderHitList->setHitLocation(hitLocation);
	defenderHitList->setFoodMitigation(totalFoodMit);
	defenderHitList->setPoolsToWound(poolsToWound);

#ifdef DEBUG_SPILL_DAMAGE
	spillOverDebug << " ========== END Spill Over Debug ==========\n";
	attacker->info(true) << spillOverDebug.toString();
#endif

	return totalDamage;
}

int CombatManager::applyDamage(CreatureObject* attacker, WeaponObject* weapon, TangibleObject* defender, DefenderHitList* defenderHitList, int poolsToDamage, const CreatureAttackData& data) const {
	if (defender == nullptr || defenderHitList == nullptr || poolsToDamage == 0) {
		return 0;
	}

	if (defender->getPvpStatusBitmask() == ObjectFlag::NONE) {
		return 0;
	}

	int damage = calculateDamage(attacker, weapon, defender, data);

	float damageMultiplier = data.getDamageMultiplier();

	if (damageMultiplier != 0)
		damage *= damageMultiplier;

	defenderHitList->setInitialDamage(damage);

	String xpType;
	if (data.isForceAttack())
		xpType = "jedi_general";
	else if (attacker->isPet())
		xpType = "creaturehandler";
	else
		xpType = weapon->getXpType();

	if (defender->isTurret()) {
		int damageType = 0, armorPiercing = 1;

		if (!data.isForceAttack()) {
			damageType = weapon->getDamageType();
			armorPiercing = weapon->getArmorPiercing();

			if (weapon->isBroken())
				armorPiercing = 0;
		} else {
			damageType = data.getDamageType();
		}

		int armorReduction = getArmorTurretReduction(attacker, defender, damageType);

		if (armorReduction >= 0)
			damage *= getArmorPiercing(defender, armorPiercing);

		if (armorReduction > 0) {
			damage *= (1.f - (armorReduction / 100.f));

			defender->addUnmitigatedDamage(damage);
		}
	}

	defender->inflictDamage(attacker, 0, damage, true, xpType, true, true);

	defender->notifyObservers(ObserverEventType::DAMAGERECEIVED, attacker, damage);

	return damage;
}

void CombatManager::woundCreatureTarget(CreatureObject* defender, WeaponObject* weapon, Vector<int> poolsToWound) const {
	if (defender == nullptr || poolsToWound.size() <= 0) {
		return;
	}

	Locker wlock(defender);

	float ratio = weapon->getWoundsRatio();

	if (System::random(100) < ratio) {
		int poolToWound = poolsToWound.get(System::random(poolsToWound.size() - 1));
		defender->addWounds(poolToWound, 1, true);
		defender->addWounds(poolToWound + 1, 1, true);
		defender->addWounds(poolToWound + 2, 1, true);
	}
}

/*
	Damage Over Time
*/

void CombatManager::applyDots(CreatureObject* attacker, CreatureObject* defender, const CreatureAttackData& data, int appliedDamage, int unmitDamage, int poolsToDamage) const {
    ProfessionEffectContext professionEffects(attacker, data.getCommand());
	const Vector<DotEffect>* dotEffects = data.getDotEffects();

	if (defender->isInvulnerable())
		return;

	if (defender->isAiAgent()) {
		AiAgent* defAgent = defender->asAiAgent();

		if (defAgent != nullptr && (defAgent->getCreatureBitmask() & ObjectFlag::NODOT))
			return;
	}

	for (int i = 0; i < dotEffects->size(); i++) {
		const DotEffect& effect = dotEffects->get(i);

		if (defender->hasDotImmunity(effect.getDotType()) || effect.getDotDuration() == 0 || System::random(100) > effect.getDotChance())
			continue;

		const Vector<String>& defenseMods = effect.getDefenderStateDefenseModifiers();
		int resist = 0;

		for (int j = 0; j < defenseMods.size(); j++)
			resist += defender->getSkillMod(defenseMods.get(j));

		int damageToApply = appliedDamage;
		uint32 dotType = effect.getDotType();

		if (effect.isDotDamageofHit()) {
			// determine if we should use unmitigated damage
			if (dotType != CreatureState::BLEEDING)
				damageToApply = unmitDamage;
		}

		int potency = effect.getDotPotency();

		if (potency == 0) {
			potency = 150;
		}

		uint8 pool = effect.getDotPool();

		if (pool == CreatureAttribute::UNKNOWN) {
			pool = getPoolForDot(dotType, poolsToDamage);
		}

		debug() << "entering addDotState with dotType:" << dotType;

		float damMod = attacker->isAiAgent() ? cast<AiAgent*>(attacker)->getSpecialDamageMult() : 1.f;
		defender->addDotState(attacker, dotType, data.getCommand()->getNameCRC(), effect.isDotDamageofHit() ? damageToApply * effect.getPrimaryPercent() / 100.0f : effect.getDotStrength() * damMod, pool, effect.getDotDuration(), potency, resist,
							  effect.isDotDamageofHit() ? damageToApply * effect.getSecondaryPercent() / 100.0f : effect.getDotStrength() * damMod);
	}
}

void CombatManager::applyWeaponDots(CreatureObject* attacker, CreatureObject* defender, WeaponObject* weapon) const {
	if (defender->isInvulnerable())
		return;

	if (!weapon->isCertifiedFor(attacker))
		return;

	if (defender->isAiAgent()) {
		AiAgent* defAgent = defender->asAiAgent();

		if (defAgent != nullptr && (defAgent->getCreatureBitmask() & ObjectFlag::NODOT))
			return;
	}

	for (int i = 0; i < weapon->getNumberOfDots(); i++) {
		if (weapon->getDotUses(i) <= 0)
			continue;

		int type = 0;
		int resist = 0;
		// utilizing this switch-block for easier *functionality* , present & future
		// SOE strings only provide this ONE specific type of mod (combat_bleeding_defense) and
		// there's no evidence (yet) of other 3 WEAPON dot versions also being resistable.
		switch (weapon->getDotType(i)) {
		case 1: // POISON
			type = CreatureState::POISONED;
			// resist = defender->getSkillMod("resistance_poison");
			break;
		case 2: // DISEASE
			type = CreatureState::DISEASED;
			// resist = defender->getSkillMod("resistance_disease");
			break;
		case 3: // FIRE
			type = CreatureState::ONFIRE;
			// resist = defender->getSkillMod("resistance_fire");
			break;
		case 4: // BLEED
			type = CreatureState::BLEEDING;
			resist = defender->getSkillMod("combat_bleeding_defense");
			break;
		default:
			break;
		}

		if (defender->hasDotImmunity(type))
			continue;

		if (weapon->getDotPotency(i) * (1.f - resist / 100.f) > System::random(100) && defender->addDotState(attacker, type, weapon->getObjectID(), weapon->getDotStrength(i), weapon->getDotAttribute(i), weapon->getDotDuration(i), -1, 0, (int)(weapon->getDotStrength(i) / 5.f)) > 0)
			if (weapon->getDotUses(i) > 0)
				weapon->setDotUses(weapon->getDotUses(i) - 1, i); // Unresisted despite mod, reduce use count.
	}
}

uint8 CombatManager::getPoolForDot(uint64 dotType, int poolsToDamage) const {
	uint8 pool = 0;

	switch (dotType) {
	case CreatureState::POISONED:
	case CreatureState::ONFIRE:
	case CreatureState::BLEEDING:
		if (poolsToDamage & HEALTH) {
			pool = CreatureAttribute::HEALTH;
		} else if (poolsToDamage & ACTION) {
			pool = CreatureAttribute::ACTION;
		} else if (poolsToDamage & MIND) {
			pool = CreatureAttribute::MIND;
		}
		break;
	case CreatureState::DISEASED:
		if (poolsToDamage & HEALTH) {
			pool = CreatureAttribute::HEALTH + System::random(2);
		} else if (poolsToDamage & ACTION) {
			pool = CreatureAttribute::ACTION + System::random(2);
		} else if (poolsToDamage & MIND) {
			pool = CreatureAttribute::MIND + System::random(2);
		}
		break;
	default:
		break;
	}

	return pool;
}

/*
	Accuracy and Modifiers
*/

float CombatManager::getWeaponRangeModifier(float currentRange, WeaponObject* weapon) const {
	float minRange = 0;
	float idealRange = 2;
	float maxRange = 5;

	float smallMod = 7;
	float bigMod = 7;

	minRange = (float)weapon->getPointBlankRange();
	idealRange = (float)weapon->getIdealRange();
	maxRange = (float)weapon->getMaxRange();

	smallMod = (float)weapon->getPointBlankAccuracy();
	bigMod = (float)weapon->getIdealAccuracy();

	if (currentRange >= maxRange)
		return (float)weapon->getMaxRangeAccuracy();

	if (currentRange <= minRange)
		return smallMod;

	// this assumes that we are attacking somewhere between point blank and ideal range
	float smallRange = minRange;
	float bigRange = idealRange;

	// check that assumption and correct if it's not true
	if (currentRange > idealRange) {
		smallMod = (float)weapon->getIdealAccuracy();
		bigMod = (float)weapon->getMaxRangeAccuracy();

		smallRange = idealRange;
		bigRange = maxRange;
	}

	if (bigRange == smallRange) // if they are equal, we know at least one is ideal, so just return the ideal accuracy mod
		return weapon->getIdealAccuracy();

	return smallMod + ((currentRange - smallRange) / (bigRange - smallRange) * (bigMod - smallMod));
}

int CombatManager::calculatePostureModifier(CreatureObject* creature, WeaponObject* weapon) const {
	int accuracyWeapon = 0;
	int accuracyPosture = 0;

	uint8 posture = creature->getPosture();
	uint8 locomotion = creature->getLocomotion();

	uint32 attackType = weapon->getAttackType();
	uint32 weaponMask = weapon->getWeaponBitmask();

	CreaturePosture* postureLookup = CreaturePosture::instance();

	if (postureLookup == nullptr) {
		return 0;
	}

	if (!weapon->isMeleeWeapon()) {
		String weaponName = "";

		if (weaponMask == WeaponType::PISTOLWEAPON) {
			weaponName = "pistol";
		} else if (weaponMask == WeaponType::CARBINEWEAPON) {
			weaponName = "carbine";
		} else if (weaponMask == WeaponType::RIFLEWEAPON) {
			weaponName = "rifle";
		}

		if (weaponName != "") {
			uint8 speed = postureLookup->getSpeed(posture, locomotion);

			if (speed == CreatureLocomotion::SLOW || speed == CreatureLocomotion::FAST) {
				accuracyWeapon += creature->getSkillMod(weaponName + "_hit_while_moving");
			}

			if (posture == CreaturePosture::UPRIGHT) {
				accuracyWeapon += creature->getSkillMod(weaponName + "_accuracy_while_standing");
			}
		}

		accuracyPosture = postureLookup->getRangedAttackMod(locomotion);
	} else {
		accuracyPosture = postureLookup->getMeleeAttackMod(locomotion);
	}

	int accuracyModifier = accuracyPosture * getWeaponPostureModifier(weaponMask);
	accuracyModifier += accuracyWeapon;

	if (accuracyModifier > 0 && accuracyPosture < 0) {
		accuracyModifier = 0;
	}

	return accuracyModifier;
}

int CombatManager::calculateTargetPostureModifier(WeaponObject* weapon, CreatureObject* targetCreature) const {
	CreaturePosture* postureLookup = CreaturePosture::instance();

	uint8 locomotion = targetCreature->getLocomotion();

	if (!weapon->isMeleeWeapon())
		return postureLookup->getRangedDefenseMod(locomotion);
	else
		return postureLookup->getMeleeDefenseMod(locomotion);
}

int CombatManager::getAttackerAccuracyModifier(TangibleObject* attacker, CreatureObject* defender, WeaponObject* weapon) const {
	if (attacker->isAiAgent()) {
		return cast<AiAgent*>(attacker)->getChanceHit() * 100;
	} else if (attacker->isInstallationObject()) {
		return cast<InstallationObject*>(attacker)->getHitChance() * 100;
	}

	if (!attacker->isCreatureObject()) {
		return 0;
	}

	CreatureObject* creoAttacker = cast<CreatureObject*>(attacker);

	int attackerAccuracy = 0;

	const auto creatureAccMods = weapon->getCreatureAccuracyModifiers();

	for (int i = 0; i < creatureAccMods->size(); ++i) {
		const String& mod = creatureAccMods->get(i);
		attackerAccuracy += creoAttacker->getSkillMod(mod);
		attackerAccuracy += creoAttacker->getSkillMod("private_" + mod);
	}

	// Add Dead Eye Prototype bonus
	if (creoAttacker->isPlayerCreature() && creoAttacker->hasBuff(STRING_HASHCODE("dead_eye"))) {
		uint32 deadEyeBonus = creoAttacker->getSkillModFromBuffs("dead_eye");

		attackerAccuracy += (deadEyeBonus / 100.0f) * attackerAccuracy;
	}

	if (attackerAccuracy == 0)
		attackerAccuracy = -15; // unskilled penalty, TODO: this might be -50 or -125, do research

	attackerAccuracy += creoAttacker->getSkillMod("attack_accuracy");

	// FS skill mods
	if (weapon->getAttackType() == SharedWeaponObjectTemplate::MELEEATTACK)
		attackerAccuracy += creoAttacker->getSkillMod("melee_accuracy");
	else if (weapon->getAttackType() == SharedWeaponObjectTemplate::RANGEDATTACK)
		attackerAccuracy += creoAttacker->getSkillMod("ranged_accuracy");

	return attackerAccuracy;
}

int CombatManager::getAttackerAccuracyBonus(CreatureObject* attacker, WeaponObject* weapon) const {
	int bonus = 0;

	bonus += attacker->getSkillMod("private_attack_accuracy");
	bonus += attacker->getSkillMod("private_accuracy_bonus");

	if (weapon->getAttackType() == SharedWeaponObjectTemplate::MELEEATTACK)
		bonus += attacker->getSkillMod("private_melee_accuracy_bonus");
	if (weapon->getAttackType() == SharedWeaponObjectTemplate::RANGEDATTACK)
		bonus += attacker->getSkillMod("private_ranged_accuracy_bonus");

	return bonus;
}

/*
	Defenses
*/

int CombatManager::getDefenderDefenseModifier(CreatureObject* defender, WeaponObject* weapon, TangibleObject* attacker) const {
	int targetDefense = defender->getLevel();
	int buffDefense = 0;

	const auto defenseAccMods = weapon->getDefenderDefenseModifiers();

	for (int i = 0; i < defenseAccMods->size(); ++i) {
		const String& mod = defenseAccMods->get(i);
		targetDefense += defender->getSkillMod(mod);
		targetDefense += defender->getSkillMod("private_" + mod);
	}

	debug() << "Base target defense is " << targetDefense;

	// defense hardcap
	if (targetDefense > 125)
		targetDefense = 125;

	if (attacker->isPlayerCreature())
		targetDefense += defender->getSkillMod("private_defense");

	// SL bonuses go on top of hardcap
	for (int i = 0; i < defenseAccMods->size(); ++i) {
		const String& mod = defenseAccMods->get(i);
		targetDefense += defender->getSkillMod("private_group_" + mod);
	}

	// food bonus goes on top as well
	targetDefense += defender->getSkillMod("dodge_attack");
	targetDefense += defender->getSkillMod("private_dodge_attack");

	debug() << "Target defense after state affects and cap is " << targetDefense;

	return targetDefense;
}

int CombatManager::getDefenderSecondaryDefenseModifier(CreatureObject* defender) const {
	if (defender->isIntimidated() || defender->isBerserked() || defender->isVehicleObject())
		return 0;

	int targetDefense = defender->getLevel() + defender->getSkillMod(Inspiration::SECONDARY_DEFENSE);
	ManagedReference<WeaponObject*> weapon = defender->getWeapon();

	const auto defenseAccMods = weapon->getDefenderSecondaryDefenseModifiers();

	for (int i = 0; i < defenseAccMods->size(); ++i) {
		const String& mod = defenseAccMods->get(i);
		targetDefense += defender->getSkillMod(mod);
		targetDefense += defender->getSkillMod("private_" + mod);
	}

	if (targetDefense > 125)
		targetDefense = 125;

	return targetDefense;
}

/*
	Hit Chance
*/

int CombatManager::getHitChance(TangibleObject* attacker, CreatureObject* creoDefender, WeaponObject* weapon, const CreatureAttackData& data, int damage, int bonusAccuracy) const {
	// AttackData
	float accuracyWeapon = 0.f;
	int accuracySkill = 0;
	int accuracyPosture = 0;
	int accuracyBonus = 0;
	int defenseSkill = 0;
	int defensePosture = 0;

	// DefendData
	int evadeSkill = 0;
	int evadeCenter = 0;

	// HitResult
	float accuracyTotal = 0.f;
	float defenseTotal = 0.f;
	float evadeTotal = 0.f;
	float toHitChance = 0.f;

	int hitResult = HitStatus::MISS;

	CreatureObject* creoAttacker = nullptr;
	if (attacker->isCreatureObject()) {
		creoAttacker = attacker->asCreatureObject();
	}

	// set AttackData
	if (data.isForceAttack()) {
		if (creoAttacker != nullptr) {
			accuracySkill = creoAttacker->getSkillMod(data.getCommand()->getAccuracySkillMod());
		}

		defenseSkill = creoDefender->getSkillMod("force_defense");
	} else {
		const Vector3& attackPosition = attacker->getWorldPosition();
		const Vector3& defendPosition = creoDefender->getWorldPosition();

		float distance = attackPosition.distanceTo(defendPosition);
		distance -= (attacker->getTemplateRadius() + creoDefender->getTemplateRadius());

		accuracyWeapon = getWeaponRangeModifier(distance, weapon);
		accuracySkill = getAttackerAccuracyModifier(attacker, creoDefender, weapon);

		if (creoAttacker != nullptr) {
			accuracyBonus = getAttackerAccuracyBonus(creoAttacker, weapon);
			accuracyBonus += bonusAccuracy;

			accuracyPosture = calculatePostureModifier(creoAttacker, weapon);

			if (weapon->getAttackType() == SharedWeaponObjectTemplate::RANGEDATTACK) {
				accuracyWeapon += creoAttacker->getSkillMod("private_aim");
			}

			if (creoDefender->isCreature()) {
				accuracyBonus += creoAttacker->getSkillMod("creature_hit_bonus");
			}
		}

		defenseSkill = getDefenderDefenseModifier(creoDefender, weapon, attacker);
		defensePosture = calculateTargetPostureModifier(weapon, creoDefender);
	}

	// set AttackResult
	accuracyTotal = accuracySkill + accuracyWeapon + accuracyPosture + accuracyBonus;
	defenseTotal = defenseSkill + defensePosture;

	toHitChance = hitChanceEquation(accuracyTotal, defenseTotal);

	if (System::random(100) <= toHitChance) {
		hitResult = HitStatus::HIT;
	}

	// set DefendData and DefendResult
	if (hitResult == HitStatus::HIT && !data.isForceAttack() && !data.isStateOnlyAttack()) {
		auto defendWeapon = creoDefender->getWeapon().get();
		int defendMask = SharedWeaponObjectTemplate::UNARMEDWEAPON;

		if (defendWeapon != nullptr) {
			defendMask = defendWeapon->getWeaponBitmask();
		}

		int defendResult = getWeaponDefendResult(defendMask);

		if (defendResult == HitStatus::RICOCHET) {
			int attackMask = weapon->getWeaponBitmask();
			int attackType = weapon->getAttackType();

			if ((!attacker->isTurret() && attackMask != WeaponType::GRENADEWEAPON) && (attackType == SharedWeaponObjectTemplate::RANGEDATTACK || attackMask == WeaponType::HEAVYWEAPON)) {
				const int maxSaberBlock = attacker->isPlayerCreature() ? maxSaberBlockAgainstPlayers : maxSaberBlockAgainstNpcs;
				evadeTotal = evadeSkill = Math::min(creoDefender->getSkillMod("saber_block"), maxSaberBlock);

				if (evadeTotal > 0 && System::random(99) < static_cast<uint32>(evadeTotal)) {
					hitResult = HitStatus::RICOCHET;
				}
			}
		} else { // HitStatus::BLOCK, HitStatus::COUNTER, HitStatus::DODGE
			evadeSkill = getDefenderSecondaryDefenseModifier(creoDefender);

			if (evadeSkill != 0) {
				int attackRoll = System::random(499) + 1;
				int defendRoll = System::random(199) + 1;

				evadeCenter = creoDefender->getSkillMod("private_center_of_being");
				evadeTotal = evadeSkill + evadeCenter + defensePosture;

				if (accuracyTotal + attackRoll <= evadeTotal + defendRoll) {
					hitResult = defendResult;
				}
			}
		}
	}

#ifdef TOHIT_DEBUG
	float evadeChance = evadeTotal;

	if (evadeSkill != 0 && hitResult != HitStatus::RICOCHET) {
		evadeChance = ((evadeTotal + 100) / (accuracyTotal + 250.f)) * 0.5f;

		if (accuracyTotal > evadeTotal) {
			float rate = (accuracyTotal - evadeTotal) / 150.f;
			evadeChance *= 1.f - (rate > 1.f ? 1.f : rate);
		}
	}

	String r = "\\#882222\\";
	String g = "\\#228822\\";
	String b = "\\#222288\\";
	String a = "\\#444444\\";
	String h = hitResult == HitStatus::HIT ? g : hitResult == HitStatus::MISS ? r : b;

	StringBuffer msg;
	msg << "ToHitDebug                " << data.getCommandName() << endl
		<< a << "--------------------------------" << endl
		<< g << "  Attacker           " << attacker->getDisplayedName() << endl
		<< g << "    accuracyWeapon   " << accuracyWeapon << endl
		<< g << "    accuracySkill    " << accuracySkill << endl
		<< g << "    accuracyPosture  " << accuracyPosture << endl
		<< g << "    accuracyBonus    " << accuracyBonus << endl
		<< g << "  accuracyTotal      " << accuracyTotal << endl
		<< a << "--------------------------------" << endl
		<< r << "  Defender           " << creoDefender->getDisplayedName() << endl
		<< r << "    defenseSkill     " << defenseSkill << endl
		<< r << "    defensePosture   " << defensePosture << endl
		<< r << "  defenseTotal       " << defenseTotal << endl
		<< a << "--------------------------------" << endl
		<< b << "  Evasion            " << endl
		<< b << "    evadeSkill       " << evadeSkill << endl
		<< b << "    evadeCenter      " << evadeCenter << endl
		<< b << "  evadeTotal         " << evadeTotal << endl
		<< a << "--------------------------------" << endl
		<< h << "    toHitChance      " << int(toHitChance) << endl
		<< h << "    evadeChance      " << int(evadeChance * 100) << endl
		<< h << "  hitResult          " << (hitResult == HIT ? "HIT" : hitResult == MISS ? "MISS" : "EVADE") << endl
		<< a << "--------------------------------";

	if (attacker->isPlayerCreature()) {
		attacker->asCreatureObject()->sendSystemMessage(msg.toString());
	}

	if (creoDefender->isPlayerCreature()) {
		creoDefender->sendSystemMessage(msg.toString());
	}
#endif // TOHIT_DEBUG

	return hitResult;
}

float CombatManager::hitChanceEquation(float attackerAccuracy, float targetDefense) const {
	float roll = (attackerAccuracy - targetDefense) / toHitScale;
	float sign = (roll > 0.f) - (roll < 0.f);
	float toHit = toHitBase;

	for (int i = 1; i <= toHitStepMax; i++) {
		if ((roll * sign) > i) {
			toHit += sign * toHitStep;
			roll -= sign * i;
		} else {
			toHit += (roll / i) * toHitStep;
			break;
		}
	}

	if (toHit > toHitMax) {
		toHit = toHitMax;
	} else if (toHit < toHitMin) {
		toHit = toHitMin;
	}

	return toHit;
}

int CombatManager::getSpeedModifier(CreatureObject* attacker, WeaponObject* weapon) const {
	int speedMods = 0;

	if (weapon != nullptr) {
		const auto weaponSpeedMods = weapon->getSpeedModifiers();

		for (int i = 0; i < weaponSpeedMods->size(); ++i) {
			speedMods += attacker->getSkillMod(weaponSpeedMods->get(i));
		}
	}

	speedMods += attacker->getSkillMod("private_speed_bonus");

	if (weapon->getAttackType() == SharedWeaponObjectTemplate::MELEEATTACK) {
		speedMods += attacker->getSkillMod("private_melee_speed_bonus");
		speedMods += attacker->getSkillMod("melee_speed");
	} else if (weapon->getAttackType() == SharedWeaponObjectTemplate::RANGEDATTACK) {
		speedMods += attacker->getSkillMod("private_ranged_speed_bonus");
		speedMods += attacker->getSkillMod("ranged_speed");
	}

	return speedMods;
}

// Toughness Mitigation

float CombatManager::getDefenderToughnessModifier(CreatureObject* defender, int attackType, int damType, float damage) const {
	ManagedReference<WeaponObject*> weapon = defender->getWeapon();

	const auto defenseToughMods = weapon->getDefenderToughnessModifiers();

	if (attackType == weapon->getAttackType()) {
		for (int i = 0; i < defenseToughMods->size(); ++i) {
			int toughMod = defender->getSkillMod(defenseToughMods->get(i));
			if (toughMod > 0)
				damage *= 1.f - (toughMod / 100.f);
		}
	}

	int jediToughness = defender->getSkillMod("jedi_toughness");
	if (damType != SharedWeaponObjectTemplate::LIGHTSABER && jediToughness > 0)
		damage *= 1.f - (jediToughness / 100.f);

	return damage < 0 ? 0 : damage;
}

/*

	Armor Reduction and Calculations - Player, Ai, Turret, Vehcile

*/

ArmorObject* CombatManager::getArmorObject(CreatureObject* defender, uint8 hitLocation) const {
	Vector<ManagedReference<ArmorObject*>> armor = defender->getWearablesDeltaVector()->getArmorAtHitLocation(hitLocation);

	if (armor.isEmpty())
		return nullptr;

	return armor.get(System::random(armor.size() - 1));
}

ArmorObject* CombatManager::getPSGArmor(CreatureObject* defender) const {
	SceneObject* psg = defender->getSlottedObject("utility_belt");

	if (psg != nullptr && psg->isPsgArmorObject())
		return cast<ArmorObject*>(psg);

	return nullptr;
}

int CombatManager::getArmorObjectReduction(ArmorObject* armor, int damageType) const {
	float resist = 0;

	switch (damageType) {
	case SharedWeaponObjectTemplate::KINETIC:
		resist = armor->getKinetic();
		break;
	case SharedWeaponObjectTemplate::ENERGY:
		resist = armor->getEnergy();
		break;
	case SharedWeaponObjectTemplate::ELECTRICITY:
		resist = armor->getElectricity();
		break;
	case SharedWeaponObjectTemplate::STUN:
		resist = armor->getStun();
		break;
	case SharedWeaponObjectTemplate::BLAST:
		resist = armor->getBlast();
		break;
	case SharedWeaponObjectTemplate::HEAT:
		resist = armor->getHeat();
		break;
	case SharedWeaponObjectTemplate::COLD:
		resist = armor->getCold();
		break;
	case SharedWeaponObjectTemplate::ACID:
		resist = armor->getAcid();
		break;
	case SharedWeaponObjectTemplate::LIGHTSABER:
		resist = armor->getLightSaber();
		break;
	}

	return Math::max(0, (int)resist);
}

int CombatManager::getArmorNpcReduction(AiAgent* defender, int damageType) const {
	float resist = 0;

	switch (damageType) {
	case SharedWeaponObjectTemplate::KINETIC:
		resist = defender->getKinetic();
		break;
	case SharedWeaponObjectTemplate::ENERGY:
		resist = defender->getEnergy();
		break;
	case SharedWeaponObjectTemplate::ELECTRICITY:
		resist = defender->getElectricity();
		break;
	case SharedWeaponObjectTemplate::STUN:
		resist = defender->getStun();
		break;
	case SharedWeaponObjectTemplate::BLAST:
		resist = defender->getBlast();
		break;
	case SharedWeaponObjectTemplate::HEAT:
		resist = defender->getHeat();
		break;
	case SharedWeaponObjectTemplate::COLD:
		resist = defender->getCold();
		break;
	case SharedWeaponObjectTemplate::ACID:
		resist = defender->getAcid();
		break;
	case SharedWeaponObjectTemplate::LIGHTSABER:
		resist = defender->getLightSaber();
		break;
	}

	return (int)resist;
}

int CombatManager::getArmorVehicleReduction(VehicleObject* defender, int damageType) const {
	float resist = 0;

	switch (damageType) {
	case SharedWeaponObjectTemplate::KINETIC:
		resist = defender->getKinetic();
		break;
	case SharedWeaponObjectTemplate::ENERGY:
		resist = defender->getEnergy();
		break;
	case SharedWeaponObjectTemplate::ELECTRICITY:
		resist = defender->getElectricity();
		break;
	case SharedWeaponObjectTemplate::STUN:
		resist = defender->getStun();
		break;
	case SharedWeaponObjectTemplate::BLAST:
		resist = defender->getBlast();
		break;
	case SharedWeaponObjectTemplate::HEAT:
		resist = defender->getHeat();
		break;
	case SharedWeaponObjectTemplate::COLD:
		resist = defender->getCold();
		break;
	case SharedWeaponObjectTemplate::ACID:
		resist = defender->getAcid();
		break;
	case SharedWeaponObjectTemplate::LIGHTSABER:
		resist = defender->getLightSaber();
		break;
	}

	return (int)resist;
}

// Armor mitigation

int CombatManager::getArmorReduction(TangibleObject* attacker, WeaponObject* weapon, CreatureObject* defender, DefenderHitList* hitList, float damage, int hitLocation, const CreatureAttackData& data) const {
	int damageType = 0, armorPiercing = 1;

	if (hitList == nullptr) {
		return 0;
	}

	if (!data.isForceAttack()) {
		damageType = weapon->getDamageType();
		armorPiercing = weapon->getArmorPiercing();

		if (weapon->isBroken())
			armorPiercing = 0;
	} else {
		damageType = data.getDamageType();
	}

	if (defender->isAiAgent()) {
		float armorReduction = getArmorNpcReduction(cast<AiAgent*>(defender), damageType);

		if (armorReduction >= 0)
			damage *= getArmorPiercing(cast<AiAgent*>(defender), armorPiercing);

		if (armorReduction > 0) {
			damage *= (1.f - (armorReduction / 100.f));

			if (!defender->isPet())
				defender->addUnmitigatedDamage(damage);
		}

		return damage;
	} else if (defender->isVehicleObject()) {
		float armorReduction = getArmorVehicleReduction(cast<VehicleObject*>(defender), damageType);

		if (armorReduction >= 0)
			damage *= getArmorPiercing(cast<VehicleObject*>(defender), armorPiercing);

		if (armorReduction > 0)
			damage *= (1.f - (armorReduction / 100.f));

		return damage;
	}

	float jediMit = hitList->getJediMitigation();

	if (!data.isForceAttack()) {
		// Force Armor
		float rawDamage = damage;

		int forceArmor = defender->getSkillMod("force_armor");
		if (forceArmor > 0) {
			float dmgAbsorbed = rawDamage - (damage *= 1.f - (forceArmor / 100.f));
			defender->notifyObservers(ObserverEventType::FORCEARMOR, attacker, dmgAbsorbed);

			jediMit += dmgAbsorbed;
			hitList->setJediMitigation(jediMit);
		}
	} else {
		float jediBuffDamage = 0;
		float rawDamage = damage;

		// Force Shield
		int forceShield = defender->getSkillMod("force_shield");
		if (forceShield > 0) {
			jediBuffDamage = rawDamage - (damage *= 1.f - (forceShield / 100.f));
			defender->notifyObservers(ObserverEventType::FORCESHIELD, attacker, jediBuffDamage);

			jediMit += jediBuffDamage;
			hitList->setJediMitigation(jediMit);
		}

		// Force Feedback
		int forceFeedback = defender->getSkillMod("force_feedback");

		if (forceFeedback > 0 && (defender->hasBuff(BuffCRC::JEDI_FORCE_FEEDBACK_1) || defender->hasBuff(BuffCRC::JEDI_FORCE_FEEDBACK_2))) {
			float feedbackDmg = rawDamage * (forceFeedback / 100.f);

			int forceDefense = defender->getSkillMod("force_defense");

			if (forceDefense > 0)
				feedbackDmg *= 1.f / (1.f + ((float)forceDefense / 100.f));

			attacker->inflictDamage(defender, CreatureAttribute::HEALTH, feedbackDmg, true, true, true);
			defender->notifyObservers(ObserverEventType::FORCEFEEDBACK, attacker, feedbackDmg);
			defender->playEffect("clienteffect/pl_force_feedback_block.cef", "");
			hitList->setForceFeedback(feedbackDmg);
		}

		// Force Absorb
		if (defender->getSkillMod("force_absorb") > 0 && defender->isPlayerCreature()) {
			float absorbDam = damage * 0.4f;

			defender->notifyObservers(ObserverEventType::FORCEABSORB, attacker, absorbDam);
			hitList->setForceAbsorb(absorbDam);
		}
	}

	// PSG
	ManagedReference<ArmorObject*> psg = getPSGArmor(defender);

	if (psg != nullptr && !psg->isVulnerable(damageType)) {
		float armorReduction = getArmorObjectReduction(psg, damageType);
		float dmgAbsorbed = damage;

		damage *= getArmorPiercing(psg, armorPiercing);

		if (armorReduction > 0)
			damage *= 1.f - (armorReduction / 100.f);

		dmgAbsorbed -= damage;
		if (dmgAbsorbed > 0) {
			int psgMit = hitList->getPsgMitigation();

			psgMit += dmgAbsorbed;
			hitList->setPsgMitigation(psgMit);
		}

		Locker plocker(psg);

		psg->inflictDamage(psg, 0, damage * 0.2, true, true);
	}

	// Standard Armor
	ManagedReference<ArmorObject*> armor = nullptr;

	armor = getArmorObject(defender, hitLocation);

	if (armor != nullptr && !armor->isVulnerable(damageType)) {
		float armorReduction = getArmorObjectReduction(armor, damageType);
		float dmgAbsorbed = damage;

		// use only the damage applied to the armor for piercing (after the PSG takes some off)
		damage *= getArmorPiercing(armor, armorPiercing);

		if (armorReduction > 0) {
			damage *= (1.f - (armorReduction / 100.f));
			dmgAbsorbed -= damage;

			int armorMit = hitList->getArmorMitigation();

			armorMit += dmgAbsorbed;
			hitList->setArmorMitigation(armorMit);
		}

		// inflict condition damage
		Locker alocker(armor);

		armor->inflictDamage(armor, 0, damage * 0.2, true, true);
	}

	return damage;
}

int CombatManager::getArmorTurretReduction(CreatureObject* attacker, TangibleObject* defender, int damageType) const {
	int resist = 0;

	if (defender == nullptr || !defender->isTurret()) {
		return resist;
	}

	auto turretDefender = cast<TurretObject*>(defender);

	if (turretDefender == nullptr) {
		return resist;
	}

	switch (damageType) {
		case SharedWeaponObjectTemplate::KINETIC:
			resist = turretDefender->getKinetic();
			break;
		case SharedWeaponObjectTemplate::ENERGY:
			resist = turretDefender->getEnergy();
			break;
		case SharedWeaponObjectTemplate::ELECTRICITY:
			resist = turretDefender->getElectricity();
			break;
		case SharedWeaponObjectTemplate::STUN:
			resist = turretDefender->getStun();
			break;
		case SharedWeaponObjectTemplate::BLAST:
			resist = turretDefender->getBlast();
			break;
		case SharedWeaponObjectTemplate::HEAT:
			resist = turretDefender->getHeat();
			break;
		case SharedWeaponObjectTemplate::COLD:
			resist = turretDefender->getCold();
			break;
		case SharedWeaponObjectTemplate::ACID:
			resist = turretDefender->getAcid();
			break;
		case SharedWeaponObjectTemplate::LIGHTSABER:
			resist = turretDefender->getLightSaber();
			break;
		default:
			break;
	}

	return resist;
}

float CombatManager::getArmorPiercing(TangibleObject* defender, int armorPiercing) const {
	int armorReduction = 0;

	if (defender->isAiAgent()) {
		AiAgent* aiDefender = cast<AiAgent*>(defender);
		armorReduction = aiDefender->getArmor();
	} else if (defender->isArmorObject()) {
		ArmorObject* armorDefender = cast<ArmorObject*>(defender);

		if (armorDefender != nullptr && !armorDefender->isBroken())
			armorReduction = armorDefender->getRating();
	} else if (defender->isVehicleObject()) {
		VehicleObject* vehicleDefender = cast<VehicleObject*>(defender);
		armorReduction = vehicleDefender->getArmor();
	} else if (defender->isTurret()) {
		auto turret = cast<TurretObject*>(defender);

		if (turret != nullptr) {
			armorReduction = turret->getArmorRating();
		}
	}

	if (armorPiercing > armorReduction)
		return pow(1.25, armorPiercing - armorReduction);
	else
		return pow(0.50, armorReduction - armorPiercing);
}

// Mine & Bomb Droid Detonation
float CombatManager::doObjectDetonation(TangibleObject* attackerTanO, CreatureObject* defender, float damage, WeaponObject* weapon) const {
	if (attackerTanO == nullptr || defender == nullptr) {
		return 0;
	}

	if (defender->isInvulnerable()) {
		return 0;
	}

	int armorPiercing = 0;

	if (weapon != nullptr) {
		armorPiercing = weapon->getArmorPiercing();
	}

	// need to check armor reduction with just defender, blast and their AR + resists
	if (defender->isVehicleObject()) {
		auto defenderVehicle = cast<VehicleObject*>(defender);

		if (defenderVehicle != nullptr) {
			int armorResist = defenderVehicle->getBlast();

			if (armorResist > 0) {
				damage *= getArmorPiercing(defenderVehicle, armorPiercing);

				damage *= (1.f - (armorResist / 100.f));
			}
		}
	} else {
		// Pick a random HAM pool
		int pool = calculatePoolsToDamage(RANDOM);

		uint8 hitLocation = 0;
		uint8 attribute = CreatureAttribute::HEALTH;

		// Determine hitLocation
		switch (pool) {
			case HEALTH: {
				static const uint8 bodyLocations[] = {HIT_BODY, HIT_BODY, HIT_LARM, HIT_RARM};
				hitLocation = bodyLocations[System::random(3)];
				break;
			}
			case ACTION: {
				static const uint8 legLocations[] = {HIT_LLEG, HIT_RLEG};
				hitLocation = legLocations[System::random(1)];
				break;
			}
			case MIND: {
				hitLocation = HIT_HEAD;
				break;
			}
			default:
				break;
		}

		// Calculate agent armor reduction
		if (defender->isAiAgent()) {
			auto agent = defender->asAiAgent();

			if (agent != nullptr) {
				int armorResist = agent->getBlast();

				if (armorResist > 0) {
					damage *= getArmorPiercing(agent, armorPiercing);

					damage *= (1.f - (armorResist / 100.f));
				}
			}
		// Calculate player armor reduction
		} else {
			// PvP Damage Reduction
			if (attackerTanO->isDroidObject() && defender->isPlayerCreature()) {
				damage *= 0.25;
			}

			ArmorObject* psgArmor = getPSGArmor(defender);

			// PSG Reduction
			if (psgArmor != nullptr && !psgArmor->isVulnerable(SharedWeaponObjectTemplate::BLAST)) {
				float armorReduction = psgArmor->getBlast();

				damage *= getArmorPiercing(psgArmor, armorPiercing);

				if (armorReduction > 0) {
					damage *= (1.f - (armorReduction / 100.f));
				}

				Locker plocker(psgArmor, attackerTanO);

				psgArmor->inflictDamage(psgArmor, 0, damage * 0.2, true, true);
			}

			ManagedReference<ArmorObject*> armor = getArmorObject(defender, hitLocation);

			// Armor Reduction
			if (armor != nullptr && !armor->isVulnerable(SharedWeaponObjectTemplate::BLAST)) {
				float armorReduction = getArmorObjectReduction(armor, SharedWeaponObjectTemplate::BLAST);

				// use only the damage applied to the armor for piercing (after the PSG takes some off)
				damage *= getArmorPiercing(armor, armorPiercing);

				if (armorReduction > 0) {
					damage *= (1.f - (armorReduction / 100.f));
				}

				// inflict condition damage
				Locker alocker(armor, attackerTanO);

				armor->inflictDamage(armor, 0, damage * 0.2, true, true);
			}
		}

		// Handle spill over damage for all pools
		if (defender->isCreatureObject() && !defender->isVehicleObject()) {
			// Calculate Spill over
			int numSpillOverPools = 2;
			float spillMultPerPool = (0.0834f * numSpillOverPools);

			// Calculate spill damage
			int spilledDamage = (int)(damage * spillMultPerPool);

			// subtract spill damage from total damage
			damage -= spilledDamage;

			// Split the spill over damage between the pools damaged
			int spillDamagePerPool = (int)(spilledDamage / numSpillOverPools);
			int spillOverRemainder = (spilledDamage % numSpillOverPools) + spillDamagePerPool;
			int spillToApply = (numSpillOverPools-- > 1 ? spillDamagePerPool : spillOverRemainder);

			if ((pool ^ 0x7) & HEALTH) {
				defender->inflictDamage(attackerTanO, CreatureAttribute::HEALTH, spillToApply, true, true, false);
			}

			if ((pool ^ 0x7) & ACTION) {
				defender->inflictDamage(attackerTanO, CreatureAttribute::HEALTH, spillToApply, true, true, false);
			}

			if ((pool ^ 0x7) & MIND) {
				defender->inflictDamage(attackerTanO, CreatureAttribute::HEALTH, spillToApply, true, true, false);
			}
		}

		// Apply the damage to the defender agent or player
		defender->inflictDamage(attackerTanO, attribute, (int)damage, true, true, false);
	}

	return damage;
}

// Calculate Weapon Speed

float CombatManager::calculateWeaponAttackSpeed(CreatureObject* attacker, WeaponObject* weapon, float skillSpeedRatio) const {
	if (weapon == nullptr) {
		return 4.0f;
	}

	int speedMod = getSpeedModifier(attacker, weapon);
	float jediSpeed = attacker->getSkillMod("combat_haste") / 100.0f;

	float attackSpeed = (1.0f - ((float)speedMod / 100.0f)) * skillSpeedRatio * weapon->getAttackSpeed();

	if (jediSpeed > 0)
		attackSpeed = attackSpeed - (attackSpeed * jediSpeed);

	return Math::max(attackSpeed, 1.0f);
}

// Fly Text - Miss, Counterattack, Block, Hit Location
void CombatManager::doMiss(TangibleObject* attacker, WeaponObject* weapon, CreatureObject* defender, const CreatureAttackData& data, int damage) const {
	if (defender == nullptr)
		return;

	defender->showFlyText("combat_effects", "miss", 0xFF, 0xFF, 0xFF);

	if (data.getCommandCRC() == STRING_HASHCODE("concealshot") && attacker != nullptr && attacker->isPlayerCreature() && defender->isAiAgent()) {
		AiAgent* agent = defender->asAiAgent();

		if (agent != nullptr) {
			VectorMap<uint64, int>* targetMissCount = agent->getTargetMissCount();
			if (targetMissCount != nullptr) {
				uint64 attackerID = attacker->getObjectID();

				Locker agentLock(agent);

				if (targetMissCount->contains(attackerID)) {
					for (int i = 0; i < targetMissCount->size(); i++){
						uint64 listTarget = targetMissCount->elementAt(i).getKey();

						if (listTarget == attackerID) {
							int missCount = targetMissCount->elementAt(i).getValue();

							agent->setTargetMissCount(attackerID, missCount + 1);
							break;
						}
					}
				} else {
					agent->addTargetMissCount(attackerID, 1);
				}
			}
		}
	}
}

void CombatManager::doCounterAttack(TangibleObject* attacker, WeaponObject* weapon, CreatureObject* defender, int damage) const {
	defender->showFlyText("combat_effects", "counterattack", 0, 0xFF, 0);
}

void CombatManager::doBlock(TangibleObject* attacker, WeaponObject* weapon, CreatureObject* defender, int damage) const {
	defender->showFlyText("combat_effects", "block", 0, 0xFF, 0);
}

void CombatManager::doDodge(TangibleObject* attacker, WeaponObject* weapon, CreatureObject* defender, int damage) const {
	defender->doCombatAnimation(STRING_HASHCODE("dodge"));
	defender->showFlyText("combat_effects", "dodge", 0, 0xFF, 0);
}

void CombatManager::showHitLocationFlyText(CreatureObject* attacker, CreatureObject* defender, uint8 location) const {
	if (defender->isVehicleObject())
		return;

	ShowFlyText* fly = nullptr;
	switch (location) {
	case HIT_HEAD:
		fly = new ShowFlyText(defender, "combat_effects", "hit_head", 0, 0, 0xFF, 1.0f);
		break;
	case HIT_BODY:
		fly = new ShowFlyText(defender, "combat_effects", "hit_body", 0xFF, 0, 0, 1.0f);
		break;
	case HIT_LARM:
		fly = new ShowFlyText(defender, "combat_effects", "hit_larm", 0xFF, 0, 0, 1.0f);
		break;
	case HIT_RARM:
		fly = new ShowFlyText(defender, "combat_effects", "hit_rarm", 0xFF, 0, 0, 1.0f);
		break;
	case HIT_LLEG:
		fly = new ShowFlyText(defender, "combat_effects", "hit_lleg", 0, 0xFF, 0, 1.0f);
		break;
	case HIT_RLEG:
		fly = new ShowFlyText(defender, "combat_effects", "hit_rleg", 0, 0xFF, 0, 1.0f);
		break;
	}

	if (fly != nullptr)
		attacker->sendMessage(fly);
}

// Special Attack Cost

bool CombatManager::applySpecialAttackCost(CreatureObject* attacker, WeaponObject* weapon, const CreatureAttackData& data) const {
	if (attacker->isAiAgent() || data.isForceAttack())
		return true;

	float force = weapon->getForceCost() * data.getForceCostMultiplier();

	if (force > 0) { // Need Force check first otherwise it can be spammed.
		ManagedReference<PlayerObject*> playerObject = attacker->getPlayerObject();
		if (playerObject != nullptr) {
			if (playerObject->getForcePower() <= force) {
				attacker->sendSystemMessage("@jedi_spam:no_force_power");
				return false;
			} else {
				playerObject->setForcePower(playerObject->getForcePower() - force);
				VisibilityManager::instance()->increaseVisibility(attacker, data.getCommand()->getVisMod()); // Give visibility
			}
		}
	}

	float health = weapon->getHealthAttackCost() * data.getHealthCostMultiplier();
	float action = weapon->getActionAttackCost() * data.getActionCostMultiplier();
	float mind = weapon->getMindAttackCost() * data.getMindCostMultiplier();

	health = attacker->calculateCostAdjustment(CreatureAttribute::STRENGTH, health);
	action = attacker->calculateCostAdjustment(CreatureAttribute::QUICKNESS, action);
	mind = attacker->calculateCostAdjustment(CreatureAttribute::FOCUS, mind);

	if (attacker->getHAM(CreatureAttribute::HEALTH) <= health)
		return false;

	if (attacker->getHAM(CreatureAttribute::ACTION) <= action)
		return false;

	if (attacker->getHAM(CreatureAttribute::MIND) <= mind)
		return false;

	if (health > 0)
		attacker->inflictDamage(attacker, CreatureAttribute::HEALTH, health, true, true, true);

	if (action > 0)
		attacker->inflictDamage(attacker, CreatureAttribute::ACTION, action, true, true, true);

	if (mind > 0)
		attacker->inflictDamage(attacker, CreatureAttribute::MIND, mind, true, true, true);

	return true;
}

// Apply States
void CombatManager::applyStates(CreatureObject* creature, CreatureObject* targetCreature, DefenderHitList* hitList, const CreatureAttackData& data) const {
    ProfessionEffectContext professionEffects(creature, data.getCommand());
	const VectorMap<uint8, StateEffect>* stateEffects = data.getStateEffects();
	int stateAccuracyBonus = data.getStateAccuracyBonus();

	if (targetCreature->isInvulnerable()) {
		return;
	}

	Locker statelock(targetCreature, creature);

	int playerLevel = 0;

	if (targetCreature->isPlayerCreature()) {
		ZoneServer* server = targetCreature->getZoneServer();

		if (server != nullptr) {
			PlayerManager* pManager = server->getPlayerManager();

			if (pManager != nullptr) {
				playerLevel = pManager->calculatePlayerLevel(targetCreature) - 5;
			}
		}
	}

#ifdef DEBUG_STATES
	StringBuffer stateDebug;
	stateDebug << "---------- Starting state application Calculation --------- Player Level: " << playerLevel << "\n";
#endif

	// loop through all the states in the command
	for (int i = 0; i < stateEffects->size(); i++) {
		const StateEffect& effect = stateEffects->get(i);
		bool failed = false;
		uint8 effectType = effect.getEffectType();

#ifdef DEBUG_STATES
		stateDebug << "- Type: " << effectType << "\n";
#endif

		float accuracyMod = effect.getStateChance() + stateAccuracyBonus;
		if (data.isStateOnlyAttack()) {
			accuracyMod += creature->getSkillMod(data.getCommand()->getAccuracySkillMod());
		}

#ifdef DEBUG_STATES
		stateDebug << "- Accuracy Mod: " << accuracyMod << "\n";
#endif

		// Check for state immunity.
		if (targetCreature->hasEffectImmunity(effectType)) {
			failed = true;
#ifdef DEBUG_STATES
			stateDebug << " -- FAILED DUE TO IMMUNITY -- \n";
#endif
		}

		if (!failed) {
			const Vector<String>& exclusionTimers = effect.getDefenderExclusionTimers();

			// loop through any exclusion timers
			for (int j = 0; j < exclusionTimers.size(); j++) {
				if (!targetCreature->checkCooldownRecovery(exclusionTimers.get(j))) {
					failed = true;
				}
			}
		}

		float targetDefense = 0.f;

		// if recovery timer conditions aren't satisfied, it won't matter
		if (!failed) {
			const Vector<String>& defenseMods = effect.getDefenderStateDefenseModifiers();
			// add up all defenses against the state the target has
			for (int j = 0; j < defenseMods.size(); j++) {
				targetDefense += targetCreature->getSkillMod(defenseMods.get(j));
			}

#ifdef DEBUG_STATES
			stateDebug << " - Target Defense Base = " << targetDefense << "\n";
#endif

			targetDefense /= 1.5;

#ifdef DEBUG_STATES
			stateDebug << " - Target Defense /= 1.5 = " << targetDefense << "\n";
#endif

			targetDefense += playerLevel;

#ifdef DEBUG_STATES
			stateDebug << " - Target Defense + playerLevel = " << targetDefense << "\n";
#endif

			// Run roll to check against
			int roll = System::random(100);

#ifdef DEBUG_STATES
			stateDebug << " - Roll = " << roll << "\n";
#endif

			// Players are able to be state immune.
			int calc = (int)(accuracyMod - targetDefense);

#ifdef DEBUG_STATES
			stateDebug << " - Calc = " << calc << "\n";
#endif

			if (roll > calc) {
				failed = true;

#ifdef DEBUG_STATES
				stateDebug << " -- ROLL FAILED -- \n";
#endif
			}

			// no reason to apply jedi defenses if primary defense was successful
			// and only perform extra rolls if the character is a Jedi
			if (!failed && targetCreature->isPlayerCreature() && targetCreature->getPlayerObject()->isJedi()) {
				const Vector<String>& jediMods = effect.getDefenderJediStateDefenseModifiers();
				// second chance for jedi, roll against their special defenses jedi_state_defense & resistance_states
				for (int j = 0; j < jediMods.size(); j++) {
					targetDefense = targetCreature->getSkillMod(jediMods.get(j));

					targetDefense /= 1.5;
					targetDefense += playerLevel;

					calc = (int)(accuracyMod - targetDefense);

					if (roll > calc) {
						failed = true;
						break;
					}
				}
			}
		}

		if (!failed) {
			if (effectType == CommandEffect::NEXTATTACKDELAY) {
				StringIdChatParameter stringId("combat_effects", "delay_applied_other");
				stringId.setTT(targetCreature->getObjectID());
				stringId.setDI(effect.getStateLength());
				creature->sendSystemMessage(stringId);
			}

#ifdef DEBUG_STATES
			stateDebug << " -- RULL SUCCESS -- Effect applied with a strength of: " << effect.getStateStrength() + stateAccuracyBonus << "\n";
#endif

			data.getCommand()->applyEffect(creature, targetCreature, effectType, effect.getStateStrength() + stateAccuracyBonus);

			if (data.changesDefenderPosture()) {
				targetCreature->updatePostures(true);
			}
		}

		// can move this to scripts, but only these states have fail messages
		if (failed) {
			switch (effectType) {
			case CommandEffect::KNOCKDOWN:
				if (!targetCreature->checkKnockdownRecovery() && targetCreature->getPosture() != CreaturePosture::UPRIGHT)
					targetCreature->setPosture(CreaturePosture::UPRIGHT);
				creature->sendSystemMessage("@cbt_spam:knockdown_fail");
				break;
			case CommandEffect::POSTUREDOWN:
				if (!targetCreature->checkPostureDownRecovery() && targetCreature->getPosture() != CreaturePosture::UPRIGHT)
					targetCreature->setPosture(CreaturePosture::UPRIGHT);
				creature->sendSystemMessage("@cbt_spam:posture_change_fail");
				break;
			case CommandEffect::POSTUREUP:
				if (!targetCreature->checkPostureUpRecovery() && targetCreature->getPosture() != CreaturePosture::UPRIGHT)
					targetCreature->setPosture(CreaturePosture::UPRIGHT);
				creature->sendSystemMessage("@cbt_spam:posture_change_fail");
				break;
			case CommandEffect::NEXTATTACKDELAY:
				if (data.getCommand()->getNameCRC() != STRING_HASHCODE("panicshot"))
					targetCreature->showFlyText("combat_effects", "warcry_miss", 0xFF, 0, 0);

				creature->sendSystemMessage("@combat_effects:combat_delay_resist");
				break;
			case CommandEffect::INTIMIDATE:
				targetCreature->showFlyText("combat_effects", "intimidated_miss", 0xFF, 0, 0);
				break;
			default:
				break;
			}
		}

		// now check combat equilibrium
		if (!failed && (effectType == CommandEffect::KNOCKDOWN || effectType == CommandEffect::POSTUREDOWN || effectType == CommandEffect::POSTUREUP)) {
			int combatEquil = targetCreature->getSkillMod("combat_equillibrium");

			if (combatEquil > 100) {
				combatEquil = 100;
			}

			if ((combatEquil >> 1) > (int)System::random(100) && !targetCreature->isDead() && !targetCreature->isIntimidated()) {
				targetCreature->setPosture(CreaturePosture::UPRIGHT, false, true);
			}
		}

		// Send Combat Spam for state-only attacks.
		if (data.isStateOnlyAttack()) {
			if (failed) {
				data.getCommand()->sendAttackCombatSpam(creature, targetCreature, MISS, 0, data);
			} else {
				data.getCommand()->sendAttackCombatSpam(creature, targetCreature, HIT, 0, data);
			}
		}

#ifdef DEBUG_STATES
		stateDebug << "---------- End of calc --------- \n";
		info(true) << stateDebug.toString();
#endif
	}
}

// Cone AoE attack angle
bool CombatManager::checkConeAngle(SceneObject* target, float angle, float creatureVectorX, float creatureVectorY, float directionVectorX, float directionVectorY) const {
	float Target1 = target->getPositionX() - creatureVectorX;
	float Target2 = target->getPositionY() - creatureVectorY;

	float resAngle = atan2(Target2, Target1) - atan2(directionVectorY, directionVectorX);
	float degrees = resAngle * 180 / M_PI;

	float coneAngle = angle / 2;

	if (degrees > coneAngle || degrees < -coneAngle) {
		return false;
	}

	return true;
}

/*

	Player Duels

*/

void CombatManager::requestDuel(CreatureObject* player, CreatureObject* targetPlayer) const {
	/* Pre: player != targetPlayer and not nullptr; player is locked
	 * Post: player requests duel to targetPlayer
	 */

	Locker clocker(targetPlayer, player);

	PlayerObject* ghost = player->getPlayerObject();
	PlayerObject* targetGhost = targetPlayer->getPlayerObject();

	if (ghost->requestedDuelTo(targetPlayer)) {
		StringIdChatParameter stringId("duel", "already_challenged");
		stringId.setTT(targetPlayer->getObjectID());
		player->sendSystemMessage(stringId);

		return;
	}

	player->debug() << "requesting duel with " << targetPlayer->getObjectID();

	ghost->addToDuelList(targetPlayer);

	if (targetGhost->requestedDuelTo(player)) {
		BaseMessage* pvpstat = new UpdatePVPStatusMessage(targetPlayer, player, targetPlayer->getPvpStatusBitmask() | ObjectFlag::ATTACKABLE | ObjectFlag::AGGRESSIVE);
		player->sendMessage(pvpstat);

		for (int i = 0; i < targetGhost->getActivePetsSize(); i++) {
			ManagedReference<AiAgent*> pet = targetGhost->getActivePet(i);

			if (pet != nullptr) {
				BaseMessage* petpvpstat = new UpdatePVPStatusMessage(pet, player, pet->getPvpStatusBitmask() | ObjectFlag::ATTACKABLE | ObjectFlag::AGGRESSIVE);
				player->sendMessage(petpvpstat);
			}
		}

		StringIdChatParameter stringId("duel", "accept_self");
		stringId.setTT(targetPlayer->getObjectID());
		player->sendSystemMessage(stringId);

		BaseMessage* pvpstat2 = new UpdatePVPStatusMessage(player, targetPlayer, player->getPvpStatusBitmask() | ObjectFlag::ATTACKABLE | ObjectFlag::AGGRESSIVE);
		targetPlayer->sendMessage(pvpstat2);

		for (int i = 0; i < ghost->getActivePetsSize(); i++) {
			ManagedReference<AiAgent*> pet = ghost->getActivePet(i);

			if (pet != nullptr) {
				BaseMessage* petpvpstat = new UpdatePVPStatusMessage(pet, targetPlayer, pet->getPvpStatusBitmask() | ObjectFlag::ATTACKABLE | ObjectFlag::AGGRESSIVE);
				targetPlayer->sendMessage(petpvpstat);
			}
		}

		StringIdChatParameter stringId2("duel", "accept_target");
		stringId2.setTT(player->getObjectID());
		targetPlayer->sendSystemMessage(stringId2);
	} else {
		StringIdChatParameter stringId3("duel", "challenge_self");
		stringId3.setTT(targetPlayer->getObjectID());
		player->sendSystemMessage(stringId3);

		StringIdChatParameter stringId4("duel", "challenge_target");
		stringId4.setTT(player->getObjectID());
		targetPlayer->sendSystemMessage(stringId4);
	}
}

void CombatManager::requestEndDuel(CreatureObject* player, CreatureObject* targetPlayer) const {
	/* Pre: player != targetPlayer and not nullptr; player is locked
	 * Post: player requested to end the duel with targetPlayer
	 */

	Locker clocker(targetPlayer, player);

	PlayerObject* ghost = player->getPlayerObject();
	PlayerObject* targetGhost = targetPlayer->getPlayerObject();

	if (!ghost->requestedDuelTo(targetPlayer)) {
		StringIdChatParameter stringId("duel", "not_dueling");
		stringId.setTT(targetPlayer->getObjectID());
		player->sendSystemMessage(stringId);

		return;
	}

	player->debug() << "ending duel with " << targetPlayer->getObjectID();

	ghost->removeFromDuelList(targetPlayer);
	player->removeDefender(targetPlayer);

	if (targetGhost->requestedDuelTo(player)) {
		targetGhost->removeFromDuelList(player);
		targetPlayer->removeDefender(player);

		player->sendPvpStatusTo(targetPlayer);

		for (int i = 0; i < ghost->getActivePetsSize(); i++) {
			ManagedReference<AiAgent*> pet = ghost->getActivePet(i);

			if (pet != nullptr) {
				targetPlayer->removeDefender(pet);
				pet->sendPvpStatusTo(targetPlayer);

				ManagedReference<CreatureObject*> target = targetPlayer;

				Core::getTaskManager()->executeTask([=]() {
					 Locker locker(pet);

					 pet->removeDefender(target);
				 }, "PetRemoveDefenderLambda");
			}
		}

		StringIdChatParameter stringId("duel", "end_self");
		stringId.setTT(targetPlayer->getObjectID());
		player->sendSystemMessage(stringId);

		targetPlayer->sendPvpStatusTo(player);

		for (int i = 0; i < targetGhost->getActivePetsSize(); i++) {
			ManagedReference<AiAgent*> pet = targetGhost->getActivePet(i);

			if (pet != nullptr) {
				player->removeDefender(pet);
				pet->sendPvpStatusTo(player);

				ManagedReference<CreatureObject*> play = player;

				Core::getTaskManager()->executeTask([=]() {
					 Locker locker(pet);

					 pet->removeDefender(play);
				 }, "PetRemoveDefenderLambda2");
			}
		}

		StringIdChatParameter stringId2("duel", "end_target");
		stringId2.setTT(player->getObjectID());
		targetPlayer->sendSystemMessage(stringId2);
	}
}

void CombatManager::freeDuelList(CreatureObject* player, bool spam) const {
	/* Pre: player not nullptr and is locked
	 * Post: player removed and warned all of the objects from its duel list
	 */
	PlayerObject* ghost = player->getPlayerObject();

	if (ghost == nullptr || ghost->isDuelListEmpty())
		return;

	player->debug("freeing duel list");

	while (ghost->getDuelListSize() != 0) {
		ManagedReference<CreatureObject*> targetPlayer = ghost->getDuelListObject(0);
		PlayerObject* targetGhost = targetPlayer->getPlayerObject();

		if (targetPlayer != nullptr && targetGhost != nullptr && targetPlayer.get() != player) {
			try {
				Locker clocker(targetPlayer, player);

				ghost->removeFromDuelList(targetPlayer);
				player->removeDefender(targetPlayer);

				if (targetGhost->requestedDuelTo(player)) {
					targetGhost->removeFromDuelList(player);
					targetPlayer->removeDefender(player);

					player->sendPvpStatusTo(targetPlayer);

					for (int i = 0; i < ghost->getActivePetsSize(); i++) {
						ManagedReference<AiAgent*> pet = ghost->getActivePet(i);

						if (pet != nullptr) {
							targetPlayer->removeDefender(pet);
							pet->sendPvpStatusTo(targetPlayer);

							Core::getTaskManager()->executeTask([=]() {
								 Locker locker(pet);

								 pet->removeDefender(targetPlayer);
							 }, "PetRemoveDefenderLambda3");
						}
					}

					if (spam) {
						StringIdChatParameter stringId("duel", "end_self");
						stringId.setTT(targetPlayer->getObjectID());
						player->sendSystemMessage(stringId);
					}

					targetPlayer->sendPvpStatusTo(player);

					for (int i = 0; i < targetGhost->getActivePetsSize(); i++) {
						ManagedReference<AiAgent*> pet = targetGhost->getActivePet(i);

						if (pet != nullptr) {
							player->removeDefender(pet);
							pet->sendPvpStatusTo(player);

							ManagedReference<CreatureObject*> play = player;

							Core::getTaskManager()->executeTask([=]() {
								 Locker locker(pet);

								 pet->removeDefender(play);
							 }, "PetRemoveDefenderLambda4");
						}
					}

					if (spam) {
						StringIdChatParameter stringId2("duel", "end_target");
						stringId2.setTT(player->getObjectID());
						targetPlayer->sendSystemMessage(stringId2);
					}
				}

			} catch (ObjectNotDeployedException& e) {
				ghost->removeFromDuelList(targetPlayer);

				System::out << "Exception on CombatManager::freeDuelList()\n" << e.getMessage() << "\n";
			}
		}
	}
}

void CombatManager::declineDuel(CreatureObject* player, CreatureObject* targetPlayer) const {
	/* Pre: player != targetPlayer and not nullptr; player is locked
	 * Post: player declined Duel to targetPlayer
	 */

	Locker clocker(targetPlayer, player);

	PlayerObject* ghost = player->getPlayerObject();
	PlayerObject* targetGhost = targetPlayer->getPlayerObject();

	if (targetGhost->requestedDuelTo(player)) {
		targetGhost->removeFromDuelList(player);

		StringIdChatParameter stringId("duel", "cancel_self");
		stringId.setTT(targetPlayer->getObjectID());
		player->sendSystemMessage(stringId);

		StringIdChatParameter stringId2("duel", "cancel_target");
		stringId2.setTT(player->getObjectID());
		targetPlayer->sendSystemMessage(stringId2);

		player->debug() << "declined duel with " << targetPlayer->getObjectID();
	}
}

bool CombatManager::areInDuel(CreatureObject* player1, CreatureObject* player2) const {
	PlayerObject* ghost1 = player1->getPlayerObject().get();
	PlayerObject* ghost2 = player2->getPlayerObject().get();

	if (ghost1 != nullptr && ghost2 != nullptr) {
		if (ghost1->requestedDuelTo(player2) && ghost2->requestedDuelTo(player1))
			return true;
	}

	return false;
}

bool CombatManager::hasActiveDuelChallenge(CreatureObject* challenger, CreatureObject* targetPlayer) const {
	auto challengerGhost = challenger->getPlayerObject().get();

	if (challengerGhost != nullptr && challengerGhost->requestedDuelTo(targetPlayer))
		return true;

	return false;
}

// Check for Temporary Enemy Flags

void CombatManager::checkForTefs(CreatureObject* attacker, CreatureObject* defender, bool* shouldGcwCrackdownTef, bool* shouldGcwTef, bool* shouldBhTef) const {
	if (*shouldGcwCrackdownTef && *shouldGcwTef && *shouldBhTef) {
		return;
	}

	ManagedReference<CreatureObject*> attackingCreature = nullptr;
	ManagedReference<CreatureObject*> targetCreature = defender->isPet() || defender->isVehicleObject() ? defender->getLinkedCreature() : defender;

	if (attacker->isPet()) {
		ManagedReference<PetControlDevice*> controlDevice = attacker->getControlDevice().get().castTo<PetControlDevice*>();

		if (controlDevice != nullptr) {
			ManagedReference<SceneObject*> lastCommander = controlDevice->getLastCommander().get();

			if (lastCommander != nullptr && lastCommander->isCreatureObject()) {
				attackingCreature = lastCommander->asCreatureObject();
			} else {
				attackingCreature = attacker->getLinkedCreature();
			}
		}
	} else {
		attackingCreature = attacker;
	}

	if (attackingCreature != nullptr && targetCreature != nullptr) {
		bool covertOvert = ConfigManager::instance()->useCovertOvertSystem();
		uint32 targetFaction = targetCreature->getFaction();

		if (covertOvert && !areInDuel(attackingCreature, targetCreature) && targetFaction > 0 && attackingCreature->getFaction() != targetFaction && attackingCreature->getFactionStatus() >= FactionStatus::COVERT) {
			*shouldGcwTef = true;
		}

		if (attackingCreature->isPlayerCreature() && targetCreature->isPlayerCreature() && !areInDuel(attackingCreature, targetCreature)) {
			if (!(*shouldGcwTef) && !covertOvert) {
				if (attackingCreature->getFaction() != targetCreature->getFaction() && attackingCreature->getFactionStatus() == FactionStatus::OVERT && targetCreature->getFactionStatus() == FactionStatus::OVERT) {
					*shouldGcwTef = true;
				}
			}

			if (!(*shouldBhTef)) {
				if (attackingCreature->hasBountyMissionFor(targetCreature) || targetCreature->hasBountyMissionFor(attackingCreature)) {
					*shouldBhTef = true;
				}
			}
		}

		if (!(*shouldGcwCrackdownTef)) {
			if (attackingCreature->isPlayerObject() && targetCreature->isAiAgent()) {
				Reference<PlayerObject*> ghost = attackingCreature->getPlayerObject();

				if (ghost->hasCrackdownTefTowards(targetCreature->getFaction())) {
					*shouldGcwCrackdownTef = true;
				}
			}
			if (targetCreature->isPlayerObject() && attackingCreature->isAiAgent()) {
				Reference<PlayerObject*> ghost = targetCreature->getPlayerObject();

				if (ghost->hasCrackdownTefTowards(attackingCreature->getFaction())) {
					*shouldGcwCrackdownTef = true;
				}
			}
		}
	}
}

void CombatManager::initializeDefaultAttacks() {
	defaultRangedAttacks.add(STRING_HASHCODE("fire_1_single_light"));
	defaultRangedAttacks.add(STRING_HASHCODE("fire_1_single_medium"));
	defaultRangedAttacks.add(STRING_HASHCODE("fire_1_single_light_face"));
	defaultRangedAttacks.add(STRING_HASHCODE("fire_1_single_medium_face"));

	defaultRangedAttacks.add(STRING_HASHCODE("fire_3_single_light"));
	defaultRangedAttacks.add(STRING_HASHCODE("fire_3_single_medium"));
	defaultRangedAttacks.add(STRING_HASHCODE("fire_3_single_light_face"));
	defaultRangedAttacks.add(STRING_HASHCODE("fire_3_single_medium_face"));

	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_left_light_0"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_center_light_0"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_right_light_0"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_left_light_0"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_center_light_0"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_right_light_0"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_left_light_0"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_right_light_0"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_center_light_0"));

	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_left_medium_0"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_center_medium_0"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_right_medium_0"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_left_medium_0"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_center_medium_0"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_right_medium_0"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_left_medium_0"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_right_medium_0"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_center_medium_0"));

	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_left_light_1"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_center_light_1"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_right_light_1"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_left_light_1"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_center_light_1"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_right_light_1"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_left_light_1"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_right_light_1"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_center_light_1"));

	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_left_medium_1"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_center_medium_1"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_right_medium_1"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_left_medium_1"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_center_medium_1"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_right_medium_1"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_left_medium_1"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_right_medium_1"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_center_medium_1"));

	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_left_light_2"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_center_light_2"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_right_light_2"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_left_light_2"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_center_light_2"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_right_light_2"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_left_light_2"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_right_light_2"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_center_light_2"));

	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_left_medium_2"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_center_medium_2"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_right_medium_2"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_left_medium_2"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_center_medium_2"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_right_medium_2"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_left_medium_2"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_right_medium_2"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_center_medium_2"));

	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_left_light_3"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_center_light_3"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_right_light_3"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_left_light_3"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_center_light_3"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_right_light_3"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_left_light_3"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_right_light_3"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_center_light_3"));

	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_left_medium_3"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_center_medium_3"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_high_right_medium_3"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_left_medium_3"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_center_medium_3"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_mid_right_medium_3"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_left_medium_3"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_right_medium_3"));
	defaultMeleeAttacks.add(STRING_HASHCODE("attack_low_center_medium_3"));
}
