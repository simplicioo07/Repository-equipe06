
import SwiftUI
import Notion

struct ContentView: View {

    // TOKEN E DADOS DO NOTION

    // Token de acesso à API do Notion
    let bearerToken = ProcessInfo.processInfo.environment["BEARER_TOKEN"]

    // Lista que vai armazenar os livros vindos do Notion
    @State private var livros: [NotionLivro] = []

    // Controle de carregamento
    @State private var carregando = true

    // Armazena possíveis erros
    @State private var erro: String?


    // CORPO PRINCIPAL DA TELA INICIAL

    var body: some View {

        NavigationStack {

            ScrollView {

                VStack(alignment: .leading, spacing: 30) {

                    // Cabeçalho com nome do app
                    cabecalho

                    // Mensagem de erro, caso exista
                    if let erro = erro {
                        Text(erro)
                            .foregroundStyle(.red)
                    }

                    // Área de leitura atual
                    leituraAtual

                    // Área de recomendações
                    recomendacoes

                    // Área de outras opções
                    outrasOpcoes

                }
                .padding()
            }
            .navigationBarHidden(true)
        }

        .task {

            // Verifica se o token foi encontrado
            guard let bearerToken = bearerToken else {
                erro = "Token do Notion não encontrado."
                carregando = false
                return
            }

            do {

                // Cria o cliente para acessar o Notion
                let client = NotionClient(
                    bearerToken: bearerToken
                )

                // Busca os livros cadastrados na database
                let resultado = try await client.fetchPages(
                    ofType: NotionLivro.self
                )

                // Armazena os livros recebidos
                livros = resultado

                carregando = false

            } catch {

                // Armazena possíveis erros da consulta
                erro = "Erro ao carregar os livros: \(error.localizedDescription)"
                carregando = false
            }
        }
    }


    // CABEÇALHO DO APLICATIVO

    private var cabecalho: some View {

        HStack {

            VStack(alignment: .leading, spacing: 5) {

                // Nome do aplicativo
                Text("App de livros")
                    .font(.largeTitle)
                    .fontWeight(.bold)
            }

            Spacer()

            // Ícone do aplicativo
            Image(systemName: "books.vertical.fill")
                .font(.system(size: 30))
        }
    }


    // ÁREA DE LEITURA ATUAL

    private var leituraAtual: some View {

        VStack(alignment: .leading, spacing: 10) {

            // Título da seção
            Text("Leitura atual")
                .font(.title2)
                .fontWeight(.bold)

            // Área que contém a capa e as informações do livro
            HStack(spacing: 15) {

                // Capa do livro
                Image(" ")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 125, height: 180)
                    .clipped()
                    .cornerRadius(12)

                // Informações do livro
                VStack(alignment: .leading, spacing: 11) {

                    // Título do livro
                    Text("Título")
                        .font(.headline)

                    // Autor do livro
                    Text("Nome do autor")
                        .font(.subheadline)

                    // Barra de porcentagem de leitura
                    ProgressView(value: 0.67)

                    // Botão de atualização
                    Button(action: {}) {
                        Label("Atualizar", systemImage: "pencil")
                    }
                }
            }
        }
    }


    // ÁREA DE RECOMENDAÇÕES

    private var recomendacoes: some View {

        VStack(alignment: .leading, spacing: 15) {

            // Título da seção
            Text("Recomendações")
                .font(.title2)
                .fontWeight(.bold)

            // Lista horizontal de livros recomendados
            ScrollView(.horizontal, showsIndicators: false) {

                HStack(alignment: .top, spacing: 18) {

                    // Percorre os livros recebidos do Notion
                    ForEach(livros) { livro in

                        livroCard(
                            capa: livro.capa,
                            titulo: livro.name
                        )
                    }
                }
            }
        }
    }


    // ÁREA DE OUTRAS OPÇÕES

    private var outrasOpcoes: some View {

        VStack(alignment: .leading, spacing: 15) {

            // Título da seção
            Text("Outras opções")
                .font(.title2)
                .fontWeight(.bold)

            // Lista horizontal de outras sugestões
            ScrollView(.horizontal, showsIndicators: false) {

                HStack(alignment: .top, spacing: 18) {

                    // Percorre os livros recebidos do Notion
                    ForEach(livros) { livro in

                        livroCard(
                            capa: livro.capa,
                            titulo: livro.name
                        )
                    }
                }
            }
        }
    }


    // COMPONENTE DE CADA LIVRO

    // Função reutilizável para mostrar a capa e o título.
    // Recebe a URL da capa e o título do livro.

    private func livroCard(
        capa: URL?,
        titulo: String
    ) -> some View {

        VStack(spacing: 8) {

            // Carrega a capa do livro pela internet
            AsyncImage(url: capa) { fase in

                switch fase {

                case .empty:
                    ProgressView()

                case .success(let imagem):
                    imagem
                        .resizable()
                        .scaledToFill()

                case .failure:
                    Image(systemName: "book.closed")
                        .resizable()
                        .scaledToFit()

                @unknown default:
                    EmptyView()
                }

            }
            .frame(width: 125, height: 190)
            .clipped()
            .cornerRadius(12)

            // Nome do livro
            Text(titulo)
                .font(.subheadline)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(width: 125)
        }
    }
}


// PRÉ-VISUALIZAÇÃO

#Preview {
    ContentView()
}
