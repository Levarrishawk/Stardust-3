/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions. */


#include "templates/params/creature/CreatureAttribute.h"
#include "templates/params/creature/CreatureState.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/creature/commands/effect/CommandEffect.h"
#include "DamageOverTime.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/managers/skill/SkillManager.h"
#include "server/zone/managers/skill/ProfessionCombatState.h"
#include "server/zone/managers/skill/ProfessionEffectContext.h"
#include "server/zone/ZoneServer.h"
#include "server/zone/managers/combat/CombatManager.h"

// #define DEBUG_DOTS

DamageOverTime::~DamageOverTime() {}

DamageOverTime::DamageOverTime() {
	setAttackerID(0);
	setType(CreatureState::BLEEDING);
	setAttribute(CreatureAttribute::HEALTH);
	strength = 0;
	setDuration(0);
	setExpires(Time((uint32) 0));
	setSecondaryStrength(0);
	addSerializableVariables();

	setLoggingName("DamageOverTime");
}

DamageOverTime::DamageOverTime(CreatureObject* attacker, uint64 tp, uint8 attrib, uint32 str, uint32 dur, int secondaryStrength) {
	setAttackerID(attacker != nullptr ? attacker->getObjectID() : 0);
    ProfessionEffectContext::snapshot(professionEffectProvenance, professionEffectSource);

	setType(tp);
	setAttribute(attrib);
	strength = str;
	setDuration(dur);
	setSecondaryStrength(secondaryStrength);
	applied.updateToCurrentTime();
	activate();

	addSerializableVariables();

	setLoggingName("DamageOverTime");
}

DamageOverTime::DamageOverTime(const DamageOverTime& dot) : Object(), Serializable(), Logger() {
	addSerializableVariables();

	attackerID = dot.attackerID;
	type = dot.type;
	attribute = dot.attribute;
	strength = dot.strength;
	duration = dot.duration;
	applied = dot.applied;
	expires = dot.expires;
	nextTick = dot.nextTick;
	secondaryStrength = dot.secondaryStrength;
    professionEffectLifetime = dot.professionEffectLifetime;
    professionEffectProvenance = dot.professionEffectProvenance;
    professionEffectSource = dot.professionEffectSource;
    professionEffectRecipient = dot.professionEffectRecipient;
    professionEffectRegistered = dot.professionEffectRegistered;
	professionCombatLease = dot.professionCombatLease;
	professionCombatPlayers = dot.professionCombatPlayers;

	setLoggingName("DamageOverTime");
}

DamageOverTime& DamageOverTime::operator=(const DamageOverTime& dot) {
	if (this == &dot)
		return *this;

	attackerID = dot.attackerID;
	type = dot.type;
	attribute = dot.attribute;
	strength = dot.strength;
	duration = dot.duration;
	applied = dot.applied;
	expires = dot.expires;
	nextTick = dot.nextTick;
	secondaryStrength = dot.secondaryStrength;
    professionEffectLifetime = dot.professionEffectLifetime;
    professionEffectProvenance = dot.professionEffectProvenance;
    professionEffectSource = dot.professionEffectSource;
    professionEffectRecipient = dot.professionEffectRecipient;
    professionEffectRegistered = dot.professionEffectRegistered;
	professionCombatLease = dot.professionCombatLease;
	professionCombatPlayers = dot.professionCombatPlayers;

	return *this;
}

bool DamageOverTime::SerializableEffectSource::toBinaryStream(ObjectOutputStream* stream) {
	return ManagedReference<PlayerObject*>::toBinaryStream(stream);
}

bool DamageOverTime::SerializableEffectSource::parseFromBinaryStream(ObjectInputStream* stream) {
	return ManagedReference<PlayerObject*>::parseFromBinaryStream(stream);
}

