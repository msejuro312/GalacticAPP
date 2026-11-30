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
        platoImageView.contentMode = .scaleAspectFill
        platoImageView.clipsToBounds = true
    }
    
    func configurar(con plato: Plato) {
        nombreLabel.text = plato.nombre
        
        if let precio = plato.precio {
            precioLabel.text = String(format: "S/ %.2f", precio)
        } else {
            precioLabel.text = "S/ -"
        }
        
        platoImageView.image = UIImage(systemName: "fork.knife")
        platoImageView.tintColor = .systemGray
    }
}
