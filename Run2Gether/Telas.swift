import SwiftUI
import Combine
import PhotosUI
import MapKit
import CoreLocation

// MARK: - HISTÓRICO VIEW (DINÂMICO E AUTOMÁTICO)
struct HistoricoView: View {
    
    @AppStorage("corridas_salvas_permanente") private var corridasSalvasData: Data?
    @State private var todasAsCorridas: [ScheduledRun] = []
    
    
    var distanciaTotalGeral: Double {
        todasAsCorridas.reduce(0.0) { soma, corrida in
            
            let apenasNumeros = corrida.distance?.replacingOccurrences(of: " km", with: "").replacingOccurrences(of: ",", with: ".") ?? "0"
            return soma + (Double(apenasNumeros) ?? 0.0)
        }
    }
    
    var tempoTotalMinutos: Int {
        todasAsCorridas.reduce(0) { soma, corrida in
            let partes = corrida.time.split(separator: ":")
            if partes.count == 2, let m = Int(partes[0]), let s = Int(partes[1]) {
                return soma + m + (s / 60)
            }
            return soma + 30
        }
    }

    var body: some View {
        ZStack {
            LinearGradient.r2gBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // HEADER
                HStack {
                    Text("Histórico")
                        .font(.system(.largeTitle, design: .rounded))
                        .fontWeight(.black)
                        .foregroundColor(.primary)
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 12)

                
                VStack(spacing: 6) {
                    Text(String(format: "%.2f", distanciaTotalGeral))
                        .font(.system(size: 54, weight: .black, design: .rounded))
                        .foregroundStyle(LinearGradient.r2gPinkGradient)

                    Text("km acumulados")
                        .font(.headline)
                        .foregroundColor(.secondary)
                        .padding(.bottom, 12)

                    HStack(spacing: 0) {
                        MetricBlock(label: "Atividades", value: "\(todasAsCorridas.count)", unit: "treinos")
                        Divider()
                            .frame(width: 1, height: 35)
                            .background(Color.secondary.opacity(0.3))
                        MetricBlock(label: "Tempo Total", value: "\(tempoTotalMinutos)", unit: "min")
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity)
                .r2gCard()
                .padding(.horizontal, 16)

                // LISTA DE TODAS AS CORRIDAS REALIZADAS
                Text("SUAS CORRIDAS")
                    .font(.system(.caption, design: .rounded))
                    .fontWeight(.bold)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 8)

                ScrollView {
                    VStack(spacing: 12) {
                        if todasAsCorridas.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "shoeprints.fill")
                                    .font(.largeTitle)
                                    .foregroundColor(.secondary.opacity(0.4))
                                Text("Nenhuma corrida gravada ainda.\nComece a correr para ver o seu progresso!")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(.top, 40)
                        } else {
                            
                            ForEach(todasAsCorridas) { corrida in
                                HStack(spacing: 16) {
                                    ZStack {
                                        Circle()
                                            .fill(LinearGradient.r2gPinkGradient)
                                            .frame(width: 40, height: 40)
                                        Image(systemName: "figure.run")
                                            .font(.subheadline)
                                            .foregroundColor(.white)
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(corrida.location)
                                            .font(.system(.subheadline, design: .rounded))
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)
                                            .lineLimit(1)
                                        
                                        Text("\(corrida.date) às \(corrida.time)")
                                            .font(.caption2)
                                            .foregroundColor(.gray)
                                    }
                                    
                                    Spacer()
                                    
                                    Text(corrida.distance ?? "0.00 km")
                                        .font(.system(.subheadline, design: .rounded))
                                        .fontWeight(.black)
                                        .foregroundColor(.r2gOrange)
                                }
                                .padding(14)
                                .r2gCard()
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 110)
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            carregarHistoricoLocal()
        }
    }
    
    private func carregarHistoricoLocal() {
        if let data = corridasSalvasData,
           let decoded = try? JSONDecoder().decode([ScheduledRun].self, from: data) {
            self.todasAsCorridas = decoded.filter { $0.name == "Laís Saraiva" || $0.name == "Laís Saraiva Peixoto Costa" }
        }
    }
}

struct MetricBlock: View {
    let label: String
    let value: String
    let unit: String

