import Foundation
import CoreData

class PerfilLocalRepository {
    
    private let stack = CoreDataStack.shared
    
    func obtenerPerfil() -> PerfilLocalEntity? {
        let request: NSFetchRequest<PerfilLocalEntity> = PerfilLocalEntity.fetchRequest()
        request.fetchLimit = 1
        return try? stack.context.fetch(request).first
    }
    
    func guardarPerfil(nombres: String,
                       apellidos: String,
                       correo: String,
                       telefono: String,
                       direccion: String,
                       referencia: String,
                       zona: String) {
        let perfil = obtenerPerfil() ?? PerfilLocalEntity(context: stack.context)
        perfil.nombres = nombres
        perfil.apellidos = apellidos
        perfil.correo = correo
        perfil.telefono = telefono
        perfil.direccion = direccion
        perfil.referencia = referencia
        perfil.zona = zona
        perfil.fechaActualizacion = Date()
        stack.guardar()
    }
    
    func eliminarPerfil() {
        guard let perfil = obtenerPerfil() else { return }
        stack.context.delete(perfil)
        stack.guardar()
    }
}
