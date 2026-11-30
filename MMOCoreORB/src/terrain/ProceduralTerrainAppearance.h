/*
 * ProceduralTerrainTemplate.h
 *
 *  Created on: 31/01/2010
 *      Author: victor
 */

#ifndef PROCEDURALTERRAINAPPEARANCE_H_
#define PROCEDURALTERRAINAPPEARANCE_H_

#include "TemplateVariable.h"
#include "TerrainAppearance.h"
#include "engine/util/u3d/AABB.h"
#include "TerrainWaterSurface.h"
#include "StaticFlora.h"

class TerrainGenerator;
class Boundary;
class TerrainMaps;

class Layer;

class ProceduralTerrainAppearance : public TemplateVariable<'PTAT'>, public Logger, public TerrainAppearance {
	TerrainGenerator* terrainGenerator;

	Vector<Boundary*> waterBoundaries;
	Vector<TerrainWaterSurface> ribbonWater;
	bool ngeTerrainData = false;
	StaticFlora staticFlora;

	TerrainMaps* terrainMaps;

	//float defaultHeight;

	String terrainFile;
	float size;
	float chunkSize;
	uint32 tilesPerChunk;

	uint32 useGlobalWaterTable;
	float globalWaterTableHeight;
	float globalWaterTableShaderSize;
	String globalWaterTableShader;

	float timeCycle;
	bool legacyMap;

	uint32 floraCollidableMinDistance;
	float floraCollidableMaxDistance;
	float floraCollidableTileSize;
	float floraCollidableTileBorder;
	float floraCollidableSeed;

	uint32 floraNonCollidableMinDistance;
	float floraNonCollidableMaxDistance;
	float floraNonCollidableTileSize;
	float floraNonCollidableTileBorder;
	float floraNonCollidableSeed;

	uint32 radialNearMinDistance;
	float radialNearMaxDistance;
	float radialNearTileSize;
	float radialNearTileBorder;
	float radialNearSeed;

	float radialFarMinDistance;
	float radialFarMaxDistance;
	float radialFarTileSize;
	float radialFarTileBorder;
	float radialFarSeed;

	ReadWriteLock guard;

	HashTable<uint64, TerrainGenerator*> terrainModifications;

	Vector<TerrainGenerator*> customTerrain;
	bool hasPassabilityAffectors;

protected:
	static float calculateFeathering(float value, int featheringType);
	float processTerrain(const Layer* layer, float x, float y, float& baseValue, float affectorTransformValue, int affectorType, const float* filterBaseValue = nullptr) const;
	bool containsPassabilityAffector(const Layer* layer) const;
	bool containsPassabilityAffector(const TerrainGenerator* generator) const;
	Layer* getLayerRecursive(float x, float y, Layer* rootParent) const;
	Layer* getLayer(float x, float y) const;

	void translateBoundaries(Layer* layer, float x, float y);
	void setHeight(Layer* layer, float height);
	void collectRibbonWater(const Layer* layer);

public:
	ProceduralTerrainAppearance();
	~ProceduralTerrainAppearance();

	bool load(engine::util::IffStream* iffStream) override;

	void parseFromIffStream(engine::util::IffStream* iffStream) override;
	void parseFromIffStream(engine::util::IffStream* iffStream, uint32 version);

	void insertWaterBoundary(Boundary* boundary) {
		waterBoundaries.add(boundary);
	}

	void getWaterBoundariesInAABB(const AABB& bounds, Vector<const Boundary*>* boundariesOut) const;
	void getRibbonWaterInAABB(const AABB& bounds, Vector<TerrainWaterSurface>& surfaces) const;
	bool getWaterSurface(float x, float y, float& waterHeight, int& waterType) const;
	float getEnvironmentCycleSeconds() const { return timeCycle; }
	bool hasNgeTerrainData() const {
		return ngeTerrainData;
	}
	bool hasStaticFlora() const { return staticFlora.hasInstances(); }
	void getStaticFloraInAABB(const AABB& bounds, Vector<StaticFloraInstance>& instances) const;

	/**
	 * Returns the size of the terrain.
	 * @return float The size of the terrain.
	 */
	float getSize() const override {
		return size;
	}

	bool getWater(float x, float y, float& waterHeight) const override;
	float getHeight(float x, float y) const override;
	int getEnvironmentID(float x, float y) const;
	bool isPassable(float x, float y) const;
	bool hasPassabilityRules() const {
		return hasPassabilityAffectors;
	}

	float getGlobalWaterTableHeight() const {
		return globalWaterTableHeight;
	}

	bool isLegacyMap() const {
		return legacyMap;
	}

	bool getUseGlobalWaterTable() const {
		return useGlobalWaterTable;
	}

	const ReadWriteLock* getGuard() const {
		return &guard;
	}

	ReadWriteLock* getGuard() {
		return &guard;
	}

	float getDistanceBetweenPoles() const {
		return chunkSize / (tilesPerChunk * 2.0f);
	}

	TerrainGenerator* addTerrainModification(engine::util::IffStream* terrainGeneratorIffStream, float x, float y, uint64 objectid);
	TerrainGenerator* removeTerrainModification(uint64 objectid);

};

#endif /* PROCEDURALTERRAINAPPEARANCE_H_ */
