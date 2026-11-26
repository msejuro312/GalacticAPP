import UIkit}
import UserNotifications

class NotificationService {
  
     static let shared = NotificationService()

     func solicitarPermiso() {

        UNUserNotificationCenter.current()
        .requestAuthorization(options: [.alert, .sound, .badge]) {
          permitido, error in 

          if let error = error {
            print("Error al solicitar permiso: \(error.localizedDescription)")
            return 


          }

           print("Permiso de notificaciones: \(permitido)")


        }
     }

     func enviarNotificacion(titulo: String, mensaje: String) {

        let contenido = UNMutableNotificationContent()
        contenido.title = titulo
        contenido.body = mensaje
        contenido.sound = .default

        let disparador = UNTimeIntervalNotificationTrigger(
            timeInterval: 2,
            repeats: false
        )

        let solicitud = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: contenido, 
            trigger: disparador

        )

         UNUserNotificationCenter.current().add(solicitud)


     }


}