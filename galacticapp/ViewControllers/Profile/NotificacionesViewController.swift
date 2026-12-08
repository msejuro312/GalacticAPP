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
        
        UserDefaults.standard.set(activado, forKey: "NotificacionesActivas")
        
        switchPedidos.isEnabled = activado
        switchPromociones.isEnabled = activado
        
        if !activado {
            switchPedidos.setOn(false, animated: true)
            switchPromociones.setOn(false, animated: true)
            
            UserDefaults.standard.set(false, forKey: "notificacionesPedidos")
            UserDefaults.standard.set(false, forKey: "notificacionesPromociones")
            
            
        } else {
            solicitarPermisoNotificaciones()
        }
        
        
        
    }
    
    @objc func cambioPedidos() {
        UserDefaults.standard.set(switchPedidos.isOn, forKey: "NotificacionesPedido")
    }
    
    //MARK: Promociones
    
    @objc func cambioPromociones() {
        
        UserDefaults.standard.set(switchPromociones.isOn, forKey: "NotificacionesPromociones")
    }
    
    
    //MARK: Solicitar permisos
    
    func solicitarPermisoNotificaciones() {
        
        UNUserNotificationCenter.current().requestAuthorization(
            options: [.alert, .sound, .badge]
        ) { permitido, error in
            
            DispatchQueue.main.async {
                
                if let error = error {
                    print("Error al solicitar permiso: \(error.localizedDescription)")
                    return
                }
                
                if permitido {
                    print("Permiso de notificaciones concedido")
                } else {
                    print("Permiso de notificaciones denegado")
                }
            }
            
            
        }
    }
    
    
    
}
    
