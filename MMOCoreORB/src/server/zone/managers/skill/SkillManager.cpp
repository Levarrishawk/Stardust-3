/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.
 */

#include "SkillManager.h"
#include "SkillModManager.h"
#include "PerformanceManager.h"
#include "server/zone/objects/creature/commands/QueueCommand.h"
#include "server/zone/objects/intangible/PetControlDevice.h"
#include "server/zone/objects/creature/ai/Creature.h"
#include "server/zone/managers/creature/PetManager.h"
#include "server/zone/ZoneServer.h"
#include "ProfessionCombatState.h"
#include "ProfessionSwitchJournal.h"
#include <fstream>
#include <algorithm>
#include <cstdlib>
#include <stdexcept>
#include "engine/util/json_utils.h"
#include "server/zone/objects/creature/variables/SkillModList.h"
#include "server/zone/objects/creature/variables/Skill.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/player/badges/Badge.h"
#include "server/zone/objects/group/GroupObject.h"
#include "server/zone/managers/player/PlayerManager.h"
#include "server/zone/managers/jedi/JediManager.h"
#include "templates/manager/TemplateManager.h"
#include "templates/datatables/DataTableIff.h"
#include "templates/datatables/DataTableRow.h"
#include "server/zone/managers/crafting/schematicmap/SchematicMap.h"
#include "server/zone/packets/creature/CreatureObjectDeltaMessage4.h"
#include "server/zone/managers/mission/MissionManager.h"
#include "server/zone/managers/frs/FrsManager.h"
#include "server/zone/objects/player/sui/messagebox/SuiMessageBox.h"
#include "server/zone/objects/player/sui/callbacks/SurrenderPilotSuiCallback.h"
#include "templates/faction/Factions.h"

SkillManager::EffectRecipient::EffectRecipient() : references(0) {}

SkillManager::EffectRecipient::~EffectRecipient() = default;

SkillManager::SkillManager()
	: Logger("SkillManager") {

	rootNode = new Skill();

	performanceManager = new PerformanceManager();

	apprenticeshipEnabled = false;
	professionCatalogReady = false;
}

SkillManager::~SkillManager() {
	delete performanceManager;
}

int SkillManager::includeFile(lua_State* L) {
	String filename = Lua::getStringParameter(L);
	Lua::runFile("scripts/skills/" + filename, L);

	return 0;
}

int SkillManager::addSkill(lua_State* L) {
	LuaObject obj(L);
	SkillManager::instance()->loadSkill(&obj);
	obj.pop();

	return 0;
}

void SkillManager::loadLuaConfig() {
	Lua* lua = new Lua();
	lua->init();

	lua->runFile("scripts/managers/skill_manager.lua");

	apprenticeshipEnabled = lua->getGlobalByte("apprenticeshipEnabled");

	delete lua;
	lua = nullptr;
}

void SkillManager::loadClientData() {
	IffStream* iffStream = TemplateManager::instance()->openIffFile("datatables/skill/skills.iff");

	if (iffStream == nullptr) {
		error("Could not load skills.");
		return;
	}

	DataTableIff dtiff;
	dtiff.readObject(iffStream);

	delete iffStream;

	for (int i = 0; i < dtiff.getTotalRows(); ++i) {
		DataTableRow* row = dtiff.getRow(i);

		Reference<Skill*> skill = new Skill();
		skill->parseDataTableRow(row);

		Skill* parent = skillMap.get(skill->getParentName().hashCode());

		if (parent == nullptr)
			parent = rootNode;

		parent->addChild(skill);

		if (skillMap.put(skill->getSkillName().hashCode(), skill) != nullptr) {
			fatal("overwriting skill name");
		}

		//Load the abilities of the skill into the ability map.
		const auto& commands = skill->commands;

		for (int i = 0; i < commands.size(); ++i) {
			const auto& command = commands.get(i);

			if (!abilityMap.containsKey(command)) {
				abilityMap.put(command, new Ability(command));
			}
		}
	}

	// Load Droid Commands
	iffStream = TemplateManager::instance()->openIffFile("datatables/space_command/droid_program_size.iff");

	if (iffStream != nullptr) {
		DataTableIff datatableIff;
		datatableIff.readObject(iffStream);

		delete iffStream;

		for (int i = 0; i < datatableIff.getTotalRows(); ++i) {
			DataTableRow* row = datatableIff.getRow(i);

			if (row == nullptr) {
				continue;
			}

			String programName = "";
			int programSize = 1;

			row->getValue(0, programName);
			row->getValue(1, programSize);

			if (programName.isEmpty()) {
				continue;
			}

			droidProgramSizes.put(programName.hashCode(), programSize);

			String droidCommand = "droid+" + programName;
			if (!abilityMap.containsKey(droidCommand))
				abilityMap.put(droidCommand, new Ability(droidCommand));

			if (!droidCommands.contains(programName))
				droidCommands.put(programName);
		}
	}

	loadFromLua();

	//If the admin ability isn't in the ability map, then we want to add it manually.
	if (!abilityMap.containsKey("admin"))
		abilityMap.put("admin", new Ability("admin"));

	// These are not listed in skills.iff and need to be added manually
	if (!abilityMap.containsKey("startMusic+western"))
		abilityMap.put("startMusic+western", new Ability("startMusic+western"));
	if (!abilityMap.containsKey("startDance+theatrical"))
		abilityMap.put("startDance+theatrical", new Ability("startDance+theatrical"));
	if (!abilityMap.containsKey("startDance+theatrical2"))
		abilityMap.put("startDance+theatrical2", new Ability("startDance+theatrical2"));

	loadXpLimits();
	loadProfessionActivation();

	info(true) << "Loaded " << skillMap.size() << " skills and " << abilityMap.size() << " abilities.";
	info(true) << "Loaded " << droidProgramSizes.size() << " Droid Space Command Sizes.";
}

void SkillManager::loadFromLua() {
	Lua* lua = new Lua();
	lua->init();
	lua->registerFunction("includeFile", &includeFile);
	lua->registerFunction("addSkill", &addSkill);

	lua->runFile("scripts/skills/serverobjects.lua");

	delete lua;
}

void SkillManager::loadSkill(LuaObject* luaSkill) {
	Reference<Skill*> skill = new Skill();
	skill->parseLuaObject(luaSkill);
	Skill* parent = skillMap.get(skill->getParentName().hashCode());

	if(parent == nullptr) {
		parent = rootNode;
	}

	parent->addChild(skill);
	skillMap.put(skill->getSkillName().hashCode(), skill);

	Vector<String> commands = skill->commands;

	for(int i = 0; i < commands.size(); ++i) {
		String command = commands.get(i);

		if(!abilityMap.containsKey(command)) {
			abilityMap.put(command, new Ability(command));
		}
	}

}

void SkillManager::loadXpLimits() {
	IffStream* iffStream = TemplateManager::instance()->openIffFile("datatables/skill/xp_limits.iff");

	if (iffStream == nullptr) {
		error("Could not load skills.");
		return;
	}

	DataTableIff dtiff;
	dtiff.readObject(iffStream);

	delete iffStream;

	for (int i = 0; i < dtiff.getTotalRows(); ++i) {
		DataTableRow* row = dtiff.getRow(i);

		String type;
		int value;
		row->getValue(0, type);
		row->getValue(1, value);
		defaultXpLimits.put(type, value);

		debug() << type << ": " << value;
	}
}

void SkillManager::addAbility(PlayerObject* ghost, const String& abilityName, bool notifyClient) {
	if (ghost == nullptr) {
		return;
	}

	Ability* ability = abilityMap.get(abilityName);

	if (ability != nullptr)
		ghost->addAbility(ability, notifyClient);
}

void SkillManager::removeAbility(PlayerObject* ghost, const String& abilityName, bool notifyClient) {
	if (ghost == nullptr) {
		return;
	}

	Ability* ability = abilityMap.get(abilityName);

	if (ability != nullptr)
		ghost->removeAbility(ability, notifyClient);
}

void SkillManager::addAbilities(PlayerObject* ghost, const Vector<String>& abilityNames, bool notifyClient) {
	if (ghost == nullptr) {
		return;
	}

	Vector<Ability*> abilities;

	for (int i = 0; i < abilityNames.size(); ++i) {
		const String& abilityName = abilityNames.get(i);

		Ability* ability = abilityMap.get(abilityName);

		if (ability != nullptr && !ghost->hasAbility(abilityName))
			abilities.add(ability);
	}

	ghost->rememberProfessionSkillAbilities(abilities);
}

void SkillManager::removeAbilities(PlayerObject* ghost, const Vector<String>& abilityNames, bool notifyClient) {
	if (ghost == nullptr) {
		return;
	}

	Vector<Ability*> abilities;

	for (int i = 0; i < abilityNames.size(); ++i) {
		const String& abilityName = abilityNames.get(i);

		Ability* ability = abilityMap.get(abilityName);

		if (ability != nullptr && ghost->hasAbility(abilityName) && !ghost->hasIndependentProfessionAbility(abilityName))
			abilities.add(ability);
	}

	ghost->removeAbilities(abilities, notifyClient);
}

void SkillManager::addDroidCommands(PlayerObject* ghost, const Vector<String>& abilityNames, bool notifyClient) {
	if (ghost == nullptr || abilityNames.size() == 0) {
		return;
	}

	Vector<Ability*> droidCommands;

	for (int i = 0; i < abilityNames.size(); ++i) {
		const String& abilityName = abilityNames.get(i);

		if (ghost->hasDroidCommand(abilityName)) {
			continue;
		}

		Ability* ability = abilityMap.get(abilityName);

		if (ability == nullptr || (isProfessionActivationEnforced() && !isProfessionDroidAbility(abilityName))) {
			continue;
		}

		droidCommands.add(ability);
	}

	ghost->addDroidCommands(droidCommands, notifyClient);
}

