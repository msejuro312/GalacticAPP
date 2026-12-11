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
   
    
    private var nombreOriginal = ""
    private var correoOriginal = ""
    private var telefonoOriginal = ""
    private let perfilLocal = PerfilLocalRepository()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        configurarImagenPerfil()
        configurarPantalla()
        cargarPerfil()
        guardarDatosOriginales()
       
            
        
        }

        override func viewWillAppear(_ animated: Bool) {
         super.viewWillAppear(animated)
         cargarPerfil()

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
        
        txtNombre.isEnabled = false
        txtCorreo.isEnabled = false
        txtTelefono.isEnabled = false
        
        txtCorreo.keyboardType = .emailAddress
        txtTelefono.keyboardType = .numberPad
        
    }
 //MARK: Cargar perfil
    
    func cargarPerfil() {
        PerfilService.shared.obtenerPerfil { [weak self] resultado in
            guard let self else { return }
            
            switch resultado {
            case .success(let perfil):
                self.txtNombre.text = perfil.usuario?.nombreCompleto
                self.txtCorreo.text = perfil.usuario?.email
                self.txtTelefono.text = perfil.telefono
                self.actualizarPerfilLocal(perfil)
                
            case .failure:
                self.cargarPerfilLocal()
                
            }
            
        }
    }

    private func actualizarPerfilLocal(_ perfil: ClientePerfil) {
      perfilLocal.guardarPerfil(
          nombres: perfil.usuario?.nombres ?? "",
          apellidos: perfil.usuario?.apellidos ?? "",
          correo: perfil.usuario?.email ?? "",
          telefono: perfil.telefono ?? "",
          direccion: perfil.direccion ?? "",
          referencia: perfil.referencia ?? "",
          zona: perfil.zona?.nombre ?? ""

      )

    }

    private func cargarPerfilLocal() {
    guard let perfil = perfilLocal.obtenerPerfil() else {
        mostrarAlerta(
         titulo: "Perfil",
         mensaje: "No hay conexión y no hay datos guardados."
        )
        return
    }

    let nombreCompleto = [perfil.nombres, perfil.apellidos]
       .filter { !$0.isEmpty }
       .joined(separator: " ")

    txtNombre.text = nombreCompleto
    txtCorreo.text = perfil.correo
    txtTelefono.text = perfil.telefono

    }


        
    
    //MARK: Guardar datos originales
    
    func guardarDatosOriginales() {
        nombreOriginal = txtNombre.text ?? ""
        correoOriginal = txtCorreo.text ?? ""
        telefonoOriginal = txtTelefono.text ?? ""
    }
    
    
    
    
    @IBAction func btnEditarPerfil(_ sender: UIButton) {
        // La navegación la hace el segue del Storyboard.
    }
    
    
    
    
    @IBAction func btnNotificaciones(_ sender: UIButton) {
       // performSegue(withIdentifier: "irANotificacion", sender: self)
        
        
      
    }
    
    
    
    //MARK: Botón cerrar sesión
    
    @IBAction func btnCerrarSesion(_ sender: UIButton) {
        
        let alerta = UIAlertController(
            title: "Cerrar sesión",
            message: "¿Estás segura de que deseas cerrar sesión?",
            preferredStyle: .alert
            )
        
        alerta.addAction(UIAlertAction(
            title: "Cancelar",
            style: .cancel
        ))
        
        alerta.addAction(UIAlertAction(
            title: "Cerrar sesión",
            style: .destructive
        ) { [weak self] _ in 
        
        AuthService.shared.cerrarSesion()

        let storyboard = UIStoryboard(name: "Entry", bundle: nil)
        let inicio = storyboard.instantiateInitialViewController()

        let escena = UIApplication.shared.connectedScenes.first as? UIWindowScene
        let ventana = escena?.windows.first

        ventana?.rootViewController = inicio
        ventana?.makeKeyAndVisible()
    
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


