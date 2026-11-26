//
//  NotificacionesViewController.swift
//  galacticapp
//
//  Created by Manuel on 25/11/26.
//

import UIkit

class NotificacionesViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        //configuración inicial de la pantalla
    }

    //MARK: Activar notificaciones

    func activarNotificaciones(activado: Bool) {

        if activado {
              NotificationService.shared.solicitarPermiso()
              print("Notificaciones activadas")
        } else {
            print("Notificaciones desactivadas")
        }
    }

    //MARK: Notificación de pedidos 

    func notificarPedido() {
     
     NotificationService.shared.enviarNotificacion(
        titulo: "Actualización de pedido",
        mensaje: "Tu pedido tiene una nueva actualización"
     )

    }

    func notificarPromocion() {

        NotificationService.shared.enviarNotificacion(
            titulo: "Promoción especial",
            mensaje: "Tenemos novedades para ti"
        )
    }
}
