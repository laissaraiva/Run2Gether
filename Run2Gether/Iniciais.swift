import SwiftUI

struct Iniciais: View {
    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                Tema.fundoEscuro.ignoresSafeArea()

                VStack(spacing: 30) {
                    Spacer()

                    // Logo
                    VStack(spacing: 16) {
                        Image("RUN2GETHER")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 400, height: 400)
                    }

                    Spacer()

                    // Botões Principais
                    VStack(spacing: 15) {
                        
                        NavigationLink(destination: LoginView()) {
                            Text("ENTRAR")
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Tema.rosaPrincipal)
                                .cornerRadius(25)
                        }

                        // Botão CRIAR CONTA
                        NavigationLink(destination: CadastroView()) {
                            Text("CRIAR CONTA")
                                .fontWeight(.bold)
                                .foregroundColor(Tema.rosaPrincipal)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .overlay(
                                    RoundedRectangle(cornerRadius: 25)
                                        .stroke(Tema.rosaPrincipal, lineWidth: 2)
                                )
                        }
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 50)
                }
            }
        }
    }
}

// MARK: - TELA DE LOGIN
struct LoginView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var email = ""
    @State private var senha = ""

    var body: some View {
        ZStack {
            Tema.fundoEscuro.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    Image("RUN2GETHER")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 200)
                        .padding(.top, 20)

                    // Campos de Credenciais
                    VStack(spacing: 14) {
                        CampoTexto(placeholder: "E-mail", texto: $email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                        
                        // Campo de senha
                        CampoSenha(placeholder: "Senha", texto: $senha)
                    }
                    .padding(.horizontal, 30)

                    Button {
                        authVM.login()
                    } label: {
                        Text("Entrar")
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Tema.rosaPrincipal)
                            .cornerRadius(25)
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 10)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationTitle("Entrar")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(Tema.roxoFundo, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }
}

// MARK: - Tela de Cadastro
struct CadastroView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var nome = ""
    @State private var email = ""
    @State private var dataNascimento = ""
    @State private var instagram = ""
    @State private var bairro = ""

    var body: some View {
        ZStack {
            Tema.fundoEscuro.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    Image("RUN2GETHER")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 200)
                        .padding(.top, 20)

                    // Campos
                    VStack(spacing: 14) {
                        CampoTexto(placeholder: "Nome Completo", texto: $nome)
                        CampoTexto(placeholder: "E-mail", texto: $email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                        CampoTexto(placeholder: "Data de Nascimento", texto: $dataNascimento)
                        CampoTexto(placeholder: "Instagram", texto: $instagram)
                        CampoTexto(placeholder: "Bairro", texto: $bairro)
                    }
                    .padding(.horizontal, 30)

                    Button {
                        authVM.login()
                    } label: {
                        Text("CRIAR CONTA")
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Tema.rosaPrincipal)
                            .cornerRadius(25)
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 10)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationTitle("Cadastro")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(Tema.roxoFundo, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }
}

// MARK: - Campo de Texto
struct CampoTexto: View {
    let placeholder: String
    @Binding var texto: String
    
    
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            
            if isFocused || !texto.isEmpty {
                Text(placeholder.uppercased())
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundColor(isFocused ? Tema.rosaPrincipal : .secondary)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .padding(.leading, 4)
            }
            
            // Campo de Entrada
            TextField("", text: $texto, prompt: Text(isFocused ? "" : placeholder).foregroundStyle(.white.opacity(0.8)))
                .focused($isFocused)
                .padding()
                .background(Color.r2gSurface)
                .cornerRadius(12)
                .foregroundColor(.white)
                .tint(Tema.rosaPrincipal)
        }
        
        .animation(.spring(response: 0.25, dampingFraction: 0.75), value: isFocused || !texto.isEmpty)
    }
}

// MARK: - Campo de Senha
struct CampoSenha: View {
    let placeholder: String
    @Binding var texto: String
    
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if isFocused || !texto.isEmpty {
                Text(placeholder.uppercased())
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundColor(isFocused ? Tema.rosaPrincipal : .secondary)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .padding(.leading, 4)
            }
            
            
            SecureField("", text: $texto, prompt: Text(isFocused ? "" : placeholder).foregroundStyle(.white.opacity(0.8)))
                .focused($isFocused)
                .padding()
                .background(Color.r2gSurface)
                .cornerRadius(12)
                .foregroundColor(.white)
                .tint(Tema.rosaPrincipal)
        }
        .animation(.spring(response: 0.25, dampingFraction: 0.75), value: isFocused || !texto.isEmpty)
    }
}
#Preview {
    Iniciais()
        .environmentObject(AuthViewModel())
}
