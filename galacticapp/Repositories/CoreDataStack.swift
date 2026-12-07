import Foundation
import CoreData

class CoreDataStack {
    
    static let shared = CoreDataStack()
    
    private init() {}
    
    lazy var persistentContainer: NSPersistentContainer = {
        let contenedor = NSPersistentContainer(name: "galacticapp")
        contenedor.loadPersistentStores{ _, error in
            if let error = error as NSError? {
                fatalError("Error al cargar Core Data: \(error), \(error.userInfo)")
            }
        }
        return contenedor
    }()
    
    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    func guardar() {
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Error al guardar: \(error)")
            }
        }
    }
}
