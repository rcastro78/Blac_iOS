import SwiftUI

struct DeviceScreen: View {
    let tagModel: String
    let onFinish: () -> Void

    private let imagenes: [String: [String]] = [
        "MINT": ["activar_mint"],
        "MINT_PLUS": ["mint_plus01", "mint_plus02", "mint_plus03"],
        "TAPE": ["activa_tape"],
        "BUSINESS_TAG": ["activar_business"]
    ]

    @State private var currentPage = 0

    var body: some View {
        let imagenesParaModelo = imagenes[tagModel] ?? []
        let total = imagenesParaModelo.count
        let esUltimo = currentPage == total - 1
        let textoBoton = (total == 1 || esUltimo) ? "Finalizar" : "Siguiente"

        VStack(spacing: 16) {
            Text("Paso \(currentPage + 1)")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.black)

            TabView(selection: $currentPage) {
                ForEach(0..<total, id: \.self) { index in
                    Image(imagenesParaModelo[index])
                        .resizable()
                        .scaledToFit()
                        .padding(24)
                        .tag(index)
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never)) // sin puntos
            .frame(height: 400)
            .animation(.easeInOut, value: currentPage)

            HStack(spacing: 16) {
                if currentPage > 0 {
                    Button("Anterior") {
                        if currentPage > 0 {
                            currentPage -= 1
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(Color(.lightGray))
                    .foregroundColor(.black)
                    .cornerRadius(12)
                }

                Button(textoBoton) {
                    if !esUltimo {
                        currentPage += 1
                    } else {
                        onFinish()
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(Color.black)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
        }
        .padding(16)
        .background(Color.white)
        .edgesIgnoringSafeArea(.bottom)
    }
}
