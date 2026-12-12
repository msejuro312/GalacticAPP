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
        
        let verde = UIColor(red: 0.435, green: 0.816, blue: 0.310, alpha: 1)
        let crema = UIColor(red: 0.96, green: 0.98, blue: 0.91, alpha: 1)
        
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        
        platoImageView.backgroundColor = verde.withAlphaComponent(0.14)
        platoImageView.layer.cornerRadius = 12
        platoImageView.contentMode = .scaleAspectFit
        platoImageView.clipsToBounds = true
        
        nombreLabel.textColor = crema
        nombreLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        nombreLabel.numberOfLines = 2
        
        precioLabel.textColor = verde
        precioLabel.font = .systemFont(ofSize: 15, weight: .bold)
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
            platoImageView.tintColor = UIColor(red: 0.96, green: 0.98, blue: 0.91, alpha: 0.5)
        }
    }
}
