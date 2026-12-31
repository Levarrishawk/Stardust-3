#pragma once

#include "TrialBout.h"
#include "templates/params/creature/CreatureState.h"
#include "server/zone/objects/creature/buffs/BuffList.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/tangible/weapon/WeaponObject.h"
#include "server/zone/objects/creature/buffs/Buff.h"
#include "server/zone/objects/creature/buffs/BuffType.h"

namespace TrialOfEight {
inline bool armored(CreatureObject* actor) {
	for (int i = 0; i < actor->getSlottedObjectsSize(); ++i) {
		Reference<SceneObject*> piece = actor->getSlottedObject(i);
		if (piece != nullptr && (piece->isArmorObject() || piece->isPsgArmorObject())) return true;
	}
	return false;
}

inline bool bare(CreatureObject* actor) {
	auto weapon = actor->getWeapon();
	return weapon != nullptr && weapon == actor->getDefaultWeapon();
}

// Persist before Lua presentation. A logout between the command and the
// referee's tick must not turn a disqualification into a clean rematch.
inline void foul(CreatureObject* actor, const String& what) {
	const auto id = actor->getObjectID();
	if (!court().entrant(id) || !court().stop(id, Disqualified)) return;
	auto ghost = actor->getPlayerObject();
	if (ghost != nullptr) ghost->setScreenPlayData("ChandrilaTrial", "foul", what.isEmpty() ? String("a prohibited item") : what);
}

inline bool enhancement(Buff* buff) {
	const int type = buff->getBuffType();
	const uint32 crc = buff->getBuffCRC();
	if (type == BuffType::TRAP || buff->isTrapBuff()) return false;
	if (type == BuffType::MEDICAL || type == BuffType::PERFORMANCE || type == BuffType::FOOD ||
			crc == BuffCRC::SKILL_BUFF_POWERBOOST) return true;

	// Negative-only effects and control states are not a free cleanse.
	const auto* attributes = buff->getAttributeModifiers();
	const auto* mods = buff->getSkillModifiers();
	for (int i = 0; i < attributes->size(); ++i)
		if (attributes->elementAt(i).getValue() > 0) return true;
	for (int i = 0; i < mods->size(); ++i)
		if (mods->elementAt(i).getValue() > 0) return true;
	if (attributes->size() || mods->size()) return false;
	if (type == BuffType::STATE)
		return crc == Long::hashCode(CreatureState::BERSERK);
	return type == BuffType::SKILL || type == BuffType::JEDI || type == BuffType::INNATE ||
		type == BuffType::OTHER || buff->isSpiceBuff();
}

inline bool purge(CreatureObject* actor) {
	const auto* list = actor->getBuffList();
	int before[9];
	for (int i = 0; i < 9; ++i) before[i] = actor->getHAM(i);
	for (int i = list->getBuffListSize() - 1; i >= 0; --i) {
		ManagedReference<Buff*> buff = list->getBuffByIndex(i);
		if (buff != nullptr && enhancement(buff)) actor->removeBuff(buff->getBuffCRC());
	}
	for (int i = 0; i < 9; ++i) {
		const int maxValue = actor->getMaxHAM(i) - actor->getWounds(i);
		const int cap = before[i] < maxValue ? before[i] : maxValue;
		if (cap > 0 && actor->getHAM(i) > cap) actor->setHAM(i, cap, true);
	}
	for (int i = 0; i < list->getBuffListSize(); ++i) {
		ManagedReference<Buff*> buff = list->getBuffByIndex(i);
		if (buff != nullptr && enhancement(buff)) return false;
	}
	return true;
}
}
