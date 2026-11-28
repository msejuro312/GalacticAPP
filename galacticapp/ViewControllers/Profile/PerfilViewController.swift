//
//  PerfilViewController.swift
//  galacticapp
//
//  Created by Manuel on 25/11/26.
//

import UIKit

class PerfilViewController: UIViewController {
    
    
    @IBOutlet weak var imgPerfil: UIImageView!
    @IBOutlet weak var txtNombre: UITextField!
    @IBOutlet weak var txtCorreo: UITextField!
    @IBOutlet weak var txtTelefono: UITextField!
    
    
    

    override func viewDidLoad() {
        super.viewDidLoad()
        
        configurarImagenPerfil()
            
        
        
        //configuración inicial de la pantalla
        }
    
    //MARK: configurar imagen perfil
    
    func configurarImagenPerfil() {
        imgPerfil.image = UIImage(systemName: "person.crop.circle.fill")
        imgPerfil.tintColor = .systemGray
        imgPerfil.contentMode = .scaleAspectFit
        imgPerfil.clipsToBounds = true
    }


   //MARK: Botón guardar cambios
    
    @IBAction func btnGuardarCambios(_ sender: UIButton) {
        
        
        let nombre = txtNombre.text ?? ""
        let correo = txtCorreo.text ?? ""
        let telefono = txtTelefono.text ?? ""
        
        guardarPerfil(
            nombre: nombre,
            correo: correo,
            telefono: telefono)
    }
    
    
    
    @IBAction func btnNotificaciones(_ sender: UIButton) {
        
        
        let storyboard = UIStoryboard(name: "profile", bundle: nil)
        
        let pantalla = storyboard.instantiateViewController(withIdentifier: "Notificaciones")
        
        pantalla.modalPresentationStyle = .fullScreen
        
        present(pantalla, animated: true)
    }
    
    
    
    
    
    
    
    
    
    //MARK: Botón cerrar sesión
    
    @IBAction func btnCerrarSesion(_ sender: UIButton) {
        
        let alerta = UIAlertController(
            title: "Cerrar sesión",
            message: "Estás segura de que deseas cerrar sesión",
            preferredStyle: .alert)
        
        alerta.addAction(UIAlertAction(
            title: "Cancelar",
            style: .cancel
        ))
        
        alerta.addAction(UIAlertAction(
            title: "Cerrar sesión",
            style: .destructive
        ) { _ in
            print("Solicitud de cierre de sesión")
        })
        
        present(alerta, animated: true)
        
    }
    
    
    
    

//MARK: Validar datos de usuario

func validarDatos(nombre: String, correo: String, telefono: String) -> Bool {

    if nombre.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        print("Ingrese su nombre")
        return false
    }

    if !correo.contains("@") || !correo.contains(".") {
        print("Ingrese un correo válido")
        return false
    }

    let numero = telefono.filter { $0.isNumber}

    if numero.count != 9{
        print("Ingrese un teléfono válido de 9 dígitos")
        return false
    }

    return true
}

  // MARK: - Guardar perfil

  func guardarPerfil(nombre: String, correo: String, telefono: String) {

    if validarDatos(nombre: nombre, correo: correo, telefono: telefono) {
        
        let alerta = UIAlertController(
            title: "Datos validados",
            message: "Tus datos fueron validados correctamente.",
            preferredStyle: .alert
        )
        
        alerta.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alerta, animated: true)
        
        mostrarPerfil(
            nombre: nombre,
            correo: correo,
            telefono: telefono)

    
    } else {
        
        let alerta = UIAlertController(
            title: "Datos incorrectos",
            message: "Verifica tu nombre, correo y teléfono.",
            preferredStyle: .alert
            
        )
        
        alerta.addAction(UIAlertAction(
            title: "Aceptar",
            style: .default
        ))
        
        present(alerta, animated: true)

        
    }
  }

  // MARK: Mostrar datos del perfil 

  func mostrarPerfil(
    nombre: String,
    correo: String,
    telefono: String) {

    print("DATOS DEL PERFIL")
    print("Nombre: \(nombre)")
    print("Correo: \(correo)")
    print("Teléfono: \(telefono)")
  }
    
}