void DamageOverTime::addSerializableVariables() {
	addSerializableVariable("attackerID", &attackerID);
	addSerializableVariable("type", &type);
	addSerializableVariable("attribute", &attribute);
	addSerializableVariable("strength", &strength);
	addSerializableVariable("duration", &duration);
	addSerializableVariable("applied", &applied);
	addSerializableVariable("expires", &expires);
	addSerializableVariable("nextTick", &nextTick);
	addSerializableVariable("secondaryStrength", &secondaryStrength);
    addSerializableVariable("professionEffectProvenance", &professionEffectProvenance);
    addSerializableVariable("professionEffectSource", &professionEffectSource);
	addSerializableVariable("professionCombatLease", &professionCombatLease);
	addSerializableVariable("professionCombatPlayers", &professionCombatPlayers);
}

void to_json(nlohmann::json& j, const DamageOverTime& t) {
	j["attackerID"] = t.attackerID;
	j["type"] = t.type;
	j["attribute"] = t.attribute;
	j["strength"] = t.strength;
	j["duration"] = t.duration;
	j["applied"] = t.applied;
	j["expires"] = t.expires;
	j["nextTick"] = t.nextTick;
	j["secondaryStrength"] = t.secondaryStrength;
    j["professionEffectProvenance"] = t.professionEffectProvenance;
    j["professionEffectSource"] = t.professionEffectSource;
	j["professionCombatLease"] = t.professionCombatLease;
	j["professionCombatPlayers"] = t.professionCombatPlayers;
}

void DamageOverTime::beginProfessionCombat(CreatureObject* victim, CreatureObject* attacker) {
	if (victim == nullptr) return;
    registerProfessionEffect(victim);
    if (!professionCombatLease.isEmpty()) return;
	auto manager = SkillManager::instance();
	manager->collectProfessionCombatPlayers(victim, professionCombatPlayers);
	manager->collectProfessionCombatPlayers(attacker, professionCombatPlayers);
	if (professionCombatPlayers.isEmpty()) return;
	static AtomicLong sequence;
	// Victim/DOT locks serialize applications. Avoid a saved key after a clock rollback/restart.
	bool collision;
	do {
		StringBuffer key;
		key << "dot:" << victim->getObjectID() << ":" << applied.getMiliTime() << ":" << sequence.increment();
		professionCombatLease = key.toString();
		collision = false;
		for (int i = 0; i < professionCombatPlayers.size(); ++i) {
			ProfessionCombat::State state;
			auto player = professionCombatPlayers.get(i);
			if (player != nullptr && ProfessionCombat::decode(player->getProfessionCombatState().toCharArray(), state) &&
				state.leases.count(professionCombatLease.toCharArray())) collision = true;
		}
	} while (collision);
	refreshProfessionCombat();
}

void DamageOverTime::refreshProfessionCombat() {
	if (professionCombatLease.isEmpty()) return;
	for (int i = 0; i < professionCombatPlayers.size(); ++i) {
		auto player = professionCombatPlayers.get(i);
		if (player != nullptr && !player->_isMarkedForDeletion()) player->updateProfessionCombatLease(professionCombatLease, expires.getMiliTime(), false);
	}
}

void DamageOverTime::finishProfessionCombat(bool revokePending) {
    if (revokePending) professionEffectLifetime.revoke();
    if (professionEffectRegistered) {
        SkillManager::instance()->releaseProfessionEffect(professionEffectSource, professionEffectRecipient.get());
        professionEffectRegistered = false;
    }
	if (professionCombatLease.isEmpty()) return;
	for (int i = 0; i < professionCombatPlayers.size(); ++i) {
		auto player = professionCombatPlayers.get(i);
		if (player != nullptr && !player->_isMarkedForDeletion()) player->updateProfessionCombatLease(professionCombatLease, 0, true);
	}
	professionCombatLease = "";
	professionCombatPlayers.removeAll();
}

void DamageOverTime::expireTick() {
	expires.updateToCurrentTime();
	finishProfessionCombat();
}

