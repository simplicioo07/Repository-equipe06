import SwiftUI
import Notion

// Alias para manter compatibilidade caso a ContentView chame LivroDetalheView
typealias LivroDetalheView = LivroRowView

enum StatusLeituraEstante: String, CaseIterable {
    case lido = "Lido"
    case lendo = "Lendo"
    case queroLer = "Quero ler"
}

struct LivroRowView: View {
    @Environment(\.dismiss) private var dismiss

    let livro: NotionLivro
    var onComecarALer: (() -> Void)? = nil

    @State private var mostrandoSheetEstante = false
    @State private var statusAtual: StatusLeituraEstante? = nil

    // Cores do Figma
    private let corFundoRoxo = Color(red: 0.12, green: 0.03, blue: 0.14)
    private let corCardRoxo = Color(red: 0.22, green: 0.08, blue: 0.24)
    private let corLaranja = Color(red: 0.84, green: 0.45, blue: 0.16)
    private let corMarromEscuro = Color(red: 0.55, green: 0.23, blue: 0.04)
    private let corPilulaLilas = Color(red: 0.78, green: 0.56, blue: 0.73)

    // Puxa os gêneros do banco de dados
    private var textoGenero: String {
        if livro.genero.isEmpty {
            return "Sem gênero"
        }
        return livro.genero
            .map { String(describing: $0).capitalized }
            .joined(separator: ", ")
    }

    // Puxa a quantidade de páginas do banco de dados
    private var textoPaginas: String {
        if let pags = livro.pags, pags > 0 {
            return "\(Int(pags)) págs"
        }
        return "0 págs"
    }

    // Puxa a classificação indicativa do banco de dados
    private var textoClassificacao: String {
        if let classif = livro.classif {
            let idade = Int(classif)
            return idade == 0 ? "Livre" : "+\(idade)"
        }
        return "Livre"
    }

    // Cor do botão principal conforme o status escolhido na estante
    private var corBotaoPrincipal: Color {
        switch statusAtual {
        case .lido:
            return corPilulaLilas
        case .lendo:
            return corLaranja
        case .queroLer:
            return corMarromEscuro
        case nil:
            return corLaranja
        }
    }

    // Chave única para salvar o status desse livro no aparelho
    private var chaveStorageLivro: String {
        "estante_status_\(livro.name)"
    }

