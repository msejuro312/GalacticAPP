//
//  MenuCacheEntity+CoreDataProperties.swift
//  galacticapp
//
//  Created by Hector Eduardo Maza Cortez on 5/12/26.
//
//

public import Foundation
public import CoreData


public typealias MenuCacheEntityCoreDataPropertiesSet = NSSet

extension MenuCacheEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<MenuCacheEntity> {
        return NSFetchRequest<MenuCacheEntity>(entityName: "MenuCacheEntity")
    }

    @NSManaged public var id: Int64
    @NSManaged public var semana: String
    @NSManaged public var json: String
    @NSManaged public var fechaCache: Date

}

extension MenuCacheEntity : Identifiable {

}
