import Foundation

struct Tipo: Codable {
    let idTipo: Int?
    let descripcion: String?
}

struct Usuario: Codable {
    let idUsuario: Int?
    let nombres: String?
    let apellidos: String?
    let login: String?
    let email: String?
    let activo: Bool?
    let tipo: Tipo?
    
    var nombreCompleto: String {
        [nombres, apellidos].compactMap { $0 }.joined(separator: " ")
    }
}
