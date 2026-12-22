#ifndef STARDUST_RESOURCE_BOARD_H_
#define STARDUST_RESOURCE_BOARD_H_

#include "engine/service/proto/BaseMessage.h"
#include "StardustResourceBoardData.h"

namespace StardustResourceBoard {
class Reply : public BaseMessage {
public:
	Reply(uint64 viewer, uint32 serial, const std::string& payload) {
		insertShort(4);
		insertInt("StardustResourceBoard"_hashCode);
		insertLong(viewer);
		insertInt(serial);
		insertAscii(payload.c_str());
	}
};
}

#endif
