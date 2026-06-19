import SwiftUI
import MapKit

// MARK: - MODELO DE DADOS DO FEED
struct FeedPost: Identifiable, Codable, Equatable {
    let id: UUID
    let nome: String
    let dataEHora: String
    let localidade: String
    let km: String
    let pace: String
    let fotoPerfil: String?
    var curtido: Bool
    
    
    let latitudeCentro: Double
    let longitudeCentro: Double
    let coordsLatitudes: [Double]
    let coordsLongitudes: [Double]
    
    var centroMapa: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitudeCentro, longitude: longitudeCentro)
    }
    
    var rotaCoordenadas: [CLLocationCoordinate2D] {
        stride(from: 0, to: min(coordsLatitudes.count, coordsLongitudes.count), by: 1).map {
            CLLocationCoordinate2D(latitude: coordsLatitudes[$0], longitude: coordsLongitudes[$0])
        }
    }
    
    let instagramURL: String

    init(id: UUID = UUID(), nome: String, dataEHora: String, localidade: String, km: String, pace: String, fotoPerfil: String?, curtido: Bool, centroMapa: CLLocationCoordinate2D, rotaCoordenadas: [CLLocationCoordinate2D], instagramURL: String) {
        self.id = id
        self.nome = nome
        self.dataEHora = dataEHora
        self.localidade = localidade
        self.km = km
        self.pace = pace
        self.fotoPerfil = fotoPerfil
        self.curtido = curtido
        self.latitudeCentro = centroMapa.latitude
        self.longitudeCentro = centroMapa.longitude
        self.coordsLatitudes = rotaCoordenadas.map { $0.latitude }
        self.coordsLongitudes = rotaCoordenadas.map { $0.longitude }
        self.instagramURL = instagramURL
    }
}

// MARK: - RUN FEED VIEW
struct RunFeed: View {
    @State private var showNewRun = false
    @AppStorage("feed_posts_permanente") private var feedPostsData: Data?
    @State private var posts: [FeedPost] = []

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.r2gBackground.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 18) {
                        ForEach($posts) { $post in
                            CardCorridaView(post: $post)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 14)
                    .padding(.bottom, 130)
                }
            }
            .navigationTitle("RUN FEED")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Tema.roxoFundo, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showNewRun = true } label: { Image(systemName: "plus").font(.headline).foregroundColor(Tema.rosaPrincipal) }
                }
            }
            .sheet(isPresented: $showNewRun) { SuaCorridaView() }
                    .onAppear { carregarPosts() }
                    .onChange(of: posts) { _, newValue in guardarPosts(lista: newValue) }
                    .onChange(of: feedPostsData) { _, _ in
                        carregarPosts()
                    }
                }
            }

            
    func carregarPosts() {
            
            if let data = feedPostsData, let decoded = try? JSONDecoder().decode([FeedPost].self, from: data) {
                self.posts = decoded
            } else {
                let mockIniciais = [
                    FeedPost(nome: "Mariana Silva", dataEHora: "27 de maio de 2026 às 06:00", localidade: "Parque da Jaqueira, PE", km: "5,00", pace: "5:22", fotoPerfil: "mariana_perfil", curtido: true, centroMapa: CLLocationCoordinate2D(latitude: -8.0358, longitude: -34.9031), rotaCoordenadas: [CLLocationCoordinate2D(latitude: -8.0368, longitude: -34.9038), CLLocationCoordinate2D(latitude: -8.0362, longitude: -34.9018)], instagramURL: "https://www.instagram.com/marianasilva"),
                    
                    FeedPost(nome: "Joana Maria", dataEHora: "26 de maio de 2026 às 07:05", localidade: "UFPE - Cidade Universitária, PE", km: "4,00", pace: "5:10", fotoPerfil: "joana_perfil", curtido: true, centroMapa: CLLocationCoordinate2D(latitude: -8.0550, longitude: -34.9500), rotaCoordenadas: [CLLocationCoordinate2D(latitude: -8.0543, longitude: -34.9525), CLLocationCoordinate2D(latitude: -8.0540, longitude: -34.9482)], instagramURL: "https://www.instagram.com/joanamaria"),
                    
                    FeedPost(nome: "Luiza Morais", dataEHora: "26 de maio de 2026 às 05:30", localidade: "Orla de Boa Viagem, PE", km: "10,2", pace: "3:57", fotoPerfil: "luiza_perfil", curtido: false, centroMapa: CLLocationCoordinate2D(latitude: -8.1100, longitude: -34.8905), rotaCoordenadas: [CLLocationCoordinate2D(latitude: -8.1152, longitude: -34.8931), CLLocationCoordinate2D(latitude: -8.1040, longitude: -34.8878)], instagramURL: "https://www.instagram.com/luizamorais"),
                    
                    FeedPost(nome: "Maria Flor", dataEHora: "25 de maio de 2026 às 06:05", localidade: "Parque das Graças, PE", km: "8,00", pace: "5:12", fotoPerfil: "maria_perfil", curtido: false, centroMapa: CLLocationCoordinate2D(latitude: -8.0435, longitude: -34.9008),
                        rotaCoordenadas: [CLLocationCoordinate2D(latitude: -8.0456, longitude: -34.8978), CLLocationCoordinate2D(latitude: -8.0441, longitude: -34.8995), CLLocationCoordinate2D(latitude: -8.0428, longitude: -34.9012),CLLocationCoordinate2D(latitude: -8.0428, longitude: -34.9012), CLLocationCoordinate2D(latitude: -8.0441, longitude: -34.8995), CLLocationCoordinate2D(latitude: -8.0456, longitude: -34.8978)], instagramURL: "https://www.instagram.com/mariaaflor.d")
                ]
                self.posts = mockIniciais
                guardarPosts(lista: mockIniciais)
            }
        }

    func guardarPosts(lista: [FeedPost]) {
        if let encoded = try? JSONEncoder().encode(lista) { feedPostsData = encoded }
    }
}

