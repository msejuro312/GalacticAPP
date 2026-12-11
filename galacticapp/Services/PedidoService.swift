import Foundation

final class PedidoService {
    static let shared = PedidoService()
    private init() {}

    func crearPedido(_ request: CrearPedidoRequest, completion: @escaping (Result<PedidoCreadoRespuesta, AuthError>) -> Void) {
        guard let autorizacion = AuthService.shared.headerAutorizacion else {
            completion(.failure(.credencialesInvalidas))
            return
        }

        var urlRequest = URLRequest(url: AppConfig.apiBaseURL.appendingPathComponent("pedidos"))
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue(autorizacion, forHTTPHeaderField: "Authorization")
        urlRequest.timeoutInterval = 30

        do {
            urlRequest.httpBody = try JSONEncoder().encode(request)
        } catch {
            completion(.failure(.servidor("No se pudo preparar la solicitud del pedido.")))
            return
        }

        URLSession.shared.dataTask(with: urlRequest) { datos, respuesta, error in
            DispatchQueue.main.async {
                if let error = error as NSError? {
                    if error.domain == NSURLErrorDomain && error.code == NSURLErrorTimedOut {
                        completion(.failure(.servidor("La conexión tardó demasiado. Verifica tu conexión e intenta nuevamente. Si el problema continúa, revisa tu historial antes de volver a enviar el pedido.")))
                    } else {
                        completion(.failure(.sinConexion))
                    }
                    return
                }

                guard let http = respuesta as? HTTPURLResponse else {
                    completion(.failure(.servidor("No se recibió una respuesta válida del servidor.")))
                    return
                }

                let mensajeServidor = self.leerMensaje(datos)

                switch http.statusCode {
                case 200, 201:
                    if let datos = datos, !datos.isEmpty {
                        if let respuestaPedido = try? JSONDecoder().decode(PedidoCreadoRespuesta.self, from: datos) {
                            completion(.success(respuestaPedido))
                            return
                        }
                        if let pedido = try? JSONDecoder().decode(PedidoDTO.self, from: datos) {
                            let respuesta = PedidoCreadoRespuesta(idPedido: pedido.idPedido,
                                                                  estado: pedido.estado,
                                                                  total: pedido.total,
                                                                  mensaje: mensajeServidor)
                            completion(.success(respuesta))
                            return
                        }
                    }
                    completion(.success(PedidoCreadoRespuesta(idPedido: nil,
                                                              estado: "REGISTRADO",
                                                              total: nil,
                                                              mensaje: mensajeServidor ?? "Pedido registrado correctamente.")))
                case 400:
                    completion(.failure(.servidor(mensajeServidor ?? "Los datos del pedido no son válidos. Revisa la información ingresada.")))
                case 401:
                    completion(.failure(.credencialesInvalidas))
                case 403:
                    completion(.failure(.servidor(mensajeServidor ?? "No tienes permisos para realizar este pedido.")))
                case 404:
                    completion(.failure(.servidor(mensajeServidor ?? "No se encontró el recurso solicitado para registrar el pedido.")))
                case 409:
                    completion(.failure(.servidor(mensajeServidor ?? "No se pudo registrar el pedido porque ya existe un pedido vigente o la información cambió.")))
                case 500:
                    completion(.failure(.servidor(mensajeServidor ?? "Ocurrió un error en el servidor. Intenta nuevamente en unos momentos.")))
                default:
                    completion(.failure(.servidor(mensajeServidor ?? "No se pudo registrar el pedido (código \(http.statusCode)).")))
                }
            }
        }.resume()
    }

    func listarZonasActivas(completion: @escaping (Result<[Zona], AuthError>) -> Void) {
        var request = URLRequest(url: AppConfig.apiBaseURL.appendingPathComponent("zonas"))
        request.httpMethod = "GET"
        request.timeoutInterval = 30

        URLSession.shared.dataTask(with: request) { datos, respuesta, error in
            DispatchQueue.main.async {
                guard error == nil, let http = respuesta as? HTTPURLResponse, let datos = datos else {
                    completion(.failure(.sinConexion))
                    return
                }
                guard http.statusCode == 200 else {
                    completion(.failure(.servidor(self.leerMensaje(datos) ?? "No se pudieron cargar las zonas (código \(http.statusCode)).")))
                    return
                }
                guard let zonas = try? JSONDecoder().decode([Zona].self, from: datos) else {
                    completion(.failure(.servidor("No se pudo interpretar la lista de zonas.")))
                    return
                }
                completion(.success(zonas))
            }
        }.resume()
    }

