import SwiftUI

@main
struct Run2GetherApp: App {
    @StateObject private var authVM = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            if authVM.isLoggedIn {
                MainTabView()
                    .environmentObject(authVM)
            } else {
                Iniciais()
                    .environmentObject(authVM)
            }
        }
    }
}

// MARK: - Main Tab View
struct MainTabView: View {
    @State private var selectedTab: Tab = .feed

    enum Tab: Int, CaseIterable {
        case feed, history, agenda, profile

        var icon: String {
            switch self {
            case .feed:    return "figure.run"
            case .history: return "chart.bar.fill"
            case .agenda:  return "calendar"
            case .profile: return "person.fill"
            }
        }
        var label: String {
            switch self {
            case .feed:    return "Feed"
            case .history: return "Histórico"
            case .agenda:  return "Agenda"
            case .profile: return "Perfil"
            }
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case .feed:    RunFeed()
                case .history: HistoricoView()
                case .agenda:  AgendaView()
                case .profile: MeuPerfilView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            R2GTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

// MARK: - Custom Tab Bar
struct R2GTabBar: View {
    @Binding var selectedTab: MainTabView.Tab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(MainTabView.Tab.allCases, id: \.rawValue) { tab in
                tabButton(tab)
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 16)
        .padding(.bottom, 28)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(Tema.roxoFundo.opacity(0.65))
                )
                .shadow(color: .black.opacity(0.4), radius: 12, y: -2)
        )
        .padding(.horizontal, 16)
    }

    @ViewBuilder
    private func tabButton(_ tab: MainTabView.Tab) -> some View {
        Button {
            withAnimation(.spring(response: 0.3)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: tab.icon)
                    .font(.system(size: 20))
                Text(tab.label)
                    .font(.caption2)
                    .fontWeight(.medium)
            }
            .foregroundColor(selectedTab == tab ? Tema.rosaPrincipal : .white.opacity(0.4))
            .frame(maxWidth: .infinity)
        }
    }
}
