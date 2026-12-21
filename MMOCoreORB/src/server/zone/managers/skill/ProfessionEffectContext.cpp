#include "ProfessionEffectContext.h"
#include "SkillManager.h"
#include <algorithm>
#include "server/zone/objects/creature/commands/QueueCommand.h"
#include "server/zone/objects/creature/CreatureObject.h"

thread_local ProfessionEffectContext* ProfessionEffectContext::current = nullptr;
ProfessionEffectContext::ProfessionEffectContext(CreatureObject* actor, const QueueCommand* command)
    : previous(current), actor(actor), frozen(false) {
    SkillManager::instance()->captureProfessionEffect(actor, command == nullptr ? String() : command->getCharacterAbility(), record, source);
    if (command != nullptr) SkillManager::instance()->addProfessionEffectAbility(actor, command->getQueueCommandName(), record);
    if (previous != nullptr && actor != nullptr && previous->record.actor == actor->getObjectID()) {
        auto own = record;
        record = previous->record; source = previous->source; frozen = previous->frozen;
        if (!frozen) {
            record.required |= own.required;
            for (auto mask : own.alternatives) if (std::find(record.alternatives.begin(), record.alternatives.end(), mask) == record.alternatives.end()) record.alternatives.push_back(mask);
        }
    }
    current = this;
}
ProfessionEffectContext::ProfessionEffectContext(CreatureObject* actor, const String& ability)
    : previous(current), actor(actor), frozen(false) {
    SkillManager::instance()->captureProfessionEffect(actor, ability, record, source);
    if (previous != nullptr && actor != nullptr && previous->record.actor == actor->getObjectID()) {
        auto own = record;
        record = previous->record; source = previous->source; frozen = previous->frozen;
        if (!frozen) {
            record.required |= own.required;
            for (auto mask : own.alternatives) if (std::find(record.alternatives.begin(), record.alternatives.end(), mask) == record.alternatives.end()) record.alternatives.push_back(mask);
        }
    }
    current = this;
}
ProfessionEffectContext::ProfessionEffectContext(PlayerObject* source, const String& token)
    : previous(current), actor(nullptr), frozen(true), source(source) {
    ProfessionEffects::decode(token.toCharArray(), record);
    current = this;
}
ProfessionEffectContext::~ProfessionEffectContext() {
    if (previous != nullptr && !previous->frozen && !frozen && record.actor && previous->record.actor == record.actor)
        previous->record.required |= record.required;
    current = previous;
}
void ProfessionEffectContext::snapshot(String& token, ManagedReference<PlayerObject*>& source) {
    ProfessionEffects::Record independent;
    independent.kind = ProfessionEffects::Independent;
    ProfessionEffects::Record record = current == nullptr ? independent : current->record;
    if (record.kind == ProfessionEffects::Skill && !record.required && record.alternatives.empty()) record.kind = ProfessionEffects::Independent;
    token = ProfessionEffects::encode(record).c_str();
    if (token.isEmpty()) token = "PE1:INVALID";
    source = current == nullptr ? nullptr : current->source.get();
}
void ProfessionEffectContext::noteModifier(CreatureObject* actor, const String& modifier) {
    if (current != nullptr && !current->frozen && current->actor == actor &&
        current->observedModifiers.insert(modifier.toCharArray()).second)
        SkillManager::instance()->addProfessionEffectModifier(actor, modifier, current->record);
}
