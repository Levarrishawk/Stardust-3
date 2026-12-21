// Standalone P0 contract fixture. Compile once per repository's protocol header.
#ifndef STARDUST_ACTIVATION_PROTOCOL_HEADER
#error Define STARDUST_ACTIVATION_PROTOCOL_HEADER to the header under test
#endif
#include STARDUST_ACTIVATION_PROTOCOL_HEADER
#include <fstream>
#include <iostream>
#include <string>

namespace P = StardustProfessionActivation;
static unsigned checks = 0, failures = 0, rejected = 0;
static void check(bool ok, char const *message) {
    ++checks;
    if (!ok) { ++failures; std::cerr << message << '\n'; }
}
static P::Bytes unhex(std::string const &hex) {
    P::Bytes bytes;
    check(hex.size() % 2 == 0, "Odd hexadecimal input");
    for (size_t i = 0; i + 1 < hex.size(); i += 2) {
        unsigned value = 0;
        for (unsigned n = 0; n < 2; ++n) {
            char const c = hex[i + n];
            check((c >= '0' && c <= '9') || (c >= 'a' && c <= 'f'), "Invalid hexadecimal input");
            value = value * 16 + static_cast<unsigned>(c <= '9' ? c - '0' : c - 'a' + 10);
        }
        bytes.push_back(static_cast<unsigned char>(value));
    }
    return bytes;
}
template<typename T> static void exercise(P::Bytes const &bytes, T &decoded) {
    check(P::decode(&bytes[0], bytes.size(), decoded), "Golden input rejected");
    P::Bytes encoded;
    check(P::encode(decoded, encoded) && encoded == bytes, "Golden encoding differs");
    for (size_t size = 0; size < bytes.size(); ++size) {
        T sentinel; sentinel.actor = 0xdeadbeef;
        bool const accepted = P::decode(&bytes[0], size, sentinel);
        check(!accepted && sentinel.actor == 0xdeadbeef, "Truncated read mutated result");
        if (!accepted) ++rejected;
    }
    T sentinel; sentinel.actor = 0xdeadbeef;
    check(!P::decode(0, bytes.size(), sentinel) && sentinel.actor == 0xdeadbeef, "Null input accepted");
    P::Bytes extra(bytes); extra.push_back(0);
    check(!P::decode(&extra[0], extra.size(), sentinel), "Trailing input accepted");
    for (unsigned offset = 0; offset < 8; ++offset) {
        P::Bytes malformed(bytes); malformed[offset] ^= 0x80;
        check(!P::decode(&malformed[0], malformed.size(), sentinel) && sentinel.actor == 0xdeadbeef,
              "Malformed envelope/version accepted or mutated result");
    }
    T invalid;
    P::Bytes unchanged(1, 0x5a);
    check(!P::encode(invalid, unchanged) && unchanged.size() == 1 && unchanged[0] == 0x5a,
          "Invalid encoding mutated output");
}
template<typename T> static void rejectField(P::Bytes bytes, unsigned offset, uint64_t value, unsigned width) {
    for (unsigned i = 0; i < width; ++i) bytes[offset + i] = static_cast<unsigned char>(value >> (8 * i));
    T sentinel; sentinel.actor = 0xdeadbeef;
    check(!P::decode(&bytes[0], bytes.size(), sentinel) && sentinel.actor == 0xdeadbeef,
          "Malformed incoming field accepted or mutated result");
}
static void badApply(P::Apply value) {
    P::Bytes bytes(1, 0x5a);
    check(!P::encode(value, bytes) && bytes.size() == 1 && bytes[0] == 0x5a, "Bad Apply accepted");
}
static void badState(P::State value) {
    P::Bytes bytes(1, 0x5a);
    check(!P::encode(value, bytes) && bytes.size() == 1 && bytes[0] == 0x5a, "Bad State accepted");
}
int main(int argc, char **argv) {
    if (argc != 2) return 2;
    check(P::crc("123456789") == 0xfc891918U, "Wrong SWG CRC variant");
    for (unsigned value = 0; value < 65536; ++value) {
        unsigned count = 0;
        for (unsigned bits = value; bits; bits >>= 1) count += bits & 1;
        check(P::validSelection(static_cast<uint16_t>(value)) == (value < 16384 && count <= 3),
              "Selection mask acceptance differs");
    }
    std::ifstream input(argv[1]);
    check(input.good(), "Cannot open golden vectors");
    std::string name, hex;
    unsigned examples = 0;
    P::Apply validApply;
    P::State validState;
    while (input >> name >> hex) {
        ++examples;
        P::Bytes const bytes = unhex(hex);
        if (name == "hello") {
            P::Hello v; exercise(bytes, v);
            rejectField<P::Hello>(bytes, 8, 0, 2);
            rejectField<P::Hello>(bytes, 74, 0, 8);
            rejectField<P::Hello>(bytes, 82, 0, 8);
            check(bytes.size() == P::HelloSize && v.actor == 0x0102030405060708ULL &&
                  v.clientNonce == 0x1112131415161718ULL, "Hello scalar fields differ");
            for (unsigned i = 0; i < 32; ++i)
                check(v.policy.data[i] == i && v.catalog.data[i] == 0xa0 + i, "Hello digest differs");
        } else if (name == "query") {
            P::Query v; exercise(bytes, v);
            rejectField<P::Query>(bytes, 8, 0, 4);
            rejectField<P::Query>(bytes, 12, 0, 8);
            rejectField<P::Query>(bytes, 20, 0, 8);
            check(bytes.size() == P::QuerySize && v.request == 0x11223344 && v.knownRevision == 7 &&
                  v.actor == 0x0102030405060708ULL && v.session == 0x2122232425262728ULL,
                  "Query scalar fields differ");
        } else if (name == "apply") {
            P::Apply v; exercise(bytes, v); validApply = v;
            rejectField<P::Apply>(bytes, 8, 0, 2);
            rejectField<P::Apply>(bytes, 10, 0, 4);
            rejectField<P::Apply>(bytes, 14, 0, 8);
            rejectField<P::Apply>(bytes, 22, 0, 8);
            rejectField<P::Apply>(bytes, 30, 0, 8);
            rejectField<P::Apply>(bytes, 38, 0x4000, 2);
            rejectField<P::Apply>(bytes, 38, 0x8000, 2);
            rejectField<P::Apply>(bytes, 38, 15, 2);
            check(bytes.size() == P::ApplySize && v.request == 0x11223344 && v.expectedRevision == 7 &&
                  v.actor == 0x0102030405060708ULL && v.session == 0x2122232425262728ULL &&
                  v.selected == 0x2804, "Apply scalar fields differ");
        } else {
            P::State v; exercise(bytes, v);
            check(bytes.size() == P::StateSize && v.actor == 0x0102030405060708ULL &&
                  v.clientNonce == 0x1112131415161718ULL && v.session == 0x2122232425262728ULL &&
                  v.serverNow == 1800000000000ULL && v.combatClearMs == 60000 &&
                  v.switchingCooldownMs == 900000 && v.mode == P::Enforced, "State scalar fields differ");
            for (unsigned i = 0; i < 32; ++i)
                check(v.policy.data[i] == i && v.catalog.data[i] == 0xa0 + i, "State digest differs");
            if (name == "applied") {
                validState = v;
                rejectField<P::State>(bytes, 8, 0, 2);
                rejectField<P::State>(bytes, 74, 0, 8);
                rejectField<P::State>(bytes, 82, 0, 8);
                rejectField<P::State>(bytes, 90, 0, 8);
                rejectField<P::State>(bytes, 98, 0, 8);
                rejectField<P::State>(bytes, 106, 0, 4);
                rejectField<P::State>(bytes, 110, 5, 1);
                rejectField<P::State>(bytes, 111, 17, 2);
                rejectField<P::State>(bytes, 113, 3, 1);
                rejectField<P::State>(bytes, 114, 2, 1);
                rejectField<P::State>(bytes, 114, 0, 1);
                rejectField<P::State>(bytes, 115, 64, 2);
                rejectField<P::State>(bytes, 117, 15, 2);
                rejectField<P::State>(bytes, 119, 0, 8);
                rejectField<P::State>(bytes, 143, 0, 4);
                rejectField<P::State>(bytes, 147, 0, 4);
                check(v.revision == 8 && v.request == 0x11223344 && v.outcome == P::Applied &&
                      v.reason == P::None && v.initialized == 1 && v.gates == P::CooldownGate &&
                      v.selected == 0x2804 && v.switchAllowedAt == 1800000900000ULL &&
                      v.combatClearAt == 1800000000000ULL, "Applied result fields differ");
            } else if (name == "uninitialized") {
                check(v.revision == 1 && !v.request && v.outcome == P::Snapshot && !v.initialized &&
                      v.reason == P::None && v.gates == P::InitialSelectionGate && !v.selected &&
                      !v.switchAllowedAt && !v.combatClearAt, "Initial selection fields differ");
            } else if (name == "cooldown_rejection") {
                check(v.revision == 7 && v.request == 0x11223344 && v.outcome == P::Rejected &&
                      v.reason == P::SwitchingCooldown && v.selected == 0x1804 && v.initialized == 1,
                      "Rejected result fields differ");
            } else check(false, "Unknown golden vector");
        }
    }
    check(examples == 6, "Expected six independent golden vectors");
    P::Apply a = validApply;
    a.request = 0; badApply(a); a = validApply;
    a.actor = 0; badApply(a); a = validApply;
    a.session = 0; badApply(a); a = validApply;
    a.expectedRevision = 0; badApply(a); a = validApply;
    a.selected = 0x4000; badApply(a); a.selected = 0x8000; badApply(a);
    a.selected = 15; badApply(a); a = validApply;
    a.policyVersion = 0; badApply(a);
    a.policyVersion = 2;
    check(P::valid(a), "Nonzero foreign policy cannot reach negotiation checks");
    P::State s = validState;
    s.outcome = 255; badState(s); s = validState;
    s.reason = 17; badState(s); s = validState;
    s.mode = 3; badState(s); s = validState;
    s.initialized = 2; badState(s); s = validState;
    s.initialized = 0; badState(s); s = validState;
    s.gates = 64; badState(s); s = validState;
    s.combatClearMs = 0; badState(s); s = validState;
    s.switchingCooldownMs = 0; badState(s); s = validState;
    s.request = 0; badState(s); s = validState;
    s.outcome = P::Snapshot; badState(s); s = validState;
    s.outcome = P::Rejected; badState(s); s = validState;
    s.outcome = P::Rejected; s.reason = P::SwitchingCooldown; s.request = 0; badState(s);
    s.reason = P::PolicyMismatch;
    check(P::valid(s), "Negotiation rejection with request zero rejected");
    s = validState; s.mode = P::Disabled; s.combatClearMs = s.switchingCooldownMs = 0;
    check(P::valid(s), "Disabled capability cannot represent unconfigured timers");
    a = validApply; a.selected = 0;
    check(P::valid(a), "Explicit empty selection rejected");
    std::cout << "PROFESSION_ACTIVATION_CONTRACT checks=" << checks << " rejected_prefixes=" << rejected
              << " failures=" << failures << '\n';
    return failures ? 1 : 0;
}
