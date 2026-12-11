import UIKit

final class ResumenPedidoViewController: UIViewController {

    var seleccion: SeleccionPedido?

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let weekLabel = UILabel()
    private let infoLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.96, green: 0.96, blue: 0.96, alpha: 1)
        title = "Resumen del pedido"
        navigationItem.backButtonTitle = "Resumen"
        configurarUI()
        renderResumen()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        renderResumen()
    }

    private func configurarUI() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        view.addSubview(scrollView)

        contentStack.translatesAutoresizingMaskIntoConstraints = false
        contentStack.axis = .vertical
        contentStack.spacing = 14
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 16),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -16),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24),
            contentStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -32)
        ])

        let header = cardView()
        let title = UILabel()
        title.text = "Revisa tu pedido semanal"
        title.font = UIFont.boldSystemFont(ofSize: 24)
        title.textColor = UIColor(red: 0.17, green: 0.11, blue: 0.31, alpha: 1)
        title.numberOfLines = 0

        weekLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        weekLabel.textColor = .secondaryLabel
        weekLabel.numberOfLines = 0

        infoLabel.font = UIFont.systemFont(ofSize: 14)
        infoLabel.textColor = .secondaryLabel
        infoLabel.numberOfLines = 0
        infoLabel.text = "El total final y el costo de delivery serán calculados por el servidor al registrar el pedido."

        let headerStack = UIStackView(arrangedSubviews: [title, weekLabel, infoLabel])
        headerStack.axis = .vertical
        headerStack.spacing = 8
        headerStack.translatesAutoresizingMaskIntoConstraints = false
        header.addSubview(headerStack)
        NSLayoutConstraint.activate([
            headerStack.topAnchor.constraint(equalTo: header.topAnchor, constant: 16),
            headerStack.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 16),
            headerStack.trailingAnchor.constraint(equalTo: header.trailingAnchor, constant: -16),
            headerStack.bottomAnchor.constraint(equalTo: header.bottomAnchor, constant: -16)
        ])
        contentStack.addArrangedSubview(header)

        let buttonsStack = UIStackView()
        buttonsStack.axis = .vertical
        buttonsStack.spacing = 10

        let editButton = UIButton(type: .system)
        editButton.setTitle("Modificar selección", for: .normal)
        editButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        editButton.setTitleColor(UIColor(red: 0.45, green: 0.20, blue: 0.60, alpha: 1), for: .normal)
        editButton.backgroundColor = .white
        editButton.layer.cornerRadius = 12
        editButton.layer.borderWidth = 1
        editButton.layer.borderColor = UIColor(red: 0.45, green: 0.20, blue: 0.60, alpha: 0.35).cgColor
        editButton.heightAnchor.constraint(equalToConstant: 48).isActive = true
        editButton.addTarget(self, action: #selector(volverASeleccion), for: .touchUpInside)

        let continueButton = UIButton(type: .system)
        continueButton.setTitle("Continuar a dirección", for: .normal)
        continueButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 17)
        continueButton.setTitleColor(.white, for: .normal)
        continueButton.backgroundColor = UIColor(red: 0.45, green: 0.20, blue: 0.60, alpha: 1)
        continueButton.layer.cornerRadius = 12
        continueButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        continueButton.addTarget(self, action: #selector(continuarDireccion), for: .touchUpInside)

        buttonsStack.addArrangedSubview(editButton)
        buttonsStack.addArrangedSubview(continueButton)
        contentStack.addArrangedSubview(buttonsStack)
    }

    private func renderResumen() {
        let arranged = contentStack.arrangedSubviews
        if arranged.count > 2 {
            for view in arranged[1..<(arranged.count - 1)] {
                contentStack.removeArrangedSubview(view)
                view.removeFromSuperview()
            }
        }

        guard let seleccion = seleccion else {
            weekLabel.text = "No hay una selección disponible."
            let empty = cardView()
            let label = UILabel()
            label.text = "Vuelve a la pantalla anterior y selecciona tus platos."
            label.numberOfLines = 0
            label.textColor = .secondaryLabel
            label.font = UIFont.systemFont(ofSize: 15)
            label.translatesAutoresizingMaskIntoConstraints = false
            empty.addSubview(label)
            NSLayoutConstraint.activate([
                label.topAnchor.constraint(equalTo: empty.topAnchor, constant: 16),
                label.leadingAnchor.constraint(equalTo: empty.leadingAnchor, constant: 16),
                label.trailingAnchor.constraint(equalTo: empty.trailingAnchor, constant: -16),
                label.bottomAnchor.constraint(equalTo: empty.bottomAnchor, constant: -16)
            ])
            contentStack.insertArrangedSubview(empty, at: 1)
            return
        }

        weekLabel.text = textoSemana(menu: seleccion.menu)

        let items = seleccion.seleccionesOrdenadas
        if items.isEmpty {
            let empty = cardView()
            let label = UILabel()
            label.text = "Aún no hay platos seleccionados."
            label.numberOfLines = 0
            label.textColor = .secondaryLabel
            label.font = UIFont.systemFont(ofSize: 15)
            label.translatesAutoresizingMaskIntoConstraints = false
            empty.addSubview(label)
            NSLayoutConstraint.activate([
                label.topAnchor.constraint(equalTo: empty.topAnchor, constant: 16),
                label.leadingAnchor.constraint(equalTo: empty.leadingAnchor, constant: 16),
                label.trailingAnchor.constraint(equalTo: empty.trailingAnchor, constant: -16),
                label.bottomAnchor.constraint(equalTo: empty.bottomAnchor, constant: -16)
            ])
            contentStack.insertArrangedSubview(empty, at: 1)
            return
        }

        var insertIndex = 1
        for item in items {
            let card = cardView()
            let day = UILabel()
            day.text = "\(nombreDia(item.menuDia.diaSemana)) • \(formatearFecha(item.menuDia.fecha))"
            day.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
            day.textColor = UIColor(red: 0.45, green: 0.20, blue: 0.60, alpha: 1)
            day.numberOfLines = 0

            let name = UILabel()
            name.text = item.plato.nombre
            name.font = UIFont.boldSystemFont(ofSize: 17)
            name.textColor = .label
            name.numberOfLines = 0

            let desc = UILabel()
            let textoDesc = (item.plato.descripcion ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            desc.text = textoDesc.isEmpty ? "Sin descripción disponible." : textoDesc
            desc.font = UIFont.systemFont(ofSize: 14)
            desc.textColor = .secondaryLabel
            desc.numberOfLines = 0

            let price = UILabel()
            if let valor = item.plato.precio {
                price.text = String(format: "Precio referencial: S/ %.2f", valor)
            } else {
                price.text = "Precio referencial no disponible"
            }
            price.font = UIFont.systemFont(ofSize: 13, weight: .medium)
            price.textColor = .darkGray

            let stack = UIStackView(arrangedSubviews: [day, name, desc, price])
            stack.axis = .vertical
            stack.spacing = 6
            stack.translatesAutoresizingMaskIntoConstraints = false
            card.addSubview(stack)
            NSLayoutConstraint.activate([
                stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),
                stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
                stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
                stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -14)
            ])
            contentStack.insertArrangedSubview(card, at: insertIndex)
            insertIndex += 1
        }
    }

    @objc private func volverASeleccion() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func continuarDireccion() {
        guard let seleccion = seleccion else {
            mostrarAlerta(titulo: "Pedido incompleto", mensaje: "No se encontró la selección del pedido.")
            return
        }
        if let mensaje = seleccion.validarParaPedido() {
            mostrarAlerta(titulo: "Pedido incompleto", mensaje: mensaje)
            return
        }
        let storyboard = UIStoryboard(name: "Order", bundle: nil)
        guard let direccionVC = storyboard.instantiateViewController(withIdentifier: "DireccionViewController") as? DireccionViewController else {
            mostrarAlerta(titulo: "Error", mensaje: "No se pudo abrir la pantalla de dirección.")
            return
        }
        direccionVC.seleccion = seleccion
        navigationController?.pushViewController(direccionVC, animated: true)
    }

    private func cardView() -> UIView {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 14
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.systemGray5.cgColor
        return view
    }

    private func textoSemana(menu: MenuSemanal) -> String {
        let inicio = formatearFecha(menu.fechaInicio)
        let fin = formatearFecha(menu.fechaFin)
        if inicio != "-" && fin != "-" {
            return "Semana: \(inicio) al \(fin)"
        }
        return "Semana del menú seleccionado"
    }

    private func nombreDia(_ valor: String?) -> String {
        guard let valor = valor, !valor.isEmpty else { return "Día" }
        let upper = valor.uppercased()
        let mapa: [String: String] = [
            "LUNES": "Lunes",
            "MARTES": "Martes",
            "MIERCOLES": "Miércoles",
            "MIÉRCOLES": "Miércoles",
            "JUEVES": "Jueves",
            "VIERNES": "Viernes",
            "SABADO": "Sábado",
            "SÁBADO": "Sábado",
            "DOMINGO": "Domingo"
        ]
        return mapa[upper] ?? valor.capitalized
    }

    private func formatearFecha(_ fecha: String?) -> String {
        guard let fecha = fecha, fecha.count >= 10 else { return "-" }
        let partes = fecha.prefix(10).split(separator: "-")
        guard partes.count == 3 else { return String(fecha.prefix(10)) }
        return "\(partes[2])/\(partes[1])/\(partes[0])"
    }

    private func mostrarAlerta(titulo: String, mensaje: String) {
        let alerta = UIAlertController(title: titulo, message: mensaje, preferredStyle: .alert)
        alerta.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alerta, animated: true)
    }
}
