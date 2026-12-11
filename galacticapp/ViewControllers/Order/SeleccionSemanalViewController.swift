import UIKit

final class SeleccionSemanalViewController: UIViewController {

    private let menuService: MenuServicing = RemoteMenuService.shared
    private var seleccion: SeleccionPedido?
    private var dias: [MenuDia] = []

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let headerCard = UIView()
    private let titleLabel = UILabel()
    private let weekLabel = UILabel()
    private let instructionLabel = UILabel()
    private let statusLabel = UILabel()
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let continueButton = UIButton(type: .system)
    private var dayCards: [String: DaySelectionCardView] = [:]

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.96, green: 0.96, blue: 0.96, alpha: 1)
        title = "Armar pedido"
        navigationItem.backButtonTitle = "Selección"
        configurarUI()
        cargarMenu()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        actualizarEstadoContinuar()
        refrescarSeleccionEnTarjetas()
    }

    private func configurarUI() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        view.addSubview(scrollView)

        contentStack.translatesAutoresizingMaskIntoConstraints = false
        contentStack.axis = .vertical
        contentStack.spacing = 16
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

        headerCard.backgroundColor = .white
        headerCard.layer.cornerRadius = 16
        headerCard.layer.borderWidth = 1
        headerCard.layer.borderColor = UIColor.systemGray5.cgColor
        headerCard.translatesAutoresizingMaskIntoConstraints = false

        let headerStack = UIStackView()
        headerStack.axis = .vertical
        headerStack.spacing = 8
        headerStack.translatesAutoresizingMaskIntoConstraints = false
        headerCard.addSubview(headerStack)

        titleLabel.text = "Menú semanal"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 28)
        titleLabel.textColor = UIColor(red: 0.17, green: 0.11, blue: 0.31, alpha: 1)
        titleLabel.numberOfLines = 0

        weekLabel.text = "Cargando semana..."
        weekLabel.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        weekLabel.textColor = .secondaryLabel
        weekLabel.numberOfLines = 0

        instructionLabel.text = "Elige 1 plato por cada día (lunes a viernes). Puedes cambiar tu elección antes de continuar."
        instructionLabel.font = UIFont.systemFont(ofSize: 14)
        instructionLabel.textColor = .secondaryLabel
        instructionLabel.numberOfLines = 0

        statusLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        statusLabel.textColor = UIColor(red: 0.45, green: 0.20, blue: 0.60, alpha: 1)
        statusLabel.numberOfLines = 0
        statusLabel.text = "Seleccionados: 0/5"

        [titleLabel, weekLabel, instructionLabel, statusLabel].forEach { headerStack.addArrangedSubview($0) }
        contentStack.addArrangedSubview(headerCard)

        NSLayoutConstraint.activate([
            headerStack.topAnchor.constraint(equalTo: headerCard.topAnchor, constant: 16),
            headerStack.leadingAnchor.constraint(equalTo: headerCard.leadingAnchor, constant: 16),
            headerStack.trailingAnchor.constraint(equalTo: headerCard.trailingAnchor, constant: -16),
            headerStack.bottomAnchor.constraint(equalTo: headerCard.bottomAnchor, constant: -16)
        ])

        activityIndicator.hidesWhenStopped = true
        activityIndicator.color = UIColor(red: 0.45, green: 0.20, blue: 0.60, alpha: 1)
        contentStack.addArrangedSubview(activityIndicator)

        let retryButton = UIButton(type: .system)
        retryButton.setTitle("Reintentar", for: .normal)
        retryButton.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        retryButton.addTarget(self, action: #selector(reintentarCarga), for: .touchUpInside)
        retryButton.isHidden = true
        retryButton.tag = 999
        contentStack.addArrangedSubview(retryButton)

        continueButton.setTitle("Continuar al resumen", for: .normal)
        continueButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 17)
        continueButton.backgroundColor = UIColor(red: 0.45, green: 0.20, blue: 0.60, alpha: 1)
        continueButton.setTitleColor(.white, for: .normal)
        continueButton.layer.cornerRadius = 12
        continueButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        continueButton.addTarget(self, action: #selector(continuarTapped), for: .touchUpInside)
        contentStack.addArrangedSubview(continueButton)
    }

    private func mostrarRetry(_ mostrar: Bool) {
        if let retry = contentStack.arrangedSubviews.first(where: { $0.tag == 999 }) {
            retry.isHidden = !mostrar
        }
    }

    @objc private func reintentarCarga() {
        cargarMenu()
    }

    private func cargarMenu() {
        activityIndicator.startAnimating()
        mostrarRetry(false)
        weekLabel.text = "Cargando semana..."
        limpiarTarjetas()

        menuService.obtenerMenuActual { [weak self] resultado in
            guard let self = self else { return }
            self.activityIndicator.stopAnimating()

            switch resultado {
            case .success(let menu):
                let dias = (menu.dias ?? []).sorted { ($0.fecha ?? "") < ($1.fecha ?? "") }
                guard !dias.isEmpty else {
                    self.mostrarEstadoVacio("No hay un menú publicado para esta semana.")
                    return
                }
                let seleccionExistente = self.seleccion
                if let actual = seleccionExistente, actual.menu.idMenu == menu.idMenu {
                    self.seleccion = actual
                } else {
                    self.seleccion = SeleccionPedido(menu: menu)
                }
                self.dias = dias
                self.weekLabel.text = self.textoSemana(menu: menu)
                self.statusLabel.textColor = UIColor(red: 0.45, green: 0.20, blue: 0.60, alpha: 1)
                self.renderDias()
                self.actualizarEstadoContinuar()
            case .failure(let error):
                let mensaje = error.localizedDescription
                self.mostrarEstadoVacio(mensaje)
            }
        }
    }

    private func mostrarEstadoVacio(_ mensaje: String) {
        seleccion = nil
        dias = []
        limpiarTarjetas()
        weekLabel.text = "Sin menú disponible"
        statusLabel.text = mensaje
        statusLabel.textColor = .systemRed
        mostrarRetry(true)
        actualizarEstadoContinuar()
    }

    private func limpiarTarjetas() {
        for (_, card) in dayCards {
            contentStack.removeArrangedSubview(card)
            card.removeFromSuperview()
        }
        dayCards.removeAll()
    }

    private func renderDias() {
        limpiarTarjetas()
        let insertIndex = max(0, contentStack.arrangedSubviews.count - 2) // before retry/continue
        for dia in dias {
            let card = DaySelectionCardView()
            card.configurar(dia: dia, seleccionada: seleccion?.seleccion(for: dia)?.plato.idPlato)
            card.onSelect = { [weak self] plato in
                self?.seleccionar(plato: plato, dia: dia)
            }
            dayCards[SeleccionPedido.clave(for: dia) ?? UUID().uuidString] = card
            contentStack.insertArrangedSubview(card, at: min(insertIndex + dayCards.count - 1, contentStack.arrangedSubviews.count - 2))
        }
    }

    private func refrescarSeleccionEnTarjetas() {
        guard let seleccion = seleccion else { return }
        for dia in dias {
            let clave = SeleccionPedido.clave(for: dia) ?? ""
            dayCards[clave]?.actualizarSeleccion(seleccionada: seleccion.seleccion(for: dia)?.plato.idPlato)
        }
    }

    private func seleccionar(plato: Plato, dia: MenuDia) {
        guard var seleccion = seleccion else { return }
        guard plato.activo != false else {
            mostrarAlerta(titulo: "Plato no disponible", mensaje: "Este plato no está disponible para selección.")
            return
        }
        guard seleccion.platoPerteneceADia(plato, dia: dia) else {
            mostrarAlerta(titulo: "Selección no válida", mensaje: "El plato no corresponde a este día.")
            return
        }
        seleccion.seleccionar(plato: plato, para: dia)
        self.seleccion = seleccion
        let clave = SeleccionPedido.clave(for: dia) ?? ""
        dayCards[clave]?.actualizarSeleccion(seleccionada: plato.idPlato)
        actualizarEstadoContinuar()
    }

    private func actualizarEstadoContinuar() {
        let cantidad = seleccion?.cantidadSeleccionada ?? 0
        let total = dias.isEmpty ? 5 : dias.count
        if seleccion != nil {
            statusLabel.text = "Seleccionados: \(cantidad)/\(total)" + (cantidad == total ? " • Listo para continuar" : " • Completa los 5 días")
            statusLabel.textColor = (cantidad == total) ? UIColor.systemGreen : UIColor(red: 0.45, green: 0.20, blue: 0.60, alpha: 1)
        }
        let habilitado = (seleccion?.estaCompleta == true)
        continueButton.isEnabled = habilitado
        continueButton.alpha = habilitado ? 1.0 : 0.55
    }

    @objc private func continuarTapped() {
        guard var seleccion = seleccion else {
            mostrarAlerta(titulo: "Menú no disponible", mensaje: "No hay un menú cargado para realizar el pedido.")
            return
        }
        if let mensaje = seleccion.validarParaPedido() {
            mostrarAlerta(titulo: "Selección incompleta", mensaje: mensaje)
            return
        }
        let storyboard = UIStoryboard(name: "Order", bundle: nil)
        guard let resumenVC = storyboard.instantiateViewController(withIdentifier: "ResumenPedidoViewController") as? ResumenPedidoViewController else {
            mostrarAlerta(titulo: "Error", mensaje: "No se pudo abrir el resumen del pedido.")
            return
        }
        resumenVC.seleccion = seleccion
        navigationController?.pushViewController(resumenVC, animated: true)
    }

    private func textoSemana(menu: MenuSemanal) -> String {
        let inicio = formatearFecha(menu.fechaInicio)
        let fin = formatearFecha(menu.fechaFin)
        if inicio != "-" && fin != "-" {
            return "Semana: \(inicio) al \(fin)"
        }
        return "Semana disponible"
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

private final class DaySelectionCardView: UIView {
    var onSelect: ((Plato) -> Void)?

    private let dayLabel = UILabel()
    private let dateLabel = UILabel()
    private let optionsStack = UIStackView()
    private var optionViews: [Int: OptionPlateView] = [:]
    private var dia: MenuDia?

    override init(frame: CGRect) {
        super.init(frame: frame)
        configurar()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configurar()
    }

    private func configurar() {
        backgroundColor = .white
        layer.cornerRadius = 14
        layer.borderWidth = 1
        layer.borderColor = UIColor.systemGray5.cgColor
        translatesAutoresizingMaskIntoConstraints = false

        dayLabel.font = UIFont.boldSystemFont(ofSize: 17)
        dayLabel.textColor = UIColor(red: 0.17, green: 0.11, blue: 0.31, alpha: 1)

        dateLabel.font = UIFont.systemFont(ofSize: 13)
        dateLabel.textColor = .secondaryLabel

        let header = UIStackView(arrangedSubviews: [dayLabel, dateLabel])
        header.axis = .vertical
        header.spacing = 2

        optionsStack.axis = .vertical
        optionsStack.spacing = 10

        let main = UIStackView(arrangedSubviews: [header, optionsStack])
        main.axis = .vertical
        main.spacing = 12
        main.translatesAutoresizingMaskIntoConstraints = false
        addSubview(main)

        NSLayoutConstraint.activate([
            main.topAnchor.constraint(equalTo: topAnchor, constant: 14),
            main.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            main.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            main.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -14)
        ])
    }

    func configurar(dia: MenuDia, seleccionada: Int?) {
        self.dia = dia
        dayLabel.text = nombreDia(dia.diaSemana)
        dateLabel.text = formatearFecha(dia.fecha)
        optionsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        optionViews.removeAll()

        let opciones = [dia.opcion1, dia.opcion2].compactMap { $0 }
        if opciones.isEmpty {
            let empty = UILabel()
            empty.text = "No hay opciones disponibles para este día."
            empty.font = UIFont.systemFont(ofSize: 14)
            empty.textColor = .secondaryLabel
            empty.numberOfLines = 0
            optionsStack.addArrangedSubview(empty)
            return
        }

        for plato in opciones {
            let option = OptionPlateView()
            option.configurar(plato: plato, seleccionado: seleccionada == plato.idPlato)
            option.onTap = { [weak self] in
                self?.onSelect?(plato)
            }
            optionViews[plato.idPlato] = option
            optionsStack.addArrangedSubview(option)
        }
    }

    func actualizarSeleccion(seleccionada: Int?) {
        for (id, view) in optionViews {
            view.setSeleccionado(seleccionada == id)
        }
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
        guard let fecha = fecha, fecha.count >= 10 else { return "Fecha no disponible" }
        let partes = fecha.prefix(10).split(separator: "-")
        guard partes.count == 3 else { return String(fecha.prefix(10)) }
        return "\(partes[2])/\(partes[1])/\(partes[0])"
    }
}

