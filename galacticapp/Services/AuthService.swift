import Foundation

enum AuthError: LocalizedError {
    case credencialesInvalidas
    case soloClientes
    case sinConexion
    case servidor(String)
    
    var errorDescription: String? {
        switch self {
        case .credencialesInvalidas: return "Usuario o clave incorrectos"
        case .soloClientes: return "Esta app es solo para clientes"
        case .sinConexion: return "No se pudo conectar con el servidor"
        case .servidor(let mensaje): return mensaje
        }
    }
}

final class AuthService {
    static let shared = AuthService()
    private init() {}
    
    private let claveLogin = "login"
    private let claveClave = "clave"
    
    
    var haySesion: Bool {
        KeychainHelper.shared.leer(claveLogin) != nil && KeychainHelper.shared.leer(claveClave) != nil
    }
    
    var headerAutorizacion: String? {
        guard let login = KeychainHelper.shared.leer(claveLogin),
              let clave = KeychainHelper.shared.leer(claveClave),
              let datos = "\(login):\(clave)".data(using: .utf8) else { return nil }
        return "Basic " + datos.base64EncodedString()
    }
    
    func cerrarSesion() {
        KeychainHelper.shared.borrar(claveLogin)
        KeychainHelper.shared.borrar(claveClave)
        FirebaseAuthService.shared.cerrarSesion()
    }
    
    func login(login: String, clave: String, completion: @escaping (Result<Usuario, AuthError>) -> Void) {
        var request = URLRequest(url: AppConfig.apiBaseURL.appendingPathComponent("auth/login"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: ["login": login, "clave": clave])
        
        URLSession.shared.dataTask(with: request) { datos, respuesta, error in
            DispatchQueue.main.async {
                guard error == nil, let http = respuesta as? HTTPURLResponse, let datos = datos else {
                    completion(.failure(.sinConexion))
                    return
                }
                if http.statusCode == 401 {
                    completion(.failure(.credencialesInvalidas))
                    return
                }
                guard http.statusCode == 200,
                      let usuario = try? JSONDecoder().decode(Usuario.self, from: datos) else {
                    completion(.failure(.servidor("Error del servidor (\(http.statusCode))")))
                    return
                }
                guard usuario.tipo?.descripcion?.lowercased() == "cliente" else {
                    completion(.failure(.soloClientes))
                    return
                }
                KeychainHelper.shared.guardar(login, clave: self.claveLogin)
                KeychainHelper.shared.guardar(clave, clave: self.claveClave)
                completion(.success(usuario))
            }
        }.resume()
    }
}
