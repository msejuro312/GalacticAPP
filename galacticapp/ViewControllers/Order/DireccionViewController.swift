import UIKit

final class DireccionViewController: UIViewController, UIPickerViewDataSource, UIPickerViewDelegate, UITextFieldDelegate, UITextViewDelegate {

    var seleccion: SeleccionPedido?

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let direccionField = UITextField()
    private let zonaField = UITextField()
    private let horarioField = UITextField()
    private let metodoPagoControl = UISegmentedControl(items: MetodoPago.allCases.map { $0.titulo })
    private let observacionesTextView = UITextView()
    private let observacionesPlaceholder = UILabel()
    private let contadorLabel = UILabel()
    private let confirmarButton = UIButton(type: .system)
    private let loadingIndicator = UIActivityIndicatorView(style: .medium)
    private let zonasStatusLabel = UILabel()
    private let recargarZonasButton = UIButton(type: .system)

    private let zonaPicker = UIPickerView()
    private var zonas: [Zona] = []
    private var zonaSeleccionada: Zona?
    private var enviandoPedido = false

    private let maxCaracteresDireccion = 255
    private let maxCaracteresHorario = 255
    private let maxCaracteresObservaciones = 255

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.96, green: 0.96, blue: 0.96, alpha: 1)
        title = "Entrega y pago"
        configurarUI()
        configurarTeclado()
        cargarZonas()
        actualizarBoton()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func configurarUI() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        scrollView.keyboardDismissMode = .interactive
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
        let titleLabel = UILabel()
        titleLabel.text = "Datos de entrega"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 24)
        titleLabel.textColor = UIColor(red: 0.17, green: 0.11, blue: 0.31, alpha: 1)
        titleLabel.numberOfLines = 0

        let subtitle = UILabel()
        subtitle.text = "Completa la información para registrar tu pedido. El total y el delivery los calcula el servidor al confirmar."
        subtitle.font = UIFont.systemFont(ofSize: 14)
        subtitle.textColor = .secondaryLabel
        subtitle.numberOfLines = 0

        let headerStack = UIStackView(arrangedSubviews: [titleLabel, subtitle])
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

        let form = cardView()
        let formStack = UIStackView()
        formStack.axis = .vertical
        formStack.spacing = 12
        formStack.translatesAutoresizingMaskIntoConstraints = false
        form.addSubview(formStack)
        NSLayoutConstraint.activate([
            formStack.topAnchor.constraint(equalTo: form.topAnchor, constant: 16),
            formStack.leadingAnchor.constraint(equalTo: form.leadingAnchor, constant: 16),
            formStack.trailingAnchor.constraint(equalTo: form.trailingAnchor, constant: -16),
            formStack.bottomAnchor.constraint(equalTo: form.bottomAnchor, constant: -16)
        ])

        configurarTextField(direccionField, placeholder: "Ej. Av. Siempre Viva 123, Dpto. 402")
        direccionField.autocapitalizationType = .words
        direccionField.returnKeyType = .next
        direccionField.delegate = self

        configurarPickerZona()
        configurarTextField(horarioField, placeholder: "Ej. 12:00 - 13:00")
        horarioField.autocapitalizationType = .none
        horarioField.returnKeyType = .done
        horarioField.delegate = self

        metodoPagoControl.selectedSegmentIndex = 0
        metodoPagoControl.selectedSegmentTintColor = UIColor(red: 0.45, green: 0.20, blue: 0.60, alpha: 1)
        let normalAttrs: [NSAttributedString.Key: Any] = [.foregroundColor: UIColor.darkGray, .font: UIFont.systemFont(ofSize: 14, weight: .medium)]
        let selectedAttrs: [NSAttributedString.Key: Any] = [.foregroundColor: UIColor.white, .font: UIFont.systemFont(ofSize: 14, weight: .semibold)]
        metodoPagoControl.setTitleTextAttributes(normalAttrs, for: .normal)
        metodoPagoControl.setTitleTextAttributes(selectedAttrs, for: .selected)

        observacionesTextView.font = UIFont.systemFont(ofSize: 15)
        observacionesTextView.textColor = .label
        observacionesTextView.backgroundColor = UIColor.systemGray6
        observacionesTextView.layer.cornerRadius = 10
        observacionesTextView.layer.borderWidth = 1
        observacionesTextView.layer.borderColor = UIColor.systemGray4.cgColor
        observacionesTextView.textContainerInset = UIEdgeInsets(top: 10, left: 8, bottom: 10, right: 8)
        observacionesTextView.heightAnchor.constraint(equalToConstant: 96).isActive = true
        observacionesTextView.delegate = self

        observacionesPlaceholder.text = "Ej. Dejar en portería, tocar timbre, sin cebolla..."
        observacionesPlaceholder.font = UIFont.systemFont(ofSize: 15)
        observacionesPlaceholder.textColor = .placeholderText
        observacionesPlaceholder.translatesAutoresizingMaskIntoConstraints = false
        observacionesTextView.addSubview(observacionesPlaceholder)
        NSLayoutConstraint.activate([
            observacionesPlaceholder.topAnchor.constraint(equalTo: observacionesTextView.topAnchor, constant: 10),
            observacionesPlaceholder.leadingAnchor.constraint(equalTo: observacionesTextView.leadingAnchor, constant: 13),
            observacionesPlaceholder.trailingAnchor.constraint(equalTo: observacionesTextView.trailingAnchor, constant: -13)
        ])

        contadorLabel.font = UIFont.systemFont(ofSize: 12)
        contadorLabel.textColor = .secondaryLabel
        contadorLabel.textAlignment = .right
        contadorLabel.text = "0/\(maxCaracteresObservaciones)"

        zonasStatusLabel.font = UIFont.systemFont(ofSize: 13)
        zonasStatusLabel.textColor = .secondaryLabel
        zonasStatusLabel.numberOfLines = 0
        zonasStatusLabel.text = "Cargando zonas..."

        recargarZonasButton.setTitle("Reintentar cargar zonas", for: .normal)
        recargarZonasButton.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        recargarZonasButton.addTarget(self, action: #selector(recargarZonas), for: .touchUpInside)
        recargarZonasButton.isHidden = true
        recargarZonasButton.contentHorizontalAlignment = .left

        formStack.addArrangedSubview(campoTitulo("Dirección de entrega *"))
        formStack.addArrangedSubview(direccionField)
        formStack.addArrangedSubview(campoTitulo("Zona de entrega *"))
        formStack.addArrangedSubview(zonaField)
        formStack.addArrangedSubview(zonasStatusLabel)
        formStack.addArrangedSubview(recargarZonasButton)
        formStack.addArrangedSubview(campoTitulo("Horario de entrega *"))
        formStack.addArrangedSubview(horarioField)
        formStack.addArrangedSubview(notaLabel("Ingresa un horario en formato de rango. Ejemplo: 12:00 - 13:00"))
        formStack.addArrangedSubview(campoTitulo("Método de pago *"))
        formStack.addArrangedSubview(metodoPagoControl)
        formStack.addArrangedSubview(campoTitulo("Observaciones (opcional)"))
        formStack.addArrangedSubview(observacionesTextView)
        formStack.addArrangedSubview(contadorLabel)
        contentStack.addArrangedSubview(form)

        let actionCard = cardView()
        let actionStack = UIStackView()
        actionStack.axis = .vertical
        actionStack.spacing = 10
        actionStack.translatesAutoresizingMaskIntoConstraints = false
        actionCard.addSubview(actionStack)
        NSLayoutConstraint.activate([
            actionStack.topAnchor.constraint(equalTo: actionCard.topAnchor, constant: 16),
            actionStack.leadingAnchor.constraint(equalTo: actionCard.leadingAnchor, constant: 16),
            actionStack.trailingAnchor.constraint(equalTo: actionCard.trailingAnchor, constant: -16),
            actionStack.bottomAnchor.constraint(equalTo: actionCard.bottomAnchor, constant: -16)
        ])

        let resumenLabel = UILabel()
        resumenLabel.text = resumenSeleccionTexto()
        resumenLabel.font = UIFont.systemFont(ofSize: 13)
        resumenLabel.textColor = .secondaryLabel
        resumenLabel.numberOfLines = 0

        confirmarButton.setTitle("CONFIRMAR PEDIDO", for: .normal)
        confirmarButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 17)
        confirmarButton.backgroundColor = UIColor(red: 0.45, green: 0.20, blue: 0.60, alpha: 1)
        confirmarButton.setTitleColor(.white, for: .normal)
        confirmarButton.layer.cornerRadius = 12
        confirmarButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        confirmarButton.addTarget(self, action: #selector(confirmarPedido), for: .touchUpInside)

        loadingIndicator.hidesWhenStopped = true
        loadingIndicator.color = UIColor(red: 0.45, green: 0.20, blue: 0.60, alpha: 1)

        actionStack.addArrangedSubview(resumenLabel)
        actionStack.addArrangedSubview(confirmarButton)
        actionStack.addArrangedSubview(loadingIndicator)
        contentStack.addArrangedSubview(actionCard)
    }

    private func configurarPickerZona() {
        zonaPicker.dataSource = self
        zonaPicker.delegate = self
        zonaField.inputView = zonaPicker
        zonaField.delegate = self
        zonaField.tintColor = .clear

        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let flex = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let cancelar = UIBarButtonItem(title: "Cancelar", style: .plain, target: self, action: #selector(cerrarPickerZona))
        let listo = UIBarButtonItem(title: "Listo", style: .done, target: self, action: #selector(confirmarPickerZona))
        toolbar.items = [cancelar, flex, listo]
        zonaField.inputAccessoryView = toolbar
        horarioField.inputAccessoryView = toolbarAccesoriaSimple()
    }

    private func toolbarAccesoriaSimple() -> UIToolbar {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let flex = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let listo = UIBarButtonItem(title: "Listo", style: .done, target: self, action: #selector(cerrarTeclado))
        toolbar.items = [flex, listo]
        return toolbar
    }

    private func configurarTextField(_ field: UITextField, placeholder: String) {
        field.placeholder = placeholder
        field.font = UIFont.systemFont(ofSize: 15)
        field.textColor = .label
        field.backgroundColor = UIColor.systemGray6
        field.layer.cornerRadius = 10
        field.layer.borderWidth = 1
        field.layer.borderColor = UIColor.systemGray4.cgColor
        field.heightAnchor.constraint(equalToConstant: 46).isActive = true
        field.setLeftPaddingPoints(12)
        field.setRightPaddingPoints(12)
    }

    private func configurarTeclado() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(cerrarTeclado))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)

        NotificationCenter.default.addObserver(self, selector: #selector(tecladoCambiara(_:)), name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(tecladoOcultara(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    @objc private func tecladoCambiara(_ notification: Notification) {
        guard let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let local = view.convert(frame, from: nil)
        let overlap = max(0, view.bounds.maxY - local.origin.y - view.safeAreaInsets.bottom)
        scrollView.contentInset.bottom = overlap + 16
        scrollView.verticalScrollIndicatorInsets.bottom = overlap + 16
    }

    @objc private func tecladoOcultara(_ notification: Notification) {
        scrollView.contentInset.bottom = 0
        scrollView.verticalScrollIndicatorInsets.bottom = 0
    }

    @objc private func cerrarTeclado() {
        view.endEditing(true)
    }

    @objc private func cerrarPickerZona() {
        zonaField.resignFirstResponder()
    }

    @objc private func confirmarPickerZona() {
        if zonaSeleccionada == nil, !zonas.isEmpty {
            let row = max(0, zonaPicker.selectedRow(inComponent: 0))
            seleccionarZona(en: row)
        }
        zonaField.resignFirstResponder()
    }

    @objc private func recargarZonas() {
        cargarZonas()
    }

    private func cargarZonas() {
        zonasStatusLabel.text = "Cargando zonas..."
        zonasStatusLabel.textColor = .secondaryLabel
        recargarZonasButton.isHidden = true
        zonaField.isEnabled = false

        PedidoService.shared.listarZonasActivas { [weak self] resultado in
            guard let self = self else { return }
            self.zonaField.isEnabled = true
            switch resultado {
            case .success(let zonas):
                self.zonas = zonas
                self.zonaPicker.reloadAllComponents()
                if zonas.isEmpty {
                    self.zonaSeleccionada = nil
                    self.zonaField.text = ""
                    self.zonasStatusLabel.text = "No hay zonas disponibles en este momento."
                    self.zonasStatusLabel.textColor = .systemOrange
                    self.recargarZonasButton.isHidden = false
                } else {
                    self.zonasStatusLabel.text = "Selecciona la zona donde se entregará tu pedido."
                    self.zonasStatusLabel.textColor = .secondaryLabel
                    if let actual = self.zonaSeleccionada,
                       let idx = zonas.firstIndex(where: { $0.idZona == actual.idZona }) {
                        self.zonaPicker.selectRow(idx, inComponent: 0, animated: false)
                        self.seleccionarZona(en: idx)
                    }
                }
            case .failure(let error):
                self.zonas = []
                self.zonaSeleccionada = nil
                self.zonaField.text = ""
                self.zonasStatusLabel.text = error.localizedDescription
                self.zonasStatusLabel.textColor = .systemRed
                self.recargarZonasButton.isHidden = false
            }
            self.actualizarBoton()
        }
    }

    private func seleccionarZona(en fila: Int) {
        guard fila >= 0, fila < zonas.count else { return }
        let zona = zonas[fila]
        zonaSeleccionada = zona
        zonaField.text = zona.nombre
    }

    @objc private func confirmarPedido() {
        view.endEditing(true)
        guard !enviandoPedido else { return }

        guard AuthService.shared.haySesion else {
            mostrarAlerta(titulo: "Sesión requerida", mensaje: "Tu sesión no está activa. Inicia sesión nuevamente para continuar.")
            return
        }

        guard let seleccion = seleccion else {
            mostrarAlerta(titulo: "Pedido incompleto", mensaje: "No se encontró la selección del pedido. Vuelve al menú semanal e inténtalo nuevamente.")
            return
        }

        if let mensaje = seleccion.validarParaPedido() {
            mostrarAlerta(titulo: "Pedido incompleto", mensaje: mensaje)
            return
        }

        let direccion = (direccionField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !direccion.isEmpty else {
            mostrarAlerta(titulo: "Dato faltante", mensaje: "Ingresa la dirección de entrega.")
            return
        }
        guard direccion.count <= maxCaracteresDireccion else {
            mostrarAlerta(titulo: "Dato inválido", mensaje: "La dirección no debe superar los 255 caracteres.")
            return
        }

        guard let zona = zonaSeleccionada else {
            mostrarAlerta(titulo: "Dato faltante", mensaje: "Selecciona una zona de entrega.")
            return
        }
        guard zona.idZona > 0 else {
            mostrarAlerta(titulo: "Dato inválido", mensaje: "La zona seleccionada no es válida.")
            return
        }

        let horario = (horarioField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !horario.isEmpty else {
            mostrarAlerta(titulo: "Dato faltante", mensaje: "Ingresa el horario de entrega. Ejemplo: 12:00 - 13:00.")
            return
        }
        guard horario.count <= maxCaracteresHorario else {
            mostrarAlerta(titulo: "Dato inválido", mensaje: "El horario no debe superar los 255 caracteres.")
            return
        }

        let indicePago = metodoPagoControl.selectedSegmentIndex
        guard indicePago >= 0, indicePago < MetodoPago.allCases.count else {
            mostrarAlerta(titulo: "Dato faltante", mensaje: "Selecciona un método de pago.")
            return
        }
        let metodoPago = MetodoPago.allCases[indicePago]

        let observaciones = (observacionesTextView.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard observaciones.count <= maxCaracteresObservaciones else {
            mostrarAlerta(titulo: "Dato inválido", mensaje: "Las observaciones no deben superar los 255 caracteres.")
            return
        }

        guard let idMenu = seleccion.menu.idMenu else {
            mostrarAlerta(titulo: "Pedido incompleto", mensaje: "No se encontró el identificador del menú semanal.")
            return
        }

        guard let detalles = seleccion.construirDetalles(), detalles.count == 5 else {
            mostrarAlerta(titulo: "Pedido incompleto", mensaje: "Debes seleccionar un plato para cada uno de los 5 días del menú.")
            return
        }

        let request = CrearPedidoRequest(
            menuSemanal: MenuSemanalRef(idMenu: idMenu),
            direccionEntrega: direccion,
            zona: ZonaRef(idZona: zona.idZona),
            horarioEntrega: horario,
            metodoPago: metodoPago.rawValue,
            observaciones: observaciones.isEmpty ? nil : observaciones,
            detalles: detalles
        )

        mostrarConfirmacionPrevia { [weak self] in
            self?.enviarPedido(request)
        }
    }

    private func mostrarConfirmacionPrevia(onConfirm: @escaping () -> Void) {
        let alerta = UIAlertController(
            title: "Confirmar pedido",
            message: "Se enviará tu pedido semanal con los datos ingresados. ¿Deseas continuar?",
            preferredStyle: .alert
        )
        alerta.addAction(UIAlertAction(title: "Revisar", style: .cancel))
        alerta.addAction(UIAlertAction(title: "Confirmar", style: .default) { _ in onConfirm() })
        present(alerta, animated: true)
    }

    private func enviarPedido(_ request: CrearPedidoRequest) {
        enviandoPedido = true
        actualizarBoton()
        loadingIndicator.startAnimating()

        PedidoService.shared.crearPedido(request) { [weak self] resultado in
            guard let self = self else { return }
            self.loadingIndicator.stopAnimating()
            self.enviandoPedido = false
            self.actualizarBoton()

            switch resultado {
            case .success(let respuesta):
                self.mostrarExito(respuesta)
            case .failure(let error):
                let mensaje = error.localizedDescription
                if case .credencialesInvalidas = error {
                    self.mostrarAlertaSesion(mensaje)
                } else {
                    self.mostrarAlerta(titulo: "No se pudo registrar el pedido", mensaje: mensaje)
                }
            }
        }
    }

    private func mostrarExito(_ respuesta: PedidoCreadoRespuesta) {
        var lineas: [String] = []
        lineas.append("Tu pedido fue registrado correctamente.")
        if let id = respuesta.idPedido {
            lineas.append("Número de pedido: #\(id)")
        }
        if let estado = respuesta.estado, !estado.isEmpty {
            lineas.append("Estado: \(estado)")
        }
        if let total = respuesta.total {
            lineas.append(String(format: "Total calculado por el servidor: S/ %.2f", total))
        } else {
            lineas.append("El total final fue calculado por el servidor.")
        }

        let alerta = UIAlertController(title: "Pedido registrado", message: lineas.joined(separator: "\n"), preferredStyle: .alert)
        alerta.addAction(UIAlertAction(title: "Ir al menú", style: .default) { [weak self] _ in
            self?.volverAlMenuPrincipal()
        })
        present(alerta, animated: true)
    }

    private func volverAlMenuPrincipal() {
        if let nav = navigationController {
            if nav.presentingViewController != nil {
                nav.dismiss(animated: true)
                return
            }
            nav.popToRootViewController(animated: true)
            return
        }
        dismiss(animated: true)
    }

    private func mostrarAlertaSesion(_ mensaje: String) {
        let alerta = UIAlertController(title: "Sesión no válida", message: mensaje, preferredStyle: .alert)
        alerta.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alerta, animated: true)
    }

    private func actualizarBoton() {
        let habilitado = !enviandoPedido
        confirmarButton.isEnabled = habilitado
        confirmarButton.alpha = habilitado ? 1.0 : 0.6
        confirmarButton.setTitle(enviandoPedido ? "Enviando pedido..." : "CONFIRMAR PEDIDO", for: .normal)
    }

    private func resumenSeleccionTexto() -> String {
        guard let seleccion = seleccion else { return "No hay selección cargada." }
        let cantidad = seleccion.cantidadSeleccionada
        return "Platos seleccionados: \(cantidad)/5. Revisa los datos antes de confirmar."
    }

    private func campoTitulo(_ texto: String) -> UILabel {
        let label = UILabel()
        label.text = texto
        label.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        label.textColor = UIColor(red: 0.17, green: 0.11, blue: 0.31, alpha: 1)
        return label
    }

    private func notaLabel(_ texto: String) -> UILabel {
        let label = UILabel()
        label.text = texto
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        return label
    }

    private func cardView() -> UIView {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 14
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.systemGray5.cgColor
        return view
    }

    private func mostrarAlerta(titulo: String, mensaje: String) {
        let alerta = UIAlertController(title: titulo, message: mensaje, preferredStyle: .alert)
        alerta.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alerta, animated: true)
    }

    // MARK: - UIPickerView

    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        zonas.count
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        guard row >= 0, row < zonas.count else { return nil }
        return zonas[row].nombre
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        seleccionarZona(en: row)
    }

    // MARK: - UITextField

    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let actual = textField.text ?? ""
        guard let rango = Range(range, in: actual) else { return false }
        let nuevo = actual.replacingCharacters(in: rango, with: string)
        if textField == direccionField { return nuevo.count <= maxCaracteresDireccion }
        if textField == horarioField { return nuevo.count <= maxCaracteresHorario }
        return true
    }

    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == zonaField {
            if zonas.isEmpty {
                cargarZonas()
                return false
            }
        }
        return true
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == direccionField {
            zonaField.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
        }
        return true
    }

    // MARK: - UITextView

    func textViewDidChange(_ textView: UITextView) {
        observacionesPlaceholder.isHidden = !textView.text.isEmpty
        let count = textView.text.count
        contadorLabel.text = "\(count)/\(maxCaracteresObservaciones)"
        contadorLabel.textColor = count > maxCaracteresObservaciones ? .systemRed : .secondaryLabel
    }

    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let actual = textView.text ?? ""
        guard let rango = Range(range, in: actual) else { return false }
        let nuevo = actual.replacingCharacters(in: rango, with: text)
        return nuevo.count <= maxCaracteresObservaciones
    }
}

private extension UITextField {
    func setLeftPaddingPoints(_ amount: CGFloat) {
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: amount, height: self.frame.height))
        leftView = paddingView
        leftViewMode = .always
    }

    func setRightPaddingPoints(_ amount: CGFloat) {
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: amount, height: self.frame.height))
        rightView = paddingView
        rightViewMode = .always
    }
}
