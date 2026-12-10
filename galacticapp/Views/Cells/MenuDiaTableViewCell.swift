//
//  MenuDiaTableViewCell.swift
//  galacticapp
//
//  Created by Manuel on 25/11/26.
//

import UIKit

final class MenuDiaTableViewCell:
    UITableViewCell {
    static let reuseIdentifier = "MenuDiaCell"
    
    @IBOutlet weak var dayLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var platosCollectionView: UICollectionView!
    @IBOutlet weak var cardView: UIView!
    
    var onPlatoSeleccionado: ((Plato) -> Void)?
    
    private var platos: [Plato] = []
    
    override func awakeFromNib() {
        super.awakeFromNib()

        backgroundColor = .clear
        contentView.backgroundColor = .clear
        cardView.backgroundColor = UIColor(named: "BrandSurface")
        cardView.layer.cornerRadius = 16
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.12
        cardView.layer.shadowRadius = 8
        cardView.layer.shadowOffset = CGSize(width: 0, height: 4)
        cardView.layer.masksToBounds = false

        platosCollectionView.dataSource = self
        platosCollectionView.delegate = self
        platosCollectionView.showsHorizontalScrollIndicator = false

        if let layout = platosCollectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.estimatedItemSize = .zero
            layout.itemSize = CGSize(width: 140, height: 100)
        }
    }
    
    func configurar(con dia: MenuDia) {
        dayLabel.text = dia.diaSemana ?? ""
        dateLabel.text = Self.formatearFecha(dia.fecha)
        platos = [dia.opcion1, dia.opcion2].compactMap{ $0}
        platosCollectionView.reloadData()
    }
    
    private static func formatearFecha(_ fecha: String?) -> String {
        guard let fecha else { return "-"}
        
        let partes = fecha.prefix(10).split( separator: "-")
        
        guard partes.count == 3 else { return fecha}
        
        return "\(partes[2])/\(partes[1])/\(partes[0])"
    }
}

extension MenuDiaTableViewCell:
                                    UICollectionViewDataSource,
                                    UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        platos.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: OpcionPlatoCollectionViewCell.reuseIdentifier, for: indexPath) as? OpcionPlatoCollectionViewCell else {
            return UICollectionViewCell()
        }
        
        cell.configurar(con: platos[indexPath.item])
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        onPlatoSeleccionado?(platos[indexPath.item])
        
    }
}
                                        
