import Foundation

protocol MenuServicing {
    func obtenerMenuActual(completion: @escaping (Result<MenuSemanal, Error>) -> Void)
}

enum MenuServiceError: LocalizedError {
    case sinMenu
    case sesionInvalida
    case sinConexion
    case servidor(String)

    var errorDescription: String? {
        switch self {
        case .sinMenu:
            return "No hay un menú publicado para esta semana."
        case .sesionInvalida:
            return "Tu sesión no está activa. Inicia sesión nuevamente."
        case .sinConexion:
            return "No se pudo conectar con el servidor."
        case .servidor(let mensaje):
            return mensaje
        }
    }
}

final class RemoteMenuService: MenuServicing {
    static let shared = RemoteMenuService()
    private init() {}

    func obtenerMenuActual(completion: @escaping (Result<MenuSemanal, Error>) -> Void) {
        guard let autorizacion = AuthService.shared.headerAutorizacion else {
            completion(.failure(MenuServiceError.sesionInvalida))
            return
        }

        var request = URLRequest(url: AppConfig.apiBaseURL.appendingPathComponent("menus/actual"))
        request.httpMethod = "GET"
        request.setValue(autorizacion, forHTTPHeaderField: "Authorization")
        request.timeoutInterval = 30

        URLSession.shared.dataTask(with: request) { datos, respuesta, error in
            DispatchQueue.main.async {
                if let error = error as NSError? {
                    if error.domain == NSURLErrorDomain && error.code == NSURLErrorTimedOut {
                        completion(.failure(MenuServiceError.servidor("La conexión tardó demasiado. Intenta nuevamente.")))
                    } else {
                        completion(.failure(MenuServiceError.sinConexion))
                    }
                    return
                }

                guard let http = respuesta as? HTTPURLResponse, let datos = datos else {
                    completion(.failure(MenuServiceError.servidor("No se recibió una respuesta válida del servidor.")))
                    return
                }

                switch http.statusCode {
                case 200:
                    guard let menu = try? JSONDecoder().decode(MenuSemanal.self, from: datos) else {
                        completion(.failure(MenuServiceError.servidor("No se pudo interpretar el menú recibido.")))
                        return
                    }
                    let dias = (menu.dias ?? []).sorted { (.fecha ?? "") < (.fecha ?? "") }
                    let menuOrdenado = MenuSemanal(idMenu: menu.idMenu,
                                                   fechaInicio: menu.fechaInicio,
                                                   fechaFin: menu.fechaFin,
                                                   estado: menu.estado,
                                                   publicadoEn: menu.publicadoEn,
                                                   dias: dias)
                    if dias.isEmpty {
                        completion(.failure(MenuServiceError.sinMenu))
                    } else {
                        completion(.success(menuOrdenado))
                    }
                case 204, 404:
                    completion(.failure(MenuServiceError.sinMenu))
                case 401, 403:
                    completion(.failure(MenuServiceError.sesionInvalida))
                default:
                    completion(.failure(MenuServiceError.servidor(Self.leerMensaje(datos) ?? "No se pudo cargar el menú (código \(http.statusCode)).")))
                }
            }
        }.resume()
    }

    private static func leerMensaje(_ datos: Data?) -> String? {
        guard let datos = datos, !datos.isEmpty else { return nil }
        if let json = try? JSONSerialization.jsonObject(with: datos) as? [String: Any] {
            if let mensaje = json["mensaje"] as? String, !mensaje.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return mensaje
            }
            if let message = json["message"] as? String, !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return message
            }
        }
        if let texto = String(data: datos, encoding: .utf8) {
            let limpio = texto.trimmingCharacters(in: .whitespacesAndNewlines)
            if !limpio.isEmpty, limpio.count <= 200, !limpio.hasPrefix("<") {
                return limpio
            }
        }
        return nil
    }
}

