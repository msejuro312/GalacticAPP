
import Foundation

struct ClientePerfil: Codable {
  let idCliente: Int?
  let usuario: Usuario?
  let telefono: String?
  let direccion: String?
  let referencia: String?
  let zona: Zona?

}

final class PerfilService {
   static let shared = PerfilService()
   private init() {}

    func obtenerPerfil(completion: @escaping (Result<ClientePerfil, AuthError>) -> Void) {

   guard let autorizacion = AuthService.shared.headerAutorizacion else {
       completion(.failure(.credencialesInvalidas))
       return

   }

    var request = URLRequest(url:
    AppConfig.apiBaseURL.appendingPathComponent("clientes/me"))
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
        let perfil = try? JSONDecoder().decode(ClientePerfil.self, from: datos) else {
            completion(.failure(.servidor("Error del servidor (\(http.statusCode))")))
            return
        }

        completion(.success(perfil))
      }
    }.resume()

   }

   func actualizarPerfil(nombres: String, apellidos: String, email: String,
    telefono: String, direccion: String, referencia: String, idZona: Int, completion: @escaping
    (Result<ClientePerfil, AuthError>) -> Void) {
              guard let autorizacion = AuthService.shared.headerAutorizacion else {
                completion(.failure(.credencialesInvalidas))
                return
              }

              let cuerpo: [String: Any] = [
                "usuario": [
                    "nombres": nombres,
                    "apellidos": apellidos,
                    "email": email
                ],
                "telefono": telefono,
                "direccion": direccion,
                "referencia": referencia,
                "zona": ["idZona": idZona]
              ]

              var request = URLRequest(url:
              AppConfig.apiBaseURL.appendingPathComponent("clientes/me"))
              request.httpMethod = "PUT"
              request.setValue(autorizacion, forHTTPHeaderField: "Authorization")
              request.setValue("application/json", forHTTPHeaderField: "Content-Type")
              request.httpBody = try? JSONSerialization.data(withJSONObject: cuerpo)

              URLSession.shared.dataTask(with: request) { datos, respuesta, error in 
               DispatchQueue.main.async {
                guard error == nil, let http = respuesta as? HTTPURLResponse else {
                    completion(.failure(.sinConexion))
                    return
                }

                if http.statusCode == 401 || http.statusCode == 403 {
                    completion(.failure(.credencialesInvalidas))
                    return


                }

                guard http.statusCode == 200, let datos = datos, 
                     let perfil = try? JSONDecoder().decode(ClientePerfil.self, from:
                     datos) else {
                        completion(.failure(.servidor(self.leerMensaje(datos, codigo:
                        http.statusCode))))
                        return
                     }

                     completion(.success(perfil))
               }

              }.resume()


    }

    private func leerMensaje(_ datos: Data?, codigo: Int) -> String {
      if let datos = datos, 
      let json = try? JSONSerialization.jsonObject(with: datos) as? [String: Any]
       {
        if let mensaje = json["mensaje"] as? String {
            return mensaje
        }

        if let primero = json.values.compactMap({ $0 as? String }).first {
            return primero
        }
      }

      return "Error del servidor (\(codigo))"

    }
}
