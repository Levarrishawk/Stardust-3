/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.
*/

#ifndef SKILLMANAGER_H_
#define SKILLMANAGER_H_

#include "server/zone/objects/player/variables/Ability.h"
#include "ProfessionActivationModel.h"
#include "ProfessionEffectProvenance.h"
#include "server/zone/packets/player/ProfessionActivationProtocol.h"
#include "ProfessionActivationTransaction.h"
#include "ProfessionActivationSession.h"
#include "server/zone/objects/creature/variables/Skill.h"

class PerformanceManager;
namespace server { namespace zone { class ZoneClientSession; } }

namespace server {
namespace zone {
namespace objects {
namespace creature {
	class CreatureObject;
	namespace commands { class QueueCommand; }
}
}
}
}

using namespace server::zone::objects::creature;

namespace server {
namespace zone {
namespace objects {
namespace intangible { class PetControlDevice; }
namespace player {
	class PlayerObject;
}
}
}
}

using namespace server::zone::objects::player;

namespace server {
namespace zone {
namespace managers {
namespace skill {

class SkillManager : public Singleton<SkillManager>, public Logger, public Object {
	PerformanceManager* performanceManager;

	HashTable<String, Reference<Ability*> > abilityMap;
	HashTable<uint32, Reference<Skill*> > skillMap;

	Reference<Skill*> rootNode;

	VectorMap<String, int> defaultXpLimits;

	VectorMap<uint32, int> droidProgramSizes;

	SortedVector<String> droidCommands;

	bool apprenticeshipEnabled;
	ProfessionActivation::Catalog professionCatalog;
	bool professionCatalogReady;
	bool tryPrepareLoginLoadout(CreatureObject* actor, PlayerObject* ghost, ProfessionActivation::Projection& projection, std::string& reason) const;
	StardustProfessionActivation::Mode professionActivationMode = StardustProfessionActivation::Disabled;
    StardustProfessionActivation::Digest professionPolicyDigest, professionCatalogDigest;
    bool professionDigestsReady = false;
    mutable Mutex professionRecoveryMutex;
    mutable std::set<uint64> professionRecoveryScheduled;
    struct EffectRecipient {
        WeakReference<CreatureObject*> creature;
        unsigned references;
        // WeakReference lifecycle needs the complete CreatureObject in SkillManager.cpp.
        EffectRecipient();
        ~EffectRecipient();
    };
    mutable Mutex professionEffectMutex;
    mutable std::map<uint64, std::map<uint64, EffectRecipient>> professionEffectRecipients;

public:
	SkillManager();
	~SkillManager();

	static int includeFile(lua_State* L);
	static int addSkill(lua_State* L);

	void loadLuaConfig();
	void loadClientData();
	void loadFromLua();
	void loadSkill(LuaObject* skill);
	void loadXpLimits();
	void loadProfessionActivation();
	bool isProfessionActivationEnforced() const {
		return professionActivationMode == StardustProfessionActivation::Enforced && professionDigestsReady;
	}
	bool buildProfessionProjection(CreatureObject* creature, ProfessionActivation::Projection& result, bool preview, std::string& error, const String* proposed = nullptr) const;
	bool collectProfessionModifiers(CreatureObject* creature, VectorMap<String, int>& result) const;
	bool rebuildProfessionContributions(CreatureObject* creature, bool notifyClient = true, bool completingSwitch = false);
	bool isProfessionSkillEffective(CreatureObject* creature, Skill* skill) const;
	void collectLearnedAbilities(CreatureObject* creature, ProfessionActivation::Names& result) const;
	bool canRemoveProfessionSkill(CreatureObject* creature, Skill* skill) const;
	void noteProfessionOwnershipChange(CreatureObject* creature) const;
	bool isProfessionAbilityEffective(CreatureObject* creature, const String& ability) const;
	bool isProfessionPetCommandAuthorized(CreatureObject* actor, CreatureObject* issuer, const String& command) const;
	void collectProfessionCombatPlayers(CreatureObject* actor, Vector<ManagedReference<PlayerObject*>>& result) const;
	void recordProfessionCombat(CreatureObject* actor, bool open, bool pointOnly = false) const;
	void recordProfessionAssistance(CreatureObject* helper, CreatureObject* recipient) const;
	bool isProfessionSwitchReady(CreatureObject* creature, uint64& clearAt, uint64& nextSwitchAt, std::string& reason) const;
	bool isProfessionCommandAuthorized(CreatureObject* creature, const server::zone::objects::creature::commands::QueueCommand* command) const;

