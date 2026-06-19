import SwiftUI
import Combine

// MARK: - Auth ViewModel
class AuthViewModel: ObservableObject {
    @Published var isLoggedIn = false

    func login() {
        withAnimation { isLoggedIn = true }
    }
    func logout() {
        withAnimation { isLoggedIn = false }
    }
}