void DamageOverTime::activate() {
	expires.updateToCurrentTime();
	expires.addMiliTime(duration * 1000);
}

uint32 DamageOverTime::applyDot(CreatureObject* victim) {
	if (victim == nullptr) {
		return 0;
	}

#ifdef DEBUG_DOTS
	info(true) << "applyDot called " << victim->getFirstName() << " ID: " << victim->getObjectID() << " Type: " << type;
#endif

    if (!isProfessionEffectValid()) { expireTick(); return 0; }
	auto zoneServer = victim->getZoneServer();

	if (zoneServer == nullptr) {
		return 0;
	}

	if ((!victim->hasState(type) && type != CommandEffect::FORCECHOKE) || !nextTick.isPast()) {
#ifdef DEBUG_DOTS
		if (!victim->hasState(type))
			info(true) << "Victim does not have the state.";
		else
			info(true) << "nextTick is not past.";
#endif
		return 0;
	}

	// Old DOTs are attributed when possible; P6 must resolve untraceable legacy sources.
	if (professionCombatLease.isEmpty()) {
		auto source = zoneServer->getObject(attackerID).castTo<CreatureObject*>();
		beginProfessionCombat(victim, source);
	}
	for (int i = 0; i < professionCombatPlayers.size(); ++i) {
		auto player = professionCombatPlayers.get(i);
		if (player != nullptr && !player->_isMarkedForDeletion()) player->noteProfessionCombat(0, false);
	}
	bool reschedule = true;

	if (expires.isPast()) {
		reschedule = false;
	}

	nextTick.updateToCurrentTime();

	uint32 power = 0;
	ManagedReference<CreatureObject*> attacker = zoneServer->getObject(attackerID).castTo<CreatureObject*>();

	if (attacker == nullptr) {
		attacker = victim;
	}

	int time = 0;

	switch(type) {
	case CreatureState::BLEEDING:
		power = doBleedingTick(victim, attacker);
		time = 20000;
		break;
	case CreatureState::POISONED:
		power = doPoisonTick(victim, attacker);
		time = 10000;
		break;
	case CreatureState::DISEASED:
		power = doDiseaseTick(victim, attacker);
		time = 40000;
		break;
	case CreatureState::ONFIRE:
		power = doFireTick(victim, attacker);
		time = 10000;
		break;
	case CommandEffect::FORCECHOKE:
		power = doForceChokeTick(victim, attacker);
		time = 5000;
		break;
	}

	if (reschedule) {
		nextTick.addMiliTime(time);
	}

#ifdef DEBUG_DOTS
	info(true) << "applyDot complete " << victim->getFirstName() << " Power: " << power;
#endif

	return power;
}

uint32 DamageOverTime::initDot(CreatureObject* victim, CreatureObject* attacker) {
#ifdef DEBUG_DOTS
	info(true) << "initDot called -- START: Player " << victim->getFirstName() << " ID: " << victim->getObjectID() << " Type: " << type << " Pool: " << attribute;
#endif

	uint32 power = 0;
	int absorptionMod = 0;
	nextTick.updateToCurrentTime();

	switch(type) {
	case CreatureState::BLEEDING:
		absorptionMod = Math::max(0, Math::min(50, victim->getSkillMod("absorption_bleeding")));
		nextTick.addMiliTime(20000);
		break;
	case CreatureState::ONFIRE:
		absorptionMod = Math::max(0, Math::min(50, victim->getSkillMod("absorption_fire")));
		nextTick.addMiliTime(10000);
		break;
	case CreatureState::POISONED:
		absorptionMod = Math::max(0, Math::min(50, victim->getSkillMod("absorption_poison")));
		nextTick.addMiliTime(10000);
		break;
	case CreatureState::DISEASED:
		absorptionMod = Math::max(0, Math::min(50, victim->getSkillMod("absorption_disease")));
		nextTick.addMiliTime(40000);
		break;
	case CommandEffect::FORCECHOKE:
		nextTick.addMiliTime(5000);
		strength *= ((100 - System::random(20)) * 0.01f);
		victim->showFlyText("combat_effects", "choke", 0xFF, 0, 0);

		break;
	}

	power = (uint32)(strength * (1.f - absorptionMod / 100.f));

#ifdef DEBUG_DOTS
	info(true) << "initDot called " << victim->getFirstName() << " Type: " << type << " Power: " << power << " Absorption Mod: " << absorptionMod << " Pool: " << attribute;
#endif

	//victim->addDamage(attacker,1);

	return power;
}

