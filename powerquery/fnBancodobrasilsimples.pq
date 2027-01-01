(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Linhas Filtradas" = Table.SelectRows(Origem, each ([Kind] = "Table")),
    #"Data Expandido" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4"}, {"Column1", "Column2", "Column3", "Column4"}),
    #"Colunas Removidas" = Table.RemoveColumns(#"Data Expandido",{"Id", "Name", "Kind"}),
    #"Tipo Alterado" = Table.TransformColumnTypes(#"Colunas Removidas",{{"Column1", type date}}),
    #"Erros Removidos" = Table.RemoveRowsWithErrors(#"Tipo Alterado", {"Column1"}),
    #"Colunas Removidas1" = Table.RemoveColumns(#"Erros Removidos",{"Column3"}),
    #"Colunas Renomeadas" = Table.RenameColumns(#"Colunas Removidas1",{{"Column4", "Valor"}, {"Column2", "Lançamento"}, {"Column1", "Data"}}),
    #"Tipo Alterado1" = Table.TransformColumnTypes(#"Colunas Renomeadas",{{"Valor", Currency.Type}}),
    #"Linhas Filtradas1" = Table.SelectRows(#"Tipo Alterado1", each ([Lançamento] <> "S A L D O" and [Lançamento] <> "Saldo Anterior")),
    #"Personalização Adicionada" = Table.AddColumn(#"Linhas Filtradas1", "Crédito", each if [Valor] > 0 then [Valor] else null),
    #"Personalização Adicionada1" = Table.AddColumn(#"Personalização Adicionada", "Débito", each if [Valor] < 0 then [Valor] else null),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Personalização Adicionada1",{"Data", "Lançamento", "Crédito", "Débito", "Valor"})
in
    #"Colunas Reordenadas"
