//
//  OpcionPlatoCollectionViewCell.swift
//  galacticapp
//
//  Created by Manuel on 25/11/26.
//

import UIKit

final class OpcionPlatoCollectionViewCell: UICollectionViewCell {
    static let reuseIdentifier = "OpcionPlatoCell"
    
    @IBOutlet weak var platoImageView: UIImageView!
    @IBOutlet weak var nombreLabel: UILabel!
    @IBOutlet weak var precioLabel: UILabel!
    
    override func awakeFromNib(){
        super.awakeFromNib()
        platoImageView.contentMode = .scaleAspectFit
        platoImageView.clipsToBounds = true
    }
    
    func configurar(con plato: Plato) {
        nombreLabel.text = plato.nombre
        
        if let precio = plato.precio {
            precioLabel.text = String(format: "S/ %.2f", precio)
        } else {
            precioLabel.text = "S/ -"
        }
        
        let nombreImagen = String(format: "plato-%02d", plato.idPlato)

        if let imagen = UIImage(named: nombreImagen) {
            platoImageView.image = imagen
            platoImageView.contentMode = .scaleAspectFill
            platoImageView.tintColor = nil
        } else {
            platoImageView.image = UIImage(systemName: "fork.knife")
            platoImageView.contentMode = .scaleAspectFit
            platoImageView.tintColor = .systemGray
        }
    }
}
