import Foundation

struct ClienteDTO: Codable {
    let idCliente: Int
}

struct PlatoDTO: Codable {
    let idPlato: Int?
    let nombre: String?
}

struct DetallePedidoDTO: Codable {
    let idDetalle: Int?
    let diaSemana: String?
    let plato: PlatoDTO?
    let cantidad: Int?
    let precioUnitario: Double?
    let subtotal: Double?
}

struct PedidoDTO: Codable {
    let idPedido: Int
    let fechaCreacion: String?
    let estado: String
    let total: Double?
    let direccionEntrega: String?
    let detalles: [DetallePedidoDTO]?
}