void SkillManager::removeDroidCommands(PlayerObject* ghost) {
	if (ghost == nullptr) {
		return;
	}

	ghost->removeDroidCommands();
}

/*bool SkillManager::checkPrerequisiteSkill(const String& skillName, CreatureObject* creature) {
	return true;
}*/

bool SkillManager::awardSkill(const String& skillName, CreatureObject* creature, bool notifyClient, bool awardRequiredSkills, bool noXpRequired) {
    if (creature != nullptr && creature->isPlayerCreature()) {
        auto ghost = creature->getPlayerObject();
        if (ghost != nullptr && ghost->hasPendingProfessionSwitch()) return false;
    }

	auto skill = skillMap.get(skillName.hashCode());

	if (skill == nullptr)
		return false;

	Locker locker(creature);
	TransactionLog trx(TrxCode::SKILLTRAININGSYSTEM, creature);
	trx.addState("skill", skillName);

	//Check for required skills.
	auto requiredSkills = skill->getSkillsRequired();
	for (int i = 0; i < requiredSkills->size(); ++i) {
		const String& requiredSkillName = requiredSkills->get(i);
		auto requiredSkill = skillMap.get(requiredSkillName.hashCode());

		if (requiredSkill == nullptr)
			continue;

		if (awardRequiredSkills)
			awardSkill(requiredSkillName, creature, notifyClient, awardRequiredSkills, noXpRequired);

		if (!creature->hasSkill(requiredSkillName))
			return false;
	}

	if (!canLearnSkill(skillName, creature, noXpRequired)) {
		return false;
	}

	//If they already have the skill, then return true.
	if (creature->hasSkill(skill->getSkillName()))
		return true;

	ManagedReference<PlayerObject*> ghost = creature->getPlayerObject();

	if (ghost != nullptr) {
		ghost->initializeProfessionActivationState();
		// Stardust training consumes zero skill points.
		ghost->addSkillPoints(-skill->getTrainingPointCost());

		//Witdraw experience.
		if (!noXpRequired) {
			TransactionLog trxExperience(TrxCode::EXPERIENCE, creature);
			trxExperience.groupWith(trx);
			ghost->addExperience(trxExperience, skill->getXpType(), -skill->getXpCost(), true);
		}

		creature->addSkill(skill, notifyClient);

		//Add skill modifiers
		auto skillModifiers = skill->getSkillModifiers();

		if (isProfessionSkillEffective(creature, skill)) {
			for (int i = 0; i < skillModifiers->size(); ++i) {
				auto entry = &skillModifiers->elementAt(i);
				creature->addSkillMod(SkillModManager::SKILLBOX, entry->getKey(), entry->getValue(), notifyClient);
			}
		}

		//Add abilities
		auto abilityNames = skill->getAbilities();
		addAbilities(ghost, *abilityNames, notifyClient);
		if (skill->isGodOnly()) {
			for (int i = 0; i < abilityNames->size(); ++i) {
				const String& ability = abilityNames->get(i);
				StringIdChatParameter params;
				params.setTU(ability);
				params.setStringId("ui", "skill_command_acquired_prose");

				creature->sendSystemMessage(params);
			}
		}

		//Add draft schematic groups
		auto schematicsGranted = skill->getSchematicsGranted();
		if (isProfessionSkillEffective(creature, skill))
			SchematicMap::instance()->addSchematics(ghost, *schematicsGranted, notifyClient);

		//Update maximum experience.
		updateXpLimits(ghost);


		// Update Force Power Max.
		ghost->recalculateForcePower();

		ManagedReference<PlayerManager*> playerManager = creature->getZoneServer()->getPlayerManager();

		if (skillName.contains("master")) {
			if (playerManager != nullptr) {
				const Badge* badge = BadgeList::instance()->get(skillName);

				if (badge == nullptr && skillName == "crafting_shipwright_master") {
					badge = BadgeList::instance()->get("crafting_shipwright");
				}

				if (badge != nullptr) {
					playerManager->awardBadge(ghost, badge);
				}
			}
		}

		const SkillList* list = creature->getSkillList();

		int totalSkillPointsWasted = 250;

		for (int i = 0; i < list->size(); ++i) {
			Skill* skill = list->get(i);

			totalSkillPointsWasted -= skill->getTrainingPointCost();
		}

		if (ghost->getSkillPoints() != totalSkillPointsWasted) {
			creature->error("skill points mismatch calculated: " + String::valueOf(totalSkillPointsWasted) + " found: " + String::valueOf(ghost->getSkillPoints()));
			ghost->setSkillPoints(totalSkillPointsWasted);
		}

		if (playerManager != nullptr) {
			creature->setLevel(playerManager->calculatePlayerLevel(creature));
		}

		if (skill->getSkillName().contains("force_sensitive") && skill->getSkillName().contains("_04"))
			JediManager::instance()->onFSTreeCompleted(creature, skill->getSkillName());

		if (skill->getSkillName().contains("squadleader")) {
			Reference<GroupObject*> group = creature->getGroup();

			if (group != nullptr && group->getLeader() == creature) {
				Core::getTaskManager()->executeTask([group] () {
					Locker locker(group);

					group->removeGroupModifiers();
					group->addGroupModifiers();
				}, "UpdateGroupModsLambda");
			}
		}
	}

	/// Update client with new values for things like Terrain Negotiation
	CreatureObjectDeltaMessage4* msg4 = new CreatureObjectDeltaMessage4(creature);
	msg4->updateAccelerationMultiplierBase();
	msg4->updateAccelerationMultiplierMod();
	msg4->updateSpeedMultiplierBase();
	msg4->updateSpeedMultiplierMod();
	msg4->updateRunSpeed();
	msg4->updateWalkSpeed();
	msg4->updateSlopeModAngle();
	msg4->updateSlopeModPercent();
	msg4->updateWaterModPercent();
	msg4->close();
	creature->sendMessage(msg4);

	noteProfessionOwnershipChange(creature);
	rebuildProfessionContributions(creature, notifyClient);
	SkillModManager::instance()->verifySkillBoxSkillMods(creature);

	return true;
}

void SkillManager::removeSkillRelatedMissions(CreatureObject* creature, Skill* skill) {
	if(skill->getSkillName().hashCode() == STRING_HASHCODE("combat_bountyhunter_investigation_03")) {
		ManagedReference<ZoneServer*> zoneServer = creature->getZoneServer();
		if(zoneServer != nullptr) {
			ManagedReference<MissionManager*> missionManager = zoneServer->getMissionManager();
			if(missionManager != nullptr) {
				missionManager->failPlayerBountyMission(creature->getObjectID(), 0);
			}
		}
	}
}

