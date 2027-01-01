(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Coluna Condicional Adicionada" = Table.AddColumn(Origem, "Personalizado", each if Text.Contains([Id], "Table") then 1 else 0),
    #"Linhas Filtradas" = Table.SelectRows(#"Coluna Condicional Adicionada", each ([Personalizado] = 1)),
    #"Data Expandida" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8"}, {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8"}),
        #"Colunas Removidas" = Table.RemoveColumns(#"Data Expandida",{"Id", "Name", "Kind", "Personalizado"}),
    #"Personalização Adicionada" = Table.AddColumn(#"Colunas Removidas", "Personalizado", each let
    recordAtual = _,
    nomesColunas = Record.FieldNames(recordAtual),
    // Criamos a lista de letras que queremos procurar
    listaLetras = {"a".."z"} & {"A".."Z"},

    colunasCandidatas = List.Select(nomesColunas, each
        let
            valorCelula = Record.Field(recordAtual, _), // Base de Dados
            valorComoTexto = Text.From(valorCelula), // Garantir que seja texto
            naoEhNuloOuVazio = (valorCelula <> null and valorComoTexto <> ""), // Auto explicativo
            verificacaoLetras = List.Transform(listaLetras, each try Text.Contains(valorComoTexto, _) otherwise false), //Verifica se te alguma letra da listaLetras
            contemLetra = List.AnyTrue(verificacaoLetras), //anyTrue da verificação de letras
            naoEhData = try Date.From(valorComoTexto, "pt-BR") otherwise null = null, // Garante que não seja data
            naoEhValor = not (try Text.Contains(valorComoTexto, ",") otherwise false) // Garante que não seja confundido com um valor
        in
            naoEhNuloOuVazio and contemLetra and naoEhData and naoEhValor 
    )
in
    if List.Count(colunasCandidatas) > 0 then Record.Field(_, colunasCandidatas{0}) else null),
    #"Personalização Adicionada1" = Table.AddColumn(#"Personalização Adicionada", "Personalizar.1", each let
    recordAtual = _,
    nomesColunas = Record.FieldNames(recordAtual),
    colunasCandidatas = List.Select(nomesColunas, each
        let
            valorCelula = Record.Field(recordAtual, _),
            ehTexto = Value.Is(valorCelula, type text)
        in
            ehTexto and Text.Contains(valorCelula, ",")
    )
in
    if List.Count(colunasCandidatas) > 0 then Record.Field(_, colunasCandidatas{0}) else null),
    #"Personalizado Adicionado2" = Table.AddColumn(#"Personalização Adicionada1", "Personalizado.2", each let
    valoresDaLinha = Record.FieldValues(_),

    verificacao = List.Transform(valoresDaLinha, each try Text.Contains(_, "Saldo final") otherwise false),

    resultado = List.AnyTrue(verificacao)
in
    if resultado = true then "1" else null),
    #"Erros Removidos1" = Table.RemoveRowsWithErrors(#"Personalizado Adicionado2", {"Personalizado"}),
    #"Preenchido para Baixo1" = Table.FillDown(#"Erros Removidos1",{"Personalizado.2"}),
    #"Linhas Filtradas5" = Table.SelectRows(#"Preenchido para Baixo1", each ([Personalizado.2] = null)),
    #"Erros Removidos3" = Table.RemoveRowsWithErrors(#"Linhas Filtradas5", {"Personalizado.2"}),
    #"Colunas Removidas1" = Table.RemoveColumns(#"Erros Removidos3",{"Personalizado.2"}),
    #"Tipo Alterado2" = Table.TransformColumnTypes(#"Colunas Removidas1",{{"Column1", type date}}),
    #"Erros Substituídos1" = Table.ReplaceErrorValues(#"Tipo Alterado2", {{"Column1", null}}),
    #"Tipo Alterado" = Table.TransformColumnTypes(#"Erros Substituídos1",{{"Personalizar.1", Currency.Type}}),
    #"Erros Removidos2" = Table.RemoveRowsWithErrors(#"Tipo Alterado", {"Personalizar.1"}),
    #"Linhas Filtradas3" = Table.SelectRows(#"Erros Removidos2", each ([Personalizado] <> null)),
    #"Preenchido Abaixo" = Table.FillDown(#"Linhas Filtradas3",{"Column1"}),
    #"Linhas Filtradas4" = Table.SelectRows(#"Preenchido Abaixo", each ([Column1] <> null)),
    #"Linhas Filtradas1" = Table.SelectRows(#"Linhas Filtradas4", each ([Personalizar.1] <> null)),
    #"Colunas Renomeadas" = Table.RenameColumns(#"Linhas Filtradas1",{{"Personalizar.1", "Valor"}, {"Personalizado", "Lançamentos"}, {"Column1", "Data"}}),
    #"Tipo Alterado1" = Table.TransformColumnTypes(#"Colunas Renomeadas",{{"Valor", Currency.Type}}),
    #"Erros Removidos" = Table.RemoveRowsWithErrors(#"Tipo Alterado1", {"Valor"}),
    #"Personalizado Adicionado6" = Table.AddColumn(#"Erros Removidos", "Débito", each if [Valor] < 0 then [Valor] else null),
    #"Personalizado Adicionado7" = Table.AddColumn(#"Personalizado Adicionado6", "Crédito", each if [Valor] > 0 then [Valor] else null),
    #"Colunas Removidas2" = Table.RemoveColumns(#"Personalizado Adicionado7",{"Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8"}),
    #"Tipo Alterado3" = Table.TransformColumnTypes(#"Colunas Removidas2",{{"Crédito", Currency.Type}, {"Débito", Currency.Type}}),
    #"Linhas Filtradas2" = Table.SelectRows(#"Tipo Alterado3", each not Text.Contains([Lançamentos], "saldo", Comparer.OrdinalIgnoreCase)),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Linhas Filtradas2",{"Data", "Lançamentos", "Débito", "Crédito", "Valor"})

in
    #"Colunas Reordenadas"
