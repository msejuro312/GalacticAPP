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

    var plato: Plato?

    override func viewDidLoad() {
        super.viewDidLoad()
        configurarVista()
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(cerrar)
        )
        
        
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

        platoImageView.image = UIImage(systemName: "fork.knife")
        platoImageView.contentMode = .scaleAspectFit
        platoImageView.tintColor = .systemGray
    }
}
