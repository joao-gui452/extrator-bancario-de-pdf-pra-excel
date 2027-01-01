(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Coluna Condicional Adicionada" = Table.AddColumn(Origem, "Personalizado", each if Text.Contains([Id], "Page") then 1 else 0),
    #"Linhas Filtradas" = Table.SelectRows(#"Coluna Condicional Adicionada", each ([Personalizado] = 1)),
    #"Data Expandida" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7"}, {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7"}),
        #"Personalizado Adicionado1" = Table.AddColumn(#"Data Expandida", "Personalizado.1", each let
    recordAtual = _,
    nomesColunas = Record.FieldNames(recordAtual),
    colunaEncontrada = List.Select(nomesColunas, each
        let
            valorCelula = Record.Field(recordAtual, _),
            ehTexto = Value.Is(valorCelula, type text)
        in
            ehTexto and Text.Contains(valorCelula, ",")
    )
in
    if List.Count(colunaEncontrada) > 0 then Record.Field(_, colunaEncontrada{0}) else null),
    #"Colunas Removidas" = Table.RemoveColumns(#"Personalizado Adicionado1",{"Id", "Name", "Kind", "Personalizado", "Column2", "Column4", "Column6", "Column7", "Column5"}),
    #"Colunas Renomeadas2" = Table.RenameColumns(#"Colunas Removidas",{{"Personalizado.1", "Column5"}}),
    #"Dividir Coluna por Delimitador" = Table.SplitColumn(#"Colunas Renomeadas2", "Column5", Splitter.SplitTextByDelimiter("- R$ ", QuoteStyle.Csv), {"Column5.1", "Débito"}),
    #"Dividir Coluna por Delimitador1" = Table.SplitColumn(#"Dividir Coluna por Delimitador", "Column5.1", Splitter.SplitTextByDelimiter("R$ ", QuoteStyle.Csv), {"Column5.1.1", "Crédito"}),
    #"Tipo Alterado" = Table.TransformColumnTypes(#"Dividir Coluna por Delimitador1",{{"Débito", Currency.Type}, {"Crédito", Currency.Type}}),
    #"Personalização Adicionada" = Table.AddColumn(#"Tipo Alterado", "Personalizar", each if [Débito] = null then [Crédito] else -[Débito]),
    #"Erros Removidos" = Table.RemoveRowsWithErrors(#"Personalização Adicionada", {"Personalizar"}),
    #"Índice Adicionado" = Table.AddIndexColumn(#"Erros Removidos", "Índice", 1, 1, Int64.Type),
    #"Índice Adicionado1" = Table.AddIndexColumn(#"Índice Adicionado", "Índice.1", 0, 1, Int64.Type),
    #"Colunas Removidas1" = Table.RemoveColumns(#"Índice Adicionado1",{"Column5.1.1"}),
    #"Consultas Mescladas" = Table.NestedJoin(#"Colunas Removidas1", {"Índice.1"}, #"Colunas Removidas1", {"Índice"}, "Colunas Removidas1", JoinKind.LeftOuter),
    #"Colunas Removidas1 Expandido" = Table.ExpandTableColumn(#"Consultas Mescladas", "Colunas Removidas1", {"Column3"}, {"Column3.1"}),
    #"Personalização Adicionada1" = Table.AddColumn(#"Colunas Removidas1 Expandido", "Personalizar.1", each if [Column3] <> null then [Column3] else [Column3.1]),
    #"Linhas Filtradas1" = Table.SelectRows(#"Personalização Adicionada1", each ([Personalizar] <> null)),
    #"Colunas Removidas2" = Table.RemoveColumns(#"Linhas Filtradas1",{"Índice", "Índice.1", "Column3.1"}),
    #"Colunas Renomeadas" = Table.RenameColumns(#"Colunas Removidas2",{{"Personalizar.1", "Lançamento"}, {"Personalizar", "Valor"}}),
    #"Colunas Removidas3" = Table.RemoveColumns(#"Colunas Renomeadas",{"Column3"}),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Colunas Removidas3",{"Column1", "Lançamento", "Débito", "Crédito", "Valor"}),
    #"Colunas Renomeadas1" = Table.RenameColumns(#"Colunas Reordenadas",{{"Column1", "Data"}}),
    #"Tipo Alterado2" = Table.TransformColumnTypes(#"Colunas Renomeadas1",{{"Data", type date}}),
    #"Erros Removidos2" = Table.RemoveRowsWithErrors(#"Tipo Alterado2", {"Data"})
in
    #"Erros Removidos2"