    var body: some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            HStack(alignment: .lastTextBaseline, spacing: 3) {
                Text(value)
                    .font(.system(.title3, design: .rounded))
                    .fontWeight(.black)
                    .foregroundColor(.primary)
                Text(unit)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - GERENCIADOR DE GPS PARA RASTREAMENTO EM TEMPO REAL
class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    
    @Published var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: -8.05428, longitude: -34.95251),
        span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005)
    )
    
    @Published var rotaCoordenadas: [CLLocationCoordinate2D] = []
    @Published var estaRastreando = false
    @Published var distanciaTotal: Double = 0.0
    
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        manager.requestWhenInUseAuthorization()
    }
    
    func iniciarCorrida() {
        rotaCoordenadas.removeAll()
        distanciaTotal = 0.0
        estaRastreando = true
        manager.startUpdatingLocation()
    }
    
    func pararCorrida() {
        estaRastreando = false
        manager.stopUpdatingLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard estaRastreando, let novaLocalizacao = locations.last else { return }
        
        let coordenada = novaLocalizacao.coordinate
        
        withAnimation {
            region.center = coordenada
        }
        
        
        if let pontoAnterior = rotaCoordenadas.last {
            let locAnterior = CLLocation(latitude: pontoAnterior.latitude, longitude: pontoAnterior.longitude)
            let distanciaEmMetros = novaLocalizacao.distance(from: locAnterior)
            distanciaTotal += (distanciaEmMetros / 1000.0)
        }
        
        rotaCoordenadas.append(coordenada)
    }
}

