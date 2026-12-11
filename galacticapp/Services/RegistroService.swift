import Foundation

final class RegistroService {
    static let shared = RegistroService()
    private init() {}
    
    // GET /api/zonas
    func listarZonas(completion: @escaping (Result<[Zona], AuthError>) -> Void) {
        let request = URLRequest(url: AppConfig.apiBaseURL.appendingPathComponent("zonas"))
        
        URLSession.shared.dataTask(with: request) { datos, respuesta, error in
            DispatchQueue.main.async {
                guard error == nil, let http = respuesta as? HTTPURLResponse, let datos = datos else {
                    completion(.failure(.sinConexion))
                    return
                }
                guard http.statusCode == 200,
                      let zonas = try? JSONDecoder().decode([Zona].self, from: datos) else {
                    completion(.failure(.servidor("No se pudieron cargar las zonas")))
                    return
                }
                completion(.success(zonas))
            }
        }.resume()
    }
    
    // POST /api/auth/registro
    func registrar(nombres: String, apellidos: String, login: String, clave: String, email: String, telefono: String, direccion: String, referencia: String, idZona: Int, completion: @escaping (Result<Void, AuthError>) -> Void) {
        let cuerpo: [String: Any] = [
            "usuario": [
                "nombres": nombres,
                "apellidos": apellidos,
                "login": login,
                "clave": clave,
                "email": email
            ],
            "telefono": telefono,
            "direccion": direccion,
            "referencia": referencia,
            "zona": ["idZona": idZona]
        ]
        
        var request = URLRequest(url: AppConfig.apiBaseURL.appendingPathComponent("auth/registro"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: cuerpo)
        
        URLSession.shared.dataTask(with: request) { datos, respuesta, error in
            DispatchQueue.main.async {
                guard error == nil, let http = respuesta as? HTTPURLResponse else {
                    completion(.failure(.sinConexion))
                    return
                }
                if http.statusCode == 200 {
                    completion(.success(()))
                    return
                }
                completion(.failure(.servidor(self.leerMensaje(datos, codigo: http.statusCode))))
            }
        }.resume()
    }
    
    private func leerMensaje(_ datos: Data?, codigo: Int) -> String {
        if let datos = datos,
           let json = try? JSONSerialization.jsonObject(with: datos) as? [String: Any] {
            if let mensaje = json["mensaje"] as? String {
                return mensaje
            }
            let textos = json.sorted { $0.key < $1.key }.compactMap { $0.value as? String }
            if !textos.isEmpty {
                return textos.joined(separator: "\n")
            }
        }
        return "Error del servidor (\(codigo))"
    }
}
