import Foundation
import FirebaseAuth

class FirebaseAuthService {
    
    static let shared = FirebaseAuthService()
    private init() {}
    
    func registrar(correo: String, clave: String, usuario: String, completion: @escaping (Result<Void, Error>) -> Void) {
        Auth.auth().createUser(withEmail: correo, password: clave) { resultado, error in
            if let error {
                completion(.failure(error))
                return
            }
            let cambio = resultado?.user.createProfileChangeRequest()
            cambio?.displayName = usuario
            cambio?.commitChanges { error in
                if let error {
                    completion(.failure(error))
                } else {
                    completion(.success(()))
                }
            }
        }
    }
    
    func iniciarSesion(correo: String, clave: String, completion: @escaping (Result<String, Error>) -> Void) {
        Auth.auth().signIn(withEmail: correo, password: clave) { resultado, error in
            if let error {
                completion(.failure(error))
                return
            }
            let usuario = resultado?.user.displayName ?? ""
            completion(.success(usuario))
        }
    }
    
    func cerrarSesion() {
        try? Auth.auth().signOut()
    }
    
    func mensajeError(_ error: Error) -> String {
        let nsError = error as NSError
        switch AuthErrorCode(rawValue: nsError.code) {
        case .emailAlreadyInUse:
            return "Este correo ya está registrado"
        case .invalidEmail:
            return "El correo no es válido"
        case .weakPassword:
            return "La clave es muy débil (mínimo 6 caracteres)"
        case .invalidCredential, .wrongPassword, .userNotFound:
            return "Correo o clave incorrectos"
        case .networkError:
            return "Sin conexión a internet"
        default:
            return error.localizedDescription
        }
    }
}