// MARK: - SUA CORRIDA VIEW
struct SuaCorridaView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var locationManager = LocationManager()
    
    @State private var seconds = 0
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    @State private var telaBloqueada = false
    
    @AppStorage("perfil_nome") private var nomeUsuaria = "Laís Saraiva"
    @AppStorage("corridas_salvas_permanente") private var corridasSalvasData: Data?
    @AppStorage("feed_posts_permanente") private var feedPostsData: Data?

    var timeString: String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
    
    var paceString: String {
        guard locationManager.distanciaTotal > 0 else { return "0:00" }
        let paceSegundos = Double(seconds) / locationManager.distanciaTotal
        let pm = Int(paceSegundos) / 60
        let ps = Int(paceSegundos) % 60
        return String(format: "%d:%02d", pm, ps)
    }

    var body: some View {
        ZStack {
            LinearGradient.r2gBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // HEADER
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.headline)
                            .foregroundColor(.primary)
                            .padding(10)
                            .background(Circle().fill(.ultraThinMaterial))
                    }
                    Spacer()
                    Text("Sua Corrida")
                        .font(.system(.headline, design: .rounded))
                        .foregroundColor(.primary)
                    Spacer()
                    Color.clear.frame(width: 40)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 16)

                
                Map(position: .constant(.region(locationManager.region))) {
                    MapPolyline(coordinates: locationManager.rotaCoordenadas)
                        .stroke(LinearGradient.r2gPinkGradient, style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
                    
                    let coordenadaAtual = locationManager.rotaCoordenadas.last ?? locationManager.region.center
                    Annotation("Você", coordinate: coordenadaAtual) {
                        Image(systemName: "location.north.fill")
                            .font(.title2)
                            .foregroundColor(.r2gPink)
                            .shadow(color: .black.opacity(0.3), radius: 4)
                    }
                }
                .frame(height: 260)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.15), lineWidth: 1)
                )
                .padding(.horizontal, 16)

                
                HStack(spacing: 0) {
                    MetricBlock(label: "Distância", value: String(format: "%.2f", locationManager.distanciaTotal), unit: "km")
                    MetricBlock(label: "Tempo",     value: timeString, unit: "")
                    MetricBlock(label: "Ritmo",     value: paceString, unit: "min/km")
                }
                .padding(20)
                .r2gCard()
                .padding(.horizontal, 16)
                .padding(.top, 16)

                Spacer()

                // CONTROLES DE GRAVAÇÃO
                                HStack(spacing: 24) {
                                    
                                    // Button STOP
                                    Button {
                                        salvarCorridaNoHistoricoEFeed()
                                        locationManager.pararCorrida()
                                        seconds = 0
                                        dismiss()
                                    } label: {
                                        Image(systemName: "stop.fill")
                                            .font(.title2)
                                            .foregroundColor(.white)
                                            .frame(width: 56, height: 56)
                                            .background(seconds > 0 ? Color.red : Color.r2gSurface)
                                            .clipShape(Circle())
                                    }
                                    
                                    .disabled(seconds == 0 || telaBloqueada)
                                    .opacity(telaBloqueada ? 0.3 : 1.0)

                                    // Button PLAY / PAUSE
                                    Button {
                                        if locationManager.estaRastreando {
                                            locationManager.pararCorrida()
                                        } else {
                                            locationManager.iniciarCorrida()
                                        }
                                    } label: {
                                        Image(systemName: locationManager.estaRastreando ? "pause.fill" : "play.fill")
                                            .font(.title)
                                            .foregroundColor(.white)
                                            .frame(width: 74, height: 74)
                                            .background(LinearGradient.r2gPinkGradient)
                                            .clipShape(Circle())
                                            .shadow(color: .r2gPink.opacity(0.5), radius: 12)
                                    }
                                    
                                    .disabled(telaBloqueada)
                                    .opacity(telaBloqueada ? 0.3 : 1.0)

                                    // Button LOCK
                                    Button {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                            telaBloqueada.toggle()
                                        }
                                    } label: {
                                        Image(systemName: telaBloqueada ? "lock.fill" : "lock.open.fill")
                                            .font(.title2)
                                            .foregroundColor(telaBloqueada ? .r2gPink : .primary)
                                            .frame(width: 56, height: 56)
                                            .background(Color.r2gSurface)
                                            .clipShape(Circle())
                                            .overlay(
                                                Circle()
                                                    .stroke(telaBloqueada ? Color.r2gPink : Color.clear, lineWidth: 2)
                                            )
                                    }
                                }
                                .padding(.bottom, 48)
            }
        }
        .preferredColorScheme(.dark)
        .onReceive(timer) { _ in
            guard locationManager.estaRastreando else { return }
            seconds += 1
        }
        .onDisappear {
            locationManager.pararCorrida()
        }
    }

    private func salvarCorridaNoHistoricoEFeed() {
        guard locationManager.distanciaTotal > 0 else { return }
        
        let dataCore = Date()
        let formatterPost = DateFormatter()
        formatterPost.locale = Locale(identifier: "pt_BR")
        formatterPost.dateFormat = "dd 'de' MMMM 'de' yyyy 'às' HH:mm"
        
        let formatterAgenda = DateFormatter()
        formatterAgenda.dateFormat = "dd/MM"
        
        let formatterHora = DateFormatter()
        formatterHora.dateFormat = "HH:mm"

        // 1. Gravação no Histórico / Agenda Geral
        var listaCorridas: [ScheduledRun] = []
        if let data = corridasSalvasData, let decoded = try? JSONDecoder().decode([ScheduledRun].self, from: data) {
            listaCorridas = decoded
        }
        
        let novaCorridaAgendada = ScheduledRun(
            date: formatterAgenda.string(from: dataCore),
            time: formatterHora.string(from: dataCore),
            name: nomeUsuaria,
            location: "Circuito Urbano (GPS Live)",
            distance: String(format: "%.2f km", locationManager.distanciaTotal),
            avatarCount: 1,
            joined: true
        )
        listaCorridas.insert(novaCorridaAgendada, at: 0)
        if let encoded = try? JSONEncoder().encode(listaCorridas) {
            corridasSalvasData = encoded
        }

        // 2. Gravação no Feed
        var listaPosts: [FeedPost] = []
        if let dataFeed = feedPostsData, let decodedFeed = try? JSONDecoder().decode([FeedPost].self, from: dataFeed) {
            listaPosts = decodedFeed
        }
        
        let centro = locationManager.rotaCoordenadas.last ?? CLLocationCoordinate2D(latitude: -8.05428, longitude: -34.95251)
        
        let novoPostFeed = FeedPost(
            nome: nomeUsuaria,
            dataEHora: formatterPost.string(from: dataCore),
            localidade: "Recife, PE",
            km: String(format: "%.2f", locationManager.distanciaTotal),
            pace: paceString,
            fotoPerfil: nil,
            curtido: false,
            centroMapa: centro,
            rotaCoordenadas: locationManager.rotaCoordenadas,
            instagramURL: "https://www.instagram.com/"
        )
        listaPosts.insert(novoPostFeed, at: 0)
        if let encodedFeed = try? JSONEncoder().encode(listaPosts) {
            feedPostsData = encodedFeed
        }
    }
}

// MARK: - MODELO DE DADOS
struct ScheduledRun: Identifiable, Codable, Equatable {
    let id: UUID
    let date: String
    let time: String
    let name: String
    let location: String
    let distance: String?
    var avatarCount: Int
    var joined: Bool
    var participantesFotos: [String] = []
    var fotoCriadora: String? = nil
    
    init(id: UUID = UUID(), date: String, time: String, name: String, location: String, distance: String?, avatarCount: Int, joined: Bool, participantesFotos: [String] = [], fotoCriadora: String? = nil) {
        self.id = id
        self.date = date
        self.time = time
        self.name = name
        self.location = location
        self.distance = distance
        self.avatarCount = avatarCount
        self.joined = joined
        self.participantesFotos = participantesFotos
        self.fotoCriadora = fotoCriadora
    }
}