    void publishProfessionCompletion(CreatureObject* actor, const ProfessionTransactions::Journal& journal);
    void loadProfessionProtocolIdentity();
    StardustProfessionActivation::State professionSnapshot(CreatureObject* actor, const ProfessionActivationSession& session, uint32 request, unsigned outcome, unsigned reason) const;
    void handleProfessionActivation(server::zone::ZoneClientSession* client, const StardustProfessionActivation::Bytes& packet);
    bool resumeProfessionSwitch(CreatureObject* actor, bool notifyClient);
    void scheduleProfessionRecovery(CreatureObject* actor);
    void finishProfessionRecoveryTask(uint64 actorID);
    bool isProfessionPetCallCurrent(CreatureObject* owner, uint64 device, uint64 serial) const;
    uint64 nextProfessionPetCallSerial(CreatureObject* owner, uint64 device, uint64 serial) const;
    void captureProfessionEffect(CreatureObject* actor, const String& ability, ProfessionEffects::Record& record, ManagedReference<PlayerObject*>& source) const;
    void addProfessionEffectAbility(CreatureObject* actor, const String& ability, ProfessionEffects::Record& record) const;
    void addProfessionEffectModifier(CreatureObject* actor, const String& modifier, ProfessionEffects::Record& record) const;
    bool validateProfessionEffect(PlayerObject* source, const String& token, PlayerObject* changing = nullptr, const String& candidate = "") const;
    void retainProfessionEffect(PlayerObject* source, CreatureObject* recipient) const;
    void releaseProfessionEffect(PlayerObject* source, CreatureObject* recipient) const;
    void collectProfessionEffectRecipients(PlayerObject* source, Vector<ManagedReference<CreatureObject*>>& recipients) const;
    bool prepareProfessionDeactivation(CreatureObject* actor, const String& candidate, Vector<ManagedReference<CreatureObject*>>& recipients, Vector<ManagedReference<server::zone::objects::intangible::PetControlDevice*>>& devices, std::string& reason) const;
    bool cleanupProfessionDeactivation(CreatureObject* actor, const String& candidate, Vector<ManagedReference<CreatureObject*>>& recipients, Vector<ManagedReference<server::zone::objects::intangible::PetControlDevice*>>& devices, std::string& reason) const;
    bool professionPetNeedsHandler(CreatureObject* owner, CreatureObject* pet) const;
    bool preflightProfessionPets(CreatureObject* actor, Vector<ManagedReference<server::zone::objects::intangible::PetControlDevice*>>& devices, std::string& reason) const;
    bool storeProfessionPets(CreatureObject* actor, Vector<ManagedReference<server::zone::objects::intangible::PetControlDevice*>>& devices, std::string& reason) const;

	void addAbility(PlayerObject* ghost, const String& abilityName, bool notifyClient = true);
	void removeAbility(PlayerObject* ghost, const String& abilityName, bool notifyClient = true);

	void addAbilities(PlayerObject* ghost, const Vector<String>& abilityNames, bool notifyClient = true);
	void removeAbilities(PlayerObject* ghost, const Vector<String>& abilityNames, bool notifyClient = true);

	void addDroidCommands(PlayerObject* ghost, const Vector<String>& abilityNames, bool notifyClient = true);
	void removeDroidCommands(PlayerObject* ghost);

	bool awardSkill(const String& skillName, CreatureObject* creature, bool notifyClient = true, bool awardRequiredSkills = false, bool noXpRequired = false);
	void awardDraftSchematics(Skill* skill, PlayerObject* ghost, bool notifyClient = true);

	bool surrenderSkill(const String& skillName, CreatureObject* creature, bool notifyClient = true, bool verifyFrs = true, bool allowPilot = false);
	void surrenderAllSkills(CreatureObject* creature, bool notifyClient = true, bool removeForceProgression = true, bool removePilot = false);

	/**
	 * Checks if the player can learn the skill (fulfills skill prerequisites and enough XP).
	 * @param skillName the name of the skill to check if the player can learn.
	 * @param creature the player creature.
	 * @param noXpRequired XP check is skipped if this is set to true (used for character builder terminals and
	 * grant skill command).
	 * @return true if the player fulfills the requirements.
	 */
	bool canLearnSkill(const String& skillName, CreatureObject* creature, bool noXpRequired);

	/**
	 * Checks if the player fulfills the skill prerequisites and has enough XP for the skill.
	 * @param skillName the name of the skill to check.
	 * @param creature the player creature.
	 * @return true if the player fulfills the requirements.
	 */
	bool fulfillsSkillPrerequisitesAndXp(const String& skillName, CreatureObject* creature);

	/**
	 * Checks if the player fulfills the skill prerequisites.
	 * @param skillName the name of the skill to check.
	 * @param creature the player creature.
	 * @return true if the player fulfills the requirements.
	 */
	bool fulfillsSkillPrerequisites(const String& skillName, CreatureObject* creature);

	bool villageKnightPrereqsMet(CreatureObject* creature, const String& skillToDrop);

	int getForceSensitiveSkillCount(CreatureObject* creature, bool includeNoviceMasterBoxes);

	void updateXpLimits(PlayerObject* ghost);

	Skill* getSkill(const String& skillName) const {
		return skillMap.get(skillName.hashCode()).get();
	}

	Skill* getSkill(uint32 hashCode) const {
		return skillMap.get(hashCode).get();
	}

	// Queue names are lower case, while many skill table grants are mixed case.
	bool isSkillCommand(const String& command) const {
		return professionCatalogReady && professionCatalog.knowsAbility(command.toCharArray());
	}

	Ability* getAbility(const String& abilityName) const {
		return abilityMap.get(abilityName).get();
	}

	PerformanceManager* getPerformanceManager() {
		return performanceManager;
	}

	inline bool isApprenticeshipEnabled() const {
		return apprenticeshipEnabled;
	}

	void removeSkillRelatedMissions(CreatureObject* creature, Skill* skill);

	int getDroidProgramSize(uint32 programHash) {
		return droidProgramSizes.get(programHash);
	}

	bool isProfessionDroidProgram(const String& program) const { return droidCommands.contains(program); }
	bool isProfessionDroidAbility(const String& ability) const {
		return ability.beginsWith("droid+") && droidCommands.contains(ability.subString(6));
	}
	void getPlayerDroidCommands(PlayerObject* ghost, Vector<String>& playerDroidCommands);
};

}
}
}
}

using namespace server::zone::managers::skill;

#endif // SKILLMANAGER_H_
