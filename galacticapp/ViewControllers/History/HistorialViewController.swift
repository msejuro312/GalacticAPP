import UIKit

class HistorialViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    @IBOutlet weak var lblResumen: UILabel!
    @IBOutlet weak var segFiltro: UISegmentedControl!
    @IBOutlet weak var tblPedidos: UITableView!
    @IBOutlet weak var lblVacio: UILabel!
    
    private var pedidos: [PedidoLocalEntity] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tblPedidos.delegate = self
        tblPedidos.dataSource = self
        tblPedidos.backgroundColor = .clear
        tblPedidos.separatorStyle = .none
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        cargarPedidos()
        sincronizarConServidor()
    }
    
    @IBAction func cambiarFiltro(_ sender: UISegmentedControl) {
        cargarPedidos()
    }
    
    private func sincronizarConServidor() {
        PedidoService.shared.sincronizarHistorial { [weak self] resultado in
            guard let self else { return }
            switch resultado {
            case .success:
                self.cargarPedidos()
            case .failure(let error):
                self.mostrarAlerta(titulo: "No se pudo actualizar", mensaje: error.localizedDescription)
            }}
    }
    
    private func cargarPedidos() {
        let todos = PedidoLocalRepository.shared.listar()
        
        switch segFiltro.selectedSegmentIndex {
        case 1:
            let pendientes = ["PENDIENTE", "CONFIRMADO", "EN_PREPARACION", "EN_RUTA"]
            pedidos = todos.filter { pendientes.contains($0.estado.uppercased()) }
        case 2:
            pedidos = todos.filter { $0.estado.uppercased() == "ENTREGADO" }
        default:
            pedidos = todos
        }
        
        lblResumen.text = "\(pedidos.count) pedidos"
        lblVacio.isHidden = !pedidos.isEmpty
        tblPedidos.reloadData()
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return pedidos.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "PedidoCell", for: indexPath)
        let pedido = pedidos[indexPath.row]
        
        cell.textLabel?.text = "Pedido #\(pedido.id)"
        cell.detailTextLabel?.text = "\(textoFecha(pedido.fecha)) · S/ \(String(format: "%.2f", pedido.total)) · \(textoParaEstado(pedido.estado))"
        cell.imageView?.image = UIImage(systemName: simboloParaEstado(pedido.estado))
        cell.imageView?.tintColor = colorParaEstado(pedido.estado)
        cell.accessoryType = .disclosureIndicator
        
        cell.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        cell.textLabel?.textColor = UIColor(red: 0.96, green: 0.98, blue: 0.91, alpha: 1)
        cell.detailTextLabel?.textColor = UIColor(red: 0.96, green: 0.98, blue: 0.91, alpha: 0.7)
        cell.selectionStyle = .none
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let pedido = pedidos[indexPath.row]
        performSegue(withIdentifier: "mostrarDetallePedido", sender: pedido)
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "mostrarDetallePedido",
           let destino = segue.destination as? DetallePedidoViewController,
           let pedido = sender as? PedidoLocalEntity {
            destino.pedido = pedido
            destino.hidesBottomBarWhenPushed = true
        }
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let eliminar = UIContextualAction(style: .destructive, title: "Eliminar") { [weak self] _, _, completionHandler in
            guard let self else {
                completionHandler(false)
                return
            }
            let pedido = self.pedidos[indexPath.row]
            PedidoLocalRepository.shared.eliminar(pedido)
            self.cargarPedidos()
            completionHandler(true)
        }
        return UISwipeActionsConfiguration(actions: [eliminar])
    }
    
    private func mostrarAlerta(titulo: String, mensaje: String) {
        let alerta = UIAlertController(title: titulo, message: mensaje, preferredStyle: .alert)
        alerta.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alerta, animated: true)
    }
    
    private func textoFecha(_ fecha: Date) -> String {
        let formato = DateFormatter()
        formato.dateFormat = "dd/MM/yyyy"
        return formato.string(from: fecha)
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
