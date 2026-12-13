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
        
        switchNotificaciones.isOn =
        preferencias.bool(forKey: "notificacionesActivas")
        
        switchPedidos.isOn =
        preferencias.bool(forKey: "notificacionesPedidos")
        
        switchPromociones.isOn =
        preferencias.bool(forKey: "notificacionesPromociones")
        
        switchPedidos.isEnabled = true
        switchPromociones.isEnabled = true
        
    }
    
    //MARK: Configurar switches
    
    func configurarSwitches() {
        
        switchPedidos.isEnabled = true
        switchPromociones.isEnabled = true
        
        switchNotificaciones.addTarget(
                self,
                action: #selector(cambioNotificaciones),
                for: .valueChanged
            )
        
        
        switchPedidos.addTarget(
                self,
                action: #selector(cambioPedidos),
                for: .valueChanged
            )
        
        switchPromociones.addTarget(
                self,
                action: #selector(cambioPromociones),
                for: .valueChanged
            )
        
        
    }
    
    
    
    //MARK: Activar notificaciones generales
    
    
    @objc func cambioNotificaciones() {
        
        let activado = switchNotificaciones.isOn

        if activado {

            switchPedidos.setOn(true, animated: true)
            switchPromociones.setOn(true, animated: true)
            
            UserDefaults.standard.set(
                true,
                forKey: "notificacionesPedidos"
            )
            
            UserDefaults.standard.set(
                true,
                forKey: "notificacionesPromociones"
            )

        
        } else {
            
            
            switchPedidos.setOn(false, animated: true)
            switchPromociones.setOn(false, animated: true)
            
            
            UserDefaults.standard.set(
                false,
                forKey: "notificacionesPedidos"
            )
            
            
            UserDefaults.standard.set(
                false,
                forKey: "notificacionesPromociones"
            )
        }
            
            UserDefaults.standard.set(
                false,
                forKey: "notificacionesActivas"
            )
        
        mostrarMensaje(
            titulo: switchNotificaciones.isOn
            ? "Notificaciones activadas"
            : "Notificaciones desactivadas",
        mensaje: switchNotificaciones.isOn
            ? "Se activaron todas las notificaciones de pedidos, promociones y novedad."
            : "Se desactivaron todas las notificaciones."
            
        )
    }
          

    
    @objc func cambioPedidos() {
        
        let activado = switchPedidos.isOn
        
        UserDefaults.standard.set(
            activado,
            forKey: "notificacionesPedidos"
        )
        
        switchNotificaciones.setOn(false, animated: true)
        
        UserDefaults.standard.set(
            false,
            forKey: "notificacionesActivas"
        )
        
        mostrarMensaje(
            titulo: activado ? "Pedidos activados" : "Pedidos descativados",
            mensaje: activado
            ? "Recibirás notificaciones sobre actualizaciones de tus pedidos."
            : "Ya no recibirás notificaciones sobre tus pedidos."
        )
        
       
    }
    
    //MARK: Activar o desactivar Promociones
    
    @objc func cambioPromociones() {
        
        let activado = switchPromociones.isOn
        
        UserDefaults.standard.set(
            activado,
            forKey: "notificacionesPromociones"
        )
        
        switchNotificaciones.setOn(false, animated: true)
        
        UserDefaults.standard.set(
            false,
            forKey: "notificacionesActivas"
        )
        
        mostrarMensaje(
            titulo: activado ? "Promociones activadas" : "Promociones descativados",
            mensaje: activado
            ? "Recibirás notificaciones sobre promociones y novedades de GalacticAPP."
            : "Ya no recibirás notificaciones sobre promociones y novedades."
        )
        
    }
    
  //MARK: Mostrar mensaje
    
    func mostrarMensaje(titulo: String, mensaje: String) {
        
        let alerta = UIAlertController(
            title: titulo,
            message: mensaje,
            preferredStyle: .alert
            )
        
        alerta.addAction(
            UIAlertAction(
                title: "Aceptar",
                style: .default
        )
        
     )
        present(alerta, animated: true)
      
        
    }

  //MARK: Actualizar switch general
    
    func actualizarEstadoGeneral() {
        
        let pedidosActivos = switchPedidos.isOn
        let promocionesActivas = switchPromociones.isOn
        
        let todasActivas = pedidosActivos && promocionesActivas
        
        switchNotificaciones.setOn(
            todasActivas,
            animated: true
        )
        
        UserDefaults.standard.set(
            todasActivas,
            forKey: "notificacionesActivas"
        )
        
    }
  
    
}
    
