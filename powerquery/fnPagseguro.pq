(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Linhas Filtradas" = Table.SelectRows(Origem, each ([Kind] = "Page")),
    #"Data Expandido" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6"}, {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6"}),
    #"Tipo Alterado2" = Table.TransformColumnTypes(#"Data Expandido",{{"Column3", Currency.Type}, {"Column4", Currency.Type}, {"Column5", Currency.Type}, {"Column6", Currency.Type}}),
    #"Erros Substituídos1" = Table.ReplaceErrorValues(#"Tipo Alterado2", {{"Column4", null}}),
    #"Erros Substituídos" = Table.ReplaceErrorValues(#"Erros Substituídos1", {{"Column3", null}}),
    #"Erros Substituídos3" = Table.ReplaceErrorValues(#"Erros Substituídos", {{"Column5", null}}),
    #"Erros Substituídos4" = Table.ReplaceErrorValues(#"Erros Substituídos3", {{"Column6", null}}),
    #"Colunas Removidas" = Table.RemoveColumns(#"Erros Substituídos4",{"Id", "Name", "Kind"}),
    #"Personalização Adicionada2" = Table.AddColumn(#"Colunas Removidas", "Personalizar", each if [Column3] <> null then [Column3] else if [Column4] <> null then [Column4] else if [Column5] <> null then [Column5] else if [Column6] <> null then [Column6] else null ),
    #"Colunas Removidas1" = Table.RemoveColumns(#"Personalização Adicionada2",{"Column3", "Column4", "Column5", "Column6"}),
    #"Colunas Renomeadas1" = Table.RenameColumns(#"Colunas Removidas1",{{"Personalizar", "Column3"}}),
    #"Tipo Alterado" = Table.TransformColumnTypes(#"Colunas Renomeadas1",{{"Column1", type date}}),
    #"Erros Removidos" = Table.RemoveRowsWithErrors(#"Tipo Alterado", {"Column1"}),
    #"Tipo Alterado1" = Table.TransformColumnTypes(#"Erros Removidos",{{"Column3", type number}}),
    #"Personalização Adicionada" = Table.AddColumn(#"Tipo Alterado1", "Crédito", each if [Column3] < 0 then "" else [Column3]),
    #"Personalização Adicionada1" = Table.AddColumn(#"Personalização Adicionada", "Débito", each if [Column3] > 0 then "" else [Column3]),
    #"Linhas Filtradas1" = Table.SelectRows(#"Personalização Adicionada1", each not Text.Contains([Column2], "saldo",Comparer.OrdinalIgnoreCase)),
    #"Colunas Renomeadas" = Table.RenameColumns(#"Linhas Filtradas1",{{"Column3", "Valor"}, {"Column2", "Lançamentos"}, {"Column1", "Data"}}),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Colunas Renomeadas",{"Data", "Lançamentos", "Crédito", "Débito", "Valor"})
in
    #"Colunas Reordenadas"
