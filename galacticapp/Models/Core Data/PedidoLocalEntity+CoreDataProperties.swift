//
//  PedidoLocalEntity+CoreDataProperties.swift
//  galacticapp
//
//  Created by Hector Eduardo Maza Cortez on 5/12/26.
//
//

public import Foundation
public import CoreData


public typealias PedidoLocalEntityCoreDataPropertiesSet = NSSet

extension PedidoLocalEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<PedidoLocalEntity> {
        return NSFetchRequest<PedidoLocalEntity>(entityName: "PedidoLocalEntity")
    }

    @NSManaged public var id: Int64
    @NSManaged public var fecha: Date
    @NSManaged public var total: Double
    @NSManaged public var estado: String
    @NSManaged public var detalleJSON: String

}

extension PedidoLocalEntity : Identifiable {

}
