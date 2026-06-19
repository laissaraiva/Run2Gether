import SwiftUI


extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue:  Double(b) / 255, opacity: Double(a) / 255)
    }
}

// MARK: - Variáveis Globais
struct Tema {
    static let fundoEscuro = Color(hex: "0D0B1A") // Fundo principal
    static let rosaPrincipal = Color(hex: "FF2A7A") // Botões e destaques
    static let roxoFundo = Color(hex: "3A1C54") // Fundo de cards/tab bar
    static let textoClaro = Color.white
    static let cinzaTexto = Color.gray
}

// MARK: - Extensões necessárias para o arquivo Telas.swift funcionar
extension Color {
    static let r2gPink = Tema.rosaPrincipal
    static let r2gCardBg = Tema.roxoFundo
    static let r2gSurface = Color(hex: "2A1B3D")
    static let r2gPurpleLight = Color.purple
    static let r2gOrange = Color.orange
    static let r2gTeal = Color.teal
}

extension LinearGradient {
    static let r2gPinkGradient = LinearGradient(colors: [.r2gPink, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)
    static let r2gPurpleGradient = LinearGradient(colors: [.purple, .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
    static let r2gBackground = LinearGradient(colors: [Tema.fundoEscuro, Tema.roxoFundo], startPoint: .top, endPoint: .bottom)
}

// MARK: - Modificador de Card Personalizado
struct R2GCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color.r2gCardBg)
            .cornerRadius(16)
    }
}

extension View {
    func r2gCard() -> some View {
        self.modifier(R2GCardModifier())
    }
}

// MARK: - Desenho do Mapa Falso (Placeholder)
struct MapRouteShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + 20, y: rect.maxY - 20))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX - 20, y: rect.minY + 20))
        return path
    }
}
