import MemberCardFeature
import SwiftUI

@main
struct MemberCardApp: App {
    var body: some Scene {
        WindowGroup {
            ProfileScreen(viewModel: ProfileViewModel())
        }
    }
}
