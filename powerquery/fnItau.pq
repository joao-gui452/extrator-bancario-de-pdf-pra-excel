(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Coluna Condicional Adicionada" = Table.AddColumn(Origem, "Personalizado", each if Text.Contains([Id], "Table") then 1 else 0),
    #"Linhas Filtradas" = Table.SelectRows(#"Coluna Condicional Adicionada", each ([Personalizado] = 1)),
    #"Data Expandida" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6"}, {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6"}),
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
    #"Personalização Adicionada2" = Table.AddColumn(#"Personalização Adicionada", "Personalizar", each if [Column3] = null then [Personalizado] else [Personalizado] & " - " & [Column3]),
    #"Colunas Removidas3" = Table.RemoveColumns(#"Personalização Adicionada2",{"Personalizado"}),
    #"Colunas Renomeadas1" = Table.RenameColumns(#"Colunas Removidas3",{{"Personalizar", "Personalizado"}}),
    #"Personalização Adicionada1" = Table.AddColumn(#"Colunas Renomeadas1", "Personalizar.1", each let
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
    #"Tipo Alterado2" = Table.TransformColumnTypes(#"Personalização Adicionada1",{{"Column1", type date}}),
    #"Erros Substituídos1" = Table.ReplaceErrorValues(#"Tipo Alterado2", {{"Column1", null}}),
    #"Linhas Filtradas3" = Table.SelectRows(#"Erros Substituídos1", each ([Personalizado] <> null)),
    #"Preenchido Abaixo" = Table.FillDown(#"Linhas Filtradas3",{"Column1"}),
    #"Linhas Filtradas4" = Table.SelectRows(#"Preenchido Abaixo", each ([Column1] <> null)),
    #"Personalizado Adicionado2" = Table.AddColumn(#"Linhas Filtradas4", "Personalizado.2", each let
    valoresDaLinha = Record.FieldValues(_),

    verificacao = List.Transform(valoresDaLinha, each try Text.Contains(_, "Saldo final") otherwise false),

    resultado = List.AnyTrue(verificacao)
in
    if resultado = true then "1" else null),
    #"Preenchido para Baixo1" = Table.FillDown(#"Personalizado Adicionado2",{"Personalizado.2"}),
    #"Linhas Filtradas5" = Table.SelectRows(#"Preenchido para Baixo1", each ([Personalizado.2] = null)),
    #"Colunas Removidas1" = Table.RemoveColumns(#"Linhas Filtradas5",{"Personalizado.2"}),
    #"Linhas Filtradas1" = Table.SelectRows(#"Colunas Removidas1", each ([Personalizar.1] <> null)),
    #"Colunas Renomeadas" = Table.RenameColumns(#"Linhas Filtradas1",{{"Personalizar.1", "Valor"}, {"Personalizado", "Lançamentos"}, {"Column1", "Data"}}),
    #"Tipo Alterado1" = Table.TransformColumnTypes(#"Colunas Renomeadas",{{"Valor", Currency.Type}}),
    #"Erros Removidos" = Table.RemoveRowsWithErrors(#"Tipo Alterado1", {"Valor"}),
    #"Personalizado Adicionado6" = Table.AddColumn(#"Erros Removidos", "Crédito", each if [Valor] < 0 then Number.Abs([Valor]) else null),
    #"Personalizado Adicionado7" = Table.AddColumn(#"Personalizado Adicionado6", "Débito", each if [Valor] > 0 then [Valor] else null),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Personalizado Adicionado7",{"Data", "Column2", "Column3", "Column4", "Column5", "Column6", "Lançamentos", "Débito", "Crédito", "Valor"}),
    #"Colunas Removidas2" = Table.RemoveColumns(#"Colunas Reordenadas",{"Column2", "Column3", "Column4", "Column5", "Column6"}),
    #"Tipo Alterado3" = Table.TransformColumnTypes(#"Colunas Removidas2",{{"Crédito", Currency.Type}, {"Débito", Currency.Type}}),
    #"Linhas Filtradas2" = Table.SelectRows(#"Tipo Alterado3", each not Text.Contains([Lançamentos], "saldo", Comparer.OrdinalIgnoreCase))
in
    #"Linhas Filtradas2"
