//
//  HapticsService.swift
//  GymApp
//
//  Created by Axel Rafael Alcocer Lizardi on 15/08/25.
//

#if os(watchOS)
import WatchKit
struct HapticsService {
    static func success() { WKInterfaceDevice.current().play(.success) }
    static func change()  { WKInterfaceDevice.current().play(.directionUp) }
}
#else
import UIKit
import CoreHaptics
struct HapticsService {
    static func success() { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
    static func change()  { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}
#endif
