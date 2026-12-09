//
//  EditarPefilViewController.swift
//  galacticapp
//
//  Created by XCODE on 7/12/26.
//

import UIKit

class EditarPefilViewController: UIViewController {
    
    
    
    
    @IBOutlet weak var txtNombres: UITextField!
    @IBOutlet weak var Apellidos: UITextField!
    @IBOutlet weak var txtCorreo: UITextField!
    @IBOutlet weak var txtTelefono: UITextField!
    @IBOutlet weak var txtDireccion: UITextField!
    @IBOutlet weak var txtReferencia: UITextField!
    @IBOutlet weak var txtZona: UITextField!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        
        configurarPantalla()
        cargarDatosPerfil()

        // Do any additional setup after loading the view.
    }
    
    // Configuracion inicial
    
    func configurarPantalla() {
        
        txtNombres.placeholder = "Ingrese sus nombres"
        Apellidos.placeholder = "Ingrese sus apellidos"
        txtCorreo.placeholder = "Ingrese su correo"
        txtTelefono.placeholder = "Ingrese su teléfono"
        txtDireccion.placeholder = "Ingrese su dirección"
        txtReferencia.placeholder = "Ingrese una referencia"
        txtZona.placeholder = "Ingrese su zona"
        
        txtCorreo.keyboardType = .emailAddress
        txtTelefono.keyboardType = .numberPad
        
    }
    
    //cargar datos del perfil
    
    func cargarDatosPerfil() {
        
        txtNombres.text = UserDefaults.standard.string(forKey: "perfilNombre")
        Apellidos.text = UserDefaults.standard.string(forKey: "perfilApellido")
        txtCorreo.text = UserDefaults.standard.string(forKey: "perfilCorreo")
        txtTelefono.text = UserDefaults.standard.string(forKey: "perfilTelefono")
        txtDireccion.text = UserDefaults.standard.string(forKey: "perfilDireccion")
        txtReferencia.text = UserDefaults.standard
            .string(forKey: "perfilReferencia")
        txtZona.text = UserDefaults.standard.string(forKey: "perfilZona")
        
        
      
        
        
    }
    
    //Validar datos
    
    func validarDatos() -> Bool {
        
        let nombres = txtNombres.text ?? ""
        let apellidos = Apellidos.text ?? ""
        let correo = txtCorreo.text ?? ""
        let telefono = txtTelefono.text ?? ""
        let direccion = txtDireccion.text ?? ""
        let zona = txtZona.text ?? ""
       
        
        guard !nombres.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            
            mostrarAlerta(
                titulo: "Validación",
                mensaje: "Ingrese sus nombres"
            )
            return false
        }
        
        
        guard !apellidos
            .trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            
            mostrarAlerta(
                titulo: "Validación",
                mensaje: "Ingrese sus apellidos"
            )
            return false
        }
        
        let correoLimpio = correo.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        guard let posicionArroba = correoLimpio.firstIndex(of: "@"),
              let posicionPunto = correoLimpio.lastIndex(of: "."),
              correoLimpio.contains("@"),
              correoLimpio.contains("."),
              posicionArroba < posicionPunto else {
        
            mostrarAlerta(
                titulo: "Validación",
                mensaje: "Ingrese un correo válido"
            )
            return false
        }
        
        let telefonoLimpio = telefono.filter { $0.isNumber}
        
        guard telefonoLimpio.count == 9 else {
            
            mostrarAlerta(
                titulo: "Validación",
                mensaje: "Ingrese un teléfono válido de 9 dígitos"
            )
            return false
        }
            
        
        guard !direccion
            .trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            
            mostrarAlerta(
                titulo: "Validación",
                mensaje: "Ingrese su dirección"
            )
            return false
        }
        
        
        guard !zona
            .trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            
            mostrarAlerta(
                titulo: "Validación",
                mensaje: "Ingrese su zona"
            )
            return false
        }
        
        return true
        
            
        }
        
        
        
    
    
    
    @IBAction func btnGuardarCambios(_ sender: UIButton) {
        
        
        guard validarDatos() else {
            return
        }
        
        UserDefaults.standard.set(txtNombres.text, forKey: "perfilNombre")
        UserDefaults.standard.set(Apellidos.text, forKey: "perfilApellido")
        UserDefaults.standard.set(txtCorreo.text, forKey: "perfilCorreo")
        UserDefaults.standard.set(txtTelefono.text, forKey: "perfilTelefono")
        UserDefaults.standard.set(txtDireccion.text, forKey: "perfilDireccion")
        UserDefaults.standard
            .set(txtReferencia.text, forKey: "perfilReferencia")
        UserDefaults.standard.set(txtZona.text, forKey: "perfilZona")
        
        mostrarAlerta(
            titulo: "perfil guardado",
            mensaje: "Tus datos fueron guardados correctamente."
        ) {
            self.navigationController?.popViewController(animated: true)
        }
        
        
    }
    
    
    @IBAction func btnCancelar(_ sender: UIButton) {
        
       navigationController?.popViewController(animated: true)
        
        
    }
    
    //MARK: Mostrar alerta
    
    func mostrarAlerta(
        titulo: String,
        mensaje: String, 
        alAceptar:(() -> Void)? = nil 
        
       ) {
        
        let alerta = UIAlertController(
            title: titulo,
            message: mensaje,
            preferredStyle: .alert
            )
        
        alerta.addAction(
            UIAlertAction(
                title: "Aceptar",
                style: .default
        ) { _ in
            alAceptar?()
        }
            )
            
            present(alerta, animated: true)
        
    }
    

}
