import SwiftUI
import Notion

struct ContentView: View {

    let bearerToken = ProcessInfo.processInfo.environment["BEARER_TOKEN"]

    @State private var livros: [NotionLivro] = []
    @State private var carregando = true
    @State private var erro: String?

    // ESTADOS DA LEITURA ATUAL (salvos automaticamente no dispositivo)
    @State private var livroAtualID: NotionLivro.ID?
    @AppStorage("paginaAtual") private var paginaAtual: Int = 0
    @AppStorage("resenhaSalva") private var resenha: String = ""
    @AppStorage("notaSalva") private var nota: Int = 0
    @State private var mostrandoAtualizacao = false

    // CONTROLE DE NAVEGAÇÃO DA BARRA INFERIOR
    @State private var abaSelecionada: AbaInferior = .livros
    @State private var irParaPesquisa = false

    enum AbaInferior {
        case livros
        case estante
    }

    // PALETA DE CORES DO FIGMA
    private let corFundoRoxo = Color(red: 0.12, green: 0.03, blue: 0.14)
    private let corCardRoxo = Color(red: 0.22, green: 0.08, blue: 0.24)
    private let corBarraFundo = Color(red: 0.96, green: 0.89, blue: 0.93)
    private let corBarraPreenchida = Color(red: 0.78, green: 0.56, blue: 0.73)
    private let corLaranja = Color(red: 0.84, green: 0.45, blue: 0.16)
    private let corTabBar = Color(red: 0.24, green: 0.14, blue: 0.26)

    // Busca o livro completo com base no ID selecionado
    private var livroAtual: NotionLivro? {
        livros.first { $0.id == livroAtualID } ?? livros.first
    }

    // Filtra os livros removendo o que está sendo lido no momento
    private var livrosDisponiveis: [NotionLivro] {
        guard let atual = livroAtual else { return livros }
        return livros.filter { $0.id != atual.id }
    }

    // Puxa o total de páginas direto de 'pags' (Double?) do Notion
    private var totalPaginasDoLivro: Int {
        Int(livroAtual?.pags ?? 0)
    }

    // Calcula a porcentagem (entre 0.0 e 1.0) para a barra
    private var progressoLeitura: Double {
        guard totalPaginasDoLivro > 0 else { return 0 }
        return min(max(Double(paginaAtual) / Double(totalPaginasDoLivro), 0), 1)
    }

