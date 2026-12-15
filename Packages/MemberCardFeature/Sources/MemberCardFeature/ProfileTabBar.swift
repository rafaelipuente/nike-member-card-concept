import SwiftUI

struct ProfileTabBar: View {
    private let tabs = [
        TabSpec(id: "Feed", icon: "house", selected: false),
        TabSpec(id: "In Stock", icon: "shoeprints.fill", selected: false),
        TabSpec(id: "Upcoming", icon: "calendar", selected: false),
        TabSpec(id: "Maps", icon: "mappin", selected: false),
        TabSpec(id: "Profile", icon: "person.fill", selected: true)
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs) { tab in
                VStack(spacing: 4) {
                    Image(systemName: tab.icon)
                        .font(.system(size: 18))
                    Text(tab.id)
                        .font(.system(size: 10, weight: .medium))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .foregroundStyle(tab.selected ? Color.white : Theme.secondaryText)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background {
                    if tab.selected {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(Color.black.opacity(0.5))
                    }
                }
                .accessibilityAddTraits(tab.selected ? .isSelected : [])
            }
        }
        .padding(4)
        .background {
            Capsule(style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay {
                    Capsule(style: .continuous)
                        .strokeBorder(Color.white.opacity(0.16), lineWidth: 0.5)
                }
        }
        .padding(.horizontal, 12)
    }
}

private struct TabSpec: Identifiable {
    let id: String
    let icon: String
    let selected: Bool
}