// Existing serialized DOTs can still name other pools; all ticks target Health.
uint32 DamageOverTime::doBleedingTick(CreatureObject* victim, CreatureObject* attacker) {
	const uint8 attribute = CreatureAttribute::HEALTH;

	// TODO: Do we try to resist again?
	// we need to allow dots to tick while incapped, but not do damage
	if (victim->isIncapacitated() && victim->isFeigningDeath() == false)
		return 0;

	uint32 attr = victim->getHAM(attribute);
	int absorptionMod = Math::max(0, Math::min(50, victim->getSkillMod("absorption_bleeding")));

	// absorption reduces the strength of a dot by the given %.
	int damage = (int)(strength * (1.f - absorptionMod / 100.f));
	if (attr < damage) {
		//System::out << "setting strength to " << attr -1 << endl;
		damage = attr - 1;
	}

	Reference<CreatureObject*> attackerRef = attacker;
	Reference<CreatureObject*> victimRef = victim;

	ManagedReference<PlayerObject*> effectSource = professionEffectSource;
	String effectToken = professionEffectProvenance;
    auto effectLifetime = professionEffectLifetime;
	Core::getTaskManager()->executeTask([victimRef, attackerRef, attribute, damage, effectSource, effectToken, effectLifetime] () {
		Locker locker(victimRef);

		Locker crossLocker(attackerRef, victimRef);
        if (SkillManager::instance()->isProfessionActivationEnforced() &&
            (effectLifetime.revoked() ||
             !SkillManager::instance()->validateProfessionEffect(effectSource, effectToken))) return;
        ProfessionEffectContext professionEffects(effectSource, effectToken);

		victimRef->inflictDamage(attackerRef, attribute, damage, false, "dotDMG", true, false);

		if (victimRef->hasAttackDelay())
			victimRef->removeAttackDelay();

		victimRef->playEffect("clienteffect/dot_bleeding.cef","");
	}, "BleedTickLambda");

#ifdef DEBUG_DOTS
	info(true) << "doBleedingTick -- Pool: " << attribute << " Damage: " << damage;
#endif

	return damage;
}