bool SkillManager::surrenderSkill(const String& skillName, CreatureObject* creature, bool notifyClient, bool checkFrs, bool allowPilot) {
    if (creature != nullptr && creature->isPlayerCreature()) {
        auto ghost = creature->getPlayerObject();
        if (ghost != nullptr && ghost->hasPendingProfessionSwitch()) return false;
    }

	Skill* skill = skillMap.get(skillName.hashCode());

	if (skill == nullptr) {
		return false;
	}

	Locker locker(creature);

	//If they have already surrendered the skill, then return true.
	if (!creature->hasSkill(skill->getSkillName())) {
		return true;
	}

	const SkillList* skillList = creature->getSkillList();

	for (int i = 0; i < skillList->size(); ++i) {
		Skill* checkSkill = skillList->get(i);

		if (checkSkill->isRequiredSkillOf(skill)) {
			return false;
		}
	}

	ManagedReference<PlayerObject*> ghost = creature->getPlayerObject();

	if (ghost == nullptr) {
		return false;
	}

	if (skillName.beginsWith("force_") && !(JediManager::instance()->canSurrenderSkill(creature, skillName))) {
		return false;
	} else if (!allowPilot && skillName.beginsWith("pilot_")) {
		if (ghost->hasSuiBoxWindowType(SuiWindowType::SURRENDER_PILOT_DENY)) {
			return false;
		}

		ManagedReference<SuiMessageBox*> pilotBox = new SuiMessageBox(creature, SuiWindowType::SURRENDER_PILOT_DENY);

		if (pilotBox == nullptr) {
			return false;
		}

		pilotBox->setPromptTitle("@space/space_interaction:retire_warning_title"); // "Surrender Skill"

		uint32 faction = Factions::FACTIONNEUTRAL;

		if (skillName.contains("rebel")) {
			pilotBox->setPromptText("You cannot manually surrender pilot skills.\n\nTo retire, speak with J'pai Brek in the park across from the starport in Tyrena, Corellia. Select Get Waypoint to mark the park on your datapad.");
			faction = Factions::FACTIONREBEL;

		} else if (skillName.contains("imperial")) {
			pilotBox->setPromptText("@space/space_interaction:retire_imperial_warning"); // "You cannot manually surrender pilot skills.If you wish to retire from the Imperial Navy, you should speak to the navy recruiter for the Empire on Naboo. If you need a waypoint to the location of your local recruiter, please press the Get Waypoint button below."
			faction = Factions::FACTIONIMPERIAL;
		} else {
			pilotBox->setPromptText("@space/space_interaction:retire_neutral_warning"); // "You cannot manually surrender pilot skills.If you wish to retire your pilot skills, you should speak to the recruiter for the Pilot's Guild on Tatooine. If you need a waypoint to the location of your local recruiter, please press the Get Waypoint button below."
		}

		pilotBox->setCallback(new SurrenderPilotSuiCallback(creature->getZoneServer(), faction));

		pilotBox->setUsingObject(creature);
		pilotBox->setForceCloseDisabled();

		pilotBox->setOkButton(true, "@ok");
		pilotBox->setCancelButton(true, "@space/space_interaction:retire_waypoint_btn");
		pilotBox->setOtherButton(false, "");

		ghost->addSuiBox(pilotBox);
		creature->sendMessage(pilotBox->generateMessage());

		return false;
	}

	if (!canRemoveProfessionSkill(creature, skill)) {
		creature->sendSystemMessage("Deactivate this profession before surrendering its Novice skill.");
		return false;
	}
	removeSkillRelatedMissions(creature, skill);

	creature->removeSkill(skill, notifyClient);

	//Remove skill modifiers
	auto skillModifiers = skill->getSkillModifiers();

	if (isProfessionSkillEffective(creature, skill)) {
		for (int i = 0; i < skillModifiers->size(); ++i) {
			auto entry = &skillModifiers->elementAt(i);
			creature->removeSkillMod(SkillModManager::SKILLBOX, entry->getKey(), entry->getValue(), notifyClient);
		}
	}

	//Give the player the used skill points back.
	ghost->addSkillPoints(skill->getTrainingPointCost());

	//Remove abilities but only if the creature doesn't still have a skill that grants the
	//ability.  Some abilities are granted by multiple skills. For example Dazzle for dancers
	//and musicians.
	auto skillAbilities = skill->getAbilities();

	if (skillAbilities->size() > 0) {
		SortedVector<String> abilitiesLost;
		for (int i = 0; i < skillAbilities->size(); i++) {
			abilitiesLost.put(skillAbilities->get(i));
		}
		for (int i = 0; i < skillList->size(); i++) {
			Skill* remainingSkill = skillList->get(i);
			auto remainingAbilities = remainingSkill->getAbilities();
			for(int j = 0; j < remainingAbilities->size(); j++) {
				if (abilitiesLost.contains(remainingAbilities->get(j))) {
					abilitiesLost.drop(remainingAbilities->get(j));
					if (abilitiesLost.size() == 0) {
						break;
					}
				}
			}
		}
		if (abilitiesLost.size() > 0) {
			removeAbilities(ghost, abilitiesLost, notifyClient);
		}

		//Remove draft schematic groups
		auto schematicsGranted = skill->getSchematicsGranted();
		SchematicMap::instance()->removeSchematics(ghost, *schematicsGranted, notifyClient);

		//Update maximum experience.
		updateXpLimits(ghost);

		FrsManager* frsManager = creature->getZoneServer()->getFrsManager();

		if (checkFrs && frsManager->isFrsEnabled()) {
			frsManager->handleSkillRevoked(creature, skillName);
		}

		/// Update Force Power Max
		ghost->recalculateForcePower();

		const SkillList* list = creature->getSkillList();

		int totalSkillPointsWasted = 250;

		for (int i = 0; i < list->size(); ++i) {
			Skill* skill = list->get(i);

			totalSkillPointsWasted -= skill->getTrainingPointCost();
		}

		if (ghost->getSkillPoints() != totalSkillPointsWasted) {
			creature->error("skill points mismatch calculated: " + String::valueOf(totalSkillPointsWasted) + " found: " + String::valueOf(ghost->getSkillPoints()));
			ghost->setSkillPoints(totalSkillPointsWasted);
		}

		ManagedReference<PlayerManager*> playerManager = creature->getZoneServer()->getPlayerManager();
		if (playerManager != nullptr) {
			creature->setLevel(playerManager->calculatePlayerLevel(creature));
		}

		if (skill->getSkillName().contains("squadleader")) {
			Reference<GroupObject*> group = creature->getGroup();

			if (group != nullptr && group->getLeader() == creature) {
				Core::getTaskManager()->executeTask([group] () {
					Locker locker(group);

					group->removeGroupModifiers();

					if (group->hasSquadLeader())
						group->addGroupModifiers();
				}, "UpdateGroupModsLambda2");
			}
		}
	}

	/// Update client with new values for things like Terrain Negotiation
	CreatureObjectDeltaMessage4* msg4 = new CreatureObjectDeltaMessage4(creature);
	msg4->updateAccelerationMultiplierBase();
	msg4->updateAccelerationMultiplierMod();
	msg4->updateSpeedMultiplierBase();
	msg4->updateSpeedMultiplierMod();
	msg4->updateRunSpeed();
	msg4->updateWalkSpeed();
	msg4->updateSlopeModAngle();
	msg4->updateSlopeModPercent();
	msg4->updateWaterModPercent();
	msg4->close();
	creature->sendMessage(msg4);

	noteProfessionOwnershipChange(creature);
	rebuildProfessionContributions(creature, notifyClient);
	SkillModManager::instance()->verifySkillBoxSkillMods(creature);
	JediManager::instance()->onSkillRevoked(creature, skill);

	return true;
}

void SkillManager::surrenderAllSkills(CreatureObject* creature, bool notifyClient, bool removeForceProgression, bool removePilot) {
	ManagedReference<PlayerObject*> ghost = creature->getPlayerObject();

	const SkillList* skillList = creature->getSkillList();
	int previousSkillCount = skillList->size();

	Vector<String> listOfNames;
	skillList->getStringList(listOfNames);
	SkillList copyOfList;

	copyOfList.loadFromNames(listOfNames);

	bool surrenderedPilot = false;

	for (int i = 0; i < copyOfList.size(); i++) {
		Skill* skill = copyOfList.get(i);

		surrenderedPilot = (removePilot && skill->getSkillName().contains("pilot"));

		if (skill->getSkillPointsRequired() > 0 || surrenderedPilot) {
			if (!removeForceProgression and skill->getSkillName().contains("force_"))
				continue;

			if (!canRemoveProfessionSkill(creature, skill)) continue;
			removeSkillRelatedMissions(creature, skill);

			creature->removeSkill(skill, notifyClient);

			//Remove skill modifiers
			auto skillModifiers = skill->getSkillModifiers();

			if (isProfessionSkillEffective(creature, skill)) {
				for (int i = 0; i < skillModifiers->size(); ++i) {
					auto entry = &skillModifiers->elementAt(i);
					creature->removeSkillMod(SkillModManager::SKILLBOX, entry->getKey(), entry->getValue(), notifyClient);
				}
			}

			if (ghost != nullptr) {
				//Give the player the used skill points back.
				ghost->addSkillPoints(skill->getTrainingPointCost());

				//Remove abilities
				auto abilityNames = skill->getAbilities();
				removeAbilities(ghost, *abilityNames, notifyClient);

				//Remove draft schematic groups
				auto schematicsGranted = skill->getSchematicsGranted();
				SchematicMap::instance()->removeSchematics(ghost, *schematicsGranted, notifyClient);
				JediManager::instance()->onSkillRevoked(creature, skill);
			}
		}
	}

	// Reset players pilot tier
	if (surrenderedPilot) {
		ghost->resetPilotTier();
	}

	if (skillList->size() != previousSkillCount) noteProfessionOwnershipChange(creature);
	rebuildProfessionContributions(creature, notifyClient);
	SkillModManager::instance()->verifySkillBoxSkillMods(creature);

	if (ghost != nullptr) {
		//Update maximum experience.
		updateXpLimits(ghost);

		/// update force
		ghost->recalculateForcePower();
	}

	ManagedReference<PlayerManager*> playerManager = creature->getZoneServer()->getPlayerManager();
	if (playerManager != nullptr) {
		creature->setLevel(playerManager->calculatePlayerLevel(creature));
	}

	MissionManager* missionManager = creature->getZoneServer()->getMissionManager();
	if (missionManager != nullptr)
		missionManager->removePlayerFromBountyList(creature->getObjectID());

	Reference<GroupObject*> group = creature->getGroup();

	if (group != nullptr && group->getLeader() == creature) {
		Core::getTaskManager()->executeTask([group] () {
			Locker locker(group);

			group->removeGroupModifiers();
		}, "UpdateGroupModsLambda3");
	}
}

void SkillManager::awardDraftSchematics(Skill* skill, PlayerObject* ghost, bool notifyClient) {
	if (ghost != nullptr) {
		//Add draft schematic groups
		auto schematicsGranted = skill->getSchematicsGranted();
		auto owner = ghost->getParentRecursively(SceneObjectType::PLAYERCREATURE).castTo<CreatureObject*>();
		if (owner != nullptr && isProfessionSkillEffective(owner, skill))
			SchematicMap::instance()->addSchematics(ghost, *schematicsGranted, notifyClient);
	}
}


