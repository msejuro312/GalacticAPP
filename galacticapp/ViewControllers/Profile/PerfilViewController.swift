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

//configuración inicial de la pantalla 


    }
    
    @IBAction func btnGuardarCambios(_ sender: Any) {
    }
    
    
    @IBAction func btnCerrarSesion(_ sender: Any) {
    }
    

//MARK: Validar datos de usuario

func validarDatos(nombre: String, correo: String, telefono: String) -> Bool {

    if nombre.trimmingCharacters(in: .whitespaces).isEmpty {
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

        print("Perfil validado correctamente")
        print("Nombre: \(nombre)")
        print("Correo: \(correo)")
        print("Teléfono: \(telefono)")
    } else {

        print("No se pudo guardar el perfil")
    }
  }

  // MARK: Mostrar datos del perfil 

  func mostrarPerfil(nombre: String, correo: String, telefono: String) {

    print("DATOS DEL PERFIL")
    print("Nombre: \(nombre)")
    print("Correo: \(correo)")
    print("Teléfono: \(telefono)")
  }
    
}
