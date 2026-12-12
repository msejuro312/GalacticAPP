import UIKit

class RegistroViewController: UIViewController, UIPickerViewDataSource, UIPickerViewDelegate {

    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var txtNombres: UITextField!
    @IBOutlet weak var txtApellidos: UITextField!
    @IBOutlet weak var txtUsuario: UITextField!
    @IBOutlet weak var txtCorreo: UITextField!
    @IBOutlet weak var txtClave: UITextField!
    @IBOutlet weak var txtConfirmarClave: UITextField!
    @IBOutlet weak var txtTelefono: UITextField!
    @IBOutlet weak var txtDireccion: UITextField!
    @IBOutlet weak var txtReferencia: UITextField!
    @IBOutlet weak var txtZona: UITextField!
    @IBOutlet weak var indicador: UIActivityIndicatorView!
    
    private let pickerZonas = UIPickerView()
    private var zonas: [Zona] = []
    private var zonaSeleccionada: Zona?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        txtClave.isSecureTextEntry = true
        txtConfirmarClave.isSecureTextEntry = true
        txtUsuario.autocapitalizationType = .none
        txtUsuario.autocorrectionType = .no
        txtCorreo.autocapitalizationType = .none
        txtCorreo.autocorrectionType = .no
        txtCorreo.keyboardType = .emailAddress
        txtTelefono.keyboardType = .numberPad
        indicador.hidesWhenStopped = true
        indicador.stopAnimating()
        scrollView.keyboardDismissMode = .onDrag
        
        configurarPickerZonas()
        cargarZonas()
        
        NotificationCenter.default.addObserver(self, selector: #selector(tecladoCambio(_:)), name: UIResponder.keyboardWillChangeFrameNotification, object: nil)

    }
    
    @IBAction func btnCrearCuenta(_ sender: UIButton) {
        view.endEditing(true)
        
        let nombres = texto(txtNombres)
        let apellidos = texto(txtApellidos)
        let usuario = texto(txtUsuario)
        let correo = texto(txtCorreo)
        let clave = txtClave.text ?? ""
        let confirmar = txtConfirmarClave.text ?? ""
        let telefono = texto(txtTelefono)
        let direccion = texto(txtDireccion)
        let referencia = texto(txtReferencia)
        
        if nombres.isEmpty {
            mostrarAlerta(titulo: "Dato faltante", mensaje: "Ingrese sus nombres")
            return
        }
        
        if apellidos.isEmpty {
            mostrarAlerta(titulo: "Dato faltante", mensaje: "Ingrese sus apellidos")
            return
        }
        
        if usuario.isEmpty {
            mostrarAlerta(titulo: "Dato faltante", mensaje: "Ingrese un usuario")
            return
        }
        
        if !esUsuarioValido(usuario) {
            mostrarAlerta(titulo: "Dato incorrecto", mensaje: "El usuario debe tener de 4 a 30 caracteres (letras, numeros, punto, guion)")
            return
        }
        
        if correo.isEmpty {
            mostrarAlerta(titulo: "Dato faltante", mensaje: "Ingrese su correo")
            return
        }
        
        if !esCorreoValido(correo) {
            mostrarAlerta(titulo: "Dato incorrecto", mensaje: "Ingrese un correo válido")
            return
        }
        
        if clave.count < 6 {
            mostrarAlerta(titulo: "Dato incorrecto", mensaje: "La clave debe tener al menos 6 caracteres")
            return
        }
        
        if clave != confirmar {
            mostrarAlerta(titulo: "Dato incorrecto", mensaje: "Las claves no coinciden")
            return
        }
        
        if telefono.count != 9 || Int(telefono) == nil {
            mostrarAlerta(titulo: "Dato incorrecto", mensaje: "El teléfono debe tener 9 dígitos")
            return
        }
        
        if direccion.isEmpty {
            mostrarAlerta(titulo: "Dato faltante", mensaje: "Ingrese su dirección")
            return
        }
        
        guard let zona = zonaSeleccionada else {
            mostrarAlerta(titulo: "Dato faltante", mensaje: "Seleccione su zona")
            return
        }
        
        sender.isEnabled = false
        indicador.startAnimating()
        
        RegistroService.shared.registrar(nombres: nombres, apellidos: apellidos, login: usuario, clave: clave, email: correo, telefono: telefono, direccion: direccion, referencia: referencia, idZona: zona.idZona) { [weak self] resultado in
            guard let self else { return }
            self.indicador.stopAnimating()
            sender.isEnabled = true
            
            switch resultado {
            case .success:
                FirebaseAuthService.shared.registrar(correo: correo, clave: clave, usuario: usuario) { [weak self] resultadoFirebase in
                    guard let self else { return }
                    FirebaseAuthService.shared.cerrarSesion()
                    
                    var mensaje = "Ya puedes ingresar con tu usuario o correo y tu clave"
                    if case .failure = resultadoFirebase {
                        mensaje = "Tu cuenta se creó, pero no se pudo vincular con Firebase. Ingresa con tu usuario y clave"
                    }
                    
                    let alerta = UIAlertController(title: "Cuenta creada", message: mensaje, preferredStyle: .alert)
                    alerta.addAction(UIAlertAction(title: "Aceptar", style: .default) {
                        _ in self.dismiss(animated: true)
                    })
                    self.present(alerta, animated: true)
                }
            case .failure(let error):
                self.mostrarAlerta(titulo: "No se pudo registrar", mensaje: error.localizedDescription)
            }
        }
    }
    