uint32 DamageOverTime::doFireTick(CreatureObject* victim, CreatureObject* attacker) {
	const uint8 attribute = CreatureAttribute::HEALTH;

	// we need to allow dots to tick while incapped, but not do damage
	if (victim->isIncapacitated() && victim->isFeigningDeath() == false)
		return 0;

	uint32 attr = victim->getHAM(attribute);
	int absorptionMod = Math::max(0, Math::min(50, victim->getSkillMod("absorption_fire")));

	// absorption reduces the strength of a dot by the given %.
	int damage = (int)(strength * (1.f - absorptionMod / 100.f));
	if (attr < damage) {
		//System::out << "setting strength to " << attr -1 << endl;
		damage = attr - 1;
	}

	int woundsToApply = (int)(secondaryStrength * ((100.f + victim->getShockWounds()) / 100.0f));
	int maxWoundsToApply = victim->getBaseHAM(attribute) - 1 - victim->getWounds(attribute);

	woundsToApply = Math::min(woundsToApply, maxWoundsToApply);

	Reference<CreatureObject*> attackerRef = attacker;
	Reference<CreatureObject*> victimRef = victim;
	auto secondaryStrength = this->secondaryStrength;

	ManagedReference<PlayerObject*> effectSource = professionEffectSource;
	String effectToken = professionEffectProvenance;
    auto effectLifetime = professionEffectLifetime;
	Core::getTaskManager()->executeTask([victimRef, attackerRef, attribute, woundsToApply, secondaryStrength, damage, effectSource, effectToken, effectLifetime] () {
		Locker locker(victimRef);

		Locker crossLocker(attackerRef, victimRef);
        if (SkillManager::instance()->isProfessionActivationEnforced() &&
            (effectLifetime.revoked() ||
             !SkillManager::instance()->validateProfessionEffect(effectSource, effectToken))) return;
        ProfessionEffectContext professionEffects(effectSource, effectToken);

		if (woundsToApply > 0) {
			// need to do damage to account for wounds first, or it will possibly get
			// applied twice
			if (attribute % 3 == 0)
				victimRef->inflictDamage(attackerRef, attribute, woundsToApply, true, "dotDMG", true, false);

			victimRef->addWounds(attribute, woundsToApply, true, false);
		}

		victimRef->addShockWounds((int)(secondaryStrength * 0.075f));

		victimRef->inflictDamage(attackerRef, attribute - attribute % 3, damage, true, "dotDMG", true, false);
		if (victimRef->hasAttackDelay())
			victimRef->removeAttackDelay();

		victimRef->playEffect("clienteffect/dot_fire.cef","");
	}, "FireTickLambda");

#ifdef DEBUG_DOTS
	info(true) << "doFireTick -- Pool: " << attribute << " Damage: " << damage;
#endif

	return damage;
}

uint32 DamageOverTime::doPoisonTick(CreatureObject* victim, CreatureObject* attacker) {
	const uint8 attribute = CreatureAttribute::HEALTH;

	if (victim == nullptr || attacker == nullptr)
		return 0;

	if (strength <= 0)
		return 0;

	// we need to allow dots to tick while incapped, but not do damage
	if (victim->isIncapacitated() && !victim->isFeigningDeath())
		return 0;

	uint32 attr = victim->getHAM(attribute);
	int absorptionMod = Math::max(0, Math::min(50, victim->getSkillMod("absorption_poison")));

	// absorption reduces the strength of a dot by the given %.
	int damage = (int)(strength * (1.f - absorptionMod / 100.f));

#ifdef DEBUG_DOTS
	info(true) << "doPoisonTick -- Victim: " << victim->getDisplayedName() << " Attribute: " << attr << " Absorption Mod: " << absorptionMod << " Damage: " << damage << " Strength: " << strength;
#endif

	if (attr < damage) {
		//System::out << "setting strength to " << attr -1 << endl;
		damage = attr - 1;

#ifdef DEBUG_DOTS
		info(true) << "Attribute < damage -- new damage: " << damage;
#endif
	}

	Reference<CreatureObject*> attackerRef = attacker;
	Reference<CreatureObject*> victimRef = victim;

	ManagedReference<PlayerObject*> effectSource = professionEffectSource;
	String effectToken = professionEffectProvenance;
    auto effectLifetime = professionEffectLifetime;
	Core::getTaskManager()->executeTask([victimRef, attackerRef, attribute, damage, effectSource, effectToken, effectLifetime] () {
		Locker locker(victimRef);

		Locker crossLocker(attackerRef, victimRef);
        if (SkillManager::instance()->isProfessionActivationEnforced() &&
            (effectLifetime.revoked() ||
             !SkillManager::instance()->validateProfessionEffect(effectSource, effectToken))) return;
        ProfessionEffectContext professionEffects(effectSource, effectToken);

		victimRef->inflictDamage(attackerRef, attribute, damage, false, "dotDMG", true, false);
		if (victimRef->hasAttackDelay())
			victimRef->removeAttackDelay();

		victimRef->playEffect("clienteffect/dot_poisoned.cef","");
	}, "PoisonTickLambda");

#ifdef DEBUG_DOTS
	info(true) << "doPoisonTick -- Pool: " << attribute << " Damage: " << damage;
#endif

	return damage;
}