final class MockMenuService: MenuServicing {
    func obtenerMenuActual(completion: @escaping (Result<MenuSemanal, Error>) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            completion(.success(Self.menuEjemplo))
        }
    }

    private static let menuEjemplo: MenuSemanal = {
        let p1 = Plato(
            idPlato: 1,
            nombre: "Pollo al horno con quinua",
            descripcion: "Pechuga al horno con quinua y verduras",
            precio: 14.00,
            imagenUrl: nil,
            activo: true,
            categoria: CategoriaPlato(idCategoria: 1, nombre: "Platos de fondo")
        )
        let p2 = Plato(
            idPlato: 2,
            nombre: "Lomo saltado light",
            descripcion: "Lomo fino con verduras salteadas y arroz integral",
            precio: 16.00,
            imagenUrl: nil,
            activo: true,
            categoria: CategoriaPlato(idCategoria: 1, nombre: "Platos de fondo")
        )
        let p3 = Plato(
            idPlato: 3,
            nombre: "Bowl de pollo teriyaki",
            descripcion: "Pollo teriyaki con arroz y brócoli",
            precio: 16.00,
            imagenUrl: nil,
            activo: true,
            categoria: CategoriaPlato(idCategoria: 2, nombre: "Bowls")
        )
        let p4 = Plato(
            idPlato: 4,
            nombre: "Ensalada César con pollo",
            descripcion: "Lechuga, pollo grillado y aderezo ligero",
            precio: 13.00,
            imagenUrl: nil,
            activo: true,
            categoria: CategoriaPlato(idCategoria: 3, nombre: "Ensaladas")
        )
        let p5 = Plato(
            idPlato: 5,
            nombre: "Crema de zapallo",
            descripcion: "Crema de zapallo con tostadas integrales",
            precio: 9.00,
            imagenUrl: nil,
            activo: true,
            categoria: CategoriaPlato(idCategoria: 4, nombre: "Sopas y cremas")
        )
        let p6 = Plato(
            idPlato: 6,
            nombre: "Pescado a la plancha con camote",
            descripcion: "Filete de pescado con camote y ensalada",
            precio: 17.00,
            imagenUrl: nil,
            activo: true,
            categoria: CategoriaPlato(idCategoria: 1, nombre: "Platos de fondo")
        )
        let p7 = Plato(
            idPlato: 7,
            nombre: "Arroz con pollo saludable",
            descripcion: "Arroz verde con pollo y zarza criolla",
            precio: 14.50,
            imagenUrl: nil,
            activo: true,
            categoria: CategoriaPlato(idCategoria: 1, nombre: "Platos de fondo")
        )
        let p8 = Plato(
            idPlato: 8,
            nombre: "Bowl de quinua y palta",
            descripcion: "Quinua, palta, tomate y huevo",
            precio: 15.00,
            imagenUrl: nil,
            activo: true,
            categoria: CategoriaPlato(idCategoria: 2, nombre: "Bowls")
        )
        let p9 = Plato(
            idPlato: 9,
            nombre: "Sopa de verduras",
            descripcion: "Caldo con verduras de estación",
            precio: 8.50,
            imagenUrl: nil,
            activo: true,
            categoria: CategoriaPlato(idCategoria: 4, nombre: "Sopas y cremas")
        )
        let p10 = Plato(
            idPlato: 10,
            nombre: "Aguadito de pollo",
            descripcion: "Aguadito tradicional con menos grasa",
            precio: 12.00,
            imagenUrl: nil,
            activo: true,
            categoria: CategoriaPlato(idCategoria: 4, nombre: "Sopas y cremas")
        )

        return MenuSemanal(
            idMenu: 1,
            fechaInicio: "2026-12-07",
            fechaFin: "2026-12-11",
            estado: "PUBLICADO",
            publicadoEn: "2026-12-01T10:00:00",
            dias: [
                MenuDia(idMenuDia: 1, fecha: "2026-12-07", diaSemana: "LUNES", opcion1: p1, opcion2: p2),
                MenuDia(idMenuDia: 2, fecha: "2026-12-08", diaSemana: "MARTES", opcion1: p3, opcion2: p4),
                MenuDia(idMenuDia: 3, fecha: "2026-12-09", diaSemana: "MIERCOLES", opcion1: p5, opcion2: p6),
                MenuDia(idMenuDia: 4, fecha: "2026-12-10", diaSemana: "JUEVES", opcion1: p7, opcion2: p8),
                MenuDia(idMenuDia: 5, fecha: "2026-12-11", diaSemana: "VIERNES", opcion1: p9, opcion2: p10)
            ]
        )
    }()
}
