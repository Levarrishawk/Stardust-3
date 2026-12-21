/*
 * TestCore.h
 *
 *  Created on: 03/09/2013
 *      Author: victor
 */

#ifndef TESTCORE_H_
#define TESTCORE_H_

#include "engine/engine.h"

#include "server/db/MySqlDatabase.h"
#include "server/zone/managers/object/ObjectManager.h"

class TestCore : public Core, public Logger {
	WeakReference<ObjectManager*> objectManager;

public:
	TestCore() : Core(0), Logger("TestCore") {

	}

	~TestCore() {
		finalizeContext();
	}

	void trackObjectManager(ObjectManager* manager) {
		objectManager = manager;
	}

	void shutdownObjectManager() {
		// A filtered test run may never initialize the database or load TRE configuration.
		auto manager = objectManager.get();
		if (manager != nullptr)
			manager->shutdown();
	}

	void initialize() override {
		 server::db::mysql::MySqlDatabase::initializeLibrary();
	}

	void run() override {

	}

	void finalizeContext() override {
		server::db::mysql::MySqlDatabase::finalizeLibrary();
	}
};


#endif /* TESTCORE_H_ */
