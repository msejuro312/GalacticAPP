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
    }
    
    // MARK: Cargar preferencias
    
    func cargarPreferencias() {
        let preferencias = UserDefaults.standard
        
        switchNotificaciones.isOn = preferencias.bool(forKey: "notificacionesActivas")
        switchPedidos.isOn = preferencias.bool(forKey: "notificacionesPedidos")
        switchPromociones.isOn = preferencias.bool(forKey: "notificacionesPromociones")
        
        switchPedidos.isEnabled = true
        switchPromociones.isEnabled = true
    }
    
    // MARK: Configurar switches
    
    func configurarSwitches() {
        
        switchPedidos.isEnabled = true
        switchPromociones.isEnabled = true
        
        switchNotificaciones.addTarget(self, action: #selector(cambioNotificaciones), for: .valueChanged)
        
        switchPedidos.addTarget(self, action: #selector(cambioPedidos), for: .valueChanged)

        switchPromociones.addTarget(self, action: #selector(cambioPromociones), for: .valueChanged)
    }
    
    // MARK: Activar notificaciones generales
    
    @objc func cambioNotificaciones() {
        if switchNotificaciones.isOn {
            pedirPermiso { [weak self] concedido in
                guard let self else { return }
                if concedido {
                    self.guardarTodo(true)
                    self.mostrarMensaje(titulo: "Notificaciones activadas", mensaje: "Se activaron todas las notificaciones de pedidos, promociones y novedades.")
                } else {
                    self.guardarTodo(false)
                    self.mostrarAvisoPermisoDenegado()
                }
            }
        } else {
            guardarTodo(false)
            mostrarMensaje(titulo: "Notificaciones desactivadas", mensaje: "Se desactivaron todas las notificaciones.")
        }
    }
    
    // MARK: Activar o desactivar Pedidos
    
    @objc func cambioPedidos() {
        if switchPedidos.isOn {
            pedirPermiso { [weak self] concedido in
                guard let self else { return }
                if concedido {
                    UserDefaults.standard.set(true, forKey: "notificacionesPedidos")
                    self.actualizarEstadoGeneral()
                    self.mostrarMensaje(titulo: "Pedidos activados", mensaje: "Recibirás notificaciones sobre actualizaciones de tus pedidos.")
                } else {
                    self.guardarTodo(false)
                    self.mostrarAvisoPermisoDenegado()
                }
            }
        } else {
            UserDefaults.standard.set(false, forKey: "notificacionesPedidos")
            actualizarEstadoGeneral()
            mostrarMensaje(titulo: "Pedidos desactivados", mensaje: "Ya no recibirás notificaciones sobre tus pedidos.")
        }
    }
    
    // MARK: Activar o desactivar Promociones
    
    @objc func cambioPromociones() {
        if switchPromociones.isOn {
            pedirPermiso { [weak self] concedido in
                guard let self else { return }
                if concedido {
                    UserDefaults.standard.set(true, forKey: "notificacionesPromociones")
                    self.actualizarEstadoGeneral()
                    self.mostrarMensaje(titulo: "Promociones activadas", mensaje: "Recibirás notificaciones sobre promociones y novedades de GalacticApp.")
                } else {
                    self.guardarTodo(false)
                    self.mostrarAvisoPermisoDenegado()
                }
            }
        } else {
            UserDefaults.standard.set(false, forKey: "notificacionesPromociones")
            actualizarEstadoGeneral()
            mostrarMensaje(titulo: "Promociones desactivadas", mensaje: "Ya no recibirás notificaciones sobre promociones y novedades.")
        }
    }
    
    // MARK: Permiso de iOS
    
    private func pedirPermiso(completion: @escaping (Bool) -> Void) {
        let centro = UNUserNotificationCenter.current()
        centro.getNotificationSettings { ajustes in
            switch ajustes.authorizationStatus {
            case .authorized, .provisional, .ephemeral:
                DispatchQueue.main.async { completion(true) }
            case .notDetermined:
                centro.requestAuthorization(options: [.alert, .sound, .badge]) { concedido, _ in
                    DispatchQueue.main.async { completion(concedido) }
                }
            default:
                DispatchQueue.main.async { completion(false) }
            }
        }
    }
    
    private func guardarTodo(_ valor: Bool) {
        switchNotificaciones.setOn(valor, animated: true)
        switchPedidos.setOn(valor, animated: true)
        switchPromociones.setOn(valor, animated: true)
        
        let preferencias = UserDefaults.standard
        preferencias.set(valor, forKey: "notificacionesActivas")
        preferencias.set(valor, forKey: "notificacionesPedidos")
        preferencias.set(valor, forKey: "notificacionesPromociones")
    }
    
    private func mostrarAvisoPermisoDenegado() {
        let alerta = UIAlertController(
            title: "Notificaciones desactivadas en iOS",
            message: "Para recibir notificaciones, actívalas en Ajustes.",
            preferredStyle: .alert
        )
        alerta.addAction(UIAlertAction(title: "Ahora no", style: .cancel))
        alerta.addAction(UIAlertAction(title: "Ir a Ajustes", style: .default) { _ in
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url)
            }
        })
        present(alerta, animated: true)
    }
    
    // MARK: Mostrar mensaje
    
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
    
    // MARK: Actualizar switch general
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
    
