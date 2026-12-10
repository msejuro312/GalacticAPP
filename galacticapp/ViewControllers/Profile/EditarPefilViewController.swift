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
        PerfilService.shared.obtenerPerfil { [weak self] resultado in 
        guard let self, case .success(let perfil) = resultado else { 
             return
        }
        
        self.txtNombres.text = perfil.usuario?.nombres
        self.Apellidos.text = perfil.usuario?.apellidos
        self.txtCorreo.text = perfil.usuario?.email
        self.txtTelefono.text = perfil.telefono 
        self.txtDireccion.text = perfil.direccion
        self.txtReferencia.text = perfil.referencia
        self.txtZona.text = perfil.zona?.nombre
        
        
      
        } 
        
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

        let zonaTexto = (txtZona.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

        RegistroService.shared.listarZonas { [weak self] resultado in 
           guard let self else { return }

           switch resultado {

           case .failure(let error):
                self.mostrarAlerta(
                    titulo: "Error",
                    mensaje: error.localizedDescription
                    )

           case .success(let zonas):
              guard let zona = zonas.first(where: {
              $0.nombre.caseInsensitiveCompare(zonaTexto) == .orderedSame

              }) else {
                self.mostrarAlerta(titulo: "Validación",
                mensaje: "La zona no existe. Ingresa una zona válida."
                )

                return

              }    

              self.guardarPerfil(idZona: zona.idZona)
            
          
            
           }  

        }
    } 

        private func guardarPerfil(idZona: Int) {
         PerfilService.shared.actualizarPerfil(
         nombres: txtNombres.text ?? "",
         apellidos: Apellidos.text ?? "",
         email: txtCorreo.text ?? "",
         telefono: (txtTelefono.text ?? "").filter { $0.isNumber },
         direccion: txtDireccion.text ?? "",
         referencia: txtReferencia.text ?? "",
         idZona: idZona
         ) { [weak self] resultado in 
            guard let self else { return }

            switch resultado {
            case .success:
              self.mostrarAlerta(
                 titulo: "Perfil guardado",
                 mensaje: "Tus datos fueron guardados correctamente."

              ) {
                self.navigationController?.popViewController(animated: true)
              }  

              case .failure(let error):
                  self.mostrarAlerta(titulo: "Error", mensaje: error.localizedDescription)


            }
       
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