void SkillManager::loadProfessionActivation() {
	testLegacySkillOverlaps = false;
	professionCatalogReady = false;
	professionDigestsReady = false;
	professionActivationMode = StardustProfessionActivation::Disabled;
	try {
		std::ifstream policyFile("conf/profession_activation_policy.json");
		std::ifstream settingsFile("conf/profession_activation_settings.json");
		if (!policyFile || !settingsFile)
			throw std::runtime_error("Profession activation policy/settings are missing");
		nlohmann::json data, settings;
		policyFile >> data;
		settingsFile >> settings;
		if (data.at("schema_version").get<int>() != 1 || data.at("policy_version").get<int>() != 1 ||
			data.at("maximum_active").get<int>() != 3 || settings.at("schema_version").get<int>() != 1 ||
			settings.at("combat_clear_ms").get<int>() != 60000 || settings.at("switching_cooldown_ms").get<int>() != 900000 ||
			settings.at("initial_selection").get<std::string>() != "explicit" || settings.at("new_novice").get<std::string>() != "inactive")
			throw std::runtime_error("Unsupported profession activation policy/settings");
		std::string mode = settings.at("mode").get<std::string>();
		if (mode != "disabled" && mode != "observe" && mode != "enforced")
			throw std::runtime_error("Invalid profession activation mode. Expected disabled, observe or enforced.");
		ProfessionActivation::Policy policy;
		const char* stableRoots[] = { "combat_carbine", "combat_pistol", "combat_rifleman", "combat_1hsword",
			"combat_2hsword", "combat_polearm", "combat_unarmed", "combat_bountyhunter", "combat_commando",
			"outdoors_creaturehandler", "combat_smuggler", "science_doctor", "science_combatmedic", "outdoors_squadleader" };
		for (auto const& entry : data.at("restricted")) {
			int id = entry.at("id").get<int>();
			std::string root = entry.at("root").get<std::string>();
			std::string novice = entry.at("novice").get<std::string>();
			if (id < 1 || id > 14 || root != stableRoots[id - 1] || novice != root + "_novice" || !policy.add(root, id, novice))
				throw std::runtime_error("Invalid or remapped v1 restricted profession root/ID");
		}
		for (auto const& group : data.at("unrestricted"))
			for (auto const& name : group)
				if (!policy.add(name.get<std::string>(), 0)) throw std::runtime_error("Duplicate profession root");
		for (auto const& name : data.at("non_profession_roots"))
			policy.nonProfessionRoots.insert(name.get<std::string>());
		std::vector<ProfessionActivation::Skill> rows;
		auto iterator = skillMap.iterator();
		while (iterator.hasNext()) {
			auto skill = iterator.next();
			if (skill == nullptr) continue;
			ProfessionActivation::Skill row;
			row.name = skill->skillName.toCharArray();
			row.parent = skill->parentName.toCharArray();
			row.profession = skill->profession;
			row.godOnly = skill->godOnly;
			row.hidden = skill->hidden;
			for (int i = 0; i < skill->commands.size(); ++i) row.abilities.insert(skill->commands.get(i).toCharArray());
			for (int i = 0; i < skill->schematicsGranted.size(); ++i) row.schematics.insert(skill->schematicsGranted.get(i).toCharArray());
			for (int i = 0; i < skill->schematicsRevoked.size(); ++i) row.revokedSchematics.insert(skill->schematicsRevoked.get(i).toCharArray());
			for (int i = 0; i < skill->skillModifiers.size(); ++i) {
				auto entry = &skill->skillModifiers.elementAt(i);
				row.modifiers[entry->getKey().toCharArray()] = entry->getValue();
			}
			rows.push_back(row);
		}
		std::string reason;
		if (!professionCatalog.reset(rows, policy, reason)) throw std::runtime_error(reason);
		professionCatalogReady = true;
		loadProfessionProtocolIdentity();
		if (!professionCatalog.complete())
			warning("Profession catalog is older/incomplete; align the local TRE list before enforcement");

		if (mode == "enforced") {
			if (!professionDigestsReady) {
				error("Profession activation remains disabled because the policy or skill catalog identity is unavailable");
				return;
			}
			professionActivationMode = StardustProfessionActivation::Enforced;
			const char* testOverlaps = std::getenv("CORE3_TEST_LEGACY_SKILL_OVERLAPS");
			testLegacySkillOverlaps = testOverlaps != nullptr && std::string(testOverlaps) == "1";
			if (testLegacySkillOverlaps)
				warning("Test server migration enabled. Unmarked legacy overlaps will follow learned skills before first selection.");
		} else if (mode == "observe") {
			professionActivationMode = StardustProfessionActivation::Observe;
		}

		info(true) << "Profession activation mode is " << mode.c_str();
	} catch (std::exception const& exception) {
		error() << "Profession activation remains disabled: " << exception.what();
	}
}

void SkillManager::collectLearnedAbilities(CreatureObject* creature, ProfessionActivation::Names& result) const {
	if (creature == nullptr) return;
	const SkillList* skills = creature->getSkillList();
	for (int i = 0; i < skills->size(); ++i) {
		Skill* skill = skills->get(i);
		if (skill == nullptr) continue;
		auto abilities = skill->getAbilities();
		for (int j = 0; j < abilities->size(); ++j)
			result.insert(ProfessionActivation::commandKey(abilities->get(j).toCharArray()));
	}
}

bool SkillManager::buildProfessionProjection(CreatureObject* creature, ProfessionActivation::Projection& result, bool preview, std::string& reason, const String* proposed) const {
	if (!professionCatalogReady || creature == nullptr) { reason = "Profession catalog/player is unavailable"; return false; }
	auto ghost = creature->getPlayerObject();
	if (ghost == nullptr) { reason = "No PlayerObject"; return false; }
	ProfessionActivation::State state;
	if (!ProfessionActivation::decodeState((proposed == nullptr ? ghost->getProfessionActivationState() : *proposed).toCharArray(), state)) {
		reason = "Invalid or uninitialized persistent profession record"; return false;
	}
	if (!preview && isProfessionActivationEnforced() && ghost->hasPendingProfessionSwitch()) state.selected = 0;
	ProfessionActivation::Names owned, independent, known;
	const SkillList* skills = creature->getSkillList();
	for (int i = 0; i < skills->size(); ++i) if (skills->get(i) != nullptr) owned.insert(skills->get(i)->getSkillName().toCharArray());
	auto external = ghost->getProfessionIndependentAbilities();
	for (int i = 0; i < external->size(); ++i) independent.insert(external->get(i).toCharArray());
	auto knowledge = ghost->getProfessionKnownAbilities();
	for (int i = 0; i < knowledge->size(); ++i)
		if (knowledge->get(i) != nullptr) known.insert(ProfessionActivation::commandKey(knowledge->get(i)->getAbilityName().toCharArray()));
	return professionCatalog.project(owned, independent, state, preview || isProfessionActivationEnforced(), result, reason, &known);
}

bool SkillManager::isProfessionSkillEffective(CreatureObject* creature, Skill* skill) const {
	if (!isProfessionActivationEnforced() || (creature != nullptr && !creature->isPlayerCreature())) return true;
	if (!professionCatalogReady || creature == nullptr || skill == nullptr) return false;
	unsigned id = professionCatalog.professionId(skill->getSkillName().toCharArray());
	if (id == 0) return true;
	auto ghost = creature->getPlayerObject();
	ProfessionActivation::State state;
	if (ghost == nullptr || !ProfessionActivation::decodeState(ghost->getProfessionActivationState().toCharArray(), state)) return false;
    if (ghost->hasPendingProfessionSwitch()) state.selected = 0;
	ProfessionActivation::Names owned;
	const SkillList* skills = creature->getSkillList();
	for (int i = 0; i < skills->size(); ++i) if (skills->get(i) != nullptr) owned.insert(skills->get(i)->getSkillName().toCharArray());
	// Contribution removal may run immediately after ownership was surrendered.
	owned.insert(skill->getSkillName().toCharArray());
	return professionCatalog.skillEffective(skill->getSkillName().toCharArray(), owned, state);
}

bool SkillManager::canRemoveProfessionSkill(CreatureObject* creature, Skill* skill) const {
    if (creature != nullptr && creature->getPlayerObject() != nullptr && creature->getPlayerObject()->hasPendingProfessionSwitch()) return false;
	if (!isProfessionActivationEnforced() || (creature != nullptr && !creature->isPlayerCreature())) return true;
	if (creature == nullptr || skill == nullptr || !professionCatalogReady) return false;
	auto ghost = creature->getPlayerObject();
	ProfessionActivation::State state;
	if (ghost == nullptr || !ProfessionActivation::decodeState(ghost->getProfessionActivationState().toCharArray(), state) || state.revision == UINT64_MAX) return false;
	ProfessionActivation::Names after;
	auto skills = creature->getSkillList();
	for (int i = 0; i < skills->size(); ++i) if (skills->get(i) != nullptr && skills->get(i) != skill) after.insert(skills->get(i)->getSkillName().toCharArray());
	return !(state.selected & ~professionCatalog.learnedNovices(after));
}

void SkillManager::noteProfessionOwnershipChange(CreatureObject* creature) const {
	if (creature == nullptr) return;
	auto ghost = creature->getPlayerObject();
	ProfessionActivation::State state;
	if (ghost == nullptr || !ProfessionActivation::decodeState(ghost->getProfessionActivationState().toCharArray(), state)) return;
	if (state.revision == UINT64_MAX) { warning("Profession ownership revision exhausted"); return; }
	++state.revision;
	ghost->storeProfessionActivationState(String(ProfessionActivation::encodeState(state).c_str()));
}

bool SkillManager::isProfessionAbilityEffective(CreatureObject* creature, const String& ability) const {
	if (creature == nullptr) return false;
	auto ghost = creature->getPlayerObject();
	if (ghost == nullptr) return false;
	if (!isProfessionActivationEnforced()) return ghost->hasAbility(ability);
	if (!professionCatalogReady || !ghost->getProfessionKnownAbilities()->contains(ability)) return false;
	ProfessionActivation::Names owned, independent, known;
	std::string key = ProfessionActivation::commandKey(ability.toCharArray());
	known.insert(key);
	if (ghost->hasIndependentProfessionAbility(ability)) independent.insert(key);
	const SkillList* skills = creature->getSkillList();
	for (int i = 0; i < skills->size(); ++i) if (skills->get(i) != nullptr) owned.insert(skills->get(i)->getSkillName().toCharArray());
	ProfessionActivation::State state;
	if (!ProfessionActivation::decodeState(ghost->getProfessionActivationState().toCharArray(), state)) state.version = 0;
    if (ghost->hasPendingProfessionSwitch()) state.selected = 0;
	return professionCatalog.abilityEffective(key, owned, independent, known, state);
}