    var body: some View {

        NavigationStack {

            ZStack(alignment: .bottom) {

                // FUNDO ROXO ESCURO DO FIGMA
                corFundoRoxo
                    .ignoresSafeArea()

                // CONTEÚDO PRINCIPAL (TROCA ENTRE LIVROS E ESTANTE)
                if abaSelecionada == .livros {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 28) {

                            if let erro = erro {
                                Text(erro)
                                    .foregroundStyle(.red)
                                    .font(.footnote)
                            }

                            leituraAtual

                            recomendacoes

                            outrasOpcoes
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 110)
                    }
//                } else {
//                    Estante()
                }

                // BARRA FLUTUANTE INFERIOR (LIVROS | ESTANTE + LUPA)
                barraInferior
            }
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $irParaPesquisa) {
                PesquisaPlaceholderView()
            }
        }
        .preferredColorScheme(.dark)
        .task {

            guard let bearerToken = bearerToken else {
                erro = "Token do Notion não encontrado."
                carregando = false
                return
            }

            do {

                let client = NotionClient(
                    bearerToken: bearerToken
                )

                let resultado = try await client.fetchPages(
                    ofType: NotionLivro.self
                )

                livros = resultado

                if livroAtualID == nil {
                    livroAtualID = resultado.first?.id
                }

                carregando = false

            } catch {

                erro = "Erro ao carregar os livros: \(error.localizedDescription)"
                carregando = false
            }
        }
    }


    // LEITURA ATUAL

    private var leituraAtual: some View {

        VStack(spacing: 14) {

            Text("Leitura atual")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .center)

            if let livro = livroAtual {

                let totalPags = Int(livro.pags ?? 0)
                let porcentagemInt = Int(progressoLeitura * 100)

                HStack(spacing: 16) {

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
                                .padding()
                                .foregroundStyle(.white.opacity(0.6))
                        @unknown default:
                            EmptyView()
                        }
                    }
                    .frame(width: 118, height: 175)
                    .background(Color.white.opacity(0.08))
                    .clipped()
                    .cornerRadius(12)

                    VStack(alignment: .leading, spacing: 10) {

                        Text(livro.name)
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                            .lineLimit(2)

                        Text("de \(livro.autor)")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.75))

                        // BARRA DE PROGRESSO CUSTOMIZADA COM PORCENTAGEM DENTRO
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(corBarraFundo)

                                Capsule()
                                    .fill(corBarraPreenchida)
                                    .frame(width: max(geo.size.width * progressoLeitura, porcentagemInt > 0 ? 36 : 0))

                                Text("\(porcentagemInt)%")
                                    .font(.caption2)
                                    .fontWeight(.bold)
                                    .foregroundStyle(porcentagemInt >= 45 ? .white : corFundoRoxo)
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        .frame(height: 22)
                        .padding(.top, 2)

                        // BOTÃO LARANJA EM FORMATO DE PÍLULA
                        Button {
                            mostrandoAtualizacao = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "pencil")
                                    .font(.caption.bold())
                                Text("Atualizar")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                            }
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(corLaranja)
                            .clipShape(Capsule())
                        }
                        .padding(.top, 2)
                    }
                }
                .padding(16)
                .background(corCardRoxo)
                .cornerRadius(22)
                .sheet(isPresented: $mostrandoAtualizacao) {
                    AtualizarLeituraSheet(
                        tituloLivro: livro.name,
                        autorLivro: livro.autor,
                        totalPaginas: totalPags,
                        paginaAtual: $paginaAtual,
                        resenha: $resenha,
                        nota: $nota
                    )
                    .presentationDetents([.fraction(0.72), .large])
                    .presentationCornerRadius(28)
                }

            } else if carregando {
                ProgressView("Carregando leitura atual...")
                    .tint(.white)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 150)
                    .background(corCardRoxo)
                    .cornerRadius(22)
            } else {
                Text("Nenhum livro disponível.")
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
    }


    // RECOMENDAÇÕES (CHAMA A LivroDetalheView DO OUTRO ARQUIVO)

    private var recomendacoes: some View {

        VStack(alignment: .leading, spacing: 14) {

            Text("Recomendações")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(.white)

            ScrollView(.horizontal, showsIndicators: false) {

                HStack(alignment: .top, spacing: 14) {

                    ForEach(livrosDisponiveis) { livro in

                        NavigationLink {
                            LivroDetalheView(
                                livro: livro,
                                onComecarALer: {
                                    livroAtualID = livro.id
                                    paginaAtual = 0
                                }
                            )
                        } label: {
                            livroCard(
                                capa: livro.capa,
                                titulo: livro.name
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }


    // OUTRAS OPÇÕES (CHAMA A LivroDetalheView DO OUTRO ARQUIVO)

    private var outrasOpcoes: some View {

        VStack(alignment: .leading, spacing: 14) {

            Text("Outras opções")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(.white)

            ScrollView(.horizontal, showsIndicators: false) {

                HStack(alignment: .top, spacing: 14) {

                    ForEach(livrosDisponiveis) { livro in

                        NavigationLink {
                            LivroDetalheView(
                                livro: livro,
                                onComecarALer: {
                                    livroAtualID = livro.id
                                    paginaAtual = 0
                                }
                            )
                        } label: {
                            livroCard(
                                capa: livro.capa,
                                titulo: livro.name
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }


    // COMPONENTE DE CADA LIVRO

    private func livroCard(
        capa: URL?,
        titulo: String
    ) -> some View {

        VStack(spacing: 8) {

            AsyncImage(url: capa) { fase in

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
                        .padding(24)
                        .foregroundStyle(.white.opacity(0.6))

                @unknown default:
                    EmptyView()
                }

            }
            .frame(width: 112, height: 168)
            .background(Color.white.opacity(0.08))
            .clipped()
            .cornerRadius(12)

            Text(titulo)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(width: 112)
        }
    }


    // BARRA INFERIOR FLUTUANTE (LIVROS | ESTANTE + PESQUISA)

    private var barraInferior: some View {
        HStack(spacing: 14) {

            HStack(spacing: 0) {

                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        abaSelecionada = .livros
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "book.fill")
                            .font(.system(size: 18))
                        Text("Livros")
                            .font(.caption2)
                            .fontWeight(.semibold)
                    }
                    .foregroundStyle(abaSelecionada == .livros ? corLaranja : .white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        abaSelecionada == .livros
                        ? Color.white.opacity(0.12)
                        : Color.clear
                    )
                    .clipShape(Capsule())
                }

                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        abaSelecionada = .estante
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "books.vertical.fill")
                            .font(.system(size: 18))
                        Text("Estante")
                            .font(.caption2)
                            .fontWeight(.semibold)
                    }
                    .foregroundStyle(abaSelecionada == .estante ? corLaranja : .white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        abaSelecionada == .estante
                        ? Color.white.opacity(0.12)
                        : Color.clear
                    )
                    .clipShape(Capsule())
                }
            }
            .padding(5)
            .background(corTabBar.opacity(0.95))
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.4), radius: 10, y: 4)

            Button {
                irParaPesquisa = true
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 60, height: 60)
                    .background(corTabBar.opacity(0.95))
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.4), radius: 10, y: 4)
            }
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 8)
    }
}


