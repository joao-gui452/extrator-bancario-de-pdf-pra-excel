(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Linhas Filtradas" = Table.SelectRows(Origem, each ([Kind] = "Page")),
    #"Data Expandido" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Column9", "Column10", "Column11", "Column12", "Column13", "Column14", "Column15", "Column16", "Column17"}, {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Column9", "Column10", "Column11", "Column12", "Column13", "Column14", "Column15", "Column16", "Column17"}),
    #"Colunas Removidas" = Table.RemoveColumns(#"Data Expandido",{"Id", "Name", "Kind"}),
    #"Personalização Adicionada" = Table.AddColumn(#"Colunas Removidas", "Personalizar", each let
    recordAtual = _,
    nomesColunas = Record.FieldNames(recordAtual),
    listaLetras = {"a".."z"} & {"A".."Z"},

    colunasCandidatas = List.Select(nomesColunas, each
        let
            valorCelula = Record.Field(recordAtual, _),
            valorComoTexto = Text.From(valorCelula),
            naoEhNuloOuVazio = (valorCelula <> null and valorComoTexto <> ""),
            verificacaoLetras = List.Transform(listaLetras, each try Text.Contains(valorComoTexto, _) otherwise false),
            contemLetra = List.AnyTrue(verificacaoLetras),
            naoEhData = try Date.From(valorComoTexto, "pt-BR") otherwise null = null,
            naoEhValor = not (try Text.Contains(valorComoTexto, ",") otherwise false)
        in
            naoEhNuloOuVazio and contemLetra and naoEhData and naoEhValor 
    )
in
    if List.Count(colunasCandidatas) > 0 then Record.Field(_, colunasCandidatas{0}) else null),
    #"Linhas Filtradas3" = Table.SelectRows(#"Personalização Adicionada", each ([Personalizar] <> null)),
    #"Índice Adicionado" = Table.AddIndexColumn(#"Linhas Filtradas3", "Índice", 0, 1, Int64.Type),
    #"Personalização Adicionada1" = Table.AddColumn(#"Índice Adicionado", "Personalizar.1", each let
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
    #"Índice Adicionado1" = Table.AddIndexColumn(#"Personalização Adicionada1", "Índice.1", 1, 1, Int64.Type),
    #"Consultas Mescladas" = Table.NestedJoin(#"Índice Adicionado1", {"Índice.1"}, #"Índice Adicionado1", {"Índice"}, "Índice Adicionado1", JoinKind.LeftOuter),
    #"Índice Adicionado1 Expandido" = Table.ExpandTableColumn(#"Consultas Mescladas", "Índice Adicionado1", {"Personalizar", "Personalizar.1"}, {"Índice Adicionado1.Personalizar", "Índice Adicionado1.Personalizar.1"}),
    #"Personalização Adicionada4" = Table.AddColumn(#"Índice Adicionado1 Expandido", "Personalizar.2", each if [Índice Adicionado1.Personalizar.1] = null then [Personalizar] & " - " & [Índice Adicionado1.Personalizar] else [Personalizar]),
    #"Colunas Removidas3" = Table.RemoveColumns(#"Personalização Adicionada4",{"Personalizar"}),
    #"Colunas Renomeadas1" = Table.RenameColumns(#"Colunas Removidas3",{{"Personalizar.2", "Personalizar"}}),
    #"Colunas Reordenadas1" = Table.ReorderColumns(#"Colunas Renomeadas1",{"Column1", "Column10", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Column9", "Índice", "Personalizar", "Personalizar.1", "Índice.1", "Índice Adicionado1.Personalizar", "Índice Adicionado1.Personalizar.1"}),


    #"Valor Substituído" = Table.ReplaceValue(#"Colunas Reordenadas1","S A L D O","saldo",Replacer.ReplaceText,{"Personalizar"}),
    #"Linhas Filtradas2" = Table.SelectRows(#"Valor Substituído", each ([Personalizar.1] <> null)),
    #"Texto Inserido Antes do Delimitador" = Table.AddColumn(#"Linhas Filtradas2", "Texto Antes do Delimitador", each Text.BeforeDelimiter([Personalizar.1], " C"), type text),
    #"Personalização Adicionada5" = Table.AddColumn(#"Texto Inserido Antes do Delimitador", "Personalizar.4", each if Text.Contains([Texto Antes do Delimitador], "D") then [Texto Antes do Delimitador] else null),
    #"Texto Extraído Antes do Delimitador1" = Table.TransformColumns(#"Personalização Adicionada5", {{"Personalizar.4", each Text.BeforeDelimiter(_, " D"), type text}}),
    #"Personalização Adicionada2" = Table.AddColumn(#"Texto Extraído Antes do Delimitador1", "Personalizar.2", each if [Personalizar.4] = "" then [Texto Antes do Delimitador] else ""),
    #"Colunas Renomeadas" = Table.RenameColumns(#"Personalização Adicionada2",{ {"Personalizar.4", "Débito"}, {"Personalizar.2", "Crédito"}, {"Personalizar", "Lançamentos"}, {"Column1", "Data"}}),
    #"Tipo Alterado1" = Table.TransformColumnTypes(#"Colunas Renomeadas",{{"Débito", Currency.Type}, {"Crédito", Currency.Type}}),
    #"Personalização Adicionada3" = Table.AddColumn(#"Tipo Alterado1", "Valor", each if [Crédito] = null then -[Débito] else [Crédito]),
    #"Tipo Alterado" = Table.TransformColumnTypes(#"Personalização Adicionada3",{{"Data", type date}}),
    #"Erros Removidos" = Table.RemoveRowsWithErrors(#"Tipo Alterado", {"Data", "Crédito", "Débito"}),
    #"Colunas Removidas2" = Table.RemoveColumns(#"Erros Removidos",{"Personalizar.1", "Column3", "Column2", "Column4", "Column5", "Column6", "Column7", "Column8", "Column10", "Column9", "Índice", "Índice.1", "Índice Adicionado1.Personalizar", "Índice Adicionado1.Personalizar.1", "Texto Antes do Delimitador", "Column11", "Column12", "Column13", "Column14", "Column15", "Column16", "Column17"}),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Colunas Removidas2",{"Data", "Lançamentos", "Crédito", "Débito", "Valor"}),
    #"Colunas filtradas" = Table.SelectRows(#"Colunas Reordenadas", each not Text.Contains([Lançamentos], "saldo anterior", Comparer.OrdinalIgnoreCase) and not Text.Contains ([Lançamentos], "999 saldo", Comparer.OrdinalIgnoreCase))
in
    #"Colunas filtradas"
