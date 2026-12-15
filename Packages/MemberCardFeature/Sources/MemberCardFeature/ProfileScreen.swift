import SwiftUI

public struct ProfileScreen: View {
    @Bindable var viewModel: ProfileViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var skinsNamespace

    public init(viewModel: ProfileViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ZStack {
            profile
                .allowsHitTesting(!viewModel.isPassPresented && !viewModel.isPickerPresented)
            if viewModel.isPassPresented {
                MemberPassView(
                    name: viewModel.displayName,
                    memberSinceLine: viewModel.memberSinceLine,
                    memberID: viewModel.profile.memberID,
                    adjustsBrightness: true,
                    onDismiss: dismissPass
                )
                .transition(reduceMotion ? .opacity : .passFlip)
                .zIndex(1)
            }
            if viewModel.isPickerPresented {
                SkinPicker(viewModel: viewModel, namespace: skinsNamespace, onClose: closePicker)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(2)
            }
            if viewModel.motionDemo {
                TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: reduceMotion)) { timeline in
                    Color.clear
                        .frame(width: 0, height: 0)
                        .onChange(of: timeline.date) { _, date in
                            viewModel.applyDemo(date: date)
                        }
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            viewModel.setReduceMotion(reduceMotion)
            viewModel.startSensors()
        }
        .onDisappear {
            viewModel.stopSensors()
        }
        .onChange(of: reduceMotion) { _, value in
            viewModel.setReduceMotion(value)
            if !value {
                viewModel.startSensors()
            }
        }
        .onChange(of: viewModel.celebratingSkinID) { _, id in
            guard id != nil else { return }
            Task {
                try? await Task.sleep(for: .milliseconds(1200))
                if viewModel.celebratingSkinID == id {
                    viewModel.celebratingSkinID = nil
                }
            }
        }
    }

    private func closePicker() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.86)) {
            viewModel.isPickerPresented = false
        }
    }

    private var profile: some View {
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
    }

    private var passAnimation: Animation {
        reduceMotion
            ? .easeInOut(duration: 0.25)
            : .spring(response: 0.52, dampingFraction: 0.8)
    }

    private func presentPass() {
        withAnimation(passAnimation) {
            viewModel.isPassPresented = true
        }
    }

    private func dismissPass() {
        withAnimation(passAnimation) {
            viewModel.isPassPresented = false
        }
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
                Button(action: presentPass) {
                    BaselineMemberCard(sinceYear: viewModel.memberSinceYear)
                }
                .buttonStyle(.plain)
            case .redesign:
                SkinCard(
                    skin: viewModel.selectedSkin,
                    sinceYear: viewModel.memberSinceYear,
                    stripeCount: YearStripes.count(completedYears: viewModel.stats.years),
                    motion: viewModel.motion,
                    reducesMotion: reduceMotion,
                    animates: !reduceMotion,
                    useShader: true,
                    celebrates: viewModel.celebratingSkinID == viewModel.selectedSkin.id,
                    onOpenPass: presentPass,
                    onOpenPicker: openPicker,
                    onPress: viewModel.setPressing,
                    onDrag: viewModel.updateDrag,
                    onDragEnd: viewModel.endDrag
                )
            }
        }
        .rotation3DEffect(
            .degrees(viewModel.isPassPresented && !reduceMotion ? 88 : 0),
            axis: (x: 0, y: 1, z: 0),
            anchor: .center,
            perspective: 0.55
        )
    }

    private func openPicker() {
        withAnimation(.spring(response: 0.46, dampingFraction: 0.86)) {
            viewModel.isPickerPresented = true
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
        VStack(alignment: .leading, spacing: 12) {
            Text("Card style")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.secondaryText)
            Picker("Card style", selection: $viewModel.cardStyle) {
                ForEach(CardStyle.allCases) { style in
                    Text(style.title).tag(style)
                }
            }
            .pickerStyle(.segmented)
            Text("\(viewModel.completedYears) years · \(viewModel.selectedSkin.name)")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.white)
            Text("Redesign is the living card. Drag it to tilt. The name on the card opens skins.")
                .font(.system(size: 12))
                .foregroundStyle(Theme.tertiaryText)
                .fixedSize(horizontal: false, vertical: true)
            Button("Open skins") {
                viewModel.cardStyle = .redesign
                openPicker()
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(.white)
            statStepper("Years", value: viewModel.stats.years, set: viewModel.setYears)
            statStepper("Purchases", value: viewModel.stats.purchaseCount, set: viewModel.setPurchaseCount)
            statStepper("Streak", value: viewModel.stats.purchaseStreak, set: viewModel.setPurchaseStreak)
            statStepper("Launch wins", value: viewModel.stats.launchWins, set: viewModel.setLaunchWins)
            Button("Flare") {
                viewModel.flare()
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(.white)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 36)
    }

    private func statStepper(_ title: String, value: Int, set: @escaping (Int) -> Void) -> some View {
        Stepper(value: Binding(get: { value }, set: set), in: 0...20) {
            Text("\(title) \(value)")
                .font(.system(size: 15))
                .foregroundStyle(.white)
        }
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

#Preview {
    ProfileScreen(
        viewModel: ProfileViewModel(
            now: MemberCalendar.date(year: 2026, month: 12, day: 14)
        )
    )
}