private final class OptionPlateView: UIView {
    var onTap: (() -> Void)?

    private let nameLabel = UILabel()
    private let descLabel = UILabel()
    private let priceLabel = UILabel()
    private let badgeLabel = UILabel()
    private let container = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configurar()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configurar()
    }

    private func configurar() {
        translatesAutoresizingMaskIntoConstraints = false
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = UIColor(red: 0.98, green: 0.98, blue: 0.99, alpha: 1)
        container.layer.cornerRadius = 12
        container.layer.borderWidth = 1
        container.layer.borderColor = UIColor.systemGray4.cgColor
        addSubview(container)

        nameLabel.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        nameLabel.textColor = .label
        nameLabel.numberOfLines = 0

        descLabel.font = UIFont.systemFont(ofSize: 13)
        descLabel.textColor = .secondaryLabel
        descLabel.numberOfLines = 0

        priceLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        priceLabel.textColor = UIColor(red: 0.45, green: 0.20, blue: 0.60, alpha: 1)

        badgeLabel.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        badgeLabel.textAlignment = .center
        badgeLabel.layer.cornerRadius = 10
        badgeLabel.clipsToBounds = true
        badgeLabel.setContentHuggingPriority(.required, for: .horizontal)
        badgeLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        let textStack = UIStackView(arrangedSubviews: [nameLabel, descLabel, priceLabel])
        textStack.axis = .vertical
        textStack.spacing = 4

        let row = UIStackView(arrangedSubviews: [textStack, badgeLabel])
        row.axis = .horizontal
        row.alignment = .top
        row.spacing = 8
        row.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(row)

        NSLayoutConstraint.activate([
            container.topAnchor.constraint(equalTo: topAnchor),
            container.leadingAnchor.constraint(equalTo: leadingAnchor),
            container.trailingAnchor.constraint(equalTo: trailingAnchor),
            container.bottomAnchor.constraint(equalTo: bottomAnchor),

            row.topAnchor.constraint(equalTo: container.topAnchor, constant: 12),
            row.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            row.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
            row.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12),

            badgeLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 84),
            badgeLabel.heightAnchor.constraint(equalToConstant: 22)
        ])

        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        container.addGestureRecognizer(tap)
        container.isUserInteractionEnabled = true
        isUserInteractionEnabled = true
    }

    func configurar(plato: Plato, seleccionado: Bool) {
        nameLabel.text = plato.nombre
        let descripcion = (plato.descripcion ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        descLabel.text = descripcion.isEmpty ? "Sin descripción disponible." : descripcion
        if let precio = plato.precio {
            priceLabel.text = String(format: "Precio referencial: S/ %.2f", precio)
        } else {
            priceLabel.text = "Precio referencial no disponible"
        }
        let activo = plato.activo != false
        container.alpha = activo ? 1.0 : 0.55
        isUserInteractionEnabled = activo
        setSeleccionado(seleccionado)
        if !activo {
            badgeLabel.text = "No disponible"
            badgeLabel.textColor = .darkGray
            badgeLabel.backgroundColor = UIColor.systemGray4
            container.layer.borderColor = UIColor.systemGray4.cgColor
        }
    }

    func setSeleccionado(_ seleccionado: Bool) {
        if seleccionado {
            container.layer.borderColor = UIColor(red: 0.45, green: 0.20, blue: 0.60, alpha: 1).cgColor
            container.backgroundColor = UIColor(red: 0.95, green: 0.92, blue: 0.98, alpha: 1)
            badgeLabel.text = "Seleccionado"
            badgeLabel.textColor = UIColor(red: 0.45, green: 0.20, blue: 0.60, alpha: 1)
            badgeLabel.backgroundColor = UIColor(red: 0.88, green: 0.80, blue: 0.95, alpha: 1)
        } else {
            container.layer.borderColor = UIColor.systemGray4.cgColor
            container.backgroundColor = UIColor(red: 0.98, green: 0.98, blue: 0.99, alpha: 1)
            badgeLabel.text = "Elegir"
            badgeLabel.textColor = .secondaryLabel
            badgeLabel.backgroundColor = UIColor.systemGray6
        }
    }

    @objc private func handleTap() {
        onTap?()
    }
}