// MARK: - AGENDA VIEW
struct AgendaView: View {
    @State private var dataCompletaSelecionada = Date()
    @State private var showFullCalendar = false
    @State private var showCreateRun = false
    @State private var semanaAtivaIndex = 0
    
    @AppStorage("corridas_salvas_permanente") private var corridasSalvasData: Data?
    @State private var scheduledRuns: [ScheduledRun] = []
    
    let weekdays = ["D", "S", "T", "Q", "Q", "S", "S"]
    let calendar = Calendar.current
    
    var mesAnoFormatado: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: dataCompletaSelecionada).capitalized
    }
    
    func gerarDiasDaSemana(para diferencaSemanas: Int) -> [Date] {
        guard let dataBaseSemana = calendar.date(byAdding: .weekOfYear, value: diferencaSemanas, to: Date()),
              let inicioDaSemana = calendar.dateInterval(of: .weekOfYear, for: dataBaseSemana)?.start else {
            return []
        }
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: inicioDaSemana) }
    }
    
    func carregarCorridas() {
        
        if let data = corridasSalvasData,
           let decoded = try? JSONDecoder().decode([ScheduledRun].self, from: data) {
            self.scheduledRuns = decoded
        } else {
            let mockIniciais = [
                ScheduledRun(date: "27/05", time: "17:00", name: "Laís Saraiva", location: "Orla de Boa Viagem", distance: "5,0 km", avatarCount: 1, joined: false, participantesFotos: ["friend1", "friend2"], fotoCriadora: nil),
                
                ScheduledRun(date: "27/05", time: "10:00", name: "Mariana Silva", location: "Parque da Jaqueira", distance: "3,5 km", avatarCount: 2, joined: false, participantesFotos: ["friend1", "friend2", "friend3"], fotoCriadora: "mariana_perfil"),
                
                ScheduledRun(date: "28/05", time: "06:00", name: "Joana Maria", location: "UFPE - Cidade Universitária", distance: "4,0 km", avatarCount: 3, joined: false, participantesFotos: ["friend3"], fotoCriadora: "joana_perfil"),
                
                ScheduledRun(date: "29/05", time: "04:30", name: "Luiza Morais", location: "Orla de Boa Viagem", distance: "8,0 km", avatarCount: 4, joined: false, participantesFotos: ["friend1", "friend2"], fotoCriadora: "luiza_perfil"),
                
                ScheduledRun(date: "29/05", time: "06:00", name: "Maria Flor", location: "Parque das Graças", distance: "5,0 km", avatarCount: 5, joined: false, participantesFotos: ["friend1", "friend2"], fotoCriadora: "maria_perfil"),
            ]
            self.scheduledRuns = mockIniciais
            salvarCorridas(lista: mockIniciais)
        }
    }
    
    func salvarCorridas(lista: [ScheduledRun]) {
        if let encoded = try? JSONEncoder().encode(lista) {
            corridasSalvasData = encoded
        }
    }
    
    var body: some View {
        ZStack {
            LinearGradient.r2gBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Text("Agenda")
                        .font(.system(.largeTitle, design: .rounded))
                        .fontWeight(.black)
                        .foregroundColor(.primary)
                    Spacer()
                    
                    Button {
                        showFullCalendar = true
                    } label: {
                        HStack(spacing: 4) {
                            Text(mesAnoFormatado)
                                .font(.system(.subheadline, design: .rounded))
                                .fontWeight(.semibold)
                            Image(systemName: "chevron.down")
                                .font(.caption)
                        }
                        .foregroundColor(.r2gPink)
                    }
                    
                    Button {
                        showCreateRun = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.r2gPink)
                            .padding(.leading, 8)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)

                GeometryReader { geometry in
                    TabView(selection: $semanaAtivaIndex) {
                        ForEach(-1...1, id: \.self) { offset in
                            HStack(spacing: 0) {
                                ForEach(gerarDiasDaSemana(para: offset), id: \.self) { date in
                                    let diaDoMes = calendar.component(.day, from: date)
                                    let isSelected = calendar.isDate(date, inSameDayAs: dataCompletaSelecionada)
                                    
                                    Button {
                                        withAnimation(.spring(response: 0.3)) {
                                            dataCompletaSelecionada = date
                                        }
                                    } label: {
                                        VStack(spacing: 6) {
                                            Text(weekdays[calendar.component(.weekday, from: date) - 1])
                                                .font(.caption2)
                                                .foregroundColor(.secondary)
                                            Text("\(diaDoMes)")
                                                .font(.system(.body, design: .rounded))
                                                .fontWeight(.bold)
                                                .foregroundColor(isSelected ? .white : .secondary)
                                                .frame(width: 36, height: 36)
                                                .background(
                                                    isSelected ? AnyView(LinearGradient.r2gPinkGradient) : AnyView(Color.clear)
                                                )
                                                .clipShape(Circle())
                                        }
                                    }
                                    .frame(width: geometry.size.width / 7)
                                }
                            }
                            .tag(offset)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .onChange(of: semanaAtivaIndex) { oldValue, newValue in
                        if let novaDataSemana = calendar.date(byAdding: .weekOfYear, value: newValue, to: Date()) {
                            let diaDaSemanaAtual = calendar.component(.weekday, from: dataCompletaSelecionada)
                            if let dataSincronizada = calendar.date(bySetting: .weekday, value: diaDaSemanaAtual, of: novaDataSemana) {
                                dataCompletaSelecionada = dataSincronizada
                            }
                        }
                    }
                }
                .frame(height: 75)
                .padding(.vertical, 8)

                ScrollView {
                    VStack(spacing: 14) {
                        let formatter: DateFormatter = {
                            let f = DateFormatter()
                            f.dateFormat = "dd/MM"
                            return f
                        }()
                        let dataAlvoTexto = formatter.string(from: dataCompletaSelecionada)
                        
                        let filteredRuns = scheduledRuns.filter { $0.date == dataAlvoTexto }
                        
                        if filteredRuns.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "calendar.badge.clock")
                                    .font(.largeTitle)
                                    .foregroundColor(.secondary.opacity(0.5))
                                Text("Nenhum treino agendado para este dia.")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.top, 60)
                        } else {
                            ForEach($scheduledRuns) { $run in
                                if run.date == dataAlvoTexto {
                                    ScheduledRunCard(run: $run)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 100)
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            carregarCorridas()
        }
        .onChange(of: scheduledRuns) { oldValue, newValue in
            salvarCorridas(lista: newValue)
        }
        
        .sheet(isPresented: $showCreateRun) {
            CriarTreinoView { novoTreino in
                scheduledRuns.append(novoTreino)
            }
        }
        
        .sheet(isPresented: $showFullCalendar) {
            NavigationStack {
                VStack {
                    DatePicker("Selecione uma data", selection: $dataCompletaSelecionada, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .environment(\.locale, Locale(identifier: "pt_BR"))
                        .tint(Tema.rosaPrincipal)
                        .padding()
                    Spacer()
                }
                .background(Tema.fundoEscuro)
                .navigationTitle("Navegar")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Pronto") {
                            showFullCalendar = false
                            let semanasDeDiferenca = calendar.dateComponents([.weekOfYear], from: calendar.startOfDay(for: Date()), to: calendar.startOfDay(for: dataCompletaSelecionada)).weekOfYear ?? 0
                            semanaAtivaIndex = max(min(semanasDeDiferenca, 1), -1)
                        }
                        .foregroundColor(Tema.rosaPrincipal)
                        .fontWeight(.bold)
                    }
                }
            }
            .presentationDetents([.medium])
        }
    }
}

