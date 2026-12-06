import Foundation

final class PedidoService {
    static let shared = PedidoService()
    private init() {}
    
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
            let items = (pedido.detalles ?? []).map {
                ItemPedido(dia: $0.diaSemana,
                           cantidad: $0.cantidad ?? 1,
                           nombre: $0.plato?.nombre ?? "Plato",
                           subtotal: $0.subtotal ?? 0)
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
                    completion(.failure(.servidor("Error del servidor (\(http.statusCode)")))
                    return
                }
                completion(.success(resultado))
            }
        }.resume()
    }
}
