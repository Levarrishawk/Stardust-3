/*
 * DamageOverTime.h
 *
 *  Created on: 04/06/2010
 *      Author: victor
 */

#ifndef DAMAGEOVERTIME_H_
#define DAMAGEOVERTIME_H_

#include "engine/engine.h"

#include "engine/util/json_utils.h"
#include "server/zone/managers/skill/ProfessionEffectProvenance.h"

namespace server {
namespace zone {
namespace objects {
namespace creature {
class CreatureObject;
}
namespace player { class PlayerObject; }
} // namespace objects
} // namespace zone
} // namespace server

using namespace server::zone::objects::creature;
using namespace server::zone::objects::player;

class DamageOverTime : public Serializable, public Logger {
	// Named fields require Variable. Keep the normal managed object ID encoding.
	class SerializableEffectSource final : public ManagedReference<PlayerObject*>, public Variable {
	public:
		bool toBinaryStream(ObjectOutputStream* stream) override;
		bool parseFromBinaryStream(ObjectInputStream* stream) override;
	};

protected:
	uint64 attackerID;
	uint64 type;
	uint8 attribute;
	int strength;
	uint32 duration;

	SerializableTime applied;
	SerializableTime expires;
	SerializableTime nextTick;
	int secondaryStrength;
    ProfessionEffects::Lifetime professionEffectLifetime;
	SerializableString professionEffectProvenance;
	SerializableEffectSource professionEffectSource;
    WeakReference<CreatureObject*> professionEffectRecipient;
    bool professionEffectRegistered = false;
	SerializableString professionCombatLease;
	Vector<ManagedReference<PlayerObject*>> professionCombatPlayers;

public:
	DamageOverTime();
	~DamageOverTime();
	DamageOverTime(CreatureObject* attacker, uint64 tp, uint8 attrib, uint32 str, uint32 dur, int secondaryStr = 0);

	DamageOverTime(const DamageOverTime& dot);
	DamageOverTime& operator=(const DamageOverTime& dot);

	void addSerializableVariables();

	/*bool toBinaryStream(ObjectOutputStream* stream);
	bool parseFromBinaryStream(ObjectInputStream* stream);*/

	//~DamageOverTime();

	friend void to_json(nlohmann::json& j, const DamageOverTime& t);

	void activate();
	uint32 applyDot(CreatureObject* victim);
	uint32 initDot(CreatureObject* victim, CreatureObject* attacker);
	float reduceTick(float reduction);

    bool isProfessionEffectValid(PlayerObject* changing = nullptr, const String& candidate = "") const;
    void registerProfessionEffect(CreatureObject* recipient);
	void expireTick();
	void beginProfessionCombat(CreatureObject* victim, CreatureObject* attacker);
	void refreshProfessionCombat();
	void finishProfessionCombat(bool revokePending = true);

	void multiplyDuration(float multiplier);

	// damage methods
	inline uint32 doBleedingTick(CreatureObject* victim, CreatureObject* attacker);
	inline uint32 doFireTick(CreatureObject* victim, CreatureObject* attacker);
	inline uint32 doPoisonTick(CreatureObject* victim, CreatureObject* attacker);
	inline uint32 doDiseaseTick(CreatureObject* victim, CreatureObject* attacker);
	inline uint32 doForceChokeTick(CreatureObject* victim, CreatureObject* attacker);

	// Setters
	inline void setAttackerID(uint64 value) {
		attackerID = value;
	}

	inline void setType(uint64 value) {
		type = value;
	}

	inline void setAttribute(uint8 value) {
		attribute = value;
	}

	inline void setStrength(uint32 value) {
		strength = value;
	}

	inline void setDuration(uint32 seconds) {
		duration = seconds;
	}

	inline void setExpires(const Time& time) {
		expires = time;
	}

	inline void setNextTick(const Time& tick) {
		nextTick = tick;
	}

	inline void setSecondaryStrength(int str) {
		secondaryStrength = str;
	}

	// Getters
	inline uint64 getAttackerID() {
		return attackerID;
	}

	inline uint64 getType() {
		return type;
	}

	inline uint8 getAttribute() {
		return attribute;
	}

	inline uint32 getStrength() {
		return strength;
	}

	inline uint32 getDuration() {
		return duration;
	}

	inline bool isActivated() {
		return !expires.isPast();
	}

	inline bool isPast() const {
		return expires.isPast();
	}

	inline bool isFuture() {
		return expires.isFuture();
	}

	inline bool isPresent() {
		return expires.isPresent();
	}

	inline bool nextTickPast() {
		return nextTick.isPast();
	}

	inline Time getApplied() {
		return applied;
	}

	inline Time getNextTick() {
		return nextTick;
	}

	inline Time getExpires() {
		return expires;
	}

	inline int getSecondaryStrength() {
		return secondaryStrength;
	}
};

#endif /* DAMAGEOVERTIME_H_ */