// MARK: - TELA DE CRIAR NOVO TREINO
struct CriarTreinoView: View {
    @Environment(\.dismiss) var dismiss
    
    @State private var dataSelecionada = Date()
    @State private var localCorrida = ""
    @State private var distanciaPretendida = ""
    
    @State private var posicaoMapa = MapCameraPosition.region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: -8.0374, longitude: -34.9036),
            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        )
    )
    
    @State private var coordenadaMarcada: CLLocationCoordinate2D? = nil
    @AppStorage("perfil_nome") private var nomeUsuaria = "Laís Saraiva"

    var onSave: (ScheduledRun) -> Void

    var body: some View {
        NavigationStack {
            ZStack {
                Tema.fundoEscuro.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        
                        VStack(alignment: .leading, spacing: 14) {
                            Text("QUANDO IRÁ CORRER?")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.secondary)
                            
                            DatePicker("Data do Treino", selection: $dataSelecionada, displayedComponents: .date)
                                .environment(\.locale, Locale(identifier: "pt_BR"))
                            
                            Divider().background(Color.secondary.opacity(0.3))
                            
                            DatePicker("Horário de Saída", selection: $dataSelecionada, displayedComponents: .hourAndMinute)
                        }
                        .padding()
                        .background(Color.r2gSurface)
                        .cornerRadius(16)
                        
                        VStack(alignment: .leading, spacing: 14) {
                            Text("DETALHES DO PERCURSO")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.secondary)
                            
                            HStack {
                                TextField("Local (Ex: Parque da Jaqueira)", text: $localCorrida, onCommit: {
                                    buscarEndereco(nomeDoLocal: localCorrida)
                                })
                                .padding()
                                .background(Color.r2gSurface)
                                .cornerRadius(12)
                                .foregroundColor(.white)
                                .tint(Tema.rosaPrincipal)
                                .submitLabel(.search)
                                
                                Button {
                                    buscarEndereco(nomeDoLocal: localCorrida)
                                } label: {
                                    Image(systemName: "magnifyingglass.circle.fill")
                                        .font(.title)
                                        .foregroundColor(.r2gPink)
                                }
                            }
                            
                            CampoTexto(placeholder: "Distância Estimada (Apenas números, ex: 5)", texto: $distanciaPretendida)
                                .keyboardType(.decimalPad)
                        }
                        
                        ZStack(alignment: .bottom) {
                            Map(position: $posicaoMapa) {
                                if let coordenada = coordenadaMarcada {
                                    Annotation(localCorrida, coordinate: coordenada) {
                                        Image(systemName: "figure.run.circle.fill")
                                            .font(.title)
                                            .foregroundColor(.r2gPink)
                                            .background(Color.white.clipShape(Circle()))
                                    }
                                }
                            }
                            .frame(height: 180)
                            
                            if !localCorrida.isEmpty {
                                Text(localCorrida)
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .padding(.vertical, 8)
                                    .frame(maxWidth: .infinity)
                                    .background(.ultraThinMaterial)
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
                        )
                        
                        Button {
                            let formatterData = DateFormatter()
                            formatterData.dateFormat = "dd/MM"
                            
                            let formatterHora = DateFormatter()
                            formatterHora.dateFormat = "HH:mm"
                            
                            var distanciaFinal: String? = nil
                            if !distanciaPretendida.isEmpty {
                                let textoLimpo = distanciaPretendida.trimmingCharacters(in: .whitespaces)
                                if textoLimpo.lowercased().hasSuffix("km") {
                                    distanciaFinal = textoLimpo
                                } else {
                                    distanciaFinal = "\(textoLimpo) km"
                                }
                            }
                            
                            let novoTreino = ScheduledRun(
                                date: formatterData.string(from: dataSelecionada),
                                time: formatterHora.string(from: dataSelecionada),
                                name: nomeUsuaria,
                                location: localCorrida.isEmpty ? "Local não informado" : localCorrida,
                                distance: distanciaFinal,
                                avatarCount: 1,
                                joined: false,
                                fotoCriadora: nil
                            )
                            
                            onSave(novoTreino)
                            dismiss()
                        } label: {
                            Text("AGENDAR CORRIDA")
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(LinearGradient.r2gPinkGradient)
                                .cornerRadius(25)
                                .shadow(color: Tema.rosaPrincipal.opacity(0.3), radius: 8, y: 4)
                        }
                        .padding(.top, 10)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Agendar Corrida")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") { dismiss() }
                        .foregroundColor(Tema.rosaPrincipal)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    func buscarEndereco(nomeDoLocal: String) {
        guard !nomeDoLocal.isEmpty else { return }
        
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = nomeDoLocal
        
        request.region = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: -8.0374, longitude: -34.9036),
            span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
        )
        
        let search = MKLocalSearch(request: request)
        search.start { response, error in
            if let mapItem = response?.mapItems.first {
                let coordenada = mapItem.location.coordinate
                
                withAnimation(.easeInOut(duration: 1.5)) {
                    self.coordenadaMarcada = coordenada
                    self.posicaoMapa = MapCameraPosition.region(
                        MKCoordinateRegion(
                            center: coordenada,
                            span: MKCoordinateSpan(latitudeDelta: 0.008, longitudeDelta: 0.008)
                        )
                    )
                }
            }
        }
    }
}