// MARK: - CARD CORRIDA VIEW
struct CardCorridaView: View {
    @Binding var post: FeedPost
    @AppStorage("perfil_foto_data") private var perfilFotoData: Data?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // 1. HEADER
            HStack(alignment: .center, spacing: 12) {
                Group {
                    if post.nome == "Laís Saraiva" || post.nome == "Laís Saraiva Peixoto Costa", let data = perfilFotoData, let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage).resizable()
                    } else if let nomeFoto = post.fotoPerfil, let imagemAmiga = UIImage(named: nomeFoto) {
                        Image(uiImage: imagemAmiga).resizable()
                    } else {
                        ZStack {
                            LinearGradient(colors: [Color.r2gPink, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)
                            Text(post.nome.prefix(1)).font(.system(.subheadline, design: .rounded)).fontWeight(.bold).foregroundColor(.white)
                        }
                    }
                }
                .scaledToFill()
                .frame(width: 44, height: 44)
                .clipShape(Circle())
                .overlay(Circle().stroke(LinearGradient.r2gPinkGradient, lineWidth: 1.5))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(post.nome.uppercased()).font(.system(size: 15, weight: .black, design: .rounded)).foregroundColor(Tema.textoClaro)
                    Text("\(post.dataEHora) - \(post.localidade)").font(.system(size: 11)).foregroundColor(.gray)
                }
                Spacer()
                Button { post.curtido.toggle() } label: {
                    Image(systemName: post.curtido ? "heart.fill" : "heart").foregroundColor(Tema.rosaPrincipal).font(.system(size: 20))
                }
            }
            
            // 2. BLOCO DE MÉTRICAS + LOGO DO INSTAGRAM
            HStack(spacing: 32) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .lastTextBaseline, spacing: 3) {
                        Text(post.pace).font(.system(size: 24, weight: .bold, design: .rounded)).foregroundColor(Color.r2gOrange)
                        Text("min/km").font(.caption2).foregroundColor(.gray)
                    }
                    Text("Ritmo Médio").font(.system(size: 11)).foregroundColor(.gray)
                }
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .lastTextBaseline, spacing: 3) {
                        Text(post.km).font(.system(size: 24, weight: .bold, design: .rounded)).foregroundColor(Color.r2gOrange)
                        Text("km").font(.caption2).foregroundColor(.gray)
                    }
                    Text("Distância").font(.system(size: 11)).foregroundColor(.gray)
                }
                Spacer()
                Link(destination: URL(string: post.instagramURL)!) {
                    ZStack {
                        Circle().fill(Color.white.opacity(0.08)).frame(width: 44, height: 44)
                        ZStack {
                            RoundedRectangle(cornerRadius: 7).stroke(Color.r2gPink, lineWidth: 1.8).frame(width: 24, height: 24)
                            Circle().stroke(Color.r2gPink, lineWidth: 1.8).frame(width: 10, height: 10)
                            Circle().fill(Color.r2gPink).frame(width: 3, height: 3).offset(x: 6, y: -6)
                        }
                    }
                }
            }
            .padding(.vertical, 4)
            
            // 3. MAPA
            Map(initialPosition: .region(MKCoordinateRegion(center: post.centroMapa, span: MKCoordinateSpan(latitudeDelta: 0.012, longitudeDelta: 0.012)))) {
                MapPolyline(coordinates: post.rotaCoordenadas)
                    .stroke(LinearGradient.r2gPinkGradient, style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
            }
            .frame(height: 180)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.12), lineWidth: 1))
            .disabled(true)
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(Tema.roxoFundo.opacity(0.85))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    )
                }
            }

            // MARK: - PREVIEW
            #Preview {
                RunFeed()
            }
