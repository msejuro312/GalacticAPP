import Foundation
import CoreData

class PedidoLocalRepository {
    
    static let shared = PedidoLocalRepository()
    
    private init() {}
    
    private var context: NSManagedObjectContext {
        return CoreDataStack.shared.context
    }
    
    func guardar(total: Double, estado: String, detalleJSON: String) {
        let nuevo = PedidoLocalEntity(context: context)
        nuevo.id = Int64(Date().timeIntervalSince1970 * 1000)
        nuevo.fecha = Date()
        nuevo.total = total
        nuevo.estado = estado
        nuevo.detalleJSON = detalleJSON
        CoreDataStack.shared.guardar()
    }
    
    func listar() -> [PedidoLocalEntity] {
        let peticion: NSFetchRequest<PedidoLocalEntity> = PedidoLocalEntity.fetchRequest()
        peticion.sortDescriptors = [NSSortDescriptor(key: "fecha", ascending: false)]
        do {
            return try context.fetch(peticion)
        } catch {
            print("Error al listar pedidos: \(error)")
            return []
        }
    }
    
    func listarPorEstado(_ estado: String) -> [PedidoLocalEntity] {
        let peticion: NSFetchRequest<PedidoLocalEntity> = PedidoLocalEntity.fetchRequest()
        peticion.predicate = NSPredicate(format: "estado == %@", estado)
        peticion.sortDescriptors = [NSSortDescriptor(key: "fecha", ascending: false)]
        do {
            return try context.fetch(peticion)
        } catch {
            print("Error al filtrar pedidos: \(error)")
            return []
        }
    }
    
    func actualizarEstado(_ pedido: PedidoLocalEntity, estado: String) {
        pedido.estado = estado
        CoreDataStack.shared.guardar()
    }
    
    func eliminar(_ pedido: PedidoLocalEntity) {
        context.delete(pedido)
        CoreDataStack.shared.guardar()
    }
    
    func guardarDesdeServidor(id: Int, fecha: Date, total: Double, estado: String, detalleJSON: String) {
        let nuevo = PedidoLocalEntity(context: context)
        nuevo.id = Int64(id)
        nuevo.fecha = fecha
        nuevo.total = total
        nuevo.total = total
        nuevo.estado = estado
        nuevo.detalleJSON = detalleJSON
        CoreDataStack.shared.guardar()
    }
    
    func eliminarTodos() {
        let peticion: NSFetchRequest<PedidoLocalEntity> = PedidoLocalEntity.fetchRequest()
        do {
            let todos = try context.fetch(peticion)
            for pedido in todos {
                context.delete(pedido)
            }
            CoreDataStack.shared.guardar()
        } catch {
            print("Error al limpiar pedidos: \(error)")
        }
    }
}
