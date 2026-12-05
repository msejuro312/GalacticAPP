import Foundation
import CoreData

class MenuCacheRepository {
    
    static let shared = MenuCacheRepository()
    
    private init() {}
    
    private var context: NSManagedObjectContext {
        return CoreDataStack.shared.context
    }
    
    func guardar(semana: String, json: String) {
        if let existente = obtener(semana: semana) {
            existente.json = json
            existente.fechaCache = Date()
        } else {
            let nuevo = MenuCacheEntity(context: context)
            nuevo.id = Int64(Date().timeIntervalSince1970 * 1000)
            nuevo.semana = semana
            nuevo.json = json
            nuevo.fechaCache = Date()
        }
        CoreDataStack.shared.guardar()
    }
    
    func obtener(semana: String) -> MenuCacheEntity? {
        let peticion: NSFetchRequest<MenuCacheEntity> = MenuCacheEntity.fetchRequest()
        peticion.predicate = NSPredicate(format: "semana == %@", semana)
        peticion.fetchLimit = 1
        do {
            return try context.fetch(peticion).first
        } catch {
            print("Error al obtener menú en caché: \(error)")
            return nil
        }
    }
    
    func obtenerUltimo() -> MenuCacheEntity? {
        let peticion: NSFetchRequest<MenuCacheEntity> = MenuCacheEntity.fetchRequest()
        peticion.sortDescriptors = [NSSortDescriptor(key: "fechaCache", ascending: false)]
        peticion.fetchLimit = 1
        do {
            return try context.fetch(peticion).first
        } catch {
            print("Error al obtener último menú: \(error)")
            return nil
        }
    }
    
    func limpiar() {
        let peticion: NSFetchRequest<MenuCacheEntity> = MenuCacheEntity.fetchRequest()
        do {
            let todos = try context.fetch(peticion)
            for menu in todos {
                context.delete(menu)
            }
            CoreDataStack.shared.guardar()
        } catch {
            print("Error al limpiar caché: \(error)")
        }
    }
}
