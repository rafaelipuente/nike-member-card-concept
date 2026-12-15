import Foundation
import MemberCardFeature
import SwiftUI

@main
struct MemberCardApp: App {
    var body: some Scene {
        WindowGroup {
            ProfileScreen(viewModel: MemberCardLaunch.model)
        }
    }
}

@MainActor
enum MemberCardLaunch {
    static let model: ProfileViewModel = {
        let args = ProcessInfo.processInfo.arguments
        let style: CardStyle = args.contains("-baseline") ? .baseline : .redesign
        let model = ProfileViewModel(
            cardStyle: style,
            isPassPresented: args.contains("-showMemberPass")
        )
        if args.contains("-unlockAll") {
            model.replaceStats(
                MemberStats(years: 12, purchaseCount: 12, purchaseStreak: 6, launchWins: 2),
                celebrate: false
            )
        }
        if let flag = args.firstIndex(of: "-skin") {
            let next = args.index(after: flag)
            if args.indices.contains(next) {
                model.selectSkin(id: args[next])
            }
        }
        model.isPickerPresented = args.contains("-showPicker")
        model.motionDemo = args.contains("-motionDemo")
        return model
    }()
}