bool SkillManager::isProfessionCommandAuthorized(CreatureObject* creature, const QueueCommand* command) const {
    if (creature != nullptr && creature->isPet() && command != nullptr && !isProfessionPetCommandAuthorized(creature, nullptr, command->getQueueCommandName())) return false;
    if (creature != nullptr && creature->isPlayerCreature()) {
        auto ghost = creature->getPlayerObject();
        if (ghost != nullptr && ghost->hasPendingProfessionSwitch() && command != nullptr &&
            command->getQueueCommandName() != "dismount" && command->getQueueCommandName() != "logout") return false;
    }
	if (!isProfessionActivationEnforced()) return true;
	if (creature == nullptr || command == nullptr) return false;
	if (!creature->isPlayerCreature()) return isProfessionPetCommandAuthorized(creature, nullptr, command->getQueueCommandName());
	auto ghost = creature->getPlayerObject();
	if (ghost == nullptr || !professionCatalogReady) return false;
	const String& required = command->getCharacterAbility();
	if (!required.isEmpty() && !ghost->hasEffectiveAbility(required)) return false;
	const String& name = command->getQueueCommandName();
	return !professionCatalog.knowsAbility(name.toCharArray()) || ghost->hasEffectiveAbility(name);
}

bool SkillManager::isProfessionPetCommandAuthorized(CreatureObject* actor, CreatureObject* issuer, const String& command) const {
    if (actor != nullptr && actor->isPet()) {
        auto owner = actor->getLinkedCreature().get();
        ManagedReference<PlayerObject*> ghost = owner == nullptr ? nullptr : owner->getPlayerObject().get();
        String name = command.toLowerCase();
        if (ghost != nullptr && ghost->hasPendingProfessionSwitch() && name != "petstore" && name != "petrecover" && name != "petrelease" && name != "petfeed") return false;
    }
	if (!isProfessionActivationEnforced() || actor == nullptr || !actor->isPet()) return true;
	auto device = actor->getControlDevice().get().castTo<PetControlDevice*>();
	if (device == nullptr) return false;
	if (device->getPetType() != PetManager::CREATUREPET) return true;
	String name = command.toLowerCase();
	if (name == "petstore" || name == "petrecover" || name == "petrelease" || name == "petfeed") return true;
    if (issuer == nullptr && (!device->isProfessionPetOrderValid() || !device->isProfessionPetCallValid())) return false;
	auto owner = actor->getLinkedCreature().get();
	if (owner == nullptr) return false;
	auto creaturePet = dynamic_cast<Creature*>(actor);
	bool needsHandler = creaturePet == nullptr || creaturePet->getAdultLevel() > 10 || creaturePet->isVicious();
	bool basic = name == "attack" || name == "petattack" || name == "petfollow" || name == "petstay";
	if (!basic) needsHandler = true;
	auto ghost = owner->getPlayerObject();
	if (ghost == nullptr) return false;
	unsigned count = 0;
	int levels = 0;
	for (int i = 0; i < ghost->getActivePetsSize(); ++i) {
		auto pet = ghost->getActivePet(i);
		auto candidate = pet != nullptr ? dynamic_cast<Creature*>(pet) : nullptr;
		if (candidate != nullptr) { ++count; levels += candidate->getAdultLevel(); }
	}
	if (count > 1 || levels > 10) needsHandler = true;
	if (!needsHandler) return true;
	if (!owner->hasEffectiveSkill("outdoors_creaturehandler_novice")) return false;
	if (issuer == nullptr) {
		auto commander = device->getLastCommander().get();
		if (commander != nullptr && commander->isPlayerCreature()) issuer = commander->asCreatureObject();
	}
	return issuer == nullptr || issuer->hasEffectiveSkill("outdoors_creaturehandler_novice");
}

void SkillManager::collectProfessionCombatPlayers(CreatureObject* actor, Vector<ManagedReference<PlayerObject*>>& result) const {
	if (actor == nullptr) return;
	if (actor->isPlayerCreature()) {
		auto ghost = actor->getPlayerObject();
		if (ghost != nullptr && !ghost->_isMarkedForDeletion() && !result.contains(ghost)) result.add(ghost);
	} else if (actor->isPet()) {
		auto owner = actor->getLinkedCreature().get();
		if (owner != nullptr && owner->isPlayerCreature()) collectProfessionCombatPlayers(owner, result);
		auto device = actor->getControlDevice().get().castTo<PetControlDevice*>();
		if (device != nullptr) {
			auto commander = device->getLastCommander().get();
			if (commander != nullptr && commander->isPlayerCreature()) collectProfessionCombatPlayers(commander->asCreatureObject(), result);
		}
	}
}

void SkillManager::recordProfessionCombat(CreatureObject* actor, bool open, bool pointOnly) const {
	Vector<ManagedReference<PlayerObject*>> players;
	collectProfessionCombatPlayers(actor, players);
	for (int i = 0; i < players.size(); ++i)
		if (!players.get(i)->noteProfessionCombat(pointOnly ? 0 : actor->getObjectID(), open))
			warning("Invalid saved profession combat record retained for review");
}

void SkillManager::recordProfessionAssistance(CreatureObject* helper, CreatureObject* recipient) const {
	if (helper == nullptr || recipient == nullptr) return;
	bool relevant = recipient->isInCombat();
	Vector<ManagedReference<PlayerObject*>> recipients;
	collectProfessionCombatPlayers(recipient, recipients);
	Time now;
	for (int i = 0; !relevant && i < recipients.size(); ++i) {
		ProfessionCombat::State state;
		String saved = recipients.get(i)->getProfessionCombatState();
		uint64_t deadline = 0;
		relevant = !saved.isEmpty() && (!ProfessionCombat::decode(saved.toCharArray(), state) || !state.ready(now.getMiliTime(), deadline));
	}
	if (!relevant) return;
	recordProfessionCombat(helper, false, true);
	recordProfessionCombat(recipient, false, true);
}

bool SkillManager::isProfessionSwitchReady(CreatureObject* creature, uint64& clearAt, uint64& nextSwitchAt, std::string& reason) const {
	clearAt = nextSwitchAt = 0;
	if (creature == nullptr || !creature->isPlayerCreature() || creature->isDead() || creature->isIncapacitated() || creature->getZoneServer() == nullptr) {
		reason = "Character is unavailable"; return false;
	}
	auto ghost = creature->getPlayerObject();
	ProfessionActivation::State selection;
	if (ghost == nullptr || !ProfessionActivation::decodeState(ghost->getProfessionActivationState().toCharArray(), selection) || (selection.flags & ProfessionActivation::LegacyGrantReview)) {
		reason = "Saved activation state requires preparation"; return false;
	}
	nextSwitchAt = selection.nextSwitchAt;
	Time now;
	if (creature->isInCombat() || creature->getDefenderList()->size() != 0) {
		recordProfessionCombat(creature, true); reason = "Character is in combat"; return false;
	}
	for (int i = 0; i < ghost->getActivePetsSize(); ++i) {
		auto pet = ghost->getActivePet(i);
		if (pet != nullptr && (pet->isInCombat() || pet->getDefenderList()->size() != 0)) {
			recordProfessionCombat(pet, true); reason = "Controlled pet is in combat"; return false;
		}
	}
	ProfessionCombat::State combat;
	String saved = ghost->getProfessionCombatState();
	if (!saved.isEmpty() && !ProfessionCombat::decode(saved.toCharArray(), combat)) {
		reason = "Saved combat state requires preparation"; return false;
	}
	for (auto source : combat.sources) {
		auto object = creature->getZoneServer()->getObject(source).castTo<CreatureObject*>();
		if (object != nullptr && (object->isInCombat() || object->getDefenderList()->size() != 0)) {
			reason = "Combat source is still active"; return false;
		}
		ghost->noteProfessionCombat(source, false);
	}
	saved = ghost->getProfessionCombatState();
	if (!saved.isEmpty() && !ProfessionCombat::decode(saved.toCharArray(), combat)) { reason = "Invalid combat state"; return false; }
	combat.touch(selection.lastCombatAt);
	uint64_t deadline = 0;
	bool ready = combat.ready(now.getMiliTime(), deadline);
	clearAt = deadline;
	if (!ready) { reason = "Combat or the continuous combat-clear interval is pending"; return false; }
	if (now.getMiliTime() < nextSwitchAt) { reason = "Switching cooldown is pending"; return false; }
	reason.clear(); return true;
}

bool SkillManager::collectProfessionModifiers(CreatureObject* creature, VectorMap<String, int>& result) const {
	ProfessionActivation::Projection projection;
	std::string reason;
	if (buildProfessionProjection(creature, projection, false, reason)) {
		for (auto const& entry : projection.modifiers) result.put(String(entry.first.c_str()), entry.second);
		return true;
	}
	if (creature == nullptr || (isProfessionActivationEnforced() && creature->isPlayerCreature())) return false;
	// Disabled mode retains the old projection even when a local policy/catalog needs alignment.
	const SkillList* skills = creature->getSkillList();
	for (int i = 0; i < skills->size(); ++i) {
		Skill* skill = skills->get(i);
		if (skill == nullptr) continue;
		auto mods = skill->getSkillModifiers();
		for (int j = 0; j < mods->size(); ++j) {
			auto entry = &mods->elementAt(j);
			int64 value = int64(result.get(entry->getKey())) + entry->getValue();
			if (value < INT_MIN || value > INT_MAX) return false;
			result.put(entry->getKey(), int(value));
		}
	}
	return true;
}

