import UIKit
import UserNotifications

class NotificationService {
    
    static let shared = NotificationService()
    
    private init() {}
    
    //MARK: Solicitar permiso
    
    func solicitarPermiso(completion: @escaping (Bool) -> Void) {
        
        UNUserNotificationCenter.current().requestAuthorization(
            options: [.alert, .sound, .badge]
        ) {
            permitido,
            error in
            
            if let error = error {
                print(
                    "Error al solicitar permiso: \(error.localizedDescription)"
                )
                completion(false)
                return
            }
            
            completion(permitido)
            
            
        }
        
        
    }
    
    //MARK: Enviar notificación local
    
    func enviarNotificacion(
        titulo: String,
        mensaje: String,
        segundo: TimeInterval = 1
    ) {
        let contenido = UNMutableNotificationContent()
        contenido.title = titulo
        contenido.body = mensaje
        contenido.sound = .default
        
        
        let disparador = UNTimeIntervalNotificationTrigger(
        timeInterval: max(segundo, 1),
         repeats: false
        )
        
        let solicitud = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: contenido,
            trigger: disparador
        )
        
        UNUserNotificationCenter.current().add(solicitud) { error in
            if let error = error {
                print(
                    "Error al programar notifición: \(error.localizedDescription)"
                )
            } else {
                print("Notificación programado correctamente")
            }
        }
    }
    
}
    
    
