#ifndef PROFESSIONEFFECTCONTEXT_H_
#define PROFESSIONEFFECTCONTEXT_H_
#include "engine/engine.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "ProfessionEffectProvenance.h"
namespace server { namespace zone { namespace objects { namespace creature {
class CreatureObject;
namespace commands { class QueueCommand; }
}}}}

// Stack-scoped synchronous authority. Delayed work must copy the record, never this frame.
class ProfessionEffectContext {
    static thread_local ProfessionEffectContext* current;
    ProfessionEffectContext* previous;
    CreatureObject* actor;
    bool frozen;
    ProfessionEffects::Record record;
    ProfessionActivation::Names observedModifiers;
    ManagedReference<PlayerObject*> source;
    ProfessionEffectContext(const ProfessionEffectContext&) = delete;
    ProfessionEffectContext& operator=(const ProfessionEffectContext&) = delete;
public:
    ProfessionEffectContext(CreatureObject* actor, const server::zone::objects::creature::commands::QueueCommand* command);
    ProfessionEffectContext(CreatureObject* actor, const String& ability);
    ProfessionEffectContext(PlayerObject* source, const String& token);
    ~ProfessionEffectContext();
    static bool active() { return current != nullptr; }
    static void snapshot(String& token, ManagedReference<PlayerObject*>& source);
    static void noteModifier(CreatureObject* actor, const String& modifier);
};
#endif
