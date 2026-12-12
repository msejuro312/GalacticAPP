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

        switchPedidos.isEnabled = switchNotificaciones.isOn
        switchPromociones.isEnabled = switchNotificaciones.isOn
        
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

        
        } else {

    
        switchPedidos.isEnabled = false
        switchPromociones.isEnabled = false
        
  
            NotificationService.shared.solicitarPermiso { permitido in
            
            DispatchQueue.main.async {


            if permitido {

                self.switchPedidos.setOn(true, animated: true)
                self.switchPromociones.setOn(true, animated: true)

                self.switchPedidos.isEnabled = true
                self.switchPromociones.isEnabled = true

                UserDefaults.standard.set(true, forKey: "notificacionesActivas")
                UserDefaults.standard.set(true, forKey: "notificacionesPedidos")
                UserDefaults.standard.set(true, forKey: "notificacionesPromociones")


                print("Permiso de notificaciones concedido")

            } else {

                self.switchNotificaciones.setOn(false, animated: true)
                self.switchPedidos.setOn(false, animated: true)
                self.switchPromociones.setOn(false, animated: true)

                self.switchPedidos.isEnabled = false
                self.switchPromociones = false

                UserDefaults.standard.set(false, forKey: "notificacionesActivas")
                UserDefaults.standard.set(false, forKey: "notificacionesPedidos")
                UserDefaults.standard.set(false, forKey: "notificacionesPromociones")

                print("Permiso de notificaciones denegado")

            }

        }
            
    }
        }   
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
    
