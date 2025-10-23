import SwiftUI

struct ValidandoPrimeraPosicionView: View {
    @AppStorage("authenticated") private var authenticated: Bool = false
    @AppStorage("tagModel") private var tagModel: String = ""
    @AppStorage("token") private var token: String = ""
    @AppStorage("deviceId") private var deviceId: String = ""
    @AppStorage("username") private var username: String = ""

    @State private var tiempoRestante = 180
    @State private var isTimerFinished = false
    @State private var navigateToProfile = false
    @State private var navigateToRegister = false
    @State private var navigateToMisUnidades = false
    @State private var primeraPosicionRecibida = false

    @StateObject private var viewModel = MisUnidadesViewModel()

    var body: some View {
        NavigationStack {
            VStack {
                Spacer()

                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())

                Text("Esperando que \(tagModelName()) envíe su primera posición…")
                    .font(.system(size: 18, weight: .regular))
                    .multilineTextAlignment(.center)
                    .padding()

                Text("Tiempo restante: \(tiempoFormateado())")
                    .foregroundColor(.gray)
                    .font(.system(size: 16))

                Spacer()

                Button(action: {
                    if authenticated {
                        navigateToProfile = true
                    } else {
                        navigateToRegister = true
                    }
                }) {
                    Text("Cerrar y esperar")
                        .font(.system(size: 18, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.black)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .padding(.horizontal)
            }
            .padding()
            .onAppear {
                startTimer()
                viewModel.observarPrimeraPosicion(
                    token: token,
                    request: GetVehicleRequest(username: username, desde: hoy() + "000000", hasta: hoy() + "235959"),
                    imei: deviceId
                ) {
                    primeraPosicionRecibida = true
                    navigateToMisUnidades = true
                }
            }
            .navigationDestination(isPresented: $navigateToProfile) {
                ProfileView()
            }
            .navigationDestination(isPresented: $navigateToRegister) {
                RegisterView()
            }
            .navigationDestination(isPresented: $navigateToMisUnidades) {
                MisUnidadesView()
            }
        }
    }

    private func startTimer() {
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if tiempoRestante > 0 {
                tiempoRestante -= 1
            } else {
                timer.invalidate()
                if authenticated {
                    navigateToProfile = true
                } else {
                    navigateToRegister = true
                }
            }
        }
    }

    private func tiempoFormateado() -> String {
        let minutos = tiempoRestante / 60
        let segundos = tiempoRestante % 60
        return String(format: "%02d:%02d", minutos, segundos)
    }

    private func tagModelName() -> String {
        switch tagModel {
        case "MINT_PLUS": return "Mint+"
        case "TAPE": return "Tape"
        case "MINT": return "Mint"
        case "BUSINESS_TAG": return "Business Tag"
        case "KEY_TAG": return "Key Tag"
        default: return "Desconocido"
        }
    }

    private func hoy() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd"
        return formatter.string(from: Date())
    }
}
