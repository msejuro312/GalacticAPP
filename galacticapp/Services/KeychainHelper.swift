import Foundation
import Security

final class KeychainHelper {
    static let shared = KeychainHelper()
    private let servicio = "com.cibertec.galacticapp"
    private init() {}
    
    func guardar(_ valor: String, clave: String) {
        guard let datos = valor.data(using: .utf8) else { return }
        borrar(clave)
        let consulta: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: servicio,
            kSecAttrAccount as String: clave,
            kSecValueData as String: datos
        ]
        SecItemAdd(consulta as CFDictionary, nil)
    }
    
    func leer(_ clave: String) -> String? {
        let consulta: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: servicio,
            kSecAttrAccount as String: clave,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var resultado: AnyObject?
        guard SecItemCopyMatching(consulta as CFDictionary, &resultado) == errSecSuccess,
              let datos = resultado as? Data else { return nil }
        return String(data: datos, encoding: .utf8)
    }
    
    func borrar(_ clave: String) {
        let consulta: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: servicio,
            kSecAttrAccount as String: clave
        ]
        SecItemDelete(consulta as CFDictionary)
    }
}
