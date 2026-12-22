/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.
*/

#include "server/zone/managers/resource/InterplanetarySurvey.h"
#include "server/zone/managers/resource/InterplanetarySurveyTask.h"

void InterplanetarySurveyImplementation::notifyLoadFromDatabase() {
	if (executed)
		return;

	Time expireTime;
	uint64 currentTime = expireTime.getMiliTime();
	const unsigned remaining = StardustResourceBoard::remainingDelay(curTime, timeStamp, static_cast<uint32>(currentTime));

	Reference<InterplanetarySurveyTask*> task = new InterplanetarySurveyTask(_this.getReferenceUnsafeStaticCast());

	task->schedule(remaining);
}
