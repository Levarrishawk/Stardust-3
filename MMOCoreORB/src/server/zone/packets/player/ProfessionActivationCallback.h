#ifndef PROFESSIONACTIVATIONCALLBACK_H_
#define PROFESSIONACTIVATIONCALLBACK_H_
#include "server/zone/packets/MessageCallback.h"
#include "server/zone/managers/skill/SkillManager.h"
#include "ProfessionActivationProtocol.h"

template<unsigned Size> class ProfessionActivationCallback : public MessageCallback {
    StardustProfessionActivation::Bytes bytes;
public:
    ProfessionActivationCallback(ZoneClientSession* client, ZoneProcessServer* server) : MessageCallback(client, server) {}
    void parse(Message* message) override {
        int start = message->getOffset() - 6;
        if (start < 0 || message->size() - start != Size) return;
        const auto* data = reinterpret_cast<const unsigned char*>(message->getBuffer()) + start;
        bytes.assign(data, data + Size);
    }
    void run() override { if (!bytes.empty()) SkillManager::instance()->handleProfessionActivation(client, bytes); }
};
typedef ProfessionActivationCallback<90> ProfessionActivationHelloCallback;
typedef ProfessionActivationCallback<36> ProfessionActivationQueryCallback;
typedef ProfessionActivationCallback<40> ProfessionActivationApplyCallback;
#endif
