//
//  NotificacionesViewController.swift
//  galacticapp
//
//  Created by Manuel on 25/11/26.
//

import UIKit

class NotificacionesViewController: UIViewController {
    
    
    @IBOutlet weak var switchNotificaciones: UISwitch!
    
    
    
    @IBOutlet weak var switchPedidos: UISwitch!
    
    
    @IBOutlet weak var switchPromociones: UISwitch!

    override func viewDidLoad() {
        super.viewDidLoad()

        //configuración inicial de la pantalla
    }
    
    
    
    @IBAction func btnVolverPerfil(_ sender: UIButton) {
        dismiss(animated: true)
        
        
        
        
        
        
        
        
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
