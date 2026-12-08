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
            mostrarAlerta(titulo: "Dato faltante", mensaje: "Ingrese su usuario")
            return
        }
        if clave.isEmpty {
            mostrarAlerta(titulo: "Dato faltante", mensaje: "Ingrese su clave")
            return
        }
        
        sender.isEnabled = false
        indicador.startAnimating()
        
        AuthService.shared.login(login: usuario, clave: clave) { [weak self] resultado in guard let self else { return }
            self.indicador.stopAnimating()
            sender.isEnabled = true
        
            switch resultado {
            case .success:
                self.irAlMenu()
            case .failure(let error):
                self.mostrarAlerta(titulo: "No se pudo ingresar", mensaje: error.localizedDescription)
            }
        }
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
        let storyboard = UIStoryboard(name: "Menu", bundle: nil)
        guard let destino = storyboard.instantiateInitialViewController() else {
            mostrarAlerta(titulo: "Sesión iniciada", mensaje: "El menú aún no esta disponible")
            return
        }
        destino.modalPresentationStyle = .fullScreen
        present(destino, animated: true)
    }
}
