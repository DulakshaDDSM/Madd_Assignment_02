import Foundation
import CoreData

@objc(StudySpot)
public class StudySpot: NSManagedObject, Identifiable {
    @NSManaged public var id: UUID?
    @NSManaged public var name: String
    @NSManaged public var latitude: Double
    @NSManaged public var longitude: Double
    @NSManaged public var isWifiAvailable: Bool
    @NSManaged public var noiseLevel: String
    @NSManaged public var timestamp: Date
    
    public var wrappedName: String {
        name
    }
    
    public var wrappedNoiseLevel: String {
        noiseLevel
    }
}

extension StudySpot {
    static func createSpot(in context: NSManagedObjectContext, name: String, latitude: Double, longitude: Double, isWifiAvailable: Bool, noiseLevel: String) -> StudySpot {
        let spot = StudySpot(context: context)
        spot.id = UUID()
        spot.name = name
        spot.latitude = latitude
        spot.longitude = longitude
        spot.isWifiAvailable = isWifiAvailable
        spot.noiseLevel = noiseLevel
        spot.timestamp = Date()
        return spot
    }
    
    static var example: StudySpot {
        let context = PersistenceController.preview.container.viewContext
        return StudySpot.createSpot(
            in: context,
            name: "Central Library",
            latitude: 40.7128,
            longitude: -74.0060,
            isWifiAvailable: true,
            noiseLevel: "Quiet"
        )
    }
}
