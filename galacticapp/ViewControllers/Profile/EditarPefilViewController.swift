//
//  EditarPefilViewController.swift
//  galacticapp
//
//  Created by XCODE on 7/12/26.
//

import UIKit

class EditarPefilViewController: UIViewController, UIPickerViewDataSource, UIPickerViewDelegate {
    
    @IBOutlet weak var txtNombres: UITextField!
    @IBOutlet weak var Apellidos: UITextField!
    @IBOutlet weak var txtCorreo: UITextField!
    @IBOutlet weak var txtTelefono: UITextField!
    @IBOutlet weak var txtDireccion: UITextField!
    @IBOutlet weak var txtReferencia: UITextField!
    @IBOutlet weak var txtZona: UITextField!
    @IBOutlet weak var btnGuardar: UIButton!
    @IBOutlet weak var btnCancelarEdicion: UIButton!
    
    private let pickerZonas = UIPickerView()
    private var zonas: [Zona] = []
    private var zonaSeleccionada: Zona?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        configurarPantalla()
        cargarDatosPerfil()
        configurarPickerZonas()
        cargarZonas()
    }
    
    func colorearPlaceholders() {
        let color = UIColor(red: 0.96, green: 0.98, blue: 0.91, alpha: 0.5)
        let campos: [UITextField] = [txtNombres, Apellidos, txtCorreo, txtTelefono, txtDireccion, txtReferencia, txtZona]
        for campo in campos {
            campo.attributedPlaceholder = NSAttributedString(string: campo.placeholder ?? "", attributes: [.foregroundColor: color])
        }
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
        
        let verde = UIColor(red: 0.435, green: 0.816, blue: 0.310, alpha: 1)
        let crema = UIColor(red: 0.96, green: 0.98, blue: 0.91, alpha: 1)
        let morada = UIColor(red: 0.12, green: 0.043, blue: 0.169, alpha: 1)
        btnGuardar.configuration?.baseBackgroundColor = verde
        btnGuardar.configuration?.baseForegroundColor = morada
        btnCancelarEdicion.configuration?.baseBackgroundColor = UIColor.white.withAlphaComponent(0.1)
        btnCancelarEdicion.configuration?.baseForegroundColor = crema
        
        txtCorreo.isEnabled = false
        txtCorreo.alpha = 0.6
    }
    
    //cargar datos del perfil
    func cargarDatosPerfil() {
        guard let p = PerfilLocalRepository().obtenerPerfil() else { return }
        txtNombres.text = p.nombres
        Apellidos.text = p.apellidos
        txtCorreo.text = p.correo
        txtTelefono.text = p.telefono
        txtDireccion.text = p.direccion
        txtReferencia.text = p.referencia
        txtZona.text = p.zona
    }
    
    //MARK: - Zonas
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
                self.pickerZonas.reloadAllComponents()
                
                if let actual = self.txtZona.text,
                   let fila = zonas.firstIndex(where: { $0.nombre == actual }) {
                    self.zonaSeleccionada = zonas[fila]
                    self.pickerZonas.selectRow(fila, inComponent: 0, animated: false)
                }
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
    
    //Validar datos
    func validarDatos() -> Bool {
        
        let nombres = txtNombres.text ?? ""
        let apellidos = Apellidos.text ?? ""
        let correo = txtCorreo.text ?? ""
        let telefono = txtTelefono.text ?? ""
        let direccion = txtDireccion.text ?? ""
        let zona = txtZona.text ?? ""
        
        guard !nombres.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            mostrarAlerta(titulo: "Validación", mensaje: "Ingrese sus nombres")
            return false
        }
        
        guard !apellidos.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            mostrarAlerta(titulo: "Validación", mensaje: "Ingrese sus apellidos")
            return false
        }
        
        let correoLimpio = correo.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard let posicionArroba = correoLimpio.firstIndex(of: "@"),
              let posicionPunto = correoLimpio.lastIndex(of: "."),
              correoLimpio.contains("@"),
              correoLimpio.contains("."),
              posicionArroba < posicionPunto else {
        
            mostrarAlerta(titulo: "Validación",mensaje: "Ingrese un correo válido")
            return false
        }
        
        let telefonoLimpio = telefono.filter { $0.isNumber}
        guard telefonoLimpio.count == 9 else {
            mostrarAlerta(titulo: "Validación", mensaje: "Ingrese un teléfono válido de 9 dígitos")
            return false
        }
            
        guard !direccion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            mostrarAlerta(titulo: "Validación", mensaje: "Ingrese su dirección")
            return false
        }
        
        guard !zona.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            mostrarAlerta(titulo: "Validación", mensaje: "Ingrese su zona")
            return false
        }
        return true
    }
        
    @IBAction func btnGuardarCambios(_ sender: UIButton) {
        guard validarDatos() else { return }
        
        guard let zona = zonaSeleccionada else {
            mostrarAlerta(titulo: "Validación", mensaje: "Seleccione su zona")
            return
        }
        
        sender.isEnabled = false
        
        PerfilService.shared.actualizar(
            nombres: txtNombres.text ?? "",
            apellidos: Apellidos.text ?? "",
            correo: txtCorreo.text ?? "",
            telefono: txtTelefono.text ?? "",
            direccion: txtDireccion.text ?? "",
            referencia: txtReferencia.text ?? "",
            idZona: zona.idZona) { [weak self] resultado in
                guard let self else { return }
                sender.isEnabled = true
                
                switch resultado {
                case .success(let perfil):
                    PerfilService.shared.guardarLocal(perfil)
                    self.mostrarAlerta(titulo: "Perfil guardado", mensaje: "Tus datos fueron guardados correctamente.") {
                        self.navigationController?.popViewController(animated: true)
                    }
                case .failure(let error):
                    self.mostrarAlerta(titulo: "No se pudo guardar", mensaje: error.localizedDescription)
                }
            }
    }
    
    @IBAction func btnCancelar(_ sender: UIButton) {
       navigationController?.popViewController(animated: true)
    }
    
    //MARK: Mostrar alerta
    
    func mostrarAlerta(titulo: String, mensaje: String, alAceptar:(() -> Void)? = nil) {
        let alerta = UIAlertController(title: titulo, message: mensaje, preferredStyle: .alert)
        alerta.addAction(UIAlertAction(title: "Aceptar", style: .default) {
            _ in alAceptar?()
        })
        present(alerta, animated: true)
    }
}