uint32 DamageOverTime::doDiseaseTick(CreatureObject* victim, CreatureObject* attacker) {
	const uint8 attribute = CreatureAttribute::HEALTH;

	// we need to allow dots to tick while incapped, but not do damage
	if (victim->isIncapacitated() && !victim->isFeigningDeath()) {
		return 0;
	}

	int absorptionMod = Math::max(0, Math::min(50, victim->getSkillMod("absorption_disease")));

	// absorption reduces the strength of a dot by the given %.
	// make sure that the CM dots modify the strength
	int damage = (int)(strength * (1.f - absorptionMod / 100.f) * (1.f + victim->getShockWounds() / 100.0f));
	int maxDamage = victim->getBaseHAM(attribute) - 1 - victim->getWounds(attribute);

	damage = Math::min(damage, maxDamage);

	Reference<CreatureObject*> attackerRef = attacker;
	Reference<CreatureObject*> victimRef = victim;
	auto strength = this->strength;

	ManagedReference<PlayerObject*> effectSource = professionEffectSource;
	String effectToken = professionEffectProvenance;
    auto effectLifetime = professionEffectLifetime;
	Core::getTaskManager()->executeTask([victimRef, attackerRef, attribute, damage, strength, effectSource, effectToken, effectLifetime] () {
		Locker locker(victimRef);
		Locker crossLocker(attackerRef, victimRef);
        if (SkillManager::instance()->isProfessionActivationEnforced() &&
            (effectLifetime.revoked() ||
             !SkillManager::instance()->validateProfessionEffect(effectSource, effectToken))) return;
        ProfessionEffectContext professionEffects(effectSource, effectToken);

		int damageInt = (int)damage;
		int shockWounds = (int)(strength * 0.075f);

#ifdef DEBUG_DOTS
		info(true) << "Disease tick on Victim: " << victimRef->getDisplayedName() << " Attribute #" << attribute << " Damage: " << damageInt << " Shock Wounds: " << shockWounds;
#endif // DEBUG_DOTS

		if (damageInt > 0) {
			// need to do damage to account for wounds first, or it will possibly get
			// applied twice
			if (attribute % 3 == 0) {
				victimRef->inflictDamage(attackerRef, attribute, damage, true, "dotDMG", true, false);
			}

			victimRef->addWounds(attribute, damage, true, false);
		}

		victimRef->addShockWounds(shockWounds);

		if (victimRef->hasAttackDelay()) {
			victimRef->removeAttackDelay();
		}

		victimRef->playEffect("clienteffect/dot_diseased.cef","");
	}, "DiseaseTickLambda");

#ifdef DEBUG_DOTS
	info(true) << "doDiseaseTick  -- Attribute #" << attribute << " Damage: " << damage;
#endif

	return damage;
}

