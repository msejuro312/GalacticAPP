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
        let verde = UIColor(red: 0.435, green: 0.816, blue: 0.310, alpha: 1)
        let crema = UIColor(red: 0.96, green: 0.98, blue: 0.91, alpha: 1)

        selectionStyle = .none
        
        cardView.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        cardView.layer.cornerRadius = 20
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = UIColor.white.withAlphaComponent(0.15).cgColor
        cardView.layer.shadowOpacity = 0
        cardView.layer.masksToBounds = true
        
        dayLabel.textColor = verde
        dayLabel.font = .systemFont(ofSize: 15, weight: .heavy)
        dateLabel.textColor = crema.withAlphaComponent(0.6)
        dateLabel.font = .systemFont(ofSize: 13, weight: .regular)
        
        platosCollectionView.dataSource = self
        platosCollectionView.delegate = self
        platosCollectionView.showsHorizontalScrollIndicator = false

        if let layout = platosCollectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.estimatedItemSize = .zero
            layout.itemSize = CGSize(width: 140, height: 100)
            layout.minimumInteritemSpacing = 12
            layout.minimumLineSpacing = 12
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

extension MenuDiaTableViewCell: UICollectionViewDataSource, UICollectionViewDelegate {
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
                                        
extension MenuDiaTableViewCell: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let espacio: CGFloat = 12
        let ancho = max(100, floor((collectionView.bounds.width - espacio) / 2))
        return CGSize(width: ancho, height: 150)
    }
}
