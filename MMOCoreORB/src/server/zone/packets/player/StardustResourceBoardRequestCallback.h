#ifndef STARDUST_RESOURCE_BOARD_REQUEST_CALLBACK_H_
#define STARDUST_RESOURCE_BOARD_REQUEST_CALLBACK_H_

#include "StardustResourceBoard.h"
#include "server/zone/packets/MessageCallback.h"
#include "server/zone/Zone.h"
#include "server/zone/ZoneServer.h"
#include "server/zone/managers/resource/ResourceManager.h"
#include "server/zone/managers/resource/resourcespawner/ResourceSpawner.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/waypoint/WaypointObject.h"
#include "server/zone/managers/resource/resourcespawner/SurveyTask.h"
#include "server/zone/objects/player/sessions/survey/SurveySession.h"
#include "server/zone/objects/tangible/tool/SurveyTool.h"

class StardustResourceBoardRequestCallback : public MessageCallback {
	uint64 spawnID = 0;
	uint32 serial = 0;
	int x = 0, y = 0;
	String world;

	void status(CreatureObject* viewer, const char* code) const {
		viewer->sendMessage(new StardustResourceBoard::Reply(viewer->getObjectID(), serial,
				std::string("RB2 ") + world.toCharArray() + " " + code));
	}

	static const char* category(ResourceSpawn* spawn) {
		switch (spawn->getSurveyToolType()) {
		case SurveyTool::MINERAL: return "mineral";
		case SurveyTool::CHEMICAL: return "chemical";
		case SurveyTool::GAS: return "gas";
		case SurveyTool::FLORA: return "flora_resources";
		case SurveyTool::WATER: return "water";
		case SurveyTool::SOLAR: return "energy_renewable_unlimited_solar";
		case SurveyTool::WIND: return "energy_renewable_unlimited_wind";
		case SurveyTool::GEOTHERMAL: return "geothermal";
		case SurveyTool::FUSION: return "fusion";
		default: return spawn->isType("organic") ? "organic" : "other";
		}
	}

	std::string row(ResourceSpawn* spawn, unsigned stamp, bool byDroid) const {
		static const char* const keys[] = {
			"res_quality", "res_cold_resist", "res_conductivity", "res_decay_resist", "res_flavor",
			"res_heat_resist", "res_malleability", "res_potential_energy", "res_shock_resistance", "res_toughness"
		};
		int stats[10] = {-1, -1, -1, -1, -1, -1, -1, -1, -1, -1};
		for (int i = 0; i < 16; ++i) {
			String key;
			int value = spawn->getAttributeAndValue(key, i);
			if (key.isEmpty())
				break;
			for (int n = 0; n < 10; ++n)
				if (key == keys[n] && value >= 0 && value <= 1000)
					stats[n] = value;
		}
		std::ostringstream out;
		out << world.toCharArray() << ' ' << spawn->getObjectID() << ' ' << spawn->getName().toCharArray()
			<< ' ' << spawn->getType().toCharArray() << ' ' << (byDroid ? "droid-" : "") << category(spawn) << ' ' << stamp << " 1";
		for (int value : stats)
			out << ' ' << value;
		out << ' ' << StardustResourceBoard::Reports(spawn->getBoardReports(world).toCharArray()).encode();
		return out.str();
	}

	bool publish(CreatureObject* viewer, ResourceSpawn* spawn) {
		Locker spawnLock(spawn, viewer);
		if (client->getPlayer().get() != viewer || viewer->getZone() == nullptr ||
				viewer->getZone()->getZoneName() != world || !spawn->inShift() || spawn->getSpawnPool() == ResourcePool::NOPOOL)
			return false;

		ManagedReference<SurveySession*> session = viewer->getActiveSession(SessionFacadeType::SURVEY).castTo<SurveySession*>();
		if (session == nullptr)
			return false;

		Reference<SurveyTask*> task = session->getBoardSurveyTask().castTo<SurveyTask*>();
		if (task == nullptr)
			return false;

		const unsigned stamp = time(nullptr);
		const int percent = task->verifyBoardPeak(spawn, world, x, y, stamp);
		StardustResourceBoard::Reports reports(spawn->getBoardReports(world).toCharArray());
		if (!reports.publish({x, y, percent, stamp}))
			return false;

		spawn->setBoardReports(world, reports.encode().c_str());
		return true;
	}

public:
	StardustResourceBoardRequestCallback(ZoneClientSession* client, ZoneProcessServer* server)
		: MessageCallback(client, server) {}