uint32 DamageOverTime::doForceChokeTick(CreatureObject* victim, CreatureObject* attacker) {
	const uint8 attribute = CreatureAttribute::HEALTH;

	// we need to allow dots to tick while incapped, but not do damage
	if (victim->isIncapacitated() && victim->isFeigningDeath() == false)
		return 0;

	Reference<CreatureObject*> attackerRef = attacker;
	Reference<CreatureObject*> victimRef = victim;
	auto strength = this->strength;

	ManagedReference<PlayerObject*> effectSource = professionEffectSource;
	String effectToken = professionEffectProvenance;
    auto effectLifetime = professionEffectLifetime;
	Core::getTaskManager()->executeTask([victimRef, attackerRef, attribute, strength, effectSource, effectToken, effectLifetime] () {
		Locker locker(victimRef);

		Locker crossLocker(attackerRef, victimRef);
        if (SkillManager::instance()->isProfessionActivationEnforced() &&
            (effectLifetime.revoked() ||
             !SkillManager::instance()->validateProfessionEffect(effectSource, effectToken))) return;
        ProfessionEffectContext professionEffects(effectSource, effectToken);

		uint32 chokeDam = strength;

		float jediBuffDamage = 0;
		float rawDamage = chokeDam;

		// Force Shield
		int forceShield = victimRef->getSkillMod("force_shield");
		if (forceShield > 0) {
			jediBuffDamage = rawDamage - (chokeDam *= 1.f - (forceShield / 100.f));
			victimRef->notifyObservers(ObserverEventType::FORCESHIELD, attackerRef, jediBuffDamage);
			CombatManager::instance()->sendMitigationCombatSpam(victimRef, nullptr, (int)jediBuffDamage, CombatManager::FORCESHIELD);
		}

		//PSG with lightsaber resistance only
		ManagedReference<ArmorObject*> psg = CombatManager::instance()->getPSGArmor(victimRef);
		if (psg != nullptr && !psg->isVulnerable(SharedWeaponObjectTemplate::LIGHTSABER)) {
			float armorReduction =  CombatManager::instance()->getArmorObjectReduction(psg, SharedWeaponObjectTemplate::LIGHTSABER);

		if (armorReduction > 0)
			chokeDam *= 1.f - (armorReduction / 100.f);

		}

		CombatManager::instance()->broadcastCombatSpam(attackerRef, victimRef, nullptr, chokeDam, "cbt_spam", "forcechoke_hit", 1);
		victimRef->inflictDamage(attackerRef, attribute, chokeDam, true, "dotDMG", true, false);

		if (victimRef->hasAttackDelay())
			victimRef->removeAttackDelay();

		victimRef->playEffect("clienteffect/pl_force_choke.cef", "");
		victimRef->sendSystemMessage("@combat_effects:choke_single");
		victimRef->showFlyText("combat_effects", "choke", 0xFF, 0, 0);
	}, "ForceChokeTickLambda");

#ifdef DEBUG_DOTS
	info(true) << "doForceChokeTick -- Damage: " << strength;
#endif

	return strength;
}

float DamageOverTime::reduceTick(float reduction) {
#ifdef DEBUG_DOTS
	info(true) << "reduceTick -- Pool: " << attribute << " Strength = " << strength << " Reduction: " << reduction;
#endif

	// this ensures we can't increase a dot strength
	if (reduction <= 0.f) {
#ifdef DEBUG_DOTS
		info(true) << "Reduction is less than 0 RETURNING: " << reduction;
#endif
		return reduction;
	}

	int reducRemaining = reduction - strength;

	strength -= reduction;
	strength = (strength < 0 ? 0 : strength);

#ifdef DEBUG_DOTS
	info(true) << "Remaining Cure: " << reducRemaining << " New Strength: " << strength;
#endif

	if (reducRemaining > 0) {
#ifdef DEBUG_DOTS
		info(true) << "DoT has been cured";
#endif
		expireTick();
	}

#ifdef DEBUG_DOTS
	info(true) << "reduceTick -- END";
#endif

	return reducRemaining;
}

void DamageOverTime::multiplyDuration(float multiplier) {
	Time newTime;
	uint64 timeToAdd = (expires.getMiliTime() - newTime.getMiliTime()) * multiplier;
	newTime.addMiliTime(timeToAdd);
	expires = newTime;
	refreshProfessionCombat();

}

bool DamageOverTime::isProfessionEffectValid(PlayerObject* changing, const String& candidate) const {
    return SkillManager::instance()->validateProfessionEffect(professionEffectSource, professionEffectProvenance, changing, candidate);
}
void DamageOverTime::registerProfessionEffect(CreatureObject* recipient) {
    if (professionEffectRegistered || recipient == nullptr || professionEffectSource == nullptr) return;
    SkillManager::instance()->retainProfessionEffect(professionEffectSource, recipient);
    professionEffectRecipient = recipient; professionEffectRegistered = true;
}
