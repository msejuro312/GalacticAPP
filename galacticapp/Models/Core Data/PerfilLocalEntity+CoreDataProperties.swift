//
//  PerfilLocalEntity+CoreDataProperties.swift
//  galacticapp
//
//  Created by Hector Eduardo Maza Cortez on 8/12/26.
//
//

public import Foundation
public import CoreData


public typealias PerfilLocalEntityCoreDataPropertiesSet = NSSet

extension PerfilLocalEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<PerfilLocalEntity> {
        return NSFetchRequest<PerfilLocalEntity>(entityName: "PerfilLocalEntity")
    }

    @NSManaged public var nombres: String
    @NSManaged public var apellidos: String
    @NSManaged public var correo: String
    @NSManaged public var telefono: String
    @NSManaged public var direccion: String
    @NSManaged public var referencia: String
    @NSManaged public var zona: String
    @NSManaged public var fechaActualizacion: Date

}

extension PerfilLocalEntity : Identifiable {

}