    @IBAction func btnCancelar(_ sender: UIButton) {
        dismiss(animated: true)
    }
    
    // MARK: - Zonas
    
    private func configurarPickerZonas() {
        pickerZonas.dataSource = self
        pickerZonas.delegate = self
        txtZona.inputView = pickerZonas
        
        let barra = UIToolbar()
        barra.sizeToFit()
        let espacio = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let listo = UIBarButtonItem(title: "Listo", style: .plain, target: self, action: #selector(cerrarPicker))
        barra.items = [espacio, listo]
        txtZona.inputAccessoryView = barra
    }
    
    @objc private func cerrarPicker() {
        if zonaSeleccionada == nil, !zonas.isEmpty {
            seleccionarZona(en: pickerZonas.selectedRow(inComponent: 0))
        }
        txtZona.resignFirstResponder()
    }
    
    private func cargarZonas() {
        RegistroService.shared.listarZonas { [weak self] resultado in
            guard let self else { return }
            switch resultado {
            case .success(let zonas):
                self.zonas = zonas
                self .pickerZonas.reloadAllComponents()
            case .failure(let error):
                self.mostrarAlerta(titulo: "No se pudieron cargar las zonas", mensaje: error.localizedDescription)
            }
        }
    }
    
    private func seleccionarZona(en fila: Int) {
        guard fila >= 0, fila < zonas.count else { return }
        zonaSeleccionada = zonas[fila]
        txtZona.text = zonas[fila].nombre
    }
    
    // MARK: - Teclado
    
    @objc private func tecladoCambio(_ notificacion: Notification) {
        guard let valor = notificacion.userInfo?[UIResponder .keyboardFrameEndUserInfoKey] as? NSValue else { return }
        let frame = view.convert(valor.cgRectValue, from: nil)
        let altura = max(0, view.bounds.maxY - frame.minY)
        scrollView.contentInset.bottom = altura
        scrollView.verticalScrollIndicatorInsets.bottom = altura
    }
    
    // MARK: - Auxiliares
    
    private func texto(_ campo: UITextField) -> String {
        return campo.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }
    
    private func esUsuarioValido(_ usuario: String) -> Bool {
        return usuario.range(of: "^[A-Za-z0-9._-]{4,30}$", options: .regularExpression) != nil
    }
    
    private func esCorreoValido(_ correo: String) -> Bool {
        return correo.range(of: "^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", options: .regularExpression) != nil
    }
    
    private func mostrarAlerta(titulo: String, mensaje: String) {
        let alerta = UIAlertController(title: titulo, message: mensaje, preferredStyle: .alert)
        alerta.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alerta, animated: true)
    }
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return zonas.count
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return zonas[row].nombre
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        seleccionarZona(en: row)
    }
}

