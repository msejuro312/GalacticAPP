//
//  PerfilViewController.swift
//  galacticapp
//
//  Created by Manuel on 25/11/26.
//

import UIKit
import PhotosUI

class PerfilViewController: UIViewController, PHPickerViewControllerDelegate {

    @IBOutlet weak var imgPerfil: UIImageView!
    @IBOutlet weak var lblNombreCompleto: UILabel!
    @IBOutlet weak var lblCorreoGrande: UILabel!
    @IBOutlet weak var lblDireccionValor: UILabel!
    @IBOutlet weak var lblZonaValor: UILabel!
    @IBOutlet weak var lblTelefonoValor: UILabel!
    @IBOutlet weak var btnEditar: UIButton!
    @IBOutlet weak var btnNotificaciones: UIButton!
    @IBOutlet weak var btnCerrar: UIButton!

    private let perfilRepo = PerfilLocalRepository()

    override func viewDidLoad() {
        super.viewDidLoad()
        configurarImagenPerfil()
        cargarImagenPerfilLocal()
        estilizarBotones()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        cargarPerfil()

        PerfilService.shared.obtener { [weak self] resultado in
            if case .success(let perfil) = resultado {
                PerfilService.shared.guardarLocal(perfil)
                self?.cargarPerfil()
            }
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    func configurarImagenPerfil() {
        imgPerfil.image = UIImage(systemName: "person.crop.circle.fill")
        imgPerfil.tintColor = UIColor(red: 0.96, green: 0.98, blue: 0.91, alpha: 0.8)
        imgPerfil.contentMode = .scaleAspectFit
        imgPerfil.layer.cornerRadius = imgPerfil.bounds.width / 2
        imgPerfil.clipsToBounds = true
    }
    
    private func obtenerUsuarioActual() -> String? {
        return KeychainHelper.shared.leer("login")
    }

    @IBAction func btnCambiarFoto(_ sender: UIButton) {
        var configuracion = PHPickerConfiguration()
        configuracion.filter = .images
        configuracion.selectionLimit = 1

        let selector = PHPickerViewController(configuration: configuracion)
        selector.delegate = self

        present(selector, animated: true)
    }
   
    
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {

        picker.dismiss(animated: true)

        guard let resultado = results.first,
              resultado.itemProvider.canLoadObject(ofClass: UIImage.self) else {
                return
              }

        resultado.itemProvider.loadObject(ofClass: UIImage.self) { [weak self] imagen, error in
        guard let imagen = imagen as? UIImage else { return }

        DispatchQueue.main.async {
            self?.imgPerfil.image = imagen
            self?.guardarImagenPerfilLocal(imagen)


        }
    }
}

    private func guardarImagenPerfilLocal(_ imagen: UIImage) {
        
        guard let datos = imagen.jpegData(compressionQuality: 0.8),
        let usuario = obtenerUsuarioActual() else {
            return
        }
        
        let nombreArchivo = usuario
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "@", with: "_")
            .replacingOccurrences(of: ".", with: "_")
        
        let ruta = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0].appendingPathComponent("fotoPerfil_\(nombreArchivo).jpg")

        do {
            try datos.write(to: ruta)
        } catch {
            print("Error al guardar la foto: \(error)")
        }
    }

    private func cargarImagenPerfilLocal() {
        
        //Limpiar siempre la imagen anterior
        imgPerfil.image = UIImage(systemName: "person.crop.circle.fill")
        
        guard let usuario = obtenerUsuarioActual() else {
            return
        }
        
        let nombreArchivo = usuario
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "@", with: "_")
            .replacingOccurrences(of: ".", with: "_")
        
        
        let ruta = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0].appendingPathComponent("fotoPerfil_\(nombreArchivo).jpg")

        if let imagen = UIImage(contentsOfFile: ruta.path) {
            imgPerfil.image = imagen
        }
    }

    func cargarPerfil() {
        guard let perfil = perfilRepo.obtenerPerfil() else {
            lblNombreCompleto.text = "Sin datos"
            lblCorreoGrande.text = "-"
            lblDireccionValor.text = "-"
            lblZonaValor.text = "-"
            lblTelefonoValor.text = "-"
            return
        }

        let nombre = "\(perfil.nombres) \(perfil.apellidos)".trimmingCharacters(in: .whitespaces)

        lblNombreCompleto.text = nombre.isEmpty ? "-" : nombre
        lblCorreoGrande.text = valor(perfil.correo)
        lblDireccionValor.text = valor(perfil.direccion)
        lblZonaValor.text = valor(perfil.zona)
        lblTelefonoValor.text = valor(perfil.telefono)
    }

    func valor(_ texto: String?) -> String {
        guard let t = texto, !t.isEmpty else { return "-" }
        return t
    }

    @IBAction func btnEditarPefil(_ sender: UIButton) {
    }

    @IBAction func btnNotificaciones(_ sender: UIButton) {
    }


    @IBAction func btnCerrarSesion(_ sender: UIButton) {
        let alerta = UIAlertController(
            title: "Cerrar sesión", message: "¿Estás seguro de que deseas cerrar sesión?", preferredStyle: .alert)

        alerta.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        alerta.addAction(UIAlertAction(title: "Cerrar sesión", style: .destructive) { [weak self] _ in
            self?.cerrarSesion()
        })

        present(alerta, animated: true)
    }

    func estilizarBotones() {
        let verde = UIColor(red: 0.435, green: 0.816, blue: 0.310, alpha: 1)
        let crema = UIColor(red: 0.96, green: 0.98, blue: 0.91, alpha: 1)
        let rojo = UIColor(red: 1.0, green: 0.541, blue: 0.541, alpha: 1)
        let morado = UIColor(red: 0.12, green: 0.043, blue: 0.169, alpha: 1)

        btnEditar.configuration?.baseBackgroundColor = verde
        btnEditar.configuration?.baseForegroundColor = morado

        btnNotificaciones.configuration?.baseBackgroundColor = crema

        btnCerrar.configuration?.baseBackgroundColor = rojo
        btnCerrar.configuration?.baseForegroundColor = morado


    }

    func cerrarSesion() {
        AuthService.shared.cerrarSesion()
        perfilRepo.eliminarPerfil()

        guard let window = view.window,
              let inicio = UIStoryboard(name: "Entry", bundle: nil).instantiateInitialViewController() else { return }

        window.rootViewController = inicio
        UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: nil)
    }
}
