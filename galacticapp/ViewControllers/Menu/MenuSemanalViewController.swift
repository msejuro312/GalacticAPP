//
//  MenuSemanalViewController.swift
//  galacticapp
//
//  Created by Manuel on 25/11/26.
//

import UIKit

final class MenuSemanalViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!

    private let menuService: MenuServicing = RemoteMenuService.shared
    private var dias: [MenuDia] = []

    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let estadoLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Menú semanal"
        configurarTabla()
        configurarEstados()
        cargarMenu()
        
        navigationItem.title = ""
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.standardAppearance.titleTextAttributes = [
            .foregroundColor: UIColor.white
        ]
        navigationController?.navigationBar.scrollEdgeAppearance?.titleTextAttributes = [
            .foregroundColor: UIColor.white
        ]
        
        configurarBotonPedido()
        
        
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    }

    private func configurarTabla() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.backgroundColor = .clear
        tableView.backgroundView = nil
        tableView.isOpaque = false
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

    private func cargarMenu() {
        activityIndicator.startAnimating()
        estadoLabel.isHidden = true

        menuService.obtenerMenuActual { [weak self] resultado in
            DispatchQueue.main.async {
                guard let self else { return }

                self.activityIndicator.stopAnimating()

                switch resultado {
                case .success(let menu):
                    self.guardarMenuEnCache(menu)
                    self.dias = menu.dias ?? []
                    self.tableView.reloadData()
                    self.mostrarEstadoVacioSiHaceFalta()

                case .failure(let error):
                    self.dias = []
                    self.tableView.reloadData()
                    if !self.cargarMenuDesdeCache() {
                        self.estadoLabel.text = error.localizedDescription
                        self.estadoLabel.isHidden = false
                    }
                }
            }
        }
        
    }
    
    
    private func guardarMenuEnCache(_ menu: MenuSemanal) {
        guard let datos = try? JSONEncoder().encode(menu),
              let json = String(data: datos, encoding: .utf8) else {
            return
        }

        let semana = menu.fechaInicio ?? "actual"
        MenuCacheRepository.shared.guardar(semana: semana, json: json)
    }

    @discardableResult
    private func cargarMenuDesdeCache() -> Bool {
        guard let cache = MenuCacheRepository.shared.obtenerUltimo(),
              let datos = cache.json.data(using: .utf8),
              let menu = try? JSONDecoder().decode(MenuSemanal.self, from: datos) else {
            return false
        }

        dias = menu.dias ?? []
        tableView.reloadData()
        estadoLabel.text = "Mostrando el último menú guardado sin conexión."
        estadoLabel.isHidden = false
        return true
    }

    private func mostrarEstadoVacioSiHaceFalta() {
        if dias.isEmpty {
            estadoLabel.text = "No hay menú disponible para esta semana."
            estadoLabel.isHidden = false
        } else {
            estadoLabel.isHidden = true
        }
    }
    
    private func configurarBotonPedido() {
        let item = UIBarButtonItem(
            title: "Armar pedido",
            style: .done,
            target: self,
            action: #selector(armarPedidoTapped)
        )
        item.tintColor = .white
        navigationItem.rightBarButtonItem = item
    }

    @objc private func armarPedidoTapped() {
        let storyboard = UIStoryboard(name: "Order", bundle: nil)
        guard let nav = storyboard.instantiateInitialViewController() as? UINavigationController else {
            return
        }

        nav.modalPresentationStyle = .fullScreen
        nav.viewControllers.first?.navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(cerrarPedido)
        )

        present(nav, animated: true)
    }

    @objc private func cerrarPedido() {
        dismiss(animated: true)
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
        cell.onPlatoSeleccionado = { [weak self] plato in
            self?.mostrarDetalle(plato)
        }

        return cell
    }
    
    private func mostrarDetalle(_ plato: Plato) {
        let storyboard = UIStoryboard(name: "Menu", bundle: nil)

        guard let detalle = storyboard.instantiateViewController(
            withIdentifier: "DetallePlatoViewController"
        ) as? DetallePlatoViewController else {
            return
        }

        detalle.plato = plato

        let navegacion = UINavigationController(rootViewController: detalle)
        navegacion.modalPresentationStyle = .pageSheet
        present(navegacion, animated: true)
    }
}
