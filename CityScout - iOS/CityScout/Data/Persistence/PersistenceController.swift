import Foundation
import CoreData

struct PersistenceController {
    static let shared = PersistenceController()
    
    let container: NSPersistentContainer
    
    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        
        // Add sample data for preview
        for i in 0..<5 {
            let spot = StudySpot(context: viewContext)
            spot.id = UUID()
            spot.name = "Study Spot \(i+1)"
            spot.latitude = 37.7749 + Double(i) * 0.01
            spot.longitude = -122.4194 + Double(i) * 0.01
            spot.isWifiAvailable = i % 2 == 0
            spot.noiseLevel = ["Quiet", "Moderate", "Loud"][i % 3]
            spot.timestamp = Date()
        }
        
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()
    
    init(inMemory: Bool = false) {
        let model: NSManagedObjectModel
        if let momdURL = Bundle.main.url(forResource: "CityScout", withExtension: "momd"),
           let loadedModel = NSManagedObjectModel(contentsOf: momdURL) {
            model = loadedModel
        } else if let merged = NSManagedObjectModel.mergedModel(from: [Bundle.main]) {
            model = merged
        } else {
            fatalError("Core Data model not found in bundle.")
        }
        container = NSPersistentContainer(name: "CityScout", managedObjectModel: model)
        
        if inMemory {
            // Ensure there is at least one store description, and make it in-memory (/dev/null).
            if container.persistentStoreDescriptions.isEmpty {
                let description = NSPersistentStoreDescription()
                description.type = NSSQLiteStoreType
                description.url = URL(fileURLWithPath: "/dev/null")
                container.persistentStoreDescriptions = [description]
            } else {
                container.persistentStoreDescriptions[0].url = URL(fileURLWithPath: "/dev/null")
            }
        }
        
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
    
    func save() {
        let context = container.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Error saving context: ", error)
            }
        }
    }
}