// MARK: - CARD DA AGENDA
struct ScheduledRunCard: View {
    @Binding var run: ScheduledRun
    @AppStorage("perfil_foto_data") private var perfilFotoData: Data?

    var maxMostrados: Int {
        min(run.avatarCount, 2)
    }
    
    var extras: Int {
        run.avatarCount - 2
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            
            // HEADER DO CARD
            HStack(alignment: .top, spacing: 14) {
                Group {
                    if run.name == "Laís Saraiva" || run.name == "Laís Saraiva Peixoto Costa", let data = perfilFotoData, let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage).resizable()
                    } else if let nomeFoto = run.fotoCriadora, let imagemAmiga = UIImage(named: nomeFoto) {
                        Image(uiImage: imagemAmiga).resizable()
                    } else {
                        ZStack {
                            LinearGradient(colors: [Color.r2gPink, Color.r2gPurpleLight], startPoint: .topLeading, endPoint: .bottomTrailing)
                            Text(run.name.prefix(1)).font(.system(.headline, design: .rounded)).fontWeight(.bold).foregroundColor(.white)
                        }
                    }
                }
                .scaledToFill()
                .frame(width: 46, height: 46)
                .clipShape(Circle())
                .overlay(Circle().stroke(LinearGradient.r2gPinkGradient, lineWidth: 2))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(run.name).font(.system(.headline, design: .rounded)).foregroundColor(.white)
                    HStack(spacing: 6) { Image(systemName: "calendar"); Text("\(run.date) às \(run.time)") }.font(.caption).foregroundColor(.secondary)
                    HStack(spacing: 6) { Image(systemName: "mappin.and.ellipse"); Text(run.location).lineLimit(1) }.font(.caption).foregroundColor(.secondary)
                }
                Spacer()
                if let dist = run.distance {
                    Text(dist).font(.system(.caption2, design: .rounded)).fontWeight(.bold).foregroundColor(.r2gTeal).padding(.horizontal, 10).padding(.vertical, 6).background(Color.r2gTeal.opacity(0.1)).cornerRadius(8)
                }
            }
            
            Divider().background(Color.secondary.opacity(0.2))
            
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    if run.avatarCount > 0 {
                        Text("Quem vai:")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                        
                        HStack(spacing: -10) {
                            ForEach(0..<maxMostrados, id: \.self) { index in
                                ZStack {
                                    Circle()
                                        .fill(index % 2 == 0 ? Color.r2gPink : Color.r2gPurpleLight)
                                        .frame(width: 28, height: 28)
                                    Image(systemName: "person.fill")
                                        .font(.system(size: 11))
                                        .foregroundColor(.white)
                                }
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color.r2gCardBg, lineWidth: 2.5))
                            }
                            
                            
                            if extras > 0 {
                                Text("+\(extras)")
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                                    .frame(width: 28, height: 28)
                                    .background(Color.r2gSurface)
                                    .clipShape(Circle())
                                    .overlay(Circle().stroke(Color.r2gCardBg, lineWidth: 2.5))
                            }
                        }
                    }
                }
                
                Spacer()
                
                // Botão Bora Juntas
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        run.joined.toggle()
                        run.avatarCount += run.joined ? 1 : -1
                    }
                } label: {
                    Text(run.joined ? "Confirmada" : "Bora Juntas")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(
                            Group {
                                if run.joined {
                                    Color.r2gSurface
                                } else {
                                    LinearGradient.r2gPinkGradient
                                }
                            }
                        )
                        .cornerRadius(16)
                }
            }
        }
        .padding(16)
        .r2gCard()
    }
}

