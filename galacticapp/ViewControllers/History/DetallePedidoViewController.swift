import UIKit

class DetallePedidoViewController: UIViewController {

    var pedido: PedidoLocalEntity?
    
    @IBOutlet weak var imgEstado: UIImageView!
    @IBOutlet weak var lblEstado: UILabel!
    @IBOutlet weak var lblPedido: UILabel!
    @IBOutlet weak var vistaInfo: UIView!
    @IBOutlet weak var lblFecha: UILabel!
    @IBOutlet weak var lblEstadoInfo: UILabel!
    @IBOutlet weak var txtDetalle: UITextView!
    @IBOutlet weak var lblTotal: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        aplicarEstiloTarjeta(vistaInfo)
        aplicarEstiloTarjeta(txtDetalle)
        txtDetalle.textContainerInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        
        imgEstado.layer.cornerRadius = 40
        imgEstado.layer.borderWidth = 2
        imgEstado.clipsToBounds = true
        
        configurarVista()
    }
    
    @IBAction func btnVolver(_ sender: UIButton) {
        dismiss(animated: true)
    }
    
    private func configurarVista() {
        guard let pedido else { return }
        
        let color = colorParaEstado(pedido.estado)
        
        lblPedido.text = "Pedido #\(pedido.id)"
        lblEstado.text = textoParaEstado(pedido.estado).uppercased()
        lblEstado.textColor = color
        imgEstado.image = UIImage(systemName: simboloParaEstado(pedido.estado))
        imgEstado.tintColor = color
        
        lblFecha.text = "Fecha: \(textoFecha(pedido.fecha))"
        lblEstadoInfo.text = "Estado: \(textoParaEstado(pedido.estado))"
        
        txtDetalle.text = textoDetalle(pedido.detalleJSON)
        txtDetalle.textColor = UIColor(red: 0.96, green: 0.98, blue: 0.91, alpha: 1)
        txtDetalle.font = UIFont.systemFont(ofSize: 16)
        
        lblTotal.text = "Total: S/ \(String(format: "%.2f", pedido.total))"
    }
    
    private func aplicarEstiloTarjeta(_ vista: UIView) {
        vista.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        vista.layer.cornerRadius = 16
        vista.layer.borderWidth = 1
        vista.layer.borderColor = UIColor.white.withAlphaComponent(0.15).cgColor
    }
    
    private func textoDetalle(_ json: String) -> String {
        guard let datos = json.data(using: .utf8),
              let items = try? JSONDecoder().decode([ItemPedido].self, from: datos) else {
            return "Sin detalle"
        }
        return items.map {
            let dia = $0.dia.map { "\($0.capitalized) · " } ?? ""
            return "\(dia)\($0.cantidad) x \($0.nombre) · S/ \(String(format: "%.2f", $0.subtotal))"
        }.joined(separator: "\n")
    }
    
    private func textoParaEstado(_ estado: String) -> String {
        switch estado.uppercased() {
        case "PENDIENTE":
            return "Pendiente"
        case "CONFIRMADO":
            return "Confirmado"
        case "EN_PREPARACION":
            return "En preparación"
        case "EN_RUTA":
            return "En ruta"
        case "ENTREGADO":
            return "Entregado"
        case "CANCELADO":
            return "Cancelado"
        default:
            return estado
        }
    }
    
    private func textoFecha(_ fecha: Date) -> String {
        let formato = DateFormatter()
        formato.dateFormat = "dd/MM/yyyy"
        return formato.string(from: fecha)
    }
    
    private func colorParaEstado(_ estado: String) -> UIColor {
        switch estado.uppercased() {
        case "PENDIENTE":
            return .systemOrange
        case "CONFIRMADO":
            return .systemBlue
        case "EN_PREPARACION":
            return .systemYellow
        case "EN_RUTA":
            return .systemTeal
        case "ENTREGADO":
            return .systemGreen
        case "CANCELADO":
            return .systemRed
        default:
            return .systemGray
        }
    }
    
    private func simboloParaEstado(_ estado: String) -> String {
        switch estado.uppercased() {
        case "PENDIENTE":
            return "clock.fill"
        case "CONFIRMADO":
            return "checkmark.seal.fill"
        case "EN_PREPARACION":
            return "flame.fill"
        case "EN_RUTA":
            return "bicycle"
        case "ENTREGADO":
            return "checkmark.circle.fill"
        case "CANCELADO":
            return "xmark.circle.fill"
        default:
            return "questionmark.circle.fill"
        }
    }
}

struct ItemPedido: Codable {
    let dia: String?
    let cantidad: Int
    let nombre: String
    let subtotal: Double
}
