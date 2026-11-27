//
//  MenuSemanal.swift
//  galacticapp
//
//  Created by Manuel on 27/11/26.
//

import Foundation

struct MenuSemanal: Codable {
    let idMenu: Int?
    let fechaInicio: String?
    let fechaFin: String?
    let estado: String?
    let publicadoEn: String?
    let dias: [MenuDia]?
}
