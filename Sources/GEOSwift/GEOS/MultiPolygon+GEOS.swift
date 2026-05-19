import geos

extension MultiPolygon: GEOSObjectInitializable {
    init(geosObject: SC_GEOSObject) throws {
        guard case .some(.multiPolygon) = geosObject.type else {
            throw GEOSError.typeMismatch(actual: geosObject.type, expected: .multiPolygon)
        }
        self.init(polygons: try makeGeometries(geometry: geosObject))
    }
}

extension MultiPolygon: GEOSObjectConvertible {
    func geosObject(with context: SC_GEOSContext) throws -> SC_GEOSObject {
        try makeGEOSCollection(with: context, geometries: polygons, type: GEOS_MULTIPOLYGON)
    }
}