// Called only from a failed enforced rebuild with the creature locked. Queries
// and previews must never migrate a character or change a journal decision.
bool SkillManager::tryResolveInitialSkillOverlaps(CreatureObject* actor, PlayerObject* ghost, ProfessionActivation::Projection& projection, std::string& reason) const {
	Locker ghostLock(ghost);
	ProfessionActivation::State state;
	if (!ProfessionActivation::decodeState(ghost->getProfessionActivationState().toCharArray(), state))
		return false;

	if (!(state.flags & ProfessionActivation::LegacyGrantReview))
		return false;

	reason = "Legacy ability grants require review";
	if (!testLegacySkillOverlaps || (state.flags & ProfessionActivation::Initialized) ||
		state.revision == UINT64_MAX || ghost->getParentID() != actor->getObjectID() || ghost->_isMarkedForDeletion())
		return false;

	ProfessionTransactions::Journal journal;
	if (ProfessionSwitchJournal::instance().read(actor->getObjectID(), ghost->getObjectID(), journal) != ProfessionSwitchJournal::Missing) {
		reason = "Legacy review requires a verified absence of a switch journal";
		return false;
	}

	// Only unmarked overlaps follow the skill. Recorded independent grants and
	// explicit revocations are already accounted for by the normal projection.
	state.flags &= ~ProfessionActivation::LegacyGrantReview;
	++state.revision;
	String candidate(ProfessionActivation::encodeState(state).c_str());
	if (!buildProfessionProjection(actor, projection, true, reason, &candidate))
		return false;

	if (!ghost->storeProfessionActivationState(candidate)) {
		reason = "Could not save the initial legacy ability review";
		return false;
	}

	info(true) << "Resolved test-server legacy skill overlaps for creature " << actor->getObjectID();
	return true;
}

bool SkillManager::rebuildProfessionContributions(CreatureObject* creature, bool notifyClient, bool completingSwitch) {
	if (creature == nullptr) return false;
	Locker ownerLock(creature);
	auto ghost = creature->getPlayerObject();
	if (ghost == nullptr) return false;
	if (!ghost->initializeProfessionActivationState())
		warning("Invalid saved profession state retained for review; legacy mode remains available");
	ProfessionActivation::Projection projection;
	std::string reason;
	bool projected = buildProfessionProjection(creature, projection, completingSwitch && isProfessionActivationEnforced(), reason);
	if (!projected && isProfessionActivationEnforced() && !completingSwitch)
		projected = tryResolveInitialSkillOverlaps(creature, ghost, projection, reason);

	if (!projected) {
		if (isProfessionActivationEnforced()) {
			warning() << "Profession contribution rebuild deferred for creature " << creature->getObjectID() << ": " << reason.c_str();
			return false;
		}
		// A missing catalog or quarantined record must not break legacy training.
		auto knowledge = ghost->getProfessionKnownAbilities();
		for (int i = 0; i < knowledge->size(); ++i)
			if (knowledge->get(i) != nullptr)
				projection.abilities.insert(ProfessionActivation::commandKey(knowledge->get(i)->getAbilityName().toCharArray()));
		VectorMap<String, int> modifiers;
		if (!collectProfessionModifiers(creature, modifiers)) return false;
		for (int i = 0; i < modifiers.size(); ++i)
			projection.modifiers[modifiers.elementAt(i).getKey().toCharArray()] = modifiers.get(i);
		const SkillList* skills = creature->getSkillList();
		for (int i = 0; i < skills->size(); ++i) {
			if (skills->get(i) == nullptr) continue;
			auto groups = skills->get(i)->getSchematicsGranted();
			for (int j = 0; j < groups->size(); ++j) projection.schematicGroups.insert(groups->get(j).toCharArray());
		}
	}
	Vector<String> abilities, groups;
	for (auto const& ability : projection.abilities) abilities.add(String(ability.c_str()));
	for (auto const& group : projection.schematicGroups) groups.add(String(group.c_str()));
	SkillModGroup current;
	{
		Locker modLock(creature->getSkillModMutex());
		current = *creature->getSkillModList()->getSkillModGroup(SkillModManager::SKILLBOX);
	}
	ProfessionActivation::Names modNames;
	for (int i = 0; i < current.size(); ++i) modNames.insert(current.elementAt(i).getKey().toCharArray());
	for (auto const& entry : projection.modifiers) modNames.insert(entry.first);
	VectorMap<String, int> deltas;
	for (auto const& name : modNames) {
		String key(name.c_str());
		auto found = projection.modifiers.find(name);
		int desired = found == projection.modifiers.end() ? 0 : found->second;
		int old = current.get(key);
		int64 delta = int64(desired) - old;
		if (delta < INT_MIN || delta > INT_MAX) {
			error("Invalid skill-box modifier delta; refusing integer overflow");
			return false;
		}
		if (delta != 0) deltas.put(key, int(delta));
	}
	ghost->reconcileProfessionAbilities(abilities, notifyClient);
	for (int i = 0; i < deltas.size(); ++i)
		creature->addSkillMod(SkillModManager::SKILLBOX, deltas.elementAt(i).getKey(), deltas.get(i), notifyClient);
	Vector<ManagedReference<DraftSchematic*>> schematics;
	SchematicMap::instance()->collectProfessionSchematics(groups, schematics);
	ghost->replaceProfessionSchematics(schematics, notifyClient);
	if (professionActivationMode == StardustProfessionActivation::Observe) {
		ProfessionActivation::Projection preview;
		if (!buildProfessionProjection(creature, preview, true, reason))
			debug() << "Profession shadow projection requires preparation: " << reason.c_str();
	}
    return true;
}

void SkillManager::updateXpLimits(PlayerObject* ghost) {
	if (ghost == nullptr || !ghost->isPlayerObject()) {
		return;
	}

	VectorMap<String, int>* xpTypeCapList = ghost->getXpTypeCapList();
	xpTypeCapList->removeAll();

	//Iterate over the player skills and update xp limits accordingly.
	ManagedReference<CreatureObject*> player = ghost->getParentRecursively(SceneObjectType::PLAYERCREATURE).castTo<CreatureObject*>();

	if(player == nullptr)
		return;

	const SkillList* playerSkillBoxList = player->getSkillList();

	for(int i = 0; i < playerSkillBoxList->size(); ++i) {
		Skill* skillBox = playerSkillBoxList->get(i);

		if (skillBox == nullptr || skillBox->getXpCap() == 0)
			continue;

		if (!xpTypeCapList->contains(skillBox->getXpType())) {
			xpTypeCapList->put(skillBox->getXpType(), skillBox->getXpCap());
		} else if (xpTypeCapList->get(skillBox->getXpType()) < skillBox->getXpCap()) {
			xpTypeCapList->get(skillBox->getXpType()) = skillBox->getXpCap();
		}
	}

	//Add defaults when no skill box caps exist
	for (int i = 0; i < defaultXpLimits.size(); ++i) {
		String xpType = defaultXpLimits.elementAt(i).getKey();
		int xpLimit = defaultXpLimits.elementAt(i).getValue();

		if (!xpTypeCapList->contains(xpType))
			xpTypeCapList->put(xpType, xpLimit);
	}

	//Iterate over the player xp types and cap all xp types to the limits.
	DeltaVectorMap<String, int>* experienceList = ghost->getExperienceList();

	for (int i = 0; i < experienceList->size(); ++i) {
		String xpType = experienceList->getKeyAt(i);
		if (experienceList->get(xpType) > xpTypeCapList->get(xpType)) {
			TransactionLog trx(TrxCode::EXPERIENCE, player);
			ghost->addExperience(trx, xpType, xpTypeCapList->get(xpType) - experienceList->get(xpType), true);
		}
	}
}

bool SkillManager::canLearnSkill(const String& skillName, CreatureObject* creature, bool noXpRequired) {
    if (creature != nullptr && creature->isPlayerCreature()) {
        auto ghost = creature->getPlayerObject();
        if (ghost != nullptr && ghost->hasPendingProfessionSwitch()) return false;
    }

	if (isProfessionActivationEnforced() && creature != nullptr && creature->isPlayerCreature()) {
		ManagedReference<PlayerObject*> ghost;
		if (creature != nullptr) ghost = creature->getPlayerObject();
		ProfessionActivation::State state;
		if (ghost == nullptr || !ProfessionActivation::decodeState(ghost->getProfessionActivationState().toCharArray(), state) || state.revision == UINT64_MAX) return false;
	}
	Skill* skill = skillMap.get(skillName.hashCode());

	if (skill == nullptr) {
		return false;
	}

	//If they already have the skill, then return false.
	if (creature->hasSkill(skillName)) {
		return false;
	}

	if (!fulfillsSkillPrerequisites(skillName, creature)) {
		return false;
	}

	ManagedReference<PlayerObject* > ghost = creature->getPlayerObject();
	if (ghost != nullptr) {
		//Check if player has enough xp to learn the skill.
		if (!noXpRequired) {
			if (ghost->getExperience(skill->getXpType()) < skill->getXpCost()) {
				return false;
			}
		}

		// Skill points never restrict training. Prerequisites and XP still apply.
	} else {
		//Could not retrieve player object.
		return false;
	}


	return true;
}

