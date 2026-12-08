import UIKit

class OnboardingViewController: UIViewController {

    @IBOutlet weak var vistaIcono: UIView!
    @IBOutlet weak var imgIcono: UIImageView!
    @IBOutlet weak var lblTitulo: UILabel!
    @IBOutlet weak var lblDescripcion: UILabel!
    @IBOutlet weak var pageControl: UIPageControl!
    @IBOutlet weak var btnSiguiente: UIButton!
    @IBOutlet weak var btnSaltar: UIButton!
    
    private let claveOnboardingVisto = "onboardingVisto"
    
    private let slides: [Slide] = [
        Slide(icono: "leaf.fill", titulo: "Come saludable", descripcion: "Menús semanales pensados para que comas rico y balanceado, sin complicarte."),
        Slide(icono: "calendar", titulo: "Elige tu semana", descripcion: "Escoge tus platos para cada día y arma tu pedido en pocos pasos."),
        Slide(icono: "bicycle", titulo: "Te lo llevamos", descripcion: "Recibe tu pedido en tu zona y sigue su estado hasta que llegue a tu puerta.")
    ]
    
    private var indiceActual = 0
    private var yaDecidio = false
    
    override func viewDidLoad() {
        super.viewDidLoad()

        vistaIcono.layer.cornerRadius = 85
        vistaIcono.layer.borderWidth = 2
        vistaIcono.layer.borderColor = UIColor(red: 0.66, green: 0.86, blue: 0.24, alpha: 1).cgColor
        vistaIcono.clipsToBounds = true
        
        pageControl.numberOfPages = slides.count
        pageControl.isUserInteractionEnabled = false
        
        let izquierda = UISwipeGestureRecognizer(target: self, action: #selector(deslizar(_:)))
        izquierda.direction = .left
        view.addGestureRecognizer(izquierda)
        let derecha = UISwipeGestureRecognizer(target: self, action: #selector(deslizar(_:)))
        derecha.direction = .right
        view.addGestureRecognizer(derecha)
        
        mostrarSlide(0, animado: false)
        
        view.alpha = 0
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if yaDecidio { return }
        yaDecidio = true
        
        if AuthService.shared.haySesion {
            irAlMenu()
        } else if UserDefaults.standard.bool(forKey: claveOnboardingVisto) {
            performSegue(withIdentifier: "irALogin", sender: nil)
        } else {
            UIView.animate(withDuration: 0.25) { self.view.alpha = 1 }
        }
    }
    
    @IBAction func btnSiguiente(_ sender: UIButton) {
        if indiceActual < slides.count - 1 {
            mostrarSlide(indiceActual + 1, animado: true)
        } else {
            terminarOnboarding()
        }
    }
    
    @IBAction func btnSaltar(_ sender: UIButton) {
        terminarOnboarding()
    }
    
    @objc private func deslizar(_ gesto: UISwipeGestureRecognizer) {
        if gesto.direction == .left && indiceActual < slides.count - 1 {
            mostrarSlide(indiceActual + 1, animado: true)
        } else if gesto.direction == .right && indiceActual > 0 {
            mostrarSlide(indiceActual - 1, animado: true)
        }
    }
    
    private func mostrarSlide(_ indice: Int, animado: Bool) {
        indiceActual = indice
        let slide = slides[indice]
        let esUltimo = indice == slides.count - 1
        
        let actualizar = {
            self.imgIcono.image = UIImage(systemName: slide.icono)
            self.lblTitulo.text = slide.titulo
            self.lblDescripcion.text = slide.descripcion
            self.pageControl.currentPage = indice
            self.btnSiguiente.setTitle(esUltimo ? "Comenzar" : "Siguiente", for: .normal)
            self.btnSaltar.isHidden = esUltimo
        }
        
        if animado {
            UIView.transition(with: view, duration: 0.25, options: .transitionCrossDissolve, animations: actualizar)
        } else {
            actualizar()
        }
    }
    
    private func terminarOnboarding() {
        UserDefaults.standard.set(true, forKey: claveOnboardingVisto)
        performSegue(withIdentifier: "irALogin", sender: nil)
    }
    
    private func irAlMenu() {
        let storyboard = UIStoryboard(name: "Menu", bundle: nil)
        guard let destino = storyboard.instantiateInitialViewController() else {
            performSegue(withIdentifier: "irALogin", sender: nil)
            return
        }
        destino.modalPresentationStyle = .fullScreen
        present(destino, animated: true)
    }
}

struct Slide {
    let icono: String
    let titulo: String
    let descripcion: String
}
