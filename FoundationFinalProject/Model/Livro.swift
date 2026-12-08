import Notion
import Foundation

import SwiftUI

@NotionPage("Livro")
struct NotionLivro: Identifiable {
    @NotionTitleProperty("Nome") var name: String
    @NotionProperty("Autor") var autor: String
    @NotionProperty("Capa") var capa: URL?
    @NotionProperty("Genero") var genero: [Genero]
    @NotionProperty("Sinopse") var sinopse: String
    @NotionProperty("Paginas") var pags: Double?
    @NotionProperty("Classificacao") var classif: Double?
}

struct Livro: Identifiable {
    let id = UUID() // ntn_b82709803235EAcxNtFVGmeW512xDu3GHoEEHDl8c0c5U7
    let name: String
    let autor: String
    let capa: URL?
    let genero: String
    let sinopse: String
    let pags: Int
    let classif: Int
}

enum Genero: String {
    case fantasia
    case romance
    case suspense
    case sobrenatural
    case acao
    case aventura
    case thriller
    case ficcaoCientifica
    case misterio
    case romancePolicial
    case dramaPsicologico
    case comedia
    case gotico
    case distopia
    case infantoJuvenil
}

enum Classificacao: Int {
    case livre
    case ten = 10
    case twelve = 12
    case fourteen = 14
    case sixteen = 16
    case eighteen = 18
}
