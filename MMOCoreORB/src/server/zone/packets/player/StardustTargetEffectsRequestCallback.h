#ifndef STARDUST_TARGET_EFFECTS_REQUEST_CALLBACK_H_
#define STARDUST_TARGET_EFFECTS_REQUEST_CALLBACK_H_

#include "StardustTargetEffects.h"
#include "server/zone/packets/MessageCallback.h"
#include "server/zone/CloseObjectsVector.h"
#include "server/zone/ZoneServer.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/creature/buffs/BuffList.h"
#include "server/zone/objects/creature/commands/effect/CommandEffect.h"
#include "server/zone/objects/creature/damageovertime/DamageOverTimeList.h"
#include "server/zone/objects/creature/buffs/PrivateBuff.h"
#include "server/zone/objects/creature/buffs/ForceWeakenDebuff.h"
#include "server/zone/objects/creature/buffs/SpiceDownerBuff.h"

class StardustTargetEffectsRequestCallback : public MessageCallback {
	uint64 subject = 0;
	uint32 serial = 0;

	static byte displayKind(Buff* buff) {
		if (buff->getBuffType() == BuffType::STATE) {
			for (byte bit = 0; bit < 64; ++bit) {
				if (Long::hashCode(uint64(1) << bit) == buff->getBuffCRC())
					return 2 + bit;
			}
		}
		return buff->isTrapBuff() || dynamic_cast<SpiceDownerBuff*>(buff) != nullptr
			|| dynamic_cast<ForceWeakenDebuff*>(buff) != nullptr
			|| buff->getBuffCRC() == BuffCRC::FORCE_RANK_SUFFERING;
	}

	static void collect(CreatureObject* target, StardustTargetEffects::Snapshot& snapshot) {
		using namespace StardustTargetEffects;
		PlayerObject* ghost = target->getPlayerObject();
		if (ghost != nullptr) {
			if (ghost->hasCrackdownTef())
				snapshot.add(crackdownTefModifier, -ghost->getLastGcwCrackdownCombatActionTimestamp().miliDifference() / 1000.0f, 1);
			snapshot.add(gcwTefModifier, -ghost->getLastGcwPvpCombatActionTimestamp().miliDifference() / 1000.0f, 1);
			snapshot.add(bountyTefModifier, -ghost->getLastBhPvpCombatActionTimestamp().miliDifference() / 1000.0f, 1);
			snapshot.add(pvpAreaTefModifier, -ghost->getLastPvpAreaCombatActionTimestamp().miliDifference() / 1000.0f, 1);
		}

		VectorMap<uint64, float> durations;
		auto dots = target->getDamageOverTimeList();
		if (dots != nullptr)
			dots->getRemainingDurations(durations);
		for (int i = 0; i < durations.size(); ++i) {
			auto& dot = durations.elementAt(i);
			const auto state = dot.getKey();
			if (state == CommandEffect::FORCECHOKE) {
				snapshot.add("forcechoke"_hashCode, dot.getValue(), 1);
			} else {
				for (byte bit = 0; bit < 64; ++bit) {
					if (state == (uint64(1) << bit)) {
						snapshot.add(Long::hashCode(state), dot.getValue(), 2 + bit);
						break;
					}
				}
			}
		}

		const BuffList* buffs = target->getBuffList();
		for (int i = 0; buffs != nullptr && i < buffs->getBuffListSize(); ++i) {
			ManagedReference<Buff*> buff = buffs->getBuffByIndex(i);
			if (buff != nullptr && dynamic_cast<PrivateBuff*>(buff.get()) == nullptr
					&& buff->getBuffCRC() != "private_feign_damage_buff"_hashCode)
				snapshot.add(buff->getBuffCRC(), buff->getTimeLeft(), displayKind(buff));
		}
	}

public:
	StardustTargetEffectsRequestCallback(ZoneClientSession* client, ZoneProcessServer* server)
		: MessageCallback(client, server) {}

	void parse(Message* message) override {
		subject = message->parseLong();
		serial = message->parseInt();
	}

	void run() override {
		ManagedReference<CreatureObject*> viewer = client->getPlayer();
		if (viewer == nullptr || !subject || !serial)
			return;

		Locker viewerLock(viewer);
		if (viewer->getTargetID() != subject || viewer->getObjectID() == subject ||
				viewer->getZone() == nullptr || viewer->getZoneServer() == nullptr ||
				!viewer->checkCooldownRecovery("stardustTargetEffects"))
			return;

		viewer->updateCooldownTimer("stardustTargetEffects", 250);
		ManagedReference<SceneObject*> object = viewer->getZoneServer()->getObject(subject);
		if (object == nullptr || !object->isCreatureObject())
			return;

		CreatureObject* target = object->asCreatureObject();
		if (target == nullptr)
			return;
		Locker targetLock(target, viewer);
		auto nearby = viewer->getCloseObjects();
		auto snapshot = new StardustTargetEffects::Snapshot(subject, serial);
		if (client->getPlayer().get() == viewer.get() && viewer->getTargetID() == subject &&
				viewer->getZone() != nullptr && target->getZone() == viewer->getZone() &&
				nearby != nullptr && nearby->contains(target) && !target->isInvisible())
			collect(target, *snapshot);

		viewer->sendMessage(snapshot);
	}
};

#endif