	void parse(Message* message) override {
		const int remaining = message->size() - message->getOffset();
		if (remaining < 25 || remaining > 38)
			return;
		spawnID = message->parseLong();
		const uint32 request = message->parseInt();
		x = message->parseInt();
		y = message->parseInt();
		if (message->parseShort(message->getOffset()) != remaining - 22)
			return;
		world = message->parseAscii();
		if (world.length() == remaining - 22 && StardustResourceBoard::supported(world.toCharArray()))
			serial = request;
	}

	void run() override {
		ManagedReference<CreatureObject*> viewer = client->getPlayer();
		if (!serial || viewer == nullptr)
			return;
		Locker viewerLock(viewer);
		auto zoneServer = viewer->getZoneServer();
		if (client->getPlayer().get() != viewer.get() || zoneServer == nullptr || viewer->getZone() == nullptr ||
				!StardustResourceBoard::supported(viewer->getZone()->getZoneName().toCharArray()))
			return;

		if (!viewer->checkCooldownRecovery("stardustBoard") ||
				(spawnID && !viewer->checkCooldownRecovery("stardustBoardPost")))
			return status(viewer, "busy");
		viewer->updateCooldownTimer("stardustBoard", 300);
		if (spawnID)
			viewer->updateCooldownTimer("stardustBoardPost", 5000);

		ResourceManager* manager = zoneServer->getResourceManager();
		if (manager == nullptr || zoneServer->getZone(world) == nullptr)
			return status(viewer, "offline");

		// Hold the manager's read lock only while copying the active index.
		// A resource shift can then proceed without waiting for serialization.
		Vector<ManagedReference<ResourceSpawn*> > list;
		ManagedReference<ResourceSpawn*> target;
		{
			ReadLocker resourceLock(manager);
			auto spawner = manager->getResourceSpawner();
			auto map = spawner != nullptr ? spawner->getResourceMap() : nullptr;
			if (map == nullptr)
				return status(viewer, "offline");
			auto zoneMap = map->getZoneResourceList(world);
			for (int i = 0; zoneMap != nullptr && i < zoneMap->size(); ++i) {
				auto spawn = zoneMap->get(i);
				if (spawn == nullptr || !spawn->inShift())
					continue;
				if (list.size() >= 512)
					return status(viewer, "limit");
				list.add(spawn);
				if (spawnID == spawn->getObjectID())
					target = spawn;
			}
		}
		if (spawnID && (target == nullptr || !publish(viewer, target)))
			return status(viewer, "survey");

		const unsigned stamp = time(nullptr);
		unsigned index = 0;
		std::vector<std::string> rows;
		for (int i = 0; i < list.size(); ++i) {
			auto spawn = list.get(i);
			std::string encoded;
			{
				ReadLocker spawnLock(spawn);
				if (!spawn->inShift() || spawn->getSpawnPool() == ResourcePool::NOPOOL)
					continue;
				const String discovery = spawn->getBoardDiscovery(world);
				if (discovery.isEmpty())
					continue;
				encoded = row(spawn, stamp, discovery == "droid");
			}
			if (rows.size() == 12) {
				viewer->sendMessage(new StardustResourceBoard::Reply(viewer->getObjectID(), serial,
						StardustResourceBoard::page(world.toCharArray(), spawnID != 0, index++, false, rows)));
				rows.clear();
			}
			rows.push_back(encoded);
		}
		viewer->sendMessage(new StardustResourceBoard::Reply(viewer->getObjectID(), serial,
				StardustResourceBoard::page(world.toCharArray(), spawnID != 0, index, true, rows)));
	}
};

#endif
