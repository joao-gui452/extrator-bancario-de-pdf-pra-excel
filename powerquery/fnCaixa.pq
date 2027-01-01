(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Coluna Condicional Adicionada" = Table.AddColumn(Origem, "Personalizado", each if Text.Contains([Id], "Table") then 1 else 0),
    #"Linhas Filtradas" = Table.SelectRows(#"Coluna Condicional Adicionada", each ([Personalizado] = 1)),
    #"Data Expandida" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4"}, {"Column1", "Column2", "Column3", "Column4"}),
    #"Colunas Removidas" = Table.RemoveColumns(#"Data Expandida",{"Id", "Name", "Kind", "Personalizado", "Column2"}),
    #"Coluna Condicional Adicionada3" = Table.AddColumn(#"Colunas Removidas", "Personalizado", each if Text.EndsWith([Column4], "D") then [Column4] else null),
    #"Valor Substituído" = Table.ReplaceValue(#"Coluna Condicional Adicionada3"," D","",Replacer.ReplaceText,{"Personalizado"}),
    #"Personalizado Adicionado" = Table.AddColumn(#"Valor Substituído", "Personalizado.1", each if Text.EndsWith([Column4], " C") then [Column4] else null),
    #"Valor Substituído1" = Table.ReplaceValue(#"Personalizado Adicionado"," C","",Replacer.ReplaceText,{"Personalizado.1"}),
    #"Tipo Alterado" = Table.TransformColumnTypes(#"Valor Substituído1",{{"Personalizado", Currency.Type}, {"Personalizado.1", Currency.Type}}),
    #"Linhas Filtradas1" = Table.SelectRows(#"Tipo Alterado", each not Text.Contains([Column3], "saldo",Comparer.OrdinalIgnoreCase)),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Linhas Filtradas1",{"Column1", "Column3", "Personalizado.1", "Personalizado", "Column4"}),
    #"Colunas com Nome Mudado" = Table.RenameColumns(#"Colunas Reordenadas",{{"Personalizado", "Débito"}, {"Personalizado.1", "Crédito"}}),
    #"Tipo Alterado1" = Table.TransformColumnTypes(#"Colunas com Nome Mudado",{{"Column1", type date}}),
    #"Erros Removidos" = Table.RemoveRowsWithErrors(#"Tipo Alterado1", {"Column1"}),
    #"Personalizado Adicionado1" = Table.AddColumn(#"Erros Removidos", "Personalizado", each if [Crédito] = null then -[Débito] else [Crédito]),
    #"Tipo Alterado2" = Table.TransformColumnTypes(#"Personalizado Adicionado1",{{"Personalizado", Currency.Type}}),
    #"Colunas Removidas1" = Table.RemoveColumns(#"Tipo Alterado2",{"Column4"}),
    #"Colunas com Nome Mudado1" = Table.RenameColumns(#"Colunas Removidas1",{{"Personalizado", "Valor"}, {"Column3", "Lançamentos"}, {"Column1", "Data"}})
in
    #"Colunas com Nome Mudado1"
