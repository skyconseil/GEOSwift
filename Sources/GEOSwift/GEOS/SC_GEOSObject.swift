import geos

public enum GEOSObjectType: Hashable, Sendable {
    case point
    case lineString
    case linearRing
    case polygon
    case multiPoint
    case multiLineString
    case multiPolygon
    case geometryCollection
}

protocol GEOSObjectInitializable {
    init(geosObject: SC_GEOSObject) throws
}

protocol GEOSObjectConvertible {
    func geosObject(with context: SC_GEOSContext) throws -> SC_GEOSObject
}

final class SC_GEOSObject {
    let context: SC_GEOSContext
    let pointer: OpaquePointer
    var parent: SC_GEOSObject? {
        didSet {
            // make sure we're not mixing objects from different contexts
            precondition(parent == nil || parent?.context === context)
        }
    }

    init(context: SC_GEOSContext, pointer: OpaquePointer) {
        self.context = context
        self.pointer = pointer
    }

    init(parent: SC_GEOSObject, pointer: OpaquePointer) {
        self.context = parent.context
        self.pointer = pointer
        self.parent = parent
    }

    deinit {
        if parent == nil {
            GEOSGeom_destroy_r(context.handle, pointer)
        }
    }

    var type: GEOSObjectType? {
        // returns negative upon error
        let value = GEOSGeomTypeId_r(context.handle, pointer)
        guard value >= 0 else {
            return nil
        }
        switch GEOSGeomTypes(UInt32(value)) {
        case GEOS_POINT:
            return .point
        case GEOS_LINESTRING:
            return .lineString
        case GEOS_LINEARRING:
            return .linearRing
        case GEOS_POLYGON:
            return .polygon
        case GEOS_MULTIPOINT:
            return .multiPoint
        case GEOS_MULTILINESTRING:
            return .multiLineString
        case GEOS_MULTIPOLYGON:
            return .multiPolygon
        case GEOS_GEOMETRYCOLLECTION:
            return .geometryCollection
        default:
            return nil
        }
    }
}
