import SwiftUI

public struct ProfileScreen: View {
    @Bindable var viewModel: ProfileViewModel

    public init(viewModel: ProfileViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ZStack {
            Theme.canvas.ignoresSafeArea()
            GeometryReader { proxy in
                ScrollView {
                    VStack(spacing: 0) {
                        VStack(spacing: 0) {
                            header
                            Spacer(minLength: 28)
                            settings
                        }
                        .padding(.bottom, 76)
                        .frame(minHeight: proxy.size.height)
                        prototype
                    }
                }
                .scrollIndicators(.visible)
            }
        }
        .overlay(alignment: .bottom) {
            ProfileTabBar()
                .padding(.bottom, 8)
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        VStack(spacing: 0) {
            messagesRow
            nameRow(title: "First Name", value: viewModel.profile.firstName)
            nameRow(title: "Last Name", value: viewModel.profile.lastName)
            card
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 22)
        }
        .background {
            Theme.grouped.ignoresSafeArea(edges: .top)
        }
    }

    private var card: some View {
        Group {
            switch viewModel.cardStyle {
            case .baseline:
                BaselineMemberCard(sinceYear: viewModel.memberSinceYear)
            case .redesign:
                RedesignPlaceholderCard(sinceYear: viewModel.memberSinceYear)
            }
        }
    }

    private var messagesRow: some View {
        VStack(spacing: 0) {
            HStack {
                Text("View messages")
                    .font(.system(size: 17))
                    .foregroundStyle(Theme.secondaryText)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.tertiaryText)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 14)
            hairline(leading: 0)
        }
    }

    private func nameRow(title: String, value: String) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                Spacer(minLength: 12)
                Text(value)
                    .font(.system(size: 17))
                    .foregroundStyle(Theme.secondaryText)
            }
            .padding(.horizontal, 20)
            .frame(minHeight: 54)
            hairline(leading: 20)
        }
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Settings")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
            VStack(spacing: 0) {
                SettingsValueRow(
                    title: "Email",
                    value: viewModel.profile.email,
                    systemImage: "lock.fill"
                )
                hairline(leading: 20)
                SettingsValueRow(
                    title: "Mobile Number",
                    value: viewModel.profile.phone
                )
            }
        }
    }

    private var prototype: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Card style")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.secondaryText)
            Picker("Card style", selection: $viewModel.cardStyle) {
                ForEach(CardStyle.allCases) { style in
                    Text(style.title).tag(style)
                }
            }
            .pickerStyle(.segmented)
            Text("\(viewModel.completedYears) years · \(viewModel.tier.title)")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.white)
            Text("Baseline is this screen. Redesign is a placeholder until a later phase.")
                .font(.system(size: 12))
                .foregroundStyle(Theme.tertiaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 36)
    }

    private func hairline(leading: CGFloat) -> some View {
        Rectangle()
            .fill(Theme.separator)
            .frame(height: 0.5)
            .padding(.leading, leading)
    }
}

private struct SettingsValueRow: View {
    let title: String
    let value: String
    var systemImage: String?

    var body: some View {
        HStack(spacing: 12) {
            Text(title)
                .foregroundStyle(.white)
            Spacer(minLength: 12)
            Text(value)
                .foregroundStyle(Theme.secondaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.secondaryText)
            }
        }
        .font(.system(size: 17))
        .padding(.horizontal, 20)
        .frame(minHeight: 52)
        .frame(maxWidth: .infinity)
        .background(Theme.grouped)
        .accessibilityElement(children: .combine)
    }
}

private struct TabSpec: Identifiable {
    let id: String
    let icon: String
    let selected: Bool
}

private struct ProfileTabBar: View {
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

#Preview {
    ProfileScreen(
        viewModel: ProfileViewModel(
            now: MemberCalendar.date(year: 2026, month: 12, day: 14)
        )
    )
}