bool SkillManager::fulfillsSkillPrerequisitesAndXp(const String& skillName, CreatureObject* creature) {
	if (!fulfillsSkillPrerequisites(skillName, creature)) {
		return false;
	}

	Skill* skill = skillMap.get(skillName.hashCode());

	if (skill == nullptr) {
		return false;
	}

	ManagedReference<PlayerObject* > ghost = creature->getPlayerObject();
	if (ghost != nullptr) {
		//Check if player has enough xp to learn the skill.
		if (skill->getXpCost() > 0 && ghost->getExperience(skill->getXpType()) < skill->getXpCost()) {
			return false;
		}
	}

	return true;
}

bool SkillManager::fulfillsSkillPrerequisites(const String& skillName, CreatureObject* creature) {
	Skill* skill = skillMap.get(skillName.hashCode());

	if (skill == nullptr) {
		return false;
	}

	if (skillName.contains("admin_") && !(creature->getPlayerObject()->getAdminLevel() > 0)) {
		return false;
	}

	auto requiredSpecies = skill->getSpeciesRequired();
	if (requiredSpecies->size() > 0) {
		bool foundSpecies = false;
		for (int i = 0; i < requiredSpecies->size(); i++) {
			if (creature->getSpeciesName() == requiredSpecies->get(i)) {
				foundSpecies = true;
				break;
			}
		}
		if (!foundSpecies) {
			return false;
		}
	}

	//Check for required skills.
	auto requiredSkills = skill->getSkillsRequired();
	for (int i = 0; i < requiredSkills->size(); ++i) {
		const String& requiredSkillName = requiredSkills->get(i);
		Skill* requiredSkill = skillMap.get(requiredSkillName.hashCode());

		if (requiredSkill == nullptr) {
			continue;
		}

		if (!creature->hasSkill(requiredSkillName)) {
			return false;
		}
	}

	PlayerObject* ghost = creature->getPlayerObject();
	if (ghost == nullptr || ghost->getJediState() < skill->getJediStateRequired()) {
		return false;
	}

	if (ghost->isPrivileged())
		return true;

	if (skillName.beginsWith("force_")) {
		return JediManager::instance()->canLearnSkill(creature, skillName);
	}

	return true;
}

int SkillManager::getForceSensitiveSkillCount(CreatureObject* creature, bool includeNoviceMasterBoxes) {
	const SkillList* skills =  creature->getSkillList();
	int forceSensitiveSkillCount = 0;

	for (int i = 0; i < skills->size(); ++i) {
		const String& skillName = skills->get(i)->getSkillName();
		if (skillName.contains("force_sensitive") && (includeNoviceMasterBoxes || skillName.indexOf("0") != -1)) {
			forceSensitiveSkillCount++;
		}
	}

	return forceSensitiveSkillCount;
}

bool SkillManager::villageKnightPrereqsMet(CreatureObject* creature, const String& skillToDrop) {
	const SkillList* skillList = creature->getSkillList();

	int masteredDisciplines = 0;

	for (int i = 0; i < skillList->size(); ++i) {
		Skill* skill = skillList->get(i);

		String skillName = skill->getSkillName();
		if (skillName.contains("force_discipline_") && skillName.contains("_master")) {
			masteredDisciplines++;
		}
	}

	if (!skillToDrop.isEmpty() && skillToDrop.contains("force_discipline_") && skillToDrop.contains("_master")) {
		masteredDisciplines--;
	}

	return masteredDisciplines >= 2;
}

void SkillManager::getPlayerDroidCommands(PlayerObject* ghost, Vector<String>& playerDroidCommands) {
	if (ghost == nullptr) {
		return;
	}

	for (int i = 0; i < droidCommands.size(); ++i) {
		if (ghost->hasAbility(droidCommands.get(i)) && ghost->hasEffectiveAbility(droidCommands.get(i)))
			playerDroidCommands.add(droidCommands.get(i));
	}
}

void SkillManager::captureProfessionEffect(CreatureObject* actor, const String& ability,
        ProfessionEffects::Record& record, ManagedReference<PlayerObject*>& source) const {
    record = ProfessionEffects::Record();
    source = nullptr;
    if (actor == nullptr) return;
    if (!actor->isPlayerCreature()) {
        auto device = actor->getControlDevice().get().castTo<PetControlDevice*>();
        auto owner = actor->getLinkedCreature().get();
        if (actor->isPet() && device != nullptr && device->getPetType() == PetManager::CREATUREPET &&
            owner != nullptr && professionPetNeedsHandler(owner, actor)) {
            captureProfessionEffect(owner, String("tame"), record, source);
            return;
        }
        record.kind = ProfessionEffects::Independent;
        return;
    }
    source = actor->getPlayerObject();
    if (source == nullptr || !professionCatalogReady) return;
    ProfessionActivation::State state;
    if (!ProfessionActivation::decodeState(source->getProfessionActivationState().toCharArray(), state)) return;
    record.kind = ProfessionEffects::Skill;
    record.actor = actor->getObjectID(); record.ghost = source->getObjectID();
    for (unsigned i = 0; i < ProfessionActivation::RestrictedCount; ++i) record.generations[i] = state.generations[i];
    addProfessionEffectAbility(actor, ability, record);
}
void SkillManager::addProfessionEffectAbility(CreatureObject* actor, const String& ability, ProfessionEffects::Record& record) const {
    if (actor == nullptr || ability.isEmpty() || record.kind == ProfessionEffects::Invalid || !actor->isPlayerCreature()) return;
    if (ability.beginsWith("skill:")) {
        std::string skill = ability.subString(6).toCharArray();
        unsigned id = professionCatalog.professionId(skill);
        if (!professionCatalog.contains(skill) || !actor->hasSkill(skill.c_str()) ||
            (isProfessionActivationEnforced() && !actor->hasEffectiveSkill(skill.c_str()))) { record.kind = ProfessionEffects::Invalid; return; }
        if (id) record.required |= static_cast<uint16_t>(1u << (id - 1));
        return;
    }
    // Non-catalog ordinary commands have no profession requirement.
    if (!professionCatalog.knowsAbility(ability.toCharArray())) return;
    auto ghost = actor->getPlayerObject();
    if (ghost == nullptr) { record.kind = ProfessionEffects::Invalid; return; }
    ProfessionActivation::Names owned, independent, known;
    const SkillList* skills = actor->getSkillList();
    for (int i = 0; i < skills->size(); ++i) if (skills->get(i) != nullptr) owned.insert(skills->get(i)->getSkillName().toCharArray());
    std::string key = ProfessionActivation::commandKey(ability.toCharArray());
    const auto* raw = ghost->getProfessionKnownAbilities();
    for (int i = 0; i < raw->size(); ++i) if (raw->get(i) != nullptr && ProfessionActivation::commandKey(raw->get(i)->getAbilityName().toCharArray()) == key) known.insert(key);
    if (ghost->hasIndependentProfessionAbility(ability)) independent.insert(key);
    ProfessionActivation::State state;
    if (!ProfessionActivation::decodeState(ghost->getProfessionActivationState().toCharArray(), state)) { record.kind = ProfessionEffects::Invalid; return; }
    uint16_t mask = 0;
    if (!professionCatalog.effectAuthorizers(key, owned, independent, known, state, isProfessionActivationEnforced(), mask)) { record.kind = ProfessionEffects::Invalid; return; }
    if (mask && std::find(record.alternatives.begin(), record.alternatives.end(), mask) == record.alternatives.end()) record.alternatives.push_back(mask);
}
void SkillManager::addProfessionEffectModifier(CreatureObject* actor, const String& modifier, ProfessionEffects::Record& record) const {
    if (actor == nullptr || record.kind != ProfessionEffects::Skill || !actor->isPlayerCreature()) return;
    ProfessionActivation::Names owned;
    const SkillList* skills = actor->getSkillList();
    for (int i = 0; i < skills->size(); ++i) if (skills->get(i) != nullptr) owned.insert(skills->get(i)->getSkillName().toCharArray());
    ProfessionActivation::State state;
    auto ghost = actor->getPlayerObject();
    if (ghost == nullptr || !ProfessionActivation::decodeState(ghost->getProfessionActivationState().toCharArray(), state)) { record.kind = ProfessionEffects::Invalid; return; }
    record.required |= professionCatalog.effectModifierDependencies(modifier.toCharArray(), owned, state, isProfessionActivationEnforced());
}
bool SkillManager::validateProfessionEffect(PlayerObject* source, const String& token, PlayerObject* changing, const String& candidate) const {
    ProfessionEffects::Record record;
    bool decoded = ProfessionEffects::decode(token.toCharArray(), record);
    if (decoded && (record.kind == ProfessionEffects::Independent || record.kind == ProfessionEffects::Pharmaceutical)) return record.permits(nullptr);
    if (changing != nullptr && source != changing) return true;
    bool enforce = isProfessionActivationEnforced();
    if (changing != nullptr) {
        ProfessionTransactions::Journal committed;
        if (ProfessionSwitchJournal::instance().read(changing->getParentID(), changing->getObjectID(), committed) == ProfessionSwitchJournal::Ready)
            enforce = enforce || committed.phase == ProfessionTransactions::Pending;
    }
    if (!enforce) {
        if (source == nullptr) return true;
        ProfessionTransactions::Journal journal;
        auto status = ProfessionSwitchJournal::instance().read(source->getParentID(), source->getObjectID(), journal);
        if (status == ProfessionSwitchJournal::Missing) return true;
        if (status != ProfessionSwitchJournal::Ready) return false;
    }
    if (!decoded) return false;
    if (source == nullptr || source->_isMarkedForDeletion() || source->getObjectID() != record.ghost || source->getParentID() != record.actor) return false;
    ProfessionActivation::State state;
    String saved = source == changing ? candidate : source->getProfessionActivationState();
    return ProfessionActivation::decodeState(saved.toCharArray(), state) && record.permits(&state, true, enforce);
}