// TELA PROVISÓRIA DE PESQUISA

struct PesquisaPlaceholderView: View {
    var body: some View {
        ZStack {
            Color(red: 0.12, green: 0.03, blue: 0.14)
                .ignoresSafeArea()

            VStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 44))
                    .foregroundStyle(Color(red: 0.84, green: 0.45, blue: 0.16))
                Text("Pesquisa")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                Text("Tela de Pesquisa em construção")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .navigationTitle("Pesquisa")
        .navigationBarTitleDisplayMode(.inline)
    }
}


// SHEET DE ATUALIZAÇÃO

struct AtualizarLeituraSheet: View {
    @Environment(\.dismiss) private var dismiss

    let tituloLivro: String
    let autorLivro: String
    let totalPaginas: Int

    @Binding var paginaAtual: Int
    @Binding var resenha: String
    @Binding var nota: Int

    @State private var paginaTexto: String = ""
    @State private var resenhaTexto: String = ""
    @State private var notaSelecionada: Int = 0

    private let corCardLilas = Color(red: 0.78, green: 0.56, blue: 0.73)
    private let corBotaoLaranja = Color(red: 0.84, green: 0.45, blue: 0.16)
    private let corFundoSheet = Color(red: 0.96, green: 0.96, blue: 0.97)

    private var porcentagemCalculada: Int {
        let pag = Int(paginaTexto) ?? 0
        guard totalPaginas > 0 else { return 0 }
        return min(max(Int((Double(pag) / Double(totalPaginas)) * 100), 0), 100)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {

                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.black)
                            .frame(width: 42, height: 42)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
                    }

                    Spacer()

                    Text("Atualizar")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.black)

                    Spacer()

                    Button {
                        salvarAlteracoes()
                        dismiss()
                    } label: {
                        Image(systemName: "checkmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 42, height: 42)
                            .background(corBotaoLaranja)
                            .clipShape(Circle())
                            .shadow(color: corBotaoLaranja.opacity(0.3), radius: 4, y: 2)
                    }
                }
                .padding(.bottom, 4)

                VStack(alignment: .leading, spacing: 2) {
                    Text(tituloLivro)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundStyle(.black)

                    Text("de \(autorLivro)")
                        .font(.subheadline)
                        .italic()
                        .foregroundStyle(.black.opacity(0.75))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(corCardLilas)
                .cornerRadius(16)

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Páginas")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.black)

                        Spacer()

                        Text("\(porcentagemCalculada)%")
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundStyle(.black)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.white.opacity(0.35))
                            .cornerRadius(8)
                    }

                    Divider()
                        .background(Color.black.opacity(0.2))

                    HStack(spacing: 8) {
                        TextField("Página atual", text: $paginaTexto)
                            .keyboardType(.numberPad)
                            .font(.subheadline)
                            .foregroundStyle(.black)
                            .padding(8)
                            .background(Color.white.opacity(0.25))
                            .cornerRadius(8)
                            .frame(maxWidth: 110)

                        Text("de \(totalPaginas) páginas")
                            .font(.subheadline)
                            .foregroundStyle(.black.opacity(0.75))

                        Spacer()
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(corCardLilas)
                .cornerRadius(16)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Resenha")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.black)

                    Divider()
                        .background(Color.black.opacity(0.2))

                    TextField("Insira texto", text: $resenhaTexto, axis: .vertical)
                        .lineLimit(3...6)
                        .font(.subheadline)
                        .foregroundStyle(.black)
                        .frame(minHeight: 55, alignment: .topLeading)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(corCardLilas)
                .cornerRadius(16)

                HStack {
                    Text("Nota")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.black)

                    Spacer()

                    HStack(spacing: 6) {
                        ForEach(1...5, id: \.self) { estrela in
                            Button {
                                if notaSelecionada == estrela {
                                    notaSelecionada = 0
                                } else {
                                    notaSelecionada = estrela
                                }
                            } label: {
                                Image(systemName: estrela <= notaSelecionada ? "star.fill" : "star")
                                    .font(.system(size: 20))
                                    .foregroundStyle(.black)
                                    .padding(2)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(corCardLilas)
                .cornerRadius(16)
            }
            .padding(20)
        }
        .background(corFundoSheet.ignoresSafeArea())
        .onAppear {
            paginaTexto = "\(paginaAtual)"
            resenhaTexto = resenha
            notaSelecionada = nota
        }
    }

    private func salvarAlteracoes() {
        let novaPagina = Int(paginaTexto) ?? paginaAtual
        paginaAtual = min(max(novaPagina, 0), max(totalPaginas, 1))
        resenha = resenhaTexto
        nota = notaSelecionada
    }
}

#Preview {
    ContentView()
}
