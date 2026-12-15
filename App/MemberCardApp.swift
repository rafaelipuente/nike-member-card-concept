import Foundation
import MemberCardFeature
import SwiftUI

@main
struct MemberCardApp: App {
    var body: some Scene {
        WindowGroup {
            ProfileScreen(
                viewModel: ProfileViewModel(
                    isPassPresented: ProcessInfo.processInfo.arguments.contains("-showMemberPass")
                )
            )
        }
    }
}
