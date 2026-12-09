import UIKit

final class MenuSemanalViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!

    private let menuService: MenuServicing = MockMenuService()
    private var dias: [MenuDia] = []

    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let estadoLabel = UILabel()
    private var botonPedido: UIButton?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Menú semanal"
        configurarTabla()
        configurarEstados()
        configurarAccesoPedido()
        cargarMenu()
    }

    private func configurarTabla() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.rowHeight = 190
    }

    private func configurarEstados() {
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.hidesWhenStopped = true
        view.addSubview(activityIndicator)

        estadoLabel.translatesAutoresizingMaskIntoConstraints = false
        estadoLabel.textAlignment = .center
        estadoLabel.numberOfLines = 0
        estadoLabel.textColor = .secondaryLabel
        estadoLabel.isHidden = true
        view.addSubview(estadoLabel)

        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            estadoLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            estadoLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            estadoLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 24),
            estadoLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -24)
        ])
    }

    private func configurarAccesoPedido() {
        if navigationController != nil {
            navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Armar pedido",
                                                                style: .done,
                                                                target: self,
                                                                action: #selector(abrirModuloPedido))
            return
        }

        let boton = UIButton(type: .system)
        boton.translatesAutoresizingMaskIntoConstraints = false
        boton.setTitle("ARMAR MI PEDIDO", for: .normal)
        boton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        boton.setTitleColor(.white, for: .normal)
        boton.backgroundColor = UIColor(red: 0.45, green: 0.20, blue: 0.60, alpha: 1)
        boton.layer.cornerRadius = 12
        boton.addTarget(self, action: #selector(abrirModuloPedido), for: .touchUpInside)
        view.addSubview(boton)

        NSLayoutConstraint.activate([
            boton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            boton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            boton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            boton.heightAnchor.constraint(equalToConstant: 48)
        ])

        tableView.contentInset.bottom = 76
        tableView.verticalScrollIndicatorInsets.bottom = 76
        botonPedido = boton
    }

    @objc private func abrirModuloPedido() {
        let storyboard = UIStoryboard(name: "Order", bundle: nil)
        guard let destino = storyboard.instantiateInitialViewController() else {
            let alerta = UIAlertController(title: "Módulo no disponible",
                                          message: "No se pudo abrir el módulo de pedidos.",
                                          preferredStyle: .alert)
            alerta.addAction(UIAlertAction(title: "Aceptar", style: .default))
            present(alerta, animated: true)
            return
        }
        destino.modalPresentationStyle = .fullScreen
        present(destino, animated: true)
    }

    private func cargarMenu() {
        activityIndicator.startAnimating()
        estadoLabel.isHidden = true

        menuService.obtenerMenuActual { [weak self] resultado in
            DispatchQueue.main.async {
                guard let self else { return }

                self.activityIndicator.stopAnimating()

                switch resultado {
                case .success(let menu):
                    self.dias = menu.dias ?? []
                    self.tableView.reloadData()
                    self.mostrarEstadoVacioSiHaceFalta()

                case .failure(let error):
                    self.dias = []
                    self.tableView.reloadData()
                    self.estadoLabel.text = error.localizedDescription
                    self.estadoLabel.isHidden = false
                }
            }
        }
    }

    private func mostrarEstadoVacioSiHaceFalta() {
        if dias.isEmpty {
            estadoLabel.text = "No hay menú disponible para esta semana."
            estadoLabel.isHidden = false
        } else {
            estadoLabel.isHidden = true
        }
    }
}

extension MenuSemanalViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        dias.count
    }

    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: MenuDiaTableViewCell.reuseIdentifier,
            for: indexPath
        ) as? MenuDiaTableViewCell else {
            return UITableViewCell()
        }

        let dia = dias[indexPath.row]
        cell.configurar(con: dia)
        cell.onPlatoSeleccionado = { plato in
            print("Plato seleccionado: \(plato.nombre)")
        }

        return cell
    }
}
