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

struct CrearPedidoRequest: Codable {
    let menuSemanal: MenuSemanalRef
    let direccionEntrega: String
    let zona: ZonaRef
    let horarioEntrega: String
    let metodoPago: String
    let observaciones: String?
    let detalles: [DetallePedidoRequest]
}

struct MenuSemanalRef: Codable {
    let idMenu: Int
}

struct ZonaRef: Codable {
    let idZona: Int
}

struct DetallePedidoRequest: Codable {
    let fechaConsumo: String
    let plato: PlatoRef
    let cantidad: Int
}

struct PlatoRef: Codable {
    let idPlato: Int
}

enum MetodoPago: String, CaseIterable {
    case efectivo = "EFECTIVO"
    case yape = "YAPE"
    case plin = "PLIN"

    var titulo: String {
        switch self {
        case .efectivo: return "Efectivo"
        case .yape: return "Yape"
        case .plin: return "Plin"
        }
    }
}

struct PedidoCreadoRespuesta: Codable {
    let idPedido: Int?
    let estado: String?
    let total: Double?
    let mensaje: String?
}

struct SeleccionDiaPedido {
    let menuDia: MenuDia
    let plato: Plato

    var fechaConsumo: String {
        String((menuDia.fecha ?? "").prefix(10))
    }

    var diaSemana: String {
        menuDia.diaSemana ?? "Día"
    }
}

struct SeleccionPedido {
    let menu: MenuSemanal
    private(set) var itemsPorDia: [String: SeleccionDiaPedido] = [:]

    init(menu: MenuSemanal) {
        self.menu = menu
    }

    var diasOrdenados: [MenuDia] {
        (menu.dias ?? []).sorted { ($0.fecha ?? "") < ($1.fecha ?? "") }
    }

    var seleccionesOrdenadas: [SeleccionDiaPedido] {
        diasOrdenados.compactMap { dia in
            guard let clave = Self.clave(for: dia) else { return nil }
            return itemsPorDia[clave]
        }
    }

    var estaCompleta: Bool {
        let dias = diasOrdenados
        guard dias.count == 5 else { return false }
        return dias.allSatisfy { dia in
            guard let clave = Self.clave(for: dia) else { return false }
            return itemsPorDia[clave] != nil
        }
    }

    var cantidadSeleccionada: Int {
        itemsPorDia.count
    }

    func seleccion(for dia: MenuDia) -> SeleccionDiaPedido? {
        guard let clave = Self.clave(for: dia) else { return nil }
        return itemsPorDia[clave]
    }

    mutating func seleccionar(plato: Plato, para dia: MenuDia) {
        guard let clave = Self.clave(for: dia) else { return }
        itemsPorDia[clave] = SeleccionDiaPedido(menuDia: dia, plato: plato)
    }

    func platoPerteneceADia(_ plato: Plato, dia: MenuDia) -> Bool {
        let ids = [dia.opcion1?.idPlato, dia.opcion2?.idPlato].compactMap { $0 }
        return ids.contains(plato.idPlato)
    }

    func validarParaPedido() -> String? {
        guard let idMenu = menu.idMenu, idMenu > 0 else {
            return "No se encontró el identificador del menú semanal."
        }
        let dias = diasOrdenados
        guard dias.count == 5 else {
            return "El menú semanal debe tener 5 días disponibles."
        }
        var fechasVistas = Set<String>()
        for dia in dias {
            guard let clave = Self.clave(for: dia) else {
                return "No se pudo identificar uno de los días del menú."
            }
            guard let item = itemsPorDia[clave] else {
                return "Debes seleccionar un plato para cada día antes de continuar."
            }
            let fecha = item.fechaConsumo
            guard fecha.count == 10 else {
                return "La fecha de consumo del día \(item.diaSemana) no es válida."
            }
            guard !fechasVistas.contains(fecha) else {
                return "Hay fechas duplicadas en la selección del pedido."
            }
            fechasVistas.insert(fecha)
            guard platoPerteneceADia(item.plato, dia: dia) else {
                return "El plato seleccionado no corresponde a las opciones del día \(item.diaSemana)."
            }
            guard item.plato.idPlato > 0 else {
                return "El plato seleccionado no tiene un identificador válido."
            }
            if item.plato.activo == false {
                return "Uno de los platos seleccionados no está disponible."
            }
        }
        return nil
    }

    func construirDetalles() -> [DetallePedidoRequest]? {
        if validarParaPedido() != nil { return nil }
        return seleccionesOrdenadas.map { item in
            DetallePedidoRequest(
                fechaConsumo: item.fechaConsumo,
                plato: PlatoRef(idPlato: item.plato.idPlato),
                cantidad: 1
            )
        }
    }

    static func clave(for dia: MenuDia) -> String? {
        if let id = dia.idMenuDia {
            return "id-\(id)"
        }
        let fecha = String((dia.fecha ?? "").prefix(10))
        if !fecha.isEmpty { return "fecha-\(fecha)" }
        let nombre = dia.diaSemana ?? ""
        return nombre.isEmpty ? nil : "dia-\(nombre)"
    }
}
