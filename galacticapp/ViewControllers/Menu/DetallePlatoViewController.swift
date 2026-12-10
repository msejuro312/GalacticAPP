//
//  DetallePlatoViewController.swift
//  galacticapp
//
//  Created by Manuel on 25/11/26.
//

import UIKit

final class DetallePlatoViewController: UIViewController {

    @IBOutlet weak var platoImageView: UIImageView!
    @IBOutlet weak var nombreLabel: UILabel!
    @IBOutlet weak var categoriaLabel: UILabel!
    @IBOutlet weak var descripcionLabel: UILabel!
    @IBOutlet weak var precioLabel: UILabel!
    @IBOutlet weak var detalleStackView: UIStackView!

    var plato: Plato?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "BrandPurple")

        detalleStackView.backgroundColor = UIColor(named: "BrandSurface")
        detalleStackView.layer.cornerRadius = 16
        detalleStackView.clipsToBounds = true
        detalleStackView.isLayoutMarginsRelativeArrangement = true
        detalleStackView.layoutMargins = UIEdgeInsets(
            top: 16,
            left: 16,
            bottom: 16,
            right: 16
        )

        precioLabel.textColor = UIColor(named: "BrandGreen")
        configurarVista()
        
        let cerrar = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(cerrar)
        )
        cerrar.tintColor = .white
        navigationItem.rightBarButtonItem = cerrar
        
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.standardAppearance.titleTextAttributes = [
            .foregroundColor: UIColor.white
        ]
        navigationController?.navigationBar.scrollEdgeAppearance?.titleTextAttributes = [
            .foregroundColor: UIColor.white
        ]
        
        
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    }
    
    
    @objc private func cerrar() {
        dismiss(animated: true)
    }

    private func configurarVista() {
        guard let plato else { return }

        title = "Detalle del plato"
        nombreLabel.text = plato.nombre
        categoriaLabel.text = plato.categoria?.nombre ?? "Sin categoría"
        descripcionLabel.text = plato.descripcion ?? "Sin descripción disponible"

        if let precio = plato.precio {
            precioLabel.text = String(format: "S/ %.2f", precio)
        } else {
            precioLabel.text = "S/ -"
        }

        let nombreImagen = String(format: "plato-%02d", plato.idPlato)

        if let imagen = UIImage(named: nombreImagen) {
            platoImageView.image = imagen
            platoImageView.contentMode = .scaleAspectFit
            platoImageView.tintColor = nil
        } else {
            platoImageView.image = UIImage(systemName: "fork.knife")
            platoImageView.contentMode = .scaleAspectFit
            platoImageView.tintColor = .systemGray
        }
    }
}
