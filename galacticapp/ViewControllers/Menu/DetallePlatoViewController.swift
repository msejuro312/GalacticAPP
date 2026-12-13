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

        detalleStackView.layer.cornerRadius = 16
        detalleStackView.clipsToBounds = true
        detalleStackView.isLayoutMarginsRelativeArrangement = true
        detalleStackView.layoutMargins = UIEdgeInsets(
            top: 16,
            left: 16,
            bottom: 16,
            right: 16
        )
        aplicarEstilo()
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

    private func aplicarEstilo() {
        let verde = UIColor(red: 0.435, green: 0.816, blue: 0.310, alpha: 1)
        let crema = UIColor(red: 0.96, green: 0.98, blue: 0.91, alpha: 1)
        
        detalleStackView.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        detalleStackView.layer.cornerRadius = 20
        detalleStackView.layer.borderWidth = 1
        detalleStackView.layer.borderColor = UIColor.white.withAlphaComponent(0.15).cgColor
        
        platoImageView.backgroundColor = verde.withAlphaComponent(0.14)
        platoImageView.layer.cornerRadius = 14
        platoImageView.clipsToBounds = true
        detalleStackView.setCustomSpacing(16, after: platoImageView)
        
        nombreLabel.textColor = crema
        nombreLabel.font = .systemFont(ofSize: 24, weight: .heavy)
        nombreLabel.numberOfLines = 0
        
        categoriaLabel.textColor = verde
        categoriaLabel.font = .systemFont(ofSize: 12, weight: .heavy)
        
        descripcionLabel.textColor = crema.withAlphaComponent(0.75)
        descripcionLabel.font = .systemFont(ofSize: 15, weight: .regular)
        descripcionLabel.numberOfLines = 0
        
        precioLabel.textColor = verde
        precioLabel.font = .systemFont(ofSize: 26, weight: .heavy)
    }
    
    private func configurarVista() {
        guard let plato else { return }

        title = "Detalle del plato"
        nombreLabel.text = plato.nombre
        categoriaLabel.text = (plato.categoria?.nombre ?? "Sin categorìa").uppercased()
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
            platoImageView.tintColor = UIColor(red: 0.96, green: 0.98, blue: 0.91, alpha: 0.5)
        }
    }
}
