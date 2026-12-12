import Foundation

struct PerfilRemoto: Codable {
    struct UsuarioRemoto: Codable {
        let nombres: String?
        let apellidos: String?
        let email: String?
    }
    let usuario: UsuarioRemoto?
    let telefono: String?
    let direccion: String?
    let referencia: String?
    let zona: Zona?
}

final class PerfilService {
    static let shared = PerfilService()
    private init() {}
    
    func obtener(completion: @escaping (Result<PerfilRemoto, AuthError>) -> Void) {
        guard let request = armarRequest(metodo: "GET", cuerpo: nil) else {
            completion(.failure(.credencialesInvalidas))
            return
        }
        ejecutar(request, completion: completion)
    }
    
    func actualizar(nombres: String, apellidos: String, correo: String, telefono: String, direccion: String, referencia: String, idZona: Int, completion: @escaping (Result<PerfilRemoto, AuthError>) -> Void) {
        let cuerpo: [String: Any] = [
            "usuario": [
                "nombres": nombres,
                "apellidos": apellidos,
                "email": correo
            ],
            "telefono": telefono,
            "direccion": direccion,
            "referencia": referencia,
            "zona": ["idZona": idZona]
        ]
        guard let request = armarRequest(metodo: "PUT", cuerpo: cuerpo) else {
            completion(.failure(.credencialesInvalidas))
            return
        }
        ejecutar(request, completion: completion)
    }
    
    private func armarRequest(metodo: String, cuerpo: [String: Any]?) -> URLRequest? {
        guard let autorizacion = AuthService.shared.headerAutorizacion else { return nil }
        var request = URLRequest(url: AppConfig.apiBaseURL.appendingPathComponent("clientes/me"))
        request.httpMethod = metodo
        request.setValue(autorizacion, forHTTPHeaderField: "Authorization")
        if let cuerpo = cuerpo {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try? JSONSerialization.data(withJSONObject: cuerpo)
        }
        return request
    }
    
    private func ejecutar(_ request: URLRequest, completion: @escaping (Result<PerfilRemoto, AuthError>) -> Void) {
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
                      let perfil = try? JSONDecoder().decode(PerfilRemoto.self, from: datos) else {
                    completion(.failure(.servidor("Error del servidor (\(http.statusCode))")))
                    return
                }
                completion(.success(perfil))
            }
        }.resume()
    }
    
    func guardarLocal(_ p: PerfilRemoto) {
        PerfilLocalRepository().guardarPerfil(
            nombres: p.usuario?.nombres ?? "",
            apellidos: p.usuario?.apellidos ?? "",
            correo: p.usuario?.email ?? "",
            telefono: p.telefono ?? "",
            direccion: p.direccion ?? "",
            referencia: p.referencia ?? "",
            zona: p.zona?.nombre ?? "")
    }
}
