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
    
    
    @IBOutlet weak var btnEditar: UIButton!
    @IBOutlet weak var btnGuardarCambios: UIButton!
    @IBOutlet weak var btnCancelar: UIButton!
    
    private var nombreOriginal = ""
    private var correoOriginal = ""
    private var telefonoOriginal = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        configurarImagenPerfil()
        configurarPantalla()
        cargarPerfil()
        guardarDatosOriginales()
        configurarModoEdicion(false)
            
        
        }
    
    
    //MARK: configurar imagen perfil
    
    func configurarImagenPerfil() {
        imgPerfil.image = UIImage(systemName: "person.crop.circle.fill")
        imgPerfil.tintColor = .systemGray
        imgPerfil.contentMode = .scaleAspectFit
        imgPerfil.clipsToBounds = true
    }

    //MARK: Configuración inicial
    
    func configurarPantalla() {
        txtNombre.placeholder = "Ingresa tu nombre"
        txtCorreo.placeholder = "Ingresa tu correo"
        txtTelefono.placeholder = "Ingresa tu celular"
        
        txtCorreo.keyboardType = .emailAddress
        txtTelefono.keyboardType = .numberPad
        
    }
 //MARK: Cargar perfil
    
    func cargarPerfil() {
        txtNombre.text = UserDefaults.standard.string(forKey: "perfilNombre")
        txtCorreo.text = UserDefaults.standard.string(forKey: "perfilCorreo")
        txtTelefono.text = UserDefaults.standard.string(forKey: "perfilTelefono")
        
    }
    
    //MARK: Guardar datos originales
    
    func guardarDatosOriginales() {
        nombreOriginal = txtNombre.text ?? ""
        correoOriginal = txtCorreo.text ?? ""
        telefonoOriginal = txtTelefono.text ?? ""
    }
    
    //MARK: Controlar modo edición
    
    func configurarModoEdicion(_ editar: Bool) {
        
        txtNombre.isEnabled = editar
        txtCorreo.isEnabled = editar
        txtTelefono.isEnabled = editar
        
        btnEditar.isHidden = editar
        btnGuardarCambios.isHidden = !editar
        btnCancelar.isHidden = !editar
    }
    
    //validar datos
    
    func validarDatos() -> Bool {
        
        let nombre = txtNombre.text ?? ""
        let correo = txtCorreo.text ?? ""
        let telefono = txtTelefono.text ?? ""
        
        let nombreLimpio = nombre.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        let correoLimpio = correo.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        let telefonoLimpio = telefono.filter { $0.isNumber }
        
        
        guard !nombreLimpio.isEmpty else {
            mostrarAlerta(titulo: "Validación", mensaje: "Ingrese su nombre")
            return false
        }
        
        guard correoLimpio.contains("@"), correoLimpio.contains(".") else {
            mostrarAlerta(titulo: "Validación", mensaje:"Ingrese un correo válido")
            return false
        }
        
        guard telefonoLimpio.count == 9 else {
            mostrarAlerta(titulo: "Validación", mensaje: "Ingrese un teléfono válido de 9 dígitos")
            return false
        }
        
        return true
    }
    
    
    
    @IBAction func btnEditarPerfil(_ sender: UIButton) {
        
        configurarModoEdicion(true)
        
        txtNombre.becomeFirstResponder()
    }
    
    
    @IBAction func btnCancelar(_ sender: UIButton) {
        
        txtNombre.text = nombreOriginal
        txtCorreo.text = correoOriginal
        txtTelefono.text = telefonoOriginal
        
        configurarModoEdicion(false)
    }
    
    

   //MARK: Botón guardar cambios
    
    @IBAction func btnGuardarCambios(_ sender: UIButton) {
        
        guard validarDatos() else {
            return
        }
        
        
        let nombre = txtNombre.text!.trimmingCharacters(
            in: .whitespacesAndNewlines)
        let correo = txtCorreo.text!.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        let telefono = txtTelefono.text!.filter { $0.isNumber}
        
        UserDefaults.standard.set(nombre, forKey: "perfilNombre")
        UserDefaults.standard.set(correo, forKey: "perfilCorreo")
        UserDefaults.standard.set(telefono, forKey: "perfilTelefono")
        
        guardarDatosOriginales()
        configurarModoEdicion(false)
        
        
        mostrarAlerta(
            titulo: "Perfil guardado",
            mensaje: "Tus datos fueron guardados correctamente."
        )
        
        
    }
    
    
    
    @IBAction func btnNotificaciones(_ sender: UIButton) {
       // performSegue(withIdentifier: "irANotificacion", sender: self)
        
        
      
    }
    
    
    
    //MARK: Botón cerrar sesión
    
    @IBAction func btnCerrarSesion(_ sender: UIButton) {
        
        let alerta = UIAlertController(
            title: "Cerrar sesión",
            message: "Estás segura de que deseas cerrar sesión?",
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
    
    //MARK: mostrar alerta
    
    func mostrarAlerta(titulo: String, mensaje: String) {
        
        let alerta = UIAlertController(
            title: titulo,
            message: mensaje,
            preferredStyle: .alert)
        
        alerta.addAction(UIAlertAction(
         title: "Aceptar",
        style: .default
        ))
        
        present(alerta, animated: true)
    }
}