void SkillManager::retainProfessionEffect(PlayerObject* source, CreatureObject* recipient) const {
    if (source == nullptr || recipient == nullptr) return;
    Locker guard(&professionEffectMutex);
    auto& entry = professionEffectRecipients[source->getObjectID()][recipient->getObjectID()];
    if (entry.creature.get() != recipient) entry.references = 0;
    entry.creature = recipient; ++entry.references;
}
void SkillManager::releaseProfessionEffect(PlayerObject* source, CreatureObject* recipient) const {
    if (source == nullptr || recipient == nullptr) return;
    Locker guard(&professionEffectMutex);
    auto actor = professionEffectRecipients.find(source->getObjectID());
    if (actor == professionEffectRecipients.end()) return;
    auto target = actor->second.find(recipient->getObjectID());
    if (target != actor->second.end() && (!target->second.references || !--target->second.references)) actor->second.erase(target);
    if (actor->second.empty()) professionEffectRecipients.erase(actor);
}
void SkillManager::collectProfessionEffectRecipients(PlayerObject* source, Vector<ManagedReference<CreatureObject*>>& recipients) const {
    if (source == nullptr) return;
    Locker guard(&professionEffectMutex);
    auto actor = professionEffectRecipients.find(source->getObjectID());
    if (actor == professionEffectRecipients.end()) return;
    for (auto target = actor->second.begin(); target != actor->second.end();) {
        ManagedReference<CreatureObject*> recipient = target->second.creature.get().get();
        if (recipient == nullptr || recipient->_isMarkedForDeletion()) target = actor->second.erase(target);
        else { if (!recipients.contains(recipient)) recipients.add(recipient); ++target; }
    }
    if (actor->second.empty()) professionEffectRecipients.erase(actor);
}

bool SkillManager::professionPetNeedsHandler(CreatureObject* owner, CreatureObject* pet) const {
    if (owner == nullptr || pet == nullptr) return true;
    auto creature = dynamic_cast<Creature*>(pet);
    if (creature == nullptr || creature->getAdultLevel() > 10 || creature->isVicious()) return true;
    auto ghost = owner->getPlayerObject();
    if (ghost == nullptr) return true;
    for (int i = 0; i < ghost->getActivePetsSize(); ++i) {
        auto active = ghost->getActivePet(i);
        if (active == nullptr || active == pet) continue;
        auto device = active->getControlDevice().get().castTo<PetControlDevice*>();
        if (device != nullptr && device->getPetType() == PetManager::CREATUREPET) return true;
    }
    return false;
}
// Caller holds the actor lock. P4 must retain actor/pet/device locks and recheck the plan before commit.
bool SkillManager::preflightProfessionPets(CreatureObject* actor, Vector<ManagedReference<PetControlDevice*>>& devices, std::string& reason) const {
    devices.removeAll();
    if (actor == nullptr || actor->getPlayerObject() == nullptr || actor->getZoneServer() == nullptr ||
        actor->getZoneServer()->isServerLoading()) { reason = "Pet storage is unavailable"; return false; }
    if (actor->isRidingMount()) { reason = "Dismount before deactivating Creature Handler"; return false; }
    auto ghost = actor->getPlayerObject();
    std::vector<ProfessionEffects::Pet> activePets;
    for (int i = 0; i < ghost->getActivePetsSize(); ++i) {
        auto pet = ghost->getActivePet(i);
        if (pet == nullptr) continue;
        auto device = pet->getControlDevice().get().castTo<PetControlDevice*>();
        if (device == nullptr) { reason = "Active pet has no control device"; return false; }
        auto creature = dynamic_cast<Creature*>(pet);
        activePets.push_back(ProfessionEffects::Pet(pet->getObjectID(), device->getPetType() == PetManager::CREATUREPET,
            creature == nullptr || creature->isVicious(), creature == nullptr ? 11 : creature->getAdultLevel()));
    }
    auto required = ProfessionEffects::petsToStore(activePets);
    for (int i = 0; i < ghost->getActivePetsSize(); ++i) {
        auto pet = ghost->getActivePet(i);
        if (pet == nullptr || !required.count(pet->getObjectID())) continue;
        auto device = pet->getControlDevice().get().castTo<PetControlDevice*>();
        if (device == nullptr || device->getPetType() != PetManager::CREATUREPET) continue;
        if (!device->isASubChildOf(actor) || pet->getLinkedCreature().get() != actor ||
            pet->isInCombat() || pet->getDefenderList()->size() || pet->getZone() == nullptr ||
            device->getControlledObject() != pet) { reason = "A Creature Handler pet cannot be stored safely"; devices.removeAll(); return false; }
        devices.add(device);
    }
    reason.clear(); return true;
}
bool SkillManager::storeProfessionPets(CreatureObject* actor, Vector<ManagedReference<PetControlDevice*>>& devices, std::string& reason) const {
    if (!isProfessionActivationEnforced()) { reason = "Activation cleanup remains disabled"; return false; }
    Vector<ManagedReference<PetControlDevice*>> expected;
    if (!preflightProfessionPets(actor, expected, reason)) return false;
    if (expected.size() != devices.size()) { reason = "Active pets changed during switching"; return false; }
    for (int i = 0; i < expected.size(); ++i) if (!devices.contains(expected.get(i))) { reason = "Pet storage plan changed"; return false; }
    auto ghost = actor->getPlayerObject();
    for (int i = 0; i < devices.size(); ++i) {
        auto device = devices.get(i);
        ManagedReference<AiAgent*> pet = dynamic_cast<AiAgent*>(device->getControlledObject());
        if (pet == nullptr) { reason = "Pet disappeared before storage"; return false; }
        Locker petLock(pet, actor);
        Locker deviceLock(device, actor);
        device->cancelSpawnObject(actor);
        if (!device->storeForProfessionSwitch(actor)) { reason = "Creature Handler pet storage did not complete"; return false; }
        // storeObject returns void and may silently abort/reschedule; verify the real postconditions.
        if (pet->getZone() != nullptr || pet->getLinkedCreature().get() != nullptr || device->getStatus() != 0) {
            reason = "Creature Handler pet storage did not complete"; return false;
        }
        for (int j = 0; j < ghost->getActivePetsSize(); ++j) if (ghost->getActivePet(j) == pet) {
            reason = "Stored pet remains active"; return false;
        }
        device->setLastCommander(nullptr);
    }
    reason.clear(); return true;
}

bool SkillManager::prepareProfessionDeactivation(CreatureObject* actor, const String& candidate,
        Vector<ManagedReference<CreatureObject*>>& recipients, Vector<ManagedReference<PetControlDevice*>>& devices, std::string& reason) const {
    recipients.removeAll(); devices.removeAll();
    if (actor == nullptr || actor->getPlayerObject() == nullptr) { reason = "Missing activation actor"; return false; }
    auto ghost = actor->getPlayerObject();
    ProfessionActivation::State before, after;
    if (!ProfessionActivation::decodeState(ghost->getProfessionActivationState().toCharArray(), before) ||
        !ProfessionActivation::decodeState(candidate.toCharArray(), after) || before.revision == UINT64_MAX || after.revision != before.revision + 1) {
        reason = "Invalid proposed activation revision"; return false;
    }
    uint16_t departed = before.revokedBy(after.selected);
    for (unsigned i = 0; i < ProfessionActivation::RestrictedCount; ++i) {
        bool leaves = (departed & (1u << i)) != 0;
        if ((leaves && before.generations[i] == UINT64_MAX) || after.generations[i] != before.generations[i] + (leaves ? 1 : 0)) {
            reason = "Invalid proposed revocation generation"; return false;
        }
    }
    collectProfessionEffectRecipients(ghost, recipients);
    if (!recipients.contains(actor)) recipients.add(actor);
    if ((departed & (1u << 9)) && !preflightProfessionPets(actor, devices, reason)) return false;
    reason.clear(); return true;
}
bool SkillManager::cleanupProfessionDeactivation(CreatureObject* actor, const String& candidate,
        Vector<ManagedReference<CreatureObject*>>& recipients, Vector<ManagedReference<PetControlDevice*>>& devices, std::string& reason) const {
    if (actor == nullptr || actor->getPlayerObject() == nullptr) return false;
    auto ghost = actor->getPlayerObject();
    ProfessionActivation::State proposed;
    ProfessionTransactions::Journal journal;
    if (ProfessionSwitchJournal::instance().read(actor->getObjectID(), ghost->getObjectID(), journal) != ProfessionSwitchJournal::Ready ||
        !ProfessionActivation::decodeState(candidate.toCharArray(), proposed) ||
        !ProfessionTransactions::sameAuthority(journal.after, proposed) || proposed.revision < journal.after.revision) { reason = "No durable switching decision"; return false; }
    for (int i = 0; i < recipients.size(); ++i) if (!recipients.get(i)->isLockedByCurrentThread()) { reason = "Incomplete recipient lock set"; return false; }
    for (int i = 0; i < devices.size(); ++i) {
        auto device = devices.get(i);
        if (!journal.petBarriers.count(device->getObjectID()) || !device->storeForProfessionSwitch(actor)) { reason = "Pet storage failed"; return false; }
    }
    for (int i = 0; i < recipients.size(); ++i) if (!recipients.get(i)->reconcileProfessionEffects(ghost, candidate)) { reason = "Effect cleanup failed"; return false; }
    reason.clear(); return true;
}
