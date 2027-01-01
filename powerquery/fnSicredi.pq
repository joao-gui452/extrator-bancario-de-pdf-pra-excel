(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Coluna Condicional Adicionada" = Table.AddColumn(Origem, "Personalizado", each if Text.Contains([Id], "Table") then 1 else 0),
    #"Linhas Filtradas" = Table.SelectRows(#"Coluna Condicional Adicionada", each ([Personalizado] = 1)),
    #"Data Expandida" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4"}, {"Column1", "Column2", "Column3", "Column4"}),
    #"Colunas Removidas" = Table.RemoveColumns(#"Data Expandida",{"Id", "Name", "Kind", "Personalizado", "Column3"}),
    #"Linhas Filtradas1" = Table.SelectRows(#"Colunas Removidas", each ([Column4] <> null)),
    #"Tipo Alterado" = Table.TransformColumnTypes(#"Linhas Filtradas1",{{"Column1", type date}, {"Column4", Currency.Type}}),
    #"Erros Removidos" = Table.RemoveRowsWithErrors(#"Tipo Alterado", {"Column1"}),
    #"Linhas Filtradas2" = Table.SelectRows(#"Erros Removidos", each not Text.Contains([Column2], "SALDO")),
    #"Coluna Condicional Adicionada1" = Table.AddColumn(#"Linhas Filtradas2", "Débito", each if [Column4] > 0 then [Column4] else null),
    #"Coluna Condicional Adicionada2" = Table.AddColumn(#"Coluna Condicional Adicionada1", "Crédito", each if [Column4] < 0 then Number.Abs([Column4]) else null),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Coluna Condicional Adicionada2",{"Column1", "Column2", "Débito", "Crédito", "Column4"}),
    #"Tipo Alterado1" = Table.TransformColumnTypes(#"Colunas Reordenadas",{{"Crédito", Currency.Type}, {"Débito", Currency.Type}}),
    #"Colunas com Nome Mudado" = Table.RenameColumns(#"Tipo Alterado1",{{"Column1", "Data"}, {"Column2", "lançamentos"}, {"Column4", "Valor"}})
in
    #"Colunas com Nome Mudado"
