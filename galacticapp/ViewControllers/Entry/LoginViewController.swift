import UIKit

class LoginViewController: UIViewController {
    
    @IBOutlet weak var txtUsuario: UITextField!
    @IBOutlet weak var txtClave: UITextField!
    @IBOutlet weak var indicador: UIActivityIndicatorView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        txtClave.isSecureTextEntry = true
        txtUsuario.autocapitalizationType = .none
        txtUsuario.autocorrectionType = .no
        indicador.hidesWhenStopped = true
        indicador.stopAnimating()
    }
    
    @IBAction func btnIngresar(_ sender: UIButton) {
        view.endEditing(true)
        
        let usuario = txtUsuario.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let clave = txtClave.text ?? ""
        
        if usuario.isEmpty {
            mostrarAlerta(titulo: "Dato faltante", mensaje: "Ingrese su usuario o correo")
            return
        }
        
        if clave.isEmpty {
            mostrarAlerta(titulo: "Dato faltante", mensaje: "Ingrese su clave")
            return
        }
        
        sender.isEnabled = false
        indicador.startAnimating()
        
        if usuario.contains("@") {
            ingresarConFireBase(correo: usuario, clave: clave, boton: sender)
        } else {
            ingresarConBackend(login: usuario, clave: clave, boton: sender)
        }
    }
    
    private func ingresarConFireBase(correo: String, clave: String, boton: UIButton) {
        FirebaseAuthService.shared.iniciarSesion(correo: correo, clave: clave) { [weak self] resultado in
            guard let self else { return }
            switch resultado {
            case .success(let login):
                if login.isEmpty {
                    self.terminarCarga(boton)
                    FirebaseAuthService.shared.cerrarSesion()
                    self.mostrarAlerta(titulo: "No se pudo ingresar", mensaje: "Esta cuenta no tiene un usuario vinculado")
                    return
                }
                self.ingresarConBackend(login: login, clave: clave, boton: boton)
            case .failure(let error):
                self.terminarCarga(boton)
                self.mostrarAlerta(titulo: "No se pudo ingresar", mensaje:
                                    FirebaseAuthService.shared.mensajeError(error))
            }
        }
    }
    
    private func ingresarConBackend(login: String, clave: String, boton: UIButton) {
        AuthService.shared.login(login: login, clave: clave) { [weak self] resultado in
            guard let self else { return }
            self.terminarCarga(boton)
            
            switch resultado {
            case .success:
                self.irAlMenu()
            case .failure(let error):
                FirebaseAuthService.shared.cerrarSesion()
                self.mostrarAlerta(titulo: "No se pudo ingresar", mensaje: error.localizedDescription)
            }
        }
    }
    
    private func terminarCarga(_ boton: UIButton) {
        indicador.stopAnimating()
        boton.isEnabled = true
    }
    
    @IBAction func btnRegistrate(_ sender: UIButton) {
        performSegue(withIdentifier: "irARegistro", sender: nil)
    }
    
    private func mostrarAlerta(titulo: String, mensaje: String) {
        let alerta = UIAlertController(title: titulo, message: mensaje, preferredStyle: .alert)
        alerta.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alerta, animated: true)
    }

    private func irAlMenu() {
        let tabBar = MainTabBarController()
        tabBar.modalPresentationStyle = .fullScreen
        present(tabBar, animated: true)
    }
}