// MARK: - MEU PERFIL VIEW
struct MeuPerfilView: View {
    @AppStorage("perfil_nome") private var nome = "Laís Saraiva Peixoto Costa"
    @AppStorage("perfil_email") private var email = "lsaraiva1305@gmail.com"
    @AppStorage("perfil_dataNascimento") private var dataNascimento = "13/05/2001"
    @AppStorage("perfil_instagram") private var instagram = "@laisaraiva_"
    @AppStorage("perfil_stravaUser") private var stravaUser = "Laís Saraiva"
    @AppStorage("perfil_foto_data") private var perfilFotoData: Data?
    
    @State private var showEditProfile = false
    @State private var inputImage: UIImage?
    @State private var perfilImage: Image? = nil
    @State private var showSourceDialog = false
    @State private var showCamera = false
    @State private var showGallery = false
    @State private var imageSelection: PhotosPickerItem?

    var body: some View {
        ZStack {
            LinearGradient.r2gBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 20) {
                    HStack {
                        Text("Meu Perfil").font(.system(.largeTitle, design: .rounded)).fontWeight(.black).foregroundColor(.primary)
                        Spacer()
                        Button { showEditProfile = true } label: { Image(systemName: "pencil").font(.subheadline).foregroundColor(.primary).padding(10).background(Color.r2gSurface).clipShape(Circle()) }
                    }.padding(.horizontal, 20).padding(.top, 20)

                    VStack(spacing: 16) {
                        ZStack(alignment: .bottomTrailing) {
                            Circle().fill(LinearGradient.r2gPurpleGradient).frame(width: 90, height: 90)
                                .overlay(
                                    Group {
                                        if let img = perfilImage { img.resizable().scaledToFill() }
                                        else { Image(systemName: "person.fill").font(.system(size: 45)).foregroundColor(.white) }
                                    }.frame(width: 90, height: 90).clipShape(Circle())
                                )
                            Button { showSourceDialog = true } label: { Circle().fill(LinearGradient.r2gPinkGradient).frame(width: 28, height: 28).overlay(Image(systemName: "camera.fill").font(.caption).foregroundColor(.white)) }
                        }
                        Text(nome).font(.system(.headline, design: .rounded)).fontWeight(.bold).foregroundColor(.primary)
                    }.padding(.vertical, 24).frame(maxWidth: .infinity).r2gCard().padding(.horizontal, 16)

                    VStack(spacing: 12) {
                        ProfileField(icon: "envelope.fill", label: "E-mail", value: email)
                        ProfileField(icon: "calendar", label: "Data de Nascimento", value: dataNascimento)
                        Link(destination: URL(string: "https://www.instagram.com/laisaraiva_")!) { ProfileField(icon: "at", label: "Instagram", value: instagram) }.buttonStyle(.plain)
                        Link(destination: URL(string: "https://strava.app.link")!) { ProfileField(icon: "figure.run", label: "Strava", value: stravaUser) }.buttonStyle(.plain)
                    }.padding(.horizontal, 16)

                    HStack(spacing: 12) {
                        MiniStatCard(label: "Corridas", value: "42")
                        MiniStatCard(label: "Km Total", value: "198")
                        MiniStatCard(label: "Amigas", value: "11")
                    }.padding(.horizontal, 16)
                    Spacer().frame(height: 100)
                }
            }
        }.preferredColorScheme(.dark).sheet(isPresented: $showEditProfile) { EditarPerfilView(nome: $nome, email: $email, dataNascimento: $dataNascimento, instagram: $instagram, strava: $stravaUser) }
        .confirmationDialog("Selecionar foto de perfil", isPresented: $showSourceDialog, titleVisibility: .visible) {
            Button("Tirar Foto") { showCamera = true }
            Button("Escolher da Fototeca") { showGallery = true }
        }
        .sheet(isPresented: $showCamera) { ImagePicker(image: $inputImage, sourceType: .camera).ignoresSafeArea().onDisappear(perform: loadImage) }
        .photosPicker(isPresented: $showGallery, selection: $imageSelection, matching: .images)
        .onChange(of: imageSelection) { _, newValue in Task { if let data = try? await newValue?.loadTransferable(type: Data.self), let uiImage = UIImage(data: data) { inputImage = uiImage; loadImage() } } }
        .onAppear { loadSavedImage() }
    }
    func loadImage() { guard let input = inputImage else { return }; perfilImage = Image(uiImage: input); if let data = input.jpegData(compressionQuality: 0.7) { perfilFotoData = data } }
    func loadSavedImage() { if let data = perfilFotoData, let uiImage = UIImage(data: data) { perfilImage = Image(uiImage: uiImage) } }
}

