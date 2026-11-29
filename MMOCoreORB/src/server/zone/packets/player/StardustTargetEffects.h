#ifndef STARDUST_TARGET_EFFECTS_H_
#define STARDUST_TARGET_EFFECTS_H_

#include "engine/service/proto/BaseMessage.h"

namespace StardustTargetEffects {
constexpr auto gcwTefModifier = "stardust_tef_gcw"_hashCode;
constexpr auto crackdownTefModifier = "stardust_tef_crackdown"_hashCode;
constexpr auto bountyTefModifier = "stardust_tef_bounty"_hashCode;
constexpr auto pvpAreaTefModifier = "stardust_tef_pvp_area"_hashCode;

// A zero subject and serial announce support after scene ready. Other messages
// replace the complete inspected list, including when the last effect disappears.
class Snapshot : public BaseMessage {
	int countOffset;
	uint32 count = 0;

public:
	Snapshot(uint64 subject, uint32 serial) {
		insertShort(4);
		insertInt("StardustTargetEffects"_hashCode);
		insertLong(subject);
		insertInt(serial);
		countOffset = getOffset();
		insertInt(0);
	}

	void add(uint32 crc, float remaining, byte kind) {
		if (!crc || !(remaining > 0) || count >= 256)
			return;

		insertInt(crc);
		insertFloat(remaining);
		insertByte(kind); // 0 beneficial, 1 harmful, 2 + replicated state bit
		insertInt(countOffset, ++count);
	}
};
}

#endif