    func sincronizarHistorial(completion: @escaping (Result<Int, AuthError>) -> Void) {
        obtener("clientes/me", tipo: ClienteDTO.self) { resultado in
            switch resultado {
            case .failure(let error):
                completion(.failure(error))
            case .success(let cliente):
                self.obtener("pedidos/cliente/\(cliente.idCliente)", tipo: [PedidoDTO].self) { resultado in
                    switch resultado {
                    case .failure(let error):
                        completion(.failure(error))
                    case .success(let pedidos):
                        self.guardarLocal(pedidos)
                        completion(.success(pedidos.count))
                    }
                }
            }
        }
    }

    private func guardarLocal(_ pedidos: [PedidoDTO]) {
        PedidoLocalRepository.shared.eliminarTodos()

        for pedido in pedidos {
            let items = (pedido.detalles ?? []).map { detalle in
                ItemPedido(
                    dia: detalle.diaSemana,
                    cantidad: detalle.cantidad ?? 1,
                    nombre: detalle.plato?.nombre ?? "Plato",
                    subtotal: detalle.subtotal ?? 0
                )
            }
            let datos = try? JSONEncoder().encode(items)
            let json = datos.flatMap { String(data: $0, encoding: .utf8) } ?? "[]"

            PedidoLocalRepository.shared.guardarDesdeServidor(id: pedido.idPedido,
                                                              fecha: textoAFecha(pedido.fechaCreacion),
                                                              total: pedido.total ?? 0,
                                                              estado: pedido.estado,
                                                              detalleJSON: json)
        }
    }

    private func textoAFecha(_ texto: String?) -> Date {
        guard let texto, texto.count >= 19 else { return Date() }
        let formato = DateFormatter()
        formato.locale = Locale(identifier: "en_US_POSIX")
        formato.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        return formato.date(from: String(texto.prefix(19))) ?? Date()
    }

    private func obtener<T: Decodable>(_ ruta: String, tipo: T.Type, completion: @escaping (Result<T, AuthError>) -> Void) {
        guard let autorizacion = AuthService.shared.headerAutorizacion else {
            completion(.failure(.credencialesInvalidas))
            return
        }

        var request = URLRequest(url: AppConfig.apiBaseURL.appendingPathComponent(ruta))
        request.httpMethod = "GET"
        request.setValue(autorizacion, forHTTPHeaderField: "Authorization")

        URLSession.shared.dataTask(with: request) { datos, respuesta, error in
            DispatchQueue.main.async {
                guard error == nil, let http = respuesta as? HTTPURLResponse, let datos = datos else {
                    completion(.failure(.sinConexion))
                    return
                }
                if http.statusCode == 401 || http.statusCode == 403 {
                    completion(.failure(.credencialesInvalidas))
                    return
                }
                guard http.statusCode == 200,
                      let resultado = try? JSONDecoder().decode(T.self, from: datos) else {
                    completion(.failure(.servidor(self.leerMensaje(datos) ?? "Error del servidor (\(http.statusCode))")))
                    return
                }
                completion(.success(resultado))
            }
        }.resume()
    }

    private func leerMensaje(_ datos: Data?) -> String? {
        guard let datos = datos, !datos.isEmpty else { return nil }
        if let json = try? JSONSerialization.jsonObject(with: datos) as? [String: Any] {
            if let mensaje = json["mensaje"] as? String, !mensaje.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return mensaje
            }
            if let message = json["message"] as? String, !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return message
            }
            if let error = json["error"] as? String, !error.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return error
            }
            if let detail = json["detail"] as? String, !detail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return detail
            }
            let valores = json.values
                .compactMap { $0 as? String }
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
            if let primero = valores.first {
                return primero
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
