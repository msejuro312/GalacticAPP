//
//  NotificacionesViewController.swift
//  galacticapp
//
//  Created by Manuel on 25/11/26.
//

import UIKit
import UserNotifications

class NotificacionesViewController: UIViewController {
    
    
    @IBOutlet weak var switchNotificaciones: UISwitch!
    @IBOutlet weak var switchPedidos: UISwitch!
    @IBOutlet weak var switchPromociones: UISwitch!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        cargarPreferencias()
        configurarSwitches()
        
        //configuración inicial de la pantalla
    }
    
    //MARK: Cargar preferencias
    
    func cargarPreferencias() {
        let preferencias = UserDefaults.standard
        
        switchNotificaciones.isOn = preferencias.bool(forKey: "notificacionesActivas")
        switchPedidos.isOn = preferencias.bool(forKey: "notificacionesPedidos")
        switchPromociones.isOn = preferencias
            .bool(forKey: "notificacionesPromociones")
        
    }  
    
    //MARK: Configurar switches
    
    func configurarSwitches() {
        switchPedidos.isEnabled = switchNotificaciones.isOn
        switchPromociones.isEnabled = switchNotificaciones.isOn
        
        switchNotificaciones
            .addTarget(
                self,
                action: #selector(cambioNotificaciones),
                for: .valueChanged
            )
        
        
        switchPedidos
            .addTarget(
                self,
                action: #selector(cambioPedidos),
                for: .valueChanged
            )
        
        switchPromociones
            .addTarget(
                self,
                action: #selector(cambioPromociones),
                for: .valueChanged
            )
        
        
    }
    
    
    
    //MARK: Activar notificaciones generales
    
    
    @objc func cambioNotificaciones() {
        
        let activado = switchNotificaciones.isOn

        if !activado {

            switchPedidos.setOn(false, animated: true)
            switchPromociones.setOn(false, animated: true)

            switchPedidos.isEnabled = false
            switchPromociones.isEnabled = false

            UserDefaults.standard.set(false, forKey: "notificacionesActivas")
            UserDefaults.standard.set(false, forKey: "notificacionesPedidos")
            UserDefaults.standard.set(false, forKey: "notificacionesPromociones")
            return

        }

        UNUserNotificationCenter.current().getNotificationSettings { ajustes in 
            DispatchQueue.main.async {
                switch ajustes.authorizationStatus {
                case .notDetermined:
                    NotificationService.shared.solicitarPermiso{ [weak self] permitido in 
                       DispatchQueue.main.async {
                           self?.aplicarEstadoPermiso(permitido)
                       }
                    
                    }

                case .authorized, .provisional, .ephemeral:
                   self.aplicarEstadoPermiso(true)

                case .denied:
                   self.aplicarEstadoPermiso(false)
                   self.mostrarAlertaAjustes()


                @unknown default:
                   self.aplicarEstadoPermiso(false)
   
    
                }
            }

        }

    }

   private func aplicarEstadoPermiso(_ permitido: Bool) {
     if permitido {
        switchPedidos.isEnabled = true
        switchPromociones.isEnabled = true 

        UserDefaults.standard.set(true, forKey: "notificacionesActivas")

   } else {
       switchNotificaciones.setOn(false, animated: true)
       switchPedidos.setOn(false, animated: true)
       switchPromociones.setOn(false, animated: true)

       switchPedidos.isEnabled = false
       switchPromociones.isEnabled = false

       UserDefaults.standard.set(false, forKey: "notificacionesActivas")
       UserDefaults.standard.set(false, forKey: "notificacionesPedidos")
       UserDefaults.standard.set(false, forKey: "notificacionesPromociones")

       }

   }

   private func mostrarAlertaAjustes() {
      let alerta = UIAlertController(
          title: "Permiso denegado", 
          message: "Activa las notificaciones en Ajustes para poder usarlas.",
          preferredStyle: .alert
      )

      alerta.addAction(UIAlertAction(title: "Ir a Ajustes", style: .default) { _ in
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
      
      })
      
      present(alerta, animated: true)

   }
 
    @objc func cambioPedidos() {
        UserDefaults.standard.set(
            switchPedidos.isOn,
             forKey: "notificacionesPedidos")
    }
    
    //MARK: Promociones
    
    @objc func cambioPromociones() {
        
        UserDefaults.standard.set(switchPromociones.isOn, forKey: "notificacionesPromociones")
    }
    
  
    
}
    