    var body: some View {
        ZStack(alignment: .topLeading) {

            corFundoRoxo
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {

                    // CAPA CENTRALIZADA
                    AsyncImage(url: livro.capa) { fase in
                        switch fase {
                        case .empty:
                            ProgressView()
                                .tint(.white)
                        case .success(let imagem):
                            imagem
                                .resizable()
                                .scaledToFill()
                        case .failure:
                            Image(systemName: "book.closed")
                                .resizable()
                                .scaledToFit()
                                .padding(30)
                                .foregroundStyle(.white.opacity(0.6))
                        @unknown default:
                            EmptyView()
                        }
                    }
                    .frame(width: 170, height: 255)
                    .background(Color.white.opacity(0.08))
                    .clipped()
                    .cornerRadius(14)
                    .shadow(color: .black.opacity(0.45), radius: 12, y: 6)
                    .padding(.top, 24)

                    // CARD 1: TÍTULO, AUTOR E BOTÃO QUE ABRE O SHEET DA ESTANTE
                    VStack(alignment: .leading, spacing: 14) {

                        VStack(alignment: .leading, spacing: 4) {
                            Text(livro.name)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)

                            Text("de \(livro.autor)")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.8))
                        }

                        Button {
                            mostrandoSheetEstante = true
                        } label: {
                            HStack(spacing: 6) {
                                if let status = statusAtual {
                                    Text("Na estante: \(status.rawValue)")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)

                                    Image(systemName: "checkmark")
                                        .font(.subheadline.bold())
                                } else {
                                    Text("Adicionar a estante")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)

                                    Image(systemName: "plus")
                                        .font(.subheadline.bold())
                                }
                            }
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(corBotaoPrincipal)
                            .clipShape(Capsule())
                        }
                    }
                    .padding(20)
                    .background(corCardRoxo)
                    .cornerRadius(22)

                    // CARD 2: SINOPSE + PÍLULAS CONECTADAS AO BANCO DE DADOS
                    VStack(alignment: .leading, spacing: 14) {

                        Text("Sinopse")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)

                        Text(livro.sinopse.isEmpty ? "Sem sinopse cadastrada." : livro.sinopse)
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.85))
                            .lineSpacing(4)

                        // Pílulas inferiores com os dados reais do Notion
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {

                                // Pílula Gênero (Lilás)
                                Text(textoGenero)
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(corPilulaLilas)
                                    .clipShape(Capsule())

                                // Pílula Quantidade de páginas (Laranja)
                                Text(textoPaginas)
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(corLaranja)
                                    .clipShape(Capsule())

                                // Pílula Classificação (Marrom escuro)
                                Text(textoClassificacao)
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(corMarromEscuro)
                                    .clipShape(Capsule())
                            }
                        }
                        .padding(.top, 4)
                    }
                    .padding(20)
                    .background(corCardRoxo)
                    .cornerRadius(22)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }

            // BOTÃO CIRCULAR LARANJA DE VOLTAR
            Button {
                dismiss()
            } label: {
                Image(systemName: "arrow.left")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 46, height: 46)
                    .background(corLaranja)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.35), radius: 6, y: 3)
            }
            .padding(.leading, 20)
            .padding(.top, 12)
        }
        .navigationBarHidden(true)
        .onAppear {
            // Carrega se esse livro já estava salvo na estante
            if let salvo = UserDefaults.standard.string(forKey: chaveStorageLivro),
               let status = StatusLeituraEstante(rawValue: salvo) {
                statusAtual = status
            }
        }
        .sheet(isPresented: $mostrandoSheetEstante) {
            AdicionarEstanteSheet { statusEscolhido in
                withAnimation {
                    statusAtual = statusEscolhido
                }
                // Salva na estante do dispositivo
                UserDefaults.standard.set(statusEscolhido.rawValue, forKey: chaveStorageLivro)

                // Se marcou como "Lendo", define como Leitura Atual na tela inicial
                if statusEscolhido == .lendo {
                    onComecarALer?()
                }
            }
            .presentationDetents([.fraction(0.42)])
            .presentationCornerRadius(32)
            .presentationBackground(.ultraThinMaterial)
        }
    }
}


// SHEET "ADICIONAR A ESTANTE" (IGUAL AO FIGMA)

struct AdicionarEstanteSheet: View {
    @Environment(\.dismiss) private var dismiss

    var onSelecionarStatus: (StatusLeituraEstante) -> Void

    private let corLido = Color(red: 0.78, green: 0.45, blue: 0.67)
    private let corLendo = Color(red: 0.84, green: 0.45, blue: 0.16)
    private let corQueroLer = Color(red: 0.55, green: 0.16, blue: 0.02)
    private let corTextoTitulo = Color(red: 0.35, green: 0.05, blue: 0.08)

    var body: some View {
        VStack(spacing: 16) {

            // CABEÇALHO DO SHEET (Botão X na esquerda + Título centralizado)
            ZStack {
                Text("Adicionar a estante")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundStyle(corTextoTitulo)

                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.black)
                            .frame(width: 40, height: 40)
                            .background(Color.black.opacity(0.18))
                            .clipShape(Circle())
                    }

                    Spacer()
                }
            }
            .padding(.top, 8)
            .padding(.bottom, 6)

            // BOTÃO 1: MARCAR COMO LIDO
            Button {
                onSelecionarStatus(.lido)
                dismiss()
            } label: {
                Text("Marcar como Lido")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(corLido)
                    .clipShape(Capsule())
            }

            // BOTÃO 2: MARCAR COMO LENDO
            Button {
                onSelecionarStatus(.lendo)
                dismiss()
            } label: {
                Text("Marcar como Lendo")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(corLendo)
                    .clipShape(Capsule())
            }

            // BOTÃO 3: MARCAR COMO QUERO LER
            Button {
                onSelecionarStatus(.queroLer)
                dismiss()
            } label: {
                Text("Marcar como Quero ler")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(corQueroLer)
                    .clipShape(Capsule())
            }

            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
    }
}