// MARK: - TELA DE EDIÇÃO DE PERFIL
struct EditarPerfilView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var nome: String
    @Binding var email: String
    @Binding var dataNascimento: String
    @Binding var instagram: String
    @Binding var strava: String
    var body: some View {
        NavigationStack {
            ZStack {
                Tema.fundoEscuro.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        VStack(spacing: 16) {
                            CampoTexto(placeholder: "Nome Comlpeto", texto: $nome)
                            CampoTexto(placeholder: "E-mail", texto: $email).keyboardType(.emailAddress)
                            CampoTexto(placeholder: "Data de Nascimento", texto: $dataNascimento)
                            CampoTexto(placeholder: "Instagram", texto: $instagram)
                            CampoTexto(placeholder: "Strava", texto: $strava)
                        }.padding(.horizontal, 20).padding(.top, 25)
                        Button { dismiss() } label: { Text("SALVAR ALTERAÇÕES").fontWeight(.bold).foregroundColor(.white).frame(maxWidth: .infinity).padding().background(Tema.rosaPrincipal).cornerRadius(25) }.padding(.horizontal, 20)
                    }
                }
            }.navigationTitle("Editar Perfil").navigationBarTitleDisplayMode(.inline)
        }
    }
}
// MARK: - COMPONENTES AUXILIARES DE SUPORTE
struct ProfileField: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.body)
                .foregroundColor(.r2gPink)
                .frame(width: 20)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.system(.subheadline, design: .rounded))
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
            }
            Spacer()
        }
        .padding(14)
        .r2gCard()
    }
}

struct MiniStatCard: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(.title2, design: .rounded))
                .fontWeight(.black)
                .foregroundStyle(LinearGradient.r2gPinkGradient)
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .r2gCard()
    }
}

#Preview("Agenda") { AgendaView() }
#Preview("Histórico") { HistoricoView() }
#Preview("Sua Corrida") { SuaCorridaView() }
#Preview("Meu Perfil") { MeuPerfilView() }
