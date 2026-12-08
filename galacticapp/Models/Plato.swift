//
//  Plato.swift
//  galacticapp
//
//  Created by Manuel on 27/11/26.
//

import Foundation

struct Plato: Codable {
    let idPlato: Int
    let nombre: String
    let descripcion: String?
    let precio: Double?
    let imagenUrl: String?
    let activo: Bool?
    let categoria: CategoriaPlato?
}

struct CategoriaPlato: Codable {
    let idCategoria: Int?
    let nombre: String?
}
