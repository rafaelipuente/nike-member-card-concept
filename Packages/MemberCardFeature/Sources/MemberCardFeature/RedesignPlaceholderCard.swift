import SwiftUI

/// Holds the redesign slot so the debug toggle is real. Motion, foil, and skins are later phases.
struct RedesignPlaceholderCard: View {
    let sinceYear: Int

    var body: some View {
        CardSurface(dashed: true) {
            VStack(alignment: .leading, spacing: 0) {
                ArcMark()
                Text("ARC Member")
                    .font(.system(size: 32, weight: .regular, design: .serif))
                    .foregroundStyle(.white)
                    .padding(.top, 18)
                Text("Since \(String(sinceYear))")
                    .font(.system(size: 17, weight: .regular, design: .serif))
                    .foregroundStyle(Theme.secondaryText)
                    .padding(.top, 4)
                Spacer(minLength: 28)
                Text("Playful card arrives in a later phase.")
                    .font(.system(size: 15))
                    .foregroundStyle(Theme.secondaryText)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Redesign placeholder. ARC member since \(String(sinceYear)).")
    }
}
