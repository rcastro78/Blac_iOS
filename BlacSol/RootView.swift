import SwiftUI

struct RootView: View {
    @AppStorage("authenticated") var isAuthenticated: Bool = false

    var body: some View {
        Group {
            if isAuthenticated {
                MenuPrincipalView()
            } else {
                ContentView()
            }
        }
    }
}